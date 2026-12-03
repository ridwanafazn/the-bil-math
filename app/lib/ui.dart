import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'sinkron.dart';

import 'theme.dart';

/// Judul besar ala iOS di atas halaman.
class JudulBesar extends StatelessWidget {
  const JudulBesar(
    this.judul, {
    super.key,
    this.atas,
    this.kanan,
    this.merek = false,
  });
  final bool merek;
  final String judul;
  final String? atas;
  final Widget? kanan;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      MediaQuery.paddingOf(context).top + 12,
      20,
      10,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (merek)
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Logo(ukuran: 28),
                SizedBox(width: 8),
                Text(
                  'The Bil Math',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        if (atas != null)
          Text(atas!, style: const TextStyle(color: C.muted, fontSize: 11)),
        Row(
          children: [
            Expanded(
              child: Text(
                judul,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.9,
                ),
              ),
            ),
            ?kanan,
          ],
        ),
      ],
    ),
  );
}

class JudulSeksi extends StatelessWidget {
  const JudulSeksi(this.teks, {super.key});
  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
    child: Text(
      teks,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
    ),
  );
}

/// Daftar berkelompok (inset grouped): satu bidang putih, pembatas menjorok.
class Grup extends StatelessWidget {
  const Grup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Material(
      color: C.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: C.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const Divider(indent: 16),
            c,
          ],
        ],
      ),
    ),
  );
}

class Sel extends StatelessWidget {
  const Sel({
    super.key,
    required this.judul,
    this.keterangan,
    this.nilai,
    required this.onTap,
  });
  final String judul;
  final String? keterangan;
  final String? nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 9, 12, 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: const TextStyle(fontSize: 14)),
                if (keterangan != null)
                  Text(
                    keterangan!,
                    style: const TextStyle(
                      color: C.muted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
              ],
            ),
          ),
          if (nilai != null) ...[
            const SizedBox(width: 8),
            Text(nilai!, style: const TextStyle(color: C.muted, fontSize: 13)),
          ],
          if (onTap != null) ...[
            const SizedBox(width: 6),
            const Icon(LucideIcons.chevronRight, size: 18, color: C.muted),
          ],
        ],
      ),
    ),
  );
}

/// Tanda aplikasi: huruf "b" dari angka 1 (batang) dan 0 (cincin), digambar di
/// kanvas 108 yang sama dengan ikon peluncur (docs/ikon/buat_ikon.py).
/// [batangMasuk] dan [cincinMasuk] 0..1 dipakai splash untuk merakitnya.
class TandaPainter extends CustomPainter {
  const TandaPainter({
    required this.batang,
    required this.cincin,
    this.batangMasuk = 1,
    this.cincinMasuk = 1,
    this.isi = .6,
  });
  final Color batang;
  final Color cincin;
  final double batangMasuk;
  final double cincinMasuk;

  /// Tinggi tanda dibanding tinggi kanvas.
  final double isi;

  @override
  void paint(Canvas canvas, Size size) {
    final skala = size.height * isi / 54.5;
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(skala)
      ..translate(-54, -53.75);
    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    if (batangMasuk > 0) {
      final naik = -28 * (1 - batangMasuk);
      canvas.drawLine(
        Offset(40.5, 32 + naik),
        Offset(40.5, 62 + naik),
        garis..color = batang.withValues(alpha: batang.a * batangMasuk),
      );
    }
    if (cincinMasuk > 0) {
      final pusat = Offset(54 + 28 * (1 - cincinMasuk), 62);
      canvas.drawArc(
        Rect.fromCircle(center: pusat, radius: 13.5),
        math.pi,
        math.pi * 2 * cincinMasuk,
        false,
        garis
          ..strokeCap = cincinMasuk < 1 ? StrokeCap.round : StrokeCap.butt
          ..color = cincin.withValues(alpha: cincin.a * cincinMasuk),
      );
    }
  }

  @override
  bool shouldRepaint(TandaPainter lama) =>
      lama.batang != batang ||
      lama.cincin != cincin ||
      lama.batangMasuk != batangMasuk ||
      lama.cincinMasuk != cincinMasuk;
}

/// Logo dalam bulatan.
class Logo extends StatelessWidget {
  const Logo({super.key, required this.ukuran, this.latar = C.card});
  final double ukuran;
  final Color latar;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(color: latar, shape: BoxShape.circle),
      child: CustomPaint(
        size: Size.square(ukuran),
        painter: const TandaPainter(batang: C.ink, cincin: C.primary),
      ),
    ),
  );
}

