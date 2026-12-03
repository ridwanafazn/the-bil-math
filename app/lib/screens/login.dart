import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../auth.dart';
import '../theme.dart';
import '../ui.dart';
import '../validasi.dart';
import 'daftar.dart';
import 'kode.dart';
import 'layar_auth.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _sibuk = false;
  String? _galat;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_sibuk || !_form.currentState!.validate()) return;
    setState(() {
      _sibuk = true;
      _galat = null;
    });
    final galat = await masuk(_email.text.trim(), _sandi.text);
    if (!mounted) return;
    if (galat == null) TextInput.finishAutofillContext();
    setState(() {
      _sibuk = false;
      _galat = galat;
    });
  }

  void _buka(Widget layar) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => layar));

  @override
  Widget build(BuildContext context) => LayarAuth(
    besar: true,
    judul: supabaseSiap ? 'Masuk ke akun' : 'Server belum tersambung',
    penjelasan: TextSpan(
      text: supabaseSiap
          ? 'Absensi, nilai, dan rapor satu kelas dalam satu tempat.'
          : 'Alamat Supabase belum diisi. Sementara ini aplikasi bisa dicoba '
                'dengan data contoh.',
    ),
    anak: supabaseSiap
        ? _formMasuk()
        : const TombolAksi(
            label: 'Masuk dengan data contoh',
            onPressed: masukContoh,
          ),
  );

  Widget _formMasuk() => AutofillGroup(
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LabelKolom('Email'),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: isiOtomatis(AutofillHints.email),
            autocorrect: false,
            validator: periksaEmail,
            decoration: InputDecoration(
              hintText: 'nama@contoh.com',
              hintStyle: const TextStyle(color: C.muted),
              prefixIcon: ikonKolom(LucideIcons.mail),
              prefixIconConstraints: batasIkon,
            ),
          ),
          const SizedBox(height: 14),
          const LabelKolom('Kata sandi'),
          KolomSandi(
            controller: _sandi,
            autofill: AutofillHints.password,
            onSubmit: _kirim,
            validator: (v) => (v ?? '').isEmpty ? 'Isi kata sandi.' : null,
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8, right: 4),
            child: Text(
              'Lupa kata sandi? Hubungi admin.',
              textAlign: TextAlign.right,
              style: TextStyle(color: C.muted, fontSize: 11),
            ),
          ),
          if (_galat != null) Galat(_galat!),
          if (_galat == pesanBelumVerifikasi)
            TextButton(
              onPressed: () =>
                  _buka(Kode(email: _email.text.trim().toLowerCase())),
              child: const Text('Masukkan kode verifikasi'),
            ),
          const SizedBox(height: 18),
          TombolAksi(label: 'Masuk', sibuk: _sibuk, onPressed: _kirim),
          const SizedBox(height: 8),
          TautanBawah(
            'Belum punya akun?',
            'Daftar',
            () => _buka(const Daftar()),
          ),
        ],
      ),
    ),
  );
}
