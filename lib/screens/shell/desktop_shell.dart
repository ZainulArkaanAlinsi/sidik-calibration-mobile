import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data_acuan/paket_alur_acuan_screen.dart';
import '../data_acuan/widgets/hak_alur_acuan.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/inisial_nama.dart';
import '../../l10n/app_localizations.dart';
import '../../models/izin.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/izin_provider.dart';
import '../../providers/realtime_provider.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/sakelar_tema.dart';
import '../admin/antrean_approval_screen.dart';
import '../settings/metode_list_screen.dart';
import '../settings/ruangan_list_screen.dart';
import '../settings/rumus_list_screen.dart';
import '../admin/import_excel_screen.dart';
import '../alur/alur_kerja_screen.dart';
import '../arsip/arsip_screen.dart';
import '../dashboard/ringkasan_screen.dart';
import '../../widgets/pemantau_antrean.dart';
import '../../widgets/pemeriksa_pembaruan.dart';
import '../equipment/equipment_list_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../audit/audit_log_screen.dart';
import '../settings/buat_teknisi_screen.dart';
import '../settings/customer_list_screen.dart';
import '../settings/logo_organisasi_screen.dart';
import '../settings/organization_screen.dart';
import '../settings/standard_list_screen.dart';
import '../settings/tanda_tangan_screen.dart';
import '../settings/technician_list_screen.dart';
import '../../models/user.dart';
import '../draf/draf_screen.dart';
import '../jatuh_tempo/layar_jatuh_tempo.dart';
import '../pelacakan/telusuri_sertifikat_screen.dart';
import '../penugasan/penugasan_screen.dart';
import '../teknisi/kalibrasi_teknisi_screen.dart';

/// Panel admin desktop — sidebar tetap + bilah atas + area kerja.
///
/// Beda dari `MainShell` yang cuma mindahin navbar HP ke samping: di sini
/// menunya **dikelompokkan per urusan** (operasional / dokumen / master data /
/// sistem) dan semuanya kelihatan sekaligus. Di layar 1280px ke atas,
/// nyembunyiin sepuluh tujuan di balik hamburger cuma nyia-nyiain ruang yang
/// justru berlimpah.
class DesktopShell extends ConsumerStatefulWidget {
  const DesktopShell({super.key});

