-- Hanya untuk uji di Postgres biasa. JANGAN dijalankan di Supabase.
-- Meniru bagian Supabase yang dipakai migrasi.
create role anon nologin;
create role authenticated nologin;
create schema auth;
create table auth.users (
  id uuid primary key default gen_random_uuid(),
  email text,
  raw_user_meta_data jsonb,
  email_confirmed_at timestamptz
);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
grant usage on schema auth, public to anon, authenticated;
grant execute on function auth.uid() to anon, authenticated;
-- Supabase memberi hak penuh ke tabel baru; migrasi harus mencabutnya sendiri.
alter default privileges in schema public grant all on tables to anon, authenticated;
alter default privileges in schema public grant all on sequences to anon, authenticated;

-- Satu akun yang sudah ada sebelum migrasi.
insert into auth.users (id, email) values
  ('aaaaaaaa-0000-0000-0000-000000000000', 'lama@contoh.com');
