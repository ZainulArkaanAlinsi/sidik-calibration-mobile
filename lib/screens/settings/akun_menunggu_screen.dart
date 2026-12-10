import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../models/customer.dart';
import '../../models/user.dart';
import '../../providers/akun_menunggu_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/master_data_provider.dart';
import '../../services/akun_menunggu_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/readable_width.dart';

/// "Akun menunggu" — akun `pending` yang lahir dari Masuk dengan Google
/// (pelanggan) atau dari "Daftar akun baru" (karyawan lab), kontrak 5 Des 2026.
///
/// Admin / super admin bisa mencari (nama/email), menyaring jenis, lalu:
/// - menyetujui pelanggan dengan MEMILIH PERUSAHAAN (`customer_id`);
/// - menyetujui orang lab dengan MEMILIH PERAN (`admin`/`teknisi`);
/// - menolak, alasan opsional.
/// Server yang menegakkan peran dan mencatat audit; layar ini hanya pintunya.
class AkunMenungguScreen extends ConsumerStatefulWidget {
  const AkunMenungguScreen({super.key});

  static const String judul = 'Akun menunggu';

  @override
  ConsumerState<AkunMenungguScreen> createState() => _AkunMenungguScreenState();
}

class _AkunMenungguScreenState extends ConsumerState<AkunMenungguScreen> {
  final _cari = TextEditingController();
  Timer? _tunda;
  String _kata = '';
  JenisAkun? _jenis;

  List<AkunMenunggu> _isi = const [];
  HalamanAkunMenunggu? _terakhir;
  Object? _galat;
  bool _memuat = true;
  bool _memuatLagi = false;

  /// Nomor muat, supaya jawaban pencarian lama tidak menimpa yang baru.
  int _putaran = 0;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _tunda?.cancel();
    _cari.dispose();
    super.dispose();
  }

  Future<String> _token() async {
    final t = await ref.read(tokenStorageProvider).read();
    if (t == null) throw const AuthException('Sesi berakhir. Masuk lagi.');
    return t;
  }

  Future<void> _muat({bool lanjut = false}) async {
    final putaran = lanjut ? _putaran : ++_putaran;
    setState(() {
      if (lanjut) {
        _memuatLagi = true;
      } else {
        _memuat = true;
        _galat = null;
      }
    });
    try {
      final h = await ref
          .read(akunMenungguServiceProvider)
          .daftar(
            await _token(),
            cari: _kata,
            jenis: _jenis,
            halaman: lanjut ? (_terakhir?.halaman ?? 0) + 1 : 1,
          );
      if (!mounted || putaran != _putaran) return;
      setState(() {
        _isi = lanjut ? [..._isi, ...h.isi] : h.isi;
        _terakhir = h;
      });
    } catch (e) {
      if (!mounted || putaran != _putaran) return;
      if (lanjut) {
        _kabar('$e');
      } else {
        setState(() => _galat = e);
      }
    } finally {
      if (mounted && putaran == _putaran) {
        setState(() {
          _memuat = false;
          _memuatLagi = false;
        });
      }
    }
  }

  void _ketik(String teks) {
    _tunda?.cancel();
    _tunda = Timer(const Duration(milliseconds: 350), () {
      if (teks.trim() == _kata) return;
      _kata = teks.trim();
      _muat();
    });
  }

  void _pilihJenis(JenisAkun? j) {
    if (j == _jenis) return;
    setState(() => _jenis = j);
    _muat();
  }

  void _kabar(String pesan) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(pesan)));

  Future<void> _setujui(AkunMenunggu a) async {
    int? customerId;
    String? role;
    String keterangan;
    if (a.jenis == JenisAkun.pelanggan) {
      final c = await showDialog<Customer>(
        context: context,
        builder: (_) => _DialogPilihPerusahaan(akun: a),
      );
      if (c == null) return;
      customerId = c.id;
      keterangan = '${a.nama} dihubungkan ke ${c.nama}.';
    } else {
      final r = await showDialog<UserRole>(
        context: context,
        builder: (_) => _DialogPilihPeran(akun: a),
      );
      if (r == null) return;
      role = r.api;
      keterangan = '${a.nama} disetujui sebagai ${r.label}.';
    }
    try {
      await ref
          .read(akunMenungguServiceProvider)
          .setujui(await _token(), a.id, customerId: customerId, role: role);
      if (!mounted) return;
      _kabar(keterangan);
      await _muat();
    } on AuthException catch (e) {
      if (mounted) _kabar(e.message);
    }
  }

  Future<void> _tolak(AkunMenunggu a) async {
    final alasan = await showDialog<String>(
      context: context,
      builder: (_) => _DialogTolak(akun: a),
    );
    if (alasan == null) return;
    try {
      await ref
          .read(akunMenungguServiceProvider)
          .tolak(await _token(), a.id, alasan: alasan);
      if (!mounted) return;
      _kabar('Akun ${a.nama} ditolak.');
      await _muat();
    } on AuthException catch (e) {
      if (mounted) _kabar(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hakAdmin = ref.watch(authProvider).value?.role.hakAdmin ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text(AkunMenungguScreen.judul)),
      body: ReadableWidth(
        child: hakAdmin ? _isiLayar(context) : const _HanyaAdmin(),
      ),
    );
  }

  Widget _isiLayar(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: TextField(
            controller: _cari,
            onChanged: _ketik,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari nama atau email',
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final (label, j) in <(String, JenisAkun?)>[
                ('Semua', null),
                ('Pelanggan', JenisAkun.pelanggan),
                ('Lab', JenisAkun.lab),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _jenis == j,
                  onSelected: (_) => _pilihJenis(j),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(child: _daftar(theme)),
      ],
    );
  }

  Widget _daftar(ThemeData theme) {
    if (_memuat && _isi.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_galat != null) {
      return _Keadaan(
        ikon: Icons.cloud_off_outlined,
        judul: 'Daftar belum bisa dimuat',
        isi: _galat is AuthException
            ? (_galat as AuthException).message
            : 'Coba lagi sebentar.',
        aksi: TextButton(onPressed: _muat, child: const Text('Coba lagi')),
      );
    }
    if (_isi.isEmpty) {
      final menyaring = _kata.isNotEmpty || _jenis != null;
      return _Keadaan(
        ikon: menyaring ? Icons.search_off : Icons.how_to_reg_outlined,
        judul: menyaring ? 'Tidak ada yang cocok' : 'Tidak ada akun menunggu',
        isi: menyaring
            ? 'Ubah kata cari atau saringan jenis.'
            : 'Akun baru dari aplikasi Pelanggan dan pendaftaran lab akan '
                  'muncul di sini.',
      );
    }
    final adaLagi = _terakhir?.adaLagi ?? false;
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        itemCount: _isi.length + (adaLagi ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, i) {
          if (i == _isi.length) {
            return Center(
              child: _memuatLagi
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: CircularProgressIndicator(),
                    )
                  : TextButton(
                      onPressed: () => _muat(lanjut: true),
                      child: const Text('Muat lebih banyak'),
                    ),
            );
          }
          final a = _isi[i];
          return _KartuAkun(
            akun: a,
            onSetujui: () => _setujui(a),
            onTolak: () => _tolak(a),
          );
        },
      ),
    );
  }
}

