import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth.dart';
import '../data.dart';
import '../theme.dart';
import '../ui.dart';
import '../validasi.dart';
import 'layar_auth.dart' show LabelKolom;

/// Satu kelas di server: data kelas dan guru yang ditugaskan.
class KelasAdmin {
  KelasAdmin({
    this.id = '',
    this.dibuatOleh,
    this.nama = '',
    this.jenjang = 1,
    this.tingkat = 4,
    this.mapel = 'Matematika',
    this.materi = '',
    List<int>? hari,
    this.jam = '15.00',
    Set<String>? guru,
  }) : hari = hari ?? [],
       guru = guru ?? {};

  /// Kosong untuk kelas yang belum disimpan.
  String id;

  /// Id akun pembuat. Null untuk kelas lama: hanya admin yang mengarsipkannya.
  final String? dibuatOleh;
  String nama;
  int jenjang;
  int tingkat;
  String mapel;
  String materi;
  List<int> hari;
  String jam;

  /// Id akun guru yang ditugaskan.
  Set<String> guru;

  /// Isi baris tabel kelas di server.
  Map<String, dynamic> get barisServer => {
    'nama': nama.trim(),
    'jenjang': kodeJenjang[jenjang],
    'tingkat': jenjang == 4 ? 0 : tingkat,
    'mapel': mapel,
    'materi': materi.trim(),
    'hari': [...hari]..sort(),
    'jam_mulai': jam,
  };
}

typedef GuruAkun = ({String id, String nama});

/// Id akun yang sedang masuk. Null di mode contoh.
String? get idAkun =>
    supabaseSiap ? Supabase.instance.client.auth.currentUser?.id : null;

/// Admin boleh mengarsipkan semua kelas. Guru hanya kelas buatannya.
bool bolehArsipkan(KelasAdmin k) =>
    adalahAdmin.value || (k.dibuatOleh != null && k.dibuatOleh == idAkun);

/// Kelas aktif yang boleh dilihat akun ini beserta penugasannya, dan daftar
/// guru untuk dipilih. Guru hanya mendapat kelasnya sendiri (diatur RLS) dan
/// tidak memuat daftar guru.
Future<({List<KelasAdmin> kelas, List<GuruAkun> guru})> muatKelasAdmin(
  SupabaseClient client,
) async {
  final kelas = await client
      .from('kelas')
      .select(
        'id, nama, jenjang, tingkat, mapel, materi, hari, jam_mulai, '
        'dibuat_oleh',
      )
      .isFilter('deleted_at', null)
      .order('nama', ascending: true)
      .timeout(const Duration(seconds: 15));
  final tugas = await client
      .from('kelas_guru')
      .select('kelas_id, guru_id')
      .isFilter('deleted_at', null)
      .timeout(const Duration(seconds: 15));
  // Dari profiles, bukan guru_publik: view itu juga memuat akun yang belum
  // disetujui. Admin boleh membaca semua profil.
  final guru = adalahAdmin.value
      ? await client
            .from('profiles')
            .select('id, nama')
            .eq('aktif', true)
            .isFilter('deleted_at', null)
            .order('nama', ascending: true)
            .timeout(const Duration(seconds: 15))
      : const <Map<String, dynamic>>[];
  final per = <String, Set<String>>{};
  for (final t in tugas) {
    (per[t['kelas_id'] as String] ??= {}).add(t['guru_id'] as String);
  }
  return (
    kelas:
        [
          for (final r in kelas)
            if (kodeJenjang.indexOf('${r['jenjang']}') case final j when j >= 0)
              KelasAdmin(
                id: r['id'] as String,
                dibuatOleh: r['dibuat_oleh'] as String?,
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
                guru: per[r['id']] ?? {},
              ),
        ]..sort((a, b) {
          final j = a.jenjang.compareTo(b.jenjang);
          if (j != 0) return j;
          final t = a.tingkat.compareTo(b.tingkat);
          return t != 0 ? t : a.nama.compareTo(b.nama);
        }),
    guru: [
      for (final g in guru) (id: g['id'] as String, nama: g['nama'] as String),
    ],
  );
}

