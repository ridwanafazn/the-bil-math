# ERD — Struktur Data The Bil Math

Dasar: [PRD](PRD.md) · Cara sinkron: [TRD §5](TRD.md#5-mesin-sinkron)

Satu skema dipakai di dua tempat: Postgres (Supabase) dan SQLite (Drift) di HP. Bedanya hanya di tabel khusus server dan khusus lokal di bagian bawah.

## Diagram

```mermaid
erDiagram
    profiles ||--o{ kelas_guru : "mengampu"
    kelas    ||--o{ kelas_guru : "diampu oleh"
    kelas    ||--o{ jadwal : "punya"
    mapel    ||--o{ jadwal : "diajarkan di"
    profiles ||--o{ jadwal : "mengajar"
    kelas    ||--o{ siswa : "berisi"
    kelas    ||--o{ sesi : "pertemuan"
    mapel    ||--o{ sesi : "mapel"
    profiles ||--o{ sesi : "dicatat oleh"
    jadwal   |o--o{ sesi : "berasal dari"
    sesi     ||--o{ sesi_siswa : "baris siswa"
    siswa    ||--o{ sesi_siswa : "hadir di"
    siswa    ||--o{ evaluasi : "dievaluasi"
    periode  ||--o{ evaluasi : "periode"
    profiles ||--o{ evaluasi : "ditulis oleh"
    kelas    ||--o{ evaluasi : "saat di kelas"

    profiles {
        uuid id PK "sama dengan auth.users.id"
        text nama
        peran peran "admin | guru"
        text no_hp
        text ttd_public_id "Cloudinary, opsional"
        text ttd_url
        bool aktif
    }
    kelas {
        uuid id PK
        jenjang jenjang "sd_bawah | sd_atas | smp | sma_smk | private"
        smallint tingkat "1 sampai 12, 0 untuk private"
        text nama "mis. Kelas 5 Sore"
        text mapel
        text materi "topik awal, boleh kosong"
        smallint[] hari "1 Senin sampai 7 Minggu"
        text jam_mulai "mis. 15.00"
        text peminatan "IPA | IPS | Kejuruan | UTBK, opsional"
        smallint urutan
        bool aktif
    }
    kelas_guru {
        uuid id PK
        uuid kelas_id FK
        uuid guru_id FK
        peran_kelas peran "pengampu | wali"
    }
    mapel {
        uuid id PK
        text nama
        jenjang jenjang "null = semua jenjang"
        smallint urutan
        bool aktif
    }
    jadwal {
        uuid id PK
        uuid kelas_id FK
        uuid mapel_id FK "opsional"
        uuid guru_id FK
        smallint hari "1 Senin sampai 7 Minggu"
        time jam_mulai
        time jam_selesai
        bool aktif
    }
    siswa {
        uuid id PK
        text nis UK "TBM-2026-0042, diisi server"
        text nama_lengkap
        jk jk "L | P"
        text tempat_lahir
        date tgl_lahir
        uuid kelas_id FK "kelas saat ini"
        text asal_sekolah
        text kelas_formal
        text nama_ortu
        text no_wa_ortu "format 62..."
        date tgl_masuk
        status_siswa status "aktif | cuti | lulus | keluar"
        text foto_public_id
        text foto_url
    }
    sesi {
        uuid id PK
        uuid kelas_id FK
        uuid mapel_id FK
        uuid guru_id FK
        uuid jadwal_id FK "opsional"
        date tanggal
        time jam_mulai "opsional"
        text materi
        text catatan
    }
    sesi_siswa {
        uuid id PK
        uuid sesi_id FK
        uuid siswa_id FK
        hadir hadir "H | I | S | A"
        smallint skor "0 sampai 100, boleh null"
        text catatan
    }
    periode {
        uuid id PK
        jenis_periode jenis "bulanan | semester"
        text label "November 2026"
        date mulai
        date selesai
    }
    evaluasi {
        uuid id PK
        uuid siswa_id FK
        uuid kelas_id FK
        uuid guru_id FK
        uuid periode_id FK
        smallint skor_fokus "1 sampai 5"
        smallint skor_aktif
        smallint skor_mandiri
        smallint skor_disiplin
        text materi_dikuasai
        text materi_kurang
        text rekomendasi
        text catatan_guru
    }
    quick_tag {
        uuid id PK
        kolom_tag kolom "dikuasai | kurang | rekomendasi | catatan"
        jenjang jenjang "null = semua"
        text teks
        smallint urutan
    }
    pengaturan {
        uuid id PK "satu baris saja"
        text nama_bimbel
        text alamat
        text telepon
        text kota
        text logo_url
        text pimpinan_nama
        text pimpinan_ttd_url
        smallint ambang_a
        smallint ambang_b
        smallint ambang_c
        text templat_wa
        date smt_ganjil_mulai
        date smt_genap_mulai
    }
```

## Kolom standar (semua tabel di diagram)

| Kolom | Tipe | Diisi oleh | Fungsi |
|---|---|---|---|
| `id` | uuid (v7) | HP | Kunci utama, dibuat sebelum ada internet |
| `created_at` | timestamptz | HP | Info saja |
| `updated_at` | timestamptz | HP | Info saja, **tidak** dipakai untuk sinkron |
| `updated_by` | uuid → profiles | HP | Siapa yang terakhir mengubah |
| `deleted_at` | timestamptz null | HP | Hapus lunak; baris tetap ada supaya hapusnya ikut tersinkron |
| `server_seq` | bigint | Trigger server | Nomor urut global untuk cursor pull |
| `server_updated_at` | timestamptz | Trigger server | Waktu menurut server |

Diagram tidak mengulang kolom ini supaya mudah dibaca.

## Kamus data dan aturan

### profiles
- Dibuat trigger saat akun Auth dibuat (dari dashboard, atau nanti Edge Function `create_guru`), tidak lewat outbox.
- Akun baru: peran `guru`, `aktif = false`. Semua kebijakan RLS mensyaratkan akun aktif. Peran tidak pernah dibaca dari metadata pengguna.
- `ttd_url` dipakai di kolom tanda tangan guru/wali kelas pada rapor.

### kelas
- `jenjang` + `tingkat` harus cocok: `sd_bawah` 1–3, `sd_atas` 4–6, `smp` 7–9, `sma_smk` 10–12 (check constraint).
- Kelas `private` bertingkat 0 (constraint diperbaiki di `0004`).
- `mapel`, `materi`, `hari`, dan `jam_mulai` ditambahkan `0004` sebagai jadwal sederhana di dalam kelas. Tabel `jadwal` per mapel belum dipakai.
- `dibuat_oleh` (`0005`) diisi server dari akun yang membuat kelas. Kelas lama bernilai null.
- Nama kelas unik per pembuat di antara kelas aktif, tanpa membedakan huruf besar dan spasi tepi. Dua guru boleh sama-sama punya "Kelas 5 Sore". Kelas diarsipkan lewat `deleted_at`; nama kelas arsip boleh dipakai lagi.
- Guru membuat kelas lewat fungsi `buat_kelas(...)` (`0005`): kelas dan baris `kelas_guru` untuk pembuatnya dibuat sekaligus. Insert langsung ke `kelas` tetap hanya untuk admin. Admin yang membuat kelas tidak ikut menjadi pengampu.
- Guru pengampu boleh mengubah isi kelas (nama, jenjang, mapel, jadwal, topik). Hanya pembuat atau admin yang boleh mengarsipkan; kelas tanpa pembuat hanya bisa diarsipkan admin. Trigger `jaga_kelas` menolak pergantian `dibuat_oleh` dan `id`.
- Menugaskan guru lain lewat `kelas_guru` tetap hanya admin. Guru membaca kelas yang ditugaskan dan belum diarsipkan (`kelas_saya()` ikut menyaringnya).
- Contoh nama: "Kelas 5 Sore", "Kelas 12 IPA – UTBK".

### kelas_guru
- Unique `(kelas_id, guru_id)`. Mencabut guru = mengisi `deleted_at`; menugaskan lagi = mengosongkannya (upsert).
- Satu kelas boleh punya banyak guru, dan satu guru banyak kelas.
- `wali` = guru yang namanya tercetak di rapor. Kalau tidak ada wali, dipakai guru pengampu pertama.

### jadwal
- Jadwal mingguan berulang. Pertemuan pengganti cukup dicatat sebagai `sesi` tanpa `jadwal_id`.
- Check `jam_selesai > jam_mulai`.

### siswa
- `nis` unique, dibuat trigger dari `nis_counter` kalau kosong.
- `no_wa_ortu` dinormalisasi di HP: `08xx` → `628xx`, buang spasi dan tanda hubung.
- Pindah kelas cukup ubah `kelas_id`; riwayat tetap utuh karena nilai menempel ke `sesi.kelas_id`.

### sesi
- Satu baris = satu pertemuan.
- Unique `(kelas_id, tanggal, mapel_id, coalesce(jam_mulai, '00:00'))` untuk baris yang `deleted_at is null`. Kalau dua guru membuat sesi yang sama saat offline, `sync_push` menggabungkannya dan mengembalikan `id_remap`.

### sesi_siswa
- Unique `(sesi_id, siswa_id)`.
- Check: `skor between 0 and 100`, dan `skor is null` kalau `hadir <> 'H'`.
- Bawaan `hadir = 'H'`.

### periode
- `bulanan` dibuat otomatis oleh server tiap awal bulan (cron `pg_cron`) atau oleh admin; `semester` dibuat admin dari tanggal di `pengaturan`.
- Laporan mingguan tidak butuh baris periode: rentangnya dihitung Senin–Minggu.

### evaluasi
- Unique `(siswa_id, periode_id)` untuk baris aktif.
- Check setiap skor `between 1 and 5`.

### quick_tag
- Diisi seed awal (± 10 kalimat per kolom), bisa diubah admin.

### pengaturan
- Tepat satu baris (id tetap `00000000-0000-0000-0000-000000000001`).
- Bawaan ambang: A 85, B 70, C 55.
- Bawaan `templat_wa`: `Assalamu'alaikum, Bapak/Ibu {ortu}. Berikut {laporan} {siswa} periode {periode} dari The Bil Math. Terima kasih.`

## Tabel khusus server (tidak disinkron ke HP)

| Tabel | Kolom | Fungsi |
|---|---|---|
| `sync_applied_ops` | `op_id` PK, `user_id`, `applied_at` | Idempotensi push. Dibersihkan setelah 30 hari |
| `sync_conflicts` | `id`, `tabel`, `row_id`, `versi_lama` jsonb, `versi_baru` jsonb, `oleh`, `pada` | Jejak saat dua orang mengubah baris yang sama. Dilihat admin di layar Sinkron |
| `change_log` | `id` bigserial, `kelas_id`, `server_seq`, `pada` | Sumber colekan Realtime. Dibersihkan setelah 1 hari |
| `nis_counter` | `tahun` PK, `terakhir` | Nomor urut NIS per tahun masuk |

## Tabel sementara `catatan_sinkron`

Dipakai prototipe sebagai ganti sinkron relasional (`0003`, dipisah per kelas oleh `0004`). Hapus setelah tabel di atas dipakai.

| Kolom | Isi |
|---|---|
| `kunci` | PK. `sesi:<kelas>\|<tanggal>` atau `arsip:<jenis>\|...` |
| `isi` | jsonb, maks. 64 KB |
| `kelas_id` | FK ke `kelas`. Null hanya untuk `arsip:pengaturan` (kop surat) |
| `server_seq`, `server_updated_at`, `updated_by` | diisi trigger |

RLS: admin membaca dan menulis semuanya. Guru membaca dan menulis dokumen yang `kelas_id in kelas_saya()`, dan hanya membaca kop surat (`kelas_id is null` dan `kunci = 'arsip:pengaturan'`). Akun belum aktif tidak melihat apa pun. Tidak ada hapus. Constraint menjaga kunci: `arsip:pengaturan` wajib tanpa kelas, kunci lain wajib punya kelas, dan `sesi:<kelas>|...` wajib memuat `kelas_id` yang sama. Aplikasi mengisi `kelas_id` dari kunci dokumen atau dari kelas siswanya, dan tidak mengirim dokumen yang kelasnya tidak dikenal.

## Tabel khusus lokal (Drift saja)

| Tabel | Kolom | Fungsi |
|---|---|---|
| `outbox` | `seq` autoinc, `op_id`, `tabel`, `row_id`, `kind` (upsert/delete), `payload` json, `base_seq`, `created_at`, `attempts`, `last_error` | Antrean perubahan yang belum terkirim |
| `sync_cursor` | `tabel` PK, `last_seq` | Sampai mana pull sudah berjalan per tabel |
| `draft_sesi` | `key` PK (kelas+tanggal+mapel), `payload` json, `updated_at` | Draf Input Harian sebelum "Simpan semua" |
| `asset_cache` | `url` PK, `path`, `fetched_at` | File logo/ttd/foto yang sudah diunduh |

## Index

| Tabel | Index |
|---|---|
| Semua tabel sinkron | `(server_seq)` |
| `siswa` | `(kelas_id, status)`, `(lower(nama_lengkap))`, `nis` unique |
| `sesi` | `(kelas_id, tanggal)` |
| `sesi_siswa` | `(siswa_id)`, `(sesi_id, siswa_id)` unique |
| `evaluasi` | `(siswa_id, periode_id)` |
| `jadwal` | `(guru_id, hari)` |

## Kebijakan RLS

Fungsi bantu: `is_admin()` dan `kelas_saya()` (kelas dari `kelas_guru` untuk `auth.uid()`).

| Tabel | Admin | Guru: baca | Guru: tulis |
|---|---|---|---|
| `profiles` | semua | dirinya + guru lain (nama saja, lewat view `guru_publik`) | dirinya: `nama`, `no_hp`, `ttd_*` |
| `kelas` | semua | `id in kelas_saya()` | buat lewat `buat_kelas()`; update kalau `id in kelas_saya()`, arsip hanya pembuat |
| `jadwal` | semua | `kelas_id in kelas_saya()` | — |
| `kelas_guru` | semua | baris miliknya | — |
| `mapel`, `quick_tag`, `periode`, `pengaturan` | semua | semua | — |
| `siswa` | semua | `kelas_id in kelas_saya()` | — |
| `sesi` | semua | `kelas_id in kelas_saya()` | insert/update kalau `kelas_id in kelas_saya()` |
| `sesi_siswa` | semua | lewat `sesi` | insert/update lewat `sesi`, dan `sesi.tanggal >= current_date - 7` |
| `evaluasi` | semua | `kelas_id in kelas_saya()` | insert/update kalau `kelas_id in kelas_saya()` |
| `change_log` | semua | `kelas_id in kelas_saya()` atau `kelas_id is null` | — |

Hapus (`deleted_at`) mengikuti hak update. Tidak ada `delete` fisik dari aplikasi.

Tambahan di [migrasi](../supabase/migrations/0001_skema_awal.sql): `updated_by` diisi server dari akun yang login; guru hanya bisa menambah sesi dan evaluasi atas namanya sendiri; sesi yang lebih dari 7 hari tidak bisa diubah guru (supaya batas nilai tidak diakali dengan memajukan tanggal).
