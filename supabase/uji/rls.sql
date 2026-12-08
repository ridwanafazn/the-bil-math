-- Uji aturan akses. Dijalankan oleh jalankan.sh setelah migrasi.
\set ON_ERROR_STOP on

create schema uji;
grant usage on schema uji to anon, authenticated;

-- Gagal kalau perintah TIDAK ditolak (galat) dan tidak pula nol baris.
create function uji.ditolak(perintah text, pesan text) returns void
language plpgsql as $$
declare n bigint;
begin
  begin
    execute perintah;
    get diagnostics n = row_count;
  exception when insufficient_privilege or check_violation or unique_violation then
    return;
  end;
  if n > 0 then raise exception 'LOLOS padahal harus ditolak: %', pesan; end if;
end $$;
create function uji.sama(dapat bigint, harus bigint, pesan text) returns void
language plpgsql as $$
begin
  if dapat is distinct from harus then
    raise exception '% (dapat %, harus %)', pesan, dapat, harus;
  end if;
end $$;
grant execute on all functions in schema uji to anon, authenticated;

select uji.sama(count(*), 1, 'akun lama dapat profil') from public.profiles;

insert into auth.users (id, email, raw_user_meta_data) values
  ('11111111-0000-0000-0000-000000000001', 'admin@contoh.com', null),
  ('22222222-0000-0000-0000-000000000002', 'a@contoh.com', '{"nama":"Guru A","peran":"admin"}'),
  ('33333333-0000-0000-0000-000000000003', 'b@contoh.com', null);
select uji.sama(count(*), 4, 'akun baru: guru, belum aktif')
  from public.profiles where peran = 'guru' and not aktif;

update public.profiles set peran = 'admin', aktif = true
  where id = '11111111-0000-0000-0000-000000000001';
update public.profiles set aktif = true
  where id in ('22222222-0000-0000-0000-000000000002', '33333333-0000-0000-0000-000000000003');

insert into public.kelas (id, jenjang, tingkat, nama) values
  ('c0000000-0000-0000-0000-00000000000a', 'sd_atas', 5, 'Kelas 5'),
  ('c0000000-0000-0000-0000-00000000000b', 'smp', 8, 'Kelas 8');
insert into public.kelas_guru (kelas_id, guru_id) values
  ('c0000000-0000-0000-0000-00000000000a', '22222222-0000-0000-0000-000000000002'),
  ('c0000000-0000-0000-0000-00000000000b', '33333333-0000-0000-0000-000000000003');
insert into public.mapel (id, nama) values ('d0000000-0000-0000-0000-000000000001', 'Matematika');
insert into public.siswa (id, nama_lengkap, kelas_id, tgl_masuk) values
  ('e0000000-0000-0000-0000-00000000000a', 'Siswa A', 'c0000000-0000-0000-0000-00000000000a', '2026-07-01'),
  ('e0000000-0000-0000-0000-00000000000b', 'Siswa B', 'c0000000-0000-0000-0000-00000000000b', '2026-07-01');
select uji.sama(count(*), 2, 'NIS otomatis berurutan')
  from public.siswa where nis in ('TBM-2026-0001', 'TBM-2026-0002');

-- ---------- belum login
set role anon;
select uji.ditolak('select * from public.siswa', 'anon baca siswa');
select uji.ditolak('select * from public.guru_publik', 'anon baca nama guru');
reset role;

-- ---------- akun belum aktif (mis. daftar sendiri)
set role authenticated;
set request.jwt.claim.sub = 'aaaaaaaa-0000-0000-0000-000000000000';
select uji.sama((select count(*) from public.siswa)
  + (select count(*) from public.mapel) + (select count(*) from public.pengaturan)
  + (select count(*) from public.guru_publik), 0, 'akun belum aktif tidak melihat apa pun');
select uji.ditolak($$update public.profiles set aktif = true where id = auth.uid()$$,
  'mengaktifkan diri sendiri');