/// Mengecil sedikit selagi disentuh, supaya sentuhan terasa.
class Tekan extends StatefulWidget {
  const Tekan({super.key, required this.child, this.aktif = true});
  final Widget child;
  final bool aktif;

  @override
  State<Tekan> createState() => _TekanState();
}

class _TekanState extends State<Tekan> {
  bool _turun = false;

  void _atur(bool turun) {
    if (turun != _turun) setState(() => _turun = turun);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _atur(widget.aktif),
    onPointerUp: (_) => _atur(false),
    onPointerCancel: (_) => _atur(false),
    child: AnimatedScale(
      scale: _turun ? .96 : 1,
      duration: motion(context, _turun ? 70 : 160),
      curve: ease,
      child: widget.child,
    ),
  );
}

enum JenisTombol { utama, garis, teks }

/// Tombol dengan umpan balik: mengecil saat ditekan, bergetar halus, dan
/// menampilkan putaran selama [onPressed] belum selesai.
class TombolAksi extends StatefulWidget {
  const TombolAksi({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.jenis = JenisTombol.utama,
    this.style,
    this.sibuk = false,
  });
  final String label;
  final FutureOr<void> Function()? onPressed;
  final IconData? icon;
  final JenisTombol jenis;
  final ButtonStyle? style;

  /// Untuk proses yang dimulai di luar tombol, mis. tombol Enter di keyboard.
  final bool sibuk;

  @override
  State<TombolAksi> createState() => _TombolAksiState();
}

class _TombolAksiState extends State<TombolAksi> {
  bool _jalan = false;

