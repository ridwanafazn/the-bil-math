# Design — The Bil Math

Dasar: [PRD](PRD.md) · Referensi gaya: Aletheia (karya sendiri) — Plus Jakarta Sans, ikon Lucide stroke 2, radius 10, warna solid.

## 1. Prinsip

1. **Satu tangan, satu menit.** Guru sering mengisi sambil berdiri di depan kelas. Aksi utama ada di sepertiga bawah layar, target sentuh minimal 48 dp.
2. **Sekali lihat paham.** Setiap layar punya satu tugas. Angka penting (jumlah hadir, nilai) lebih besar dari label.
3. **Tenang, bukan ramai.** Warna dipakai untuk arti (kehadiran, status), bukan hiasan. Satu warna utama per layar.
4. **Selalu jujur soal data.** Status sinkron selalu terlihat. Tidak ada spinner tanpa keterangan.
5. **Bahasa guru, bukan bahasa sistem.** "Simpan semua", bukan "Submit". "Belum terkirim", bukan "Pending sync".

## 2. Warna — Hijau Papan Tulis

| Token | Hex | Pakai untuk |
|---|---|---|
| `primary` | `#1F6B53` | Tombol utama, tab aktif, tautan, H terpilih |
| `primaryTint` | `#E7F1EC` | Latar chip terpilih, baris disorot, badge "Tersinkron" |
| `primaryPressed` | `#185842` | Keadaan ditekan |
| `ink` | `#14201B` | Teks utama, ikon utama |
| `muted` | `#5B6B64` | Teks sekunder, label, placeholder |
| `surface` | `#F7F7F3` | Latar halaman (warna kertas) |
| `card` | `#FFFFFF` | Kartu, sheet, input |
| `line` | `#E3E6E0` | Garis 1 px, pembatas daftar |
| `accent` | `#F2B53A` | Kuning kapur: badge pengingat, penanda "belum diisi". Jarang dipakai |
| `danger` | `#D14343` | Hapus, error, A (Alpha) |

Kehadiran:

| Status | Warna | Saat terpilih | Teks di latar putih |
|---|---|---|---|
| H Hadir | `#1F6B53` | latar warna, teks putih | `#1F6B53` |
| I Izin | `#2F6FDE` | latar warna, teks putih | `#2F6FDE` |
| S Sakit | `#D99413` | latar warna, **teks `ink`** | `#9A6408` |
| A Alpha | `#D14343` | latar warna, teks putih | `#D14343` |

### Kontras (WCAG, dihitung)

| Pasangan | Rasio | Lulus AA (4.5) |
|---|---|---|
| ink di surface | 15.62 | ya |
| ink di card | 16.77 | ya |
| muted di surface | 5.24 | ya |
| muted di card | 5.63 | ya |
| putih di primary | 6.39 | ya |
| primary di primaryTint | 5.54 | ya |
| ink di accent | 9.14 | ya |
| putih di I `#2F6FDE` | 4.72 | ya |
| putih di A `#D14343` | 4.57 | ya |
| ink di S `#D99413` | 6.55 | ya |
| putih di S `#D99413` | 2.56 | **tidak** → pakai teks `ink` |
| `#9A6408` di card | 5.00 | ya |

`line` (1.26) hanya untuk garis dekoratif, tidak pernah sebagai satu-satunya penanda batas input. Input memakai border `#C9CEC6` saat diam dan `primary` 1.5 px saat fokus.

Warna di PDF: hanya `primary`, `ink`, `muted`, `line`. Aman dicetak hitam putih.

Mode gelap: belum di v1.

## 3. Tipografi

Plus Jakarta Sans, dibundel di aplikasi (400, 500, 600, 700). Angka memakai `FontFeature.tabularFigures()` supaya kolom nilai rata.

