// Data contoh untuk prototipe. Bukan data siswa sungguhan.

enum Hadir {
  h('Hadir'),
  i('Izin'),
  s('Sakit'),
  a('Alpha');

  const Hadir(this.label);
  final String label;

  /// Huruf yang disimpan di database: H, I, S, A.
  String get kode => name.toUpperCase();
  static Hadir dariKode(String kode) => values.byName(kode.toLowerCase());
}

class Baris {
  Baris(this.nama, [this.id = '', this.urutan = 0]);
  final String id;
  final int urutan;
  String nama;
  Hadir hadir = Hadir.h;
  String skor = '';
  String catatan = '';
}

class Kelas {
  Kelas(this.nama, this.mapel, this.materi, int jumlah, [int mulai = 0])
    : id = '',
      jam = jadwalMingguan[nama]?.$2 ?? '',
      siswa = [
        for (var i = 0; i < jumlah; i++)
          Baris(_nama[(mulai + i) % _nama.length], '', i),
      ];
  Kelas.dari({
    required this.id,
    required this.nama,
    required this.jam,
    required this.mapel,
    required this.materi,
    required this.siswa,
  });
  final String id;
  final String nama;
  String jam;
  final String mapel;
  final String materi;
  final List<Baris> siswa;
  bool tersimpan = false;

  /// Ada isian yang belum ditekan "Simpan semua".
  bool berubah = false;
}

const _nama = [
  'Aisyah Putri',
  'Bima Rizky',
  'Citra Nabila',
  'Dafa Maulana',
  'Elsa Kirana',
  'Fajar Nugraha',
  'Gita Lestari',
  'Hafiz Ramadhan',
  'Intan Permata',
  'Jihan Aulia',
  'Kevin Pratama',
  'Laras Ayu',
  'Muhammad Alif',
  'Nadia Safitri',
  'Oki Setiawan',
  'Putri Amelia',
  'Qori Hasanah',
  'Raka Aditya',
  'Salsa Maharani',
  'Teguh Wibowo',
  'Umi Kalsum',
  'Vino Saputra',
  'Wulan Sari',
  'Yoga Firmansyah',
];

/// Jadwal contoh: hari (1 = Senin) dan jam mulai.
const _tiapHari = [1, 2, 3, 4, 5, 6, 7];
const jadwalMingguan = <String, (List<int>, String)>{
  'Kelas 5 Sore': (_tiapHari, '15.00'),
  'Kelas 8 A': (_tiapHari, '16.30'),
  'Kelas 11 UTBK': (_tiapHari, '18.30'),
  'Kelas 2 Pelangi': ([1], '19.30'),
  'Kelas 7 B': ([2], '19.30'),
  'Private Matematika': ([3, 5], '19.30'),
  'Private Bahasa Inggris': ([4], '19.30'),
  'Private UTBK': ([6], '20.00'),
};

List<Kelas> jadwalContoh() => [
  Kelas('Kelas 5 Sore', 'Matematika', 'Pecahan campuran', 24),
  Kelas('Kelas 8 A', 'IPA', 'Sistem pencernaan', 18),
  Kelas('Kelas 11 UTBK', 'Penalaran', 'Silogisme', 12),
  Kelas('Kelas 1 Ceria', 'Calistung', 'Membaca suku kata', 9, 3),
  Kelas('Kelas 2 Pelangi', 'Tematik', 'Lingkungan sekitar', 11, 7),
  Kelas('Kelas 3 Cendekia', 'Tematik', 'Perkalian dasar', 13, 11),
  Kelas('Kelas 4 Pagi', 'Matematika', 'KPK dan FPB', 15, 2),
  Kelas('Kelas 6 Intensif', 'IPA', 'Tata surya', 17, 9),
  Kelas('Kelas 7 B', 'Bahasa Inggris', 'Simple present', 14, 5),
  Kelas('Kelas 9 A', 'Matematika', 'Persamaan kuadrat', 19, 13),
  Kelas('Kelas 10 IPA', 'Fisika', 'Gerak lurus', 10, 4),
  Kelas('Kelas 12 UTBK', 'Literasi', 'Ide pokok', 16, 8),
  Kelas('Private Matematika', 'Matematika', 'Aljabar dasar', 2, 15),
  Kelas('Private Bahasa Inggris', 'Bahasa Inggris', 'Percakapan harian', 3, 18),
  Kelas('Private UTBK', 'Penalaran', 'Latihan soal', 1, 22),
];