  @override
  ConsumerState<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends ConsumerState<DesktopShell> {
  static const _lebarSidebar = 272.0;

  String _dipilih = _Menu.ringkasan;
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    // Sama kayak MainShell: sinkron realtime nyala selama panel kebuka.
    ref.watch(realtimeSyncProvider);

    final menu = _seksiTerpakai(context, ref);

    // Menu yang lagi dipilih bisa ilang dari daftar kalau izinnya berubah di
    // tengah jalan (mis. token di-refresh dan rolenya turun). Jatuh balik ke
    // Ringkasan daripada nampilin area kerja kosong.
    final semua = [for (final s in menu) ...s.menu];
    final aktif =
        semua.where((m) => m.id == _dipilih).firstOrNull ?? semua.first;

    return Scaffold(
      // Pemantau dibungkus di LUAR isi, bukan di dalam satu layar: kiriman
      // teknisi bisa masuk kapan aja, dan admin jarang lagi buka dashboard
      // waktu itu terjadi.
      body: PemantauAntrean(
        // Banner pembaruan Windows ("siap — mulai ulang") untuk semua peran.
        child: PemeriksaPembaruan(
          child: Row(
            children: [
              SizedBox(
                width: _lebarSidebar,
                child: _Sidebar(
                  seksi: _saring(menu),
                  dipilih: aktif.id,
                  cari: _cari,
                  onCari: (v) => setState(() => _cari = v),
                  onPilih: (id) => setState(() => _dipilih = id),
                ),
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(
                child: Column(
                  children: [
                    const _BilahAtas(),
                    const Divider(height: 1, thickness: 1),
                    Expanded(child: aktif.bangun()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Buang menu yang nggak cocok sama kata kunci, lalu buang seksi yang jadi
  /// kosong — judul seksi tanpa isi cuma bikin daftarnya keliatan rusak.
  List<_Seksi> _saring(List<_Seksi> seksi) {
    final kunci = _cari.trim().toLowerCase();
    if (kunci.isEmpty) return seksi;

    return [
      for (final s in seksi)
        if (s.menu.any((m) => m.label.toLowerCase().contains(kunci)))
          _Seksi(
            judul: s.judul,
            menu: [
              for (final m in s.menu)
                if (m.label.toLowerCase().contains(kunci)) m,
            ],
          ),
    ];
  }

  /// Daftar menu sesudah disaring per izin.
  ///
  /// Angka di kanan menu diambil dari ringkasan dashboard yang **udah ketarik
  /// buat halaman Ringkasan** — bukan request tambahan. Kalau belum nyampe,
  /// angkanya nggak ditampilin, bukan ditampilin nol (nol itu pernyataan, dan
  /// "belum tahu" bukan nol).
  List<_Seksi> _seksiTerpakai(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final peran = ref.watch(authProvider).value?.role;

    // Teknisi: SAMA dengan HP — Kalibrasi + Profil saja (keputusan pemilik,
    // 20 Okt 2026; K-50-14). Draf dibuka dari dalam Kalibrasi. Tugas saya,
    // Pelacakan, Ringkasan, Alur, Alat, Riwayat, dan Arsip tidak ada di sini.
    // Admin & super admin tidak berubah.
    if (peran == UserRole.teknisi) {
      return [
        _Seksi(
          judul: l10n.menuKerjaHarian,
          menu: [
            _Menu(
              id: 'kalibrasi',
              ikon: Icons.fact_check_outlined,
              label: l10n.navKalibrasi,
              bangun: KalibrasiTeknisiScreen.new,
            ),
            _Menu(
              id: 'profil',
              ikon: Icons.person_outline,
              label: l10n.navProfile,
              bangun: ProfileScreen.new,
            ),
          ],
        ),
      ];
    }

    final ringkas = ref.watch(dashboardProvider).value;

    // Pengelolaan yang sudah ada di Sidik Studio disembunyikan untuk super
    // admin (keputusan 9 Des 2026); satu predikat: `UserRole.dikelolaDiStudio`.
    final disembunyikan = peran.dikelolaDiStudio;

    final bolehSetujui = ref.bolehkah(
      NamaIzin.kalibrasiSetujui,
      cadangan: peran.hakAdmin,
    );
    // SATU izin per menu. Sebelumnya `bolehMasterData` (dulu payung
    // `master-data.ubah`, lalu `standar.kelola`) menggerbangi EMPAT menu
    // sekaligus: Pelanggan, Standar, Impor Excel, Organisasi. Selama payungnya
    // nggak pernah dijawab server dia selalu jatuh ke `hakAdmin` dan keempatnya
    // kebetulan bener — tapi begitu namanya jadi izin NYATA, satu rute pindah
    // blok bikin tiga menu admin-only nyala buat orang yang bakal kena 403.
    final bolehStandar =
        !disembunyikan &&
        ref.bolehkah(NamaIzin.standarKelola, cadangan: peran.hakAdmin);
    final bolehPelanggan =
        !disembunyikan &&
        ref.bolehkah(NamaIzin.pelangganKelola, cadangan: peran.hakAdmin);
    final bolehRuangan =
        !disembunyikan &&
        ref.bolehkah(NamaIzin.ruanganKelola, cadangan: peran.hakAdmin);
    final bolehMetode =
        !disembunyikan &&
        ref.bolehkah(NamaIzin.metodeKelola, cadangan: peran.hakAdmin);
    final bolehTeknisi =
        !disembunyikan &&
        ref.bolehkah(NamaIzin.teknisiKelola, cadangan: peran.hakAdmin);
    final bolehImpor =
        !disembunyikan &&
        ref.bolehkah(NamaIzin.imporExcel, cadangan: peran.hakAdmin);
    final bolehOrganisasi = ref.bolehkah(
      NamaIzin.organisasiUbah,
      cadangan: peran.hakAdmin,
    );
    final bolehAkun = ref.bolehkah(
      NamaIzin.penggunaKelola,
      cadangan: peran.hakAdmin,
    );
    final bolehTtd = ref.bolehkah(
      NamaIzin.tandaTanganKelola,
      cadangan: peran.hakAdmin,
    );
    final bolehLogo = ref.bolehkah(
      NamaIzin.organisasiLogo,
      cadangan: peran.hakAdmin,
    );
    // Server belum punya izin `audit.*`; `/audit-logs` satu grup `role:admin`
    // dengan `/users`, jadi nebeng `pengguna.kelola` (lihat `AuditLogScreen`).
    final bolehAudit = bolehAkun;
    // Rumus nebeng `pengguna.kelola`, tapi ikut disembunyikan untuk super admin.
    final bolehRumus = bolehAkun && !disembunyikan;
    // Alur versi data acuan: izin TULIS dari server saja (cadangan false).
    // Menu jelajah Data Acuan tetap tidak ada di sini (Sidik Studio).
    final bolehAlurAcuan = !disembunyikan && bolehBukaAlurAcuan(ref);

    // Menu kerja harian SAMA PERSIS dengan menu HP (`main_shell.dart`,
    // `_MenuUtama`) per peran. Sebelum ini desktop sama sekali tidak memuat
    // Penugasan, Pelacakan, Jadwal, dan Draf — super admin di Windows cuma melihat delapan menu
    // sementara di HP empat belas (uji 5 Okt 2026).
    final penugasan = _Menu(
      id: 'penugasan',
      ikon: Icons.assignment_ind_outlined,
      label: l10n.penugasanJudul,
      bangun: PenugasanScreen.new,
    );
    final pelacakan = _Menu(
      id: 'pelacakan',
      ikon: Icons.local_shipping_outlined,
      label: l10n.telusuriJudul,
      bangun: TelusuriSertifikatScreen.new,
    );
    final jadwal = _Menu(
      id: 'jadwal',
      ikon: Icons.event_repeat_outlined,
      label: l10n.jadwalJudul,
      bangun: JadwalKalibrasiScreen.new,
    );
    final draf = _Menu(
      id: 'draf',
      ikon: Icons.edit_note,
      label: l10n.drafTitle,
      bangun: DrafScreen.new,
    );
    // Menu ringkas untuk admin/master-data (keputusan pemilik 12 Des 2026):
    // tanpa Operasional, Penugasan, Dokumen, dan Data Organisasi. Super admin
    // tetap penuh. Ini PENYARINGAN TAMPILAN saja; izin tetap di server.
    final menuRingkas = peran == UserRole.admin;
    final kerjaHarian = switch (peran) {
      // Semua menu admin + teknisi (Draf) — K-49-14.
      UserRole.superAdmin => [penugasan, pelacakan, draf, jadwal],
      UserRole.admin => [pelacakan, draf, jadwal],
      _ => [pelacakan],
    };

    return [
      if (!menuRingkas)
        _Seksi(
          judul: l10n.panelSeksiOperasional,
          menu: [
            _Menu(
              id: _Menu.ringkasan,
              ikon: Icons.space_dashboard_outlined,
              label: l10n.panelRingkasan,
              bangun: RingkasanScreen.new,
            ),
            _Menu(
              id: 'alur',
              ikon: Icons.account_tree_outlined,
              label: l10n.alurTitle,
              bangun: AlurKerjaScreen.new,
            ),
            if (bolehSetujui)
              _Menu(
                id: 'antrean',
                ikon: Icons.inbox_outlined,
                label: l10n.antreanTitle,
                angka: ringkas?.menungguApproval,
                bangun: AntreanApprovalScreen.new,
              ),
            _Menu(
              id: 'alat',
              ikon: Icons.straighten_outlined,
              label: l10n.navEquipment,
              angka: ringkas?.totalAlat,
              bangun: EquipmentListScreen.new,
            ),
          ],
        ),
      _Seksi(judul: l10n.menuKerjaHarian, menu: kerjaHarian),
      if (!menuRingkas)
        _Seksi(
          judul: l10n.panelSeksiDokumen,
          menu: [
            _Menu(
              id: 'riwayat',
              ikon: Icons.history_outlined,
              label: l10n.navHistory,
              angka: ringkas?.totalSertifikat,
              bangun: HistoryScreen.new,
            ),
            _Menu(
              id: 'arsip',
              ikon: Icons.folder_copy_outlined,
              label: l10n.profArsip,
              bangun: ArsipScreen.new,
            ),
          ],
        ),
      if (bolehPelanggan ||
          bolehStandar ||
          bolehRumus ||
          bolehRuangan ||
          bolehMetode ||
          bolehTeknisi)
        _Seksi(
          judul: l10n.menuMasterData,
          menu: [
            if (bolehPelanggan)
              _Menu(
                id: 'pelanggan',
                ikon: Icons.people_outline,
                label: l10n.profCustomers,
                bangun: CustomerListScreen.new,
              ),
            if (bolehStandar)
              _Menu(
                id: 'standar',
                ikon: Icons.science_outlined,
                label: l10n.standarTitle,
                bangun: StandardListScreen.new,
              ),
            // `...[ ]`, BUKAN `if` telanjang. Sebelum ini keempat menu ini
            // ditulis dengan indentasi seolah-olah keempatnya ikut
            // `if (bolehAkun)`, padahal collection-if tanpa spread cuma
            // mengikat SATU elemen berikutnya — jadi Ruangan, Metode, dan
            // Teknisi sebenarnya tampil tanpa syarat.
            //
            // Belum sempat kelihatan cuma karena `standar.kelola` dan
            // `pengguna.kelola` kebetulan sama-sama admin-only, jadi kedua
            // penjaganya selalu bernilai sama. Begitu keduanya berbeda —
            // satu role baru, atau satu rute pindah blok — tiga menu master
            // data muncul buat orang yang bakal ditolak 403 waktu menekannya.
            // Indentasinya bohong, dan compiler nggak punya alasan protes.
            // Rumus nebeng `pengguna.kelola`: dia layar pengaturan lab yang
            // PETA server belum punya entri sendirinya. Sisanya pakai izinnya
            // masing-masing.
            if (bolehRumus)
              _Menu(
                id: 'rumus',
                ikon: Icons.functions_outlined,
                label: l10n.rumusTitle,
                bangun: RumusListScreen.new,
              ),
            if (bolehRuangan)
              _Menu(
                id: 'ruangan',
                ikon: Icons.meeting_room_outlined,
                label: l10n.ruanganTitle,
                bangun: RuanganListScreen.new,
              ),
            if (bolehMetode)
              _Menu(
                id: 'metode',
                ikon: Icons.menu_book_outlined,
                label: l10n.metodeTitle,
                bangun: MetodeListScreen.new,
              ),
            if (bolehTeknisi)
              _Menu(
                id: 'teknisi',
                ikon: Icons.badge_outlined,
                label: l10n.teknisiTitle,
                bangun: TechnicianListScreen.new,
              ),
            if (bolehTeknisi)
              _Menu(
                id: 'teknisi-baru',
                ikon: Icons.person_add_alt_1_outlined,
                label: l10n.buatTekJudul,
                bangun: BuatTeknisiScreen.new,
              ),
          ],
        ),
      if (bolehImpor ||
          bolehOrganisasi ||
          bolehTtd ||
          bolehLogo ||
          bolehAudit ||
          bolehAlurAcuan)
        _Seksi(
          judul: l10n.panelSeksiSistem,
          menu: [
            if (bolehImpor)
              _Menu(
                id: 'impor',
                ikon: Icons.upload_file_outlined,
                label: l10n.importTitle,
                bangun: ImportExcelScreen.new,
              ),
            if (bolehOrganisasi && !menuRingkas)
              _Menu(
                id: 'organisasi',
                ikon: Icons.apartment_outlined,
                label: l10n.orgTitle,
                bangun: OrganizationScreen.new,
              ),
            if (bolehTtd)
              _Menu(
                id: 'ttd',
                ikon: Icons.draw_outlined,
                label: l10n.profTandaTangan,
                bangun: TandaTanganScreen.new,
              ),
            if (bolehLogo)
              _Menu(
                id: 'logo',
                ikon: Icons.image_outlined,
                label: l10n.logoOrgJudul,
                bangun: LogoOrganisasiScreen.new,
              ),
            if (bolehAudit)
              _Menu(
                id: 'audit',
                ikon: Icons.manage_search_outlined,
                label: l10n.auditJudul,
                bangun: AuditLogScreen.new,
              ),
            if (bolehAlurAcuan)
              _Menu(
                id: 'alur-acuan',
                ikon: Icons.dataset_outlined,
                label: l10n.alurAcuanJudul,
                bangun: PaketAlurAcuanScreen.new,
              ),
          ],
        ),
    ];
  }
}

// ------------------------------------------------------------------- struktur

class _Seksi {
  const _Seksi({required this.judul, required this.menu});

  final String judul;
  final List<_Menu> menu;
}

class _Menu {
  const _Menu({
    required this.id,
    required this.ikon,
    required this.label,
    required this.bangun,
    this.angka,
  });

  static const ringkasan = 'ringkasan';

  final String id;
  final IconData ikon;
  final String label;
  final Widget Function() bangun;

  /// Angka di kanan label. `null` = belum diketahui, jadi nggak digambar.
  final int? angka;
}

// -------------------------------------------------------------------- sidebar

class _Sidebar extends ConsumerWidget {
  const _Sidebar({
    required this.seksi,
    required this.dipilih,
    required this.cari,
    required this.onCari,
    required this.onPilih,
  });

  final List<_Seksi> seksi;
  final String dipilih;
  final String cari;
  final ValueChanged<String> onCari;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return ColoredBox(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Merek(),
          const Divider(height: 1, thickness: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: TextField(
              onChanged: onCari,
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.panelCariMenu,
                prefixIcon: const Icon(Icons.search, size: 18),
              ),
            ),
          ),
          Expanded(
            child: seksi.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        l10n.panelMenuKosong,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    children: [
                      for (final s in seksi) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.md,
                            AppSpacing.lg,
                            AppSpacing.xs,
                          ),
                          child: Text(
                            s.judul.toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        for (final m in s.menu)
                          _BarisMenu(
                            menu: m,
                            aktif: m.id == dipilih,
                            onTap: () => onPilih(m.id),
                          ),
                      ],
                    ],
                  ),
          ),
          const Divider(height: 1, thickness: 1),
          const _KakiSidebar(),
        ],
      ),
    );
  }
}

class _Merek extends ConsumerWidget {
  const _Merek();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Text(
              'S',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sidik Calibration',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  // Nomor akreditasi lab, bukan hiasan: ini yang bikin jelas
                  // panel-nya kepasang ke lab yang mana.
                  l10n.panelSubjudul('LK-285-IDN'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarisMenu extends StatelessWidget {
  const _BarisMenu({
    required this.menu,
    required this.aktif,
    required this.onTap,
  });

  final _Menu menu;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warna = aktif
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 1,
      ),
      child: Material(
        color: aktif
            ? theme.colorScheme.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            child: Row(
              children: [
                Icon(menu.ikon, size: 18, color: warna),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    menu.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: aktif ? theme.colorScheme.primary : null,
                      fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (menu.angka != null)
                  Text(
                    '${menu.angka}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keterangan sambungan di kaki sidebar.
///
/// Isinya sengaja **keadaan sambungan yang sebenarnya** (server mana, mode
/// apa), bukan angka-angka mesin lokal: app ini nembak API Laravel, jadi
/// nampilin ukuran berkas SQLite bakal jadi keterangan yang kelihatan
/// meyakinkan tapi bohong.
class _KakiSidebar extends StatelessWidget {
  const _KakiSidebar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gaya = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.5,
    );

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppConfig.apiBaseUrl, maxLines: 2, style: gaya),
          Text(
            AppConfig.useMock
                ? 'MOCK · tanpa server'
                : '${AppConfig.envLabel} · API langsung',
            style: gaya,
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- bilah atas

class _BilahAtas extends ConsumerWidget {
  const _BilahAtas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;

    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          children: [
            const Spacer(),
            const _PilSinkron(),
            const SizedBox(width: AppSpacing.sm),
            const NotificationBell(),
            const SakelarTema(),
            const SizedBox(width: AppSpacing.xs),
            _Avatar(nama: user?.nama ?? '?'),
          ],
        ),
      ),
    );
  }
}

/// Penanda sinkron realtime. Warnanya ngikut [AppConfig.realtimeAktif] — kalau
/// kunci Reverb belum dipasang, penandanya redup, bukan hijau bohongan.
class _PilSinkron extends StatelessWidget {
  const _PilSinkron();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final nyala = AppConfig.realtimeAktif;
    final warna = nyala ? theme.colorScheme.primary : theme.colorScheme.outline;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            nyala ? l10n.panelSinkronAktif : l10n.panelSinkronMati,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Inisial user + pintu ke Profil.
///
/// Profil sengaja **nggak** dikasih slot di sidebar: dia bukan tempat kerja,
/// dan di panel admin slot sidebar itu buat urusan lab. Tapi tetap harus ada
/// jalannya — tanpa ini nggak ada cara keluar akun di desktop.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.nama});

  final String nama;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final inisial = inisialNama(nama);

    return Tooltip(
      message: nama,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen())),
        child: CircleAvatar(
          radius: 18,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            inisial,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
            semanticsLabel: l10n.navProfile,
          ),
        ),
      ),
    );
  }
}
