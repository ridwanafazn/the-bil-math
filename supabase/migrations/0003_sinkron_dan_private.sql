-- Jenjang kelas private.
alter type public.jenjang add value if not exists 'private';

-- Sinkron masa contoh: aplikasi mengirim tiap data sebagai satu dokumen JSON
-- (biodata, evaluasi, pertemuan, kop surat). Semua akun aktif berbagi data.
-- Tahap berikutnya memindahkannya ke tabel siswa, sesi, dan evaluasi, dengan
-- guru hanya melihat kelasnya sendiri.
create table public.catatan_sinkron (
  kunci text primary key check (char_length(kunci) <= 300),
  isi jsonb not null check (pg_column_size(isi) <= 65536),
  server_seq bigint not null default 0,
  server_updated_at timestamptz not null default now(),
  updated_by uuid
);
create index on public.catatan_sinkron (server_seq);

-- Penulisan diantrekan, supaya urutan server_seq sama dengan urutan commit dan
-- HP yang menarik data tidak melewatkan baris.
create function public.antre_tulis_sinkron() returns trigger
language plpgsql set search_path = '' as $$
begin
  perform pg_advisory_xact_lock(hashtext('catatan_sinkron'));
  return null;
end $$;

create trigger antre_tulis before insert or update on public.catatan_sinkron
  for each statement execute function public.antre_tulis_sinkron();
create trigger kolom_server before insert or update on public.catatan_sinkron
  for each row execute function public.isi_kolom_server();

alter table public.catatan_sinkron enable row level security;
revoke all on public.catatan_sinkron from anon, authenticated;
grant select, insert, update on public.catatan_sinkron to authenticated;
create policy akun_aktif on public.catatan_sinkron to authenticated
  using (public.is_aktif()) with check (public.is_aktif());
revoke execute on function public.antre_tulis_sinkron()
  from public, anon, authenticated;
