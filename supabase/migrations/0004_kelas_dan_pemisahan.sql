-- Kelas dikelola admin, dan data kelas hanya sampai ke guru yang ditugaskan.
-- Jalankan sekali di SQL Editor Supabase, setelah 0001 sampai 0003.
-- Sebelum dipakai sungguhan: truncate table public.catatan_sinkron;
-- (baris lama tidak punya kelas_id, jadi tidak lagi terbaca guru).

-- ---------------------------------------------------------------- kelas

-- Kelas private tidak punya tingkat: diisi 0.
alter table public.kelas drop constraint tingkat_sesuai_jenjang;
alter table public.kelas add constraint tingkat_sesuai_jenjang check (
  (jenjang = 'sd_bawah' and tingkat between 1 and 3)
  or (jenjang = 'sd_atas' and tingkat between 4 and 6)
  or (jenjang = 'smp' and tingkat between 7 and 9)
  or (jenjang = 'sma_smk' and tingkat between 10 and 12)
  or (jenjang = 'private' and tingkat = 0)
);

-- shortcut: mapel dan jadwal ditaruh langsung di kelas. Tabel jadwal per mapel
-- menyusul bersama data induk lengkap.
alter table public.kelas
  add column mapel text not null default '',
  add column materi text not null default '',
  add column hari smallint[] not null default '{}',
  add column jam_mulai text not null default '',
  add constraint hari_sah check (hari <@ array[1, 2, 3, 4, 5, 6, 7]::smallint[]),
  add constraint nama_tidak_kosong check (char_length(btrim(nama)) between 1 and 60);

-- Dua kelas aktif tidak boleh bernama sama, tanpa membedakan huruf besar.
create unique index kelas_nama_aktif on public.kelas (lower(btrim(nama)))
  where deleted_at is null;

-- Kelas yang diarsipkan tidak lagi tampil di guru, dan tidak lagi membuka data.
create or replace function public.kelas_saya() returns setof uuid
language sql stable security definer set search_path = '' as $$
  select kg.kelas_id
  from public.kelas_guru kg
  join public.kelas k on k.id = kg.kelas_id and k.deleted_at is null
  where kg.guru_id = auth.uid() and kg.deleted_at is null and public.is_aktif()
$$;

drop policy guru_baca on public.kelas;
create policy guru_baca on public.kelas for select to authenticated
  using (id in (select public.kelas_saya()));

-- ---------------------------------------------------------------- sinkron

-- Dokumen milik satu kelas membawa kelas_id. Hanya kop surat yang tanpa kelas.
alter table public.catatan_sinkron
  add column kelas_id uuid references public.kelas (id);
create index on public.catatan_sinkron (kelas_id);

-- Kunci harus cocok dengan kelasnya, supaya guru tidak bisa menempati kunci
-- kelas lain atau kop surat. NOT VALID: baris lama tidak diperiksa (dan akan
-- dikosongkan), baris baru wajib lolos.
alter table public.catatan_sinkron
  add constraint kop_tanpa_kelas
    check ((kunci = 'arsip:pengaturan') = (kelas_id is null)) not valid,
  add constraint sesi_sesuai_kelas
    check (kunci not like 'sesi:%'
           or split_part(substr(kunci, 6), '|', 1) = kelas_id::text) not valid;

drop policy akun_aktif on public.catatan_sinkron;

create policy baca on public.catatan_sinkron for select to authenticated
  using (
    public.is_admin()
    or kelas_id in (select public.kelas_saya())
    or (kelas_id is null and kunci = 'arsip:pengaturan' and public.is_aktif())
  );
create policy tambah on public.catatan_sinkron for insert to authenticated
  with check (
    public.is_admin() or kelas_id in (select public.kelas_saya())
  );
create policy ubah on public.catatan_sinkron for update to authenticated
  using (public.is_admin() or kelas_id in (select public.kelas_saya()))
  with check (public.is_admin() or kelas_id in (select public.kelas_saya()));
