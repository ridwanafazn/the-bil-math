import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data.dart';
import '../db.dart';
import '../theme.dart';
import '../ui.dart';
import 'input.dart';

const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Riwayat pertemuan yang tersimpan dan jadwal ke depan, per tanggal.
class Kalender extends StatefulWidget {
  const Kalender({super.key});

  @override
  State<Kalender> createState() => _KalenderState();
}

class _KalenderState extends State<Kalender> {
  DateTime _pilih = DateTime.parse(tanggalIsian);
  late DateTime _tampil = DateTime(_pilih.year, _pilih.month);
  List<Pertemuan> _riwayat = const [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  /// Dibaca ulang tiap kali tab ini digambar ulang oleh induknya.
  @override
  void didUpdateWidget(Kalender lama) {
    super.didUpdateWidget(lama);
    _muat();
  }

  Future<void> _muat() async {
    try {
      final r = await db.riwayat();
      if (mounted) setState(() => _riwayat = r);
    } catch (e) {
      debugPrint('$e');
    }
  }

  void _geser(int n) {
    HapticFeedback.selectionClick();
    setState(() => _tampil = DateTime(_tampil.year, _tampil.month + n));
  }

  @override
  Widget build(BuildContext context) {
    final hariIni = DateTime.parse(tanggalIsian);
    final isiPada = {for (final p in _riwayat) p.tanggal};
    final awal = _tampil.weekday - 1; // kotak kosong sebelum tanggal 1
    final jumlah = DateTime(_tampil.year, _tampil.month + 1, 0).day;
    return ListView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 12,
      ),
      children: [
        const JudulBesar('Kalender'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Material(
            color: C.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: C.line),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Bulan sebelumnya',
                        onPressed: () => _geser(-1),
                        icon: const Icon(LucideIcons.chevronLeft),
                      ),
                      Expanded(
                        child: Text(
                          '${_bulan[_tampil.month - 1]} ${_tampil.year}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bulan berikutnya',
                        onPressed: () => _geser(1),
                        icon: const Icon(LucideIcons.chevronRight),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      for (final h in const [
                        'Sen',
                        'Sel',
                        'Rab',
                        'Kam',
                        'Jum',
                        'Sab',
                        'Min',
                      ])
                        Expanded(
                          child: Text(
                            h,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              color: C.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  for (var m = 0; m < awal + jumlah; m += 7)
                    Row(
                      children: [
                        for (var i = m; i < m + 7; i++)
                          Expanded(
                            child: i < awal || i >= awal + jumlah
                                ? const SizedBox(height: 42)
                                : _hari(
                                    DateTime(
                                      _tampil.year,
                                      _tampil.month,
                                      i - awal + 1,
                                    ),
                                    hariIni,
                                    isiPada,
                                  ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
        JudulSeksi(tanggalPanjang(_pilih)),
        ..._daftar(hariIni),
      ],
    );
  }

  /// Titik biru: ada catatan. Titik abu: ada jadwal yang belum tiba.
  Widget _hari(DateTime t, DateTime hariIni, Set<String> isiPada) {
    final dipilih = t == _pilih;
    final ada = isiPada.contains(kunciTanggal(t));
    final jadwal = !t.isBefore(hariIni) && jadwalPada(t).isNotEmpty;
    return Semantics(
      button: true,
      selected: dipilih,
      label: tanggalPanjang(t),
      excludeSemantics: true,
      onTap: () => setState(() => _pilih = t),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _pilih = t);
        },
        child: SizedBox(
          height: 42,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dipilih ? C.primary : null,
                  border: t == hariIni && !dipilih
                      ? Border.all(color: C.primary)
                      : null,
                ),
                child: Text(
                  '${t.day}',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: dipilih ? Colors.white : C.ink,
                    fontFeatures: tabular,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ada
                      ? C.primary
                      : jadwal
                      ? C.border
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _daftar(DateTime hariIni) {
    final tanggal = kunciTanggal(_pilih);
    final nanti = _pilih.isAfter(hariIni);
    final catatan = {
      for (final p in _riwayat)
        if (p.tanggal == tanggal) p.kelasId: p,
    };
    // Jadwal hari itu, ditambah kelas di luar jadwal yang sempat dicatat.
    final kelas = {
      if (!_pilih.isBefore(hariIni)) ...jadwalPada(_pilih),
      for (final k in semuaKelas)
        if (catatan.containsKey(k.id)) k,
    };
    if (kelas.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            nanti ? 'Tidak ada jadwal.' : 'Tidak ada catatan.',
            style: const TextStyle(color: C.muted, fontSize: 12),
          ),
        ),
      ];
    }
    return [
      Grup(
        children: [
          for (final k in kelas)
            Sel(
              judul: k.nama,
              keterangan: k.jam.isEmpty ? k.mapel : '${k.jam} · ${k.mapel}',
              nilai: switch (catatan[k.id]) {
                final p? => '${p.hadir} dari ${p.jumlah} hadir',
                null => nanti ? 'Terjadwal' : 'Belum diisi',
              },
              // Pertemuan yang belum tiba belum bisa diisi.
              onTap: nanti
                  ? null
                  : () async {
                      await buka<void>(
                        context,
                        InputHarian(k, tanggalAwal: tanggal),
                      );
                      await _muat();
                    },
            ),
        ],
      ),
    ];
  }
}
