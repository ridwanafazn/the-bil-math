# Handoff — The Bil Math

Terakhir diperbarui: 8 Desember 2026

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
- **Kelola kelas** (8 Des 2026): Profil → Kelola kelas, untuk semua akun. Guru membuat, mengubah, dan mengarsipkan kelasnya sendiri (nama, jenjang, tingkat, mapel, hari, jam, topik awal); pembuat otomatis menjadi pengampu. Admin melihat semua kelas, boleh mengarsipkan semuanya, dan menugaskan satu atau banyak guru ke sebuah kelas. Guru pengampu yang bukan pembuat boleh mengubah isi kelas tapi tidak mengarsipkannya. Layar ini butuh internet; membuat kelas lewat fungsi server `buat_kelas` (`0005`), mengubah dan mengarsipkan langsung ke tabel `kelas`. Kode di `app/lib/screens/kelola_kelas.dart`.
- **Data dipisah per kelas**: tiap HP hanya menerima kelas yang ditugaskan ke akunnya (RLS `0004`), beserta siswa, absensi, nilai, dan evaluasi kelas itu. Kelas yang dicabut dibuang dari HP guru berikut datanya. Guru tanpa kelas melihat penjelasan di Beranda dan Cetak.

### Data contoh

- Mode contoh (tanpa `env/dev.json`): lima kelas, satu per jenjang, masing-masing dua siswa (`jadwalContoh` di `app/lib/data.dart`). Dengan server, kelas contoh **tidak** dibuat lagi di HP; kelas datang dari server: dibuat guru sendiri atau ditugaskan admin.
- Nilai, tren, dan kehadiran di PDF **masih angka contoh**, belum dihitung dari input harian.
- Database lokal bernama `bilmath3` (kolom kelas bertambah). Berkas lama `bilmath` dan `bilmath2` dibiarkan di perangkat, tidak dibaca lagi; perubahan yang belum terkirim di berkas lama hilang.
- Id kelas dari server berupa uuid; dokumen lama di `catatan_sinkron` tanpa `kelas_id` tidak lagi terbaca guru.
- Bawaan kop: alamat dan nama pimpinan sudah asli, nomor kontak di kode masih contoh. Isian pengaturan yang tersimpan di server menang atas bawaan.

### Sinkron

- Satu tabel dokumen `catatan_sinkron` (`0003`, kini dengan kolom `kelas_id` dan RLS per kelas dari `0004`). Tahap contoh; siswa, sesi, dan evaluasi harus pindah ke tabel relasional di [ERD](ERD.md) sebelum dipakai sungguhan. Kelas dan penugasan guru sudah relasional.
- Urutan satu putaran: tarik kelas, kirim antrean, tarik dokumen. Kalau himpunan kelas berubah (guru baru ditugaskan atau dicabut), kursor ditarik ulang dari awal supaya riwayat kelas baru ikut datang.
- Kirim: 5 detik setelah ada simpanan baru. Tarik: saat dibuka, saat kembali ke aplikasi, dan tiap 5 menit selagi di layar. Ada tombol manual di beranda dan Profil.
- Diuji: tes otomatis, dan sinkron dari A35 ke server asli berhasil. Diuji juga pada 8 Des 2026 dengan dua akun berbeda di server asli, admin di browser dan guru di A35: admin membuat dua kelas dengan guru berbeda, A35 hanya menerima kelas miliknya; siswa baru dari A35 sampai ke admin; guru dicabut maka kelas dan siswanya hilang dari A35; guru ditugaskan ulang maka kelas dan riwayatnya kembali. Kelas uji sudah diarsipkan. Setelah `0005` diuji lagi di A35 sebagai guru, tanpa admin: buat kelas, ubah topik, lalu arsipkan; kelas langsung muncul dan hilang di Beranda setelah sinkron. Pemisahan antar guru untuk kelas buatan sendiri diuji di `supabase/uji/rls.sql`, belum dengan dua HP. Belum diuji: kirim otomatis setelah simpan di HP sungguhan, dan dua guru yang mengisi kelas yang sama.
- Batas: guru satu kelas berbagi data kelas itu; dua guru mengubah kelas dan tanggal yang sama, yang terakhir terkirim menang; aplikasi tertutup tidak sinkron. Kalau admin mencabut guru saat HP guru masih punya antrean kirim untuk kelas itu, kirimannya ditolak server sekali, lalu dibuang pada putaran berikutnya.
- Admin melihat semua kelas dan semua data. Kop surat hanya bisa ditulis admin.
- Sebelum dipakai sungguhan, bersihkan sisa data contoh di server lewat SQL Editor: `truncate table public.catatan_sinkron;`. Ini juga menghapus isian kop surat di server.

### APK

```powershell
cd app; flutter build apk --release --dart-define-from-file=../env/dev.json
```

- Hasil: `app/build/app/outputs/flutter-apk/app-release.apk`, sekitar 69 MB karena memuat semua jenis prosesor. Target PRD di bawah 30 MB belum tercapai.
- Rilis resmi ditandatangani kunci rilis dan diterbitkan lewat `tool/rilis.ps1` ([RILIS](RILIS.md)). Pembaruan dari dalam aplikasi sudah dibuktikan di Samsung A35 pada 8 Desember 2026: 1.0.1 menawarkan 1.0.2, terpasang di atas yang lama, sesi tetap masuk, Yang baru tampil sekali.
- Pembaruan pertama di tiap HP meminta izin Pasang aplikasi tidak dikenal untuk The Bil Math. Android membawa pengguna ke Pengaturan, dan setelah izin dinyalakan pengguna mengetuk Perbarui lagi. Pesan galat di aplikasi masih umum, belum menyebut izin ini.
- `flutter clean` menghapus berkas APK.

### Server dan akun

- Supabase: Auth, `0001`, `0002`, dan `0003` sudah dijalankan. `0004` dan `0005` sudah dijalankan di server dev dan `catatan_sinkron` sudah dikosongkan; server baru perlu langkah yang sama. Tabel `kelas` dan `kelas_guru` dibaca dan ditulis aplikasi; tabel relasional lain dari `0001` belum.
- Pendaftaran guru terbuka dengan SMTP Brevo. Pengirim Gmail ditulis ulang Brevo menjadi `...@brevosend.com` sampai ada domain sendiri.
- Aturan kata sandi di dashboard Supabase ([README](../README.md#pendaftaran-guru)) belum dikonfirmasi pemilik.
- Cloudinary belum dibuat.

### Belum ada

Rapor dan rekap dari input harian, saring laporan per rentang tanggal, kelola guru, mapel, dan jadwal per mapel, simpan PDF ke HP, kirim ke nomor WhatsApp, logo dan tanda tangan di kop, ubah email dan kata sandi, notifikasi. Urutannya di [ROADMAP](ROADMAP.md#urutan-lanjutan-dari-kondisi-sekarang).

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
| Guru mengelola kelasnya sendiri; admin melihat semua dan menugaskan guru lain; satu kelas boleh banyak guru; guru hanya melihat kelas buatannya atau yang ditugaskan | Keputusan pemilik proyek, 8 Des 2026, menggantikan keputusan "kelas diatur admin saja" pada hari yang sama. Data tetap terpisah lewat RLS `0004`; nama kelas unik per pembuat (`0005`) |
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