| Gaya | Ukuran / tinggi baris | Berat | Spasi huruf | Contoh |
|---|---|---|---|---|
| `display` | 28 / 34 | 700 | -0.5 | Angka besar di ringkasan |
| `title` | 20 / 26 | 700 | -0.3 | Judul layar |
| `heading` | 17 / 22 | 600 | -0.2 | Judul kartu, nama kelas |
| `body` | 15 / 22 | 400 | 0 | Isi, nama siswa |
| `label` | 13 / 18 | 600 | 0 | Tombol, chip, header kolom |
| `caption` | 12 / 16 | 500 | 0.1 | Keterangan, waktu sinkron |
| `overline` | 11 / 14 | 700 | 0.8, huruf besar | Penanda seksi ("JADWAL HARI INI") |

Ikuti ukuran huruf sistem sampai 1.3×. Di atas itu, batasi di 1.3× supaya tabel input tetap muat.

## 4. Ruang, bentuk, kedalaman

- **Grid 4.** Jarak yang dipakai: 4, 8, 12, 16, 20, 24, 32. Tepi layar 16. Jarak antar kartu 12.
- **Radius:** 10 untuk tombol, input, chip, kartu kecil. 14 untuk kartu besar dan bottom sheet (atas saja). 999 untuk segmen kehadiran dan avatar.
- **Kedalaman** lewat bayangan tipis, tanpa gradient:
  - `elev1` (kartu): `0 1 2 rgba(20,32,27,.06)`, `0 1 1 rgba(20,32,27,.04)`
  - `elev2` (bilah simpan, sheet, menu): `0 8 24 rgba(20,32,27,.08)`, `0 2 6 rgba(20,32,27,.05)`
  - Kartu di atas `surface` juga diberi border `line` 1 px. Bayangan tidak pernah lebih gelap dari ini.
- **Ikon:** Lucide, stroke 2, ukuran 20 (dalam daftar) atau 24 (navigasi). Selalu warna `ink` atau `muted`, kecuali ikon status.

## 5. Gerak

| Kejadian | Durasi | Kurva |
|---|---|---|
| Umpan balik tekan (skala 0.98, warna pressed) | 100 ms | `easeOut` |
| Pindah pilihan H/I/S/A (pil bergeser) | 180 ms | `easeOutCubic` |
| Perubahan status, angka ringkasan berganti | 200 ms | `easeOutCubic` |
| Pindah layar (geser 24 px + pudar, *shared axis*) | 280 ms | `easeOutCubic` masuk, `easeInCubic` keluar |
| Bottom sheet naik | 280 ms | `easeOutCubic` |
| Tombol "Simpan semua" → centang | 250 ms, centang tampil 1 detik | `easeOutCubic` |

Aturan:
- Tanpa pantulan (*bounce*), tanpa animasi berantai setiap kali daftar dimuat.
- Getar ringan (`HapticFeedback.selectionClick`) saat mengetuk kehadiran dan saat simpan berhasil.
- Kalau sistem meminta animasi dikurangi (`MediaQuery.disableAnimations`), semua durasi jadi 0 kecuali pudar 100 ms.
- Target 60 fps di HP RAM 3 GB. Daftar siswa memakai `ListView.builder`, tidak ada blur atau bayangan di setiap baris.

## 6. Komponen

### AttendanceSegment
Empat pil kecil `H I S A` berjajar, total lebar ±168 dp, tinggi 36 dp (area sentuh 48 dp). Pil terpilih terisi warna status; yang lain teks `muted` di latar `surface`. Ketuk pil yang sudah terpilih tidak mengubah apa-apa. Pembaca layar: "Kehadiran Siti Aisyah: Hadir".

### ScoreField
Lebar 64 dp, angka rata tengah, `display` kecil (20/24, 600, tabular). Keyboard angka, maks. 3 digit, nilai > 100 ditolak dengan getar dan border `danger`. Enter pindah ke ScoreField siswa berikutnya yang hadir. Nonaktif (abu, garis putus) kalau kehadiran bukan H.

