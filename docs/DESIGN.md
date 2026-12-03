# Design — The Bil Math

Dasar: [PRD](PRD.md) · Sumber kebenaran visual: prototipe di `app/` (`app/lib/theme.dart`). Dari Aletheia diambil huruf, palet, dan gaya ikonnya; tata letaknya dibuat untuk HP.

## 1. Prinsip

**Daftar kelas adalah aplikasinya.** Semua yang lain melayani satu daftar nama yang harus selesai diisi cepat.

1. **Satu tangan, di bawah.** Kehadiran, angka, dan simpan ada di panel bawah. Jempol tidak perlu naik.
2. **Yang tidak biasa yang menonjol.** Hadir adalah bawaan dan tidak diberi tanda. Izin, sakit, alpha muncul sebagai pil berwarna.
3. **Satu aksi berikutnya.** Beranda menunjukkan kelas yang perlu diisi sekarang dengan satu tombol.
4. **Selalu jujur soal data.** Status sinkron selalu terlihat.
5. **Bahasa guru.** "Simpan semua", bukan "Submit".

## 2. Warna

Palet dingin yang mengikuti Aletheia, atas permintaan pemilik proyek (menggantikan Hijau Papan Tulis).

| Token | Hex | Pakai untuk |
|---|---|---|
| `primary` | `#2F4BD8` | Tombol utama, tab aktif, kartu "kelas berikutnya", splash |
| `primaryDeep` | `#233BB8` | Teks tombol di atas bidang biru |
| `tint` | `#EEF1FF` | Baris aktif, tombol sekunder, avatar |
| `onPrimarySoft` | `#DDE3FF` | Teks sekunder di atas `primary` |
| `ink` | `#101828` | Teks utama |
| `muted` | `#5B657A` | Teks sekunder |
| `surface` | `#F6F8FC` | Latar halaman |
| `fill` | `#EEF2F7` | Alas segmented control, pil "Belum diisi" |
| `card` | `#FFFFFF` | Kartu, sheet, input |
| `line` | `#E3E8F0` | Garis kelompok daftar |
| `border` | `#CFD6E2` | Garis input dan tombol bergaris |

Kehadiran, semuanya teks putih saat terpilih:

| Status | Warna |
|---|---|
| H Hadir | `#087A6E` |
| I Izin | `#6941C6` |
| S Sakit | `#B54708` |
| A Alpha | `#B42318` |

Biru hanya untuk aksi, jadi Izin tidak memakai biru. Sakit satu-satunya warna hangat, dipertahankan supaya mudah dibedakan.

Warna di PDF: `primary`, `ink`, `muted`, `border`, `tint`.

Mode gelap: belum di v1.

**Ikon aplikasi** "Satu dan Nol": huruf b dari angka 1 (garis, tinta `#101828`) dan 0 (cincin, indigo `#2F4BD8`) di latar terang `#F4F6FC`. Bentuknya didefinisikan di [`ikon/buat_ikon.py`](ikon/buat_ikon.py); jalankan ulang setelah mengubahnya.

## 3. Tipografi

**Figtree** (lisensi OFL), dipilih sebagai pengganti terdekat huruf Gojek (Maison Neue, berbayar). Berkas TTF 400–800 dibundel di `app/assets/fonts` bersama teks lisensinya, dipakai di UI dan ditanam di PDF.

| Pakai | Ukuran | Berat |
|---|---|---|
| Judul besar halaman | 24 | 600 |
| Nama bimbel di login dan splash | 20–24 | 700 |
| Nama kelas di kartu beranda | 20 | 600 |
| Angka keypad | 20 | 400 |
| Kotak nilai, judul seksi | 17 | 600 |
| Nama siswa, baris daftar | 14 | 500, aktif 600 |
| Keterangan | 11–12 | 400 |

Ukuran huruf sistem diikuti sampai 1.3×. Angka memakai `FontFeature.tabularFigures()`.

## 4. Bentuk dan kedalaman

Pola iOS dipakai di Android: judul besar, daftar berkelompok, segmented control geser, navigasi bawah melayang.

