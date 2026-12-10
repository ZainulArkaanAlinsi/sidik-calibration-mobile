import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/sidik_material.dart';
import '../../core/theme/token_komponen_biru_awan.dart';
import '../../core/theme/warna_biru_awan.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/biru_awan/isian_sidik.dart';
import '../../widgets/biru_awan/tombol_bulat.dart';
import '../../widgets/biru_awan/tombol_sidik.dart';
import '../../widgets/biru_awan/ubin_ikon.dart';
import 'widgets/kerangka_masuk.dart';

/// Daftar akun lab baru (`POST /daftar`, keputusan pemilik 5 Des 2026).
///
/// Wajib: nama, email, sandi + konfirmasi. Opsional: ID pegawai dan
/// departemen. Server menjawab `201 {status: menunggu_persetujuan}`; tidak ada
/// token, jadi layar berganti ke panel "menunggu persetujuan admin" dan
/// orangnya kembali ke Login. Peran dipilih admin saat menyetujui, bukan di
/// sini.
class DaftarAkunScreen extends ConsumerStatefulWidget {
  const DaftarAkunScreen({super.key});

  static const String labelTautan = 'Daftar akun baru';
  static const String judulSukses = 'Pendaftaran terkirim';
  static const int sandiMinimal = 8;

  @override
  ConsumerState<DaftarAkunScreen> createState() => _DaftarAkunScreenState();
}

