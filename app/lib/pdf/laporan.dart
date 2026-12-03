/// Empat laporan A4. Figtree ditanam di berkas.
library;

import 'package:flutter/services.dart' show Uint8List, rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data.dart';

enum Laporan {
  rapor('Rapor', 'RAPOR HASIL BELAJAR', true),
  perkembangan('Evaluasi', 'LAPORAN PERKEMBANGAN BELAJAR', true),
  kehadiran('Hadir', 'REKAP KEHADIRAN', false),
  induk('Induk', 'BUKU INDUK SISWA', false);

  const Laporan(this.singkat, this.judul, this.perSiswa);
  final String singkat;
  final String judul;
  final bool perSiswa;
}

const _utama = PdfColor.fromInt(0xFF2F4BD8);
const _tint = PdfColor.fromInt(0xFFEEF1FF);
const _tinta = PdfColor.fromInt(0xFF101828);
const _redup = PdfColor.fromInt(0xFF5B657A);
const _garis = PdfColor.fromInt(0xFFCFD6E2);
const _margin = 15 * PdfPageFormat.mm;

String namaFile(Laporan jenis, Kelas kelas, {Baris? siswa}) {
  final siapa = (siswa?.nama ?? kelas.nama).replaceAll(' ', '-');
  return '${jenis.singkat}_${siapa}_2026-11.pdf';
}

/// [siswa] diisi untuk laporan satu siswa. Kalau null pada laporan per siswa,
/// hasilnya satu berkas berisi semua siswa di kelas (cetak sekelas).
Future<pw.Font> _font(String berat) async =>
    pw.Font.ttf(await rootBundle.load('assets/fonts/Figtree-$berat.ttf'));

Future<Uint8List> buatPdf(
  Laporan jenis,
  Kelas kelas, {
  Baris? siswa,
  String periode = periodeContoh,
}) async {
  final doc = pw.Document(
    title: '${jenis.judul} ${siswa?.nama ?? kelas.nama}',
    author: 'The Bil Math',
    theme:
        pw.ThemeData.withFont(
          base: await _font('Regular'),
          bold: await _font('Bold'),
        ).copyWith(
          defaultTextStyle: const pw.TextStyle(fontSize: 10, color: _tinta),
        ),
  );
  final daftar = siswa != null ? [siswa] : kelas.siswa;
  switch (jenis) {
    case Laporan.rapor:
      for (final s in daftar) {
        doc.addPage(_halaman(jenis, periode, (c) => _rapor(kelas, s)));
      }
    case Laporan.perkembangan:
      for (final s in daftar) {
        doc.addPage(
          _halaman(jenis, periode, (c) => _perkembangan(kelas, s, periode)),
        );
      }
    case Laporan.kehadiran:
      doc.addPage(
        _halaman(jenis, periode, (c) => _kehadiran(kelas), mendatar: true),
      );
    case Laporan.induk:
      doc.addPage(
        _halaman(jenis, periode, (c) => _induk(kelas), mendatar: true),
      );
  }
  return doc.save();
}

pw.Page _halaman(
  Laporan jenis,
  String periode,
  List<pw.Widget> Function(pw.Context) isi, {
  bool mendatar = false,
}) => pw.MultiPage(
  pageFormat: mendatar ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
  margin: const pw.EdgeInsets.all(_margin),
  header: (c) => c.pageNumber == 1 ? _kop(jenis.judul, periode) : pw.SizedBox(),
  footer: (c) => pw.Container(
    margin: const pw.EdgeInsets.only(top: 12),
    padding: const pw.EdgeInsets.only(top: 6),
    decoration: const pw.BoxDecoration(
      border: pw.Border(top: pw.BorderSide(color: _garis)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Data contoh, bukan data siswa sesungguhnya',
          style: const pw.TextStyle(fontSize: 8, color: _redup),
        ),
        pw.Text(
          'Halaman ${c.pageNumber} dari ${c.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: _redup),
        ),
      ],
    ),
  ),
  build: isi,
);

