import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data.dart';
import '../db.dart';
import '../theme.dart';
import '../ui.dart';
import 'layar_auth.dart' show LabelKolom;

/// Evaluasi berkala satu siswa, bahan laporan perkembangan untuk orang tua.
class FormEvaluasi extends StatefulWidget {
  const FormEvaluasi(this.siswa, {super.key});
  final Baris siswa;

  @override
  State<FormEvaluasi> createState() => _FormEvaluasiState();
}

class _FormEvaluasiState extends State<FormEvaluasi> {
  String _periode = periodeContoh;
  late Map<String, String> _isi;
  final _uraian = {
    for (final (kunci, _, _) in uraianEvaluasi) kunci: TextEditingController(),
  };

  @override
  void initState() {
    super.initState();
    _muat();
  }

  void _muat() {
    _isi = evaluasi(widget.siswa, _periode);
    for (final e in _uraian.entries) {
      e.value.text = _isi[e.key]!;
    }
  }

  @override
  void dispose() {
    for (final c in _uraian.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _tambahKalimat(TextEditingController c, String kalimat) {
    HapticFeedback.selectionClick();
    if (c.text.contains(kalimat)) return;
    c.text = c.text.trim().isEmpty ? kalimat : '${c.text.trim()} $kalimat';
  }

  Future<void> _simpan() async {
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    for (final e in _uraian.entries) {
      _isi[e.key] = e.value.text.trim();
    }
    try {
      await simpanArsip(kunciEvaluasi(widget.siswa, _periode), {..._isi});
    } catch (e) {
      debugPrint('$e');
      pesan.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan di HP. Coba lagi.')),
      );
      return;
    }
    HapticFeedback.mediumImpact();
    pesan.showSnackBar(
      SnackBar(content: Text('Evaluasi ${widget.siswa.nama} tersimpan di HP.')),
    );
    if (mounted) navigator.pop();
  }

  Widget _skala(String kunci, String judul) {
    final nilai = int.parse(_isi[kunci]!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Semantics(
                      button: true,
                      selected: i == nilai,
                      label: '$judul: $i dari 5',
                      child: Tekan(
                        child: Material(
                          color: i <= nilai ? C.primary : C.fill,
                          borderRadius: BorderRadius.circular(99),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _isi[kunci] = '$i');
                            },
                            child: SizedBox(
                              height: 36,
                              child: Center(
                                child: Text(
                                  '$i',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: i <= nilai ? Colors.white : C.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: barJudul(
      context,
      'Evaluasi',
      keterangan: '${widget.siswa.nama} · ${kelasDari(widget.siswa).nama}',
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Segmen<String>(
              nilai: _periode,
              pilihan: {
                for (final p in periodeEvaluasi)
                  p: p.replaceFirst('Semester ', ''),
              },
              onUbah: (v) => setState(() {
                _periode = v;
                _muat();
              }),
            ),
          ),
          const JudulSeksi('Sikap belajar'),
          Grup(
            children: [
              for (final (kunci, judul) in aspekSikap) _skala(kunci, judul),
            ],
          ),
          for (final (kunci, judul, kalimat) in uraianEvaluasi)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LabelKolom(judul),
                  TextField(
                    controller: _uraian[kunci],
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 220,
                    style: const TextStyle(fontSize: 13),
                    decoration: kolomKotak(),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final k in kalimat)
                        ActionChip(
                          label: Text(k),
                          labelStyle: const TextStyle(
                            fontSize: 11,
                            color: C.primaryDeep,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: C.tint,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          onPressed: () => _tambahKalimat(_uraian[kunci]!, k),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: TombolAksi(
              label: 'Simpan evaluasi',
              icon: LucideIcons.check,
              onPressed: _simpan,
            ),
          ),
        ],
      ),
    ),
  );
}
