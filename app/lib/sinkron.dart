/// Sinkron dua arah dengan tabel catatan_sinkron: kirim yang diubah di HP ini,
/// lalu tarik yang berubah di server. Perubahan lokal yang belum terkirim
/// selalu menang; antar HP yang terakhir sampai di server menang.
library;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth.dart';
import 'data.dart';
import 'db.dart';

typedef StatusSinkron = ({
  bool jalan,
  DateTime? terakhir,
  String? galat,
  int antre,
});

final statusSinkron = ValueNotifier<StatusSinkron>((
  jalan: false,
  terakhir: null,
  galat: null,
  antre: 0,
));

/// Bertambah setelah data dari server dimuat ke layar.
final versiData = ValueNotifier<int>(0);

/// Ada data tarikan yang belum dimuat ke layar karena layar lain sedang dibuka.
bool _perluMuat = false;

const _tabel = 'catatan_sinkron';
const _kop = 'arsip:pengaturan';

/// [bolehMuat] false selagi ada layar isian terbuka, supaya objek yang sedang
/// disunting tidak diganti di bawahnya.
Future<void> sinkronkan({required bool Function() bolehMuat}) async {
  if (!supabaseSiap || !sudahMasuk.value || akunAktif.value != true) return;
  final lama = statusSinkron.value;
  if (lama.jalan) return;
  statusSinkron.value = (
    jalan: true,
    terakhir: lama.terakhir,
    galat: null,
    antre: lama.antre,
  );
  var terakhir = lama.terakhir;
  String? galat;
  try {
    final client = Supabase.instance.client;
    // Kelas lebih dulu: yang dicabut dibuang bersama antreannya, dan yang baru
    // ditugaskan membuat dokumennya ditarik dari awal.
    _perluMuat = await tarikKelas(client) || _perluMuat;
    await kirimAntrean(client);
    _perluMuat = await tarikPerubahan(client) || _perluMuat;
    if (_perluMuat && bolehMuat()) {
      await siapkanData();
      _perluMuat = false;
      versiData.value++;
    }
    terakhir = DateTime.now();
  } on PostgrestException catch (e) {
    debugPrint('$e');
    // Tabelnya belum dibuat di server.
    galat = e.code == 'PGRST205' || e.code == '42P01'
        ? 'Server belum disiapkan untuk sinkron.'
        : 'Server menolak sinkron. Hubungi admin.';
  } catch (e) {
    debugPrint('$e');
    galat = 'Belum tersambung. Data aman di HP ini.';
  }
  var antre = lama.antre;
  try {
    antre = (await db.antrean()).length;
  } catch (e) {
    debugPrint('$e');
  }
  statusSinkron.value = (
    jalan: false,
    terakhir: terakhir,
    galat: galat,
    antre: antre,
  );
}

Future<void> kirimAntrean(SupabaseClient client) async {
  final antre = await db.antrean();
  final nama = antre.keys.toList();
  for (var i = 0; i < nama.length; i += 100) {
    final bagian = nama.skip(i).take(100);
    final baris = <Map<String, dynamic>>[];
    for (final n in bagian) {
      final isi = await db.dokumen(n);
      if (isi == null) continue;
      final kelasId = await db.kelasDokumen(n);
      // Hanya kop surat yang boleh tanpa kelas. Dokumen yatim tidak dikirim,
      // karena server akan menolak seluruh kirimannya.
      if (kelasId == null && n != _kop) continue;
      baris.add({'kunci': n, 'isi': isi, 'kelas_id': kelasId});
    }
    if (baris.isNotEmpty) {
      await client
          .from(_tabel)
          .upsert(baris, onConflict: 'kunci')
          .timeout(const Duration(seconds: 20));
    }
    await db.selesaiAntre({for (final n in bagian) n: antre[n]!});
  }
}

/// Kelas yang boleh dilihat akun ini. Server menyaringnya: guru hanya
/// menerima kelas yang ditugaskan, admin menerima semua. True kalau ada yang
/// berubah di HP ini.
Future<bool> tarikKelas(SupabaseClient client) async {
  final baris = await client
      .from('kelas')
      .select('id, nama, jenjang, tingkat, mapel, materi, hari, jam_mulai')
      .isFilter('deleted_at', null)
      .order('nama', ascending: true)
      .timeout(const Duration(seconds: 20));
  final daftar = <KelasServer>[
    for (final r in baris)
      if (kodeJenjang.indexOf('${r['jenjang']}') case final j when j >= 0)
        (
          id: r['id'] as String,
          nama: r['nama'] as String,
          jenjang: j,
          tingkat: (r['tingkat'] as num).toInt(),
          mapel: '${r['mapel'] ?? ''}',
          materi: '${r['materi'] ?? ''}',
          hari: [
            for (final h in (r['hari'] as List?) ?? const [])
              (h as num).toInt(),
          ],
          jam: '${r['jam_mulai'] ?? ''}',
        ),
  ]..sort(urutKelas);
  final hasil = await db.gantiKelasDariServer(daftar);
  if (hasil.idBerubah) await db.simpanKursor(0);
  return hasil.berubah;
}

/// Jenjang, lalu tingkat, lalu nama.
int urutKelas(KelasServer a, KelasServer b) {
  final j = a.jenjang.compareTo(b.jenjang);
  if (j != 0) return j;
  final t = a.tingkat.compareTo(b.tingkat);
  return t != 0 ? t : a.nama.compareTo(b.nama);
}

/// True kalau ada dokumen yang diterima.
Future<bool> tarikPerubahan(SupabaseClient client) async {
  var kursor = await db.kursor();
  var ada = false;
  while (true) {
    final baris = await client
        .from(_tabel)
        .select('kunci, isi, server_seq')
        .gt('server_seq', kursor)
        .order('server_seq', ascending: true)
        .limit(500)
        .timeout(const Duration(seconds: 20));
    for (final r in baris) {
      try {
        await db.terima(r['kunci'] as String, r['isi'] as Map<String, dynamic>);
        ada = true;
      } catch (e) {
        // Satu dokumen rusak tidak boleh menghentikan sinkron selamanya.
        debugPrint('Dokumen ${r['kunci']} dilewati: $e');
      }
      kursor = r['server_seq'] as int;
    }
    await db.simpanKursor(kursor);
    if (baris.length < 500) return ada;
  }
}

/// "19.05"
String jamPendek(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';
