// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $TabelKelasTable extends TabelKelas
    with TableInfo<$TabelKelasTable, TabelKela> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelKelasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jamMeta = const VerificationMeta('jam');
  @override
  late final GeneratedColumn<String> jam = GeneratedColumn<String>(
    'jam',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mapelMeta = const VerificationMeta('mapel');
  @override
  late final GeneratedColumn<String> mapel = GeneratedColumn<String>(
    'mapel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materiMeta = const VerificationMeta('materi');
  @override
  late final GeneratedColumn<String> materi = GeneratedColumn<String>(
    'materi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jenjangMeta = const VerificationMeta(
    'jenjang',
  );
  @override
  late final GeneratedColumn<int> jenjang = GeneratedColumn<int>(
    'jenjang',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tingkatMeta = const VerificationMeta(
    'tingkat',
  );
  @override
  late final GeneratedColumn<int> tingkat = GeneratedColumn<int>(
    'tingkat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hariMeta = const VerificationMeta('hari');
  @override
  late final GeneratedColumn<String> hari = GeneratedColumn<String>(
    'hari',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nama,
    jam,
    mapel,
    materi,
    urutan,
    jenjang,
    tingkat,
    hari,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kelas';
  @override
  VerificationContext validateIntegrity(
    Insertable<TabelKela> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jam')) {
      context.handle(
        _jamMeta,
        jam.isAcceptableOrUnknown(data['jam']!, _jamMeta),
      );
    } else if (isInserting) {
      context.missing(_jamMeta);
    }
    if (data.containsKey('mapel')) {
      context.handle(
        _mapelMeta,
        mapel.isAcceptableOrUnknown(data['mapel']!, _mapelMeta),
      );
    } else if (isInserting) {
      context.missing(_mapelMeta);
    }
    if (data.containsKey('materi')) {
      context.handle(
        _materiMeta,
        materi.isAcceptableOrUnknown(data['materi']!, _materiMeta),
      );
    } else if (isInserting) {
      context.missing(_materiMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('jenjang')) {
      context.handle(
        _jenjangMeta,
        jenjang.isAcceptableOrUnknown(data['jenjang']!, _jenjangMeta),
      );
    } else if (isInserting) {
      context.missing(_jenjangMeta);
    }
    if (data.containsKey('tingkat')) {
      context.handle(
        _tingkatMeta,
        tingkat.isAcceptableOrUnknown(data['tingkat']!, _tingkatMeta),
      );
    } else if (isInserting) {
      context.missing(_tingkatMeta);
    }
    if (data.containsKey('hari')) {
      context.handle(
        _hariMeta,
        hari.isAcceptableOrUnknown(data['hari']!, _hariMeta),
      );
    } else if (isInserting) {
      context.missing(_hariMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TabelKela map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TabelKela(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jam: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jam'],
      )!,
      mapel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mapel'],
      )!,
      materi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}materi'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      jenjang: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jenjang'],
      )!,
      tingkat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tingkat'],
      )!,
      hari: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hari'],
      )!,
    );
  }

  @override
  $TabelKelasTable createAlias(String alias) {
    return $TabelKelasTable(attachedDatabase, alias);
  }
}