/// Tanda yang sama dengan ikon aplikasi (kanvas 108).
const _logo =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108">'
    '<circle cx="54" cy="54" r="54" fill="#EEF1FF"/>'
    '<g transform="translate(54 54) scale(1.2) translate(-54 -53.75)">'
    '<line x1="40.5" y1="32" x2="40.5" y2="62" stroke="#101828" '
    'stroke-width="11" stroke-linecap="round"/>'
    '<circle cx="54" cy="62" r="13.5" fill="none" stroke="#2F4BD8" '
    'stroke-width="11"/></g></svg>';

pw.Widget _kop(String judul, String periode) => pw.Column(
  children: [
    pw.Row(
      children: [
        pw.SvgImage(svg: _logo, width: 44, height: 44),
        pw.SizedBox(width: 12),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              pengaturan()['lembaga']!.toUpperCase(),
              style: pw.TextStyle(
                fontSize: 19,
                fontWeight: pw.FontWeight.bold,
                color: _utama,
              ),
            ),
            for (final kunci in const ['alamat', 'kontak'])
              pw.Text(
                pengaturan()[kunci]!,
                style: const pw.TextStyle(fontSize: 9, color: _redup),
              ),
          ],
        ),
      ],
    ),
    pw.Container(
      height: 2,
      color: _utama,
      margin: const pw.EdgeInsets.only(top: 10, bottom: 14),
    ),
    pw.Text(
      judul,
      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
    ),
    pw.SizedBox(height: 3),
    pw.Text('Periode $periode', style: const pw.TextStyle(color: _redup)),
    pw.SizedBox(height: 16),
  ],
);

pw.Widget _identitas(Kelas kelas, Baris s) {
  final bio = biodata(s);
  pw.Widget baris(String label, String isi) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      children: [
        pw.SizedBox(
          width: 62,
          child: pw.Text(label, style: const pw.TextStyle(color: _redup)),
        ),
        pw.Text(isi, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      ],
    ),
  );
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        child: pw.Column(
          children: [baris('Nama', s.nama), baris('Kelas', kelas.nama)],
        ),
      ),
      pw.Expanded(
        child: pw.Column(
          children: [
            baris('NIS', bio['nis']!),
            baris('Sekolah', bio['sekolah']!),
          ],
        ),
      ),
    ],
  );
}

pw.Widget _subjudul(String teks) => pw.Padding(
  padding: const pw.EdgeInsets.only(top: 14, bottom: 7),
  child: pw.Text(
    teks,
    style: pw.TextStyle(
      fontSize: 11,
      fontWeight: pw.FontWeight.bold,
      color: _utama,
    ),
  ),
);

pw.Widget _tabel(
  List<String> kepala,
  List<List<String>> isi, {
  Map<int, pw.TableColumnWidth>? lebar,
  Set<int> tengah = const {},
  double ukuran = 9.5,
}) => pw.TableHelper.fromTextArray(
  headers: kepala,
  data: isi,
  columnWidths: lebar,
  border: const pw.TableBorder(
    horizontalInside: pw.BorderSide(color: _garis, width: .6),
    bottom: pw.BorderSide(color: _garis, width: .6),
  ),
  headerDecoration: const pw.BoxDecoration(color: _tint),
  headerStyle: pw.TextStyle(fontSize: ukuran, fontWeight: pw.FontWeight.bold),
  cellStyle: pw.TextStyle(fontSize: ukuran),
  cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 6),
  cellAlignments: {for (final i in tengah) i: pw.Alignment.center},
  headerAlignments: {
    for (var i = 0; i < kepala.length; i++)
      i: tengah.contains(i) ? pw.Alignment.center : pw.Alignment.centerLeft,
  },
);

pw.Widget _angka(String label, String nilai) => pw.Expanded(
  child: pw.Container(
    margin: const pw.EdgeInsets.only(right: 8),
    padding: const pw.EdgeInsets.symmetric(vertical: 9),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _garis),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
    ),
    child: pw.Column(
      children: [
        pw.Text(
          nilai,
          style: pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(label, style: const pw.TextStyle(fontSize: 8.5, color: _redup)),
      ],
    ),
  ),
);

