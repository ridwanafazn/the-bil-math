# Roadmap — The Bil Math

## Urutan lanjutan dari kondisi sekarang

Per 8 Desember 2026 prototipe sudah punya hampir semua layar PRD klien dan sinkron tahap contoh, tetapi isinya data contoh. Pengembangan sedang dijeda. Urutan yang disarankan saat dilanjutkan:

| No | Tugas | Memenuhi PRD klien |
|---|---|---|
| 0 | Uji sinkron dua perangkat dan kirim otomatis di HP; kumpulkan nomor kontak, ambang predikat, daftar kelas, guru, dan mapel | Prasyarat |
| 1 | Rapor dan rekap kehadiran dihitung dari input harian: predikat, rata-rata kelas, grafik tren, matriks per tanggal, filter mingguan, bulanan, semester, rentang tanggal | §4 laporan 2 dan 3 |
| 2 | Data induk di server dan layar admin: guru, kelas, mapel, jadwal, penugasan guru. **Kelas dan penugasan guru sudah selesai** (8 Des 2026, `0004` dan `0005`; guru mengelola kelasnya sendiri); sisanya kelola guru, mapel, dan jadwal per mapel | §2B, modul 2 |
| 3 | Pindahkan sinkron contoh ke tabel siswa, sesi, nilai, dan evaluasi. **Guru hanya melihat kelasnya sudah jalan** lewat `kelas_id` di `catatan_sinkron`; sisanya pindah ke tabel relasional | §2, offline persistence |
| 4 | Pusat cetak lengkap: simpan PDF ke HP, cetak massal satu kelas dengan progres, kirim ke WhatsApp orang tua | §4, empat tombol aksi |
| 5 | Kop surat dengan logo, tanda tangan, kelola kalimat siap ketuk | §2B, modul 4 |
| 6 | Ubah email dan kata sandi, lupa kata sandi | Di luar PRD klien |
| 7 | Notifikasi pengingat | Di luar PRD klien |
| 8 | Uji lapangan 2 sampai 3 guru, kunci tanda tangan rilis, APK per jenis prosesor supaya lebih kecil | Rilis |

Fase F0 sampai F6 di bawah adalah rincian rencana awal; tabel ini yang menentukan urutan kerja.

## Fase

Fase berurutan. Satu fase selesai kalau semua poin "Selesai jika" terpenuhi, bukan kalau waktunya habis. Perkiraan durasi untuk satu developer yang dibantu agen.

Fase aktif: **F0** → rincian tugas di [FOCUS-PHASE.md](FOCUS-PHASE.md).

