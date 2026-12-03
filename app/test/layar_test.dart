import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_bil_math/data.dart';
import 'package:the_bil_math/db.dart';
import 'package:the_bil_math/main.dart';

void main() {
  testWidgets('data siswa, evaluasi, dan layar baru bisa dibuka', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = Db(NativeDatabase.memory());
    addTearDown(() => db.close());
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    Future<void> ketuk(Finder f) async {
      await tester.pumpAndSettle();
      if (f.evaluate().isEmpty) {
        // Daftar malas: gulir sampai barisnya dibuat.
        await tester.scrollUntilVisible(
          f,
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await ketuk(find.text('Masuk dengan data contoh'));
    await ketuk(find.text('Data siswa'));
    await ketuk(find.text('Kelas 8 A'));
    final kelas = semuaKelas.firstWhere((k) => k.nama == 'Kelas 8 A');
    final jumlah = kelas.siswa.length;

    await ketuk(find.text('Tambah siswa'));
    await tester.enterText(find.byType(TextFormField).first, 'Siswa Baru');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await ketuk(find.widgetWithText(FilledButton, 'Simpan'));
    expect(kelas.siswa.length, jumlah + 1);
    await tester.pump(const Duration(seconds: 5)); // pesan "tersimpan" hilang
    await tester.pumpAndSettle();

    final pertama = kelas.siswa.first;
    await ketuk(find.text(pertama.nama));
    await ketuk(find.text('Isi evaluasi'));
    await ketuk(find.text('5').first);
    await ketuk(find.text('Simpan evaluasi'));
    expect(evaluasi(pertama, periodeContoh)['fokus'], '5');
    expect(tester.takeException(), isNull);
  });
}