class _DaftarAkunScreenState extends ConsumerState<DaftarAkunScreen> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _ulangSandi = TextEditingController();
  final _idPegawai = TextEditingController();
  final _departemen = TextEditingController();

  /// Galat per kolom: dari validasi lokal atau `errors` 422 server.
  Map<String, String> _galat = const {};
  String? _galatUmum;
  bool _loading = false;
  bool _terkirim = false;

  @override
  void dispose() {
    for (final c in [
      _nama,
      _email,
      _sandi,
      _ulangSandi,
      _idPegawai,
      _departemen,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool _validasi() {
    final email = _email.text.trim();
    final g = <String, String>{
      if (_nama.text.trim().isEmpty) 'name': 'Nama wajib diisi.',
      if (email.isEmpty)
        'email': 'Email wajib diisi.'
      else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email))
        'email': 'Format email nggak valid.',
      if (_sandi.text.length < DaftarAkunScreen.sandiMinimal)
        'password': 'Sandi minimal ${DaftarAkunScreen.sandiMinimal} karakter.',
      if (_ulangSandi.text != _sandi.text)
        'password_confirmation': 'Konfirmasi sandi nggak sama.',
    };
    setState(() => _galat = g);
    return g.isEmpty;
  }

  /// `errors` 422 Laravel → pesan pertama per kolom.
  static Map<String, String> _galatServer(Map<String, dynamic> body) {
    final e = body['errors'];
    if (e is! Map) return const {};
    return {
      for (final MapEntry(:key, :value) in e.entries)
        if (value is List && value.isNotEmpty) '$key': '${value.first}',
    };
  }

  Future<void> _kirim() async {
    if (_loading || !_validasi()) return;
    setState(() {
      _loading = true;
      _galatUmum = null;
    });

    var sukses = false;
    try {
      await ref
          .read(authProvider.notifier)
          .daftar(
            name: _nama.text,
            email: _email.text,
            password: _sandi.text,
            employeeId: _idPegawai.text,
            departemen: _departemen.text,
          );
      sukses = true;
    } on ApiException catch (e) {
      final perKolom = _galatServer(e.body);
      if (mounted) {
        setState(() {
          _galat = perKolom;
          // Galat kolom yang tidak punya isian di layar tetap tampil di atas.
          final dikenal = {
            'name',
            'email',
            'password',
            'password_confirmation',
            'employee_id',
            'departemen',
          };
          final lain = perKolom.entries
              .where((x) => !dikenal.contains(x.key))
              .map((x) => x.value);
          _galatUmum = perKolom.isEmpty
              ? e.message
              : (lain.isEmpty ? null : lain.join('\n'));
        });
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _galatUmum = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _galatUmum = 'Nggak bisa nyambung ke server. Coba lagi.',
        );
      }
    }

    if (!mounted) return;
    setState(() {
      _loading = false;
      _terkirim = sukses;
    });
  }

  void _kembali() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) => _terkirim ? _panelSukses() : _form();

  Widget _form() {
    final m = SidikMaterial.of(context);
    return KerangkaMasuk(
      kiriAtas: TombolBulat(
        ikon: Icons.arrow_back,
        label: 'Kembali',
        onPressed: _loading ? null : _kembali,
      ),
      isiKartu: [
        Semantics(
          header: true,
          child: Text(
            DaftarAkunScreen.labelTautan,
            style: HurufMasuk.judulKartu.copyWith(color: m.tinta),
          ),
        ),
        Text(
          'Untuk karyawan lab PT Sidik. Akun baru menunggu persetujuan admin, '
          'yang juga memilih peranmu.',
          style: HurufBiruAwan.keterangan.copyWith(color: m.tinta2),
        ),
        if (_galatUmum != null) PesanGalatMasuk(pesan: _galatUmum!),
        IsianSidik(
          label: 'Nama lengkap',
          controller: _nama,
          galat: _galat['name'],
          wajib: true,
          enabled: !_loading,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
        ),
        IsianSidik(
          label: 'Email',
          controller: _email,
          galat: _galat['email'],
          wajib: true,
          enabled: !_loading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
        ),
        IsianSidik(
          label: 'Sandi',
          controller: _sandi,
          galat: _galat['password'],
          bantuan: 'Minimal ${DaftarAkunScreen.sandiMinimal} karakter.',
          wajib: true,
          enabled: !_loading,
          obscureText: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
        ),
        IsianSidik(
          label: 'Ulangi sandi',
          controller: _ulangSandi,
          galat: _galat['password_confirmation'],
          wajib: true,
          enabled: !_loading,
          obscureText: true,
          textInputAction: TextInputAction.next,
        ),
        IsianSidik(
          label: 'ID pegawai (opsional)',
          controller: _idPegawai,
          galat: _galat['employee_id'],
          mono: true,
          enabled: !_loading,
          textInputAction: TextInputAction.next,
        ),
        IsianSidik(
          label: 'Departemen (opsional)',
          controller: _departemen,
          galat: _galat['departemen'],
          enabled: !_loading,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _kirim(),
        ),
        TombolSidik(label: 'DAFTAR', sibuk: _loading, onPressed: _kirim),
      ],
      bawahKartu: Center(
        child: TombolSidik(
          label: 'Sudah punya akun? Masuk',
          ragam: RagamTombolSidik.teks,
          onPressed: _loading ? null : _kembali,
        ),
      ),
    );
  }

  Widget _panelSukses() {
    final m = SidikMaterial.of(context);
    return KerangkaMasuk(
      isiKartu: [
        const Align(
          alignment: Alignment.centerLeft,
          child: UbinIkon.baris(
            ikon: Icons.hourglass_top_outlined,
            warna: IsiBiruAwan.kabut,
          ),
        ),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            DaftarAkunScreen.judulSukses,
            style: HurufMasuk.judulKartu.copyWith(color: m.tinta),
          ),
        ),
        Text(
          'Akun ${_email.text.trim()} sudah dibuat dan sedang menunggu '
          'persetujuan admin.\n\n'
          'Admin akan memilih peranmu lalu menyetujui akun. Setelah itu kamu '
          'bisa masuk dengan email dan sandi yang barusan kamu buat.',
          style: HurufBiruAwan.keterangan.copyWith(color: m.tinta2),
        ),
        TombolSidik(label: 'KEMBALI KE LOGIN', onPressed: _kembali),
      ],
    );
  }
}
