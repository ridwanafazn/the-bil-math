-- The Bil Math: skema awal. Penjelasan tiap tabel ada di docs/ERD.md.
-- Jalankan sekali di SQL Editor Supabase (proyek yang belum punya tabel ini).
-- Tabel antrean sinkron (sync_applied_ops, sync_conflicts, change_log) menyusul
-- bersama fungsi sync_push.

create type public.peran as enum ('admin', 'guru');
create type public.jenjang as enum ('sd_bawah', 'sd_atas', 'smp', 'sma_smk');
create type public.peran_kelas as enum ('pengampu', 'wali');
create type public.jk as enum ('L', 'P');
create type public.status_siswa as enum ('aktif', 'cuti', 'lulus', 'keluar');
create type public.hadir as enum ('H', 'I', 'S', 'A');
create type public.jenis_periode as enum ('bulanan', 'semester');
create type public.kolom_tag as enum ('dikuasai', 'kurang', 'rekomendasi', 'catatan');

-- ---------------------------------------------------------------- tabel

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nama text not null,
  peran public.peran not null default 'guru',
  no_hp text,
  ttd_public_id text,
  ttd_url text,
  -- Akun baru belum bisa membaca apa pun sampai diaktifkan admin.
  aktif boolean not null default false
);

create table public.kelas (
  id uuid primary key default gen_random_uuid(),
  jenjang public.jenjang not null,
  tingkat smallint not null,
  nama text not null,
  peminatan text,
  urutan smallint not null default 0,
  aktif boolean not null default true,
  constraint tingkat_sesuai_jenjang check (
    (jenjang = 'sd_bawah' and tingkat between 1 and 3)
    or (jenjang = 'sd_atas' and tingkat between 4 and 6)
    or (jenjang = 'smp' and tingkat between 7 and 9)
    or (jenjang = 'sma_smk' and tingkat between 10 and 12)
  )
);

create table public.kelas_guru (
  id uuid primary key default gen_random_uuid(),
  kelas_id uuid not null references public.kelas,
  guru_id uuid not null references public.profiles,
  peran public.peran_kelas not null default 'pengampu',
  unique (kelas_id, guru_id)
);

create table public.mapel (
  id uuid primary key default gen_random_uuid(),
  nama text not null,
  jenjang public.jenjang, -- null = semua jenjang
  urutan smallint not null default 0,
  aktif boolean not null default true
);

create table public.jadwal (
  id uuid primary key default gen_random_uuid(),
  kelas_id uuid not null references public.kelas,
  mapel_id uuid references public.mapel,
  guru_id uuid not null references public.profiles,
  hari smallint not null check (hari between 1 and 7),
  jam_mulai time not null,
  jam_selesai time not null,
  aktif boolean not null default true,
  check (jam_selesai > jam_mulai)
);

create table public.siswa (
  id uuid primary key default gen_random_uuid(),
  nis text unique, -- diisi trigger kalau kosong
  nama_lengkap text not null,
  jk public.jk,
  tempat_lahir text,
  tgl_lahir date,
  kelas_id uuid not null references public.kelas,
  asal_sekolah text,
  kelas_formal text,
  nama_ortu text,
  no_wa_ortu text,
  tgl_masuk date not null default current_date,
  status public.status_siswa not null default 'aktif',
  foto_public_id text,
  foto_url text
);

create table public.sesi (
  id uuid primary key default gen_random_uuid(),
  kelas_id uuid not null references public.kelas,
  mapel_id uuid not null references public.mapel,
  guru_id uuid not null references public.profiles,
  jadwal_id uuid references public.jadwal,
  tanggal date not null,
  jam_mulai time,
  materi text,
  catatan text
);

create table public.sesi_siswa (
  id uuid primary key default gen_random_uuid(),
  sesi_id uuid not null references public.sesi,
  siswa_id uuid not null references public.siswa,
  hadir public.hadir not null default 'H',
  skor smallint check (skor between 0 and 100),
  catatan text,
  unique (sesi_id, siswa_id),
  constraint skor_hanya_kalau_hadir check (hadir = 'H' or skor is null)
);

create table public.periode (
  id uuid primary key default gen_random_uuid(),
  jenis public.jenis_periode not null,
  label text not null,
  mulai date not null,
  selesai date not null,
  check (selesai >= mulai)
);

create table public.evaluasi (
  id uuid primary key default gen_random_uuid(),
  siswa_id uuid not null references public.siswa,
  kelas_id uuid not null references public.kelas,
  guru_id uuid not null references public.profiles,
  periode_id uuid not null references public.periode,
  skor_fokus smallint check (skor_fokus between 1 and 5),
  skor_aktif smallint check (skor_aktif between 1 and 5),
  skor_mandiri smallint check (skor_mandiri between 1 and 5),
  skor_disiplin smallint check (skor_disiplin between 1 and 5),
  materi_dikuasai text,
  materi_kurang text,
  rekomendasi text,
  catatan_guru text
);

