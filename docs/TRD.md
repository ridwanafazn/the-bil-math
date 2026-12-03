# TRD — Rancangan Teknis The Bil Math

| | |
|---|---|
| Versi | 1.0 |
| Tanggal | 3 Desember 2026 |
| Dasar | [PRD](PRD.md) v3.0 |
| Dokumen terkait | [ERD](ERD.md) · [Design](DESIGN.md) · [Focus phase](FOCUS-PHASE.md) |

## 0. Keadaan prototipe

Dokumen ini rancangan tujuan. Yang berlaku di kode per 3 Desember 2026:

| Bagian | Sekarang |
|---|---|
| State dan navigasi | `ValueNotifier` dan `Navigator` biasa, tanpa Riverpod atau go_router |
| Struktur | `app/lib/` datar: `data.dart`, `db.dart`, `sinkron.dart`, `ui.dart`, `screens/`, `pdf/` |
| Database lokal | Drift, nama `bilmath2`, `schemaVersion` 1. Antrean kirim dan cursor menumpang di tabel `draft_sesi` |
| Sinkron | Satu tabel dokumen `catatan_sinkron`, upsert dan tarik per `server_seq`, tanpa RPC, Realtime, atau kerja latar |
| Waktu sinkron | Kirim 5 detik setelah simpan; tarik saat dibuka, saat kembali, dan tiap 5 menit selagi di layar; tombol manual |

Alasan waktunya: data guru paling perlu cepat sampai sesaat setelah disimpan, sedangkan perubahan orang lain jarang, jadi menarik tiap menit hanya membuang baterai dan kuota.

## 1. Gambaran arsitektur

```
┌──────────────────────────── HP Guru / Admin (Flutter) ────────────────────────────┐
│                                                                                     │
│  UI (widgets) ──▶ Riverpod providers ──▶ Repository ──▶ Drift (SQLite lokal)        │
│        ▲                                       │              │                     │
│        └──────── stream (watch query) ◀────────┘              │ outbox              │
│                                                               ▼                     │
│  PDF engine (isolate)          Notifikasi lokal          SyncEngine                 │
│  pdf + printing + share        flutter_local_notif.      push · pull · nudge        │
└───────────────────────────────────────────────────────────────┬─────────────────────┘
                                                                │ HTTPS
                        ┌───────────────────────────────────────▼──────────────────┐
                        │ Supabase                                                  │
                        │  Auth · Postgres (+RLS) · RPC sync_push · Realtime        │
                        │  Edge Functions: create_guru, cloudinary_sign             │
                        └───────────────────────────────┬──────────────────────────┘
                                                        │ signed upload
                                                ┌───────▼───────┐
                                                │  Cloudinary   │ logo, ttd, foto
                                                └───────────────┘
```

Prinsip utama: **UI hanya membaca dan menulis Drift.** Tidak ada layar yang menunggu jaringan. Jaringan hanya urusan `SyncEngine`.

## 2. Stack

| Bagian | Pilihan | Catatan |
|---|---|---|
| Bahasa / framework | Flutter stabil terbaru, Dart 3 | Android saja di v1 |
| State | `flutter_riverpod` | Provider per fitur, tanpa global singleton |
| Navigasi | `go_router` | Redirect berdasarkan status login + peran |
| Database lokal | `drift` + `sqlite3_flutter_libs` | Query reaktif (`watch`) untuk UI |
| Backend | `supabase_flutter` | Auth, RPC, Realtime |
| Background | `workmanager` | Sync berkala 15 menit, syarat ada jaringan |
| Jaringan | `connectivity_plus` | Pemicu sync saat sinyal kembali |
| PDF | `pdf`, `printing` | Render lokal, pratinjau, cetak |
| Simpan file | `media_store_plus` | Ke folder Download tanpa izin di Android 10+ |
| Bagikan | `share_plus`, `url_launcher`, `android_intent_plus` | Share sheet, `wa.me`, intent WhatsApp |
| Notifikasi | `flutter_local_notifications`, `timezone`, `flutter_timezone` | Jadwal inexact |
| Gambar | `image_picker` (photo picker), `http` | Upload ke Cloudinary |
| Ikon | `lucide_icons_flutter` | Ikon garis sederhana |
| Font | Figtree (TTF, dibundel) | Pengganti gratis huruf Gojek; dipakai UI dan PDF |
| Pratinjau pengembangan | Flutter web | Tanpa emulator. Hanya untuk melihat UI; rilis tetap Android. Fitur native (notifikasi, simpan ke Download, intent WhatsApp) harus diuji di HP asli |
| ID | `uuid` (v7) | Bisa diurutkan, dibuat di HP |

