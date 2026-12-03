/// Penyimpanan di HP. Nama tabel mengikuti docs/ERD.md supaya sinkron nanti
/// tinggal menambah kolom. Isinya masih data contoh.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'data.dart';

part 'db.g.dart';

/// Bertambah tiap ada perubahan baru yang perlu dikirim ke server.
final adaPerubahan = ValueNotifier<int>(0);

class TabelKelas extends Table {
  @override
  String get tableName => 'kelas';
  TextColumn get id => text()();
  TextColumn get nama => text()();
  TextColumn get jam => text()();
  TextColumn get mapel => text()();
  TextColumn get materi => text()();
  IntColumn get urutan => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

class TabelSiswa extends Table {
  @override
  String get tableName => 'siswa';
  TextColumn get id => text()();
  TextColumn get kelasId => text().references(TabelKelas, #id)();
  TextColumn get nama => text()();
  IntColumn get urutan => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

class TabelSesi extends Table {
  @override
  String get tableName => 'sesi';
  TextColumn get id => text()();
  TextColumn get kelasId => text().references(TabelKelas, #id)();
  TextColumn get tanggal => text()(); // yyyy-MM-dd
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {kelasId, tanggal},
  ];
}

class TabelSesiSiswa extends Table {
  @override
  String get tableName => 'sesi_siswa';
  TextColumn get id => text()();
  TextColumn get sesiId => text().references(TabelSesi, #id)();
  TextColumn get siswaId => text().references(TabelSiswa, #id)();
  TextColumn get hadir => text()(); // H, I, S, A
  IntColumn get skor => integer().nullable()();
  TextColumn get catatan => text()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {sesiId, siswaId},
  ];
}

/// Isian yang belum ditekan "Simpan semua".
class TabelDraf extends Table {
  @override
  String get tableName => 'draft_sesi';
  TextColumn get kunci => text()(); // kelasId|tanggal
  TextColumn get isi => text()(); // JSON
  @override
  Set<Column> get primaryKey => {kunci};
}

@DriftDatabase(
  tables: [TabelKelas, TabelSiswa, TabelSesi, TabelSesiSiswa, TabelDraf],
)
class Db extends _$Db {
  Db([QueryExecutor? e])
    : super(
        e ??
            driftDatabase(
              // Nama dinaikkan saat data contoh diganti: aplikasi mulai dari
              // kosong, berkas lama dibiarkan di perangkat.
              name: 'bilmath2',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
                onResult: (r) =>
                    debugPrint('Database web: ${r.chosenImplementation.name}'),
              ),
            ),
      );

  @override
  int get schemaVersion => 1;

  /// Kelas beserta isian tanggal itu: draf menang atas yang sudah disimpan.
  Future<List<Kelas>> muat(String tanggal) async {
    await _isiContoh();
    final hilang = {
      for (final e in (await bacaArsip()).entries)
        if (e.key.startsWith('siswa|') && e.value['hapus'] == '1')
          e.key.substring(6),
    };
    final hasil = <Kelas>[];
    final daftar = await (select(
      tabelKelas,
    )..orderBy([(t) => OrderingTerm(expression: t.urutan)])).get();
    for (final k in daftar) {
      final siswa = [
        for (final s
            in await (select(tabelSiswa)
                  ..where((t) => t.kelasId.equals(k.id))
                  ..orderBy([(t) => OrderingTerm(expression: t.urutan)]))
                .get())
          if (!hilang.contains(s.id)) s,
      ];
      final kelas = Kelas.dari(
        id: k.id,
        nama: k.nama,
        jam: k.jam,
        mapel: k.mapel,
        materi: k.materi,
        siswa: [for (final s in siswa) Baris(s.nama, s.id, s.urutan)],
      );
      final baris = {for (final b in kelas.siswa) b.id: b};

      final sesi = await _sesi(k.id, tanggal);
      if (sesi != null) {
        kelas.tersimpan = true;
        final isi = await (select(
          tabelSesiSiswa,
        )..where((t) => t.sesiId.equals(sesi.id))).get();
        for (final r in isi) {
          baris[r.siswaId]
            ?..hadir = Hadir.dariKode(r.hadir)
            ..skor = r.skor?.toString() ?? ''
            ..catatan = r.catatan;
        }
      }

      final draf = await (select(
        tabelDraf,
      )..where((t) => t.kunci.equals('${k.id}|$tanggal'))).getSingleOrNull();
      if (draf != null) {
        kelas.berubah = true;
        final isi = jsonDecode(draf.isi) as Map<String, dynamic>;
        for (final e in isi.entries) {
          final [hadir as String, skor as String, catatan as String] =
              e.value as List;
          baris[e.key]
            ?..hadir = Hadir.dariKode(hadir)
            ..skor = skor
            ..catatan = catatan;
        }
      }
      hasil.add(kelas);
    }
    return hasil;
  }

  Future<void> simpanDraf(Kelas k, String tanggal) {
    // Disusun sebelum await supaya urutan tulisnya sama dengan urutan ketik.
    final isi = jsonEncode({
      for (final b in k.siswa) b.id: [b.hadir.kode, b.skor, b.catatan],
    });
    return into(tabelDraf).insertOnConflictUpdate(
      TabelDrafCompanion.insert(kunci: '${k.id}|$tanggal', isi: isi),
    );
  }

  Future<void> simpan(Kelas k, String tanggal) => transaction(() async {
    final lama = await _sesi(k.id, tanggal);
    final sesiId = lama?.id ?? const Uuid().v7();
    if (lama == null) {
      await into(tabelSesi).insert(
        TabelSesiCompanion.insert(id: sesiId, kelasId: k.id, tanggal: tanggal),
      );
    }
    final idLama = {
      for (final r in await (select(
        tabelSesiSiswa,
      )..where((t) => t.sesiId.equals(sesiId))).get())
        r.siswaId: r.id,
    };
    for (final b in k.siswa) {
      await into(tabelSesiSiswa).insertOnConflictUpdate(
        TabelSesiSiswaCompanion.insert(
          id: idLama[b.id] ?? const Uuid().v7(),
          sesiId: sesiId,
          siswaId: b.id,
          hadir: b.hadir.kode,
          skor: Value(int.tryParse(b.skor)),
          catatan: b.catatan,
        ),
      );
    }
    await (delete(
      tabelDraf,
    )..where((t) => t.kunci.equals('${k.id}|$tanggal'))).go();
    await _antre('sesi:${k.id}|$tanggal');
  });

  Future<TabelSesiData?> _sesi(String kelasId, String tanggal) =>
      (select(tabelSesi)..where(
            (t) => t.kelasId.equals(kelasId) & t.tanggal.equals(tanggal),
          ))
          .getSingleOrNull();

  /// Menambah kelas contoh yang belum ada, tanpa menyentuh yang sudah ada.
  /// Id-nya diturunkan dari nama, supaya sama di semua HP saat sinkron.
  Future<void> _isiContoh() => transaction(() async {
    final ada = {for (final k in await select(tabelKelas).get()) k.nama};
    for (final (i, k) in jadwalContoh().indexed) {
      if (ada.contains(k.nama)) continue;
      final kelasId = _idTetap('kelas/${k.nama}');
      await into(tabelKelas).insert(
        TabelKelasCompanion.insert(
          id: kelasId,
          nama: k.nama,
          jam: k.jam,
          mapel: k.mapel,
          materi: k.materi,
          urutan: i,
        ),
      );
      for (final b in k.siswa) {
        await into(tabelSiswa).insert(
          TabelSiswaCompanion.insert(
            id: _idTetap('siswa/${k.nama}/${b.urutan}'),
            kelasId: kelasId,
            nama: b.nama,
            urutan: b.urutan,
          ),
        );
      }
    }
  });

  /// Versi 2: id data contoh lama di server tidak cocok lagi, jadi diabaikan.
  static String _idTetap(String nama) =>
      const Uuid().v5(Namespace.url.value, 'thebilmath/2/$nama');

  Future<bool> _adaKelas(String id) async =>
      await (select(
        tabelKelas,
      )..where((t) => t.id.equals(id))).getSingleOrNull() !=
      null;

  /// Semua pertemuan yang tersimpan, untuk kalender.
  Future<List<Pertemuan>> riwayat() async {
    final baris = await select(tabelSesiSiswa).get();
    final per = <String, List<TabelSesiSiswaData>>{};
    for (final b in baris) {
      (per[b.sesiId] ??= []).add(b);
    }
    return [
      for (final s in await select(tabelSesi).get())
        (
          kelasId: s.kelasId,
          tanggal: s.tanggal,
          hadir: per[s.id]?.where((b) => b.hadir == 'H').length ?? 0,
          jumlah: per[s.id]?.length ?? 0,
        ),
    ];
  }

  // ---- Antrean sinkron. Dokumen: "arsip:<kunci>" atau "sesi:<kelas>|<tgl>".

  Future<void> _antre(String dokumen) async {
    await into(tabelDraf).insertOnConflictUpdate(
      TabelDrafCompanion.insert(
        kunci: 'antre:$dokumen',
        isi: const Uuid().v7(),
      ),
    );
    adaPerubahan.value++;
  }

  /// Dokumen yang belum terkirim, beserta penanda versinya.
  Future<Map<String, String>> antrean() async => {
    for (final r in await select(tabelDraf).get())
      if (r.kunci.startsWith('antre:')) r.kunci.substring(6): r.isi,
  };

  /// Keluarkan dari antrean, kecuali diubah lagi selagi dikirim.
  Future<void> selesaiAntre(Map<String, String> terkirim) async {
    for (final e in terkirim.entries) {
      await (delete(tabelDraf)..where(
            (t) => t.kunci.equals('antre:${e.key}') & t.isi.equals(e.value),
          ))
          .go();
    }
  }

  /// Isi satu dokumen untuk dikirim. Null kalau datanya sudah tidak ada.
  Future<Map<String, dynamic>?> dokumen(String nama) async {
    if (nama.startsWith('arsip:')) {
      final r = await (select(
        tabelDraf,
      )..where((t) => t.kunci.equals(nama))).getSingleOrNull();
      return r == null ? null : jsonDecode(r.isi) as Map<String, dynamic>;
    }
    final [kelasId, tanggal] = nama.substring(5).split('|');
    final sesi = await _sesi(kelasId, tanggal);
    if (sesi == null) return null;
    return {
      'siswa': {
        for (final r in await (select(
          tabelSesiSiswa,
        )..where((t) => t.sesiId.equals(sesi.id))).get())
          r.siswaId: [r.hadir, r.skor, r.catatan],
      },
    };
  }

  /// Terapkan dokumen dari server. Perubahan lokal yang belum terkirim menang.
  Future<void> terima(String nama, Map<String, dynamic> isi) =>
      transaction(() async {
        if ((await antrean()).containsKey(nama)) return;
        if (nama.startsWith('arsip:')) {
          if (nama.startsWith('arsip:siswa|') &&
              !await _adaKelas('${isi['kelasId']}')) {
            return;
          }
          await into(tabelDraf).insertOnConflictUpdate(
            TabelDrafCompanion.insert(kunci: nama, isi: jsonEncode(isi)),
          );
          if (nama.startsWith('arsip:siswa|')) {
            await into(tabelSiswa).insertOnConflictUpdate(
              TabelSiswaCompanion.insert(
                id: nama.substring('arsip:siswa|'.length),
                kelasId: '${isi['kelasId']}',
                nama: '${isi['nama']}',
                urutan: int.parse('${isi['urutan']}'),
              ),
            );
          }
          return;
        }
        if (!nama.startsWith('sesi:')) return;
        final [kelasId, tanggal] = nama.substring(5).split('|');
        if (!await _adaKelas(kelasId)) return;
        final lama = await _sesi(kelasId, tanggal);
        final sesiId = lama?.id ?? _idTetap('sesi/$kelasId/$tanggal');
        if (lama == null) {
          await into(tabelSesi).insert(
            TabelSesiCompanion.insert(
              id: sesiId,
              kelasId: kelasId,
              tanggal: tanggal,
            ),
          );
        }
        await (delete(
          tabelSesiSiswa,
        )..where((t) => t.sesiId.equals(sesiId))).go();
        for (final e in (isi['siswa'] as Map<String, dynamic>).entries) {
          final [hadir, skor, catatan] = e.value as List;
          await into(tabelSesiSiswa).insert(
            TabelSesiSiswaCompanion.insert(
              id: _idTetap('baris/$sesiId/${e.key}'),
              sesiId: sesiId,
              siswaId: e.key,
              hadir: hadir as String,
              skor: Value(skor as int?),
              catatan: catatan as String,
            ),
          );
        }
      });

  /// Nomor urut server terakhir yang sudah diterima.
  Future<int> kursor() async {
    final r = await (select(
      tabelDraf,
    )..where((t) => t.kunci.equals('kursor'))).getSingleOrNull();
    return int.tryParse(r?.isi ?? '') ?? 0;
  }

  Future<void> simpanKursor(int n) => into(tabelDraf).insertOnConflictUpdate(
    TabelDrafCompanion.insert(kunci: 'kursor', isi: '$n'),
  );

  // shortcut: biodata, evaluasi, dan pengaturan disimpan sebagai JSON di tabel
  // draf (kunci berawalan "arsip:"). Pindahkan ke tabel sendiri (lihat ERD)
  // saat sinkron ke server dikerjakan.
  Future<Map<String, Map<String, dynamic>>> bacaArsip() async => {
    for (final r in await select(tabelDraf).get())
      if (r.kunci.startsWith('arsip:'))
        r.kunci.substring(6): jsonDecode(r.isi) as Map<String, dynamic>,
  };

  Future<void> tulisArsip(String kunci, Map<String, String> isi) => transaction(
    () async {
      await into(tabelDraf).insertOnConflictUpdate(
        TabelDrafCompanion.insert(kunci: 'arsip:$kunci', isi: jsonEncode(isi)),
      );
      await _antre('arsip:$kunci');
    },
  );

  /// Perubahan data siswa dicatat juga sebagai dokumen supaya ikut sinkron.
  Future<void> _catatSiswa(
    String kelasId,
    Baris s,
    String nama, {
    bool hapus = false,
  }) => tulisArsip('siswa|${s.id}', {
    'kelasId': kelasId,
    'nama': nama,
    'urutan': '${s.urutan}',
    'hapus': hapus ? '1' : '0',
  });

  Future<Baris> tambahSiswa(Kelas k, String nama) async {
    final id = const Uuid().v7();
    // Dihitung dari semua baris, termasuk yang dihapus, agar NIS tak terulang.
    final urutan = (await (select(
      tabelSiswa,
    )..where((t) => t.kelasId.equals(k.id))).get()).length;
    await into(tabelSiswa).insert(
      TabelSiswaCompanion.insert(
        id: id,
        kelasId: k.id,
        nama: nama,
        urutan: urutan,
      ),
    );
    final baru = Baris(nama, id, urutan);
    await _catatSiswa(k.id, baru, nama);
    k.siswa.add(baru);
    return baru;
  }

  Future<void> ubahNamaSiswa(Baris s, String nama) async {
    await (update(tabelSiswa)..where((t) => t.id.equals(s.id))).write(
      TabelSiswaCompanion(nama: Value(nama)),
    );
    final r = await (select(
      tabelSiswa,
    )..where((t) => t.id.equals(s.id))).getSingle();
    await _catatSiswa(r.kelasId, s, nama);
    s.nama = nama;
  }

  /// Hapus lunak: riwayat pertemuannya tetap ada.
  Future<void> hapusSiswa(Kelas k, Baris s) async {
    await _catatSiswa(k.id, s, s.nama, hapus: true);
    arsip['siswa|${s.id}'] = {'hapus': '1'};
    k.siswa.remove(s);
  }
}

typedef Pertemuan = ({String kelasId, String tanggal, int hadir, int jumlah});

Db? _db;
Db get db => _db ??= Db();

/// Dipakai tes untuk memasang database di memori.
@visibleForTesting
set db(Db pengganti) => _db = pengganti;

/// Tanggal isian yang sedang dibuka, ditetapkan saat data dimuat.
String tanggalIsian = kunciTanggal(DateTime.now());

Future<void> siapkanData() async {
  tanggalIsian = kunciTanggal(DateTime.now());
  final kelas = await db.muat(tanggalIsian);
  for (final k in kelas) {
    k.jam = jadwalMingguan[k.nama]?.$2 ?? '';
  }
  final simpanan = await db.bacaArsip();
  semuaKelas
    ..clear()
    ..addAll(kelas);
  jadwalHariIni
    ..clear()
    ..addAll(jadwalPada(DateTime.now()));
  arsip
    ..clear()
    ..addAll(simpanan);
}

/// Perbarui di layar sekaligus simpan di HP. Isian demo tanpa database tetap
/// tampil selama aplikasi terbuka.
Future<void> simpanArsip(String kunci, Map<String, String> isi) async {
  arsip[kunci] = isi;
  await db.tulisArsip(kunci, isi);
}