create table public.quick_tag (
  id uuid primary key default gen_random_uuid(),
  kolom public.kolom_tag not null,
  jenjang public.jenjang,
  teks text not null,
  urutan smallint not null default 0
);

create table public.pengaturan (
  id uuid primary key default '00000000-0000-0000-0000-000000000001'
    check (id = '00000000-0000-0000-0000-000000000001'),
  nama_bimbel text not null default 'The Bil Math',
  alamat text,
  telepon text,
  kota text,
  logo_url text,
  pimpinan_nama text,
  pimpinan_ttd_url text,
  ambang_a smallint not null default 85,
  ambang_b smallint not null default 70,
  ambang_c smallint not null default 55,
  templat_wa text not null default
    'Assalamu''alaikum, Bapak/Ibu {ortu}. Berikut {laporan} {siswa} periode {periode} dari The Bil Math. Terima kasih.',
  smt_ganjil_mulai date,
  smt_genap_mulai date,
  check (ambang_a > ambang_b and ambang_b > ambang_c)
);

-- Nomor urut NIS per tahun masuk. Hanya disentuh trigger.
create table public.nis_counter (
  tahun int primary key,
  terakhir int not null
);

-- ---------------------------------------------------------------- kolom sinkron

create sequence public.sync_seq;

-- security definer: pengguna biasa tidak perlu hak atas sequence.
create function public.isi_kolom_server() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.server_seq := nextval('public.sync_seq');
  new.server_updated_at := now();
  new.updated_by := coalesce(auth.uid(), new.updated_by);
  return new;
end $$;

do $$
declare t text;
begin
  foreach t in array array['profiles', 'kelas', 'kelas_guru', 'mapel', 'jadwal',
    'siswa', 'sesi', 'sesi_siswa', 'periode', 'evaluasi', 'quick_tag', 'pengaturan']
  loop
    execute format(
      'alter table public.%I
         add column created_at timestamptz not null default now(),
         add column updated_at timestamptz not null default now(),
         add column updated_by uuid,
         add column deleted_at timestamptz,
         add column server_seq bigint not null default 0,
         add column server_updated_at timestamptz not null default now()', t);
    execute format(
      'create trigger kolom_server before insert or update on public.%I
         for each row execute function public.isi_kolom_server()', t);
    execute format('create index on public.%I (server_seq)', t);
  end loop;
end $$;

-- ---------------------------------------------------------------- index

create index on public.siswa (kelas_id, status);
create index on public.siswa (lower(nama_lengkap));
create index on public.sesi (kelas_id, tanggal);
create index on public.sesi_siswa (siswa_id);
create index on public.jadwal (guru_id, hari);
create index on public.kelas_guru (guru_id);

create unique index sesi_satu_pertemuan on public.sesi
  (kelas_id, tanggal, mapel_id, (coalesce(jam_mulai, time '00:00')))
  where deleted_at is null;
create unique index evaluasi_satu_per_periode on public.evaluasi
  (siswa_id, periode_id) where deleted_at is null;

-- ---------------------------------------------------------------- NIS dan profil

create function public.isi_nis() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  th int := extract(year from new.tgl_masuk);
  n int;
begin
  if new.nis is null or new.nis = '' then
    insert into public.nis_counter as c (tahun, terakhir) values (th, 1)
      on conflict (tahun) do update set terakhir = c.terakhir + 1
      returning c.terakhir into n;
    new.nis := format('TBM-%s-%s', th, lpad(n::text, 4, '0'));
  end if;
  return new;
end $$;

create trigger nis_otomatis before insert on public.siswa
  for each row execute function public.isi_nis();

-- Peran tidak pernah dibaca dari metadata: pengguna bisa mengubahnya sendiri.
create function public.buat_profil() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, nama)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'nama', new.email, 'Guru'))
  on conflict (id) do nothing;
  return new;
end $$;

create trigger profil_akun_baru after insert on auth.users
  for each row execute function public.buat_profil();

-- Akun yang sudah ada sebelum migrasi ini.
insert into public.profiles (id, nama)
select id, coalesce(raw_user_meta_data ->> 'nama', email, 'Guru') from auth.users
on conflict (id) do nothing;

insert into public.pengaturan default values;

-- ---------------------------------------------------------------- hak akses

create function public.is_aktif() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles
    where id = auth.uid() and aktif and deleted_at is null)
$$;

create function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.profiles
    where id = auth.uid() and aktif and deleted_at is null and peran = 'admin')
$$;

create function public.kelas_saya() returns setof uuid
language sql stable security definer set search_path = '' as $$
  select kelas_id from public.kelas_guru
  where guru_id = auth.uid() and deleted_at is null and public.is_aktif()
$$;

-- Batas guru mengubah presensi dan nilai: 7 hari, menurut tanggal Indonesia.
create function public.batas_ubah() returns date
language sql stable set search_path = '' as $$
  select (now() at time zone 'Asia/Jakarta')::date - 7
$$;

