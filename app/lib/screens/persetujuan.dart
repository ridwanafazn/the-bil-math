import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme.dart';
import '../ui.dart';

/// Khusus admin: akun yang mendaftar dan belum diaktifkan.
class Persetujuan extends StatefulWidget {
  const Persetujuan({super.key});

  @override
  State<Persetujuan> createState() => _PersetujuanState();
}

class _PersetujuanState extends State<Persetujuan> {
  late Future<List<Map<String, dynamic>>> _daftar = _muat();
  bool _sibuk = false;

  Future<List<Map<String, dynamic>>> _muat() async {
    final hasil = await Supabase.instance.client.rpc<List<dynamic>>(
      'akun_menunggu',
    );
    return hasil.cast<Map<String, dynamic>>();
  }

  void _muatUlang() => setState(() {
    _daftar = _muat();
  });

  Future<void> _ubah(
    String id,
    Map<String, dynamic> nilai,
    String berhasil,
  ) async {
    final pesan = ScaffoldMessenger.of(context);
    setState(() => _sibuk = true);
    var teks = berhasil;
    try {
      // select() supaya penolakan diam-diam (nol baris) ikut terdeteksi.
      final baris = await Supabase.instance.client
          .from('profiles')
          .update(nilai)
          .eq('id', id)
          .select('id');
      if (baris.isEmpty) teks = 'Tidak ada yang berubah. Anda bukan admin?';
    } catch (e) {
      debugPrint('$e');
      teks = 'Gagal. Periksa internet lalu coba lagi.';
    }
    pesan.showSnackBar(SnackBar(content: Text(teks)));
    if (!mounted) return;
    _sibuk = false;
    _muatUlang();
  }

  Future<void> _tolak(String id, String nama) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak akun ini?'),
        content: Text('$nama tidak akan muncul lagi di daftar ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tolak', style: TextStyle(color: C.alpha)),
          ),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    await _ubah(id, {
      'deleted_at': DateTime.now().toUtc().toIso8601String(),
    }, '$nama ditolak.');
  }

  Widget _pesan(String teks) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            teks,
            textAlign: TextAlign.center,
            style: const TextStyle(color: C.muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: _muatUlang, child: const Text('Muat ulang')),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        tooltip: 'Kembali',
        onPressed: () => Navigator.pop(context),
        icon: const Icon(LucideIcons.chevronLeft, size: 26, color: C.primary),
      ),
      title: const Text(
        'Persetujuan akun',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      actions: [
        IconButton(
          tooltip: 'Muat ulang',
          onPressed: _muatUlang,
          icon: const Icon(LucideIcons.refreshCw, size: 20, color: C.primary),
        ),
      ],
    ),
    body: FutureBuilder(
      future: _daftar,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          debugPrint('${snap.error}');
          return _pesan('Daftar tidak bisa dimuat. Periksa internet.');
        }
        final akun = snap.data!;
        if (akun.isEmpty) return _pesan('Tidak ada akun yang menunggu.');
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: akun.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final a = akun[i];
            final id = a['id'] as String;
            final nama = a['nama'] as String;
            final terverifikasi = a['terverifikasi'] == true;
            return Material(
              color: C.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: C.line),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nama,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      a['email'] as String? ?? '',
                      style: const TextStyle(color: C.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      terverifikasi
                          ? 'Email sudah diverifikasi'
                          : 'Email belum diverifikasi',
                      style: TextStyle(
                        color: terverifikasi ? C.hadir : C.sakit,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TombolAksi(
                          label: 'Tolak',
                          jenis: JenisTombol.teks,
                          style: TextButton.styleFrom(foregroundColor: C.alpha),
                          onPressed: _sibuk ? null : () => _tolak(id, nama),
                        ),
                        const SizedBox(width: 8),
                        TombolAksi(
                          label: 'Setujui',
                          // Email belum terbukti milik pendaftar.
                          onPressed: _sibuk || !terverifikasi
                              ? null
                              : () => _ubah(id, {
                                  'aktif': true,
                                }, '$nama disetujui.'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