/// Kelas yang dijadwalkan pada satu tanggal, urut jam.
List<Kelas> jadwalPada(DateTime t) => [
  for (final k in semuaKelas)
    if (jadwalMingguan[k.nama]?.$1.contains(t.weekday) ?? false) k,
]..sort((a, b) => a.jam.compareTo(b.jam));

/// Semua kelas, dan yang dijadwalkan hari ini (objek yang sama).
final semuaKelas = jadwalContoh();
final jadwalHariIni = jadwalPada(DateTime.now());

const namaJenjang = ['SD Bawah', 'SD Atas', 'SMP', 'SMA dan SMK', 'Private'];

/// 0 SD bawah, 1 SD atas, 2 SMP, 3 SMA dan SMK, 4 kelas private. Selain
/// private, dibaca dari angka di nama kelas.
int jenjangKelas(Kelas k) {
  if (k.nama.startsWith('Private')) return 4;
  final n = int.tryParse(RegExp(r'\d+').stringMatch(k.nama) ?? '') ?? 1;
  return n <= 3
      ? 0
      : n <= 6
      ? 1
      : n <= 9
      ? 2
      : 3;
}

List<Kelas> kelasDiJenjang(int jenjang) =>
    semuaKelas.where((k) => jenjangKelas(k) == jenjang).toList();

String kunciTanggal(DateTime t) => t.toIso8601String().substring(0, 10);

/// Mis. "Kamis, 3 Desember".
String tanggalPanjang(DateTime t) {
  const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
  const bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${hari[t.weekday - 1]}, ${t.day} ${bulan[t.month - 1]}';
}

/// Aturan ketik nilai: kembalikan (nilai baru, pindah ke siswa berikutnya?).
/// Dua digit langsung pindah, kecuali "10" yang masih bisa menjadi 100.
(String, bool) ketikNilai(String sekarang, String digit) {
  var v = sekarang + digit;
  if (sekarang.length >= 3 || sekarang == '0' || int.parse(v) > 100) v = digit;
  final selesai = v.length == 3 || (v.length == 2 && v != '10');
  return (v, selesai);
}

// ---- Data contoh untuk laporan ----

/// Ambang bawaan: A >= 85, B >= 70, C >= 55, sisanya D.
String predikat(num skor) => skor >= 85
    ? 'A'
    : skor >= 70
    ? 'B'
    : skor >= 55
    ? 'C'
    : 'D';

const namaGuruContoh = 'Fahmi Abdul Mughni S.Pd, M.Pd.';

/// Nama guru yang sedang masuk.
String namaGuru = namaGuruContoh;
const periodeContoh = 'November 2026';

const mapelContoh = [
  ('Matematika', 'Pecahan campuran'),
  ('IPA', 'Gaya dan gerak'),
  ('Bahasa Indonesia', 'Ide pokok paragraf'),
  ('Bahasa Inggris', 'Simple present'),
];

/// Nilai contoh yang tetap (bukan acak) supaya PDF selalu sama.
int nilaiContoh(int siswa, int ke) => 62 + (siswa * 7 + ke * 11) % 37;

Hadir hadirContoh(int siswa, int pertemuan) =>
    switch ((siswa * 5 + pertemuan * 3) % 23) {
      0 => Hadir.i,
      1 => Hadir.s,
      2 => Hadir.a,
      _ => Hadir.h,
    };

// ---- Arsip: biodata, evaluasi, dan pengaturan (data contoh + yang diubah) ----

/// Isi yang diubah pengguna, per kunci. Diisi dari database saat dibuka.
final arsip = <String, Map<String, dynamic>>{};

Map<String, String> _gabung(String kunci, Map<String, String> bawaan) => {
  ...bawaan,
  for (final e in (arsip[kunci] ?? const <String, dynamic>{}).entries)
    e.key: '${e.value}',
};

String kunciBio(Baris s) => 'bio|${s.id.isEmpty ? s.nama : s.id}';
String kunciEvaluasi(Baris s, String periode) =>
    'eval|${s.id.isEmpty ? s.nama : s.id}|$periode';
String kunciSesi(Kelas k, String tanggal) => 'sesi|${k.nama}|$tanggal';

/// Kelas asal seorang siswa (untuk laporan gabungan beberapa kelas).
Kelas kelasDari(Baris s) => semuaKelas.firstWhere(
  (k) => k.siswa.contains(s),
  orElse: () => semuaKelas.first,
);

const statusSiswa = ['Aktif', 'Cuti', 'Lulus'];

