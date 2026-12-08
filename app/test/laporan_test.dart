import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:the_bil_math/data.dart';
import 'package:the_bil_math/pdf/laporan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // font PDF dibaca dari aset
  // Daftar kelas kosong sampai data dimuat; laporan diuji dengan kelas contoh.
  setUpAll(() => semuaKelas.addAll(jadwalContoh()));

  test('batas predikat', () {
    expect([85, 84, 70, 69, 55, 54].map(predikat).join(), 'ABBCCD');
  });

  test('empat laporan jadi PDF, termasuk cetak sekelas', () async {
    final kelas = semuaKelas.first;
    // PDF_OUT=<folder> menyimpan hasilnya untuk diperiksa mata.
    final out = Platform.environment['PDF_OUT'];
    for (final jenis in Laporan.values) {
      final satu = await buatPdf(
        jenis,
        kelas,
        siswa: jenis.perSiswa ? kelas.siswa.first : null,
      );
      expect(String.fromCharCodes(satu.take(4)), '%PDF');
      if (out != null) File('$out/${jenis.name}.pdf').writeAsBytesSync(satu);
      // Laporan satu siswa harus muat di satu lembar.
      if (jenis.perSiswa) {
        expect(String.fromCharCodes(satu), contains('/Count 1'));
      }
    }
    final sekelas = await buatPdf(Laporan.rapor, kelas);
    // Satu lembar per siswa.
    expect(
      String.fromCharCodes(sekelas),
      contains('/Count ${kelas.siswa.length}'),
    );
  });

  test('nama berkas', () {
    final k = semuaKelas.first;
    expect(
      namaFile(Laporan.rapor, k, siswa: k.siswa.first),
      'Rapor_Aisyah-Putri_2026-11.pdf',
    );
  });
}
