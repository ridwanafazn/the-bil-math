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
              name: 'bilmath',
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
    final hasil = <Kelas>[];
    final daftar = await (select(
      tabelKelas,
    )..orderBy([(t) => OrderingTerm(expression: t.urutan)])).get();
    for (final k in daftar) {
      final siswa =
          await (select(tabelSiswa)
                ..where((t) => t.kelasId.equals(k.id))
                ..orderBy([(t) => OrderingTerm(expression: t.urutan)]))
              .get();
      final kelas = Kelas.dari(
        id: k.id,
        nama: k.nama,
        jam: k.jam,
        mapel: k.mapel,
        materi: k.materi,
        siswa: [for (final s in siswa) Baris(s.nama, s.id)],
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
  });

  Future<TabelSesiData?> _sesi(String kelasId, String tanggal) =>
      (select(tabelSesi)..where(
            (t) => t.kelasId.equals(kelasId) & t.tanggal.equals(tanggal),
          ))
          .getSingleOrNull();

  /// Menambah kelas contoh yang belum ada, tanpa menyentuh yang sudah ada.
  Future<void> _isiContoh() => transaction(() async {
    final ada = {for (final k in await select(tabelKelas).get()) k.nama};
    for (final (i, k) in jadwalContoh().indexed) {
      if (ada.contains(k.nama)) continue;
      final kelasId = const Uuid().v7();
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
      for (final (n, b) in k.siswa.indexed) {
        await into(tabelSiswa).insert(
          TabelSiswaCompanion.insert(
            id: const Uuid().v7(),
            kelasId: kelasId,
            nama: b.nama,
            urutan: n,
          ),
        );
      }
    }
  });

  // shortcut: biodata, evaluasi, dan pengaturan disimpan sebagai JSON di tabel
  // draf (kunci berawalan "arsip:"). Pindahkan ke tabel sendiri (lihat ERD)
  // saat sinkron ke server dikerjakan.
  Future<Map<String, Map<String, dynamic>>> bacaArsip() async => {
    for (final r in await select(tabelDraf).get())
      if (r.kunci.startsWith('arsip:'))
        r.kunci.substring(6): jsonDecode(r.isi) as Map<String, dynamic>,
  };

  Future<void> tulisArsip(String kunci, Map<String, String> isi) =>
      into(tabelDraf).insertOnConflictUpdate(
        TabelDrafCompanion.insert(kunci: 'arsip:$kunci', isi: jsonEncode(isi)),
      );

  Future<Baris> tambahSiswa(Kelas k, String nama) async {
    final id = const Uuid().v7();
    await into(tabelSiswa).insert(
      TabelSiswaCompanion.insert(
        id: id,
        kelasId: k.id,
        nama: nama,
        urutan: k.siswa.length,
      ),
    );
    final baru = Baris(nama, id);
    k.siswa.add(baru);
    return baru;
  }

  Future<void> ubahNamaSiswa(Baris s, String nama) async {
    await (update(tabelSiswa)..where((t) => t.id.equals(s.id))).write(
      TabelSiswaCompanion(nama: Value(nama)),
    );
    s.nama = nama;
  }
}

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
  final simpanan = await db.bacaArsip();
  semuaKelas
    ..clear()
    ..addAll(kelas);
  jadwalHariIni
    ..clear()
    ..addAll(kelas.where((k) => k.jam.isNotEmpty));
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
