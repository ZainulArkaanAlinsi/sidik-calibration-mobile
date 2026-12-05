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

/// Langkah kedua "Lupa sandi": atur sandi baru dengan token dari email
/// (`POST /reset-password {token, email, password, password_confirmation}`).
///
/// Email reset dari server memuat link `sidik://reset-password?token=...&
/// email=...`. Aplikasi belum mendaftarkan skema itu ke Android, dan banyak
/// aplikasi email tidak menjadikan skema non-http tautan yang bisa diketuk —
/// jadi jalannya: salin link (atau tokennya) dari email, tempel di sini.
/// Email ikut terisi dari link; sandi baru diketik dua kali.
class AturSandiBaruScreen extends ConsumerStatefulWidget {
  const AturSandiBaruScreen({super.key, this.emailAwal});

  final String? emailAwal;

  static const String judul = 'Atur sandi baru';
  static const String judulSukses = 'Sandi sudah diganti';

  @override
  ConsumerState<AturSandiBaruScreen> createState() =>
      _AturSandiBaruScreenState();
}

class _AturSandiBaruScreenState extends ConsumerState<AturSandiBaruScreen> {
  final _tautan = TextEditingController();
  late final _email = TextEditingController(text: widget.emailAwal ?? '');
  final _sandi = TextEditingController();
  final _ulangSandi = TextEditingController();

  Map<String, String> _galat = const {};
  String? _galatUmum;
  bool _loading = false;
  bool _selesai = false;

  @override
  void dispose() {
    _tautan.dispose();
    _email.dispose();
    _sandi.dispose();
    _ulangSandi.dispose();
    super.dispose();
  }

  /// Link yang ditempel membawa email: isi kolom email bila masih kosong
  /// atau berbeda (link adalah sumber yang dicocokkan server).
  void _tautanBerubah(String teks) {
    final email = TautanReset.baca(teks)?.email;
    if (email != null && email != _email.text.trim()) _email.text = email;
  }

  bool _validasi() {
    final tautan = TautanReset.baca(_tautan.text);
    final email = _email.text.trim();
    final g = <String, String>{
      if (tautan == null) 'token': 'Tempel link reset dari email.',
      if (email.isEmpty)
        'email': 'Email wajib diisi.'
      else if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email))
        'email': 'Format email nggak valid.',
      if (_sandi.text.length < 8) 'password': 'Sandi minimal 8 karakter.',
      if (_ulangSandi.text != _sandi.text)
        'password_confirmation': 'Konfirmasi sandi nggak sama.',
    };
    setState(() => _galat = g);
    return g.isEmpty;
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
          .resetPassword(
            email: _email.text,
            token: TautanReset.baca(_tautan.text)!.token,
            newPassword: _sandi.text,
          );
      sukses = true;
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
      _selesai = sukses;
    });
  }

  /// Kembali ke Login (layar pertama), melewati layar "Lupa sandi".
  void _keLogin() => Navigator.of(context).popUntil((route) => route.isFirst);

  @override
  Widget build(BuildContext context) => _selesai ? _panelSukses() : _form();

  Widget _form() {
    final m = SidikMaterial.of(context);
    return KerangkaMasuk(
      kiriAtas: TombolBulat(
        ikon: Icons.arrow_back,
        label: 'Kembali',
        onPressed: _loading ? null : () => Navigator.of(context).pop(),
      ),
      isiKartu: [
        Semantics(
          header: true,
          child: Text(
            AturSandiBaruScreen.judul,
            style: HurufMasuk.judulKartu.copyWith(color: m.tinta),
          ),
        ),
        Text(
          'Buka email reset dari PT Sidik, salin link-nya (diawali '
          'sidik://reset-password), lalu tempel di bawah.',
          style: HurufBiruAwan.keterangan.copyWith(color: m.tinta2),
        ),
        if (_galatUmum != null) PesanGalatMasuk(pesan: _galatUmum!),
        IsianSidik(
          label: 'Link reset dari email',
          petunjuk: 'sidik://reset-password?token=...',
          controller: _tautan,
          galat: _galat['token'],
          wajib: true,
          enabled: !_loading,
          mono: true,
          maxLines: 3,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.next,
          onChanged: _tautanBerubah,
        ),
        IsianSidik(
          label: 'Email',
          controller: _email,
          galat: _galat['email'],
          wajib: true,
          enabled: !_loading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        IsianSidik(
          label: 'Sandi baru',
          controller: _sandi,
          galat: _galat['password'],
          bantuan: 'Minimal 8 karakter.',
          wajib: true,
          enabled: !_loading,
          obscureText: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
        ),
        IsianSidik(
          label: 'Ulangi sandi baru',
          controller: _ulangSandi,
          galat: _galat['password_confirmation'],
          wajib: true,
          enabled: !_loading,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _kirim(),
        ),
        TombolSidik(
          label: 'SIMPAN SANDI BARU',
          sibuk: _loading,
          onPressed: _kirim,
        ),
      ],
    );
  }

  Widget _panelSukses() {
    final m = SidikMaterial.of(context);
    return KerangkaMasuk(
      isiKartu: [
        const Align(
          alignment: Alignment.centerLeft,
          child: UbinIkon.baris(
            ikon: Icons.lock_reset_outlined,
            warna: IsiBiruAwan.kabut,
          ),
        ),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            AturSandiBaruScreen.judulSukses,
            style: HurufMasuk.judulKartu.copyWith(color: m.tinta),
          ),
        ),
        Text(
          'Silakan masuk dengan sandi barumu. Semua sesi lama di perangkat '
          'lain sudah dikeluarkan.',
          style: HurufBiruAwan.keterangan.copyWith(color: m.tinta2),
        ),
        TombolSidik(label: 'KE LOGIN', onPressed: _keLogin),
      ],
    );
  }
}