- Jarak kelipatan 4. Tepi layar 16–20.
- Radius: tombol dan kolom isian akun berbentuk pil penuh, keypad 12, kolom catatan 14, kelompok daftar 14, kartu beranda 16, lembar layar akun 28.
- Daftar sejenis disatukan dalam satu bidang putih dengan pembatas menjorok 16, bukan kartu per baris.
- Bayangan hanya untuk: panel input bawah, tombol keypad, kartu beranda, navigasi melayang, dan lembar pratinjau A4.
- Setiap sentuhan terlihat: riak halus, tombol mengecil ke 96%, getar ringan, dan putaran di tombol selama prosesnya berjalan (`TombolAksi` di `app/lib/ui.dart`).
- Ikon: Lucide (`lucide_icons_flutter`), 18–24 dp.
- Komponen: `CupertinoSlidingSegmentedControl`, `NavMelayang`, `CupertinoActivityIndicator`; tombol, bottom sheet, dan snackbar tetap dari Flutter Material dengan tema di atas.

## 5. Gerak

Sasaran untuk versi penuh. Prototipe baru menerapkan sorot baris aktif, gulir otomatis, segmented control geser, gulir memantul ala iOS, dan transisi halaman iOS; kehadiran dipilih lewat empat tombol di panel bawah, bukan pil di tiap baris.

| Kejadian | Durasi | Kurva |
|---|---|---|
| Umpan balik tekan (skala 0.98, warna pressed) | 100 ms | `easeOut` |
| Pindah pilihan H/I/S/A (pil bergeser) | 180 ms | `easeOutCubic` |
| Perubahan status, angka ringkasan berganti | 200 ms | `easeOutCubic` |
| Pindah layar | bawaan `CupertinoPageTransitionsBuilder` | geser dari kanan |
| Bottom sheet naik | 280 ms | `easeOutCubic` |
| Tombol "Simpan semua" → centang | 250 ms, centang tampil 1 detik | `easeOutCubic` |

Aturan:
- Pantulan hanya pada gulir daftar (fisika iOS). Elemen lain tidak memantul. Tanpa animasi berantai setiap kali daftar dimuat.
- Getar ringan (`HapticFeedback.selectionClick`) saat mengetuk kehadiran dan saat simpan berhasil.
- Kalau sistem meminta animasi dikurangi (`MediaQuery.disableAnimations`), semua durasi jadi 0 kecuali pudar 100 ms.
- Target 60 fps di HP RAM 3 GB. Daftar siswa memakai `ListView.builder`, tidak ada blur atau bayangan di setiap baris.

## 6. Komponen

### Baris siswa
Tinggi 48 dp: nomor, nama, ikon catatan bila ada, lalu kotak nilai **atau** pil status (hanya kalau bukan Hadir). Baris aktif berlatar `primaryTint`, kotak nilainya bergaris `primary`.

### Panel input (komponen utama)
Menempel di bawah, tidak memakai keyboard sistem.
1. Hadir · Izin · Sakit · Alpha untuk siswa aktif, plus tombol catatan. Memilih selain Hadir mengosongkan nilai dan pindah ke siswa berikutnya.
2. Keypad 3×4: angka, hapus, lanjut. Tinggi tombol 44 dp. Tampilan sengaja ramping atas permintaan pemilik (3 Desember 2026).
3. Ringkasan jumlah dan tombol **Simpan semua**.

Aturan pindah otomatis: setelah dua digit, kecuali "10" (menunggu kemungkinan 100); setelah tiga digit. Nilai di atas 100 tidak bisa terbentuk. Nilai satu digit diakhiri dengan tombol lanjut. Daftar bergulir sendiri sehingga baris sebelumnya tetap terlihat untuk dicek.

Hasilnya, nilai satu siswa cukup dua ketukan tanpa menyentuh daftar.

### Kartu kelas berikutnya
Kepala beranda bidang `primary` rata berisi tanggal, nama guru, tiga angka, tombol sinkron, dan avatar. Di bawahnya kartu putih kelas berikutnya: nama, jam, mapel, jumlah siswa, dan tombol "Isi absensi dan nilai".

