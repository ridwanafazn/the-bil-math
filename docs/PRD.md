# PRD — Aplikasi Laporan Nilai The Bil Math

| | |
|---|---|
| Versi | 3.1 (menggantikan PRD v2 .docx) |
| Tanggal | 3 Desember 2026 |
| Status | Disetujui untuk mulai F0 |
| Dokumen terkait | [TRD](TRD.md) · [ERD](ERD.md) · [Design](DESIGN.md) · [Roadmap](ROADMAP.md) |

## 1. Masalah

Guru di The Bil Math mencatat absensi dan nilai di Excel. Artinya harus buka laptop, cari file kelas yang benar, lalu menyusun laporan untuk orang tua satu per satu. Di kelas tidak ada laptop, jadi catatan sering ditulis dulu di kertas lalu dipindah malam harinya. Laporan ke orang tua jadi telat dan formatnya beda-beda tiap guru.

Kalimat pemilik bimbel yang jadi patokan:

> "Nu sederhana we, di Excel mah rieut kudu buka laptop. Hyg na mah APK, meh ke dipake guru lain."

## 2. Tujuan

1. Guru selesai mencatat absensi + nilai satu kelas (±30 siswa) dalam **kurang dari 2 menit**, langsung dari HP, dengan atau tanpa sinyal.
2. Laporan PDF A4 untuk satu siswa jadi dalam **kurang dari 3 detik**, siap dicetak atau dikirim ke WhatsApp orang tua.
3. PDF satu kelas sekaligus (30 siswa) jadi dalam **kurang dari 60 detik** di HP Android kelas bawah (RAM 3 GB).
4. Beberapa guru bisa memakai aplikasi bersamaan dan datanya menyatu di satu tempat.

## 3. Bukan tujuan (untuk versi 1)

- Portal atau aplikasi untuk orang tua. Orang tua cukup menerima PDF.
- Pembayaran SPP, tagihan, atau keuangan.
- Bank soal, ujian online, atau materi belajar.
- Versi iOS dan web. Admin juga pakai aplikasi Android yang sama.
- Import/export Excel (masuk daftar "nanti" di [Roadmap](ROADMAP.md)).

## 4. Pengguna

| Peran | Siapa | Yang paling sering dikerjakan |
|---|---|---|
| **Guru / Tentor** | Pengajar harian, beberapa orang | Isi absensi + nilai setelah kelas, isi evaluasi akhir bulan, kirim rapor ke ortu |
| **Admin** | Pemilik bimbel atau staf | Kelola data siswa, kelas, guru, jadwal; atur kop laporan; cetak laporan massal |
| **Orang tua / Wali** | Penerima, tidak login | Menerima PDF lewat WhatsApp atau kertas |

Satu akun bisa admin sekaligus mengajar. Admin melihat semua menu guru plus menu kelola.

## 5. Struktur jenjang

| Jenjang | Kelas | Fokus penilaian (mapel bawaan) |
|---|---|---|
| SD Kelas Bawah | 1, 2, 3 | Calistung, Tematik |
| SD Kelas Atas | 4, 5, 6 | Matematika, IPA, Bahasa Indonesia, Bahasa Inggris |
| SMP | 7, 8, 9 | Reguler atau per mapel |
| SMA / SMK | 10, 11, 12 | Peminatan IPA / IPS / Kejuruan, Persiapan UTBK |
| Private | Tanpa tingkat | Kelas perorangan atau kelompok sangat kecil, mapel bebas |

Jenjang tetap (5 pilihan). Kelas dan mapel bisa ditambah admin. Satu "kelas bimbel" adalah rombongan belajar, misalnya "SD Atas – Kelas 5 Sore", tidak harus sama dengan kelas sekolah formal siswa.

## 6. Fitur

