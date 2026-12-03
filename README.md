# The Bil Math

Aplikasi Android untuk guru Bimbel The Bil Math: catat absensi dan nilai satu kelas dari HP dalam kurang dari dua menit, lalu buat rapor PDF A4 untuk dicetak atau dikirim ke WhatsApp orang tua. Tetap jalan tanpa sinyal, dan data semua guru menyatu.

> Status: perencanaan selesai, pengembangan mulai dari fase F0. Lihat [docs/HANDOFF.md](docs/HANDOFF.md).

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