  Future<void> _tekan() async {
    HapticFeedback.lightImpact();
    final hasil = widget.onPressed!();
    if (hasil is! Future) return;
    setState(() => _jalan = true);
    try {
      await hasil;
    } finally {
      if (mounted) setState(() => _jalan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sibuk = _jalan || widget.sibuk;
    // Selagi sibuk warnanya tetap (tidak abu-abu seperti mati), hanya saja
    // sentuhan diabaikan.
    final tekan = sibuk
        ? () {}
        : widget.onPressed == null
        ? null
        : _tekan;
    final isi = Builder(
      builder: (context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sibuk) ...[
            SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: DefaultTextStyle.of(context).style.color,
              ),
            ),
            const SizedBox(width: 8),
          ] else if (widget.icon != null) ...[
            Icon(widget.icon, size: 18),
            const SizedBox(width: 8),
          ],
          Flexible(child: Text(widget.label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
    final tombol = Tekan(
      aktif: !sibuk && tekan != null,
      child: switch (widget.jenis) {
        JenisTombol.utama => FilledButton(
          onPressed: tekan,
          style: widget.style,
          child: isi,
        ),
        JenisTombol.garis => OutlinedButton(
          onPressed: tekan,
          style: widget.style,
          child: isi,
        ),
        JenisTombol.teks => TextButton(
          onPressed: tekan,
          style: widget.style,
          child: isi,
        ),
      },
    );
    return AbsorbPointer(absorbing: sibuk, child: tombol);
  }
}

/// Bar atas halaman turunan: tombol kembali, judul, keterangan.
AppBar barJudul(
  BuildContext context,
  String judul, {
  String? keterangan,
  List<Widget>? aksi,
}) => AppBar(
  backgroundColor: C.surface,
  surfaceTintColor: Colors.transparent,
  scrolledUnderElevation: 0,
  centerTitle: true,
  leading: IconButton(
    tooltip: 'Kembali',
    onPressed: () => Navigator.pop(context),
    icon: const Icon(LucideIcons.chevronLeft, size: 26, color: C.primary),
  ),
  title: Column(
    children: [
      Text(
        judul,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      if (keterangan != null)
        Text(keterangan, style: const TextStyle(fontSize: 11, color: C.muted)),
    ],
  ),
  actions: aksi,
);

Future<T?> buka<T>(BuildContext context, Widget layar) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => layar));

/// Daftar pilihan di lembar bawah.
Future<T?> pilihDariDaftar<T>(
  BuildContext context,
  String judul,
  List<T> isi,
  String Function(T) label,
  T? terpilih,
) => showModalBottomSheet<T>(
  context: context,
  showDragHandle: true,
  backgroundColor: C.surface,
  builder: (context) => Column(
    children: [
      Text(
        judul,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: Material(
          color: C.card,
          child: ListView.separated(
            itemCount: isi.length,
            separatorBuilder: (_, _) => const Divider(indent: 20),
            itemBuilder: (context, i) => ListTile(
              dense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(label(isi[i]), style: const TextStyle(fontSize: 14)),
              trailing: isi[i] == terpilih
                  ? const Icon(LucideIcons.check, color: C.primary)
                  : null,
              onTap: () => Navigator.pop(context, isi[i]),
            ),
          ),
        ),
      ),
    ],
  ),
);

/// Pilihan sejajar bergaya iOS.
class Segmen<T extends Object> extends StatelessWidget {
  const Segmen({
    super.key,
    required this.nilai,
    required this.pilihan,
    required this.onUbah,
  });
  final T nilai;
  final Map<T, String> pilihan;
  final ValueChanged<T> onUbah;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: CupertinoSlidingSegmentedControl<T>(
      groupValue: nilai,
      backgroundColor: C.fill,
      onValueChanged: (v) {
        HapticFeedback.selectionClick();
        onUbah(v!);
      },
      children: {
        for (final e in pilihan.entries)
          e.key: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
            child: Text(
              e.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
      },
    ),
  );
}

/// Navigasi melayang: kapsul yang tidak menempel ke tepi layar. Tab terpilih
/// melebar menampilkan namanya.
class NavMelayang extends StatelessWidget {
  const NavMelayang({
    super.key,
    required this.terpilih,
    required this.isi,
    required this.onPilih,
  });
  final int terpilih;
  final List<(IconData, String)> isi;
  final ValueChanged<int> onPilih;

  // Area navigasi diburamkan supaya isi halaman hanya terbaca di atasnya.
  // Tepi atasnya bukan garis tegas: buramnya dipudarkan setinggi [_pudar].
  static const _pudar = 28.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              // Digambar di lapisan buram itu sendiri, jadi maskernya ikut
              // memudarkan hasil buramnya.
              child: const CustomPaint(
                painter: _TepiPudar(_pudar),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, _pudar, 20, 14),
          child: Container(
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: C.card,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: C.line),
              boxShadow: [
                BoxShadow(
                  color: C.ink.withValues(alpha: .14),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (i, (ikon, label)) in isi.indexed)
                  _tab(context, i, ikon, label),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tab(BuildContext context, int i, IconData ikon, String label) {
    final aktif = i == terpilih;
    final warna = aktif ? C.primary : C.muted;
    return Semantics(
      button: true,
      selected: aktif,
      label: label,
      excludeSemantics: true,
      onTap: () => onPilih(i),
      child: Tekan(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () {
              HapticFeedback.selectionClick();
              onPilih(i);
            },
            child: AnimatedContainer(
              duration: motion(context, 260),
              curve: Curves.easeOutCubic,
              height: 46,
              constraints: const BoxConstraints(minWidth: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: ShapeDecoration(
                color: aktif ? C.tint : C.card.withValues(alpha: 0),
                shape: const StadiumBorder(),
              ),
              child: AnimatedSize(
                duration: motion(context, 260),
                curve: Curves.easeOutCubic,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(ikon, size: 22, color: warna),
                    if (aktif) ...[
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: TextStyle(
                          color: warna,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Memudarkan tepi atas bidang buram: dari tembus pandang menjadi penuh.
class _TepiPudar extends CustomPainter {
  const _TepiPudar(this.tinggi);
  final double tinggi;

  @override
  void paint(Canvas canvas, Size size) {
    // Naik pelan di kedua ujung supaya tidak ada garis yang terlihat.
    const letak = [0.0, .25, .5, .75, 1.0];
    const kadar = [0.0, .16, .5, .84, 1.0];
    Shader naik(Color warna) => ui.Gradient.linear(
      Offset.zero,
      Offset(0, tinggi),
      [for (final k in kadar) warna.withValues(alpha: warna.a * k)],
      letak,
    );
    final kotak = Offset.zero & size;
    canvas
      ..drawRect(
        kotak,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = naik(Colors.black),
      )
      ..drawRect(
        kotak,
        Paint()..shader = naik(C.surface.withValues(alpha: .72)),
      );
  }

  @override
  bool shouldRepaint(_TepiPudar lama) => lama.tinggi != tinggi;
}

/// Dua huruf depan nama, untuk avatar.
String inisial(String nama) => nama
    .split(RegExp(r'[ @.,]+'))
    .where((k) => k.isNotEmpty)
    .take(2)
    .map((k) => k[0])
    .join()
    .toUpperCase();

/// Sinkron lalu beri tahu hasilnya. Dipakai tombol manual.
Future<void> sinkronManual(BuildContext context) async {
  final pesan = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  await sinkronkan(bolehMuat: () => !navigator.canPop());
  final s = statusSinkron.value;
  if (s.jalan) return;
  pesan.showSnackBar(SnackBar(content: Text(s.galat ?? 'Data sudah sinkron.')));
}
