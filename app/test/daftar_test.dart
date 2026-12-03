import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_bil_math/screens/daftar.dart';
import 'package:the_bil_math/screens/kode.dart';
import 'package:the_bil_math/theme.dart';

void main() {
  testWidgets('daftar: kolom wajib diperiksa sebelum dikirim', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: buildTheme(), home: const Daftar()),
    );
    final kirim = find.widgetWithText(FilledButton, 'Daftar');
    await tester.ensureVisible(kirim);
    await tester.pumpAndSettle();
    await tester.tap(kirim);
    await tester.pumpAndSettle();
    expect(find.text('Ketik ulang kata sandi.'), findsOneWidget);
    expect(find.text('Isi nama lengkap.'), findsOneWidget);
    expect(find.text('Isi alamat email yang benar.'), findsOneWidget);
    expect(find.text('Kata sandi belum memenuhi syarat.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kode: hanya menerima angka sepanjang kode', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const Kode(email: 'guru@contoh.com'),
      ),
    );
    await tester.enterText(find.byType(TextFormField), '12ab3');
    expect(find.text('123'), findsOneWidget);
    final cek = find.widgetWithText(FilledButton, 'Verifikasi');
    await tester.ensureVisible(cek);
    await tester.pumpAndSettle();
    await tester.tap(cek);
    await tester.pumpAndSettle();
    expect(find.text('Isi kode angka dari email.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