### 6.1 Masuk dan sesi
- Login email + kata sandi. Guru bisa mendaftar sendiri dengan verifikasi kode email, lalu menunggu persetujuan admin sebelum bisa membaca data.
- Login pertama wajib online. Setelah itu aplikasi tetap bisa dibuka tanpa sinyal.
- Lupa kata sandi: admin mengatur ulang dari menu Guru.

**Diterima jika:** guru yang sudah pernah login bisa membuka aplikasi dan mengisi absensi dalam mode pesawat.

### 6.2 Beranda guru
- Nama guru dan status sinkron (tersinkron / ada N perubahan menunggu / offline).
- **Jadwal hari ini**: daftar kelas yang diajar hari ini beserta jam, dengan tanda sudah diisi atau belum. Ketuk untuk langsung ke Input Harian kelas itu.
- Lima pintasan jenjang: SD Bawah, SD Atas, SMP, SMA dan SMK, Private.
- Ringkasan kecil: jumlah kelas yang diampu, jumlah siswa aktif.
- Tombol ke Pusat Cetak.

**Diterima jika:** dari membuka aplikasi sampai layar input kelas yang sedang berjalan cukup **satu ketukan**.

### 6.3 Data siswa (buku induk)
Kolom: NIS bimbel, nama lengkap, jenis kelamin, tempat lahir, tanggal lahir, kelas bimbel, asal sekolah, kelas formal, nama ortu/wali, nomor WhatsApp ortu, tanggal masuk, status (Aktif / Cuti / Lulus / Keluar), foto (opsional).

- NIS dibuat otomatis oleh server dengan format `TBM-<tahun masuk>-<urut 4 digit>`, misalnya `TBM-2026-0042`. Admin boleh mengubah manual.
- Selama siswa baru belum tersinkron, NIS tampil "menunggu sinkron".
- Cari dengan nama atau NIS, saring per jenjang/kelas/status.
- Nomor WA disimpan dalam format `62…`; input `08…` diubah otomatis.
- Guru dan admin bisa tambah, ubah, dan hapus siswa. Hapus bersifat lunak: riwayat pertemuannya tetap ada. Guru dibatasi pada kelasnya sendiri.

**Diterima jika:** pencarian "sit" menampilkan "Siti Aisyah" dalam waktu kurang dari 300 ms untuk 500 siswa.

### 6.4 Input harian (absensi + nilai massal)
Alur: pilih kelas (atau ketuk dari jadwal) → tanggal (bawaan hari ini) → mapel → topik/materi (ketik atau pilih dari riwayat) → daftar siswa.

Setiap baris siswa berisi:
1. Nama (dan foto kecil kalau ada).
2. Kehadiran **H / I / S / A**, bawaannya **H**, diubah dari panel bawah.
3. Nilai 0–100, **boleh kosong** kalau hari itu tidak ada latihan. Diketik di keypad panel bawah; pindah otomatis ke siswa berikutnya.
4. Ikon catatan untuk kejadian khusus (teks pendek, maks. 200 karakter).

Bantuan cepat di atas daftar: "Semua hadir", "Isi nilai sama untuk semua", urutkan A–Z / NIS.

Bilah bawah selalu terlihat: ringkasan "27 hadir · 2 izin · 1 alpha · 25 bernilai" dan tombol **Simpan semua**.

- Siswa yang alpha/izin/sakit tidak bisa diberi nilai (kolom nilai nonaktif).
- Kalau keluar sebelum menyimpan, aplikasi bertanya dulu. Draf disimpan otomatis setiap ada perubahan.
- Kelas + tanggal + mapel + jam yang sama dianggap **satu pertemuan**. Kalau guru lain sudah mengisinya, aplikasi membuka data yang ada, bukan membuat baru.
- Data yang sudah disimpan bisa diubah sampai 7 hari. Setelah itu hanya admin.