### Splash dan layar akun
Splash sistem Android hanya warna `primary` tanpa ikon, supaya tidak ada gambar yang terpotong masker. Setelah itu splash Flutter merakit logo (±1,2 detik): bulatan putih muncul, angka 1 turun, angka 0 menggelinding masuk, lalu nama bimbel. "Kurangi animasi" menampilkan hasil akhirnya langsung.

Masuk, daftar, kode, dan menunggu memakai satu kerangka (`app/lib/screens/layar_auth.dart`): kepala biru dengan logo dan tanda raksasa samar (warna rata, tanpa gradasi), lembar putih bersudut 28, judul di tengah, label di atas kolom, ikon di depan kolom. Kalau alamat Supabase belum diisi, formulir diganti tombol "Masuk dengan data contoh". Keluar lewat tab Profil.

### Layar Cetak
Dari atas: judul besar, segmented control (Rapor · Evaluasi · Hadir · Induk), baris pilih Kelas dan Siswa (daftar pilihan muncul sebagai bottom sheet), area pratinjau, lalu tombol di bawah.

Area pratinjau awalnya hanya ikon mata "Lihat pratinjau". Menggambar PDF itu berat, jadi pratinjau dibuat setelah ikon ditekan, dan kembali ke ikon mata begitu pilihan atau datanya berubah. Tombolnya:
- **Kirim ke orang tua** (laporan per siswa) atau **Bagikan PDF** (rekap kelas): membuka share sheet. Satu-satunya tombol utama.
- **Cetak**: dialog cetak sistem, dari situ juga bisa disimpan sebagai PDF.
- **Cetak sekelas** (hanya laporan per siswa): satu berkas berisi semua siswa.

Tombol terkunci selama PDF dibuat. Kalau gagal: "PDF tidak bisa dibuka. Coba lagi."

### Kalender
Kisi satu bulan mulai Senin. Titik biru: ada pertemuan tersimpan. Titik abu: jadwal yang belum tiba. Di bawahnya daftar kelas pada tanggal terpilih; ketuk untuk membuka input tanggal itu. Tanggal yang belum tiba tidak bisa diisi.

### Belum dibuat (masih rancangan)
- Layar sinkron berisi daftar antrean.
- Saran nilai sikap dari kehadiran dan tombol "Simpan & lanjut" di evaluasi.
- Input: "Isi nilai sama untuk semua", peringatan keluar sebelum simpan.
- Keadaan kosong: ikon, satu kalimat, satu tombol.

## 7. Navigasi

Navigasi bawah **melayang**: kapsul putih berjarak dari tepi kiri, kanan, dan bawah, dengan bayangan lembut. Area di belakangnya diburamkan, dan tepi atas buramnya memudar setinggi 28 dp supaya tidak ada garis tegas. Caranya satu `BackdropFilter` yang diberi masker pudar (`_TepiPudar`); beberapa buram bertumpuk terlihat bergaris di A35 walau mulus di web. Tab terpilih melebar menampilkan ikon dan nama; lainnya ikon saja. Tab: **Hari ini**, **Kalender**, **Cetak**, **Profil**. Data siswa dibuka dari beranda. Input harian dibuka sebagai layar penuh di atasnya dan tombol Kembali Android berfungsi biasa.

## 8. Tata letak PDF (A4, margin 15 mm)

