import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/sidik_material.dart';
import '../../l10n/app_localizations.dart';
import '../../models/izin.dart';
import '../../providers/auth_provider.dart';
import '../../providers/izin_provider.dart';
import '../../widgets/readable_width.dart';
import '../admin/import_excel_screen.dart';
import '../audit/audit_log_screen.dart';
import '../crud_lab/hak_crud_lab.dart';
import '../crud_lab/pengelolaan_data_screen.dart';
import '../data_acuan/paket_alur_acuan_screen.dart';
import '../data_acuan/widgets/hak_alur_acuan.dart';
import '../super_admin/hak_super_admin.dart';
import '../super_admin/pengelolaan_super_admin_screen.dart';
import 'akun_menunggu_screen.dart';
import 'buat_teknisi_screen.dart';
import 'customer_list_screen.dart';
import 'logo_organisasi_screen.dart';
import 'metode_list_screen.dart';
import 'organization_screen.dart';
import 'ruangan_list_screen.dart';
import 'rumus_list_screen.dart';
import 'standard_list_screen.dart';
import 'tanda_tangan_screen.dart';
import 'technician_list_screen.dart';

/// "Kelola lab" — satu pintu untuk sembilan layar pengaturan admin
/// (artboard `Kelola_Lab`).
///
/// Sebelum ini, di HP sembilan layar itu tersebar di tiga tempat: sebagian di
/// menu samping, sebagian di halaman carousel Profil ("Menu Admin" &
/// "Pengaturan lab") yang cuma ketemu kalau orangnya tahu harus MENGGESER, dan
/// judul/keterangannya terpotong di petak dua kolom. Rumus, Ruangan, Metode,
/// dan Tanda tangan bahkan tidak ada di menu samping sama sekali.
///
/// Di sini semuanya satu daftar bergrup, judul utuh, keterangan boleh dua
/// baris. Layar tujuannya tidak disentuh — halaman ini cuma pintu.
///
/// "Versi data acuan" hanya muncul bila server memberi izin TULIS alur
/// (`data-acuan.ajukan`/`.simulasi`/`.aktifkan`) — membaca data acuan tetap
/// di Sidik Studio, tapi mengaktifkan versi butuh orang kedua dari aplikasi
/// lab (token Studio ditolak di rute tulis).
class KelolaLabScreen extends ConsumerWidget {
  const KelolaLabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final bolehAlurAcuan = bolehBukaAlurAcuan(ref);
    final hakAdmin = ref.watch(authProvider).value?.role.hakAdmin ?? false;
    final disembunyikan = ref.dikelolaDiStudio;
    // Tiga pintu baru ikut izin SERVER (`/me/permissions`), cadangannya aturan
    // admin lama — pola yang sama dengan `desktop_shell.dart`.
    final bolehBuatTeknisi = ref.bolehkah(
      NamaIzin.teknisiKelola,
      cadangan: hakAdmin,
    );
    final bolehLogo = ref.bolehkah(NamaIzin.organisasiLogo, cadangan: hakAdmin);
    // Server belum punya izin `audit.*`; `/audit-logs` satu grup `role:admin`
    // dengan `/users`, jadi nebeng `pengguna.kelola` (lihat `AuditLogScreen`).
    final bolehAudit = ref.bolehkah(
      NamaIzin.penggunaKelola,
      cadangan: hakAdmin,
    );

    final bolehPengelolaanSa = ref.bolehPengelolaanSa;
    final bolehPengelolaanData = ref.bolehPengelolaanData;