-- ---------- guru A
set request.jwt.claim.sub = '22222222-0000-0000-0000-000000000002';
select uji.sama(count(*), 1, 'guru A hanya melihat siswa kelasnya') from public.siswa;
select uji.sama(count(*), 1, 'guru A hanya melihat kelasnya') from public.kelas;
select uji.sama(count(*), 1, 'guru A hanya melihat profilnya') from public.profiles;
select uji.sama(count(*), 4, 'guru A melihat nama semua guru') from public.guru_publik;
select uji.ditolak($$update public.profiles set peran = 'admin' where id = auth.uid()$$,
  'naik jadi admin');
select uji.ditolak($$update public.siswa set nama_lengkap = 'x'$$, 'guru ubah siswa');
select uji.ditolak($$delete from public.siswa$$, 'hapus fisik');
select uji.ditolak($$select * from public.nis_counter$$, 'baca nis_counter');

insert into public.sesi (id, kelas_id, mapel_id, guru_id, tanggal) values
  ('f0000000-0000-0000-0000-00000000000a', 'c0000000-0000-0000-0000-00000000000a',
   'd0000000-0000-0000-0000-000000000001', auth.uid(), current_date);
insert into public.sesi_siswa (sesi_id, siswa_id, skor) values
  ('f0000000-0000-0000-0000-00000000000a', 'e0000000-0000-0000-0000-00000000000a', 90);
select uji.sama(count(*), 1, 'server_seq dan updated_by terisi')
  from public.sesi_siswa where server_seq > 0 and updated_by = auth.uid();
select uji.ditolak($$insert into public.sesi (kelas_id, mapel_id, guru_id, tanggal) values
  ('c0000000-0000-0000-0000-00000000000b', 'd0000000-0000-0000-0000-000000000001',
   auth.uid(), current_date)$$, 'sesi di kelas guru lain');
select uji.ditolak($$insert into public.sesi (kelas_id, mapel_id, guru_id, tanggal) values
  ('c0000000-0000-0000-0000-00000000000a', 'd0000000-0000-0000-0000-000000000001',
   auth.uid(), current_date)$$, 'sesi ganda');
select uji.ditolak($$insert into public.sesi_siswa (sesi_id, siswa_id) values
  ('f0000000-0000-0000-0000-00000000000a', 'e0000000-0000-0000-0000-00000000000b')$$,
  'siswa kelas lain dimasukkan ke sesi');
select uji.ditolak($$update public.sesi_siswa set hadir = 'S'$$, 'skor pada siswa sakit');
reset role;

-- ---------- batas 7 hari
update public.sesi set tanggal = current_date - 30;
set role authenticated;
select uji.ditolak($$update public.sesi_siswa set skor = 10$$, 'ubah nilai lewat 7 hari');
select uji.ditolak($$update public.sesi set tanggal = current_date$$, 'memajukan tanggal sesi lama');

-- ---------- daftar menunggu: hanya admin
select uji.sama(count(*), 0, 'guru tidak melihat daftar menunggu') from public.akun_menunggu();
set request.jwt.claim.sub = '11111111-0000-0000-0000-000000000001';
select uji.sama(count(*), 1, 'admin melihat akun menunggu') from public.akun_menunggu();
reset role;
set role anon;
select uji.ditolak('select * from public.akun_menunggu()', 'anon panggil akun_menunggu');
reset role;
set role authenticated;

-- ---------- guru B
set request.jwt.claim.sub = '33333333-0000-0000-0000-000000000003';
select uji.sama((select count(*) from public.sesi) + (select count(*) from public.sesi_siswa),
  0, 'guru B tidak melihat sesi kelas A');

-- ---------- admin
set request.jwt.claim.sub = '11111111-0000-0000-0000-000000000001';
select uji.sama(count(*), 2, 'admin melihat semua siswa') from public.siswa;
update public.sesi_siswa set skor = 95;
select uji.sama(count(*), 1, 'admin boleh ubah nilai lama')
  from public.sesi_siswa where skor = 95;