String _tanggal(DateTime t) {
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
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${t.day} ${bulan[t.month - 1]} ${t.year}, ${dua(t.hour)}.${dua(t.minute)}';
}

class _KartuAkun extends StatelessWidget {
  const _KartuAkun({
    required this.akun,
    required this.onSetujui,
    required this.onTolak,
  });

  final AkunMenunggu akun;
  final VoidCallback onSetujui;
  final VoidCallback onTolak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final rincian = [
      if (akun.employeeId != null) 'ID ${akun.employeeId}',
      if (akun.departemen != null) akun.departemen!,
      if (akun.dibuatPada != null) 'Daftar ${_tanggal(akun.dibuatPada!)}',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(akun.nama, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        akun.email,
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Chip(
                  avatar: Icon(
                    akun.jenis == JenisAkun.pelanggan
                        ? Icons.business_outlined
                        : Icons.science_outlined,
                    size: 16,
                  ),
                  label: Text(akun.jenis.label),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            if (rincian.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                rincian.join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: s.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                OutlinedButton(onPressed: onTolak, child: const Text('Tolak')),
                FilledButton.icon(
                  onPressed: onSetujui,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(
                    akun.jenis == JenisAkun.pelanggan
                        ? 'Setujui & pilih perusahaan'
                        : 'Setujui & pilih peran',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Pilih perusahaan untuk akun pelanggan. Daftar dari `GET /customers`
/// (organisasi admin sendiri — server yang menyaring).
class _DialogPilihPerusahaan extends ConsumerStatefulWidget {
  const _DialogPilihPerusahaan({required this.akun});

  final AkunMenunggu akun;

  @override
  ConsumerState<_DialogPilihPerusahaan> createState() =>
      _DialogPilihPerusahaanState();
}

class _DialogPilihPerusahaanState
    extends ConsumerState<_DialogPilihPerusahaan> {
  Timer? _tunda;
  List<Customer>? _isi;
  Object? _galat;
  Customer? _pilih;
  int _putaran = 0;

  @override
  void initState() {
    super.initState();
    _muat('');
  }

  @override
  void dispose() {
    _tunda?.cancel();
    super.dispose();
  }

  Future<void> _muat(String kata) async {
    final putaran = ++_putaran;
    try {
      final token = await ref.read(tokenStorageProvider).read() ?? '';
      final isi = await ref
          .read(customerServiceProvider)
          .daftar(token, search: kata.trim());
      if (mounted && putaran == _putaran) {
        setState(() {
          _isi = isi;
          _galat = null;
        });
      }
    } catch (e) {
      if (mounted && putaran == _putaran) setState(() => _galat = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isi = _isi;
    return AlertDialog(
      title: const Text('Hubungkan ke perusahaan'),
      content: SizedBox(
        width: 420,
        height: 380,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${widget.akun.nama} (${widget.akun.email}) akan melihat data '
              'alat dan sertifikat perusahaan yang dipilih.',
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari perusahaan',
              ),
              onChanged: (t) {
                _tunda?.cancel();
                _tunda = Timer(
                  const Duration(milliseconds: 350),
                  () => _muat(t),
                );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: _galat != null
                  ? Center(
                      child: Text(
                        _galat is AuthException
                            ? (_galat as AuthException).message
                            : 'Daftar perusahaan belum bisa dimuat.',
                      ),
                    )
                  : isi == null
                  ? const Center(child: CircularProgressIndicator())
                  : isi.isEmpty
                  ? const Center(child: Text('Perusahaan tidak ditemukan.'))
                  : RadioGroup<int>(
                      groupValue: _pilih?.id,
                      onChanged: (id) => setState(
                        () => _pilih = isi.firstWhere((c) => c.id == id),
                      ),
                      child: ListView(
                        children: [
                          for (final c in isi)
                            RadioListTile<int>(
                              value: c.id,
                              title: Text(c.nama),
                              dense: true,
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _pilih == null
              ? null
              : () => Navigator.of(context).pop(_pilih),
          child: const Text('Setujui'),
        ),
      ],
    );
  }
}

/// Pilih peran untuk akun lab: hanya [UserRole.bisaDiberikan]
/// (= `User::rolesAkunBaru()` di server: admin, teknisi).
class _DialogPilihPeran extends StatefulWidget {
  const _DialogPilihPeran({required this.akun});

  final AkunMenunggu akun;

  @override
  State<_DialogPilihPeran> createState() => _DialogPilihPeranState();
}

class _DialogPilihPeranState extends State<_DialogPilihPeran> {
  UserRole? _peran;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Pilih peran'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${widget.akun.nama} (${widget.akun.email})'),
        const SizedBox(height: AppSpacing.sm),
        RadioGroup<UserRole>(
          groupValue: _peran,
          onChanged: (r) => setState(() => _peran = r),
          child: Column(
            children: [
              for (final r in UserRole.bisaDiberikan)
                RadioListTile<UserRole>(value: r, title: Text(r.label)),
            ],
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: _peran == null
            ? null
            : () => Navigator.of(context).pop(_peran),
        child: const Text('Setujui'),
      ),
    ],
  );
}

/// Tolak dengan alasan opsional. `null` = batal; `''` = tolak tanpa alasan.
class _DialogTolak extends StatefulWidget {
  const _DialogTolak({required this.akun});

  final AkunMenunggu akun;

  @override
  State<_DialogTolak> createState() => _DialogTolakState();
}

class _DialogTolakState extends State<_DialogTolak> {
  final _alasan = TextEditingController();

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Tolak akun?'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${widget.akun.nama} (${widget.akun.email}) tidak bisa masuk. '
          'Akunnya dinonaktifkan dan tercatat di jejak audit.',
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _alasan,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Alasan (opsional)'),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Batal'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
          foregroundColor: Theme.of(context).colorScheme.onError,
        ),
        onPressed: () => Navigator.of(context).pop(_alasan.text.trim()),
        child: const Text('Tolak'),
      ),
    ],
  );
}

class _Keadaan extends StatelessWidget {
  const _Keadaan({
    required this.ikon,
    required this.judul,
    required this.isi,
    this.aksi,
  });

  final IconData ikon;
  final String judul;
  final String isi;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Icon(ikon, size: 48, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(height: AppSpacing.md),
        Text(
          judul,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          isi,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (aksi != null) ...[
          const SizedBox(height: AppSpacing.md),
          Center(child: aksi),
        ],
      ],
    );
  }
}

class _HanyaAdmin extends StatelessWidget {
  const _HanyaAdmin();

  @override
  Widget build(BuildContext context) => const _Keadaan(
    ikon: Icons.lock_outline,
    judul: 'Khusus admin',
    isi: 'Hanya admin dan super admin yang bisa menyetujui akun baru.',
  );
}
