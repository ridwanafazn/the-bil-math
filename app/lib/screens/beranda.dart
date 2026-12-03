import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../auth.dart';
import '../data.dart';
import '../theme.dart';
import '../ui.dart';
import 'input.dart';
import 'kelas.dart';
import 'pengaturan.dart';
import 'persetujuan.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  Future<void> _buka(Widget layar) async {
    await buka<void>(context, layar);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final berikutnya = jadwalHariIni.where((k) => !k.tersimpan).firstOrNull;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Kepala(onAkun: _buka),
          const SizedBox(height: 14),
          _Berikutnya(kelas: berikutnya, onIsi: (k) => _buka(InputHarian(k))),
          const JudulSeksi('Jadwal hari ini'),
          Grup(
            children: [
              for (final k in jadwalHariIni)
                _BarisJadwal(k, () => _buka(InputHarian(k))),
            ],
          ),
          const JudulSeksi('Jenjang'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                for (final baris in const [
                  [0, 1],
                  [2, 3],
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        for (final j in baris) ...[
                          if (j.isOdd) const SizedBox(width: 10),
                          Expanded(
                            child: _Jenjang(
                              j,
                              () => _buka(DataSiswa(jenjang: j)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Grup(
            children: [
              Sel(
                judul: 'Data siswa',
                keterangan: 'Buku induk, cari nama atau NIS',
                onTap: () => _buka(const DataSiswa()),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Prototipe dengan data contoh.',
              textAlign: TextAlign.center,
              style: TextStyle(color: C.muted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bidang biru di atas: identitas, sapaan, dan tiga angka.
class _Kepala extends StatelessWidget {
  const _Kepala({required this.onAkun});
  final Future<void> Function(Widget) onAkun;

  @override
  Widget build(BuildContext context) {
    final aktif = [
      for (final k in semuaKelas)
        for (final s in k.siswa)
          if (biodata(s)['status'] == 'Aktif') s,
    ].length;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: ColoredBox(
        color: C.primary,
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -20,
              child: ExcludeSemantics(
                child: CustomPaint(
                  size: const Size.square(240),
                  painter: TandaPainter(
                    batang: Color.lerp(C.primary, Colors.white, .08)!,
                    cincin: Color.lerp(C.primary, Colors.white, .08)!,
                    isi: .95,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 10,
                14,
                18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Logo(ukuran: 32),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'The Bil Math',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Icon(
                        LucideIcons.smartphone,
                        size: 14,
                        color: C.onPrimarySoft,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Di HP saja',
                        style: TextStyle(color: C.onPrimarySoft, fontSize: 11),
                      ),
                      const SizedBox(width: 4),
                      _Akun(namaGuru, onAkun),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tanggalPanjang(DateTime.now()),
                    style: const TextStyle(
                      color: C.onPrimarySoft,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    namaGuru,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _angka('${jadwalHariIni.length}', 'kelas hari ini'),
                      _angka('${semuaKelas.length}', 'total kelas'),
                      _angka('$aktif', 'siswa aktif'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _angka(String nilai, String label) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nilai,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            height: 1.1,
            fontWeight: FontWeight.w800,
            fontFeatures: tabular,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: C.onPrimarySoft, fontSize: 11),
        ),
      ],
    ),
  );
}

class _Akun extends StatelessWidget {
  const _Akun(this.nama, this.onBuka);
  final String nama;
  final Future<void> Function(Widget) onBuka;

  String get _inisial => nama
      .split(RegExp(r'[ @.,]+'))
      .where((k) => k.isNotEmpty)
      .take(2)
      .map((k) => k[0])
      .join()
      .toUpperCase();

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Akun',
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: C.surface,
      builder: (sheet) {
        void ke(Widget layar) {
          Navigator.pop(sheet);
          onBuka(layar);
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  !supabaseSiap
                      ? 'Mode data contoh'
                      : adalahAdmin.value
                      ? 'Admin'
                      : 'Guru',
                  style: const TextStyle(color: C.muted, fontSize: 12),
                ),
                const SizedBox(height: 16),
                // Persetujuan butuh server; kop surat bisa dicoba di mode contoh.
                if (adalahAdmin.value) ...[
                  TombolAksi(
                    label: 'Persetujuan akun',
                    icon: LucideIcons.userCheck,
                    onPressed: () => ke(const Persetujuan()),
                  ),
                  const SizedBox(height: 8),
                ],
                if (adalahAdmin.value || !supabaseSiap) ...[
                  TombolAksi(
                    label: 'Kop surat laporan',
                    icon: LucideIcons.fileText,
                    jenis: JenisTombol.garis,
                    onPressed: () => ke(const KopSurat()),
                  ),
                  const SizedBox(height: 8),
                ],
                TombolAksi(
                  label: 'Keluar',
                  icon: LucideIcons.logOut,
                  jenis: JenisTombol.garis,
                  style: OutlinedButton.styleFrom(foregroundColor: C.alpha),
                  onPressed: () {
                    Navigator.pop(sheet);
                    keluar();
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
    icon: CircleAvatar(
      radius: 16,
      backgroundColor: C.card,
      child: Text(
        _inisial,
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          color: C.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// Kelas berikutnya yang belum diisi.
class _Berikutnya extends StatelessWidget {
  const _Berikutnya({required this.kelas, required this.onIsi});
  final Kelas? kelas;
  final ValueChanged<Kelas> onIsi;

  @override
  Widget build(BuildContext context) {
    final k = kelas;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: C.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: C.ink.withValues(alpha: .08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              k?.nama ?? 'Semua kelas hari ini sudah diisi',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            if (k != null) ...[
              Text(
                'Pukul ${k.jam} · ${k.mapel} · ${k.siswa.length} siswa',
                style: const TextStyle(color: C.muted, fontSize: 12),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TombolAksi(
                  label: 'Isi absensi dan nilai',
                  icon: LucideIcons.squarePen,
                  onPressed: () => onIsi(k),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Jenjang extends StatelessWidget {
  const _Jenjang(this.jenjang, this.onTap);
  final int jenjang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final kelas = kelasDiJenjang(jenjang);
    final siswa = kelas.fold(0, (n, k) => n + k.siswa.length);
    const ikon = [
      LucideIcons.blocks,
      LucideIcons.bookOpen,
      LucideIcons.school,
      LucideIcons.graduationCap,
    ];
    return Tekan(
      child: Material(
        color: C.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: C.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: C.tint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(ikon[jenjang], size: 18, color: C.primary),
                ),
                const SizedBox(height: 10),
                Text(
                  namaJenjang[jenjang],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${kelas.length} kelas · $siswa siswa',
                  style: const TextStyle(color: C.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarisJadwal extends StatelessWidget {
  const _BarisJadwal(this.k, this.onTap);
  final Kelas k;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hadir = k.siswa.where((s) => s.hadir == Hadir.h).length;
    final (ikon, status) = k.berubah
        ? (LucideIcons.penLine, 'Belum disimpan')
        : k.tersimpan
        ? (LucideIcons.check, '$hadir/${k.siswa.length} hadir')
        : (LucideIcons.clock, 'Belum diisi');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Text(
                k.jam,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFeatures: tabular,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    k.nama,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    k.mapel,
                    style: const TextStyle(color: C.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: k.tersimpan && !k.berubah ? C.tint : C.fill,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(ikon, size: 14, color: C.ink),
                  const SizedBox(width: 4),
                  Text(
                    status,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
