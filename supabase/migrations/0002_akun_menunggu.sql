-- Daftar akun yang menunggu persetujuan, lengkap dengan email dan status
-- verifikasinya. auth.users tidak bisa dibaca dari aplikasi, jadi lewat fungsi
-- ini; selain admin selalu mendapat nol baris.
create function public.akun_menunggu()
returns table (id uuid, nama text, email text, terverifikasi boolean, dibuat timestamptz)
language sql stable security definer set search_path = '' as $$
  select p.id, p.nama, u.email::text, u.email_confirmed_at is not null, p.created_at
  from public.profiles p
  join auth.users u on u.id = p.id
  where public.is_admin() and not p.aktif and p.deleted_at is null
  order by p.created_at
$$;

revoke execute on function public.akun_menunggu() from public, anon;
grant execute on function public.akun_menunggu() to authenticated;
