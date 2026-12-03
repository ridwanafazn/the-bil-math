import 'package:flutter/material.dart';

import '../data.dart';
import '../db.dart';
import '../theme.dart';
import '../ui.dart';
import 'layar_auth.dart' show LabelKolom;

/// Kop surat yang tercetak di semua laporan PDF.
class KopSurat extends StatefulWidget {
  const KopSurat({super.key});

  @override
  State<KopSurat> createState() => _KopSuratState();
}

class _KopSuratState extends State<KopSurat> {
  final _isi = pengaturan();

  Future<void> _simpan() async {
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await simpanArsip('pengaturan', {..._isi});
    } catch (e) {
      debugPrint('$e');
      pesan.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan di HP. Coba lagi.')),
      );
      return;
    }
    pesan.showSnackBar(const SnackBar(content: Text('Kop surat tersimpan.')));
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: barJudul(context, 'Kop surat laporan'),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final (kunci, label) in const [
          ('lembaga', 'Nama bimbel'),
          ('alamat', 'Alamat'),
          ('kontak', 'Nomor kontak'),
          ('pimpinan', 'Nama pimpinan (untuk tanda tangan)'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabelKolom(label),
                TextFormField(
                  initialValue: _isi[kunci],
                  maxLength: 60,
                  onChanged: (v) => _isi[kunci] = v.trim(),
                  decoration: const InputDecoration(
                    fillColor: C.card,
                    counterText: '',
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        TombolAksi(label: 'Simpan', onPressed: _simpan),
      ],
    ),
  );
}