reset role;

-- ---------- kelas: hanya admin yang mengatur
set role authenticated;
set request.jwt.claim.sub = '22222222-0000-0000-0000-000000000002';
select uji.ditolak($$insert into public.kelas (jenjang, tingkat, nama)
  values ('smp', 7, 'Kelas 7')$$, 'guru membuat kelas');
select uji.ditolak($$update public.kelas set nama = 'x'$$, 'guru mengubah kelas');
select uji.ditolak($$insert into public.kelas_guru (kelas_id, guru_id) values
  ('c0000000-0000-0000-0000-00000000000b', auth.uid())$$, 'guru menugaskan diri');
select uji.ditolak($$update public.kelas_guru set deleted_at = now()$$,
  'guru mencabut penugasan');

set request.jwt.claim.sub = '11111111-0000-0000-0000-000000000001';
insert into public.kelas (id, jenjang, tingkat, nama, mapel, hari, jam_mulai) values
  ('c0000000-0000-0000-0000-00000000000c', 'private', 0, 'Private Matematika',
   'Matematika', '{3,5}', '19.30');
select uji.sama(count(*), 3, 'admin melihat semua kelas') from public.kelas;
select uji.ditolak($$insert into public.kelas (jenjang, tingkat, nama)
  values ('smp', 8, 'kelas 8')$$, 'nama kelas kembar tanpa beda huruf');
select uji.ditolak($$insert into public.kelas (jenjang, tingkat, nama)
  values ('private', 5, 'Private Salah')$$, 'private dengan tingkat');
select uji.ditolak($$insert into public.kelas (jenjang, tingkat, nama)
  values ('smp', 9, '   ')$$, 'nama kelas kosong');
select uji.ditolak($$insert into public.kelas (jenjang, tingkat, nama, hari)
  values ('smp', 9, 'Hari Salah', '{8}')$$, 'hari di luar 1 sampai 7');
reset role;

-- ---------- sinkron: dokumen hanya sampai ke guru kelasnya
insert into auth.users (id, email) values
  ('44444444-0000-0000-0000-000000000004', 'c@contoh.com');
update public.profiles set aktif = true
  where id = '44444444-0000-0000-0000-000000000004';

set role authenticated;
set request.jwt.claim.sub = '22222222-0000-0000-0000-000000000002';
insert into public.catatan_sinkron (kunci, isi, kelas_id) values
  ('sesi:c0000000-0000-0000-0000-00000000000a|2026-12-01', '{"a":"1"}', 'c0000000-0000-0000-0000-00000000000a');
insert into public.catatan_sinkron (kunci, isi, kelas_id) values
  ('sesi:c0000000-0000-0000-0000-00000000000a|2026-12-01', '{"a":"2"}', 'c0000000-0000-0000-0000-00000000000a')
  on conflict (kunci) do update set isi = excluded.isi;
select uji.ditolak($$insert into public.catatan_sinkron (kunci, isi, kelas_id) values
  ('sesi:c0000000-0000-0000-0000-00000000000b|2026-12-01', '{}', 'c0000000-0000-0000-0000-00000000000b')$$,
  'menulis dokumen kelas guru lain');
select uji.ditolak($$insert into public.catatan_sinkron (kunci, isi)
  values ('arsip:uji', '{}')$$, 'dokumen tanpa kelas');
select uji.ditolak($$insert into public.catatan_sinkron (kunci, isi)
  values ('arsip:pengaturan', '{}')$$, 'guru menulis kop surat');
select uji.ditolak($$insert into public.catatan_sinkron (kunci, isi, kelas_id) values
  ('arsip:pengaturan', '{}', 'c0000000-0000-0000-0000-00000000000a')$$,
  'guru menempati kunci kop surat dengan kelasnya');
