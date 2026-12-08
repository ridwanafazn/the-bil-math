import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback, Uint8List;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:printing/printing.dart';

import '../data.dart';
import '../pdf/laporan.dart';
import '../theme.dart';
import '../ui.dart';

class Cetak extends StatefulWidget {
  const Cetak({super.key});

  @override
  State<Cetak> createState() => _CetakState();
}

class _CetakState extends State<Cetak> {
  Laporan jenis = Laporan.rapor;
  Kelas kelas = semuaKelas.firstOrNull ?? Kelas('', '', '', 0);
  int siswa = 0;
  String periode = periodeContoh;
  // Buku induk: 0 kelas ini, 1 satu jenjang, 2 semua siswa.
  int cakupan = 0;

  /// Pratinjau yang diminta lewat ikon mata. Menggambar PDF itu berat, jadi
  /// begitu pilihan atau datanya berubah, ikon mata muncul lagi.
  Object? _dilihat;
  bool _sibuk = false;

  /// Siswa terpilih. Daftar bisa menyusut setelah ada yang dihapus.
  int get _no =>
      kelas.siswa.isEmpty ? 0 : siswa.clamp(0, kelas.siswa.length - 1);
  Baris? get _siswa =>
      jenis.perSiswa && kelas.siswa.isNotEmpty ? kelas.siswa[_no] : null;

  /// Tidak ada siswa untuk dicetak: kelas baru dari admin belum berisi siswa.
  bool get _tanpaSiswa =>
      (jenis.perSiswa ? kelas.siswa : _sasaran.siswa).isEmpty;

  /// Kelas yang dicetak. Buku induk bisa menggabungkan beberapa kelas.
  Kelas get _sasaran {
    if (jenis != Laporan.induk || cakupan == 0) return kelas;
    final j = jenjangKelas(kelas);
    final isi = cakupan == 1 ? kelasDiJenjang(j) : semuaKelas;
    return Kelas.dari(
      id: '',
      nama: cakupan == 1 ? namaJenjang[j] : 'Semua siswa',
      jam: '',
      mapel: '',
      materi: '',
      siswa: [for (final k in isi) ...k.siswa],
    );
  }

  Future<Uint8List> _pdf(Laporan j, Kelas k, Baris? s) =>
      buatPdf(j, k, siswa: s, periode: periode);

