import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_bil_math/data.dart';
import 'package:the_bil_math/db.dart';
import 'package:the_bil_math/main.dart';

void main() {
  test('aturan ketik nilai', () {
    expect(ketikNilai('', '8'), ('8', false));
    expect(ketikNilai('8', '5'), ('85', true));
    expect(ketikNilai('1', '0'), ('10', false));
    expect(ketikNilai('10', '0'), ('100', true));
    expect(ketikNilai('10', '5'), ('5', false)); // 105 tidak sah, mulai ulang
    expect(ketikNilai('0', '7'), ('7', false));
  });

  testWidgets('isi nilai pindah otomatis dan tersimpan', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = Db(NativeDatabase.memory());
    addTearDown(() => db.close());
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(seconds: 2)); // splash
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk dengan data contoh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Isi absensi dan nilai'));
    await tester.pumpAndSettle();
    Future<void> ketuk(String t) async {
      await tester.tap(find.text(t).last);
      await tester.pumpAndSettle();
    }

    await ketuk('8');
    await ketuk('5'); // siswa 1 = 85, pindah
    await ketuk('Izin'); // siswa 2 izin, pindah
    await ketuk('9');
    await ketuk('0'); // siswa 3 = 90
    final s = jadwalHariIni.first.siswa;
    expect([s[0].skor, s[1].hadir, s[2].skor], ['85', Hadir.i, '90']);

    await ketuk('Simpan semua');
    expect(jadwalHariIni.first.tersimpan, isTrue);
    // Yang tersimpan sama dengan yang diketik, dibaca ulang dari database.
    final ulang = (await db.muat(tanggalIsian)).first.siswa;
    expect(
      [ulang[0].skor, ulang[1].hadir, ulang[2].skor],
      ['85', Hadir.i, '90'],
    );
    expect(find.text('Kelas 8 A'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
