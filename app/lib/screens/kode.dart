import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth.dart';
import '../theme.dart';
import '../ui.dart';
import 'layar_auth.dart';

/// Verifikasi email dengan kode angka. Email boleh dibaca di perangkat mana
/// pun, kodenya diketik di sini.
class Kode extends StatefulWidget {
  const Kode({super.key, required this.email});
  final String email;

  @override
  State<Kode> createState() => _KodeState();
}

class _KodeState extends State<Kode> {
  final _form = GlobalKey<FormState>();
  final _kode = TextEditingController();
  bool _sibuk = false;
  String? _galat;

  @override
  void dispose() {
    _kode.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_sibuk || !_form.currentState!.validate()) return;
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    final galat = await verifikasiKode(widget.email, _kode.text);
    if (!mounted) return;
    if (galat == null) {
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    setState(() {
      _sibuk = false;
      _galat = galat;
    });
  }

  Future<void> _kirimUlang() async {
    final pesan = ScaffoldMessenger.of(context);
    final galat = await kirimUlangVerifikasi(widget.email);
    pesan.showSnackBar(
      SnackBar(content: Text(galat ?? 'Kode baru sudah dikirim.')),
    );
  }

  @override
  Widget build(BuildContext context) => LayarAuth(
    judul: 'Cek email Anda',
    penjelasan: TextSpan(
      children: [
        const TextSpan(text: 'Kami mengirim kode ke '),
        TextSpan(
          text: widget.email,
          style: const TextStyle(color: C.ink, fontWeight: FontWeight.w700),
        ),
        const TextSpan(
          text:
              '. Email boleh dibuka di HP atau laptop. Kalau tidak ada di '
              'kotak masuk, cek folder spam.',
        ),
      ],
    ),
    anak: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabelKolom('Kode verifikasi'),
          TextFormField(
            controller: _kode,
            autofocus: true,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            autofillHints: isiOtomatis(AutofillHints.oneTimeCode),
            // Panjang kode diatur di Supabase (6 sampai 10 angka).
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: 6,
              fontFeatures: tabular,
            ),
            onFieldSubmitted: (_) => _kirim(),
            validator: (v) =>
                (v ?? '').length < 6 ? 'Isi kode angka dari email.' : null,
          ),
          if (_galat != null) Galat(_galat!),
          const SizedBox(height: 18),
          TombolAksi(label: 'Verifikasi', sibuk: _sibuk, onPressed: _kirim),
          const SizedBox(height: 4),
          TombolAksi(
            label: 'Kirim ulang kode',
            jenis: JenisTombol.teks,
            onPressed: _sibuk ? null : _kirimUlang,
          ),
        ],
      ),
    ),
  );
}