  /// Jalankan satu aksi PDF: tombol terkunci selama proses, galat dijelaskan.
  Future<void> _jalankan(Future<void> Function() aksi) async {
    setState(() => _sibuk = true);
    try {
      await aksi();
    } catch (e) {
      debugPrint('$e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF tidak bisa dibuka. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _bagikan() => _jalankan(() async {
    final s = _siswa;
    final k = _sasaran;
    await Printing.sharePdf(
      bytes: await _pdf(jenis, k, s),
      filename: namaFile(jenis, k, siswa: s),
    );
  });

  Future<void> _cetak({bool sekelas = false}) => _jalankan(() async {
    final s = sekelas ? null : _siswa;
    final j = jenis;
    final k = _sasaran;
    await Printing.layoutPdf(
      name: namaFile(j, k, siswa: s),
      onLayout: (_) => _pdf(j, k, s),
    );
  });

  @override
  Widget build(BuildContext context) {
    if (semuaKelas.isEmpty) {
      return const Column(
        children: [
          JudulBesar('Cetak'),
          Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada kelas. Buat kelas lewat Profil, lalu Kelola '
                  'kelas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.muted, fontSize: 12, height: 1.5),
                ),
              ),
            ),
          ),
        ],
      );
    }
    // Setelah sinkron, daftar kelas dibaca ulang: ambil objek yang baru.
    kelas = semuaKelas.firstWhere(
      // Id, bukan nama: dua guru boleh punya kelas bernama sama, dan admin
      // melihat keduanya. Kelas contoh belum punya id.
      (k) => k.id.isEmpty ? k.nama == kelas.nama : k.id == kelas.id,
      orElse: () => semuaKelas.first,
    );
    // Semua yang memengaruhi isi PDF.
    final isiPdf = (
      jenis,
      kelas.nama,
      _siswa?.nama,
      periode,
      cakupan,
      arsip.toString().hashCode,
      Object.hashAll([for (final s in kelas.siswa) s.nama]),
      namaGuru,
    );
    return Column(
      children: [
        const JudulBesar('Cetak'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: CupertinoSlidingSegmentedControl<Laporan>(
              groupValue: jenis,
              backgroundColor: C.fill,
              onValueChanged: (v) => setState(() => jenis = v!),
              children: {
                for (final l in Laporan.values)
                  l: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l.singkat,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Grup(
          children: [
            Sel(
              judul: 'Kelas',
              nilai: kelas.nama,
              onTap: () async {
                final k = await pilihDariDaftar(
                  context,
                  'Pilih kelas',
                  semuaKelas,
                  (k) => k.nama,
                  kelas,
                );
                if (k != null) {
                  setState(() {
                    kelas = k;
                    siswa = 0;
                  });
                }
              },
            ),
            if (jenis.perSiswa)
              Sel(
                judul: 'Siswa',
                nilai: kelas.siswa.isEmpty
                    ? 'Belum ada siswa'
                    : kelas.siswa[_no].nama,
                onTap: kelas.siswa.isEmpty
                    ? null
                    : () async {
                        final s = await pilihDariDaftar(
                          context,
                          'Pilih siswa',
                          kelas.siswa,
                          (s) => s.nama,
                          kelas.siswa[_no],
                        );
                        if (s != null) {
                          setState(() => siswa = kelas.siswa.indexOf(s));
                        }
                      },
              ),
            if (jenis == Laporan.perkembangan)
              Sel(
                judul: 'Periode',
                nilai: periode,
                onTap: () async {
                  final p = await pilihDariDaftar(
                    context,
                    'Pilih periode',
                    periodeEvaluasi,
                    (p) => p,
                    periode,
                  );
                  if (p != null) setState(() => periode = p);
                },
              ),
            if (jenis == Laporan.induk)
              Sel(
                judul: 'Cakupan',
                nilai: const [
                  'Kelas ini',
                  'Satu jenjang',
                  'Semua siswa',
                ][cakupan],
                onTap: () async {
                  final p = await pilihDariDaftar(
                    context,
                    'Cakupan buku induk',
                    const [0, 1, 2],
                    (i) =>
                        const ['Kelas ini', 'Satu jenjang', 'Semua siswa'][i],
                    cakupan,
                  );
                  if (p != null) setState(() => cakupan = p);
                },
              ),
          ],
        ),
        Expanded(
          child: _tanpaSiswa
              ? const Center(
                  child: Text(
                    'Kelas ini belum punya siswa.',
                    style: TextStyle(color: C.muted, fontSize: 12),
                  ),
                )
              : _dilihat == isiPdf
              ? PdfPreview(
                  key: ValueKey(isiPdf),
                  build: (_) => _pdf(jenis, _sasaran, _siswa),
                  useActions: false,
                  padding: const EdgeInsets.all(12),
                  scrollViewDecoration: const BoxDecoration(color: C.surface),
                  pdfPreviewPageDecoration: BoxDecoration(
                    color: C.card,
                    boxShadow: [
                      BoxShadow(
                        color: C.ink.withValues(alpha: .14),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  loadingWidget: const CupertinoActivityIndicator(radius: 14),
                  onError: (_, _) => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Pratinjau tidak tampil. Bagikan dan Cetak tetap bisa dipakai.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: C.muted),
                    ),
                  ),
                )
              : _Intip(() => setState(() => _dilihat = isiPdf)),
        ),
        Container(
          // Di atas navigasi melayang, tanpa bidang yang menempel ke tepi.
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            MediaQuery.paddingOf(context).bottom + 10,
          ),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: TombolAksi(
                  label: jenis.perSiswa ? 'Kirim ke orang tua' : 'Bagikan PDF',
                  icon: LucideIcons.share,
                  onPressed: _sibuk || _tanpaSiswa ? null : _bagikan,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _Kedua(
                      LucideIcons.printer,
                      'Cetak',
                      _sibuk || _tanpaSiswa ? null : _cetak,
                    ),
                  ),
                  if (jenis.perSiswa) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Kedua(
                        LucideIcons.files,
                        'Cetak sekelas',
                        _sibuk || _tanpaSiswa
                            ? null
                            : () => _cetak(sekelas: true),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pengganti pratinjau sampai diminta.
class _Intip extends StatelessWidget {
  const _Intip(this.onLihat);
  final VoidCallback onLihat;

  @override
  Widget build(BuildContext context) => Center(
    // Layar pendek atau huruf besar: boleh digulir, tidak meluap.
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tekan(
            child: IconButton.filled(
              tooltip: 'Lihat pratinjau',
              onPressed: () {
                HapticFeedback.lightImpact();
                onLihat();
              },
              iconSize: 28,
              style: IconButton.styleFrom(
                backgroundColor: C.tint,
                foregroundColor: C.primaryDeep,
                minimumSize: const Size.square(64),
              ),
              icon: const Icon(LucideIcons.eye),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Lihat pratinjau',
            style: TextStyle(color: C.muted, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class _Kedua extends StatelessWidget {
  const _Kedua(this.icon, this.label, this.onPressed);
  final IconData icon;
  final String label;
  final Future<void> Function()? onPressed;

  @override
  Widget build(BuildContext context) => TombolAksi(
    label: label,
    icon: icon,
    style: FilledButton.styleFrom(
      backgroundColor: C.tint,
      foregroundColor: C.primaryDeep,
      // Dua tombol berdampingan: jarak tepi dirapatkan supaya label muat.
      padding: const EdgeInsets.symmetric(horizontal: 10),
    ),
    onPressed: onPressed,
  );
}
