import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:the_bil_math/db.dart';
import 'package:the_bil_math/sinkron.dart';

void main() {
  test('permintaan kirim dan tarik sesuai tabel server', () async {
    const hari = '2026-12-03';
    final permintaan = <http.Request>[];
    final server = <String, Map<String, dynamic>>{};
    var seq = 0;
    final client = SupabaseClient(
      'http://tiruan.test',
      'kunci',
      httpClient: MockClient((r) async {
        permintaan.add(r);
        if (r.method == 'POST') {
          for (final b in jsonDecode(r.body) as List) {
            server[b['kunci'] as String] = {...b as Map, 'server_seq': ++seq};
          }
          return http.Response('', 201, request: r);
        }
        final sejak = int.parse(
          r.url.queryParameters['server_seq']!.substring('gt.'.length),
        );
        return http.Response(
          jsonEncode([
            for (final b in server.values)
              if ((b['server_seq'] as int) > sejak) b,
          ]),
          200,
          headers: {'content-type': 'application/json'},
          request: r,
        );
      }),
    );
    addTearDown(client.dispose);

    final a = Db(NativeDatabase.memory());
    addTearDown(a.close);
    db = a;
    final k = (await a.muat(hari)).first;
    k.siswa[0].skor = '77';
    await a.simpan(k, hari);
    await kirimAntrean(client);

    final kirim = permintaan.single;
    expect(kirim.url.path, '/rest/v1/catatan_sinkron');
    expect(kirim.url.queryParameters['on_conflict'], 'kunci');
    expect(kirim.headers['Prefer'], contains('resolution=merge-duplicates'));
    expect(await a.antrean(), isEmpty);

    final b = Db(NativeDatabase.memory());
    addTearDown(b.close);
    db = b;
    await b.muat(hari);
    expect(await tarikPerubahan(client), isTrue);
    expect(
      permintaan.last.url.queryParameters['order'],
      startsWith('server_seq.asc'),
    );
    expect((await b.muat(hari)).first.siswa[0].skor, '77');
    expect(await b.kursor(), seq);
    // Tidak ada yang baru: tidak menerima apa pun lagi.
    expect(await tarikPerubahan(client), isFalse);
  });

  /// Server tiruan: hanya mengembalikan daftar kelas, apa pun yang ditanya.
  SupabaseClient klienKelas(
    List<Map<String, Object?>> Function() daftar,
    List<http.Request> permintaan,
  ) => SupabaseClient(
    'http://tiruan.test',
    'kunci',
    httpClient: MockClient((r) async {
      permintaan.add(r);
      if (r.method == 'POST') return http.Response('', 201, request: r);
      return http.Response(
        jsonEncode(daftar()),
        200,
        headers: {'content-type': 'application/json'},
        request: r,
      );
    }),
  );

  Map<String, Object?> baris(
    String id,
    String nama, {
    String jenjang = 'sd_atas',
    int tingkat = 5,
    List<int> hari = const [1, 4],
  }) => {
    'id': id,
    'nama': nama,
    'jenjang': jenjang,
    'tingkat': tingkat,
    'mapel': 'Matematika',
    'materi': null,
    'hari': hari,
    'jam_mulai': '15.00',
  };

  test(
    'tarikKelas: salin kelas server, ulangi kursor, buang yang dicabut',
    () async {
      var daftar = [
        baris('b', 'Private B', jenjang: 'private', tingkat: 0, hari: [3]),
        baris('a', 'Kelas A'),
      ];
      final permintaan = <http.Request>[];
      final client = klienKelas(() => daftar, permintaan);
      addTearDown(client.dispose);
      final d = Db(NativeDatabase.memory())..isiContoh = false;
      addTearDown(d.close);
      db = d;
      await d.simpanKursor(42);

      expect(await tarikKelas(client), isTrue);
      expect(permintaan.single.url.path, '/rest/v1/kelas');
      expect(permintaan.single.url.queryParameters['deleted_at'], 'is.null');
      final kelas = await d.muat('2026-12-03');
      // Urut jenjang: SD atas lebih dulu dari private.
      expect(kelas.map((k) => k.nama), ['Kelas A', 'Private B']);
      expect(
        [kelas.last.jenjang, kelas.last.tingkat, kelas.last.hari],
        [
          4,
          0,
          [3],
        ],
      );
      expect(await d.kursor(), 0); // kelas baru: tarik dokumen dari awal

      await d.simpanKursor(7);
      expect(await tarikKelas(client), isFalse);
      expect(await d.kursor(), 7); // tidak ada yang berubah

      daftar = [baris('a', 'Kelas A')]; // Private B dicabut dari akun ini
      expect(await tarikKelas(client), isTrue);
      expect((await d.muat('2026-12-03')).map((k) => k.nama), ['Kelas A']);
      expect(await d.kursor(), 0);

      daftar = [
        baris('a', 'Kelas A', hari: [2, 5]),
      ]; // hanya jadwal berubah
      await d.simpanKursor(9);
      expect(await tarikKelas(client), isTrue);
      expect((await d.muat('2026-12-03')).single.hari, [2, 5]);
      expect(await d.kursor(), 9);
    },
  );

  test('kirimAntrean: tiap dokumen membawa kelas_id, yatim dilewati', () async {
    final permintaan = <http.Request>[];
    final client = klienKelas(() => [baris('a', 'Kelas A')], permintaan);
    addTearDown(client.dispose);
    final d = Db(NativeDatabase.memory())..isiContoh = false;
    addTearDown(d.close);
    db = d;
    await tarikKelas(client);
    const hari = '2026-12-03';
    final k = (await d.muat(hari)).single;
    final s = await d.tambahSiswa(k, 'Siswa Satu');
    s.skor = '88';
    await d.simpan(k, hari);
    await d.tulisArsip('bio|${s.id}', {'ortu': 'Ibu'});
    await d.tulisArsip('pengaturan', {'lembaga': 'The Bil Math'});
    await d.tulisArsip('bio|siswa-hantu', {'ortu': 'Tidak ada kelasnya'});
    permintaan.clear();

    await kirimAntrean(client);

    final kirim = (jsonDecode(permintaan.single.body) as List)
        .cast<Map<String, dynamic>>();
    expect(
      {for (final b in kirim) b['kunci']: b['kelas_id']},
      {
        'sesi:a|$hari': 'a',
        'arsip:siswa|${s.id}': 'a',
        'arsip:bio|${s.id}': 'a',
        'arsip:pengaturan': null,
      },
    );
    expect(await d.antrean(), isEmpty); // yatim tidak menyumbat antrean
  });
}
