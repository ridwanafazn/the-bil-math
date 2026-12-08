/// Aturan isian akun. Server tetap harus menegakkan aturan sandinya sendiri.
library;

const aturanSandi = 'Minimal 8 karakter, berisi huruf, angka, dan simbol.';

String? periksaNama(String? v) {
  final nama = (v ?? '').trim();
  // Huruf, spasi, dan tanda yang lazim pada nama bergelar: . , ' -
  final sah = RegExp(r"^[\p{L} .,'’\-]+$", unicode: true).hasMatch(nama);
  final huruf = RegExp(r'\p{L}', unicode: true).allMatches(nama).length;
  if (nama.isEmpty) return 'Isi nama lengkap.';
  if (!sah) return 'Nama tidak boleh berisi angka atau simbol.';
  if (huruf < 3 || RegExp(r'(.)\1{3}').hasMatch(nama)) {
    return 'Isi nama lengkap yang benar.';
  }
  return null;
}

/// Nama kelas: wajib, paling panjang 60 huruf, sama dengan constraint server.
String? periksaNamaKelas(String? v) {
  final nama = (v ?? '').trim();
  if (nama.isEmpty) return 'Isi nama kelas.';
  if (nama.length > 60) return 'Nama kelas terlalu panjang.';
  return null;
}

String? periksaEmail(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s.]+(\.[^@\s.]+)+$').hasMatch((v ?? '').trim())
    ? null
    : 'Isi alamat email yang benar.';

String? periksaSandi(String? v) {
  final s = v ?? '';
  final kuat =
      s.length >= 8 &&
      RegExp(r'[A-Za-z]').hasMatch(s) &&
      RegExp(r'[0-9]').hasMatch(s) &&
      RegExp(r'[^A-Za-z0-9\s]').hasMatch(s);
  return kuat ? null : 'Kata sandi belum memenuhi syarat.';
}
