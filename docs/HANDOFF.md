# Handoff — The Bil Math

Terakhir diperbarui: 3 Desember 2026

## Status saat ini

Pengembangan dijeda 3 Desember 2026 atas permintaan pemilik proyek. Aplikasi masih **prototipe dengan data contoh**, kerja langsung di `main`.

### Yang sudah jalan

- Splash, masuk, daftar dengan kode email, menunggu persetujuan, persetujuan akun oleh admin.
- Beranda, input harian dengan draf otomatis, pilih tanggal, mapel, dan materi.
- Kalender: riwayat pertemuan tersimpan dan jadwal ke depan.
- Data siswa untuk guru dan admin: cari, saring jenjang, tambah, ubah, hapus lunak.
- Evaluasi berkala dengan kalimat siap ketuk.
- Empat laporan PDF A4. Pratinjau baru dibuat setelah ikon mata ditekan; bagikan dan cetak tidak perlu pratinjau.
- Kop surat untuk admin. Profil: ubah nama, status sinkron, keluar.
- Navigasi melayang Hari ini, Kalender, Cetak, Profil dengan tepi buram yang memudar.

### Data contoh

- Lima kelas, satu per jenjang, masing-masing dua siswa (`jadwalContoh` di `app/lib/data.dart`). Jadwal satu atau dua kelas per hari. Tidak ada riwayat contoh.
- Nilai, tren, dan kehadiran di PDF **masih angka contoh**, belum dihitung dari input harian.
- Database lokal bernama `bilmath2`. Berkas lama `bilmath` dibiarkan di perangkat, tidak dibaca lagi.
- Id kelas contoh berversi 2, jadi dokumen lama di server untuk kelas yang sudah tidak ada diabaikan. Isian kop surat tidak terikat kelas, jadi tetap terbawa.
- Bawaan kop: alamat dan nama pimpinan sudah asli, nomor kontak di kode masih contoh. Isian pengaturan yang tersimpan di server menang atas bawaan.

### Sinkron

- Satu tabel dokumen `catatan_sinkron` (`supabase/migrations/0003_sinkron_dan_private.sql`, sudah dijalankan di server). Tahap contoh; harus pindah ke tabel relasional di [ERD](ERD.md) sebelum dipakai sungguhan.
- Kirim: 5 detik setelah ada simpanan baru. Tarik: saat dibuka, saat kembali ke aplikasi, dan tiap 5 menit selagi di layar. Ada tombol manual di beranda dan Profil.
- Diuji: tes otomatis, dan sinkron dari A35 ke server asli berhasil. Belum diuji: kirim otomatis setelah simpan di HP sungguhan, dan satu perubahan yang diikuti sampai muncul di perangkat kedua.
- Batas: semua akun aktif berbagi seluruh data; dua guru mengubah kelas dan tanggal yang sama, yang terakhir terkirim menang; aplikasi tertutup tidak sinkron.
- Sebelum dipakai sungguhan, bersihkan sisa data contoh di server lewat SQL Editor: `truncate table public.catatan_sinkron;`. Ini juga menghapus isian kop surat di server.

### APK

```powershell
cd app; flutter build apk --release --dart-define-from-file=../env/dev.json
```

- Hasil: `app/build/app/outputs/flutter-apk/app-release.apk`, sekitar 69 MB karena memuat semua jenis prosesor. Target PRD di bawah 30 MB belum tercapai.
- Masih ditandatangani **kunci debug**. Cukup untuk uji coba, bukan untuk dibagikan resmi. Ganti ke kunci rilis sendiri akan mengharuskan copot pasang sekali.
- Versi rilis terpasang di Samsung A35 pada 3 Desember 2026.
- `flutter clean` menghapus berkas APK.

### Server dan akun

