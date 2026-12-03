import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data.dart';
import 'validasi.dart';

/// Diisi lewat --dart-define-from-file=../env/dev.json
const _url = String.fromEnvironment('SUPABASE_URL');
const _kunci = String.fromEnvironment('SUPABASE_ANON_KEY');
const supabaseSiap = _url != '' && _kunci != '';

final sudahMasuk = ValueNotifier<bool>(false);

final adalahAdmin = ValueNotifier<bool>(false);

/// Persetujuan admin: null = sedang dicek, false = menunggu.
final akunAktif = ValueNotifier<bool?>(true);

Future<void> siapkanAuth() async {
  if (!supabaseSiap) return;
  await Supabase.initialize(url: _url, publishableKey: _kunci);
  final auth = Supabase.instance.client.auth;
  String? idTerakhir;
  void pakai(Session? sesi) {
    final user = sesi?.user;
    // Hanya saat akunnya berganti, bukan tiap token diperbarui.
    if (user?.id != idTerakhir) {
      idTerakhir = user?.id;
      if (user != null) {
        akunAktif.value = null;
        cekAktif();
      }
    }
    final nama = user?.userMetadata?['nama'] as String?;
    if (user != null) namaGuru = nama ?? user.email ?? 'Guru';
    sudahMasuk.value = user != null;
  }

  pakai(auth.currentSession);
  // Tanpa onError, gagal memperbarui token saat offline jadi galat tak tertangani.
  auth.onAuthStateChange.listen(
    (e) => pakai(e.session),
    onError: (Object e) => debugPrint('$e'),
  );
}

const pesanBelumVerifikasi =
    'Akun belum diverifikasi. Masukkan kode yang kami kirim ke email Anda '
    '(cek juga folder spam).';

/// Tanpa kode status berarti tidak sampai ke server; selain itu servernya
/// yang bermasalah, jadi jangan menyalahkan internet pengguna.
String _gagalHubungi(AuthException e) {
  debugPrint('$e');
  return e.statusCode == null
      ? 'Tidak bisa menghubungi server. Periksa internet.'
      : 'Server sedang bermasalah. Coba lagi sebentar lagi.';
}

/// Null kalau kodenya cocok; sesi langsung terbentuk dan gerbang utama
/// pindah sendiri.
Future<String?> verifikasiKode(String email, String kode) async {
  try {
    await Supabase.instance.client.auth.verifyOTP(
      type: OtpType.signup,
      email: email,
      token: kode,
    );
    return null;
  } on AuthRetryableFetchException catch (e) {
    return _gagalHubungi(e);
  } on AuthException catch (e) {
    debugPrint('$e');
    return switch (e.code) {
      'otp_expired' =>
        'Kode salah atau sudah kedaluwarsa. Kirim ulang untuk kode baru.',
      'over_request_rate_limit' => 'Terlalu banyak percobaan. Coba lagi nanti.',
      _ => 'Gagal memverifikasi. Hubungi admin.',
    };
  } catch (e) {
    debugPrint('$e');
    return 'Gagal memverifikasi. Coba lagi.';
  }
}

Future<String?> kirimUlangVerifikasi(String email) async {
  try {
    await Supabase.instance.client.auth.resend(
      type: OtpType.signup,
      email: email,
    );
    return null;
  } on AuthException catch (e) {
    debugPrint('$e');
    return 'Belum bisa mengirim ulang. Tunggu sebentar lalu coba lagi.';
  } catch (e) {
    debugPrint('$e');
    return 'Gagal mengirim ulang.';
  }
}

/// Null kalau berhasil, selain itu kalimat untuk ditampilkan.
Future<String?> masuk(String email, String sandi) async {
  try {
    await Supabase.instance.client.auth.signInWithPassword(
      email: email,
      password: sandi,
    );
    return null;
  } on AuthRetryableFetchException catch (e) {
    return _gagalHubungi(e);
  } on AuthException catch (e) {
    debugPrint('$e');
    return switch (e.code) {
      'invalid_credentials' => 'Email atau kata sandi salah.',
      'email_not_confirmed' => pesanBelumVerifikasi,
      _ => 'Gagal masuk. Hubungi admin.',
    };
  } catch (e) {
    debugPrint('$e');
    return 'Gagal masuk. Coba lagi.';
  }
}

