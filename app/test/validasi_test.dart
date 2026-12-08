import 'package:flutter_test/flutter_test.dart';
import 'package:the_bil_math/validasi.dart';

void main() {
  test('nama', () {
    for (final ok in ['Fahmi Abdul Mughni S.Pd, M.Pd.', "Nur 'Aini", 'Ali']) {
      expect(periksaNama(ok), isNull, reason: ok);
    }
    for (final buruk in ['', 'ab', '12345', 'Budi99', 'aaaaa', '....', '@@@']) {
      expect(periksaNama(buruk), isNotNull, reason: buruk);
    }
  });

  test('nama kelas: wajib dan paling panjang 60 huruf', () {
    for (final ok in ['Kelas 5 Sore', 'Private Matematika', 'A']) {
      expect(periksaNamaKelas(ok), isNull, reason: ok);
    }
    for (final buruk in ['', '   ', 'x' * 61]) {
      expect(periksaNamaKelas(buruk), isNotNull, reason: buruk);
    }
  });

  test('email', () {
    expect(periksaEmail('guru.satu+uji@contoh.co.id'), isNull);
    for (final buruk in ['', 'a@', '@b.com', 'a@b', 'a b@c.com', 'a@b..com']) {
      expect(periksaEmail(buruk), isNotNull, reason: buruk);
    }
  });

  test('kata sandi: 8 karakter, huruf, angka, simbol', () {
    expect(periksaSandi('rahasia1!'), isNull);
    for (final buruk in [
      'a1!',
      'abcdefgh',
      'abcd1234',
      'abcd!!!!',
      '1234!!!!',
    ]) {
      expect(periksaSandi(buruk), isNotNull, reason: buruk);
    }
  });
}
