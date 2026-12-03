import 'dart:convert';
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
      expect(besok, hasLength(15));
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

  /// Seperti yang dilakukan sinkron.dart, tanpa server.
  Future<void> kirim(Db dari, Db ke) async {
    final antre = await dari.antrean();
    for (final nama in antre.keys) {
      final isi = await dari.dokumen(nama);
      // Lewat JSON, sama seperti perjalanan lewat server.
      await ke.terima(
        nama,
        jsonDecode(jsonEncode(isi)) as Map<String, dynamic>,
      );
    }
    await dari.selesaiAntre(antre);
  }

  test('dua perangkat: nilai, siswa baru, dan hapus ikut tersinkron', () async {
    final a = Db(NativeDatabase.memory());
    final b = Db(NativeDatabase.memory());
    addTearDown(a.close);
    addTearDown(b.close);
    final ka = (await a.muat(hari)).first;
    await b.muat(hari);

    ka.siswa[0].skor = '88';
    ka.siswa[1].hadir = Hadir.i;
    await a.simpan(ka, hari);
    final baru = await a.tambahSiswa(ka, 'Siswa Pindahan');
    final dihapus = ka.siswa[2].nama;
    await a.hapusSiswa(ka, ka.siswa[2]);
    await kirim(a, b);
    expect(await a.antrean(), isEmpty);

    final kb = (await b.muat(hari)).first;
    expect(
      [kb.siswa[0].skor, kb.siswa[1].hadir, kb.siswa.last.id],
      ['88', Hadir.i, baru.id],
    );
    expect(kb.siswa.map((s) => s.nama), isNot(contains(dihapus)));

    // Perubahan yang belum terkirim tidak ditimpa data server.
    kb.siswa[0].skor = '95';
    await b.simpan(kb, hari);
    await b.terima('sesi:${kb.id}|$hari', {
      'siswa': {
        kb.siswa[0].id: ['H', 10, ''],
      },
    });
    expect((await b.muat(hari)).first.siswa[0].skor, '95');
  });

  test('data lama ber-id acak dipindah ke id tetap tanpa hilang', () async {
    await buka((d) async {
      await d
          .into(d.tabelKelas)
          .insert(
            TabelKelasCompanion.insert(
              id: '11111111-1111-7111-8111-111111111111',
              nama: 'Kelas 5 Sore',
              jam: '15.00',
              mapel: 'Matematika',
              materi: 'Pecahan',
              urutan: 0,
            ),
          );
      const siswa = '22222222-2222-7222-8222-222222222222';
      await d
          .into(d.tabelSiswa)
          .insert(
            TabelSiswaCompanion.insert(
              id: siswa,
              kelasId: '11111111-1111-7111-8111-111111111111',
              nama: 'Aisyah Putri',
              urutan: 0,
            ),
          );
      await d
          .into(d.tabelDraf)
          .insert(
            TabelDrafCompanion.insert(
              kunci: 'arsip:bio|$siswa',
              isi: '{"ortu":"Ibu Lama"}',
            ),
          );
      final k = (await d.muat(hari)).first;
      expect(k.siswa.first.id, isNot(siswa));
      expect((await d.bacaArsip())['bio|${k.siswa.first.id}'], {
        'ortu': 'Ibu Lama',
      });
      expect(await d.antrean(), contains('arsip:bio|${k.siswa.first.id}'));
    });
  });

  test('riwayat contoh diisi sekali dan tidak dikirim', () async {
    final d = Db(NativeDatabase.memory());
    addTearDown(d.close);
    await d.muat(hari);
    await d.isiRiwayatContoh(DateTime.parse(hari));
    final jumlah = (await d.riwayat()).length;
    await d.isiRiwayatContoh(DateTime.parse(hari));
    expect(jumlah, greaterThan(30));
    expect((await d.riwayat()).length, jumlah);
    expect((await d.riwayat()).where((p) => p.tanggal == hari), isEmpty);
    expect(await d.antrean(), isEmpty);
  });

  test('tanggal bahasa Indonesia', () {
    expect(tanggalPanjang(DateTime(2026, 12, 3)), 'Kamis, 3 Desember');
  });
}
