import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ota_update/ota_update.dart';

import '../auth.dart';
import '../pembaruan.dart';
import '../theme.dart';
import '../ui.dart';

/// Lembar bawah tempat catatan perubahan dibaca.
Future<T?> _lembar<T>(BuildContext context, Widget isi) => showModalBottomSheet<T>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  backgroundColor: C.surface,
  builder: (_) => SafeArea(child: isi),
);

/// Daftar catatan sebagai butir polos.
class _Butir extends StatelessWidget {
  const _Butir(this.baris);
  final List<String> baris;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final b in baris)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 3, right: 10),
                child: Icon(LucideIcons.check, size: 14, color: C.primary),
              ),
              Expanded(
                child: Text(b, style: const TextStyle(fontSize: 14, height: 1.4)),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Catatan versi yang baru terpasang atau yang sedang dipakai.
Future<void> tampilkanYangBaru(
  BuildContext context,
  String versi,
  List<String> baris,
) => _lembar<void>(
  context,
  Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Yang baru di versi $versi',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: baris.isEmpty
                  ? const Text(
                      'Belum ada catatan untuk versi ini.',
                      style: TextStyle(color: C.muted, fontSize: 13),
                    )
                  : _Butir(baris),
            ),
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) => TombolAksi(
              label: 'Mengerti',
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    ),
  ),
);

/// Catatan dari CHANGELOG yang ikut di aplikasi, jadi terbaca tanpa internet.
Future<List<String>> catatanTerpasang(String versi, int build) async {
  final isi = await rootBundle.loadString('assets/CHANGELOG.md');
  return barisCatatan(bagianCatatan(isi, versi, build) ?? '');
}

/// Menawarkan pembaruan. Menutup dengan true kalau pemasangan sudah dimulai.
Future<bool?> tampilkanPembaruan(BuildContext context, Rilis rilis) =>
    _lembar<bool>(context, _LembarPembaruan(rilis));

class _LembarPembaruan extends StatefulWidget {
  const _LembarPembaruan(this.rilis);
  final Rilis rilis;

  @override
  State<_LembarPembaruan> createState() => _LembarPembaruanState();
}

enum _Tahap { siap, unduh, pasang, galat }

class _LembarPembaruanState extends State<_LembarPembaruan> {
  _Tahap _tahap = _Tahap.siap;
  int? _persen;
  String _pesan = '';
  StreamSubscription<OtaEvent>? _langganan;

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  void _galat(String pesan) => setState(() {
    _tahap = _Tahap.galat;
    _pesan = pesan;
  });