### StudentRow
```
┌───────────────────────────────────────────────────────────┐
│ (SA)  Siti Aisyah               [H][I][S][A]   [ 85 ]  ✎ │
│       TBM-2026-0042                                       │
└───────────────────────────────────────────────────────────┘
```
Tinggi 64 dp. Ikon catatan (Lucide `sticky-note`) berubah jadi terisi `primary` kalau ada catatan.

### BottomSaveBar
Menempel di bawah, `card` + `elev2`. Kiri: ringkasan "27 H · 2 I · 0 S · 1 A · 25 bernilai" (`caption`, angka `label`). Kanan: tombol utama "Simpan semua" tinggi 48. Saat tersimpan offline: "Tersimpan di HP · akan dikirim saat online".

### QuickTag
Chip `card` dengan border `line`, teks `label`. Diketuk → kalimat ditambahkan ke kolom teks, chip menjadi `primaryTint` sejenak (200 ms). Bisa digeser ke samping, maks. 2 baris terlihat.

### RatingDots (sikap 1–5)
Lima lingkaran 40 dp berisi angka. Terpilih: `primary` terisi. Di bawahnya keterangan pendek: 1 Perlu bimbingan · 3 Cukup · 5 Sangat baik.

### SyncBadge
Pil kecil di header beranda. Ikon + teks:
- `cloud-check` "Tersinkron" (`primaryTint`)
- `refresh-cw` berputar "Mengirim 3…" (`surface`)
- `cloud-off` "Offline · 12 menunggu" (`surface`, ikon `muted`)
- `alert-triangle` "1 gagal" (latar `#FBEAEA`, teks `danger`)

### JenjangTile
Empat kotak di beranda, 2×2, tinggi 88 dp. Ikon Lucide (SD Bawah `pencil`, SD Atas `calculator`, SMP `book-open`, SMA/SMK `graduation-cap`), nama jenjang, "4 kelas · 52 siswa". Semua kotak warna `card`, tidak diberi warna berbeda per jenjang.

### EmptyState
Ikon Lucide 32 dp `muted`, satu kalimat, satu tombol. Contoh: "Belum ada siswa di kelas ini." [Tambah siswa]. Tanpa ilustrasi.

## 7. Layar utama (wireframe)

### Login
```
┌──────────────────────────────┐
│                              │
│  [logo]  The Bil Math        │
│                              │
│  Masuk                       │  title
│  Pakai akun dari admin.      │  muted
│                              │
│  Email                       │
│  [________________________]  │
│  Kata sandi                  │
│  [____________________ ◉ ]  │  ikon Lucide eye
│                              │
│  [        Masuk  →        ]  │  primary
│                              │
│  Lupa sandi? Hubungi admin.  │  caption
└──────────────────────────────┘
```

### Beranda
```
┌──────────────────────────────┐
│ Bu Rina            (✓ Tersinkron)
│ Rabu, 3 Desember             │
│                              │
│ JADWAL HARI INI              │
│ ┌──────────────────────────┐ │
│ │ 15.00  Kelas 5 Sore   ● │ │  ● kuning = belum diisi
│ │        Matematika  [Isi]│ │
│ ├──────────────────────────┤ │
│ │ 16.30  Kelas 8 A      ✓ │ │
│ │        IPA     28/30 H  │ │
│ └──────────────────────────┘ │
│                              │
│ JENJANG                      │
│ ┌───────────┐ ┌───────────┐  │
│ │ ✎ SD Bawah│ │ ⌗ SD Atas │  │
│ │ 3 kls·41  │ │ 4 kls·52  │  │
│ └───────────┘ └───────────┘  │
│ ┌───────────┐ ┌───────────┐  │
│ │ ▢  SMP    │ │ ▢  SMA/SMK│  │
│ └───────────┘ └───────────┘  │
│                              │
│ [ Pusat cetak            > ] │
├──────────────────────────────┤
│  Beranda  Siswa  Cetak  Akun │  navigasi bawah
└──────────────────────────────┘
```

