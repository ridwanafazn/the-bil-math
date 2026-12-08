# Rilis dan pembaruan aplikasi

Aplikasi memeriksa GitHub Releases saat dibuka dan lewat Profil, Cek pembaruan. Kalau ada build yang lebih besar, muncul catatan Yang baru dan tombol Perbarui. Aplikasi mengunduh apk, lalu Android meminta pengguna mengetuk Pasang satu kali. Data di HP tetap ada.

## Kunci rilis

Android hanya memperbarui aplikasi kalau apk baru ditandatangani kunci yang sama dengan yang terpasang. Kunci dibuat sekali, disimpan **di luar repo**, dan dicadangkan di tempat lain. Kalau kunci hilang, semua HP harus memasang ulang aplikasi.

1. Buat kunci. Perintah meminta kata sandi dan identitas; ingat kata sandinya.

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.bilmath" | Out-Null
keytool -genkeypair -v -keystore "$env:USERPROFILE\.bilmath\rilis.jks" -alias rilis -keyalg RSA -keysize 2048 -validity 10000
```

2. Buat `app/android/key.properties` (sudah diabaikan git):

```
storeFile=C:/Users/NAMA/.bilmath/rilis.jks
storePassword=KATA_SANDI
keyAlias=rilis
keyPassword=KATA_SANDI
```

3. Catat sidik jari sertifikat di `tool/sidik-kunci.txt`, satu baris SHA-256 huruf kecil tanpa titik dua. Skrip rilis menolak apk yang sidik jarinya berbeda.

Tanpa `key.properties`, `flutter build apk --release` sengaja gagal.

## Menerbitkan versi baru

1. Naikkan `version` di `app/pubspec.yaml`, mis. `1.0.2+3`. Build harus lebih besar dari sebelumnya; aplikasi membandingkan build, bukan teks versi.
2. Tambah bagian `## 1.0.2+3` di `app/assets/CHANGELOG.md`: butir pendek tentang yang berubah. Tanpa tanda kurung, `&`, atau garis miring, sama seperti teks lain di aplikasi.
3. Commit dan push ke `main`.
4. Jalankan skrip. Ia membangun apk, memeriksa tanda tangan, lalu membuat rilis `v1.0.2+3` dengan catatan dari CHANGELOG.

```powershell
powershell -File tool/rilis.ps1
```

Apk di rilis publik karena repo publik, dan memuat isi `env/dev.json`. Isinya hanya alamat Supabase dan kunci publishable. Jangan pernah memasukkan service role ke berkas itu.

## Pembaruan pertama di tiap HP

Android meminta izin Pasang aplikasi tidak dikenal untuk The Bil Math. Ketuk Pengaturan, nyalakan izinnya, kembali ke aplikasi, lalu ketuk Perbarui lagi. Izin ini hanya sekali. Beri tahu guru sebelum pembaruan pertama.

## Uji tanpa menerbitkan

`--dart-define=UPDATE_URL=...` mengganti alamat rilis. Sajikan JSON berformat GitHub dari komputer, lalu `adb reverse tcp:8000 tcp:8000` dan pakai `http://localhost:8000/latest.json`. Hanya localhost dan 127.0.0.1 yang boleh http; selain itu wajib https.
