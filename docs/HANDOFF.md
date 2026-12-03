# Handoff — The Bil Math

Terakhir diperbarui: 3 Desember 2026

## Status saat ini

- Fase: **prototipe aplikasi dengan data contoh.** Belum ada sinkron ke server.
- Repo berisi dokumen, `app/` (Flutter), `supabase/`, dan `LISENCE` (perlu diganti nama jadi `LICENSE`).
- `app/` berisi prototipe (Beranda, Input harian, Cetak) dengan data contoh, di branch `main`. Empat laporan A4 sudah jadi PDF sungguhan yang bisa dipratinjau, dicetak, dan dibagikan, tetapi isinya data contoh, bukan hasil input hari itu.
- Penyimpanan di HP sudah ada (Drift, `app/lib/db.dart`): kelas dan siswa contoh, isian harian, dan draf bertahan setelah aplikasi ditutup. Belum disinkron ke server.
- Pendaftaran guru terbuka dengan SMTP Brevo; email konfirmasi sudah sampai (3 Desember 2026). Pengirim Gmail ditulis ulang Brevo menjadi `...@brevosend.com` sampai ada domain sendiri.
- Daftar memeriksa nama, email, dan kata sandi; masuk sebelum verifikasi diberi tahu dan bisa kirim ulang; admin menyetujui di layar Persetujuan akun. Verifikasi email memakai kode angka yang diketik di aplikasi (tanpa tautan atau deep link). Belum diuji di HP: layar kode dan layar persetujuan.
- `0002_akun_menunggu.sql` sudah dijalankan (dicek 3 Desember 2026). Menunggu pemilik: ganti templat "Confirm signup" dengan `supabase/templates/konfirmasi.html`, atur aturan kata sandi di Supabase ([README](../README.md#pendaftaran-guru)).
- Splash dan login Supabase (email + kata sandi) sudah dibuat. Login sudah berhasil dicoba pemilik proyek di web (3 Desember 2026) dengan proyek Supabase cloud. Langkahnya di [README](../README.md#menyambungkan-login-supabase).
- Pengembangan sekarang di Samsung A35 (`flutter run`, 3 Desember 2026): aplikasi terpasang dan layar masuk tampil benar. Alur lain belum diuji di HP.
- Tanda "Satu dan Nol" dipakai di ikon Android, splash (animasi rakit), layar akun, beranda, dan kop PDF (3 Desember 2026, menunggu persetujuan). A35 terakhir dipasang mode profile. Riverpod di TRD belum dipakai; state masih `ValueNotifier`. Font Gojek (Maison Neue) berbayar; Penggantinya Figtree (disetujui, sudah terpasang).
- Fitur dari PRD klien sudah bisa dicoba dengan data dummy (12 kelas, 4 jenjang): data siswa (cari, saring jenjang, biodata, tambah), evaluasi berkala dengan kalimat siap ketuk, pilih tanggal/mapel/materi saat input, kop surat, dan laporan PDF yang membaca data tersebut (rapor: nilai masih contoh). Biodata, evaluasi, dan pengaturan disimpan sebagai JSON di tabel draf (`shortcut:` di `app/lib/db.dart`).
- Belum ada: kelola guru dan penugasan kelas, saring laporan per rentang tanggal, kirim langsung ke nomor WhatsApp, sinkron ke server.
- Navigasi bawah melayang (Hari ini, Cetak, Profil). Halaman Profil: semua akun bisa ubah nama (tabel `profiles` dan data akun); email dan kata sandi belum. Keterangan "data di perangkat ini saja" ada di Profil, bukan lagi di kepala beranda.
- Jenjang kelima **Private**, kalender riwayat dan jadwal contoh, hapus siswa, dan navigasi dengan latar buram sudah ada. Logo saat ini dianggap final. Alamat dan nama pimpinan sudah jadi bawaan kop; nomor kontak masih contoh.
- Sinkron contoh: tombol di beranda dan Profil, otomatis tiap menit dan saat aplikasi dibuka kembali. Memakai satu tabel dokumen `catatan_sinkron` (`supabase/migrations/0003_sinkron_dan_private.sql`, **belum dijalankan di server**). Semua akun aktif berbagi data; pembatasan per kelas belum ada. Pindah ke tabel relasional di ERD sebelum dipakai sungguhan.
- Gaya teks: jangan pakai tanda kurung, `&`, atau `/` di teks yang dilihat pengguna.
- Kerja langsung di `main`, tanpa branch lain (permintaan pemilik proyek, 3 Desember 2026). Urutan tugas lanjutan ada di [ROADMAP](ROADMAP.md#urutan-lanjutan-dari-kondisi-sekarang).
- Supabase CLI terpasang sebagai dev dependency (`package.json`). Proyek Supabase baru dipakai untuk Auth (`supabase/migrations/0001_skema_awal.sql` sudah dijalankan di proyek cloud: 13 tabel, akun pemilik jadi admin aktif, akses tanpa login ditolak. Aplikasi belum membaca atau menulis tabel itu); Cloudinary belum dibuat.

## Asal-usul

Pemilik bimbel meminta aplikasi laporan nilai yang sederhana untuk guru ("di Excel mah rieut kudu buka laptop"), berbentuk APK supaya bisa dipakai guru lain, dan laporannya bisa dicetak sebagai PDF. Draf awal: `PRD_Aplikasi_Bimbel_The_Bil_Math-v2.docx` (di luar repo). [PRD.md](PRD.md) v3.0 menggantikannya; bagian "Perubahan dari PRD v2" mencatat apa saja yang berbeda.

## Keputusan yang sudah dikunci

| Keputusan | Alasan |
|---|---|
| Flutter, Android saja | Semua guru pakai Android; satu basis kode, PDF lokal stabil |
| Drift (SQLite) lokal, offline-first | Sinyal di ruang kelas tidak bisa diandalkan |
| Sinkron dua arah ke Supabase, dibuat sendiri (bukan PowerSync) | Data kecil, gratis, kontrol penuh; tetap mendukung banyak guru |
| Cursor sinkron = `server_seq` dari server, tulis diserialkan advisory lock | Jam HP tidak bisa dipercaya; mencegah baris terlewat |
| Hapus lunak di semua tabel | Supaya penghapusan ikut tersinkron |
| Pertemuan dipecah `sesi` + `sesi_siswa`, unique per kelas/tanggal/mapel/jam | Dua guru di kelas sama tidak membuat data ganda |
| NIS dibuat server | Tidak bentrok saat beberapa HP offline |
| Cloudinary untuk logo, tanda tangan, foto; upload ditandatangani Edge Function | Permintaan pemilik proyek; API secret tidak masuk APK |
| WhatsApp lewat intent tidak resmi → share sheet, plus tombol `wa.me` | WhatsApp tidak punya cara resmi melampirkan file ke nomor tertentu |
| Notifikasi lokal inexact, FCM ditunda | Cukup untuk v1, tanpa izin exact alarm |
| Ikon Lucide, keypad sendiri di panel bawah | Desain mobile dibuat sendiri |
| Palet dingin (3 Des 2026, menggantikan Hijau Papan Tulis); huruf Figtree sebagai pengganti huruf Gojek | Permintaan pemilik proyek |
| Supabase cloud (supabase.com) untuk login | Pilihan pemilik proyek; bisa dipakai dari HP mana saja |
| Selama pengembangan memakai data dummy; guru contoh Fahmi Abdul Mughni S.Pd, M.Pd. | Permintaan pemilik proyek |
| Pratinjau lewat Flutter web, tanpa emulator | Permintaan pemilik proyek |
| Dokumen di repo sebagai Markdown | Ikut versi git, terbaca agen berikutnya |

## Pertanyaan untuk pemilik bimbel

Jawaban diperlukan paling lambat sebelum F1 (pengaturan kop) dan F4 (PDF).

1. Logo resmi The Bil Math (file PNG/SVG)? Kalau belum ada, pakai monogram sementara di [DESIGN §9](DESIGN.md#9-identitas).
2. Alamat lengkap, nomor telepon/WA bimbel, Instagram, dan kota untuk baris tanggal tanda tangan.
3. Nama pimpinan yang tercetak di rapor. Tanda tangan berupa gambar atau cukup nama?
4. Ambang predikat: setuju A ≥ 85, B ≥ 70, C ≥ 55? Perlu D?
5. Tanggal mulai semester ganjil dan genap versi bimbel (ikut sekolah atau sendiri)?
6. Berapa guru, berapa kelas, dan kira-kira berapa siswa per jenjang saat ini?
7. Merek dan versi Android HP guru (untuk HP uji kelas bawah).
8. Printer yang dipakai di bimbel (merek/tipe, Wi-Fi atau USB)?
9. Apakah guru boleh mengubah data siswa, atau hanya admin? (Saat ini: hanya admin.)
10. Mapel apa saja yang benar-benar diajar per jenjang (untuk seed awal)?
11. Domain untuk `applicationId` (saat ini `id.thebilmath.app`)?

## Risiko yang perlu diawasi

- **Intent WhatsApp tidak resmi** bisa berhenti bekerja setelah WhatsApp update. Share sheet selalu jadi cadangan, jadi fitur tidak hilang.
- **HP guru sangat lama (Android 8, RAM 2 GB)**: cetak satu kelas bisa lebih dari 60 detik. Ukur di F4, turunkan resolusi gambar kalau perlu.
- **Konflik edit**: "yang terakhir sampai menang". Jarang terjadi di bimbel, tapi tercatat di `sync_conflicts` supaya bisa ditelusuri admin.
- **Free tier Supabase**: proyek gratis bisa dijeda kalau tidak aktif seminggu. Pemakaian harian guru membuatnya tetap aktif; pertimbangkan paket berbayar kalau sudah produksi.

## Langkah pertama untuk dev/agen berikutnya

1. Baca [PRD](PRD.md) → [TRD](TRD.md) → [ERD](ERD.md) → [DESIGN](DESIGN.md) (±30 menit).
2. Buka [FOCUS-PHASE.md](FOCUS-PHASE.md), mulai dari T0.1.
3. Siapkan: Flutter stabil, Android Studio + emulator API 34+, Docker (untuk `supabase start`), Supabase CLI, akun Cloudinary (cloud name saja dulu).
4. Commit langsung di `main` dalam potongan kecil, update centang di FOCUS-PHASE dan bagian "Status saat ini" di file ini.
