import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:printing/printing.dart';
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

    // Kembali ke akar, buka kalender, lalu ubah nama lewat tab Profil.
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .popUntil((r) => r.isFirst);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Kalender'));
    await tester.pumpAndSettle();
    expect(find.text(jadwalHariIni.first.nama), findsWidgets);

    await tester.tap(find.bySemanticsLabel('Profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Guru Pengganti');
    await ketuk(find.widgetWithText(FilledButton, 'Simpan nama'));
    expect(namaGuru, 'Guru Pengganti');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Hari ini'));
    await tester.pumpAndSettle();
    // Beranda masih tergulir ke bawah; kembali ke kepala halaman.
    await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('Guru Pengganti'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Pratinjau PDF baru dibuat setelah ikon mata ditekan.
    await tester.tap(find.bySemanticsLabel('Cetak'));
    await tester.pumpAndSettle();
    expect(find.byType(PdfPreview), findsNothing);
    await tester.tap(find.byTooltip('Lihat pratinjau'));
    await tester.pump();
    expect(find.byType(PdfPreview), findsOneWidget);
  });
}