| Fase | Inti | Perkiraan |
|---|---|---|
| [F0](#f0--fondasi) | Fondasi proyek, tema, skema, login | 1 minggu |
| [F1](#f1--data-induk--sinkron) | Data induk + mesin sinkron | 2 minggu |
| [F2](#f2--input-harian) | Input absensi + nilai massal | 1 minggu |
| [F3](#f3--evaluasi) | Evaluasi berkala + quick tags | 1 minggu |
| [F4](#f4--pusat-cetak) | 4 laporan PDF, cetak, simpan, WhatsApp | 1,5 minggu |
| [F5](#f5--notifikasi--izin) | Notifikasi lokal + alur izin | 0,5 minggu |
| [F6](#f6--uji-lapangan-dan-rilis) | Uji lapangan, perbaikan, rilis | 1–2 minggu |

## F0 — Fondasi

**Tujuan:** proyek bisa dibangun, terlihat seperti The Bil Math, dan guru bisa login.

- Proyek Flutter di `app/`, struktur folder sesuai [TRD §3](TRD.md#3-struktur-folder), lint ketat.
- Tema: token warna, tipografi, radius, bayangan dari [DESIGN](DESIGN.md) di `app/lib/app/theme/`.
- Komponen dasar: tombol, input, kartu, SyncBadge (dummy), EmptyState.
- Proyek Supabase (dev), migrasi awal semua tabel di [ERD](ERD.md) + trigger `server_seq` + RLS + pgTAP.
- Skema Drift yang sama + `outbox`, `sync_cursor`.
- Login, sesi tersimpan, redirect per peran, layar Akun dengan tombol keluar.
- CI berjalan.

**Selesai jika:** APK debug bisa login dengan akun guru seed, beranda kosong tampil dengan tema yang benar, `flutter test` dan `supabase test db` hijau di CI.

## F1 — Data induk + sinkron

**Tujuan:** admin bisa mengisi data, dan semua HP melihat data yang sama.

- `SyncEngine`: outbox, `sync_push`, pull per cursor, colekan Realtime, retry, layar Sinkron.
- Edge Function `create_guru` (buat akun, reset sandi).
- Admin: kelola guru, kelas (+ guru pengampu/wali), mapel, jadwal mingguan.
- Data siswa: daftar, cari, saring, tambah/ubah/hapus lunak, NIS dari server.
- Pengaturan: kop, penandatangan, ambang predikat, templat WA. Upload logo/ttd lewat `cloudinary_sign` + cache lokal.
- Seed mapel bawaan per jenjang dan quick tags.

**Selesai jika:** dua HP (admin + guru) online: siswa baru di HP admin muncul di HP guru dalam ±10 detik; dibuat offline di HP admin lalu online, juga muncul; guru tidak melihat siswa kelas lain (dibuktikan pgTAP + manual).

## F2 — Input harian

**Tujuan:** guru mencatat satu kelas dalam kurang dari 2 menit.

- Beranda: jadwal hari ini (dari `jadwal`), status sudah/belum diisi, pintasan jenjang, ringkasan.
- Layar Input Harian lengkap: pilih kelas/tanggal/mapel/materi, baris siswa, panel kehadiran + keypad, catatan, "Nilai sama".
- Draf otomatis, peringatan keluar, gabung sesi milik guru lain (id remap), batas ubah 7 hari.
- Riwayat pertemuan per kelas.

**Selesai jika:** uji internal: kelas 30 siswa diisi < 2 menit; mode pesawat → isi → online → data ada di server; dua guru mengisi kelas yang sama offline → satu sesi di server.

## F3 — Evaluasi

**Tujuan:** evaluasi bulanan satu kelas bisa diselesaikan dalam satu duduk.

- Periode bulanan otomatis, semester dari pengaturan.
- Layar Evaluasi: RatingDots, tiga kolom teks, quick tags, saran nilai dari kehadiran, "Simpan & lanjut".
- Daftar progres siswa sudah/belum dievaluasi per periode.
- Admin: kelola quick tags.

**Selesai jika:** evaluasi 30 siswa bisa diisi berurutan tanpa kembali ke daftar; data tersinkron.

## F4 — Pusat cetak

**Tujuan:** semua laporan di PRD bisa dicetak dan dikirim.

- Komponen PDF bersama (kop, identitas, tanda tangan, footer) + font TTF tertanam. Tata letak awal sudah ada di prototipe (`app/lib/pdf/laporan.dart`).
- Rapor nilai (dengan rata-rata kelas, predikat, grafik tren), laporan perkembangan, rekap kehadiran (per kelas + per siswa), buku induk (landscape).
- Pratinjau, cetak (Android Print), simpan ke Download, cetak satu kelas di isolate dengan progres dan batal, file gabungan.
- Kirim ke WhatsApp (intent → share sheet), tombol "Buka chat".
- Golden test tata letak.

**Selesai jika:** keempat laporan tercetak rapi di printer bimbel pada A4; rapor satu siswa < 3 detik; satu kelas 30 siswa < 60 detik di HP uji kelas bawah; berjalan tanpa internet.

## F5 — Notifikasi & izin

**Tujuan:** guru diingatkan pada saat yang tepat, tanpa merasa diganggu.

- Kanal notifikasi, `NotifScheduler.rebuild()`, pembatalan otomatis "belum diisi".
- Pengingat evaluasi, peringatan data belum terkirim > 24 jam, notifikasi PDF selesai.
- Alur minta izin kontekstual, kartu "Pengingat mati", pengaturan per jenis notifikasi.

**Selesai jika:** semua notifikasi di [PRD §6.8](PRD.md#68-notifikasi) muncul di HP uji (Android 13+ dan Android 8/9), tidak muncul kalau sudah diisi guru lain, tetap jalan setelah HP dinyalakan ulang.

## F6 — Uji lapangan dan rilis

**Tujuan:** aplikasi dipakai sungguhan dan menggantikan Excel.

- APK pilot ke 2–3 guru selama 1 minggu. Catat waktu input, keluhan, dan error.
- Perbaikan dari hasil uji.
- Ikon, splash, nama aplikasi final; layar Tentang + changelog.
- Rilis APK untuk semua guru, lalu Play Console (internal testing).
- Panduan singkat 1 halaman untuk guru (PDF, dibuat dari aplikasi).

**Selesai jika:** target [PRD §2](PRD.md#2-tujuan) tercapai di HP guru sungguhan; tidak ada crash selama satu minggu pilot.

## Nanti (setelah v1)

- Push notification (FCM) untuk pengumuman admin dan siswa baru di kelas.
- Mode gelap.
- Ekspor/impor Excel (pindahan data lama).
- Kunci aplikasi dengan PIN.
- Dashboard admin: tren kehadiran dan nilai per kelas.
- Versi web ringan untuk admin di laptop.
- Portal orang tua (hanya kalau pemilik memang butuh).