/// Hanya menolak kalau server tegas bilang belum aktif. Saat offline guru tetap
/// bisa masuk (data di server tetap dijaga RLS), tetapi yang sudah tahu belum
/// aktif tetap menunggu. Mengembalikan false kalau server tidak terjangkau.
Future<bool> cekAktif() async {
  try {
    final client = Supabase.instance.client;
    final profil = await client
        .from('profiles')
        .select('aktif, peran')
        .eq('id', client.auth.currentUser!.id)
        .maybeSingle()
        .timeout(const Duration(seconds: 6));
    final aktif = profil?['aktif'] != false;
    adalahAdmin.value = aktif && profil?['peran'] == 'admin';
    akunAktif.value = aktif;
    return true;
  } catch (e) {
    debugPrint('$e');
    adalahAdmin.value = false;
    akunAktif.value = akunAktif.value != false;
    return false;
  }
}

/// `galat` null berarti berhasil; `cekEmail` berarti harus konfirmasi dulu.
Future<({String? galat, bool cekEmail})> daftar(
  String nama,
  String email,
  String sandi,
) async {
  ({String? galat, bool cekEmail}) gagal(String pesan) =>
      (galat: pesan, cekEmail: false);
  try {
    final hasil = await Supabase.instance.client.auth.signUp(
      email: email,
      password: sandi,
      data: {'nama': nama},
    );
    // Untuk email yang sudah terdaftar, Supabase pura-pura berhasil dengan
    // daftar identitas kosong.
    if (hasil.user?.identities?.isEmpty ?? false) {
      return gagal('Email ini sudah terdaftar. Silakan masuk.');
    }
    return (galat: null, cekEmail: hasil.session == null);
  } on AuthRetryableFetchException catch (e) {
    return gagal(_gagalHubungi(e));
  } on AuthException catch (e) {
    debugPrint('$e');
    return gagal(switch (e.code) {
      'signup_disabled' => 'Pendaftaran sedang ditutup. Hubungi admin.',
      'user_already_exists' => 'Email ini sudah terdaftar. Silakan masuk.',
      'weak_password' => 'Kata sandi terlalu lemah. $aturanSandi',
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => 'Terlalu banyak percobaan. Coba lagi nanti.',
      _ => 'Gagal mendaftar. Hubungi admin.',
    });
  } catch (e) {
    debugPrint('$e');
    return gagal('Gagal mendaftar. Coba lagi.');
  }
}

void masukContoh() {
  akunAktif.value = true;
  namaGuru = namaGuruContoh;
  sudahMasuk.value = true;
}

Future<void> keluar() async {
  if (supabaseSiap) {
    try {
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
    } catch (e) {
      debugPrint('$e');
    }
  }
  adalahAdmin.value = false;
  sudahMasuk.value = false;
}

/// Null kalau berhasil. Nama disimpan di tabel profil (dibaca admin) dan di
/// data akun (dibaca aplikasi saat masuk).
Future<String?> ubahNama(String nama) async {
  if (!supabaseSiap) {
    namaGuru = nama;
    return null;
  }
  try {
    final client = Supabase.instance.client;
    // single(): gagal kalau tidak ada baris yang berubah.
    await client
        .from('profiles')
        .update({'nama': nama})
        .eq('id', client.auth.currentUser!.id)
        .select('id')
        .single()
        .timeout(const Duration(seconds: 8));
    await client.auth
        .updateUser(UserAttributes(data: {'nama': nama}))
        .timeout(const Duration(seconds: 8));
    namaGuru = nama;
    return null;
  } catch (e) {
    debugPrint('$e');
    return 'Nama belum tersimpan. Periksa internet lalu coba lagi.';
  }
}
