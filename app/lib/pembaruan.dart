import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Alamat rilis terbaru. Format sama dengan GitHub Releases, jadi uji di
/// komputer cukup menyajikan berkas JSON yang sama dan mengganti alamat ini
/// lewat --dart-define=UPDATE_URL=...
const alamatRilis = String.fromEnvironment(
  'UPDATE_URL',
  defaultValue:
      'https://api.github.com/repos/ridwanafazn/the-bil-math/releases/latest',
);

/// Pembaruan hanya untuk aplikasi Android. Web dan uji tidak memakainya.
bool get bisaPerbarui =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Satu rilis di server: nomor versi, nomor build, dan catatan perubahan.
class Rilis {
  const Rilis({
    required this.versi,
    required this.build,
    required this.catatan,
    required this.alamatApk,
    this.sha256,
  });

  final String versi;
  final int build;

  /// Isi catatan rilis apa adanya, masih berbentuk markdown.
  final String catatan;
  final String alamatApk;

  /// Sidik jari berkas dari server, dipakai memeriksa unduhan. Bisa kosong.
  final String? sha256;
}

/// Tag rilis berbentuk v1.0.2+3: versi untuk dibaca, build untuk dibandingkan.
final _pola = RegExp(r'^v?(\d+\.\d+\.\d+)\+(\d+)$');

/// Membaca jawaban GitHub Releases. Null kalau bukan rilis aplikasi ini:
/// tag tidak berbentuk versi, atau tidak ada berkas apk.
Rilis? bacaRilis(Object? json) {
  if (json is! Map) return null;
  final cocok = _pola.firstMatch('${json['tag_name'] ?? ''}');
  if (cocok == null) return null;
  final apk = [
    for (final a in (json['assets'] as List?) ?? const [])
      if (a is Map && '${a['name']}'.endsWith('.apk')) a,
  ];
  if (apk.isEmpty) return null;
  final alamat = '${apk.first['browser_download_url'] ?? ''}';
  if (alamat.isEmpty) return null;
  final sidik = '${apk.first['digest'] ?? ''}';
  return Rilis(
    versi: cocok.group(1)!,
    build: int.parse(cocok.group(2)!),
    catatan: '${json['body'] ?? ''}',
    alamatApk: alamat,
    sha256: sidik.startsWith('sha256:') ? sidik.substring(7) : null,
  );
}

/// Rilis terbaru dari server. Melempar galat kalau tidak terjangkau, supaya
/// pemanggil memutuskan apakah galat itu ditampilkan.
Future<Rilis> ambilRilisTerbaru({http.Client? client}) async {
  final c = client ?? http.Client();
  try {
    final r = await c
        .get(
          Uri.parse(alamatRilis),
          headers: {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) throw StateError('Rilis: ${r.statusCode}');
    final rilis = bacaRilis(jsonDecode(utf8.decode(r.bodyBytes)));
    if (rilis == null) throw StateError('Rilis tidak dikenali');
    return rilis;
  } finally {
    if (client == null) c.close();
  }
}

/// Dibandingkan lewat nomor build, bukan teks versi.
bool lebihBaru(Rilis rilis, int buildSaatIni) => rilis.build > buildSaatIni;

/// Versi dan build aplikasi yang sedang berjalan.
Future<({String versi, int build})> infoAplikasi() async {
  final info = await PackageInfo.fromPlatform();
  return (versi: info.version, build: int.tryParse(info.buildNumber) ?? 0);
}

/// Mengubah markdown catatan menjadi baris polos untuk ditampilkan. Judul dan
/// garis kosong dibuang, tanda butir dan penebalan dilepas.
List<String> barisCatatan(String markdown) => [
  for (final mentah in const LineSplitter().convert(markdown))
    if (_bersih(mentah) case final b when b.isNotEmpty) b,
];

String _bersih(String baris) => baris
    .trim()
    .replaceFirst(RegExp(r'^#{1,6}\s.*$'), '')
    .replaceFirst(RegExp(r'^[-*+]\s+'), '')
    .replaceAll(RegExp(r'[*_`]{1,3}'), '')
    .trim();

/// Bagian catatan untuk satu versi dari CHANGELOG yang ikut di aplikasi.
/// Setiap bagian berjudul `## 1.0.2+3`. Null kalau versinya tidak ada.
String? bagianCatatan(String changelog, String versi, int build) {
  final judul = '## $versi+$build';
  final baris = const LineSplitter().convert(changelog);
  final awal = baris.indexWhere((b) => b.trim() == judul);
  if (awal < 0) return null;
  final isi = <String>[];
  for (final b in baris.skip(awal + 1)) {
    if (b.startsWith('## ')) break;
    isi.add(b);
  }
  return isi.join('\n').trim();
}

/// Mengunduh apk lalu membuka pemasang Android. Kalau server memberi sidik
/// jari, berkas yang tidak cocok ditolak sebelum dipasang. Android sendiri
/// menolak apk yang tanda tangannya berbeda dari yang terpasang.
Stream<OtaEvent> pasangPembaruan(Rilis rilis) => OtaUpdate().execute(
  rilis.alamatApk,
  destinationFilename: 'the-bil-math-${rilis.build}.apk',
  sha256checksum: rilis.sha256,
);

const _kTerlihat = 'build_terlihat';
const _kTunda = 'tunda_pembaruan_sampai';

/// Build terakhir yang catatannya sudah ditampilkan. Null di pemasangan baru.
Future<int?> buildTerlihat() async =>
    (await SharedPreferences.getInstance()).getInt(_kTerlihat);

Future<void> catatTerlihat(int build) async =>
    (await SharedPreferences.getInstance()).setInt(_kTerlihat, build);

/// Pengecekan otomatis tidak menawarkan lagi sampai waktu ini.
Future<bool> sedangDitunda() async {
  final sampai = (await SharedPreferences.getInstance()).getInt(_kTunda) ?? 0;
  return DateTime.now().millisecondsSinceEpoch < sampai;
}

Future<void> tundaPembaruan() async => (await SharedPreferences.getInstance())
    .setInt(
      _kTunda,
      DateTime.now().add(const Duration(hours: 24)).millisecondsSinceEpoch,
    );