class TabelKela extends DataClass implements Insertable<TabelKela> {
  final String id;
  final String nama;
  final String jam;
  final String mapel;
  final String materi;
  final int urutan;
  final int jenjang;
  final int tingkat;
  final String hari;
  const TabelKela({
    required this.id,
    required this.nama,
    required this.jam,
    required this.mapel,
    required this.materi,
    required this.urutan,
    required this.jenjang,
    required this.tingkat,
    required this.hari,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nama'] = Variable<String>(nama);
    map['jam'] = Variable<String>(jam);
    map['mapel'] = Variable<String>(mapel);
    map['materi'] = Variable<String>(materi);
    map['urutan'] = Variable<int>(urutan);
    map['jenjang'] = Variable<int>(jenjang);
    map['tingkat'] = Variable<int>(tingkat);
    map['hari'] = Variable<String>(hari);
    return map;
  }

  TabelKelasCompanion toCompanion(bool nullToAbsent) {
    return TabelKelasCompanion(
      id: Value(id),
      nama: Value(nama),
      jam: Value(jam),
      mapel: Value(mapel),
      materi: Value(materi),
      urutan: Value(urutan),
      jenjang: Value(jenjang),
      tingkat: Value(tingkat),
      hari: Value(hari),
    );
  }

  factory TabelKela.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TabelKela(
      id: serializer.fromJson<String>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      jam: serializer.fromJson<String>(json['jam']),
      mapel: serializer.fromJson<String>(json['mapel']),
      materi: serializer.fromJson<String>(json['materi']),
      urutan: serializer.fromJson<int>(json['urutan']),
      jenjang: serializer.fromJson<int>(json['jenjang']),
      tingkat: serializer.fromJson<int>(json['tingkat']),
      hari: serializer.fromJson<String>(json['hari']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nama': serializer.toJson<String>(nama),
      'jam': serializer.toJson<String>(jam),
      'mapel': serializer.toJson<String>(mapel),
      'materi': serializer.toJson<String>(materi),
      'urutan': serializer.toJson<int>(urutan),
      'jenjang': serializer.toJson<int>(jenjang),
      'tingkat': serializer.toJson<int>(tingkat),
      'hari': serializer.toJson<String>(hari),
    };
  }

  TabelKela copyWith({
    String? id,
    String? nama,
    String? jam,
    String? mapel,
    String? materi,
    int? urutan,
    int? jenjang,
    int? tingkat,
    String? hari,
  }) => TabelKela(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    jam: jam ?? this.jam,
    mapel: mapel ?? this.mapel,
    materi: materi ?? this.materi,
    urutan: urutan ?? this.urutan,
    jenjang: jenjang ?? this.jenjang,
    tingkat: tingkat ?? this.tingkat,
    hari: hari ?? this.hari,
  );
  TabelKela copyWithCompanion(TabelKelasCompanion data) {
    return TabelKela(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      jam: data.jam.present ? data.jam.value : this.jam,
      mapel: data.mapel.present ? data.mapel.value : this.mapel,
      materi: data.materi.present ? data.materi.value : this.materi,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      jenjang: data.jenjang.present ? data.jenjang.value : this.jenjang,
      tingkat: data.tingkat.present ? data.tingkat.value : this.tingkat,
      hari: data.hari.present ? data.hari.value : this.hari,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TabelKela(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('jam: $jam, ')
          ..write('mapel: $mapel, ')
          ..write('materi: $materi, ')
          ..write('urutan: $urutan, ')
          ..write('jenjang: $jenjang, ')
          ..write('tingkat: $tingkat, ')
          ..write('hari: $hari')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nama, jam, mapel, materi, urutan, jenjang, tingkat, hari);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TabelKela &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.jam == this.jam &&
          other.mapel == this.mapel &&
          other.materi == this.materi &&
          other.urutan == this.urutan &&
          other.jenjang == this.jenjang &&
          other.tingkat == this.tingkat &&
          other.hari == this.hari);
}

class TabelKelasCompanion extends UpdateCompanion<TabelKela> {
  final Value<String> id;
  final Value<String> nama;
  final Value<String> jam;
  final Value<String> mapel;
  final Value<String> materi;
  final Value<int> urutan;
  final Value<int> jenjang;
  final Value<int> tingkat;
  final Value<String> hari;
  final Value<int> rowid;
  const TabelKelasCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.jam = const Value.absent(),
    this.mapel = const Value.absent(),
    this.materi = const Value.absent(),
    this.urutan = const Value.absent(),
    this.jenjang = const Value.absent(),
    this.tingkat = const Value.absent(),
    this.hari = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelKelasCompanion.insert({
    required String id,
    required String nama,
    required String jam,
    required String mapel,
    required String materi,
    required int urutan,
    required int jenjang,
    required int tingkat,
    required String hari,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nama = Value(nama),
       jam = Value(jam),
       mapel = Value(mapel),
       materi = Value(materi),
       urutan = Value(urutan),
       jenjang = Value(jenjang),
       tingkat = Value(tingkat),
       hari = Value(hari);
  static Insertable<TabelKela> custom({
    Expression<String>? id,
    Expression<String>? nama,
    Expression<String>? jam,
    Expression<String>? mapel,
    Expression<String>? materi,
    Expression<int>? urutan,
    Expression<int>? jenjang,
    Expression<int>? tingkat,
    Expression<String>? hari,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (jam != null) 'jam': jam,
      if (mapel != null) 'mapel': mapel,
      if (materi != null) 'materi': materi,
      if (urutan != null) 'urutan': urutan,
      if (jenjang != null) 'jenjang': jenjang,
      if (tingkat != null) 'tingkat': tingkat,
      if (hari != null) 'hari': hari,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelKelasCompanion copyWith({
    Value<String>? id,
    Value<String>? nama,
    Value<String>? jam,
    Value<String>? mapel,
    Value<String>? materi,
    Value<int>? urutan,
    Value<int>? jenjang,
    Value<int>? tingkat,
    Value<String>? hari,
    Value<int>? rowid,
  }) {
    return TabelKelasCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      jam: jam ?? this.jam,
      mapel: mapel ?? this.mapel,
      materi: materi ?? this.materi,
      urutan: urutan ?? this.urutan,
      jenjang: jenjang ?? this.jenjang,
      tingkat: tingkat ?? this.tingkat,
      hari: hari ?? this.hari,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jam.present) {
      map['jam'] = Variable<String>(jam.value);
    }
    if (mapel.present) {
      map['mapel'] = Variable<String>(mapel.value);
    }
    if (materi.present) {
      map['materi'] = Variable<String>(materi.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (jenjang.present) {
      map['jenjang'] = Variable<int>(jenjang.value);
    }
    if (tingkat.present) {
      map['tingkat'] = Variable<int>(tingkat.value);
    }
    if (hari.present) {
      map['hari'] = Variable<String>(hari.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelKelasCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('jam: $jam, ')
          ..write('mapel: $mapel, ')
          ..write('materi: $materi, ')
          ..write('urutan: $urutan, ')
          ..write('jenjang: $jenjang, ')
          ..write('tingkat: $tingkat, ')
          ..write('hari: $hari, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelSiswaTable extends TabelSiswa
    with TableInfo<$TabelSiswaTable, TabelSiswaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelSiswaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kelasIdMeta = const VerificationMeta(
    'kelasId',
  );
  @override
  late final GeneratedColumn<String> kelasId = GeneratedColumn<String>(
    'kelas_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kelas (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kelasId, nama, urutan];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'siswa';
  @override
  VerificationContext validateIntegrity(
    Insertable<TabelSiswaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kelas_id')) {
      context.handle(
        _kelasIdMeta,
        kelasId.isAcceptableOrUnknown(data['kelas_id']!, _kelasIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kelasIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TabelSiswaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TabelSiswaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kelasId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kelas_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
    );
  }

  @override
  $TabelSiswaTable createAlias(String alias) {
    return $TabelSiswaTable(attachedDatabase, alias);
  }
}

class TabelSiswaData extends DataClass implements Insertable<TabelSiswaData> {
  final String id;
  final String kelasId;
  final String nama;
  final int urutan;
  const TabelSiswaData({
    required this.id,
    required this.kelasId,
    required this.nama,
    required this.urutan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kelas_id'] = Variable<String>(kelasId);
    map['nama'] = Variable<String>(nama);
    map['urutan'] = Variable<int>(urutan);
    return map;
  }

  TabelSiswaCompanion toCompanion(bool nullToAbsent) {
    return TabelSiswaCompanion(
      id: Value(id),
      kelasId: Value(kelasId),
      nama: Value(nama),
      urutan: Value(urutan),
    );
  }

  factory TabelSiswaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TabelSiswaData(
      id: serializer.fromJson<String>(json['id']),
      kelasId: serializer.fromJson<String>(json['kelasId']),
      nama: serializer.fromJson<String>(json['nama']),
      urutan: serializer.fromJson<int>(json['urutan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kelasId': serializer.toJson<String>(kelasId),
      'nama': serializer.toJson<String>(nama),
      'urutan': serializer.toJson<int>(urutan),
    };
  }

  TabelSiswaData copyWith({
    String? id,
    String? kelasId,
    String? nama,
    int? urutan,
  }) => TabelSiswaData(
    id: id ?? this.id,
    kelasId: kelasId ?? this.kelasId,
    nama: nama ?? this.nama,
    urutan: urutan ?? this.urutan,
  );
  TabelSiswaData copyWithCompanion(TabelSiswaCompanion data) {
    return TabelSiswaData(
      id: data.id.present ? data.id.value : this.id,
      kelasId: data.kelasId.present ? data.kelasId.value : this.kelasId,
      nama: data.nama.present ? data.nama.value : this.nama,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TabelSiswaData(')
          ..write('id: $id, ')
          ..write('kelasId: $kelasId, ')
          ..write('nama: $nama, ')
          ..write('urutan: $urutan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kelasId, nama, urutan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TabelSiswaData &&
          other.id == this.id &&
          other.kelasId == this.kelasId &&
          other.nama == this.nama &&
          other.urutan == this.urutan);
}

class TabelSiswaCompanion extends UpdateCompanion<TabelSiswaData> {
  final Value<String> id;
  final Value<String> kelasId;
  final Value<String> nama;
  final Value<int> urutan;
  final Value<int> rowid;
  const TabelSiswaCompanion({
    this.id = const Value.absent(),
    this.kelasId = const Value.absent(),
    this.nama = const Value.absent(),
    this.urutan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelSiswaCompanion.insert({
    required String id,
    required String kelasId,
    required String nama,
    required int urutan,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kelasId = Value(kelasId),
       nama = Value(nama),
       urutan = Value(urutan);
  static Insertable<TabelSiswaData> custom({
    Expression<String>? id,
    Expression<String>? kelasId,
    Expression<String>? nama,
    Expression<int>? urutan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kelasId != null) 'kelas_id': kelasId,
      if (nama != null) 'nama': nama,
      if (urutan != null) 'urutan': urutan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelSiswaCompanion copyWith({
    Value<String>? id,
    Value<String>? kelasId,
    Value<String>? nama,
    Value<int>? urutan,
    Value<int>? rowid,
  }) {
    return TabelSiswaCompanion(
      id: id ?? this.id,
      kelasId: kelasId ?? this.kelasId,
      nama: nama ?? this.nama,
      urutan: urutan ?? this.urutan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kelasId.present) {
      map['kelas_id'] = Variable<String>(kelasId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelSiswaCompanion(')
          ..write('id: $id, ')
          ..write('kelasId: $kelasId, ')
          ..write('nama: $nama, ')
          ..write('urutan: $urutan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelSesiTable extends TabelSesi
    with TableInfo<$TabelSesiTable, TabelSesiData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelSesiTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kelasIdMeta = const VerificationMeta(
    'kelasId',
  );
  @override
  late final GeneratedColumn<String> kelasId = GeneratedColumn<String>(
    'kelas_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kelas (id)',
    ),
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<String> tanggal = GeneratedColumn<String>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kelasId, tanggal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sesi';
  @override
  VerificationContext validateIntegrity(
    Insertable<TabelSesiData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kelas_id')) {
      context.handle(
        _kelasIdMeta,
        kelasId.isAcceptableOrUnknown(data['kelas_id']!, _kelasIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kelasIdMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    } else if (isInserting) {
      context.missing(_tanggalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kelasId, tanggal},
  ];
  @override
  TabelSesiData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TabelSesiData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kelasId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kelas_id'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal'],
      )!,
    );
  }

  @override
  $TabelSesiTable createAlias(String alias) {
    return $TabelSesiTable(attachedDatabase, alias);
  }
}

class TabelSesiData extends DataClass implements Insertable<TabelSesiData> {
  final String id;
  final String kelasId;
  final String tanggal;
  const TabelSesiData({
    required this.id,
    required this.kelasId,
    required this.tanggal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kelas_id'] = Variable<String>(kelasId);
    map['tanggal'] = Variable<String>(tanggal);
    return map;
  }

  TabelSesiCompanion toCompanion(bool nullToAbsent) {
    return TabelSesiCompanion(
      id: Value(id),
      kelasId: Value(kelasId),
      tanggal: Value(tanggal),
    );
  }

  factory TabelSesiData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TabelSesiData(
      id: serializer.fromJson<String>(json['id']),
      kelasId: serializer.fromJson<String>(json['kelasId']),
      tanggal: serializer.fromJson<String>(json['tanggal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kelasId': serializer.toJson<String>(kelasId),
      'tanggal': serializer.toJson<String>(tanggal),
    };
  }

  TabelSesiData copyWith({String? id, String? kelasId, String? tanggal}) =>
      TabelSesiData(
        id: id ?? this.id,
        kelasId: kelasId ?? this.kelasId,
        tanggal: tanggal ?? this.tanggal,
      );
  TabelSesiData copyWithCompanion(TabelSesiCompanion data) {
    return TabelSesiData(
      id: data.id.present ? data.id.value : this.id,
      kelasId: data.kelasId.present ? data.kelasId.value : this.kelasId,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TabelSesiData(')
          ..write('id: $id, ')
          ..write('kelasId: $kelasId, ')
          ..write('tanggal: $tanggal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kelasId, tanggal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TabelSesiData &&
          other.id == this.id &&
          other.kelasId == this.kelasId &&
          other.tanggal == this.tanggal);
}

class TabelSesiCompanion extends UpdateCompanion<TabelSesiData> {
  final Value<String> id;
  final Value<String> kelasId;
  final Value<String> tanggal;
  final Value<int> rowid;
  const TabelSesiCompanion({
    this.id = const Value.absent(),
    this.kelasId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelSesiCompanion.insert({
    required String id,
    required String kelasId,
    required String tanggal,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kelasId = Value(kelasId),
       tanggal = Value(tanggal);
  static Insertable<TabelSesiData> custom({
    Expression<String>? id,
    Expression<String>? kelasId,
    Expression<String>? tanggal,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kelasId != null) 'kelas_id': kelasId,
      if (tanggal != null) 'tanggal': tanggal,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelSesiCompanion copyWith({
    Value<String>? id,
    Value<String>? kelasId,
    Value<String>? tanggal,
    Value<int>? rowid,
  }) {
    return TabelSesiCompanion(
      id: id ?? this.id,
      kelasId: kelasId ?? this.kelasId,
      tanggal: tanggal ?? this.tanggal,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kelasId.present) {
      map['kelas_id'] = Variable<String>(kelasId.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<String>(tanggal.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelSesiCompanion(')
          ..write('id: $id, ')
          ..write('kelasId: $kelasId, ')
          ..write('tanggal: $tanggal, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelSesiSiswaTable extends TabelSesiSiswa
    with TableInfo<$TabelSesiSiswaTable, TabelSesiSiswaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelSesiSiswaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sesiIdMeta = const VerificationMeta('sesiId');
  @override
  late final GeneratedColumn<String> sesiId = GeneratedColumn<String>(
    'sesi_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sesi (id)',
    ),
  );
  static const VerificationMeta _siswaIdMeta = const VerificationMeta(
    'siswaId',
  );
  @override
  late final GeneratedColumn<String> siswaId = GeneratedColumn<String>(
    'siswa_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES siswa (id)',
    ),
  );
  static const VerificationMeta _hadirMeta = const VerificationMeta('hadir');
  @override
  late final GeneratedColumn<String> hadir = GeneratedColumn<String>(
    'hadir',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skorMeta = const VerificationMeta('skor');
  @override
  late final GeneratedColumn<int> skor = GeneratedColumn<int>(
    'skor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sesiId,
    siswaId,
    hadir,
    skor,
    catatan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sesi_siswa';
  @override
  VerificationContext validateIntegrity(
    Insertable<TabelSesiSiswaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sesi_id')) {
      context.handle(
        _sesiIdMeta,
        sesiId.isAcceptableOrUnknown(data['sesi_id']!, _sesiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sesiIdMeta);
    }
    if (data.containsKey('siswa_id')) {
      context.handle(
        _siswaIdMeta,
        siswaId.isAcceptableOrUnknown(data['siswa_id']!, _siswaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_siswaIdMeta);
    }
    if (data.containsKey('hadir')) {
      context.handle(
        _hadirMeta,
        hadir.isAcceptableOrUnknown(data['hadir']!, _hadirMeta),
      );
    } else if (isInserting) {
      context.missing(_hadirMeta);
    }
    if (data.containsKey('skor')) {
      context.handle(
        _skorMeta,
        skor.isAcceptableOrUnknown(data['skor']!, _skorMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    } else if (isInserting) {
      context.missing(_catatanMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sesiId, siswaId},
  ];
  @override
  TabelSesiSiswaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TabelSesiSiswaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sesiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sesi_id'],
      )!,
      siswaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}siswa_id'],
      )!,
      hadir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hadir'],
      )!,
      skor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skor'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      )!,
    );
  }

  @override
  $TabelSesiSiswaTable createAlias(String alias) {
    return $TabelSesiSiswaTable(attachedDatabase, alias);
  }
}

class TabelSesiSiswaData extends DataClass
    implements Insertable<TabelSesiSiswaData> {
  final String id;
  final String sesiId;
  final String siswaId;
  final String hadir;
  final int? skor;
  final String catatan;
  const TabelSesiSiswaData({
    required this.id,
    required this.sesiId,
    required this.siswaId,
    required this.hadir,
    this.skor,
    required this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sesi_id'] = Variable<String>(sesiId);
    map['siswa_id'] = Variable<String>(siswaId);
    map['hadir'] = Variable<String>(hadir);
    if (!nullToAbsent || skor != null) {
      map['skor'] = Variable<int>(skor);
    }
    map['catatan'] = Variable<String>(catatan);
    return map;
  }

  TabelSesiSiswaCompanion toCompanion(bool nullToAbsent) {
    return TabelSesiSiswaCompanion(
      id: Value(id),
      sesiId: Value(sesiId),
      siswaId: Value(siswaId),
      hadir: Value(hadir),
      skor: skor == null && nullToAbsent ? const Value.absent() : Value(skor),
      catatan: Value(catatan),
    );
  }

  factory TabelSesiSiswaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TabelSesiSiswaData(
      id: serializer.fromJson<String>(json['id']),
      sesiId: serializer.fromJson<String>(json['sesiId']),
      siswaId: serializer.fromJson<String>(json['siswaId']),
      hadir: serializer.fromJson<String>(json['hadir']),
      skor: serializer.fromJson<int?>(json['skor']),
      catatan: serializer.fromJson<String>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sesiId': serializer.toJson<String>(sesiId),
      'siswaId': serializer.toJson<String>(siswaId),
      'hadir': serializer.toJson<String>(hadir),
      'skor': serializer.toJson<int?>(skor),
      'catatan': serializer.toJson<String>(catatan),
    };
  }

  TabelSesiSiswaData copyWith({
    String? id,
    String? sesiId,
    String? siswaId,
    String? hadir,
    Value<int?> skor = const Value.absent(),
    String? catatan,
  }) => TabelSesiSiswaData(
    id: id ?? this.id,
    sesiId: sesiId ?? this.sesiId,
    siswaId: siswaId ?? this.siswaId,
    hadir: hadir ?? this.hadir,
    skor: skor.present ? skor.value : this.skor,
    catatan: catatan ?? this.catatan,
  );
  TabelSesiSiswaData copyWithCompanion(TabelSesiSiswaCompanion data) {
    return TabelSesiSiswaData(
      id: data.id.present ? data.id.value : this.id,
      sesiId: data.sesiId.present ? data.sesiId.value : this.sesiId,
      siswaId: data.siswaId.present ? data.siswaId.value : this.siswaId,
      hadir: data.hadir.present ? data.hadir.value : this.hadir,
      skor: data.skor.present ? data.skor.value : this.skor,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TabelSesiSiswaData(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('siswaId: $siswaId, ')
          ..write('hadir: $hadir, ')
          ..write('skor: $skor, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sesiId, siswaId, hadir, skor, catatan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TabelSesiSiswaData &&
          other.id == this.id &&
          other.sesiId == this.sesiId &&
          other.siswaId == this.siswaId &&
          other.hadir == this.hadir &&
          other.skor == this.skor &&
          other.catatan == this.catatan);
}

class TabelSesiSiswaCompanion extends UpdateCompanion<TabelSesiSiswaData> {
  final Value<String> id;
  final Value<String> sesiId;
  final Value<String> siswaId;
  final Value<String> hadir;
  final Value<int?> skor;
  final Value<String> catatan;
  final Value<int> rowid;
  const TabelSesiSiswaCompanion({
    this.id = const Value.absent(),
    this.sesiId = const Value.absent(),
    this.siswaId = const Value.absent(),
    this.hadir = const Value.absent(),
    this.skor = const Value.absent(),
    this.catatan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelSesiSiswaCompanion.insert({
    required String id,
    required String sesiId,
    required String siswaId,
    required String hadir,
    this.skor = const Value.absent(),
    required String catatan,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sesiId = Value(sesiId),
       siswaId = Value(siswaId),
       hadir = Value(hadir),
       catatan = Value(catatan);
  static Insertable<TabelSesiSiswaData> custom({
    Expression<String>? id,
    Expression<String>? sesiId,
    Expression<String>? siswaId,
    Expression<String>? hadir,
    Expression<int>? skor,
    Expression<String>? catatan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sesiId != null) 'sesi_id': sesiId,
      if (siswaId != null) 'siswa_id': siswaId,
      if (hadir != null) 'hadir': hadir,
      if (skor != null) 'skor': skor,
      if (catatan != null) 'catatan': catatan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelSesiSiswaCompanion copyWith({
    Value<String>? id,
    Value<String>? sesiId,
    Value<String>? siswaId,
    Value<String>? hadir,
    Value<int?>? skor,
    Value<String>? catatan,
    Value<int>? rowid,
  }) {
    return TabelSesiSiswaCompanion(
      id: id ?? this.id,
      sesiId: sesiId ?? this.sesiId,
      siswaId: siswaId ?? this.siswaId,
      hadir: hadir ?? this.hadir,
      skor: skor ?? this.skor,
      catatan: catatan ?? this.catatan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sesiId.present) {
      map['sesi_id'] = Variable<String>(sesiId.value);
    }
    if (siswaId.present) {
      map['siswa_id'] = Variable<String>(siswaId.value);
    }
    if (hadir.present) {
      map['hadir'] = Variable<String>(hadir.value);
    }
    if (skor.present) {
      map['skor'] = Variable<int>(skor.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelSesiSiswaCompanion(')
          ..write('id: $id, ')
          ..write('sesiId: $sesiId, ')
          ..write('siswaId: $siswaId, ')
          ..write('hadir: $hadir, ')
          ..write('skor: $skor, ')
          ..write('catatan: $catatan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelDrafTable extends TabelDraf
    with TableInfo<$TabelDrafTable, TabelDrafData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelDrafTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kunciMeta = const VerificationMeta('kunci');
  @override
  late final GeneratedColumn<String> kunci = GeneratedColumn<String>(
    'kunci',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isiMeta = const VerificationMeta('isi');
  @override
  late final GeneratedColumn<String> isi = GeneratedColumn<String>(
    'isi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [kunci, isi];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_sesi';
  @override
  VerificationContext validateIntegrity(
    Insertable<TabelDrafData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kunci')) {
      context.handle(
        _kunciMeta,
        kunci.isAcceptableOrUnknown(data['kunci']!, _kunciMeta),
      );
    } else if (isInserting) {
      context.missing(_kunciMeta);
    }
    if (data.containsKey('isi')) {
      context.handle(
        _isiMeta,
        isi.isAcceptableOrUnknown(data['isi']!, _isiMeta),
      );
    } else if (isInserting) {
      context.missing(_isiMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kunci};
  @override
  TabelDrafData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TabelDrafData(
      kunci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kunci'],
      )!,
      isi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isi'],
      )!,
    );
  }

  @override
  $TabelDrafTable createAlias(String alias) {
    return $TabelDrafTable(attachedDatabase, alias);
  }
}

class TabelDrafData extends DataClass implements Insertable<TabelDrafData> {
  final String kunci;
  final String isi;
  const TabelDrafData({required this.kunci, required this.isi});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kunci'] = Variable<String>(kunci);
    map['isi'] = Variable<String>(isi);
    return map;
  }

  TabelDrafCompanion toCompanion(bool nullToAbsent) {
    return TabelDrafCompanion(kunci: Value(kunci), isi: Value(isi));
  }

  factory TabelDrafData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TabelDrafData(
      kunci: serializer.fromJson<String>(json['kunci']),
      isi: serializer.fromJson<String>(json['isi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kunci': serializer.toJson<String>(kunci),
      'isi': serializer.toJson<String>(isi),
    };
  }

  TabelDrafData copyWith({String? kunci, String? isi}) =>
      TabelDrafData(kunci: kunci ?? this.kunci, isi: isi ?? this.isi);
  TabelDrafData copyWithCompanion(TabelDrafCompanion data) {
    return TabelDrafData(
      kunci: data.kunci.present ? data.kunci.value : this.kunci,
      isi: data.isi.present ? data.isi.value : this.isi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TabelDrafData(')
          ..write('kunci: $kunci, ')
          ..write('isi: $isi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kunci, isi);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TabelDrafData &&
          other.kunci == this.kunci &&
          other.isi == this.isi);
}

class TabelDrafCompanion extends UpdateCompanion<TabelDrafData> {
  final Value<String> kunci;
  final Value<String> isi;
  final Value<int> rowid;
  const TabelDrafCompanion({
    this.kunci = const Value.absent(),
    this.isi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelDrafCompanion.insert({
    required String kunci,
    required String isi,
    this.rowid = const Value.absent(),
  }) : kunci = Value(kunci),
       isi = Value(isi);
  static Insertable<TabelDrafData> custom({
    Expression<String>? kunci,
    Expression<String>? isi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kunci != null) 'kunci': kunci,
      if (isi != null) 'isi': isi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelDrafCompanion copyWith({
    Value<String>? kunci,
    Value<String>? isi,
    Value<int>? rowid,
  }) {
    return TabelDrafCompanion(
      kunci: kunci ?? this.kunci,
      isi: isi ?? this.isi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kunci.present) {
      map['kunci'] = Variable<String>(kunci.value);
    }
    if (isi.present) {
      map['isi'] = Variable<String>(isi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelDrafCompanion(')
          ..write('kunci: $kunci, ')
          ..write('isi: $isi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Db extends GeneratedDatabase {
  _$Db(QueryExecutor e) : super(e);
  $DbManager get managers => $DbManager(this);
  late final $TabelKelasTable tabelKelas = $TabelKelasTable(this);
  late final $TabelSiswaTable tabelSiswa = $TabelSiswaTable(this);
  late final $TabelSesiTable tabelSesi = $TabelSesiTable(this);
  late final $TabelSesiSiswaTable tabelSesiSiswa = $TabelSesiSiswaTable(this);
  late final $TabelDrafTable tabelDraf = $TabelDrafTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tabelKelas,
    tabelSiswa,
    tabelSesi,
    tabelSesiSiswa,
    tabelDraf,
  ];
}

typedef $$TabelKelasTableCreateCompanionBuilder = TabelKelasCompanion Function({
  required String id,
  required String nama,
  required String jam,
  required String mapel,
  required String materi,
  required int urutan,
  required int jenjang,
  required int tingkat,
  required String hari,
  Value<int> rowid,
});
typedef $$TabelKelasTableUpdateCompanionBuilder = TabelKelasCompanion Function({
  Value<String> id,
  Value<String> nama,
  Value<String> jam,
  Value<String> mapel,
  Value<String> materi,
  Value<int> urutan,
  Value<int> jenjang,
  Value<int> tingkat,
  Value<String> hari,
  Value<int> rowid,
});

final class $$TabelKelasTableReferences
    extends BaseReferences<_$Db, $TabelKelasTable, TabelKela> {
  $$TabelKelasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TabelSiswaTable, List<TabelSiswaData>>
  _tabelSiswaRefsTable(_$Db db) => MultiTypedResultKey.fromTable(
    db.tabelSiswa,
    aliasName: 'kelas__id__siswa__kelas_id',
  );

  $$TabelSiswaTableProcessedTableManager get tabelSiswaRefs {
    final manager = $$TabelSiswaTableTableManager(
      $_db,
      $_db.tabelSiswa,
    ).filter((f) => f.kelasId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tabelSiswaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TabelSesiTable, List<TabelSesiData>>
  _tabelSesiRefsTable(_$Db db) => MultiTypedResultKey.fromTable(
    db.tabelSesi,
    aliasName: 'kelas__id__sesi__kelas_id',
  );

  $$TabelSesiTableProcessedTableManager get tabelSesiRefs {
    final manager = $$TabelSesiTableTableManager(
      $_db,
      $_db.tabelSesi,
    ).filter((f) => f.kelasId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tabelSesiRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TabelKelasTableFilterComposer extends Composer<_$Db, $TabelKelasTable> {
  $$TabelKelasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jam => $composableBuilder(
    column: $table.jam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mapel => $composableBuilder(
    column: $table.mapel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get materi => $composableBuilder(
    column: $table.materi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jenjang => $composableBuilder(
    column: $table.jenjang,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tingkat => $composableBuilder(
    column: $table.tingkat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hari => $composableBuilder(
    column: $table.hari,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tabelSiswaRefs(
    Expression<bool> Function($$TabelSiswaTableFilterComposer f) f,
  ) {
    final $$TabelSiswaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSiswa,
      getReferencedColumn: (t) => t.kelasId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSiswaTableFilterComposer(
            $db: $db,
            $table: $db.tabelSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tabelSesiRefs(
    Expression<bool> Function($$TabelSesiTableFilterComposer f) f,
  ) {
    final $$TabelSesiTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSesi,
      getReferencedColumn: (t) => t.kelasId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiTableFilterComposer(
            $db: $db,
            $table: $db.tabelSesi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabelKelasTableOrderingComposer
    extends Composer<_$Db, $TabelKelasTable> {
  $$TabelKelasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jam => $composableBuilder(
    column: $table.jam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mapel => $composableBuilder(
    column: $table.mapel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get materi => $composableBuilder(
    column: $table.materi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jenjang => $composableBuilder(
    column: $table.jenjang,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tingkat => $composableBuilder(
    column: $table.tingkat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hari => $composableBuilder(
    column: $table.hari,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TabelKelasTableAnnotationComposer
    extends Composer<_$Db, $TabelKelasTable> {
  $$TabelKelasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get jam =>
      $composableBuilder(column: $table.jam, builder: (column) => column);

  GeneratedColumn<String> get mapel =>
      $composableBuilder(column: $table.mapel, builder: (column) => column);

  GeneratedColumn<String> get materi =>
      $composableBuilder(column: $table.materi, builder: (column) => column);

  GeneratedColumn<int> get urutan =>
      $composableBuilder(column: $table.urutan, builder: (column) => column);

  GeneratedColumn<int> get jenjang =>
      $composableBuilder(column: $table.jenjang, builder: (column) => column);

  GeneratedColumn<int> get tingkat =>
      $composableBuilder(column: $table.tingkat, builder: (column) => column);

  GeneratedColumn<String> get hari =>
      $composableBuilder(column: $table.hari, builder: (column) => column);

  Expression<T> tabelSiswaRefs<T extends Object>(
    Expression<T> Function($$TabelSiswaTableAnnotationComposer a) f,
  ) {
    final $$TabelSiswaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSiswa,
      getReferencedColumn: (t) => t.kelasId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSiswaTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tabelSesiRefs<T extends Object>(
    Expression<T> Function($$TabelSesiTableAnnotationComposer a) f,
  ) {
    final $$TabelSesiTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSesi,
      getReferencedColumn: (t) => t.kelasId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelSesi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabelKelasTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TabelKelasTable,
          TabelKela,
          $$TabelKelasTableFilterComposer,
          $$TabelKelasTableOrderingComposer,
          $$TabelKelasTableAnnotationComposer,
          $$TabelKelasTableCreateCompanionBuilder,
          $$TabelKelasTableUpdateCompanionBuilder,
          (TabelKela, $$TabelKelasTableReferences),
          TabelKela,
          PrefetchHooks Function({bool tabelSiswaRefs, bool tabelSesiRefs})
        > {
  $$TabelKelasTableTableManager(_$Db db, $TabelKelasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TabelKelasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TabelKelasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TabelKelasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> jam = const Value.absent(),
                Value<String> mapel = const Value.absent(),
                Value<String> materi = const Value.absent(),
                Value<int> urutan = const Value.absent(),
                Value<int> jenjang = const Value.absent(),
                Value<int> tingkat = const Value.absent(),
                Value<String> hari = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TabelKelasCompanion(
                id: id,
                nama: nama,
                jam: jam,
                mapel: mapel,
                materi: materi,
                urutan: urutan,
                jenjang: jenjang,
                tingkat: tingkat,
                hari: hari,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nama,
                required String jam,
                required String mapel,
                required String materi,
                required int urutan,
                required int jenjang,
                required int tingkat,
                required String hari,
                Value<int> rowid = const Value.absent(),
              }) => TabelKelasCompanion.insert(
                id: id,
                nama: nama,
                jam: jam,
                mapel: mapel,
                materi: materi,
                urutan: urutan,
                jenjang: jenjang,
                tingkat: tingkat,
                hari: hari,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TabelKelasTable, TabelKela>(table),
                  $$TabelKelasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({tabelSiswaRefs = false, tabelSesiRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tabelSiswaRefs) db.tabelSiswa,
                    if (tabelSesiRefs) db.tabelSesi,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tabelSiswaRefs)
                        await $_getPrefetchedDataByColumns<
                          TabelKela,
                          $TabelKelasTable,
                          TabelSiswaData,
                          $TabelSiswaTable
                        >(
                          currentTable: table,
                          referencedTable: $$TabelKelasTableReferences
                              ._tabelSiswaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TabelKelasTableReferences(
                                db,
                                table,
                                p0,
                              ).tabelSiswaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'kelas_id',
                          typedResults: items,
                        ),
                      if (tabelSesiRefs)
                        await $_getPrefetchedDataByColumns<
                          TabelKela,
                          $TabelKelasTable,
                          TabelSesiData,
                          $TabelSesiTable
                        >(
                          currentTable: table,
                          referencedTable: $$TabelKelasTableReferences
                              ._tabelSesiRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TabelKelasTableReferences(
                                db,
                                table,
                                p0,
                              ).tabelSesiRefs,
                          currentColumn: 'id',
                          referencedColumn: 'kelas_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TabelKelasTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TabelKelasTable,
      TabelKela,
      $$TabelKelasTableFilterComposer,
      $$TabelKelasTableOrderingComposer,
      $$TabelKelasTableAnnotationComposer,
      $$TabelKelasTableCreateCompanionBuilder,
      $$TabelKelasTableUpdateCompanionBuilder,
      (TabelKela, $$TabelKelasTableReferences),
      TabelKela,
      PrefetchHooks Function({bool tabelSiswaRefs, bool tabelSesiRefs})
    >;
typedef $$TabelSiswaTableCreateCompanionBuilder = TabelSiswaCompanion Function({
  required String id,
  required String kelasId,
  required String nama,
  required int urutan,
  Value<int> rowid,
});
typedef $$TabelSiswaTableUpdateCompanionBuilder = TabelSiswaCompanion Function({
  Value<String> id,
  Value<String> kelasId,
  Value<String> nama,
  Value<int> urutan,
  Value<int> rowid,
});

final class $$TabelSiswaTableReferences
    extends BaseReferences<_$Db, $TabelSiswaTable, TabelSiswaData> {
  $$TabelSiswaTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TabelKelasTable _kelasIdTable(_$Db db) =>
      db.tabelKelas.createAlias('siswa__kelas_id__kelas__id');

  $$TabelKelasTableProcessedTableManager get kelasId {
    final $_column = $_itemColumn<String>('kelas_id')!;

    final manager = $$TabelKelasTableTableManager(
      $_db,
      $_db.tabelKelas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_kelasIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TabelSesiSiswaTable, List<TabelSesiSiswaData>>
  _tabelSesiSiswaRefsTable(_$Db db) => MultiTypedResultKey.fromTable(
    db.tabelSesiSiswa,
    aliasName: 'siswa__id__sesi_siswa__siswa_id',
  );

  $$TabelSesiSiswaTableProcessedTableManager get tabelSesiSiswaRefs {
    final manager = $$TabelSesiSiswaTableTableManager(
      $_db,
      $_db.tabelSesiSiswa,
    ).filter((f) => f.siswaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tabelSesiSiswaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TabelSiswaTableFilterComposer extends Composer<_$Db, $TabelSiswaTable> {
  $$TabelSiswaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnFilters(column),
  );

  $$TabelKelasTableFilterComposer get kelasId {
    final $$TabelKelasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kelasId,
      referencedTable: $db.tabelKelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelKelasTableFilterComposer(
            $db: $db,
            $table: $db.tabelKelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> tabelSesiSiswaRefs(
    Expression<bool> Function($$TabelSesiSiswaTableFilterComposer f) f,
  ) {
    final $$TabelSesiSiswaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSesiSiswa,
      getReferencedColumn: (t) => t.siswaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiSiswaTableFilterComposer(
            $db: $db,
            $table: $db.tabelSesiSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabelSiswaTableOrderingComposer
    extends Composer<_$Db, $TabelSiswaTable> {
  $$TabelSiswaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urutan => $composableBuilder(
    column: $table.urutan,
    builder: (column) => ColumnOrderings(column),
  );

  $$TabelKelasTableOrderingComposer get kelasId {
    final $$TabelKelasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kelasId,
      referencedTable: $db.tabelKelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelKelasTableOrderingComposer(
            $db: $db,
            $table: $db.tabelKelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TabelSiswaTableAnnotationComposer
    extends Composer<_$Db, $TabelSiswaTable> {
  $$TabelSiswaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<int> get urutan =>
      $composableBuilder(column: $table.urutan, builder: (column) => column);

  $$TabelKelasTableAnnotationComposer get kelasId {
    final $$TabelKelasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kelasId,
      referencedTable: $db.tabelKelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelKelasTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelKelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> tabelSesiSiswaRefs<T extends Object>(
    Expression<T> Function($$TabelSesiSiswaTableAnnotationComposer a) f,
  ) {
    final $$TabelSesiSiswaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSesiSiswa,
      getReferencedColumn: (t) => t.siswaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiSiswaTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelSesiSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabelSiswaTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TabelSiswaTable,
          TabelSiswaData,
          $$TabelSiswaTableFilterComposer,
          $$TabelSiswaTableOrderingComposer,
          $$TabelSiswaTableAnnotationComposer,
          $$TabelSiswaTableCreateCompanionBuilder,
          $$TabelSiswaTableUpdateCompanionBuilder,
          (TabelSiswaData, $$TabelSiswaTableReferences),
          TabelSiswaData,
          PrefetchHooks Function({bool kelasId, bool tabelSesiSiswaRefs})
        > {
  $$TabelSiswaTableTableManager(_$Db db, $TabelSiswaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TabelSiswaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TabelSiswaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TabelSiswaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kelasId = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<int> urutan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TabelSiswaCompanion(
                id: id,
                kelasId: kelasId,
                nama: nama,
                urutan: urutan,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kelasId,
                required String nama,
                required int urutan,
                Value<int> rowid = const Value.absent(),
              }) => TabelSiswaCompanion.insert(
                id: id,
                kelasId: kelasId,
                nama: nama,
                urutan: urutan,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TabelSiswaTable, TabelSiswaData>(table),
                  $$TabelSiswaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({kelasId = false, tabelSesiSiswaRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tabelSesiSiswaRefs) db.tabelSesiSiswa,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (kelasId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.kelasId,
                            referencedTable: $$TabelSiswaTableReferences
                                ._kelasIdTable(db),
                            referencedColumn: $$TabelSiswaTableReferences
                                ._kelasIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tabelSesiSiswaRefs)
                        await $_getPrefetchedDataByColumns<
                          TabelSiswaData,
                          $TabelSiswaTable,
                          TabelSesiSiswaData,
                          $TabelSesiSiswaTable
                        >(
                          currentTable: table,
                          referencedTable: $$TabelSiswaTableReferences
                              ._tabelSesiSiswaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TabelSiswaTableReferences(
                                db,
                                table,
                                p0,
                              ).tabelSesiSiswaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'siswa_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TabelSiswaTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TabelSiswaTable,
      TabelSiswaData,
      $$TabelSiswaTableFilterComposer,
      $$TabelSiswaTableOrderingComposer,
      $$TabelSiswaTableAnnotationComposer,
      $$TabelSiswaTableCreateCompanionBuilder,
      $$TabelSiswaTableUpdateCompanionBuilder,
      (TabelSiswaData, $$TabelSiswaTableReferences),
      TabelSiswaData,
      PrefetchHooks Function({bool kelasId, bool tabelSesiSiswaRefs})
    >;
typedef $$TabelSesiTableCreateCompanionBuilder = TabelSesiCompanion Function({
  required String id,
  required String kelasId,
  required String tanggal,
  Value<int> rowid,
});
typedef $$TabelSesiTableUpdateCompanionBuilder = TabelSesiCompanion Function({
  Value<String> id,
  Value<String> kelasId,
  Value<String> tanggal,
  Value<int> rowid,
});

final class $$TabelSesiTableReferences
    extends BaseReferences<_$Db, $TabelSesiTable, TabelSesiData> {
  $$TabelSesiTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TabelKelasTable _kelasIdTable(_$Db db) =>
      db.tabelKelas.createAlias('sesi__kelas_id__kelas__id');

  $$TabelKelasTableProcessedTableManager get kelasId {
    final $_column = $_itemColumn<String>('kelas_id')!;

    final manager = $$TabelKelasTableTableManager(
      $_db,
      $_db.tabelKelas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_kelasIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TabelSesiSiswaTable, List<TabelSesiSiswaData>>
  _tabelSesiSiswaRefsTable(_$Db db) => MultiTypedResultKey.fromTable(
    db.tabelSesiSiswa,
    aliasName: 'sesi__id__sesi_siswa__sesi_id',
  );

  $$TabelSesiSiswaTableProcessedTableManager get tabelSesiSiswaRefs {
    final manager = $$TabelSesiSiswaTableTableManager(
      $_db,
      $_db.tabelSesiSiswa,
    ).filter((f) => f.sesiId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_tabelSesiSiswaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TabelSesiTableFilterComposer extends Composer<_$Db, $TabelSesiTable> {
  $$TabelSesiTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  $$TabelKelasTableFilterComposer get kelasId {
    final $$TabelKelasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kelasId,
      referencedTable: $db.tabelKelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelKelasTableFilterComposer(
            $db: $db,
            $table: $db.tabelKelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> tabelSesiSiswaRefs(
    Expression<bool> Function($$TabelSesiSiswaTableFilterComposer f) f,
  ) {
    final $$TabelSesiSiswaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSesiSiswa,
      getReferencedColumn: (t) => t.sesiId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiSiswaTableFilterComposer(
            $db: $db,
            $table: $db.tabelSesiSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabelSesiTableOrderingComposer extends Composer<_$Db, $TabelSesiTable> {
  $$TabelSesiTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  $$TabelKelasTableOrderingComposer get kelasId {
    final $$TabelKelasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kelasId,
      referencedTable: $db.tabelKelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelKelasTableOrderingComposer(
            $db: $db,
            $table: $db.tabelKelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TabelSesiTableAnnotationComposer
    extends Composer<_$Db, $TabelSesiTable> {
  $$TabelSesiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  $$TabelKelasTableAnnotationComposer get kelasId {
    final $$TabelKelasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.kelasId,
      referencedTable: $db.tabelKelas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelKelasTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelKelas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> tabelSesiSiswaRefs<T extends Object>(
    Expression<T> Function($$TabelSesiSiswaTableAnnotationComposer a) f,
  ) {
    final $$TabelSesiSiswaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tabelSesiSiswa,
      getReferencedColumn: (t) => t.sesiId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiSiswaTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelSesiSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TabelSesiTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TabelSesiTable,
          TabelSesiData,
          $$TabelSesiTableFilterComposer,
          $$TabelSesiTableOrderingComposer,
          $$TabelSesiTableAnnotationComposer,
          $$TabelSesiTableCreateCompanionBuilder,
          $$TabelSesiTableUpdateCompanionBuilder,
          (TabelSesiData, $$TabelSesiTableReferences),
          TabelSesiData,
          PrefetchHooks Function({bool kelasId, bool tabelSesiSiswaRefs})
        > {
  $$TabelSesiTableTableManager(_$Db db, $TabelSesiTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TabelSesiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TabelSesiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TabelSesiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kelasId = const Value.absent(),
                Value<String> tanggal = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TabelSesiCompanion(
                id: id,
                kelasId: kelasId,
                tanggal: tanggal,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kelasId,
                required String tanggal,
                Value<int> rowid = const Value.absent(),
              }) => TabelSesiCompanion.insert(
                id: id,
                kelasId: kelasId,
                tanggal: tanggal,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TabelSesiTable, TabelSesiData>(table),
                  $$TabelSesiTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({kelasId = false, tabelSesiSiswaRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tabelSesiSiswaRefs) db.tabelSesiSiswa,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (kelasId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.kelasId,
                            referencedTable: $$TabelSesiTableReferences
                                ._kelasIdTable(db),
                            referencedColumn: $$TabelSesiTableReferences
                                ._kelasIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tabelSesiSiswaRefs)
                        await $_getPrefetchedDataByColumns<
                          TabelSesiData,
                          $TabelSesiTable,
                          TabelSesiSiswaData,
                          $TabelSesiSiswaTable
                        >(
                          currentTable: table,
                          referencedTable: $$TabelSesiTableReferences
                              ._tabelSesiSiswaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TabelSesiTableReferences(
                                db,
                                table,
                                p0,
                              ).tabelSesiSiswaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sesi_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TabelSesiTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TabelSesiTable,
      TabelSesiData,
      $$TabelSesiTableFilterComposer,
      $$TabelSesiTableOrderingComposer,
      $$TabelSesiTableAnnotationComposer,
      $$TabelSesiTableCreateCompanionBuilder,
      $$TabelSesiTableUpdateCompanionBuilder,
      (TabelSesiData, $$TabelSesiTableReferences),
      TabelSesiData,
      PrefetchHooks Function({bool kelasId, bool tabelSesiSiswaRefs})
    >;
typedef $$TabelSesiSiswaTableCreateCompanionBuilder =
    TabelSesiSiswaCompanion Function({
      required String id,
      required String sesiId,
      required String siswaId,
      required String hadir,
      Value<int?> skor,
      required String catatan,
      Value<int> rowid,
    });
typedef $$TabelSesiSiswaTableUpdateCompanionBuilder =
    TabelSesiSiswaCompanion Function({
      Value<String> id,
      Value<String> sesiId,
      Value<String> siswaId,
      Value<String> hadir,
      Value<int?> skor,
      Value<String> catatan,
      Value<int> rowid,
    });

final class $$TabelSesiSiswaTableReferences
    extends BaseReferences<_$Db, $TabelSesiSiswaTable, TabelSesiSiswaData> {
  $$TabelSesiSiswaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TabelSesiTable _sesiIdTable(_$Db db) =>
      db.tabelSesi.createAlias('sesi_siswa__sesi_id__sesi__id');

  $$TabelSesiTableProcessedTableManager get sesiId {
    final $_column = $_itemColumn<String>('sesi_id')!;

    final manager = $$TabelSesiTableTableManager(
      $_db,
      $_db.tabelSesi,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sesiIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TabelSiswaTable _siswaIdTable(_$Db db) =>
      db.tabelSiswa.createAlias('sesi_siswa__siswa_id__siswa__id');

  $$TabelSiswaTableProcessedTableManager get siswaId {
    final $_column = $_itemColumn<String>('siswa_id')!;

    final manager = $$TabelSiswaTableTableManager(
      $_db,
      $_db.tabelSiswa,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_siswaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TabelSesiSiswaTableFilterComposer
    extends Composer<_$Db, $TabelSesiSiswaTable> {
  $$TabelSesiSiswaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hadir => $composableBuilder(
    column: $table.hadir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skor => $composableBuilder(
    column: $table.skor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  $$TabelSesiTableFilterComposer get sesiId {
    final $$TabelSesiTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sesiId,
      referencedTable: $db.tabelSesi,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiTableFilterComposer(
            $db: $db,
            $table: $db.tabelSesi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TabelSiswaTableFilterComposer get siswaId {
    final $$TabelSiswaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.siswaId,
      referencedTable: $db.tabelSiswa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSiswaTableFilterComposer(
            $db: $db,
            $table: $db.tabelSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TabelSesiSiswaTableOrderingComposer
    extends Composer<_$Db, $TabelSesiSiswaTable> {
  $$TabelSesiSiswaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hadir => $composableBuilder(
    column: $table.hadir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skor => $composableBuilder(
    column: $table.skor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  $$TabelSesiTableOrderingComposer get sesiId {
    final $$TabelSesiTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sesiId,
      referencedTable: $db.tabelSesi,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiTableOrderingComposer(
            $db: $db,
            $table: $db.tabelSesi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TabelSiswaTableOrderingComposer get siswaId {
    final $$TabelSiswaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.siswaId,
      referencedTable: $db.tabelSiswa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSiswaTableOrderingComposer(
            $db: $db,
            $table: $db.tabelSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TabelSesiSiswaTableAnnotationComposer
    extends Composer<_$Db, $TabelSesiSiswaTable> {
  $$TabelSesiSiswaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get hadir =>
      $composableBuilder(column: $table.hadir, builder: (column) => column);

  GeneratedColumn<int> get skor =>
      $composableBuilder(column: $table.skor, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  $$TabelSesiTableAnnotationComposer get sesiId {
    final $$TabelSesiTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sesiId,
      referencedTable: $db.tabelSesi,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSesiTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelSesi,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TabelSiswaTableAnnotationComposer get siswaId {
    final $$TabelSiswaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.siswaId,
      referencedTable: $db.tabelSiswa,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TabelSiswaTableAnnotationComposer(
            $db: $db,
            $table: $db.tabelSiswa,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TabelSesiSiswaTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TabelSesiSiswaTable,
          TabelSesiSiswaData,
          $$TabelSesiSiswaTableFilterComposer,
          $$TabelSesiSiswaTableOrderingComposer,
          $$TabelSesiSiswaTableAnnotationComposer,
          $$TabelSesiSiswaTableCreateCompanionBuilder,
          $$TabelSesiSiswaTableUpdateCompanionBuilder,
          (TabelSesiSiswaData, $$TabelSesiSiswaTableReferences),
          TabelSesiSiswaData,
          PrefetchHooks Function({bool sesiId, bool siswaId})
        > {
  $$TabelSesiSiswaTableTableManager(_$Db db, $TabelSesiSiswaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TabelSesiSiswaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TabelSesiSiswaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TabelSesiSiswaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sesiId = const Value.absent(),
                Value<String> siswaId = const Value.absent(),
                Value<String> hadir = const Value.absent(),
                Value<int?> skor = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TabelSesiSiswaCompanion(
                id: id,
                sesiId: sesiId,
                siswaId: siswaId,
                hadir: hadir,
                skor: skor,
                catatan: catatan,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sesiId,
                required String siswaId,
                required String hadir,
                Value<int?> skor = const Value.absent(),
                required String catatan,
                Value<int> rowid = const Value.absent(),
              }) => TabelSesiSiswaCompanion.insert(
                id: id,
                sesiId: sesiId,
                siswaId: siswaId,
                hadir: hadir,
                skor: skor,
                catatan: catatan,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TabelSesiSiswaTable, TabelSesiSiswaData>(table),
                  $$TabelSesiSiswaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sesiId = false, siswaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sesiId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sesiId,
                        referencedTable: $$TabelSesiSiswaTableReferences
                            ._sesiIdTable(db),
                        referencedColumn: $$TabelSesiSiswaTableReferences
                            ._sesiIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (siswaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.siswaId,
                        referencedTable: $$TabelSesiSiswaTableReferences
                            ._siswaIdTable(db),
                        referencedColumn: $$TabelSesiSiswaTableReferences
                            ._siswaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TabelSesiSiswaTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TabelSesiSiswaTable,
      TabelSesiSiswaData,
      $$TabelSesiSiswaTableFilterComposer,
      $$TabelSesiSiswaTableOrderingComposer,
      $$TabelSesiSiswaTableAnnotationComposer,
      $$TabelSesiSiswaTableCreateCompanionBuilder,
      $$TabelSesiSiswaTableUpdateCompanionBuilder,
      (TabelSesiSiswaData, $$TabelSesiSiswaTableReferences),
      TabelSesiSiswaData,
      PrefetchHooks Function({bool sesiId, bool siswaId})
    >;
typedef $$TabelDrafTableCreateCompanionBuilder = TabelDrafCompanion Function({
  required String kunci,
  required String isi,
  Value<int> rowid,
});
typedef $$TabelDrafTableUpdateCompanionBuilder = TabelDrafCompanion Function({
  Value<String> kunci,
  Value<String> isi,
  Value<int> rowid,
});

class $$TabelDrafTableFilterComposer extends Composer<_$Db, $TabelDrafTable> {
  $$TabelDrafTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isi => $composableBuilder(
    column: $table.isi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TabelDrafTableOrderingComposer extends Composer<_$Db, $TabelDrafTable> {
  $$TabelDrafTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isi => $composableBuilder(
    column: $table.isi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TabelDrafTableAnnotationComposer
    extends Composer<_$Db, $TabelDrafTable> {
  $$TabelDrafTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kunci =>
      $composableBuilder(column: $table.kunci, builder: (column) => column);

  GeneratedColumn<String> get isi =>
      $composableBuilder(column: $table.isi, builder: (column) => column);
}

class $$TabelDrafTableTableManager
    extends
        RootTableManager<
          _$Db,
          $TabelDrafTable,
          TabelDrafData,
          $$TabelDrafTableFilterComposer,
          $$TabelDrafTableOrderingComposer,
          $$TabelDrafTableAnnotationComposer,
          $$TabelDrafTableCreateCompanionBuilder,
          $$TabelDrafTableUpdateCompanionBuilder,
          (TabelDrafData, BaseReferences<_$Db, $TabelDrafTable, TabelDrafData>),
          TabelDrafData,
          PrefetchHooks Function()
        > {
  $$TabelDrafTableTableManager(_$Db db, $TabelDrafTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TabelDrafTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TabelDrafTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TabelDrafTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> kunci = const Value.absent(),
            Value<String> isi = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => TabelDrafCompanion(kunci: kunci, isi: isi, rowid: rowid),
          createCompanionCallback: ({
            required String kunci,
            required String isi,
            Value<int> rowid = const Value.absent(),
          }) => TabelDrafCompanion.insert(kunci: kunci, isi: isi, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TabelDrafTable, TabelDrafData>(table),
                  BaseReferences<_$Db, $TabelDrafTable, TabelDrafData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TabelDrafTableProcessedTableManager =
    ProcessedTableManager<
      _$Db,
      $TabelDrafTable,
      TabelDrafData,
      $$TabelDrafTableFilterComposer,
      $$TabelDrafTableOrderingComposer,
      $$TabelDrafTableAnnotationComposer,
      $$TabelDrafTableCreateCompanionBuilder,
      $$TabelDrafTableUpdateCompanionBuilder,
      (TabelDrafData, BaseReferences<_$Db, $TabelDrafTable, TabelDrafData>),
      TabelDrafData,
      PrefetchHooks Function()
    >;

class $DbManager {
  final _$Db _db;
  $DbManager(this._db);
  $$TabelKelasTableTableManager get tabelKelas =>
      $$TabelKelasTableTableManager(_db, _db.tabelKelas);
  $$TabelSiswaTableTableManager get tabelSiswa =>
      $$TabelSiswaTableTableManager(_db, _db.tabelSiswa);
  $$TabelSesiTableTableManager get tabelSesi =>
      $$TabelSesiTableTableManager(_db, _db.tabelSesi);
  $$TabelSesiSiswaTableTableManager get tabelSesiSiswa =>
      $$TabelSesiSiswaTableTableManager(_db, _db.tabelSesiSiswa);
  $$TabelDrafTableTableManager get tabelDraf =>
      $$TabelDrafTableTableManager(_db, _db.tabelDraf);
}