### Input harian
```
┌──────────────────────────────┐
│ ←  Kelas 5 Sore              │
│    Rabu 3 Des · Matematika ▾ │
│ Materi [Pecahan campuran   ] │
│ [Semua hadir] [Nilai sama…]  │
├──────────────────────────────┤
│ (SA) Siti Aisyah  HISA  [85] │
│ (BR) Bima Rizky   HISA  [70] │
│ (CN) Citra N.     H(I)SA [--]│  nilai nonaktif
│ …                            │
├──────────────────────────────┤
│ 27 H·2 I·1 A    [Simpan semua]│ elev2
└──────────────────────────────┘
```

### Evaluasi
```
┌──────────────────────────────┐
│ ←  Evaluasi · November 2026  │
│    Siti Aisyah · 12 dari 30  │
│                              │
│ Fokus      (1)(2)(3)(●)(5)   │
│ Keaktifan  (1)(2)(●)(4)(5)   │
│ Mandiri    (1)(2)(3)(●)(5)   │
│ Disiplin   (1)(2)(3)(4)(●)   │
│   Saran: hadir 100% → 5      │  caption muted
│                              │
│ Sudah dikuasai               │
│ [Penjumlahan pecahan…      ] │
│ (Teliti berhitung) (Cepat…)  │  quick tags
│ Perlu pendalaman             │
│ [                          ] │
│ Rekomendasi untuk ortu       │
│ [                          ] │
├──────────────────────────────┤
│ [Simpan]      [Simpan & lanjut →]│
└──────────────────────────────┘
```

### Pusat cetak
```
┌──────────────────────────────┐
│ Pusat cetak                  │
│ ┌──────────────────────────┐ │
│ │ ▢  Rapor nilai         > │ │
│ │    Per siswa · bulanan   │ │
│ ├──────────────────────────┤ │
│ │ ▢  Laporan perkembangan> │ │
│ ├──────────────────────────┤ │
│ │ ▢  Rekap kehadiran     > │ │
│ ├──────────────────────────┤ │
│ │ ▢  Buku induk          > │ │  hanya admin
│ └──────────────────────────┘ │
│ Terakhir dibuat              │
│ Rapor_Siti-Aisyah_2026-11    │
└──────────────────────────────┘
```

### Pratinjau PDF
```
┌──────────────────────────────┐
│ ←  Rapor · Siti Aisyah       │
│ ┌──────────────────────────┐ │
│ │   [halaman A4, bisa       │ │
│ │    dicubit untuk zoom]    │ │
│ └──────────────────────────┘ │
├──────────────────────────────┤
│ [Cetak] [Simpan] [Satu kelas]│
│ [   Kirim ke WhatsApp ortu  ]│ primary
└──────────────────────────────┘
```

### Data siswa
```
┌──────────────────────────────┐
│ Siswa                    [+] │  + hanya admin
│ [⌕  Cari nama atau NIS     ] │
│ (Semua)(SD Bawah)(SD Atas)…  │  chip saring
│ ┌──────────────────────────┐ │
│ │ (SA) Siti Aisyah         │ │
│ │      Kelas 5 Sore · Aktif│ │
│ └──────────────────────────┘ │
└──────────────────────────────┘
```

Catatan: simbol di wireframe hanya penanda posisi; di aplikasi semuanya ikon Lucide.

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

Teks PDF: judul 14 pt 700, isi 10 pt, tabel 9.5 pt, angka tabular. Baris tabel selang-seling tanpa warna; cukup garis `line` 0.5 pt.

## 9. Identitas

- Sementara belum ada logo resmi: monogram "B" tebal di kotak radius 10 warna `primary`, huruf putih. Ganti dengan logo pemilik begitu tersedia ([pertanyaan terbuka](HANDOFF.md#pertanyaan-untuk-pemilik-bimbel)).
- Ikon aplikasi: monogram yang sama, latar penuh `primary`, *adaptive icon* dengan latar polos.
- Splash: latar `surface`, logo di tengah, tanpa teks slogan.

## 10. Larangan (supaya tidak terasa buatan AI)

- Tanpa gradient, glassmorphism, efek kaca, kilap, neon, atau bayangan berwarna tebal.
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