Versi paket dikunci di `pubspec.lock` saat F0. Hindari paket yang tidak aktif dirawat lebih dari setahun.

## 3. Struktur folder

```
the-bil-math/
├─ app/                         # proyek Flutter
│  ├─ lib/
│  │  ├─ main.dart
│  │  ├─ app/                   # router, tema, bootstrap
│  │  │  ├─ router.dart
│  │  │  └─ theme/              # tokens.dart, text.dart, theme.dart
│  │  ├─ core/
│  │  │  ├─ db/                 # drift: tables/, daos/, database.dart, migrations
│  │  │  ├─ sync/               # outbox, sync_engine.dart, remote_api.dart, id_remap
│  │  │  ├─ pdf/                # kop.dart, report_*.dart, fonts, batch_runner.dart
│  │  │  ├─ notif/              # scheduler.dart, channels.dart
│  │  │  ├─ files/              # cloudinary_uploader.dart, asset_cache.dart, saver.dart
│  │  │  └─ util/               # predikat.dart, phone.dart, date_id.dart
│  │  ├─ ui/                    # komponen bersama (panel input, baris siswa, ...)
│  │  └─ features/
│  │     ├─ auth/  beranda/  siswa/  input_harian/
│  │     ├─ evaluasi/  cetak/  pengaturan/  admin/
│  ├─ assets/fonts/  assets/img/
│  ├─ test/  integration_test/
│  └─ android/
├─ supabase/
│  ├─ migrations/               # SQL bernomor
│  ├─ functions/                # create_guru/, cloudinary_sign/
│  ├─ tests/                    # pgTAP untuk RLS
│  └─ seed.sql
├─ env/                         # dev.json, prod.json (di-.gitignore), example.json
└─ docs/
```

Setiap fitur berisi `data/` (repository, query Drift), `ui/` (layar, widget khusus), dan `logic/` (provider, aturan). Aturan yang bisa dites tanpa Flutter (predikat, rata-rata, normalisasi nomor) ada di `core/util` sebagai fungsi murni.

## 4. Data lokal (Drift)

- Skema lokal **mencerminkan** tabel server di [ERD](ERD.md), ditambah dua tabel khusus lokal: `outbox` dan `sync_cursor`.
- Setiap tabel yang disinkron punya kolom standar: `id` (UUIDv7 teks), `created_at`, `updated_at`, `updated_by`, `deleted_at`, `server_seq` (null = belum pernah sampai server).
- Hapus = isi `deleted_at`. Query UI selalu menyaring `deleted_at IS NULL`.
- Setiap tulis lewat repository: dalam **satu transaksi Drift**, baris diubah dan satu entri `outbox` ditambahkan. Jadi tidak mungkin data berubah tanpa tercatat untuk dikirim.
- Draf Input Harian disimpan ke tabel lokal `draft_sesi` (tidak disinkron) setiap ada perubahan, dihapus setelah "Simpan semua".
- Migrasi Drift memakai `schemaVersion` + `MigrationStrategy`; setiap migrasi diuji dengan `drift_dev schema steps`.

## 5. Mesin sinkron

### 5.1 Kenapa bukan sinkron berbasis jam HP
Jam HP guru bisa salah beberapa menit sampai beberapa hari. Kalau penanda "sudah sampai mana" memakai `updated_at` dari HP, data bisa terlewat. Karena itu server memberi nomor urut sendiri.

### 5.2 Di server
- Satu sequence global `sync_seq`. Trigger `before insert or update` di setiap tabel sinkron mengisi `server_seq = nextval('sync_seq')` dan `server_updated_at = now()`.
- Semua tulis dari aplikasi masuk lewat satu RPC: `sync_push(ops jsonb)`. Fungsi ini memanggil `pg_advisory_xact_lock(42)` di awal, sehingga tulis antar-guru berurutan. Dengan begitu urutan `server_seq` sama dengan urutan commit, dan pull dengan cursor tidak akan melewatkan baris. Untuk skala bimbel (beberapa guru, puluhan tulis per menit di jam ramai) antrean ini tidak terasa.
- `sync_push` berjalan sebagai **security invoker**, jadi RLS tetap berlaku.
- Idempoten: setiap op punya `op_id` (UUID). Tabel `sync_applied_ops` mencatat op yang sudah diterapkan; op yang sama dikirim ulang akan dilewati.

