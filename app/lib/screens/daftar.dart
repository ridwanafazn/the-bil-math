import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../auth.dart';
import '../theme.dart';
import '../ui.dart';
import '../validasi.dart';
import 'kode.dart';
import 'layar_auth.dart';

class Daftar extends StatefulWidget {
  const Daftar({super.key});

  @override
  State<Daftar> createState() => _DaftarState();
}

class _DaftarState extends State<Daftar> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();
  bool _sibuk = false;
  String? _galat;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    _ulang.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_sibuk || !_form.currentState!.validate()) return;
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    final email = _email.text.trim().toLowerCase();
    final hasil = await daftar(_nama.text.trim(), email, _sandi.text);
    if (!mounted) return;
    if (hasil.galat == null) {
      TextInput.finishAutofillContext();
      if (hasil.cekEmail) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => Kode(email: email)),
        );
      } else {
        // Sudah punya sesi: tutup layar ini supaya gerbang utama terlihat.
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
      return;
    }
    setState(() {
      _sibuk = false;
      _galat = hasil.galat;
    });
  }

  @override
  Widget build(BuildContext context) => LayarAuth(
    judul: 'Buat akun guru',
    penjelasan: const TextSpan(
      text: 'Akun baru bisa dipakai setelah disetujui admin.',
    ),
    anak: AutofillGroup(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const LabelKolom('Nama lengkap dan gelar'),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: isiOtomatis(AutofillHints.name),
              validator: periksaNama,
              decoration: InputDecoration(
                prefixIcon: ikonKolom(LucideIcons.userRound),
                prefixIconConstraints: batasIkon,
              ),
            ),
            const SizedBox(height: 14),
            const LabelKolom('Email'),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: isiOtomatis(AutofillHints.email),
              autocorrect: false,
              validator: periksaEmail,
              decoration: InputDecoration(
                prefixIcon: ikonKolom(LucideIcons.mail),
                prefixIconConstraints: batasIkon,
              ),
            ),
            const SizedBox(height: 14),
            const LabelKolom('Kata sandi'),
            KolomSandi(
              controller: _sandi,
              autofill: AutofillHints.newPassword,
              aksi: TextInputAction.next,
              onSubmit: _kirim,
              validator: periksaSandi,
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6, left: 4),
              child: Text(
                aturanSandi,
                style: TextStyle(color: C.muted, fontSize: 11),
              ),
            ),
            const SizedBox(height: 14),
            const LabelKolom('Ulangi kata sandi'),
            KolomSandi(
              controller: _ulang,
              autofill: AutofillHints.newPassword,
              onSubmit: _kirim,
              validator: (v) => (v ?? '').isEmpty
                  ? 'Ketik ulang kata sandi.'
                  : v != _sandi.text
                  ? 'Kata sandi tidak sama.'
                  : null,
            ),
            if (_galat != null) Galat(_galat!),
            const SizedBox(height: 18),
            TombolAksi(label: 'Daftar', sibuk: _sibuk, onPressed: _kirim),
            const SizedBox(height: 8),
            TautanBawah(
              'Sudah punya akun?',
              'Masuk',
              () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    ),
  );
}
