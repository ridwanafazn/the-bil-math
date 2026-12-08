# The Bil Math

Aplikasi Android untuk guru Bimbel The Bil Math: catat absensi dan nilai satu kelas dari HP dalam kurang dari dua menit, lalu buat rapor PDF A4 untuk dicetak atau dikirim ke WhatsApp orang tua. Tetap jalan tanpa sinyal, dan data semua guru menyatu.

> Status: prototipe dengan data contoh, pengembangan dijeda 3 Desember 2026. Lihat [docs/HANDOFF.md](docs/HANDOFF.md).

## Untuk siapa

- **Guru / tentor**: isi absensi + nilai per kelas, evaluasi bulanan, kirim rapor.
- **Admin**: kelola siswa, kelas, guru, jadwal, kop laporan, cetak massal.
- **Orang tua**: menerima PDF (tidak perlu memasang aplikasi).

## Stack

| Bagian | Pilihan |
|---|---|
| Aplikasi | Flutter (Android), Riverpod, go_router |
| Data lokal | Drift (SQLite), offline-first |
| Server | Supabase: Auth, Postgres + RLS, RPC sinkron, Realtime, Edge Functions |
| File | Cloudinary (logo, tanda tangan, foto siswa) |
| Laporan | `pdf` + `printing`, dibuat di HP |
| Notifikasi | `flutter_local_notifications` |

Alasan setiap pilihan ada di [docs/TRD.md](docs/TRD.md).

## Dokumen

| Dokumen | Isi |
|---|---|
| [PRD](docs/PRD.md) | Masalah, pengguna, fitur, kriteria diterima |
| [TRD](docs/TRD.md) | Arsitektur, mesin sinkron, keamanan, PDF, izin Android |
| [ERD](docs/ERD.md) | Tabel, relasi, constraint, RLS |
| [Design](docs/DESIGN.md) | Warna, tipografi, gerak, komponen, wireframe, layout PDF |
| [Roadmap](docs/ROADMAP.md) | Fase F0–F6 dan definisi selesai |
| [Focus phase](docs/FOCUS-PHASE.md) | Daftar tugas fase yang sedang dikerjakan |
| [Handoff](docs/HANDOFF.md) | Status, keputusan, pertanyaan terbuka, langkah berikutnya |

## Struktur repo (rencana)

```
app/        proyek Flutter
supabase/   migrasi SQL, Edge Functions, tes RLS, seed
env/        konfigurasi per lingkungan (hanya example.json yang di-commit)
docs/       dokumen di atas
```

## Melihat prototipe (tanpa emulator)

```powershell
cd app; flutter run -d chrome
```

Isian absensi dan nilai disimpan di browser (atau di HP). Setelah mengubah tabel di `app/lib/db.dart`, buat ulang kodenya:

```powershell
cd app; dart run build_runner build
```

Untuk web, `app/web/sqlite3.wasm` dan `app/web/drift_worker.js` disalin dari paket `drift`. Salin ulang kalau versi `drift` dinaikkan.

## Menyambungkan login Supabase

Tanpa langkah ini aplikasi berjalan dalam mode data contoh.