### 5.3 Push (HP → server)
```
1. Ambil maks. 200 entri outbox, urut created_at.
2. Kirim ke sync_push: [{op_id, table, kind: upsert|delete, row, base_seq}].
3. Server, per op:
   a. sudah ada di sync_applied_ops? lewati.
   b. upsert baris (atau set deleted_at).
   c. kalau base_seq < server_seq baris saat ini → baris sudah diubah orang lain sejak HP ini terakhir melihatnya.
      Tetap terapkan (yang terakhir sampai menang) dan catat versi lama ke sync_conflicts.
   d. kalau melanggar unique sesi (kelas, tanggal, mapel, jam_mulai) → jangan buat sesi baru,
      kembalikan id_remap {id_lokal → id_server}.
4. Respons: {applied: [op_id], remap: [...], rejected: [{op_id, reason}]}.
5. HP: hapus op yang applied dari outbox; terapkan remap (ubah sesi_id di sesi_siswa lokal
   dan di outbox yang belum terkirim); op yang ditolak (mis. RLS) ditandai gagal dan tampil di layar Sinkron.
```

### 5.4 Pull (server → HP)
```
untuk setiap tabel, urut induk ke anak (pengaturan, mapel, kelas, kelas_guru, jadwal, siswa,
sesi, sesi_siswa, evaluasi, quick_tag, periode):
   select * from <tabel> where server_seq > :cursor order by server_seq limit 500
   upsert ke Drift (kecuali baris yang masih punya op di outbox: lokal belum terkirim, jangan ditimpa)
   simpan cursor = server_seq terakhir
   ulangi sampai kosong
```
Push selalu dijalankan sebelum pull.

### 5.5 Kapan sinkron berjalan
- 2 detik setelah tulis terakhir (debounce).
- Saat aplikasi kembali ke depan dan saat sinyal kembali.
- Setiap 15 menit di latar belakang lewat `workmanager` (syarat: ada jaringan).
- Saat ada **colekan Realtime**: aplikasi berlangganan `postgres_changes` pada tabel kecil `change_log` (trigger mengisi `kelas_id` + `server_seq`; RLS hanya meloloskan kelas yang diampu). Colekan hanya memicu pull; datanya tetap diambil lewat pull biasa.
- Gagal → coba lagi dengan jeda 5 s, 15 s, 1 m, 5 m, maks. 15 m.

### 5.6 Tampilan status
`SyncBadge` di beranda: "Tersinkron", "Menyimpan 3 perubahan…", "Offline · 12 perubahan menunggu", atau "Gagal kirim 1 data". Ketuk untuk membuka layar Sinkron: daftar op tertunda/gagal, tombol "Sinkronkan sekarang", waktu sinkron terakhir.

### 5.7 Logout
Kalau outbox tidak kosong, aplikasi menolak logout dan meminta sinkron dulu (atau admin memaksa dengan konfirmasi ganda). Logout menghapus database lokal dan cache file.

## 6. Auth dan hak akses

