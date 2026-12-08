-- Guru mengelola kelasnya sendiri: membuat, mengubah, dan mengarsipkan.
-- Jalankan sekali di SQL Editor Supabase, setelah 0001 sampai 0004.
-- Admin tetap boleh semuanya, termasuk menugaskan guru lain ke sebuah kelas.

-- ---------------------------------------------------------------- pembuat

-- Kelas lama tidak punya pembuat (null): hanya admin yang boleh mengarsipkannya.
alter table public.kelas
  add column dibuat_oleh uuid references public.profiles (id)
    default auth.uid();

-- Nama kelas unik per pembuat, bukan seluruh server: dua guru boleh sama-sama
-- punya "Kelas 5 Sore", dan nama kelas guru lain tidak bocor lewat galat.
drop index public.kelas_nama_aktif;
create unique index kelas_nama_aktif
  on public.kelas (dibuat_oleh, lower(btrim(nama)))
  where deleted_at is null;

-- ---------------------------------------------------------------- membuat

-- Membuat kelas dan menugaskan pembuatnya dalam satu langkah, supaya tidak ada
-- kelas yatim. Admin tidak ikut menjadi pengampu: admin sudah melihat semua.
create function public.buat_kelas(
  p_nama text,
  p_jenjang public.jenjang,
  p_tingkat smallint,
  p_mapel text,
  p_materi text,
  p_hari smallint[],
  p_jam text
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare baru uuid;
begin
  if not public.is_aktif() then
    raise exception 'Akun belum aktif' using errcode = '42501';
  end if;
  insert into public.kelas
    (nama, jenjang, tingkat, mapel, materi, hari, jam_mulai, dibuat_oleh)
  values
    (p_nama, p_jenjang, p_tingkat, p_mapel, p_materi, p_hari, p_jam, auth.uid())
  returning id into baru;
  if not public.is_admin() then
    insert into public.kelas_guru (kelas_id, guru_id) values (baru, auth.uid());
  end if;
  return baru;
end $$;

revoke execute on function public.buat_kelas(
  text, public.jenjang, smallint, text, text, smallint[], text) from public, anon;
grant execute on function public.buat_kelas(
  text, public.jenjang, smallint, text, text, smallint[], text) to authenticated;

-- ---------------------------------------------------------------- mengubah

-- Guru pengampu boleh mengubah data kelasnya. Policy hanya memeriksa kelas
-- lama; pagar kolomnya ada di trigger di bawah.
create policy guru_ubah on public.kelas for update to authenticated
  using (id in (select public.kelas_saya()))
  with check (true);

-- Guru tidak boleh memindahkan kepemilikan, mengganti id, atau mengarsipkan
-- kelas yang bukan buatannya. Admin dan perintah tanpa login (migrasi) bebas.
create function public.jaga_kelas() returns trigger
language plpgsql set search_path = '' as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    if new.id is distinct from old.id
       or new.dibuat_oleh is distinct from old.dibuat_oleh then
      raise exception 'Pembuat kelas tidak bisa diubah' using errcode = '42501';
    end if;
    if new.deleted_at is distinct from old.deleted_at
       and old.dibuat_oleh is distinct from auth.uid() then
      raise exception 'Hanya pembuat kelas atau admin yang boleh mengarsipkan'
        using errcode = '42501';
    end if;
  end if;
  return new;
end $$;

create trigger jaga_kelas before update on public.kelas
  for each row execute function public.jaga_kelas();
