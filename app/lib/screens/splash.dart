import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../ui.dart';

/// Layar pembuka: bulatan muncul, angka 1 turun, angka 0 menggelinding masuk,
/// lalu nama aplikasi. Splash bawaan Android hanya warna yang sama tanpa ikon,
/// jadi tidak ada gambar yang terpotong sebelum animasi ini.
class Splash extends StatelessWidget {
  const Splash({super.key, this.memuat = false});

  /// Menunggu di tengah pemakaian: logo jadi diam dengan putaran kecil.
  final bool memuat;

  static const durasi = 1200;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: C.primary,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: memuat ? 1 : 0, end: 1),
          duration: motion(context, durasi),
          builder: (context, t, _) {
            double bagian(double dari, double sampai) =>
                Interval(dari, sampai, curve: ease).transform(t);
            final bulatan = bagian(0, .35);
            final nama = bagian(.68, 1);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: bulatan,
                  child: Transform.scale(
                    scale: .7 + .3 * bulatan,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: C.card,
                        shape: BoxShape.circle,
                      ),
                      child: CustomPaint(
                        size: const Size.square(112),
                        painter: TandaPainter(
                          batang: C.ink,
                          cincin: C.primary,
                          batangMasuk: bagian(.2, .6),
                          cincinMasuk: bagian(.38, .82),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Opacity(
                  opacity: nama,
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - nama)),
                    child: const Text(
                      'The Bil Math',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox.square(
                  dimension: 20,
                  child: memuat
                      ? const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