Map<String, String> biodata(Baris s) {
  final kelas = kelasDari(s);
  final urut = semuaKelas.indexOf(kelas);
  final n = s.urutan.clamp(0, 99);
  final benih = urut * 31 + n * 7;
  final angkaKelas =
      int.tryParse(RegExp(r'\d+').stringMatch(kelas.nama) ?? '') ?? 9;
  String dua(int v) => v.toString().padLeft(2, '0');
  const kota = ['Bandung', 'Cimahi', 'Sumedang', 'Garut'];
  const wali = ['Budi', 'Sari', 'Agus', 'Dewi', 'Hendra', 'Rina', 'Yusuf'];
  return _gabung(kunciBio(s), {
    'nis': 'TBM-2026-${(urut * 100 + n + 1).toString().padLeft(4, '0')}',
    'jk': n.isEven ? 'P' : 'L',
    'tempatLahir': kota[benih % kota.length],
    'tglLahir':
        '${2020 - angkaKelas}-${dua(benih % 12 + 1)}-${dua(benih % 28 + 1)}',
    'sekolah': angkaKelas <= 6
        ? 'SDN Contoh ${benih % 5 + 1}'
        : angkaKelas <= 9
        ? 'SMPN Contoh ${benih % 4 + 1}'
        : 'SMAN Contoh ${benih % 3 + 1}',
    'kelasFormal': '$angkaKelas',
    'ortu': 'Wali ${wali[benih % wali.length]}',
    // Nomor sengaja tidak mungkin dipakai orang.
    'wa': '0800-0000-${(urut * 100 + n + 1).toString().padLeft(4, '0')}',
    'tglMasuk': '2026-07-${dua(benih % 20 + 1)}',
    'status': benih % 17 == 5 ? 'Cuti' : 'Aktif',
  });
}

/// "2015-03-09" menjadi "9 Mar 2015".
String tanggalPendek(String iso) {
  final t = DateTime.tryParse(iso);
  if (t == null) return iso;
  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${t.day} ${bulan[t.month - 1]} ${t.year}';
}

const periodeEvaluasi = [periodeContoh, 'Semester Ganjil 2026-2027'];

const aspekSikap = [
  ('fokus', 'Konsentrasi dan fokus belajar'),
  ('aktif', 'Keaktifan bertanya dan berdiskusi'),
  ('mandiri', 'Kemandirian mengerjakan latihan'),
  ('disiplin', 'Kedisiplinan waktu'),
];

/// Kolom uraian evaluasi: (kunci, judul, kalimat siap ketuk).
const uraianEvaluasi = [
  (
    'dikuasai',
    'Materi yang sudah dikuasai',
    [
      'Memahami konsep dasar dengan baik.',
      'Teliti saat berhitung.',
      'Mampu menjelaskan ulang materi.',
      'Cepat menyelesaikan latihan rutin.',
    ],
  ),
  (
    'kurang',
    'Materi yang perlu pendalaman',
    [
      'Soal cerita dua langkah.',
      'Ketelitian membaca soal.',
      'Hafalan rumus.',
      'Pengerjaan soal tingkat lanjut.',
    ],
  ),
  (
    'saran',
    'Rekomendasi untuk orang tua',
    [
      'Dampingi latihan 15 menit, tiga kali seminggu.',
      'Minta anak menjelaskan cara mengerjakannya.',
      'Pastikan PR dikerjakan sebelum pertemuan.',
      'Beri waktu istirahat yang cukup.',
    ],
  ),
];

Map<String, String> evaluasi(Baris s, String periode) {
  final n = kelasDari(s).siswa.indexOf(s).clamp(0, 99);
  return _gabung(kunciEvaluasi(s, periode), {
    for (final (i, (kunci, _)) in aspekSikap.indexed)
      kunci: '${3 + (n + i) % 3}',
    'dikuasai': 'Operasi hitung dasar dan latihan rutin.',
    'kurang': 'Soal cerita dua langkah.',
    'saran': 'Dampingi latihan 15 menit, tiga kali seminggu. Minta anak menjelaskan caranya.',
  });
}

Map<String, String> pengaturan() => _gabung('pengaturan', {
  'lembaga': 'The Bil Math',
  'alamat': 'Perumahan Sukajaya RT 04 RW 04 Desa Kasomalang Kulon',
  'kontak': '0800-0000-0000',
  'pimpinan': 'Bunda Malik',
});

const daftarMapel = [
  'Matematika',
  'IPA',
  'IPS',
  'Bahasa Indonesia',
  'Bahasa Inggris',
  'Calistung',
  'Tematik',
  'Fisika',
  'Penalaran',
  'Literasi',
];
