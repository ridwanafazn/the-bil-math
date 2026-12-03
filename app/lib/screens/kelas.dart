import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data.dart';
import '../theme.dart';
import '../ui.dart';
import 'input.dart';
import 'siswa.dart';

/// Data induk: daftar kelas per jenjang, atau cari siswa lewat nama / NIS.
class DataSiswa extends StatefulWidget {
  const DataSiswa({super.key, this.jenjang});

  /// Null = semua jenjang.
  final int? jenjang;

  @override
  State<DataSiswa> createState() => _DataSiswaState();
}

class _DataSiswaState extends State<DataSiswa> {
  late int _jenjang = widget.jenjang ?? -1;
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    int tingkat(Kelas k) =>
        int.tryParse(RegExp(r'\d+').stringMatch(k.nama) ?? '') ?? 99;
    final kelas = [...(_jenjang < 0 ? semuaKelas : kelasDiJenjang(_jenjang))]
      ..sort((a, b) => tingkat(a).compareTo(tingkat(b)));
    final kata = _cari.trim().toLowerCase();
    final hasil = kata.isEmpty
        ? const <(Kelas, Baris)>[]
        : [
            for (final k in kelas)
              for (final s in k.siswa)
                if (s.nama.toLowerCase().contains(kata) ||
                    biodata(s)['nis']!.toLowerCase().contains(kata))
                  (k, s),
          ];
    return Scaffold(
      appBar: barJudul(context, 'Data siswa'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _cari = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama atau NIS',
                    fillColor: C.card,
                    prefixIcon: Icon(LucideIcons.search, size: 18),
                  ),
                ),
                const SizedBox(height: 10),
                Segmen<int>(
                  nilai: _jenjang,
                  pilihan: const {
                    -1: 'Semua',
                    0: 'SD 1-3',
                    1: 'SD 4-6',
                    2: 'SMP',
                    3: 'SMA',
                    4: 'Private',
                  },
                  onUbah: (v) => setState(() => _jenjang = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: kata.isNotEmpty
                ? hasil.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada siswa yang cocok.',
                            style: TextStyle(color: C.muted, fontSize: 12),
                          ),
                        )
                      : ListView.separated(
                          itemCount: hasil.length,
                          separatorBuilder: (_, _) => const Divider(indent: 68),
                          itemBuilder: (context, i) {
                            final (k, s) = hasil[i];
                            return BarisData(
                              siswa: s,
                              keterangan: '${biodata(s)['nis']} · ${k.nama}',
                              onTap: () async {
                                await buka<void>(context, FormSiswa(k, s));
                                setState(() {});
                              },
                            );
                          },
                        )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 20),
                    children: [
                      Grup(
                        children: [
                          for (final k in kelas)
                            Sel(
                              judul: k.nama,
                              keterangan:
                                  '${namaJenjang[jenjangKelas(k)]} · ${k.mapel}',
                              nilai: '${k.siswa.length} siswa',
                              onTap: () async {
                                await buka<void>(context, DaftarSiswa(k));
                                setState(() {});
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Dua tombol bersebelahan: jarak samping diperkecil agar teksnya utuh.
const _rapat = ButtonStyle(
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
);

class DaftarSiswa extends StatefulWidget {
  const DaftarSiswa(this.kelas, {super.key});
  final Kelas kelas;

  @override
  State<DaftarSiswa> createState() => _DaftarSiswaState();
}

class _DaftarSiswaState extends State<DaftarSiswa> {
  Future<void> _buka(Widget layar) async {
    await buka<void>(context, layar);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.kelas;
    return Scaffold(
      appBar: barJudul(
        context,
        k.nama,
        keterangan: '${k.siswa.length} siswa · ${k.mapel}',
      ),
      body: ListView.separated(
        itemCount: k.siswa.length,
        separatorBuilder: (_, _) => const Divider(indent: 68),
        itemBuilder: (context, i) {
          final s = k.siswa[i];
          final bio = biodata(s);
          return BarisData(
            siswa: s,
            keterangan: '${bio['nis']} · ${bio['status']}',
            onTap: () => _buka(FormSiswa(k, s)),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TombolAksi(
                  label: 'Tambah siswa',
                  icon: LucideIcons.userPlus,
                  jenis: JenisTombol.garis,
                  style: _rapat,
                  onPressed: () => _buka(FormSiswa(k, null)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TombolAksi(
                  label: 'Isi absensi',
                  icon: LucideIcons.squarePen,
                  style: _rapat,
                  onPressed: () => _buka(InputHarian(k)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu siswa di daftar: inisial, nama, keterangan.
class BarisData extends StatelessWidget {
  const BarisData({
    super.key,
    required this.siswa,
    required this.keterangan,
    required this.onTap,
  });
  final Baris siswa;
  final String keterangan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    tileColor: C.card,
    onTap: onTap,
    leading: CircleAvatar(
      radius: 18,
      backgroundColor: C.tint,
      child: Text(
        siswa.nama
            .split(' ')
            .where((k) => k.isNotEmpty)
            .take(2)
            .map((k) => k[0])
            .join(),
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          color: C.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    title: Text(
      siswa.nama,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    ),
    subtitle: Text(
      keterangan,
      style: const TextStyle(fontSize: 11, color: C.muted),
    ),
    trailing: const Icon(LucideIcons.chevronRight, size: 18, color: C.muted),
  );
}