pw.Widget _tandaTangan() {
  pw.Widget kolom(String jabatan, String nama) => pw.Column(
    children: [
      pw.Text(jabatan),
      pw.SizedBox(height: 40),
      pw.Container(width: 180, height: .8, color: _tinta),
      pw.SizedBox(height: 4),
      pw.Text(nama),
    ],
  );
  return pw.Padding(
    padding: const pw.EdgeInsets.only(top: 18),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        kolom('Pimpinan', pengaturan()['pimpinan']!),
        kolom('Guru', namaGuru),
      ],
    ),
  );
}

List<pw.Widget> _rapor(Kelas kelas, Baris s) {
  final no = kelas.siswa.indexOf(s);
  final isi = <List<String>>[];
  for (final (i, (mapel, materi)) in mapelContoh.indexed) {
    final nilai = nilaiContoh(no, i);
    final rata =
        [for (var n = 0; n < kelas.siswa.length; n++) nilaiContoh(n, i)]
            .reduce((a, b) => a + b) /
        kelas.siswa.length;
    isi.add([
      '${i + 1}',
      mapel,
      materi,
      '$nilai',
      predikat(nilai),
      rata.toStringAsFixed(0),
    ]);
  }
  final tren = [for (var m = 0; m < 4; m++) nilaiContoh(no, m + 2)];
  final hadir = [for (var p = 0; p < 12; p++) hadirContoh(no, p)];
  int n(Hadir h) => hadir.where((x) => x == h).length;

  return [
    _identitas(kelas, s),
    _subjudul('Nilai'),
    _tabel(
      ['No', 'Mata pelajaran', 'Materi', 'Nilai', 'Predikat', 'Rata kelas'],
      isi,
      lebar: const {
        0: pw.FixedColumnWidth(26),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(3.4),
        3: pw.FixedColumnWidth(42),
        4: pw.FixedColumnWidth(50),
        5: pw.FixedColumnWidth(58),
      },
      tengah: const {0, 3, 4, 5},
    ),
    pw.SizedBox(height: 4),
    pw.Text(
      'Predikat: A 85-100, B 70-84, C 55-69, D di bawah 55',
      style: const pw.TextStyle(fontSize: 8, color: _redup),
    ),
    _subjudul('Perkembangan nilai per minggu'),
    pw.SizedBox(
      height: 100,
      child: pw.Chart(
        grid: pw.CartesianGrid(
          xAxis: pw.FixedAxis.fromStrings(
            ['Minggu 1', 'Minggu 2', 'Minggu 3', 'Minggu 4'],
            marginStart: 30,
            marginEnd: 30,
          ),
          yAxis: pw.FixedAxis(
            [0, 25, 50, 75, 100],
            divisions: true,
            divisionsColor: _garis,
          ),
        ),
        datasets: [
          pw.LineDataSet(
            color: _utama,
            lineWidth: 2,
            pointSize: 3,
            drawSurface: false,
            data: [
              for (final (i, v) in tren.indexed)
                pw.PointChartValue(i.toDouble(), v.toDouble()),
            ],
          ),
        ],
      ),
    ),
    _subjudul('Kehadiran 12 pertemuan'),
    pw.Row(
      children: [
        _angka('Hadir', '${n(Hadir.h)}'),
        _angka('Izin', '${n(Hadir.i)}'),
        _angka('Sakit', '${n(Hadir.s)}'),
        _angka('Alpha', '${n(Hadir.a)}'),
        _angka('Persentase', '${(n(Hadir.h) * 100 / 12).round()}%'),
      ],
    ),
    _subjudul('Catatan guru'),
    pw.Text(evaluasi(s, periodeContoh)['saran']!),
    _tandaTangan(),
  ];
}