/// Menambah atau mengubah data kelas. Mengembalikan id kelasnya.
Future<String> simpanDataKelas(SupabaseClient client, KelasAdmin k) async {
  if (k.id.isEmpty) {
    // Lewat fungsi server: kelas dan pengampunya dibuat sekaligus, jadi guru
    // tidak pernah punya kelas yang tak bisa ia buka.
    final b = k.barisServer;
    final id = await client
        .rpc(
          'buat_kelas',
          params: {
            'p_nama': b['nama'],
            'p_jenjang': b['jenjang'],
            'p_tingkat': b['tingkat'],
            'p_mapel': b['mapel'],
            'p_materi': b['materi'],
            'p_hari': b['hari'],
            'p_jam': b['jam_mulai'],
          },
        )
        .timeout(const Duration(seconds: 15));
    return id as String;
  }
  // select(): penolakan diam-diam oleh RLS (nol baris) ikut terdeteksi.
  final r = await client
      .from('kelas')
      .update(k.barisServer)
      .eq('id', k.id)
      .select('id')
      .timeout(const Duration(seconds: 15));
  if (r.isEmpty) throw StateError('Kelas tidak berubah');
  return k.id;
}

/// Menyamakan penugasan guru. Yang dicabut hanya diberi tanda hapus, jadi
/// menugaskan lagi nanti cukup mengosongkan tandanya.
Future<void> simpanPenugasan(
  SupabaseClient client,
  String kelasId,
  Set<String> baru,
  Set<String> lama,
) async {
  final tambah = baru.difference(lama);
  final cabut = lama.difference(baru);
  if (tambah.isNotEmpty) {
    await client
        .from('kelas_guru')
        .upsert([
          for (final g in tambah)
            {'kelas_id': kelasId, 'guru_id': g, 'deleted_at': null},
        ], onConflict: 'kelas_id,guru_id')
        .timeout(const Duration(seconds: 15));
  }
  if (cabut.isNotEmpty) {
    await client
        .from('kelas_guru')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('kelas_id', kelasId)
        .inFilter('guru_id', cabut.toList())
        .timeout(const Duration(seconds: 15));
  }
}

/// Mengarsipkan kelas. Datanya tetap ada di server.
Future<void> arsipkanKelas(SupabaseClient client, String id) async {
  final r = await client
      .from('kelas')
      .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
      .eq('id', id)
      .select('id')
      .timeout(const Duration(seconds: 15));
  if (r.isEmpty) throw StateError('Kelas tidak berubah');
}

String galatKelas(Object e) {
  debugPrint('$e');
  if (e is PostgrestException) {
    if (e.code == '23505') return 'Nama kelas sudah dipakai.';
    if (e.code == '42501') return 'Anda tidak punya izin untuk kelas ini.';
  }
  return 'Belum tersimpan. Periksa internet lalu coba lagi.';
}

String ringkasHari(List<int> hari) => hari.isEmpty
    ? 'Belum ada jadwal'
    : ([...hari]..sort()).map((h) => namaHari[h - 1]).join(', ');

/// Daftar kelas, tambah, ubah, dan arsipkan. Admin melihat semua kelas dan
/// menugaskan guru; guru hanya kelasnya sendiri.
class KelolaKelas extends StatefulWidget {
  const KelolaKelas({super.key});

  @override
  State<KelolaKelas> createState() => _KelolaKelasState();
}

class _KelolaKelasState extends State<KelolaKelas> {
  late Future<({List<KelasAdmin> kelas, List<GuruAkun> guru})> _data =
      muatKelasAdmin(Supabase.instance.client);

  void _muatUlang() => setState(() {
    _data = muatKelasAdmin(Supabase.instance.client);
  });

  Future<void> _form(KelasAdmin? k, List<GuruAkun> guru) async {
    final berubah = await buka<bool>(context, FormKelas(k, guru));
    if (berubah == true) _muatUlang();
  }

