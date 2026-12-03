import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_bil_math/data.dart';
import 'package:the_bil_math/db.dart';

void main() {
  late Directory folder;
  late File berkas;
  setUp(() {
    folder = Directory.systemTemp.createTempSync('bilmath');
    berkas = File('${folder.path}/uji.sqlite');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  /// Tiap panggilan = aplikasi ditutup lalu dibuka lagi.
  Future<T> buka<T>(Future<T> Function(Db) aksi) async {
    final d = Db(NativeDatabase(berkas));
    try {
      return await aksi(d);
    } finally {
      await d.close();
    }
  }

  const hari = '2026-12-03';

  test('draf dan simpanan bertahan setelah aplikasi ditutup', () async {
    await buka((d) async {
      final k = (await d.muat(hari)).first;
      expect([k.siswa.length, k.tersimpan, k.berubah], [24, false, false]);
      k.siswa[0].skor = '85';
      k.siswa[1].hadir = Hadir.s;
      k.siswa[1].catatan = 'demam';
      await d.simpanDraf(k, hari);
    });

    await buka((d) async {
      final k = (await d.muat(hari)).first;
      expect([k.tersimpan, k.berubah], [false, true]);
      expect(k.siswa[0].skor, '85');
      expect([k.siswa[1].hadir, k.siswa[1].catatan], [Hadir.s, 'demam']);
      await d.simpan(k, hari);
    });

    await buka((d) async {
      final k = (await d.muat(hari)).first;
      expect([k.tersimpan, k.berubah], [true, false]);
      k.siswa[0].skor = '90'; // koreksi, simpan lagi
      await d.simpan(k, hari);
      final lagi = (await d.muat(hari)).first;
      expect(lagi.siswa[0].skor, '90');
      expect(await d.select(d.tabelSesi).get(), hasLength(1));
      expect(await d.select(d.tabelSesiSiswa).get(), hasLength(24));
    });
  });

  test('hari lain mulai kosong, data contoh tidak digandakan', () async {
    await buka((d) async {
      final k = (await d.muat(hari)).first;
      k.siswa[0].skor = '70';
      await d.simpan(k, hari);
      final besok = await d.muat('2026-12-04');
      expect(besok, hasLength(12));
      expect([besok.first.tersimpan, besok.first.siswa[0].skor], [false, '']);
    });
  });

  test('arsip bertahan dan tidak mengganggu draf', () async {
    await buka((d) async {
      final k = (await d.muat(hari)).first;
      final baru = await d.tambahSiswa(k, 'Siswa Baru');
      await d.tulisArsip('bio|${baru.id}', {'ortu': 'Ibu Uji'});
    });
    await buka((d) async {
      final k = (await d.muat(hari)).first;
      expect(
        [k.siswa.length, k.siswa.last.nama, k.berubah],
        [25, 'Siswa Baru', false],
      );
      expect((await d.bacaArsip())['bio|${k.siswa.last.id}'], {
        'ortu': 'Ibu Uji',
      });
    });
  });

  test('tanggal bahasa Indonesia', () {
    expect(tanggalPanjang(DateTime(2026, 12, 3)), 'Kamis, 3 Desember');
  });
}