- Supabase: Auth, `0001`, `0002`, dan `0003` sudah dijalankan. Tabel relasional dari `0001` belum dibaca atau ditulis aplikasi.
- Pendaftaran guru terbuka dengan SMTP Brevo. Pengirim Gmail ditulis ulang Brevo menjadi `...@brevosend.com` sampai ada domain sendiri.
- Aturan kata sandi di dashboard Supabase ([README](../README.md#pendaftaran-guru)) belum dikonfirmasi pemilik.
- Cloudinary belum dibuat.

### Belum ada

Rapor dan rekap dari input harian, saring laporan per rentang tanggal, kelola guru, kelas, dan jadwal, pembatasan guru per kelas, simpan PDF ke HP, kirim ke nomor WhatsApp, logo dan tanda tangan di kop, ubah email dan kata sandi, notifikasi. Urutannya di [ROADMAP](ROADMAP.md#urutan-lanjutan-dari-kondisi-sekarang).

### Aturan kerja

- Commit langsung di `main`, tanpa branch lain. Commit dan push hanya saat diminta.
- Teks yang dilihat pengguna tidak memakai tanda kurung, `&`, atau `/`.
- Repo ini **publik**: jangan pernah commit `env/dev.json`, kata sandi, atau kunci.
- State memakai `ValueNotifier`; Riverpod dan go_router di TRD belum dipakai.
- Berkas lisensi bernama `LISENCE`, perlu diganti jadi `LICENSE`.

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
| Logo "Satu dan Nol" final | Disetujui pemilik proyek, 3 Des 2026 |
| Lima jenjang, termasuk Private | Permintaan pemilik proyek |
| Guru dan admin boleh tambah, ubah, hapus siswa | Permintaan pemilik proyek |
| Dokumen di repo sebagai Markdown | Ikut versi git, terbaca agen berikutnya |

## Pertanyaan untuk pemilik bimbel

Sudah terjawab: logo (pakai yang sekarang), alamat, nama pimpinan, hak guru atas data siswa.

Masih terbuka:

1. Nomor telepon atau WA resmi bimbel, Instagram, dan kota untuk baris tanggal tanda tangan.
2. Tanda tangan pimpinan berupa gambar atau cukup nama?
3. Ambang predikat: setuju A ≥ 85, B ≥ 70, C ≥ 55? Perlu D?
4. Tanggal mulai semester ganjil dan genap versi bimbel.
5. Daftar guru, kelas, dan jumlah siswa per jenjang yang sebenarnya.
6. Mapel yang benar-benar diajar per jenjang.
7. Merek dan versi Android HP guru lain.
8. Printer yang dipakai di bimbel.
9. `applicationId` sekarang `id.thebilmath.the_bil_math`. Tetap atau diganti? Harus diputuskan sebelum APK dibagikan.

## Risiko yang perlu diawasi

- **Intent WhatsApp tidak resmi** bisa berhenti bekerja setelah WhatsApp update. Share sheet selalu jadi cadangan, jadi fitur tidak hilang.
- **HP guru sangat lama (Android 8, RAM 2 GB)**: cetak satu kelas bisa lebih dari 60 detik. Ukur di F4, turunkan resolusi gambar kalau perlu.
- **Konflik edit**: "yang terakhir sampai menang". Jarang terjadi di bimbel, tapi tercatat di `sync_conflicts` supaya bisa ditelusuri admin.
- **Free tier Supabase**: proyek gratis bisa dijeda kalau tidak aktif seminggu. Pemakaian harian guru membuatnya tetap aktif; pertimbangkan paket berbayar kalau sudah produksi.

## Langkah pertama untuk dev/agen berikutnya

1. Baca bagian "Status saat ini" di atas, lalu [PRD](PRD.md) dan [DESIGN](DESIGN.md).
2. Kerjakan menurut [tabel urutan lanjutan](ROADMAP.md#urutan-lanjutan-dari-kondisi-sekarang). [FOCUS-PHASE](FOCUS-PHASE.md) adalah rincian rencana awal.
3. Salin `env/example.json` ke `env/dev.json`, isi URL dan anon key Supabase.
4. Sebelum commit: `flutter analyze` dan `flutter test` di `app/`, dan `bash supabase/uji/jalankan.sh` kalau SQL berubah.