- Supabase Auth email + kata sandi. Tabel `profiles` (id = `auth.users.id`) menyimpan nama, peran (`admin` | `guru`), nomor HP, status aktif.
- Akun guru dibuat lewat Edge Function **`create_guru`**: memeriksa pemanggil adalah admin, lalu memakai service role untuk `auth.admin.createUser`. Service role key **tidak pernah** ada di aplikasi.
- Atur ulang sandi juga lewat Edge Function yang sama (`action: reset_password`).
- Sesi disimpan oleh `supabase_flutter`. Token kedaluwarsa saat offline tidak memblokir pemakaian lokal; sync menunggu token diperbarui.
- Fungsi bantu SQL: `is_admin()`, `kelas_saya()` (set `kelas_id` dari `kelas_guru` untuk `auth.uid()`).
- Ringkasan RLS (detail per tabel di [ERD](ERD.md#kebijakan-rls)):
  - Admin: semua tabel baca/tulis.
  - Guru: baca `pengaturan`, `mapel`, `quick_tag`, `periode`; baca `kelas`, `jadwal`, `siswa` untuk `kelas_saya()`; baca/tulis `sesi`, `sesi_siswa`, `evaluasi` untuk `kelas_saya()`; ubah `sesi_siswa` hanya sampai 7 hari setelah tanggal sesi.
- Uji RLS memakai pgTAP di `supabase/tests/` dan wajib lulus di CI.

## 7. NIS otomatis

Trigger `before insert` pada `siswa`: kalau `nis` kosong, isi `TBM-<tahun tgl_masuk>-<lpad(nextval per tahun, 4)>` memakai tabel `nis_counter(tahun, terakhir)` dengan `for update`. Nilai kembali ke HP lewat pull berikutnya.

## 8. File dan Cloudinary

- Edge Function **`cloudinary_sign`**: menerima `{jenis: logo|ttd|foto_siswa, ref_id}`, memeriksa hak (logo/ttd hanya admin), lalu mengembalikan `signature`, `timestamp`, `api_key`, `folder = thebilmath/<jenis>`, `public_id`. API secret disimpan di Supabase secrets.
- HP mengunggah langsung ke Cloudinary dengan parameter tertanda itu, lalu menyimpan `public_id` dan `secure_url` di baris terkait (via outbox seperti data lain).
- Saat pull, `AssetCache` mengunduh versi kecil (`w_600,f_png` untuk logo/ttd; `w_256,c_fill,g_face,f_jpg` untuk foto) ke folder dokumen aplikasi. PDF dan UI hanya membaca file cache, sehingga tetap jalan offline.
- Foto siswa opsional; kalau tidak ada, tampil inisial.

> Alternatif kalau ingin satu vendor: Supabase Storage (1 GB gratis) bisa menggantikan Cloudinary tanpa mengubah alur selain uploader.

## 9. Mesin PDF

- Satu builder per laporan di `core/pdf/`: `buku_induk`, `rekap_kehadiran`, `rapor_nilai`, `laporan_perkembangan`. Semua memakai komponen bersama `Kop`, `IdentitasSiswa`, `TandaTangan`, `Footer` (nomor halaman + "Dicetak dari aplikasi The Bil Math, <tanggal>").
- Data disiapkan dulu di isolate utama (query Drift → objek polos), lalu `Isolate.run` membangun byte PDF. Font dan gambar dikirim sebagai `Uint8List`.
- Grafik tren nilai: `pw.Chart` dengan `LineDataSet`, maks. 12 titik (rata-rata per minggu/bulan).
- Figtree (400 dan 700) ditanam di PDF dari `assets/fonts`. Hanya huruf Latin: huruf di luar itu (misalnya Arab) tidak tercetak.
- Pratinjau, cetak, dan bagikan lewat `printing` (`PdfPreview`, `layoutPdf`, `sharePdf`).
- Ukuran A4, margin 15 mm, warna hanya biru primary + abu (aman dicetak hitam putih).
- **Cetak satu kelas**: `BatchRunner` memproses siswa satu per satu, mengirim progres lewat stream, bisa dibatalkan, menulis tiap file lalu membuat file gabungan. Selesai di latar belakang → notifikasi.
- Nama file: `Rapor_<NamaSiswa>_<Periode>.pdf`, contoh `Rapor_Siti-Aisyah_2026-11.pdf`.
- Simpan ke `Download/TheBilMath/<Kelas>/<Periode>/` lewat MediaStore. Android 8–9: perlu `WRITE_EXTERNAL_STORAGE` (dibatasi `maxSdkVersion=28`).

## 10. WhatsApp

WhatsApp tidak punya cara resmi untuk mengirim file langsung ke nomor tertentu. Urutan yang dipakai:

1. **Kirim PDF** → coba intent `ACTION_SEND` ke paket `com.whatsapp` (lalu `com.whatsapp.w4b`) dengan extra `jid = <62…>@s.whatsapp.net` dan file PDF. Ini cara tidak resmi; kalau gagal atau WhatsApp menolak, langsung jatuh ke langkah 2.
2. **Share sheet** (`share_plus`) dengan PDF + teks: "Assalamu'alaikum, Bapak/Ibu. Berikut rapor <Nama> periode <Periode> dari The Bil Math." Guru memilih kontak sendiri.
3. Tombol terpisah **Buka chat** → `https://wa.me/<62…>?text=…` untuk membuka percakapan yang tepat.

Templat pesan bisa diubah admin di Pengaturan.

## 11. Notifikasi

- Kanal Android: `jadwal` (pengingat kelas), `tugas` (absensi/evaluasi belum diisi), `sistem` (sinkron, PDF selesai). Masing-masing bisa dimatikan dari pengaturan aplikasi dan sistem.
- Semua jadwal memakai `zonedSchedule` dengan `AndroidScheduleMode.inexactAllowWhileIdle`. Tidak memakai exact alarm (tidak perlu izin khusus, aman untuk kebijakan Play).
- ID notifikasi deterministik: hash dari `jadwal_id + tanggal + jenis`. Saat sesi untuk slot itu tersimpan (oleh guru ini atau tersinkron dari guru lain), notifikasi "belum diisi" dibatalkan dengan ID yang sama.
- `NotifScheduler.rebuild()` menjadwalkan ulang 7 hari ke depan; dipanggil saat aplikasi dibuka, setelah pull mengubah `jadwal`, dan setelah HP menyala ulang.
- "Data belum terkirim > 24 jam" dan "PDF selesai" dipicu dari tugas `workmanager` / `BatchRunner`, bukan dijadwalkan.
- FCM (push dari server) baru di fase "nanti".

## 12. Izin Android

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="28"/>

<queries>
  <package android:name="com.whatsapp"/>
  <package android:name="com.whatsapp.w4b"/>
  <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
</queries>
```

| Izin | Kapan diminta | Kalau ditolak |
|---|---|---|
| Notifikasi (Android 13+) | Pertama kali guru membuka Jadwal, dengan satu kalimat alasan | Aplikasi tetap jalan; beranda menampilkan kartu kecil "Pengingat mati" dengan tombol ke pengaturan |
| Penyimpanan (Android 8–9) | Saat pertama menyimpan PDF | Tawarkan Share sebagai ganti simpan |

Tidak meminta kamera, kontak, lokasi, atau exact alarm. Foto memakai Android Photo Picker (tanpa izin).

- `minSdk 26` (Android 8.0). `targetSdk` mengikuti syarat Play Store saat rilis.
- `applicationId`: `id.thebilmath.app` (ganti kalau pemilik punya domain).

## 13. Konfigurasi dan rahasia

- `env/dev.json`, `env/prod.json` (di-`.gitignore`), dibaca dengan `--dart-define-from-file`. Isinya hanya yang aman di APK: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `CLOUDINARY_CLOUD_NAME`.
- Di Supabase secrets: `SUPABASE_SERVICE_ROLE_KEY` (bawaan Edge Functions), `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`.
- `env/example.json` di-commit sebagai contoh.

## 14. Pengujian

| Lapisan | Alat | Yang dites |
|---|---|---|
| Fungsi murni | `flutter test` | Predikat, rata-rata kelas, normalisasi nomor WA, rentang periode |
| Repository + Drift | Drift in-memory | Tulis selalu menambah outbox, soft delete, query siswa per kelas |
| Sync engine | Fake `RemoteApi` | Push/pull, retry, id remap sesi, baris tertunda tidak tertimpa pull |
| SQL / RLS | pgTAP (`supabase test db`) | Guru A tidak bisa baca siswa kelas guru B; batas 7 hari; NIS |
| Widget | `flutter test` | Keypad pindah otomatis, kehadiran mengosongkan nilai, ringkasan menghitung benar |
| PDF | Golden raster (`printing` → PNG) | Tata letak 4 laporan tidak bergeser |
| Integrasi | `integration_test` di emulator | Login → input kelas offline → online → data ada di server |
| Lapangan | 2–3 guru, 1 minggu | Target waktu < 2 menit, PDF dicetak di printer bimbel |

CI (GitHub Actions): `flutter analyze`, `dart format --set-exit-if-changed`, `flutter test`, `supabase db lint`, `supabase test db`.

## 15. Rilis

1. Pilot: APK bertanda tangan dibagikan langsung ke guru (aktifkan "instal dari sumber tidak dikenal").
2. Setelah stabil: Play Console, jalur Internal testing (maks. 100 penguji), lalu Produksi kalau diperlukan.
3. Versi: `MAJOR.MINOR.PATCH+build`. Changelog singkat dalam Bahasa Indonesia ditampilkan di layar Tentang.

## 16. Catatan keamanan dan privasi

- Data siswa termasuk nomor HP ortu dan tanggal lahir anak. Simpan seperlunya, jangan pernah dikirim ke layanan lain selain Supabase dan Cloudinary (foto).
- Database lokal tidak dienkripsi di v1 (mengandalkan enkripsi bawaan Android + kunci layar HP). Kunci aplikasi dengan PIN ada di daftar "nanti".
- Log error disimpan lokal (maks. 1 MB, berputar) dan bisa diekspor admin lewat Share. Tidak ada analitik pihak ketiga di v1.