**Diterima jika:** untuk kelas 30 siswa dengan 2 izin dan nilai semua siswa, total ketukan + ketikan selesai di bawah 2 menit (diuji oleh guru sungguhan di [F6](ROADMAP.md#f6--uji-lapangan-dan-rilis)).

### 6.5 Evaluasi berkala
Alur: pilih kelas → siswa → periode (bulanan atau semester).

- **Sikap belajar** skala 1–5: Fokus & konsentrasi, Keaktifan bertanya, Kemandirian mengerjakan, Kedisiplinan waktu. Ditampilkan sebagai 5 tombol bulat, bukan bintang.
- **Analisis akademik**: Materi yang sudah dikuasai, Materi yang perlu pendalaman, Rekomendasi untuk orang tua di rumah.
- **Quick tags**: kalimat siap pakai per kolom yang tinggal diketuk dan bisa disunting setelahnya. Admin bisa menambah atau mengubah daftar kalimat. Saran nilai sikap dari data absensi (misalnya kehadiran < 75% menyarankan Disiplin = 2), guru tetap memutuskan.
- Daftar siswa di layar evaluasi menunjukkan siapa yang sudah dan belum dievaluasi untuk periode itu, dengan tombol "Berikutnya" untuk pindah ke siswa selanjutnya tanpa kembali ke daftar.

### 6.6 Pusat cetak (4 laporan PDF A4)

| No | Laporan | Saringan | Isi |
|---|---|---|---|
| 1 | **Buku induk** | Semua / jenjang / kelas, status | Kop, tabel: No, NIS, Nama, L/P, TTL, Asal sekolah, Kelas formal, Nama ortu, No. WA, Tgl masuk, Status. Kertas mendatar (landscape). |
| 2 | **Rekap kehadiran** | Per kelas atau per siswa; bulan atau rentang tanggal | Kop, identitas, matriks tanggal × siswa (H/I/S/A), total pertemuan, jumlah H/I/S/A, persentase hadir, keterangan |
| 3 | **Rapor nilai** | Per siswa; mingguan / bulanan / semester | Kop, identitas, tabel (Mapel, Materi, Nilai, Predikat, Rata-rata kelas), grafik tren nilai, rekap kehadiran singkat, catatan guru, tanda tangan pimpinan + guru |
| 4 | **Laporan perkembangan** | Per siswa; bulanan / semester | Kop, identitas, 4 skor sikap belajar, materi dikuasai vs perlu pendalaman, rekomendasi untuk ortu, tanda tangan |

Pratinjau tidak dibuat otomatis; dibuka lewat ikon mata supaya layar tetap ringan. Layar cetak punya empat aksi:
1. **Cetak** lewat layanan cetak Android (Wi-Fi, Bluetooth, OTG, sesuai printer).
2. **Simpan** ke `Download/TheBilMath/…`.
3. **Cetak satu kelas**: PDF untuk semua siswa di kelas itu, satu file per siswa, ditambah satu file gabungan untuk dicetak sekaligus. Ada progres dan tombol batal.
4. **Kirim ke WhatsApp ortu**: membuka menu Share dengan PDF dan pesan siap kirim. Tombol kedua "Buka chat" membuka percakapan dengan nomor ortu yang terdaftar.

Aturan isi:
- Predikat dari ambang yang diatur admin. Bawaan: A ≥ 85, B ≥ 70, C ≥ 55, D di bawahnya.
- Rata-rata kelas = rata-rata nilai semua siswa di kelas itu untuk mapel dan periode yang sama. Nilai kosong tidak ikut dihitung.
- Kalau dalam periode itu siswa tidak punya nilai, tabel menampilkan "Belum ada nilai pada periode ini" dan PDF tetap bisa dibuat.
- Semua PDF dibuat di HP, tidak butuh internet (asal data dan logo sudah pernah tersinkron).

**Diterima jika:** PDF yang dicetak di kertas A4 tidak terpotong di printer manapun dengan margin 15 mm.

### 6.7 Pengaturan (admin)
- Kop: logo, nama bimbel, alamat, nomor kontak, email/Instagram (opsional).
- Penandatangan: nama pimpinan, gambar tanda tangan (opsional), kota untuk baris "<Kota>, 30 November 2026".
- Ambang predikat, tanggal mulai semester ganjil dan genap.
- Kelola guru (buat akun, nonaktifkan, atur ulang sandi, pilih kelas yang diampu).
- Kelola kelas, mapel, jadwal mingguan, quick tags.

### 6.8 Notifikasi
| Notifikasi | Kapan | Siapa |
|---|---|---|
| Kelas segera dimulai | 15 menit sebelum jadwal | Guru pengampu |
| Absensi belum diisi | 30 menit setelah jam selesai, kalau belum ada pertemuan tersimpan | Guru pengampu |
| Waktunya evaluasi | Tanggal 25 setiap bulan dan 2 minggu sebelum akhir semester | Guru pengampu |
| Data belum terkirim | Ada perubahan yang belum tersinkron lebih dari 24 jam | Guru di HP itu |
| PDF selesai | Cetak satu kelas selesai saat aplikasi di latar belakang | Pengguna yang mencetak |

Izin notifikasi diminta saat guru pertama kali membuka jadwal, dengan penjelasan satu kalimat, bukan saat aplikasi pertama dibuka. Setiap jenis notifikasi bisa dimatikan sendiri-sendiri.

### 6.9 Kalender
Kalender bulanan berisi riwayat pertemuan yang tersimpan dan jadwal ke depan. Ketuk tanggal untuk melihat kelasnya, ketuk kelas untuk membuka atau mengoreksi isian tanggal itu.

## 7. Kebutuhan non-fungsional

- **Offline penuh** untuk semua alur guru. Data tersimpan di HP dulu, terkirim otomatis saat ada sinyal.
- **Banyak guru**: perubahan dari guru lain muncul dalam ±10 detik saat online.
- **Ringan**: APK < 30 MB, berjalan lancar di Android 8.0+ dengan RAM 3 GB.
- **Aman**: guru hanya melihat siswa di kelas yang diampu. Data tidak bisa dibaca tanpa login.
- **Bahasa**: seluruh UI dalam Bahasa Indonesia.
- **Aksesibilitas**: target sentuh minimal 48 dp, kontras teks ≥ 4.5:1, ikut ukuran huruf sistem sampai 130%.

## 8. Ukuran keberhasilan (3 bulan setelah rilis)

- Semua guru aktif memakai aplikasi; Excel tidak dipakai lagi untuk absensi.
- ≥ 90% pertemuan terjadwal punya data absensi di hari yang sama.
- Rapor bulanan terkirim ke ortu paling lambat tanggal 5 bulan berikutnya.

## 9. Pertanyaan terbuka

Lihat [HANDOFF.md](HANDOFF.md#pertanyaan-untuk-pemilik-bimbel). Jawaban mengubah isi kop, ambang predikat, dan jumlah kelas awal, bukan arsitektur.

## Perubahan di v3.1

Permintaan pemilik proyek, 3 Desember 2026: jenjang Private, kalender, guru boleh mengelola siswa, daftar mandiri dengan persetujuan admin, pratinjau cetak lewat ikon mata.

## Perubahan dari PRD v2

- Tabel `presensi_nilai` dipecah jadi `sesi` (pertemuan) dan `sesi_siswa` (baris per siswa) supaya satu pertemuan tidak tercatat dua kali.
- Ditambah tabel `jadwal`, `mapel`, `kelas_guru`, `quick_tag`, `periode`, `pengaturan`. Lihat [ERD](ERD.md).
- NIS dibuat server, bukan HP.
- Kirim WhatsApp lewat menu Share, karena WhatsApp tidak menyediakan cara resmi untuk melampirkan file langsung ke nomor tertentu.
- Ditambah notifikasi, aturan nilai kosong, aturan ubah data setelah 7 hari.
