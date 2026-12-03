import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'auth.dart';
import 'db.dart';
import 'screens/beranda.dart';
import 'screens/cetak.dart';
import 'screens/login.dart';
import 'screens/menunggu.dart';
import 'screens/profil.dart';
import 'screens/splash.dart';
import 'theme.dart';
import 'ui.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'The Bil Math',
    // Pemilih tanggal dan teks bawaan berbahasa Indonesia.
    locale: const Locale('id'),
    supportedLocales: const [Locale('id')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    scrollBehavior: const MaterialScrollBehavior().copyWith(
      physics: const BouncingScrollPhysics(),
    ),
    // Di web layar lebar, tampilkan selebar HP. Huruf dibatasi 1.3x.
    builder: (context, child) => ColoredBox(
      color: C.line,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ClipRect(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: child!,
            ),
          ),
        ),
      ),
    ),
    home: const Gerbang(),
  );
}

/// Splash selagi sesi dipulihkan, lalu login atau aplikasi.
class Gerbang extends StatefulWidget {
  const Gerbang({super.key});

  @override
  State<Gerbang> createState() => _GerbangState();
}

class _GerbangState extends State<Gerbang> {
  late final Future<void> _siap = Future.wait([
    // Kalau server salah konfigurasi, tetap lanjut ke layar login.
    siapkanAuth().catchError((Object e) => debugPrint('$e')),
    // Kalau database gagal dibuka, layar tetap tampil dengan data contoh dan
    // "Simpan semua" yang memberi tahu bahwa penyimpanan gagal.
    siapkanData().catchError((Object e) => debugPrint('$e')),
    // Cukup untuk animasi splash sampai selesai.
    Future<void>.delayed(const Duration(milliseconds: Splash.durasi + 300)),
  ]);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _siap,
    builder: (context, snap) => ListenableBuilder(
      listenable: Listenable.merge([sudahMasuk, akunAktif]),
      builder: (context, _) => AnimatedSwitcher(
        duration: motion(context, 350),
        child: snap.connectionState != ConnectionState.done
            ? const Splash()
            : !sudahMasuk.value
            ? const Login()
            : switch (akunAktif.value) {
                null => const Splash(memuat: true),
                false => const Menunggu(),
                true => const Shell(),
              },
      ),
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    // Isi halaman terlihat di sekeliling navigasi yang melayang.
    extendBody: true,
    body: IndexedStack(
      index: tab,
      children: [
        Beranda(onProfil: () => setState(() => tab = 2)),
        Cetak(aktif: tab == 1),
        const Profil(),
      ],
    ),
    bottomNavigationBar: NavMelayang(
      terpilih: tab,
      onPilih: (i) => setState(() => tab = i),
      isi: const [
        (LucideIcons.calendarCheck, 'Hari ini'),
        (LucideIcons.printer, 'Cetak'),
        (LucideIcons.userRound, 'Profil'),
      ],
    ),
  );
}
