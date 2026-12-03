# Focus phase — F0 Fondasi (+ pembuka F1)

Status: **tidak dipakai sebagai urutan kerja.** Prototipe sudah dibuat dengan urutan lain; ikuti [tabel urutan lanjutan](ROADMAP.md#urutan-lanjutan-dari-kondisi-sekarang) dan lihat [HANDOFF](HANDOFF.md#status-saat-ini). Daftar di bawah disimpan sebagai rincian rencana awal.

Aturan main:
- Kerjakan berurutan. Satu tugas = satu commit (atau PR kecil).
- Jangan mulai F1 sebelum semua "Selesai jika" F0 terpenuhi ([Roadmap](ROADMAP.md#f0--fondasi)).
- Kalau menemukan keputusan baru, tulis di [HANDOFF.md](HANDOFF.md#keputusan-yang-sudah-dikunci).

## F0

### T0.1 Repo dan tooling
- [ ] `.gitignore` (Flutter, Android, `env/*.json` kecuali `example.json`, `supabase/.temp`).
- [ ] Ganti nama `LISENCE` → `LICENSE`.
- [ ] `env/example.json` berisi `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `CLOUDINARY_CLOUD_NAME` (nilai kosong).

**Cek:** `git status` bersih setelah `flutter create`, tidak ada file rahasia ter-track.

### T0.2 Proyek Flutter
- [ ] `flutter create --org id.thebilmath --project-name the_bil_math --platforms android app`
- [ ] `minSdk 26`, `applicationId id.thebilmath.app`, label "The Bil Math".
- [ ] Tambah paket dari [TRD §2](TRD.md#2-stack). Lint: `flutter_lints` + aturan ketat (`prefer_const`, `always_declare_return_types`, `avoid_print`).
- [ ] Struktur folder `lib/` sesuai [TRD §3](TRD.md#3-struktur-folder) (folder kosong diberi `.gitkeep`).

**Cek:** `flutter analyze` bersih, `flutter run` tampil layar kosong di emulator.

### T0.3 Tema
- [ ] `app/lib/app/theme/tokens.dart`: warna, radius, spasi, bayangan, durasi dari [DESIGN §2–5](DESIGN.md#2-warna).
- [ ] `text.dart`: skala teks dengan Figtree sesuai [DESIGN §3](DESIGN.md#3-tipografi). Mulai dari `app/lib/theme.dart` milik prototipe.
- [ ] `theme.dart`: `ThemeData` Material 3 yang mematikan efek bawaan yang tidak sesuai (tanpa riak, transisi iOS, tanpa tint elevasi Material 3).
- [ ] Halaman katalog debug (`/dev/katalog`) menampilkan semua token dan komponen.

**Cek:** screenshot katalog cocok dengan DESIGN; tidak ada warna hardcode di luar `tokens.dart` (`grep -r "Color(0x" lib/ | grep -v tokens.dart` kosong).

### T0.4 Komponen dasar
- [ ] `PrimaryButton`, `SecondaryButton`, `TextInput`, `AppCard`, `SyncBadge` (status dummy), `EmptyState`, `SectionLabel` di `app/lib/ui/`.
- [ ] Widget test untuk keadaan nonaktif dan fokus.

**Cek:** `flutter test` hijau; katalog menampilkan semua komponen.

> Sudah dikerjakan di luar urutan: database lokal Drift untuk Input Harian (`app/lib/db.dart`: `kelas`, `siswa`, `sesi`, `sesi_siswa`, `draft_sesi`). Kolom sinkron, `outbox`, dan `sync_cursor` menyusul di tahap sinkron (naikkan `schemaVersion`).

### T0.5 Supabase lokal + migrasi
Sebagian sudah: `supabase/migrations/0001_skema_awal.sql` menggabungkan enum, tabel, `server_seq`, NIS, dan RLS (pengganti `0001`-`0004` di bawah), diuji lewat `bash supabase/uji/jalankan.sh` tanpa Docker. Belum: tabel antrean sinkron, `seed.sql`, pgTAP.

- [ ] `supabase init`, `supabase start` (Docker).
- [ ] `supabase/migrations/0001_enums.sql`: `peran`, `jenjang`, `peran_kelas`, `jk`, `status_siswa`, `hadir`, `jenis_periode`, `kolom_tag`.
- [ ] `0002_tables.sql`: semua tabel di [ERD](ERD.md) + kolom standar + constraint + index.
- [ ] `0003_sync.sql`: sequence `sync_seq`, trigger `server_seq`, `change_log`, `sync_applied_ops`, `sync_conflicts`, `nis_counter` + trigger NIS.
- [ ] `0004_rls.sql`: `is_admin()`, `kelas_saya()`, semua kebijakan [ERD §RLS](ERD.md#kebijakan-rls), view `guru_publik`.
- [ ] `seed.sql`: 1 admin, 2 guru, 4 kelas (satu per jenjang), 20 siswa, mapel bawaan, quick tags, 1 baris pengaturan.

**Cek:** `supabase db reset` sukses; `supabase db lint` bersih.

### T0.6 Uji RLS (pgTAP)
- [ ] `supabase/tests/rls_siswa.sql`: guru A tidak melihat siswa kelas guru B; admin melihat semua.
- [ ] `rls_sesi.sql`: guru tidak bisa ubah `sesi_siswa` lebih dari 7 hari.
- [ ] `nis.sql`: NIS terisi otomatis dan berurutan per tahun.

**Cek:** `supabase test db` hijau.

### T0.7 Skema Drift
- [ ] `app/lib/core/db/tables/*.dart` mencerminkan ERD (+ `outbox`, `sync_cursor`, `draft_sesi`, `asset_cache`).
- [ ] `database.dart` dengan `schemaVersion = 1`, simpan snapshot skema (`drift_dev schema dump`).
- [ ] Repository dasar `BaseRepo.write()` yang mengubah baris **dan** menambah outbox dalam satu transaksi.

**Cek:** test in-memory: setiap `write()` menghasilkan tepat satu entri outbox; soft delete mengisi `deleted_at`.

### T0.8 Login
- [ ] Bootstrap Supabase dari `--dart-define-from-file`.
- [ ] Layar Login (email, kata sandi, tombol Masuk, "Lupa sandi? Hubungi admin."), pesan error dalam Bahasa Indonesia.
- [ ] `go_router` redirect: belum login → `/login`; admin/guru → `/beranda`.
- [ ] Layar Akun: nama, peran, tombol Keluar (menolak kalau outbox tidak kosong).

**Cek:** login dengan akun seed di emulator; tutup-buka aplikasi dalam mode pesawat tetap masuk.

### T0.9 CI
- [ ] `.github/workflows/ci.yml`: `flutter analyze`, `dart format --set-exit-if-changed`, `flutter test`, `supabase db lint`, `supabase test db`.

**Cek:** CI hijau di PR pertama.

## Pembuka F1 (setelah F0 selesai)

### T1.1 RPC `sync_push`
- [ ] `0005_sync_push.sql`: advisory lock, idempotensi, upsert/soft delete, `base_seq` → `sync_conflicts`, gabung sesi + `id_remap`.
- [ ] pgTAP: op dikirim dua kali hanya diterapkan sekali; dua sesi kembar → satu, remap benar.

### T1.2 `SyncEngine` di HP
- [ ] `RemoteApi` (antarmuka) + implementasi Supabase + `FakeRemoteApi` untuk test.
- [ ] Push batch 200, terapkan remap, tandai gagal.
- [ ] Pull per tabel urut induk → anak, lewati baris yang masih di outbox.
- [ ] Pemicu: debounce 2 s, resume, koneksi kembali, `workmanager` 15 menit, colekan Realtime.

**Cek:** test dengan `FakeRemoteApi` untuk semua skenario di [TRD §5](TRD.md#5-mesin-sinkron); uji manual dua emulator.
