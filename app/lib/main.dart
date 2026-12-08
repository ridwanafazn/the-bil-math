import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'auth.dart';
import 'db.dart';
import 'screens/beranda.dart';
import 'screens/cetak.dart';
import 'screens/kalender.dart';
import 'screens/login.dart';
import 'screens/menunggu.dart';
import 'screens/pembaruan.dart';
import 'screens/profil.dart';
import 'screens/splash.dart';
import 'sinkron.dart';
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
  Timer? _berkala;
  Timer? _tunda;
  late final AppLifecycleListener _siklus;

  void _sinkron() {
    if (mounted) {
      sinkronkan(bolehMuat: () => mounted && !Navigator.of(context).canPop());
    }
  }

  /// Kirim beberapa detik setelah perubahan terakhir. Kalau sinkron lain
  /// sedang berjalan, dicoba lagi sesudahnya.
  void _kirimSegera() {
    _tunda?.cancel();
    _tunda = Timer(
      const Duration(seconds: 5),
      () => statusSinkron.value.jalan ? _kirimSegera() : _sinkron(),
    );
  }

  /// Menarik perubahan orang lain, hanya selagi aplikasi di layar.
  void _tarikBerkala(Timer _) {
    final keadaan = WidgetsBinding.instance.lifecycleState;
    if (keadaan == null || keadaan == AppLifecycleState.resumed) _sinkron();
  }

  void _muatUlang() => setState(() {});

  @override
  void initState() {
    super.initState();
    versiData.addListener(_muatUlang);
    // Sinkron saat dibuka, saat kembali ke aplikasi, sesaat setelah ada
    // perubahan, dan tiap lima menit.
    _siklus = AppLifecycleListener(onResume: _sinkron);
    if (supabaseSiap) {
      adaPerubahan.addListener(_kirimSegera);
      _berkala = Timer.periodic(const Duration(minutes: 5), _tarikBerkala);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sinkron();
        cekPembaruanOtomatis(context);
      });
    }
  }

  @override
  void dispose() {
    versiData.removeListener(_muatUlang);
    adaPerubahan.removeListener(_kirimSegera);
    _tunda?.cancel();
    _berkala?.cancel();
    _siklus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    // Ikon status bar putih hanya di beranda yang kepalanya biru.
    value: tab == 0 ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    child: Scaffold(
      // Isi halaman terlihat di sekeliling navigasi yang melayang.
      extendBody: true,
      body: IndexedStack(
        index: tab,
        children: [
          Beranda(onProfil: () => setState(() => tab = 3)),
          // Bukan const: dibaca ulang saat tab berpindah.
          Kalender(),
          Cetak(),
          Profil(),
        ],
      ),
      bottomNavigationBar: NavMelayang(
        terpilih: tab,
        onPilih: (i) => setState(() => tab = i),
        isi: const [
          (LucideIcons.house, 'Hari ini'),
          (LucideIcons.calendarDays, 'Kalender'),
          (LucideIcons.printer, 'Cetak'),
          (LucideIcons.userRound, 'Profil'),
        ],
      ),
    ),
  );
}
