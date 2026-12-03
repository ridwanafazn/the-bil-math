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
}