List<pw.Widget> _perkembangan(Kelas kelas, Baris s, String periode) {
  final isian = evaluasi(s, periode);
  pw.Widget skala(int nilai) => pw.Row(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        pw.Container(
          width: 13,
          height: 13,
          margin: const pw.EdgeInsets.only(left: 5),
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            color: i <= nilai ? _utama : PdfColors.white,
            border: pw.Border.all(color: _utama),
          ),
        ),
      pw.SizedBox(
        width: 52,
        child: pw.Text('$nilai dari 5', textAlign: pw.TextAlign.right),
      ),
    ],
  );
  pw.Widget kotak(String judul, String isi) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      _subjudul(judul),
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _garis),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        ),
        child: pw.Text(isi, style: const pw.TextStyle(lineSpacing: 3)),
      ),
    ],
  );
  return [
    _identitas(kelas, s),
    _subjudul('Sikap belajar'),
    for (final (kunci, nama) in aspekSikap)
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 8),
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(color: _garis)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [pw.Text(nama), skala(int.parse(isian[kunci]!))],
        ),
      ),
    for (final (kunci, judul, _) in uraianEvaluasi) kotak(judul, isian[kunci]!),
    _tandaTangan(),
  ];
}

List<pw.Widget> _kehadiran(Kelas kelas) {
  const tanggal = [
    '2',
    '4',
    '6',
    '9',
    '11',
    '13',
    '16',
    '18',
    '20',
    '23',
    '25',
    '27',
  ];
  const huruf = {Hadir.h: 'H', Hadir.i: 'I', Hadir.s: 'S', Hadir.a: 'A'};
  return [
    pw.Text(
      'Kelas: ${kelas.nama}    Pertemuan: ${tanggal.length}',
      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
    ),
    pw.SizedBox(height: 10),
    _tabel(
      ['No', 'Nama siswa', ...tanggal, 'H', 'I', 'S', 'A', '%'],
      [
        for (final (no, s) in kelas.siswa.indexed)
          () {
            final h = [
              for (var p = 0; p < tanggal.length; p++) hadirContoh(no, p),
            ];
            int n(Hadir x) => h.where((e) => e == x).length;
            return [
              '${no + 1}',
              s.nama,
              for (final x in h) huruf[x]!,
              for (final x in Hadir.values) '${n(x)}',
              '${(n(Hadir.h) * 100 / tanggal.length).round()}',
            ];
          }(),
      ],
      lebar: {
        0: const pw.FixedColumnWidth(24),
        1: const pw.FlexColumnWidth(1),
        for (var i = 2; i < 2 + tanggal.length + 4; i++)
          i: const pw.FixedColumnWidth(24),
        2 + tanggal.length + 4: const pw.FixedColumnWidth(30),
      },
      tengah: {0, for (var i = 2; i < 2 + tanggal.length + 5; i++) i},
      ukuran: 8.5,
    ),
    pw.SizedBox(height: 8),
    pw.Text(
      'H = Hadir, I = Izin, S = Sakit, A = Alpha',
      style: const pw.TextStyle(fontSize: 8, color: _redup),
    ),
  ];
}

List<pw.Widget> _induk(Kelas kelas) => [
  pw.Text(
    'Kelas: ${kelas.nama}    Jumlah siswa: ${kelas.siswa.length}',
    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
  ),
  pw.SizedBox(height: 10),
  _tabel(
    [
      'No',
      'NIS',
      'Nama lengkap',
      'L/P',
      'Tempat, tgl lahir',
      'Asal sekolah',
      'Kls',
      'Orang tua',
      'No. WA',
      'Masuk',
      'Status',
    ],
    [
      for (final (i, s) in kelas.siswa.indexed)
        () {
          final b = biodata(s);
          return [
            '${i + 1}',
            b['nis']!,
            s.nama,
            b['jk']!,
            '${b['tempatLahir']}, ${tanggalPendek(b['tglLahir']!)}',
            b['sekolah']!,
            b['kelasFormal']!,
            b['ortu']!,
            b['wa']!,
            tanggalPendek(b['tglMasuk']!),
            b['status']!,
          ];
        }(),
    ],
    tengah: const {0, 3, 6},
    ukuran: 7.5,
  ),
];
