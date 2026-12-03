/// Kerangka layar akun: kepala biru berlogo, isi di lembar putih.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme.dart';
import '../ui.dart';

class LayarAuth extends StatelessWidget {
  const LayarAuth({
    super.key,
    required this.judul,
    required this.anak,
    this.penjelasan,
    this.besar = false,
  });
  final String judul;
  final InlineSpan? penjelasan;
  final Widget anak;

  /// Kepala tinggi dengan nama aplikasi, untuk layar masuk.
  final bool besar;

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: C.primary,
        body: CustomScrollView(
          // Tanpa pantulan, supaya tidak ada celah biru di bawah lembar.
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _kepala(context, atas)),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  24,
                  22,
                  24,
                  20 + MediaQuery.paddingOf(context).bottom,
                ),
                decoration: const BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      judul,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                      ),
                    ),
                    if (penjelasan != null) ...[
                      const SizedBox(height: 6),
                      Text.rich(
                        penjelasan!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: C.muted,
                          fontSize: 12,
                          height: 1.55,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    anak,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kepala(BuildContext context, double atas) => ClipRect(
    child: SizedBox(
      height: atas + (besar ? 210 : 132),
      child: Stack(
        children: [
          // Tanda raksasa samar di belakang, satu warna rata tanpa gradasi.
          Positioned(
            left: -70,
            top: besar ? -10 : -60,
            child: ExcludeSemantics(
              child: CustomPaint(
                size: const Size.square(320),
                painter: TandaPainter(
                  // Warna pekat: yang tembus pandang menggelap di tumpukan.
                  batang: Color.lerp(C.primary, Colors.white, .08)!,
                  cincin: Color.lerp(C.primary, Colors.white, .08)!,
                  isi: .95,
                ),
              ),
            ),
          ),
          Positioned.fill(
            top: atas,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Logo(ukuran: besar ? 76 : 60),
                if (besar) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'The Bil Math',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (Navigator.canPop(context))
            Positioned(
              left: 8,
              top: atas + 4,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  LucideIcons.chevronLeft,
                  size: 26,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Isi otomatis hanya di HP. Di web, fitur ini membuat kolom kata sandi tidak
/// bisa diedit lagi setelah formulir dikirim.
List<String>? isiOtomatis(String hint) => kIsWeb ? null : [hint];

class LabelKolom extends StatelessWidget {
  const LabelKolom(this.teks, {super.key});
  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 6),
    child: Text(
      teks,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}

/// Ikon di depan kolom isian.
Widget ikonKolom(IconData ikon) => Padding(
  padding: const EdgeInsets.only(left: 14, right: 8),
  child: Icon(ikon, size: 18, color: C.muted),
);

const batasIkon = BoxConstraints(minWidth: 40, minHeight: 20);

/// Kolom kata sandi dengan tombol lihat/sembunyikan.
class KolomSandi extends StatefulWidget {
  const KolomSandi({
    super.key,
    required this.controller,
    required this.autofill,
    required this.onSubmit,
    required this.validator,
    this.aksi = TextInputAction.done,
  });
  final TextEditingController controller;
  final String autofill;
  final VoidCallback onSubmit;
  final FormFieldValidator<String> validator;
  final TextInputAction aksi;

  @override
  State<KolomSandi> createState() => _KolomSandiState();
}

class _KolomSandiState extends State<KolomSandi> {
  bool _terlihat = false;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: !_terlihat,
    textInputAction: widget.aksi,
    autofillHints: isiOtomatis(widget.autofill),
    onFieldSubmitted: (_) {
      if (widget.aksi == TextInputAction.done) widget.onSubmit();
    },
    validator: widget.validator,
    decoration: InputDecoration(
      prefixIcon: ikonKolom(LucideIcons.keyRound),
      prefixIconConstraints: batasIkon,
      suffixIcon: IconButton(
        tooltip: _terlihat ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
        icon: Icon(_terlihat ? LucideIcons.eyeOff : LucideIcons.eye, size: 18),
        onPressed: () => setState(() => _terlihat = !_terlihat),
      ),
    ),
  );
}

/// "Belum punya akun? Daftar": seluruh baris bisa diketuk.
class TautanBawah extends StatelessWidget {
  const TautanBawah(this.tanya, this.aksi, this.onTap, {super.key});
  final String tanya;
  final String aksi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    child: Text.rich(
      TextSpan(
        text: '$tanya ',
        style: const TextStyle(
          color: C.muted,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        children: [
          TextSpan(
            text: aksi,
            style: const TextStyle(
              color: C.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Pesan galat di bawah isian.
class Galat extends StatelessWidget {
  const Galat(this.teks, {super.key});
  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Semantics(
      liveRegion: true,
      child: Text(
        teks,
        textAlign: TextAlign.center,
        style: const TextStyle(color: C.alpha, fontSize: 12),
      ),
    ),
  );
}
