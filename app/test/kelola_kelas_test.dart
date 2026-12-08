import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_bil_math/data.dart';
import 'package:the_bil_math/db.dart';
import 'package:the_bil_math/main.dart';
import 'package:the_bil_math/screens/kelola_kelas.dart';
import 'package:the_bil_math/theme.dart';

void main() {
  test('baris kelas untuk server: private tanpa tingkat, hari terurut', () {
    final k = KelasAdmin(
      nama: '  Private Matematika ',
      jenjang: 4,
      tingkat: 9,
      hari: [5, 3],
      jam: '19.30',
      materi: ' Aljabar ',
    );
    expect(k.barisServer, {
      'nama': 'Private Matematika',
      'jenjang': 'private',
      'tingkat': 0,
      'mapel': 'Matematika',
      'materi': 'Aljabar',
      'hari': [3, 5],
      'jam_mulai': '19.30',
    });
    expect(ringkasHari(k.hari), 'Rab, Jum');
    expect(ringkasHari([]), 'Belum ada jadwal');
    // Tiap jenjang punya kode server dan rentang tingkat yang sama.
    expect(kodeJenjang, hasLength(namaJenjang.length));
    expect(rentangTingkat, hasLength(namaJenjang.length));
  });

  testWidgets('form kelas menolak nama kosong dan tanpa hari', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const FormKelas(null, [(id: 'g1', nama: 'Guru Satu')]),
      ),
    );
    expect(find.text('Kelas baru'), findsOneWidget);
    expect(find.text('Tingkat sekolah'), findsOneWidget);
    expect(find.text('Arsipkan kelas'), findsNothing); // kelas baru

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Isi nama kelas.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Kelas 5 Sore');
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(find.text('Pilih hari mengajar.'), findsOneWidget);

    // Private tidak punya tingkat sekolah.
    await tester.tap(find.text('Private'));
    await tester.pumpAndSettle();
    expect(find.text('Tingkat sekolah'), findsNothing);
    await tester.tap(find.text('SMP'));
    await tester.pumpAndSettle();
    expect(find.text('Tingkat sekolah'), findsOneWidget);
    expect(find.text('Kelas 7'), findsOneWidget);
  });

  testWidgets('guru tanpa kelas melihat penjelasan, bukan layar rusak', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    db = Db(NativeDatabase.memory())..isiContoh = false;
    addTearDown(() => db.close());
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk dengan data contoh'));
    await tester.pumpAndSettle();

    expect(semuaKelas, isEmpty);
    expect(find.text('Belum ada kelas'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Cetak'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Admin perlu menugaskan Anda'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Kalender'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