```
┌─────────────────────────────────────────────┐
│ [logo]  THE BIL MATH                        │  kop
│         Alamat · Telp · Instagram           │
│─────────────────────────────────────────────│  garis primary 1.5 pt
│            RAPOR HASIL BELAJAR              │
│            Periode November 2026            │
│                                             │
│ Nama   : Siti Aisyah     NIS   : TBM-…0042  │
│ Kelas  : SD Atas – 5     Sekolah: SDN 1 …   │
│                                             │
│ ┌────┬───────────┬──────────┬────┬───┬────┐ │
│ │ No │ Mapel     │ Materi   │Nilai│Pred│Rata│ │  header tint
│ ├────┼───────────┼──────────┼────┼───┼────┤ │
│ │ 1  │ Matematika│ Pecahan  │ 85 │ A │ 76 │ │
│ └────┴───────────┴──────────┴────┴───┴────┘ │
│                                             │
│ Tren nilai     ╱‾‾╲__╱‾                     │  garis primary
│                                             │
│ Kehadiran: 11 H · 1 I · 0 S · 0 A (92%)     │
│ Catatan guru: …                             │
│                                             │
│ Kota, 30 November 2026                      │
│ Pimpinan                Guru                │
│ [ttd]                   [ttd]               │
│ Nama Pimpinan           Nama Guru           │
│─────────────────────────────────────────────│
│ Dicetak dari aplikasi The Bil Math   1 / 1  │  caption
└─────────────────────────────────────────────┘
```

Gambar di atas adalah rapor. Yang sudah dibuat di prototipe (`app/lib/pdf/laporan.dart`):

| Laporan | Kertas | Isi |
|---|---|---|
| Rapor | A4 tegak | Identitas, tabel nilai + rata kelas, grafik 4 minggu, kotak H/I/S/A + persentase, catatan guru, tanda tangan |
| Perkembangan | A4 tegak | Identitas, 4 aspek sikap (5 bulatan + angka), 3 kotak catatan, tanda tangan |
| Rekap kehadiran | A4 mendatar | Matriks siswa × tanggal, total H/I/S/A, persentase |
| Buku induk | A4 mendatar | Daftar data siswa per kelas |

Teks: nama bimbel 19 pt, judul 14 pt 700, isi 10 pt, tabel 9.5 pt (rekap 8.5 pt). Kepala tabel berlatar tint, antar baris hanya garis tipis. Kop hanya di halaman pertama; kepala tabel berulang di halaman berikutnya; nomor halaman di kaki. Prototipe menulis "DATA CONTOH" di kaki setiap halaman supaya tidak dikira rapor sungguhan.

## 9. Identitas

- Tanda "Satu dan Nol" dalam bulatan putih: dipakai di splash, layar akun, beranda, dan kop PDF. Di aplikasi digambar `TandaPainter`, di PDF sebagai SVG; bentuknya sama dengan [`ikon/buat_ikon.py`](ikon/buat_ikon.py).
- Dinyatakan final oleh pemilik proyek, 3 Desember 2026.

## 10. Larangan (supaya tidak terasa buatan AI)

- Tanpa gradient hiasan, glassmorphism, kilap, neon, atau bayangan berwarna tebal. Satu-satunya buram adalah area navigasi, dan pudarnya hanya untuk menghilangkan garis tepi.
- Tanpa tanda kurung, `&`, atau `/` di teks yang dilihat pengguna.
- Tanpa emoji sebagai ikon atau di teks UI.
- Tanpa ilustrasi orang generik di layar kosong.
- Tanpa sapaan lebay ("Halo, Bu Rina! 👋 Siap mengajar hari ini?"). Cukup nama dan tanggal.
- Tanpa kartu warna-warni berbeda per jenjang.
- Tanpa animasi berantai saat membuka daftar, tanpa *shimmer* panjang. Data lokal muncul instan.
- Tanpa teks sistem bahasa Inggris ("Submit", "Success!", "Oops").
- Tanpa tombol utama lebih dari satu per layar.

## 11. Contoh teks

| Situasi | Teks |
|---|---|
| Simpan berhasil online | "Tersimpan." |
| Simpan berhasil offline | "Tersimpan di HP. Dikirim otomatis saat ada sinyal." |
| Keluar sebelum simpan | "Data kelas ini belum disimpan. Simpan dulu?" [Simpan] [Buang] |
| Nilai > 100 | "Nilai maksimal 100." |
| Guru lain sudah mengisi | "Pak Dodi sudah mengisi pertemuan ini pukul 15.42. Anda bisa melanjutkan." |
| Gagal kirim | "1 data gagal dikirim. Ketuk untuk lihat." |
| Izin notifikasi | "Izinkan notifikasi supaya diingatkan 15 menit sebelum kelas." [Izinkan] [Nanti saja] |