select uji.ditolak($$insert into public.catatan_sinkron (kunci, isi, kelas_id) values
  ('sesi:c0000000-0000-0000-0000-00000000000b|2026-12-02', '{}', 'c0000000-0000-0000-0000-00000000000a')$$,
  'kunci kelas lain dengan kelas_id sendiri');

set request.jwt.claim.sub = '33333333-0000-0000-0000-000000000003';
insert into public.catatan_sinkron (kunci, isi, kelas_id) values
  ('sesi:c0000000-0000-0000-0000-00000000000b|2026-12-01', '{"b":"1"}', 'c0000000-0000-0000-0000-00000000000b');
select uji.sama(count(*), 0, 'guru B tidak menerima dokumen kelas A')
  from public.catatan_sinkron where kelas_id = 'c0000000-0000-0000-0000-00000000000a';
select uji.sama(count(*), 1, 'guru B hanya menerima dokumennya')
  from public.catatan_sinkron;
-- Menimpa dokumen kelas A dengan kelas_id kelas B juga harus gagal.
select uji.ditolak($$insert into public.catatan_sinkron (kunci, isi, kelas_id) values
  ('sesi:c0000000-0000-0000-0000-00000000000a|2026-12-01', '{"x":"1"}', 'c0000000-0000-0000-0000-00000000000b')
  on conflict (kunci) do update set isi = excluded.isi, kelas_id = excluded.kelas_id$$,
  'menimpa dokumen kelas guru lain');
select uji.ditolak('delete from public.catatan_sinkron', 'hapus fisik dokumen');

set request.jwt.claim.sub = '44444444-0000-0000-0000-000000000004';
select uji.sama(count(*), 0, 'guru tanpa kelas tidak menerima dokumen kelas')
  from public.catatan_sinkron;
select uji.sama(count(*), 0, 'guru tanpa kelas tidak melihat kelas') from public.kelas;

set request.jwt.claim.sub = '11111111-0000-0000-0000-000000000001';
select uji.sama(count(*), 2, 'admin menerima semua dokumen') from public.catatan_sinkron;
insert into public.catatan_sinkron (kunci, isi) values ('arsip:pengaturan', '{"k":"1"}');

set request.jwt.claim.sub = '44444444-0000-0000-0000-000000000004';
select uji.sama(count(*), 1, 'semua akun aktif menerima kop surat')
  from public.catatan_sinkron;
set request.jwt.claim.sub = '22222222-0000-0000-0000-000000000002';
select uji.sama(count(*), 2, 'guru A menerima dokumen kelasnya dan kop surat')
  from public.catatan_sinkron;

set request.jwt.claim.sub = 'aaaaaaaa-0000-0000-0000-000000000000';
select uji.sama(count(*), 0, 'akun belum aktif tidak menerima dokumen')
  from public.catatan_sinkron;
select uji.ditolak($$insert into public.catatan_sinkron (kunci, isi)
  values ('arsip:x', '{}')$$, 'akun belum aktif menulis dokumen');
set role anon;
select uji.ditolak('select * from public.catatan_sinkron', 'anon baca dokumen');
reset role;

-- ---------- kelas diarsipkan: tertutup untuk guru
update public.kelas set deleted_at = now()
  where id = 'c0000000-0000-0000-0000-00000000000a';
set role authenticated;
set request.jwt.claim.sub = '22222222-0000-0000-0000-000000000002';
select uji.sama(count(*), 0, 'kelas arsip hilang dari guru') from public.kelas;
select uji.sama(count(*), 1, 'dokumen kelas arsip tertutup, kop surat tetap')
  from public.catatan_sinkron;
reset role;
-- Nama kelas arsip boleh dipakai lagi.
insert into public.kelas (jenjang, tingkat, nama) values ('sd_atas', 5, 'Kelas 5');

\echo SEMUA UJI LULUS
