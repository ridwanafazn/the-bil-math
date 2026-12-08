import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth.dart';
import '../data.dart';
import '../sinkron.dart';
import '../theme.dart';
import '../ui.dart';
import '../validasi.dart';
import 'layar_auth.dart' show LabelKolom;
import 'kelola_kelas.dart';
import 'pembaruan.dart';
import 'pengaturan.dart';
import 'persetujuan.dart';

/// Akun sendiri: ubah nama (semua akun), menu admin, dan keluar.
class Profil extends StatefulWidget {
  const Profil({super.key});

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: namaGuru);

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  String? get _email =>
      supabaseSiap ? Supabase.instance.client.auth.currentUser?.email : null;

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final pesan = ScaffoldMessenger.of(context);
    final nama = _nama.text.trim();
    final galat = await ubahNama(nama);
    if (galat == null) HapticFeedback.mediumImpact();
    pesan.showSnackBar(SnackBar(content: Text(galat ?? 'Nama tersimpan.')));
    if (mounted) setState(() {});
  }

  /// Setelah kelas diubah, ambil hasilnya ke HP ini juga.
  Future<void> _kelolaKelas() async {
    await buka<void>(context, const KelolaKelas());
    if (!mounted) return;
    sinkronkan(bolehMuat: () => mounted && !Navigator.of(context).canPop());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: adalahAdmin,
    builder: (context, _) => ListView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + 12,
      ),
      children: [
        const JudulBesar('Profil'),
        Center(
          child: CircleAvatar(
            radius: 36,
            backgroundColor: C.primary,
            child: Text(
              inisial(namaGuru),
              textScaler: TextScaler.noScaling,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          !supabaseSiap
              ? 'Mode data contoh'
              : adalahAdmin.value
              ? 'Admin'
              : 'Guru',
          textAlign: TextAlign.center,
          style: const TextStyle(color: C.muted, fontSize: 12),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const LabelKolom('Nama di rapor'),
                TextFormField(
                  controller: _nama,
                  textCapitalization: TextCapitalization.words,
                  validator: periksaNama,
                  decoration: const InputDecoration(fillColor: C.card),
                ),
                const SizedBox(height: 10),
                TombolAksi(label: 'Simpan nama', onPressed: _simpan),
                if (_email case final email?) ...[
                  const SizedBox(height: 16),
                  const LabelKolom('Email'),
                  TextFormField(
                    initialValue: email,
                    readOnly: true,
                    enableInteractiveSelection: false,
                    style: const TextStyle(color: C.muted),
                    decoration: const InputDecoration(fillColor: C.fill),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(4, 6, 4, 0),
                    child: Text(
                      'Ubah email dan kata sandi belum tersedia.',
                      style: TextStyle(color: C.muted, fontSize: 11),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const JudulSeksi('Sinkron'),
        const _Sinkron(),
        const BagianPembaruan(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kelas dan persetujuan butuh server; kop surat bisa dicoba di
              // mode contoh.
              if (supabaseSiap) ...[
                TombolAksi(
                  label: 'Kelola kelas',
                  icon: LucideIcons.school,
                  jenis: JenisTombol.garis,
                  onPressed: _kelolaKelas,
                ),
                const SizedBox(height: 8),
              ],
              if (adalahAdmin.value) ...[
                TombolAksi(
                  label: 'Persetujuan akun',
                  icon: LucideIcons.userCheck,
                  jenis: JenisTombol.garis,
                  onPressed: () {
                    buka<void>(context, const Persetujuan());
                  },
                ),
                const SizedBox(height: 8),
              ],
              if (adalahAdmin.value || !supabaseSiap) ...[
                TombolAksi(
                  label: 'Kop surat laporan',
                  icon: LucideIcons.fileText,
                  jenis: JenisTombol.garis,
                  onPressed: () {
                    buka<void>(context, const KopSurat());
                  },
                ),
                const SizedBox(height: 8),
              ],
              TombolAksi(
                label: 'Keluar',
                icon: LucideIcons.logOut,
                jenis: JenisTombol.garis,
                style: OutlinedButton.styleFrom(foregroundColor: C.alpha),
                onPressed: keluar,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Sinkron extends StatelessWidget {
  const _Sinkron();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: statusSinkron,
    builder: (context, s, _) {
      final keterangan = !supabaseSiap
          ? 'Mode data contoh. Data hanya ada di perangkat ini.'
          : s.galat ??
                (s.terakhir == null
                    ? 'Belum sinkron sejak aplikasi dibuka.'
                    : 'Sinkron terakhir pukul ${jamPendek(s.terakhir!)}. '
                          'Perubahan terkirim otomatis.');
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                s.antre > 0
                    ? '$keterangan ${s.antre} perubahan menunggu dikirim.'
                    : keterangan,
                style: const TextStyle(color: C.muted, fontSize: 12),
              ),
            ),
            if (supabaseSiap) ...[
              const SizedBox(height: 10),
              TombolAksi(
                label: 'Sinkronkan sekarang',
                icon: LucideIcons.refreshCw,
                sibuk: s.jalan,
                onPressed: () => sinkronManual(context),
              ),
            ],
          ],
        ),
      );
    },
  );
}
