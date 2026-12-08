import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data.dart';
import '../db.dart';
import '../theme.dart';
import '../ui.dart';

Color _warna(Hadir h) => switch (h) {
  Hadir.h => C.hadir,
  Hadir.i => C.izin,
  Hadir.s => C.sakit,
  Hadir.a => C.alpha,
};

class InputHarian extends StatefulWidget {
  const InputHarian(this.kelas, {super.key, this.tanggalAwal});
  final Kelas kelas;

  /// Diisi saat dibuka dari kalender (yyyy-MM-dd).
  final String? tanggalAwal;

  @override
  State<InputHarian> createState() => _InputHarianState();
}

class _InputHarianState extends State<InputHarian> {
  /// Isian tanggal yang sedang dibuka. Untuk tanggal lain dipakai salinan,
  /// supaya status "Hari ini" di beranda tidak ikut berubah.
  late Kelas kelas = widget.kelas;
  String tanggal = tanggalIsian;
  final _scroll = ScrollController();
  int aktif = 0;
  // true = ketikan berikutnya mengganti nilai lama, bukan menyambung.
  bool _baru = true;
  double _tinggiBaris = 48;

  List<Baris> get siswa => kelas.siswa;
  Baris get s => siswa[aktif];

  void _pilih(int i) {
    setState(() {
      aktif = i.clamp(0, siswa.length - 1);
      _baru = true;
    });
    if (!_scroll.hasClients) return;
    // Baris aktif diletakkan sebagai baris kedua supaya yang sebelumnya terlihat.
    final target = ((aktif - 1) * _tinggiBaris).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    final d = motion(context, 220);
    d == Duration.zero
        ? _scroll.jumpTo(target)
        : _scroll.animateTo(target, duration: d, curve: ease);
  }

  /// Setiap perubahan langsung dicatat sebagai draf, jadi tidak hilang kalau
  /// aplikasi tertutup sebelum "Simpan semua".
  void _catatDraf() {
    kelas.berubah = true;
    db.simpanDraf(kelas, tanggal).catchError((Object e) => debugPrint('$e'));
  }

  void _digit(String d) {
    HapticFeedback.selectionClick();
    final (nilai, selesai) = ketikNilai(_baru ? '' : s.skor, d);
    setState(() {
      s.hadir = Hadir.h;
      s.skor = nilai;
      _baru = false;
    });
    _catatDraf();
    if (selesai) _pilih(aktif + 1);
  }

