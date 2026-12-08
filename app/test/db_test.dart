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
      expect([k.siswa.length, k.tersimpan, k.berubah], [2, false, false]);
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
      expect(await d.select(d.tabelSesiSiswa).get(), hasLength(2));
    });
  });

  test('hari lain mulai kosong, data contoh tidak digandakan', () async {
    await buka((d) async {
      final k = (await d.muat(hari)).first;
      k.siswa[0].skor = '70';
      await d.simpan(k, hari);
      final besok = await d.muat('2026-12-04');
      expect(besok, hasLength(5));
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
        [3, 'Siswa Baru', false],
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
    await kirim(a, b);
    expect(await a.antrean(), isEmpty);

    var kb = (await b.muat(hari)).first;
    expect(
      [kb.siswa[0].skor, kb.siswa[1].hadir, kb.siswa.last.id],
      ['88', Hadir.i, baru.id],
    );

    final dihapus = ka.siswa[1].nama;
    await a.hapusSiswa(ka, ka.siswa[1]);
    await kirim(a, b);
    kb = (await b.muat(hari)).first;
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

  test('dokumen server untuk kelas yang tidak dikenal diabaikan', () async {
    final d = Db(NativeDatabase.memory());
    addTearDown(d.close);
    await d.muat(hari);
    await d.terima('sesi:kelas-lama|$hari', {
      'siswa': {
        'x': ['H', 80, ''],
      },
    });
    await d.terima('arsip:siswa|x', {
      'kelasId': 'kelas-lama',
      'nama': 'Siswa Lama',
      'urutan': '0',
    });
    expect(await d.riwayat(), isEmpty);
    expect(await d.select(d.tabelSiswa).get(), hasLength(10));
    expect(await d.bacaArsip(), isEmpty);
  });

  test('tiap simpanan memberi tanda untuk segera dikirim', () async {
    final d = Db(NativeDatabase.memory());
    addTearDown(d.close);
    final k = (await d.muat(hari)).first;
    final sebelum = adaPerubahan.value;
    await d.simpanDraf(k, hari); // draf tidak dikirim
    expect(adaPerubahan.value, sebelum);
    await d.simpan(k, hari);
    expect(adaPerubahan.value, sebelum + 1);
  });

  test('data contoh: satu kelas per jenjang, jadwal harian sedikit', () async {
    final d = Db(NativeDatabase.memory());
    addTearDown(d.close);
    db = d;
    await siapkanData();
    expect(
      [for (var j = 0; j < namaJenjang.length; j++) kelasDiJenjang(j).length],
      [1, 1, 1, 1, 1],
    );
    expect(semuaKelas.map((k) => k.siswa.length), everyElement(2));
    for (var hariKe = 0; hariKe < 7; hariKe++) {
      expect(
        jadwalPada(DateTime(2026, 11, 30 + hariKe)).length,
        inInclusiveRange(1, 2),
      );
    }
  });

  KelasServer kelasServer(
    String id,
    String nama, {
    int jenjang = 1,
    List<int> hari = const [1],
  }) => (
    id: id,
    nama: nama,
    jenjang: jenjang,
    tingkat: jenjang == 4 ? 0 : 5,
    mapel: 'Matematika',
    materi: '',
    hari: hari,
    jam: '15.00',
  );

  test('kelas dari server: tanpa data contoh, ubah, dan cabut', () async {
    final d = Db(NativeDatabase.memory())..isiContoh = false;
    addTearDown(d.close);
    expect(await d.muat(hari), isEmpty);

    var hasil = await d.gantiKelasDariServer([
      kelasServer('a', 'Kelas A', hari: [1, 4]),
      kelasServer('b', 'Private B', jenjang: 4),
    ]);
    expect((hasil.idBerubah, hasil.berubah), (true, true));
    final kelas = await d.muat(hari);
    expect(kelas.map((k) => k.nama), ['Kelas A', 'Private B']);
    expect(kelas.first.hari, [1, 4]);
    expect([kelas.last.jenjang, kelas.last.tingkat], [4, 0]);

    // Sama persis: tidak ada yang berubah.
    hasil = await d.gantiKelasDariServer([
      kelasServer('a', 'Kelas A', hari: [1, 4]),
      kelasServer('b', 'Private B', jenjang: 4),
    ]);
    expect((hasil.idBerubah, hasil.berubah), (false, false));

    // Nama dan jadwal diubah admin: id tetap, jadi kursor tidak perlu diulang.
    hasil = await d.gantiKelasDariServer([
      kelasServer('a', 'Kelas A Baru', hari: [2]),
      kelasServer('b', 'Private B', jenjang: 4),
    ]);
    expect((hasil.idBerubah, hasil.berubah), (false, true));
    expect((await d.muat(hari)).first.hari, [2]);
  });

  test('kelas yang dicabut dibuang bersama datanya, kelas lain utuh', () async {
    final d = Db(NativeDatabase.memory())..isiContoh = false;
    addTearDown(d.close);
    await d.gantiKelasDariServer([
      kelasServer('a', 'Kelas A'),
      kelasServer('b', 'Kelas B'),
    ]);
    final idB = <String>[];
    for (final k in await d.muat(hari)) {
      final s = await d.tambahSiswa(k, 'Siswa ${k.nama}');
      if (k.id == 'b') idB.add(s.id);
      await d.tulisArsip('bio|${s.id}', {'ortu': 'Ibu ${k.nama}'});
      await d.tulisArsip('sesi|${k.id}|$hari', {'mapel': 'IPA'});
      s.skor = '80';
      await d.simpan(k, hari);
      await d.simpanDraf(k, hari);
    }
    expect(idB, hasLength(1));

    final hasil = await d.gantiKelasDariServer([kelasServer('a', 'Kelas A')]);
    expect((hasil.idBerubah, hasil.berubah), (true, true));

    expect((await d.muat(hari)).map((k) => k.nama), ['Kelas A']);
    expect(await d.select(d.tabelSiswa).get(), hasLength(1));
    expect(await d.select(d.tabelSesi).get(), hasLength(1));
    expect(await d.select(d.tabelSesiSiswa).get(), hasLength(1));
    expect(await d.riwayat(), hasLength(1));

    // Arsip, draf, dan antrean kirim kelas B ikut hilang; milik A utuh.
    bool milikB(String kunci) =>
        kunci.contains('Kelas B') ||
        kunci.startsWith('arsip:sesi|b|') ||
        kunci.contains(idB.single) ||
        kunci.startsWith('b|') ||
        kunci.startsWith('antre:sesi:b|');
    final arsip = (await d.bacaArsip()).keys;
    expect(arsip, hasLength(3)); // siswa, bio, dan sesi milik A
    expect(arsip.where(milikB), isEmpty);
    expect(
      (await d.select(d.tabelDraf).get()).map((r) => r.kunci).where(milikB),
      isEmpty,
    );
    final antre = (await d.antrean()).keys;
    expect(antre.where(milikB), isEmpty);
    expect(antre, contains('sesi:a|$hari'));
  });

  test('dokumen sinkron tahu kelasnya, kop surat tanpa kelas', () async {
    final d = Db(NativeDatabase.memory())..isiContoh = false;
    addTearDown(d.close);
    await d.gantiKelasDariServer([kelasServer('a', 'Kelas A')]);
    final k = (await d.muat(hari)).single;
    final s = await d.tambahSiswa(k, 'Siswa Satu');
    await d.tulisArsip('bio|${s.id}', {'ortu': 'Ibu'});
    await d.tulisArsip('eval|${s.id}|November 2026', {'fokus': '4'});
    await d.tulisArsip('sesi|a|$hari', {'mapel': 'IPA'});
    await d.tulisArsip('pengaturan', {'lembaga': 'The Bil Math'});
    k.siswa.single.skor = '90';
    await d.simpan(k, hari);

    for (final nama in [
      'arsip:siswa|${s.id}',
      'arsip:bio|${s.id}',
      'arsip:eval|${s.id}|November 2026',
      'arsip:sesi|a|$hari',
      'sesi:a|$hari',
    ]) {
      expect(await d.kelasDokumen(nama), 'a', reason: nama);
    }
    expect(await d.kelasDokumen('arsip:pengaturan'), isNull);
    expect(await d.kelasDokumen('arsip:bio|tidak-ada'), isNull);
  });

  test('tanggal bahasa Indonesia', () {
    expect(tanggalPanjang(DateTime(2026, 12, 3)), 'Kamis, 3 Desember');
  });
}