-- Guru tidak boleh menaikkan perannya atau mengaktifkan dirinya sendiri.
create function public.jaga_profil() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null and not public.is_admin()
     and (new.id, new.peran, new.aktif, new.deleted_at)
         is distinct from (old.id, old.peran, old.aktif, old.deleted_at) then
    raise exception 'Hanya admin yang boleh mengubah peran atau status akun'
      using errcode = '42501';
  end if;
  return new;
end $$;

create trigger jaga_profil before update on public.profiles
  for each row execute function public.jaga_profil();

-- Nama guru untuk dicetak, tanpa nomor HP dan kolom lain.
create view public.guru_publik as
  select id, nama from public.profiles
  where deleted_at is null and public.is_aktif();

-- Belum login: tidak ada akses. Sudah login: baca/tulis dibatasi RLS.
-- Tidak ada hak delete; menghapus = mengisi deleted_at.
do $$
declare t text;
begin
  foreach t in array array['profiles', 'kelas', 'kelas_guru', 'mapel', 'jadwal',
    'siswa', 'sesi', 'sesi_siswa', 'periode', 'evaluasi', 'quick_tag', 'pengaturan']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
    execute format('grant select, insert, update on public.%I to authenticated', t);
  end loop;
  foreach t in array array['kelas', 'kelas_guru', 'mapel', 'jadwal', 'siswa',
    'sesi', 'sesi_siswa', 'periode', 'evaluasi', 'quick_tag', 'pengaturan']
  loop
    execute format(
      'create policy admin_semua on public.%I to authenticated
         using (public.is_admin()) with check (public.is_admin())', t);
  end loop;
  foreach t in array array['mapel', 'periode', 'quick_tag', 'pengaturan']
  loop
    execute format(
      'create policy guru_baca on public.%I for select to authenticated
         using (public.is_aktif())', t);
  end loop;
end $$;

alter table public.nis_counter enable row level security;
revoke all on public.nis_counter from anon, authenticated;
revoke all on public.guru_publik from anon, authenticated;
grant select on public.guru_publik to authenticated;
revoke all on sequence public.sync_seq from anon, authenticated;

-- profiles: akun hanya dibuat trigger.
create policy lihat_profil on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy ubah_profil on public.profiles for update to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

create policy guru_baca on public.kelas for select to authenticated
  using (id in (select public.kelas_saya()));
create policy guru_baca on public.kelas_guru for select to authenticated
  using (guru_id = auth.uid() and public.is_aktif());
create policy guru_baca on public.jadwal for select to authenticated
  using (kelas_id in (select public.kelas_saya()));
create policy guru_baca on public.siswa for select to authenticated
  using (kelas_id in (select public.kelas_saya()));

create policy guru_baca on public.sesi for select to authenticated
  using (kelas_id in (select public.kelas_saya()));
create policy guru_tambah on public.sesi for insert to authenticated
  with check (kelas_id in (select public.kelas_saya()) and guru_id = auth.uid());
-- using memeriksa tanggal lama, supaya batas 7 hari tidak bisa diakali
-- dengan memajukan tanggal sesi.
create policy guru_ubah on public.sesi for update to authenticated
  using (kelas_id in (select public.kelas_saya()) and tanggal >= public.batas_ubah())
  with check (kelas_id in (select public.kelas_saya()));

-- Subquery di bawah ikut disaring RLS sesi dan siswa.
create policy guru_baca on public.sesi_siswa for select to authenticated
  using (exists (select 1 from public.sesi s where s.id = sesi_id));
create policy guru_tambah on public.sesi_siswa for insert to authenticated
  with check (
    exists (select 1 from public.sesi s
            where s.id = sesi_id and s.tanggal >= public.batas_ubah())
    and exists (select 1 from public.siswa w where w.id = siswa_id)
  );
create policy guru_ubah on public.sesi_siswa for update to authenticated
  using (exists (select 1 from public.sesi s
                 where s.id = sesi_id and s.tanggal >= public.batas_ubah()))
  with check (exists (select 1 from public.sesi s
                      where s.id = sesi_id and s.tanggal >= public.batas_ubah()));

create policy guru_baca on public.evaluasi for select to authenticated
  using (kelas_id in (select public.kelas_saya()));
create policy guru_tambah on public.evaluasi for insert to authenticated
  with check (
    kelas_id in (select public.kelas_saya()) and guru_id = auth.uid()
    and exists (select 1 from public.siswa w where w.id = siswa_id)
  );
create policy guru_ubah on public.evaluasi for update to authenticated
  using (kelas_id in (select public.kelas_saya()))
  with check (kelas_id in (select public.kelas_saya()));

revoke execute on function public.isi_kolom_server(), public.isi_nis(),
  public.buat_profil(), public.jaga_profil() from public, anon, authenticated;
revoke execute on function public.is_aktif(), public.is_admin(),
  public.kelas_saya() from public, anon;
grant execute on function public.is_aktif(), public.is_admin(),
  public.kelas_saya() to authenticated;
