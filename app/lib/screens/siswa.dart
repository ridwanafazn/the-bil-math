import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data.dart';
import '../db.dart';
import '../theme.dart';
import '../ui.dart';
import 'evaluasi.dart';
import 'layar_auth.dart' show LabelKolom;

/// Biodata siswa (buku induk). [siswa] null = siswa baru.
class FormSiswa extends StatefulWidget {
  const FormSiswa(this.kelas, this.siswa, {super.key});
  final Kelas kelas;
  final Baris? siswa;

  @override
  State<FormSiswa> createState() => _FormSiswaState();
}

class _FormSiswaState extends State<FormSiswa> {
  final _form = GlobalKey<FormState>();
  late final Map<String, String> _isi = widget.siswa == null
      ? {
          'nis': '',
          'jk': 'L',
          'tempatLahir': '',
          'tglLahir': '',
          'sekolah': '',
          'kelasFormal': '',
          'ortu': '',
          'wa': '',
          'tglMasuk': kunciTanggal(DateTime.now()),
          'status': 'Aktif',
        }
      : biodata(widget.siswa!);
  late String _nama = widget.siswa?.nama ?? '';

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      var s = widget.siswa;
      final nama = _nama.trim();
      if (s == null) {
        s = await db.tambahSiswa(widget.kelas, nama);
        if (_isi['nis']!.isEmpty) _isi['nis'] = biodata(s)['nis']!;
      } else if (s.nama != nama) {
        await db.ubahNamaSiswa(s, nama);
      }
      await simpanArsip(kunciBio(s), {..._isi});
      HapticFeedback.mediumImpact();
      pesan.showSnackBar(
        SnackBar(content: Text('Data $nama tersimpan di HP.')),
      );
      if (mounted) navigator.pop();
    } catch (e) {
      debugPrint('$e');
      pesan.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan di HP. Coba lagi.')),
      );
    }
  }

  Future<void> _hapus(Baris s) async {
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // Layar input dan cetak butuh minimal satu siswa di tiap kelas.
    if (widget.kelas.siswa.length == 1) {
      pesan.showSnackBar(
        const SnackBar(
          content: Text('Siswa terakhir di kelas tidak bisa dihapus.'),
        ),
      );
      return;
    }
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus ${s.nama}?', style: const TextStyle(fontSize: 16)),
        content: Text('Siswa ini hilang dari ${widget.kelas.nama}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: C.alpha)),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await db.hapusSiswa(widget.kelas, s);
    } catch (e) {
      debugPrint('$e');
      pesan.showSnackBar(
        const SnackBar(content: Text('Gagal menghapus. Coba lagi.')),
      );
      return;
    }
    pesan.showSnackBar(SnackBar(content: Text('${s.nama} dihapus.')));
    if (mounted) navigator.pop();
  }

  Widget _kolom(
    String label,
    String kunci, {
    TextInputType? papan,
    String? petunjuk,
    FormFieldValidator<String>? periksa,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelKolom(label),
        TextFormField(
          initialValue: _isi[kunci],
          keyboardType: papan,
          textInputAction: TextInputAction.next,
          onChanged: (v) => _isi[kunci] = v.trim(),
          validator: periksa,
          decoration: InputDecoration(fillColor: C.card, hintText: petunjuk),
        ),
      ],
    ),
  );

  Widget _tanggal(String label, String kunci) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelKolom(label),
        TextFormField(
          key: ValueKey('$kunci${_isi[kunci]}'),
          initialValue: tanggalPendek(_isi[kunci]!),
          readOnly: true,
          decoration: const InputDecoration(
            fillColor: C.card,
            hintText: 'Pilih tanggal',
            suffixIcon: Icon(LucideIcons.calendar, size: 18),
          ),
          onTap: () async {
            final kini = DateTime.now();
            final t = await showDatePicker(
              context: context,
              initialDate: DateTime.tryParse(_isi[kunci]!) ?? DateTime(2015),
              firstDate: DateTime(1995),
              lastDate: kini,
            );
            if (t != null) setState(() => _isi[kunci] = kunciTanggal(t));
          },
        ),
      ],
    ),
  );

  Widget _segmen(String label, String kunci, Map<String, String> pilihan) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelKolom(label),
            Segmen<String>(
              nilai: _isi[kunci]!,
              pilihan: pilihan,
              onUbah: (v) => setState(() => _isi[kunci] = v),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: barJudul(
      context,
      widget.siswa == null ? 'Siswa baru' : 'Biodata siswa',
      keterangan: widget.kelas.nama,
    ),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LabelKolom('Nama lengkap'),
                  TextFormField(
                    initialValue: _nama,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onChanged: (v) => _nama = v,
                    validator: (v) => (v ?? '').trim().length < 3
                        ? 'Isi nama lengkap.'
                        : null,
                    decoration: const InputDecoration(fillColor: C.card),
                  ),
                ],
              ),
            ),
            _kolom('NIS bimbel', 'nis', petunjuk: 'Kosongkan: dibuat otomatis'),
            _segmen('Jenis kelamin', 'jk', const {
              'L': 'Laki-laki',
              'P': 'Perempuan',
            }),
            _kolom('Tempat lahir', 'tempatLahir'),
            _tanggal('Tanggal lahir', 'tglLahir'),
            _kolom('Asal sekolah', 'sekolah'),
            _kolom('Kelas formal', 'kelasFormal', papan: TextInputType.number),
            _kolom('Nama orang tua atau wali', 'ortu'),
            _kolom(
              'Nomor WhatsApp orang tua',
              'wa',
              papan: TextInputType.phone,
              periksa: (v) =>
                  (v ?? '').isEmpty ||
                      RegExp(r'^\+?[\d\- ]{9,18}$').hasMatch(v!)
                  ? null
                  : 'Isi nomor yang benar.',
            ),
            _tanggal('Tanggal masuk', 'tglMasuk'),
            _segmen('Status', 'status', {for (final s in statusSiswa) s: s}),
            const SizedBox(height: 6),
            TombolAksi(label: 'Simpan', onPressed: _simpan),
            if (widget.siswa case final s?) ...[
              const SizedBox(height: 8),
              TombolAksi(
                label: 'Isi evaluasi',
                icon: LucideIcons.clipboardList,
                jenis: JenisTombol.garis,
                onPressed: () {
                  buka<void>(context, FormEvaluasi(s));
                },
              ),
              const SizedBox(height: 8),
              TombolAksi(
                label: 'Hapus siswa',
                icon: LucideIcons.trash2,
                jenis: JenisTombol.teks,
                style: TextButton.styleFrom(foregroundColor: C.alpha),
                onPressed: () {
                  _hapus(s);
                },
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