    final grup = <(String, List<_Pintu>)>[
      (
        l10n.kelolaGrupDataMaster,
        [
          if (!disembunyikan) ...[
            _Pintu(Icons.people_outline, l10n.profCustomers,
                l10n.profCustomersSub, () => const CustomerListScreen()),
            _Pintu(Icons.science_outlined, l10n.profStandards,
                l10n.profStandardsSub, () => const StandardListScreen()),
            _Pintu(Icons.badge_outlined, l10n.teknisiTitle,
                l10n.kelolaPenggunaSub, () => const TechnicianListScreen()),
          ],
          // Akun daftar sendiri (pelanggan Google + karyawan lab), kontrak
          // 5 Des 2026. Server menegakkan `role:admin`; super admin kelola
          // di Studio (keputusan 9 Des), jadi entri ikut `disembunyikan`.
          if (hakAdmin && !disembunyikan)
            _Pintu(
              Icons.how_to_reg_outlined,
              AkunMenungguScreen.judul,
              'Setujui atau tolak akun baru pelanggan dan karyawan lab',
              () => const AkunMenungguScreen(),
            ),
          if (bolehBuatTeknisi && !disembunyikan)
            _Pintu(
              Icons.person_add_alt_1_outlined,
              l10n.buatTekJudul,
              l10n.buatTekSub,
              () => const BuatTeknisiScreen(),
            ),
          if (bolehPengelolaanSa)
            _Pintu(
              Icons.admin_panel_settings_outlined,
              l10n.saHubJudul,
              l10n.saHubKelolaSub,
              () => const PengelolaanSuperAdminScreen(),
            ),
          if (bolehPengelolaanData)
            _Pintu(
              Icons.dashboard_customize_outlined,
              l10n.crudHubJudul,
              l10n.crudHubKelolaSub,
              () => const PengelolaanDataScreen(),
            ),
        ],
      ),
      (
        l10n.kelolaGrupMetode,
        [
          if (!disembunyikan) ...[
            _Pintu(Icons.menu_book_outlined, l10n.profMetode,
                l10n.profMetodeSub, () => const MetodeListScreen()),
            _Pintu(Icons.functions, l10n.profRumus, l10n.profRumusSub,
                () => const RumusListScreen()),
            _Pintu(Icons.meeting_room_outlined, l10n.profRuangan,
                l10n.profRuanganSub, () => const RuanganListScreen()),
          ],
        ],
      ),
      (
        l10n.kelolaGrupDokumen,
        [
          _Pintu(Icons.draw_outlined, l10n.profTandaTangan, l10n.profTandaTanganSub,
              () => const TandaTanganScreen()),
          _Pintu(Icons.apartment_outlined, l10n.profOrgData, l10n.profOrgDataSub,
              () => const OrganizationScreen()),
          if (bolehLogo)
            _Pintu(
              Icons.image_outlined,
              l10n.logoOrgJudul,
              l10n.logoOrgSub,
              () => const LogoOrganisasiScreen(),
            ),
          if (!disembunyikan)
            _Pintu(Icons.upload_file_outlined, l10n.importTitle,
                l10n.kelolaImportSub, () => const ImportExcelScreen()),
          if (bolehAlurAcuan && !disembunyikan)
            _Pintu(Icons.dataset_outlined, l10n.alurAcuanJudul,
                l10n.alurAcuanKelolaSub, () => const PaketAlurAcuanScreen()),
        ],
      ),
      if (bolehAudit)
        (
          l10n.kelolaGrupPengawasan,
          [
            _Pintu(
              Icons.manage_search_outlined,
              l10n.auditJudul,
              l10n.auditSub,
              () => const AuditLogScreen(),
            ),
          ],
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.kelolaJudul)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            for (final (judul, pintu) in grup.where((g) => g.$2.isNotEmpty)) ...[
              _JudulGrup(judul),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < pintu.length; i++) ...[
                      if (i > 0) const Divider(height: 1, indent: 72),
                      _BarisPintu(pintu: pintu[i]),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pintu {
  const _Pintu(this.ikon, this.judul, this.keterangan, this.layar);

  final IconData ikon;
  final String judul;
  final String keterangan;
  final Widget Function() layar;
}

class _BarisPintu extends StatelessWidget {
  const _BarisPintu({required this.pintu});

  final _Pintu pintu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = SidikMaterial.of(context);

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => pintu.layar()),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: m.logamTimbul(radius: 9),
              child: Icon(pintu.ikon, size: 20, color: m.etsa),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pintu.judul, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    pintu.keterangan,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// Judul grup: label TERUKIR (huruf besar, spasi lebar) — satu-satunya tempat
/// di layar kertas ini yang boleh kapital, karena dia pelat nama laci, bukan
/// isi yang dibaca.
class _JudulGrup extends StatelessWidget {
  const _JudulGrup(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    final m = SidikMaterial.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.sm),
      child: Text(teks.toUpperCase(), style: m.gayaEtsa(ukuran: 11.5)),
    );
  }
}
