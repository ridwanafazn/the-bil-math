import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../auth.dart';
import '../ui.dart';
import 'layar_auth.dart';

/// Akun sudah dibuat tetapi belum diaktifkan admin.
class Menunggu extends StatelessWidget {
  const Menunggu({super.key});

  Future<void> _periksa(BuildContext context) async {
    final pesan = ScaffoldMessenger.of(context);
    // Jeda pendek supaya putarannya sempat terlihat walau server cepat.
    final (terhubung, _) = await (
      cekAktif(),
      Future<void>.delayed(const Duration(milliseconds: 600)),
    ).wait;
    // Kalau sudah aktif, gerbang utama langsung pindah ke aplikasi.
    if (akunAktif.value != false) return;
    pesan
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            terhubung
                ? 'Belum disetujui. Coba lagi setelah admin mengabari.'
                : 'Tidak bisa menghubungi server. Periksa internet.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => LayarAuth(
    judul: 'Menunggu persetujuan',
    penjelasan: const TextSpan(
      text:
          'Akun Anda sudah dibuat. Minta admin mengaktifkannya, lalu tekan '
          '"Periksa lagi".',
    ),
    anak: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TombolAksi(
          label: 'Periksa lagi',
          icon: LucideIcons.refreshCw,
          onPressed: () => _periksa(context),
        ),
        const SizedBox(height: 4),
        const TombolAksi(
          label: 'Keluar',
          jenis: JenisTombol.teks,
          onPressed: keluar,
        ),
      ],
    ),
  );
}
