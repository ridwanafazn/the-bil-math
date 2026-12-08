import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:the_bil_math/pembaruan.dart';

Map<String, dynamic> rilisJson({
  String tag = 'v1.0.2+3',
  String body = '## Yang baru\n- Satu\n- **Dua** `tebal`',
  List<Map<String, dynamic>>? aset,
}) => {
  'tag_name': tag,
  'body': body,
  'assets': aset ??
      [
        {
          'name': 'the-bil-math.apk',
          'browser_download_url': 'https://contoh.id/the-bil-math.apk',
          'digest': 'sha256:abc123',
        },
      ],
};

void main() {
  test('rilis dibaca dari tag, catatan, dan apk', () {
    final r = bacaRilis(rilisJson())!;
    expect(r.versi, '1.0.2');
    expect(r.build, 3);
    expect(r.alamatApk, 'https://contoh.id/the-bil-math.apk');
    expect(r.sha256, 'abc123');
  });

  test('tag tanpa build, tanpa apk, atau bukan peta ditolak', () {
    expect(bacaRilis(rilisJson(tag: 'v1.0.2')), isNull);
    expect(bacaRilis(rilisJson(tag: 'rilis-baru')), isNull);
    expect(bacaRilis(rilisJson(aset: [])), isNull);
    expect(
      bacaRilis(
        rilisJson(
          aset: [
            {'name': 'sumber.zip', 'browser_download_url': 'https://x/y.zip'},
          ],
        ),
      ),
      isNull,
    );
    expect(bacaRilis('bukan peta'), isNull);
    expect(bacaRilis(null), isNull);
  });

  test('apk tanpa digest tetap terbaca, tanpa sidik jari', () {
    final r = bacaRilis(
      rilisJson(
        aset: [
          {'name': 'a.apk', 'browser_download_url': 'https://x/a.apk'},
        ],
      ),
    )!;
    expect(r.sha256, isNull);
  });

  test('dibandingkan lewat build, bukan teks versi', () {
    final r = bacaRilis(rilisJson(tag: 'v1.0.10+11'))!;
    expect(lebihBaru(r, 10), isTrue);
    expect(lebihBaru(r, 11), isFalse);
    expect(lebihBaru(r, 12), isFalse);
    // 1.0.9 lebih besar dari 1.0.10 kalau dibandingkan sebagai teks.
    final lama = bacaRilis(rilisJson(tag: 'v1.0.9+9'))!;
    expect(lebihBaru(lama, 11), isFalse);
  });

  test('catatan rilis menjadi baris polos', () {
    expect(
      barisCatatan('## Yang baru\n\n- Satu\n* **Dua** `tebal`\nTiga\n'),
      ['Satu', 'Dua tebal', 'Tiga'],
    );
    expect(barisCatatan(''), isEmpty);
  });

  test('bagian CHANGELOG diambil per versi dan build', () {
    const isi = '''
# Catatan versi

## 1.0.2+3

- Baru dua
- Baru tiga

## 1.0.1+2

- Lama satu
''';
    expect(bagianCatatan(isi, '1.0.2', 3), '- Baru dua\n- Baru tiga');
    expect(bagianCatatan(isi, '1.0.1', 2), '- Lama satu');
    expect(bagianCatatan(isi, '1.0.2', 9), isNull);
    expect(bagianCatatan(isi, '9.9.9', 3), isNull);
  });

  test('rilis terbaru diambil dari server dan galat dilempar', () async {
    final baik = MockClient((req) async {
      expect(req.headers['Accept'], contains('github'));
      return http.Response(jsonEncode(rilisJson()), 200);
    });
    expect((await ambilRilisTerbaru(client: baik)).build, 3);

    final tidakAda = MockClient((_) async => http.Response('{}', 404));
    expect(ambilRilisTerbaru(client: tidakAda), throwsStateError);

    final asing = MockClient(
      (_) async => http.Response(jsonEncode(rilisJson(tag: 'v2')), 200),
    );
    expect(ambilRilisTerbaru(client: asing), throwsStateError);
  });
}