1. Buat proyek di [supabase.com](https://supabase.com/dashboard).
2. Di Authentication, biarkan "Allow new users to sign up" mati sampai tabel database terpasang, lalu tambahkan akun pertama lewat Users → Add user.
3. Isi nama guru lewat SQL Editor (ganti emailnya):

```sql
update auth.users
set raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb)
  || '{"nama": "Fahmi Abdul Mughni S.Pd, M.Pd."}'::jsonb
where email = 'guru@contoh.com';
```

4. Salin berkas contoh, lalu isi Project URL dan anon (publishable) key. Jangan pakai service role key.

```powershell
Copy-Item env/example.json env/dev.json
```

5. Jalankan:

```powershell
cd app; flutter run -d chrome --dart-define-from-file=../env/dev.json
```

## Pendaftaran guru

Guru bisa mendaftar sendiri dari layar masuk. Akun baru belum bisa membaca data apa pun sampai diaktifkan.

1. Pasang tabel database dulu (bagian berikutnya). Baru setelah itu nyalakan "Allow new users to sign up" di Authentication.
2. Biarkan "Confirm email" menyala, dan isi Authentication → Emails → SMTP Settings dengan server surat Anda. Pengirim bawaan Supabase sangat dibatasi dan hanya untuk uji coba.
3. Authentication → Emails → Templates → **Confirm signup**: subject `Kode verifikasi The Bil Math`, isi pesan dari [`supabase/templates/konfirmasi.html`](supabase/templates/konfirmasi.html). Templat bawaan berisi tautan, bukan kode, jadi wajib diganti.
4. Authentication → Sign In / Providers → Email: panjang minimal kata sandi 8, syarat karakter "letters and digits", panjang kode email (Email OTP length) 6. Syarat simbol hanya diperiksa aplikasi, karena pilihan Supabase yang memuat simbol juga mewajibkan huruf besar dan kecil.
5. Admin menyetujui akun di aplikasi: buka tab Profil → **Persetujuan akun**. Tombol Setujui baru aktif setelah email pendaftar terverifikasi. Butuh migrasi `0002` (bagian berikutnya).

Alur pendaftar: daftar di aplikasi → buka email di perangkat mana pun → ketik kodenya di aplikasi → menunggu admin. Kalau aplikasi keburu ditutup, masuk lagi lalu ketuk **Masukkan kode verifikasi**.

Aturan kata sandi di aplikasi: minimal 8 karakter, berisi huruf, angka, dan simbol (`app/lib/validasi.dart`).

### Pengirim email lewat Brevo

Aplikasi tidak butuh variabel `env` tambahan: kredensial SMTP disimpan di Supabase, bukan di aplikasi.

1. Di Brevo, tambahkan dan verifikasi domain (DKIM dan DMARC di DNS), lalu buat sender, mis. `no-reply@domainanda`.
2. Brevo → SMTP & API → SMTP: catat login SMTP dan buat **SMTP key** (bukan API key).
3. Supabase → Authentication → Emails → SMTP Settings, nyalakan custom SMTP:

| Kolom | Isi |
|---|---|
| Sender email | alamat sender yang sudah diverifikasi |
| Sender name | The Bil Math |
| Host | `smtp-relay.brevo.com` |
| Port | `587` |
| Username | login SMTP dari Brevo |
| Password | SMTP key |

## Memasang tabel database

Lakukan setelah login tersambung.

1. Di dashboard Supabase buka SQL Editor, tempel seluruh isi [`supabase/migrations/0001_skema_awal.sql`](supabase/migrations/0001_skema_awal.sql), lalu Run. Cukup sekali. Salin berkas ke clipboard:

```powershell
Get-Content supabase/migrations/0001_skema_awal.sql -Raw -Encoding utf8 | Set-Clipboard
```

2. Jadikan akun Anda admin yang aktif (ganti emailnya):

```sql
update public.profiles
set peran = 'admin', aktif = true
where id = (select id from auth.users where email = 'guru@contoh.com');
```

Akun baru selalu belum aktif dan tidak bisa membaca data apa pun sampai `aktif = true`.

3. Jalankan [`supabase/migrations/0002_akun_menunggu.sql`](supabase/migrations/0002_akun_menunggu.sql) dengan cara yang sama (dipakai layar Persetujuan akun):

```powershell
Get-Content supabase/migrations/0002_akun_menunggu.sql -Raw -Encoding utf8 | Set-Clipboard
```

4. Jalankan [`supabase/migrations/0003_sinkron_dan_private.sql`](supabase/migrations/0003_sinkron_dan_private.sql) dengan cara yang sama (dipakai sinkron):

```powershell
Get-Content supabase/migrations/0003_sinkron_dan_private.sql -Raw -Encoding utf8 | Set-Clipboard
```

5. Jalankan [`supabase/migrations/0004_kelas_dan_pemisahan.sql`](supabase/migrations/0004_kelas_dan_pemisahan.sql) dengan cara yang sama (kelas diatur admin, data dipisah per kelas). Setelah itu kosongkan dokumen contoh yang lama, karena tidak punya `kelas_id`:

```powershell
Get-Content supabase/migrations/0004_kelas_dan_pemisahan.sql -Raw -Encoding utf8 | Set-Clipboard
```

```sql
truncate table public.catatan_sinkron;
```

6. Jalankan [`supabase/migrations/0005_guru_kelola_kelas.sql`](supabase/migrations/0005_guru_kelola_kelas.sql) dengan cara yang sama (guru membuat, mengubah, dan mengarsipkan kelasnya sendiri). Tidak perlu mengosongkan data.

```powershell
Get-Content supabase/migrations/0005_guru_kelola_kelas.sql -Raw -Encoding utf8 | Set-Clipboard
```

7. Setiap akun membuat kelasnya di aplikasi: tab Profil → **Kelola kelas**. Guru hanya melihat kelas buatannya dan kelas yang ditugaskan admin. Admin melihat semua kelas dan menugaskan guru.

Folder `supabase/uji/` hanya untuk uji di komputer (butuh `initdb`, `pg_ctl`, `psql` di PATH). Jangan dijalankan di Supabase.

```powershell
bash supabase/uji/jalankan.sh
```

## Membuat APK

```powershell
cd app; flutter build apk --release --dart-define-from-file=../env/dev.json
```

Hasilnya `app/build/app/outputs/flutter-apk/app-release.apk`. Masih memakai kunci debug, jadi hanya untuk uji coba.

Pasang ke HP yang tersambung USB. `-r` memperbarui tanpa menghapus data (`flutter install` mencopot dulu, jadi datanya hilang):

```powershell
adb install -r app/build/app/outputs/flutter-apk/app-release.apk
```

## Menjalankan (setelah F0)

Kebutuhan: Flutter stabil, Android Studio + emulator, Docker, [Supabase CLI](https://supabase.com/docs/guides/cli).

```powershell
supabase start
```

```powershell
supabase db reset
```

```powershell
Copy-Item env/example.json env/dev.json
```

Isi `env/dev.json` dengan URL dan anon key dari `supabase status`, lalu:

```powershell
cd app; flutter run --dart-define-from-file=../env/dev.json
```

Tes:

```powershell
cd app; flutter test
```

```powershell
supabase test db
```

Akun uji ada di `supabase/seed.sql`.

## Lisensi

MIT. Lihat berkas lisensi di root repo.