  Widget _pesan(String teks) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            teks,
            textAlign: TextAlign.center,
            style: const TextStyle(color: C.muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: _muatUlang, child: const Text('Muat ulang')),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: barJudul(
      context,
      'Kelola kelas',
      aksi: [
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: _muatUlang,
          icon: const Icon(LucideIcons.refreshCw, size: 20, color: C.primary),
        ),
      ],
    ),
    body: FutureBuilder(
      future: _data,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          debugPrint('${snap.error}');
          return _pesan('Daftar kelas tidak bisa dimuat. Periksa internet.');
        }
        final (:kelas, :guru) = snap.data!;
        final nama = {for (final g in guru) g.id: g.nama};
        return Column(
          children: [
            Expanded(
              child: kelas.isEmpty
                  ? _pesan('Belum ada kelas. Ketuk Tambah kelas untuk memulai.')
                  : ListView(
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      children: [
                        Grup(
                          children: [
                            for (final k in kelas)
                              Sel(
                                judul: k.nama,
                                keterangan:
                                    '${namaJenjang[k.jenjang]} · ${k.mapel} · '
                                    '${ringkasHari(k.hari)}',
                                nilai: !adalahAdmin.value
                                    ? null
                                    : k.guru.isEmpty
                                    ? 'Tanpa guru'
                                    : k.guru
                                              .map((g) => nama[g] ?? 'Guru')
                                              .take(2)
                                              .join(', ') +
                                          (k.guru.length > 2
                                              ? ' +${k.guru.length - 2}'
                                              : ''),
                                onTap: () => _form(k, guru),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: TombolAksi(
                    label: 'Tambah kelas',
                    icon: LucideIcons.plus,
                    onPressed: () => _form(null, guru),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// Form kelas. [kelas] null = kelas baru. Menutup dengan true kalau ada yang
/// tersimpan di server.
class FormKelas extends StatefulWidget {
  const FormKelas(this.kelas, this.guru, {super.key});
  final KelasAdmin? kelas;
  final List<GuruAkun> guru;

  @override
  State<FormKelas> createState() => _FormKelasState();
}

class _FormKelasState extends State<FormKelas> {
  final _form = GlobalKey<FormState>();
  late final KelasAdmin _k = widget.kelas == null
      ? KelasAdmin()
      : KelasAdmin(
          id: widget.kelas!.id,
          dibuatOleh: widget.kelas!.dibuatOleh,
          nama: widget.kelas!.nama,
          jenjang: widget.kelas!.jenjang,
          tingkat: widget.kelas!.tingkat,
          mapel: widget.kelas!.mapel,
          materi: widget.kelas!.materi,
          hari: [...widget.kelas!.hari],
          jam: widget.kelas!.jam,
          guru: {...widget.kelas!.guru},
        );

  /// Penugasan yang sudah ada di server. Kelas baru mulai kosong.
  late Set<String> _guruLama = {...?widget.kelas?.guru};
  bool _tersimpan = false;

  (int, int) get _rentang => rentangTingkat[_k.jenjang];

  void _pilihJenjang(int j) => setState(() {
    _k.jenjang = j;
    final (a, b) = rentangTingkat[j];
    _k.tingkat = j == 4 ? 0 : _k.tingkat.clamp(a, b);
  });

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    if (_k.hari.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Pilih hari mengajar.')));
      return;
    }
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final client = Supabase.instance.client;
      // Id disimpan segera: kalau penugasan gagal, simpan ulang mengubah kelas
      // yang sama, bukan membuat yang kedua.
      _k.id = await simpanDataKelas(client, _k);
      _tersimpan = true;
      // Penugasan guru lain hanya urusan admin. Guru yang membuat kelas sudah
      // otomatis menjadi pengampunya oleh fungsi server.
      if (adalahAdmin.value) {
        await simpanPenugasan(client, _k.id, _k.guru, _guruLama);
        _guruLama = {..._k.guru};
      }
    } catch (e) {
      pesan.showSnackBar(SnackBar(content: Text(galatKelas(e))));
      return;
    }
    HapticFeedback.mediumImpact();
    pesan.showSnackBar(SnackBar(content: Text('${_k.nama.trim()} tersimpan.')));
    if (mounted) navigator.pop(true);
  }

  Future<void> _arsipkan() async {
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Arsipkan ${_k.nama}?',
          style: const TextStyle(fontSize: 16),
        ),
        content: const Text(
          'Kelas hilang dari semua guru. Datanya tetap tersimpan di server.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Arsipkan', style: TextStyle(color: C.alpha)),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await arsipkanKelas(Supabase.instance.client, _k.id);
    } catch (e) {
      pesan.showSnackBar(SnackBar(content: Text(galatKelas(e))));
      return;
    }
    pesan.showSnackBar(SnackBar(content: Text('${_k.nama} diarsipkan.')));
    if (mounted) navigator.pop(true);
  }

  Future<void> _pilihGuru() async {
    final dipilih = {..._k.guru};
    final hasil = await showModalBottomSheet<Set<String>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: C.surface,
      builder: (context) => StatefulBuilder(
        builder: (context, setLembar) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Guru pengampu',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: widget.guru.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Belum ada guru aktif. Setujui akun guru di '
                            'Persetujuan akun.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: C.muted, fontSize: 12),
                          ),
                        )
                      : Material(
                          color: C.card,
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              for (final g in widget.guru)
                                CheckboxListTile(
                                  dense: true,
                                  value: dipilih.contains(g.id),
                                  title: Text(
                                    g.nama,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  onChanged: (v) => setLembar(() {
                                    v == true
                                        ? dipilih.add(g.id)
                                        : dipilih.remove(g.id);
                                  }),
                                ),
                            ],
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: TombolAksi(
                      label: 'Selesai',
                      onPressed: () => Navigator.pop(context, dipilih),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (hasil != null) setState(() => _k.guru = hasil);
  }

  Future<void> _pilihJam() async {
    final bagian = _k.jam.split('.');
    final awal = TimeOfDay(
      hour: int.tryParse(bagian.first) ?? 15,
      minute: bagian.length > 1 ? int.tryParse(bagian[1]) ?? 0 : 0,
    );
    final t = await showTimePicker(context: context, initialTime: awal);
    if (t == null) return;
    setState(
      () => _k.jam =
          '${t.hour.toString().padLeft(2, '0')}.'
          '${t.minute.toString().padLeft(2, '0')}',
    );
  }

  Widget _baris(String label, Widget isi) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [LabelKolom(label), isi],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final nama = {for (final g in widget.guru) g.id: g.nama};
    final dipilih = [for (final g in _k.guru) nama[g] ?? 'Guru'];
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _tersimpan);
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: C.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: IconButton(
            tooltip: 'Kembali',
            onPressed: () => Navigator.pop(context, _tersimpan),
            icon: const Icon(
              LucideIcons.chevronLeft,
              size: 26,
              color: C.primary,
            ),
          ),
          title: Text(
            widget.kelas == null ? 'Kelas baru' : 'Ubah kelas',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        body: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _baris(
                  'Nama kelas',
                  TextFormField(
                    initialValue: _k.nama,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onChanged: (v) => _k.nama = v,
                    validator: periksaNamaKelas,
                    decoration: const InputDecoration(
                      fillColor: C.card,
                      hintText: 'Mis. Kelas 5 Sore',
                    ),
                  ),
                ),
                _baris(
                  'Jenjang',
                  Segmen<int>(
                    nilai: _k.jenjang,
                    pilihan: const {
                      0: 'SD 1-3',
                      1: 'SD 4-6',
                      2: 'SMP',
                      3: 'SMA',
                      4: 'Private',
                    },
                    onUbah: _pilihJenjang,
                  ),
                ),
                if (_k.jenjang != 4)
                  _baris(
                    'Tingkat sekolah',
                    Segmen<int>(
                      nilai: _k.tingkat,
                      pilihan: {
                        for (var t = _rentang.$1; t <= _rentang.$2; t++)
                          t: 'Kelas $t',
                      },
                      onUbah: (v) => setState(() => _k.tingkat = v),
                    ),
                  ),
                _baris(
                  'Mata pelajaran',
                  Grup(
                    children: [
                      Sel(
                        judul: _k.mapel,
                        onTap: () async {
                          final m = await pilihDariDaftar(
                            context,
                            'Mata pelajaran',
                            daftarMapel,
                            (m) => m,
                            _k.mapel,
                          );
                          if (m != null) setState(() => _k.mapel = m);
                        },
                      ),
                    ],
                  ),
                ),
                _baris(
                  'Hari mengajar',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var h = 1; h <= 7; h++)
                        FilterChip(
                          label: Text(namaHari[h - 1]),
                          selected: _k.hari.contains(h),
                          showCheckmark: false,
                          selectedColor: C.tint,
                          backgroundColor: C.card,
                          shape: const StadiumBorder(
                            side: BorderSide(color: C.line),
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _k.hari.contains(h) ? C.primaryDeep : C.ink,
                          ),
                          onSelected: (v) => setState(() {
                            v ? _k.hari.add(h) : _k.hari.remove(h);
                          }),
                        ),
                    ],
                  ),
                ),
                _baris(
                  'Jam mulai',
                  Grup(
                    children: [Sel(judul: _k.jam, onTap: _pilihJam)],
                  ),
                ),
                _baris(
                  'Topik awal, boleh dikosongkan',
                  TextFormField(
                    initialValue: _k.materi,
                    maxLength: 60,
                    onChanged: (v) => _k.materi = v,
                    decoration: const InputDecoration(fillColor: C.card),
                  ),
                ),
                if (adalahAdmin.value)
                  _baris(
                    'Guru pengampu',
                    Grup(
                      children: [
                        Sel(
                          judul: dipilih.isEmpty
                              ? 'Belum ada guru'
                              : dipilih.join(', '),
                          keterangan: dipilih.isEmpty
                              ? 'Guru hanya melihat kelas yang ditugaskan.'
                              : null,
                          onTap: _pilihGuru,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                TombolAksi(label: 'Simpan', onPressed: _simpan),
                if (widget.kelas != null && bolehArsipkan(widget.kelas!)) ...[
                  const SizedBox(height: 8),
                  TombolAksi(
                    label: 'Arsipkan kelas',
                    icon: LucideIcons.archive,
                    jenis: JenisTombol.teks,
                    style: TextButton.styleFrom(foregroundColor: C.alpha),
                    onPressed: _arsipkan,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