  void _hapus() {
    if (s.skor.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      s.skor = s.skor.substring(0, s.skor.length - 1);
      _baru = false;
    });
    _catatDraf();
  }

  void _hadir(Hadir h) {
    HapticFeedback.selectionClick();
    setState(() {
      s.hadir = h;
      if (h != Hadir.h) s.skor = '';
    });
    _catatDraf();
    if (h != Hadir.h) _pilih(aktif + 1);
  }

  Future<void> _catatan() async {
    final baris = s;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: C.surface,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: baris.catatan,
              onChanged: (v) {
                baris.catatan = v.trim();
                _catatDraf();
              },
              autofocus: true,
              maxLength: 200,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Catatan untuk ${baris.nama}',
                fillColor: C.card,
                // Kolom tiga baris: sudut biasa, bukan pil.
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: C.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: C.primary, width: 2),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: TombolAksi(
                label: 'Selesai',
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  bool _menyimpan = false;

  Future<void> _simpan() async {
    final k = kelas;
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _menyimpan = true);
    try {
      await db.simpan(k, tanggal);
    } catch (e) {
      debugPrint('$e');
      pesan.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan di HP. Coba lagi.')),
      );
      if (mounted) setState(() => _menyimpan = false);
      return;
    }
    k.tersimpan = true;
    k.berubah = false;
    HapticFeedback.mediumImpact();
    if (mounted) setState(() => _menyimpan = false);
    pesan.showSnackBar(
      SnackBar(
        content: Text(
          tanggal == tanggalIsian
              ? '${k.nama} tersimpan di HP.'
              : '${k.nama}, ${tanggalPendek(tanggal)} tersimpan di HP.',
        ),
      ),
    );
    if (mounted) navigator.pop();
  }

  Future<void> _gantiTanggal() async {
    final kini = DateTime.parse(tanggalIsian);
    final t = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(tanggal),
      firstDate: DateTime(kini.year - 1),
      lastDate: kini,
    );
    if (t == null) return;
    await _bukaTanggal(kunciTanggal(t));
  }

  Future<void> _bukaTanggal(String baru) async {
    try {
      final lain = baru == tanggalIsian
          ? widget.kelas
          : (await db.muat(baru)).firstWhere((k) => k.id == widget.kelas.id);
      if (!mounted) return;
      setState(() {
        kelas = lain;
        tanggal = baru;
      });
      _pilih(0);
    } catch (e) {
      debugPrint('$e');
    }
  }

  Map<String, String> get _sesi => {
    'mapel': kelas.mapel,
    'materi': kelas.materi,
    for (final e in (arsip[kunciSesi(kelas, tanggal)] ?? const {}).entries)
      e.key: '${e.value}',
  };

  Future<void> _simpanSesi(String kunci, String nilai) async {
    setState(() => arsip[kunciSesi(kelas, tanggal)] = {..._sesi, kunci: nilai});
    try {
      await simpanArsip(kunciSesi(kelas, tanggal), {..._sesi});
    } catch (e) {
      debugPrint('$e');
    }
  }

  Future<void> _gantiMapel() async {
    final m = await pilihDariDaftar(
      context,
      'Mata pelajaran',
      daftarMapel,
      (m) => m,
      _sesi['mapel'],
    );
    if (m != null) await _simpanSesi('mapel', m);
  }

  Future<void> _gantiMateri() async {
    var isi = _sesi['materi']!;
    final baru = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Topik materi', style: TextStyle(fontSize: 16)),
        content: TextFormField(
          initialValue: isi,
          autofocus: true,
          maxLength: 60,
          onChanged: (v) => isi = v,
          onFieldSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, isi),
            child: const Text('Pakai'),
          ),
        ],
      ),
    );
    if (baru != null && baru.trim().isNotEmpty) {
      await _simpanSesi('materi', baru.trim());
    }
  }

  /// Tanggal, mata pelajaran, dan materi pertemuan.
  Widget _pertemuan() {
    Widget kepingan(IconData ikon, String teks, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(ikon, size: 14, color: C.primary),
        label: Text(teks),
        labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        backgroundColor: C.card,
        side: const BorderSide(color: C.line),
        shape: const StadiumBorder(),
        onPressed: onTap,
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
      child: Row(
        children: [
          kepingan(
            LucideIcons.calendar,
            tanggal == tanggalIsian ? 'Hari ini' : tanggalPendek(tanggal),
            _gantiTanggal,
          ),
          kepingan(LucideIcons.bookOpen, _sesi['mapel']!, _gantiMapel),
          kepingan(
            LucideIcons.penLine,
            _sesi['materi']!.isEmpty ? 'Isi topik' : _sesi['materi']!,
            _gantiMateri,
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    final awal = widget.tanggalAwal;
    if (awal != null && awal != tanggalIsian) {
      tanggal = awal;
      _bukaTanggal(awal);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = kelas;
    if (k.siswa.isEmpty) {
      return Scaffold(
        appBar: barJudul(context, k.nama, keterangan: '0 siswa'),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Kelas ini belum punya siswa. Tambah siswa dulu dari Data siswa.',
              textAlign: TextAlign.center,
              style: TextStyle(color: C.muted, fontSize: 12, height: 1.5),
            ),
          ),
        ),
      );
    }
    _tinggiBaris = 48 * MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      appBar: barJudul(context, k.nama, keterangan: '${k.siswa.length} siswa'),
      body: Column(
        children: [
          _pertemuan(),
          Expanded(
            child: Material(
              color: C.card,
              child: ListView.builder(
                controller: _scroll,
                itemExtent: _tinggiBaris,
                itemCount: siswa.length,
                itemBuilder: (context, i) => _BarisSiswa(
                  nomor: i + 1,
                  b: siswa[i],
                  aktif: i == aktif,
                  onTap: () => _pilih(i),
                ),
              ),
            ),
          ),
          _panel(),
        ],
      ),
    );
  }

  /// Panel tetap di bawah: kehadiran, angka, ringkasan, simpan.
  Widget _panel() {
    int n(Hadir h) => siswa.where((b) => b.hadir == h).length;
    final bernilai = siswa.where((b) => b.skor.isNotEmpty).length;
    return Material(
      color: C.surface,
      elevation: 8,
      shadowColor: C.ink.withValues(alpha: .35),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CupertinoSlidingSegmentedControl<Hadir>(
                      groupValue: s.hadir,
                      backgroundColor: C.fill,
                      thumbColor: _warna(s.hadir),
                      onValueChanged: (h) => _hadir(h!),
                      children: {
                        for (final h in Hadir.values)
                          h: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              h.label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: s.hadir == h ? Colors.white : C.ink,
                              ),
                            ),
                          ),
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: 'Catatan untuk ${s.nama}',
                    onPressed: _catatan,
                    icon: Icon(
                      LucideIcons.stickyNote,
                      color: s.catatan.isEmpty ? C.muted : C.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final baris in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
                ['hapus', '0', 'lanjut'],
              ])
                Row(
                  children: [
                    for (final key in baris)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: switch (key) {
                            'hapus' => _Tombol(
                              icon: LucideIcons.delete,
                              semantik: 'Hapus angka',
                              onTap: _hapus,
                            ),
                            'lanjut' => _Tombol(
                              icon: LucideIcons.arrowDown,
                              semantik: 'Siswa berikutnya',
                              warna: C.tint,
                              onTap: () => _pilih(aktif + 1),
                            ),
                            _ => _Tombol(label: key, onTap: () => _digit(key)),
                          },
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${n(Hadir.h)} hadir · ${n(Hadir.i)} izin · ${n(Hadir.s)} sakit · ${n(Hadir.a)} alpha\n'
                      '$bernilai dari ${siswa.length} sudah dinilai',
                      style: const TextStyle(
                        fontSize: 11,
                        color: C.muted,
                        height: 1.5,
                        fontFeatures: tabular,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TombolAksi(
                    label: 'Simpan semua',
                    sibuk: _menyimpan,
                    onPressed: _simpan,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarisSiswa extends StatelessWidget {
  const _BarisSiswa({
    required this.nomor,
    required this.b,
    required this.aktif,
    required this.onTap,
  });
  final int nomor;
  final Baris b;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: aktif,
      button: true,
      label:
          '${b.nama}, ${b.hadir.label}, nilai ${b.skor.isEmpty ? 'kosong' : b.skor}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: motion(context, 180),
          curve: ease,
          color: aktif ? C.tint : C.card,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '$nomor',
                  style: const TextStyle(
                    color: C.muted,
                    fontSize: 11,
                    fontFeatures: tabular,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  b.nama,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: aktif ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (b.catatan.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(
                    LucideIcons.stickyNote,
                    size: 16,
                    color: C.primary,
                  ),
                ),
              if (b.hadir != Hadir.h)
                Container(
                  width: 60,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _warna(b.hadir),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    b.hadir.label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Container(
                  width: 60,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: aktif ? C.card : C.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: aktif ? C.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    b.skor.isEmpty ? '–' : b.skor,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: b.skor.isEmpty ? C.muted : C.ink,
                      fontFeatures: tabular,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tombol extends StatelessWidget {
  const _Tombol({
    this.label,
    this.icon,
    this.semantik,
    this.warna = C.card,
    required this.onTap,
  });
  final String? label;
  final IconData? icon;
  final String? semantik;
  final Color warna;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semantik,
    button: true,
    child: Tekan(
      child: Material(
        color: warna,
        borderRadius: BorderRadius.circular(12),
        elevation: 1,
        shadowColor: C.ink.withValues(alpha: .3),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(
              child: icon != null
                  ? Icon(icon, color: C.ink)
                  : Text(
                      label!,
                      style: const TextStyle(
                        fontSize: 20,
                        color: C.ink,
                        fontFeatures: tabular,
                      ),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}