  void _mulai() {
    setState(() {
      _tahap = _Tahap.unduh;
      _persen = null;
    });
    try {
      _langganan?.cancel();
      _langganan = pasangPembaruan(widget.rilis).listen(
        (e) {
          if (!mounted) return;
          switch (e.status) {
            case OtaStatus.DOWNLOADING:
              setState(() {
                _tahap = _Tahap.unduh;
                _persen = int.tryParse(e.value ?? '');
              });
            case OtaStatus.INSTALLING || OtaStatus.INSTALLATION_DONE:
              setState(() => _tahap = _Tahap.pasang);
            case OtaStatus.PERMISSION_NOT_GRANTED_ERROR:
              _galat(
                'Izin memasang belum diberikan. Izinkan aplikasi ini '
                'memasang pembaruan, lalu ketuk Perbarui lagi.',
              );
            case OtaStatus.DOWNLOAD_ERROR:
              _galat('Unduhan gagal. Periksa internet lalu coba lagi.');
            case OtaStatus.CHECKSUM_ERROR:
              _galat('Berkas yang diunduh tidak cocok. Coba lagi nanti.');
            case OtaStatus.CANCELED:
              setState(() => _tahap = _Tahap.siap);
            case OtaStatus.ALREADY_RUNNING_ERROR ||
                OtaStatus.INSTALLATION_ERROR ||
                OtaStatus.INTERNAL_ERROR:
              _galat('Pembaruan belum terpasang. Coba lagi.');
          }
        },
        onError: (Object e) {
          debugPrint('$e');
          if (mounted) _galat('Pembaruan belum terpasang. Coba lagi.');
        },
      );
    } catch (e) {
      debugPrint('$e');
      _galat('Pembaruan belum terpasang. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final baris = barisCatatan(widget.rilis.catatan);
    final sibuk = _tahap == _Tahap.unduh;
    return PopScope(
      canPop: !sibuk,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Versi ${widget.rilis.versi} tersedia',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Yang baru',
                style: TextStyle(color: C.muted, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: baris.isEmpty
                      ? const Text(
                          'Perbaikan dan penyempurnaan.',
                          style: TextStyle(color: C.muted, fontSize: 13),
                        )
                      : _Butir(baris),
                ),
              ),
              const SizedBox(height: 12),
              if (_tahap == _Tahap.unduh) ...[
                LinearProgressIndicator(
                  value: _persen == null ? null : _persen! / 100,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                Text(
                  _persen == null
                      ? 'Mengunduh pembaruan'
                      : 'Mengunduh pembaruan $_persen%',
                  style: const TextStyle(color: C.muted, fontSize: 12),
                ),
              ] else if (_tahap == _Tahap.pasang) ...[
                const Text(
                  'Ketuk Pasang di jendela berikutnya. Data Anda tetap aman '
                  'dan aplikasi terbuka lagi setelah terpasang.',
                  style: TextStyle(color: C.muted, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 12),
                TombolAksi(
                  label: 'Pasang lagi',
                  jenis: JenisTombol.garis,
                  onPressed: _mulai,
                ),
              ] else ...[
                if (_tahap == _Tahap.galat) ...[
                  Text(
                    _pesan,
                    style: const TextStyle(
                      color: C.alpha,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TombolAksi(
                  label: 'Perbarui',
                  icon: LucideIcons.download,
                  onPressed: _mulai,
                ),
                const SizedBox(height: 8),
                TombolAksi(
                  label: 'Nanti',
                  jenis: JenisTombol.teks,
                  onPressed: () => Navigator.pop(context, false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pengecekan diam-diam saat aplikasi dibuka: tampilkan catatan versi yang
/// baru terpasang, lalu tawarkan pembaruan kalau ada. Galat apa pun diabaikan.
Future<void> cekPembaruanOtomatis(BuildContext context) async {
  if (!bisaPerbarui || !supabaseSiap) return;
  try {
    final info = await infoAplikasi();
    final terlihat = await buildTerlihat();
    if (terlihat == null) {
      // Pemasangan baru: tidak ada versi lama untuk dibandingkan.
      await catatTerlihat(info.build);
    } else if (terlihat < info.build) {
      final baris = await catatanTerpasang(info.versi, info.build);
      if (!context.mounted) return;
      await catatTerlihat(info.build);
      if (baris.isNotEmpty && context.mounted) {
        await tampilkanYangBaru(context, info.versi, baris);
      }
    }
    if (await sedangDitunda()) return;
    final rilis = await ambilRilisTerbaru();
    if (!lebihBaru(rilis, info.build) || !context.mounted) return;
    final mulai = await tampilkanPembaruan(context, rilis);
    if (mulai != true) await tundaPembaruan();
  } catch (e) {
    debugPrint('Cek pembaruan: $e');
  }
}

/// Bagian Profil: versi terpasang, cek pembaruan, dan catatan versi ini.
class BagianPembaruan extends StatefulWidget {
  const BagianPembaruan({super.key});

  @override
  State<BagianPembaruan> createState() => _BagianPembaruanState();
}

class _BagianPembaruanState extends State<BagianPembaruan> {
  late final Future<({String versi, int build})> _info = infoAplikasi();

  Future<void> _cek() async {
    final pesan = ScaffoldMessenger.of(context);
    final info = await _info;
    try {
      final rilis = await ambilRilisTerbaru();
      if (!mounted) return;
      if (!lebihBaru(rilis, info.build)) {
        pesan.showSnackBar(const SnackBar(content: Text('Sudah versi terbaru.')));
        return;
      }
      await tampilkanPembaruan(context, rilis);
    } catch (e) {
      debugPrint('Cek pembaruan: $e');
      pesan.showSnackBar(
        const SnackBar(
          content: Text('Belum bisa mengecek. Periksa internet lalu coba lagi.'),
        ),
      );
    }
  }

  Future<void> _yangBaru() async {
    final info = await _info;
    final baris = await catatanTerpasang(info.versi, info.build);
    if (!mounted) return;
    await tampilkanYangBaru(context, info.versi, baris);
  }

  @override
  Widget build(BuildContext context) {
    if (!bisaPerbarui || !supabaseSiap) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JudulSeksi('Pembaruan'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FutureBuilder(
                future: _info,
                builder: (context, snap) => Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                  child: Text(
                    snap.hasData
                        ? 'Versi ${snap.data!.versi} terpasang.'
                        : 'Memeriksa versi.',
                    style: const TextStyle(color: C.muted, fontSize: 12),
                  ),
                ),
              ),
              TombolAksi(
                label: 'Cek pembaruan',
                icon: LucideIcons.download,
                jenis: JenisTombol.garis,
                onPressed: _cek,
              ),
              const SizedBox(height: 8),
              TombolAksi(
                label: 'Yang baru di versi ini',
                icon: LucideIcons.sparkles,
                jenis: JenisTombol.garis,
                onPressed: _yangBaru,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
