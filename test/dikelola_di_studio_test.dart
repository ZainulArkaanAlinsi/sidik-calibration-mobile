import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sidik_calibration/app.dart';
import 'package:sidik_calibration/models/izin.dart';
import 'package:sidik_calibration/models/user.dart';
import 'package:sidik_calibration/providers/auth_provider.dart';
import 'package:sidik_calibration/providers/dashboard_provider.dart';
import 'package:sidik_calibration/providers/equipment_provider.dart';
import 'package:sidik_calibration/providers/izin_provider.dart';
import 'package:sidik_calibration/providers/notification_provider.dart';
import 'package:sidik_calibration/providers/platform_provider.dart';
import 'package:sidik_calibration/screens/profile/profile_screen.dart';
import 'package:sidik_calibration/screens/settings/kelola_lab_screen.dart';
import 'package:sidik_calibration/screens/super_admin/pengelolaan_super_admin_screen.dart';
import 'package:sidik_calibration/services/dashboard_service.dart';
import 'package:sidik_calibration/services/equipment_service.dart';
import 'package:sidik_calibration/services/izin_service.dart';
import 'package:sidik_calibration/services/mock_auth_service.dart';
import 'package:sidik_calibration/services/notification_service.dart';
import 'package:sidik_calibration/services/token_storage.dart';

import 'support/lewati_onboarding.dart';
import 'support/super_admin_uji.dart';

/// Keputusan pemilik 9 Des 2026: pengelolaan yang sudah ada di Sidik Studio
/// tidak tampil di aplikasi lab untuk super admin. Admin & teknisi tidak
/// berubah. PNG hanya ditulis bila `SIDIK_PNG_DIR` diisi (di luar repo).
void main() {
  setUpAll(muatFontSa);

  final folder = Platform.environment['SIDIK_PNG_DIR'];
  if (folder != null) Directory(folder).createSync(recursive: true);

  test('predikat tunggal: hanya super admin', () {
    expect(UserRole.superAdmin.dikelolaDiStudio, isTrue);
    expect(UserRole.admin.dikelolaDiStudio, isFalse);
    expect(UserRole.teknisi.dikelolaDiStudio, isFalse);
    expect(UserRole.viewer.dikelolaDiStudio, isFalse);
    expect(null.dikelolaDiStudio, isFalse);
  });

  Future<void> potret(WidgetTester tester, GlobalKey kunci, String nama) async {
    if (folder == null) return;
    final batas = tester.renderObject<RenderRepaintBoundary>(find.byKey(kunci));
    await tester.runAsync(() async {
      final gambar = await batas.toImage(pixelRatio: 2.0);
      final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
      debugDisableShadows = true;
      File(
        '$folder/${nama.replaceAll('SESUDAH', Platform.environment['SIDIK_PNG_SUFIKS'] ?? 'SESUDAH')}.png',
      ).writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<GlobalKey> pasang(
    WidgetTester tester,
    Widget layar, {
    required String token,
    required Izin izin,
    double lebar = 392,
    double tinggi = 1800,
  }) async {
    final kunci = GlobalKey();
    if (folder != null) debugDisableShadows = false;
    aturLayar(tester, lebar, tinggi);
    await tester.pumpWidget(
      bungkusSa(layar, token: token, izin: izin, kunciLatar: kunci),
    );
    await selesaikan(tester);
    return kunci;
  }

  const adaDiLab = <String>[
    'Pelanggan',
    'Standar Acuan',
    'Data Teknisi',
    'Buat akun teknisi',
    'Metode Kalibrasi',
    'Rumus Kalibrasi',
    'Ruangan Lab',
    'Import Excel',
  ];

  group('Kelola lab', () {
    testWidgets('super admin: semua entri Studio hilang, sisanya tetap', (
      tester,
    ) async {
      final k = await pasang(
        tester,
        const KelolaLabScreen(),
        token: tokenSuperAdmin,
        izin: izinSuperAdmin,
      );
      await potret(tester, k, 'kelola-lab-super-admin-SESUDAH');
      for (final t in adaDiLab) {
        expect(find.text(t), findsNothing, reason: t);
      }
      // Grup yang kosong ikut hilang, tidak tersisa judul yatim.
      expect(find.text('METODE & RUANGAN'), findsNothing);
      // Tanda tangan + Organisasi tetap untuk semua; hub SA tetap (Ganti sandi).
      expect(find.text('Tanda Tangan Sertifikat'), findsOneWidget);
      expect(find.text('Data Organisasi'), findsOneWidget);
      expect(find.text('Pengelolaan Super Admin'), findsOneWidget);
    });

    testWidgets('admin: tidak berubah', (tester) async {
      final k = await pasang(
        tester,
        const KelolaLabScreen(),
        token: tokenAdmin,
        izin: izinAdmin,
      );
      await potret(tester, k, 'kelola-lab-admin-SESUDAH');
      for (final t in adaDiLab) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.text('METODE & RUANGAN'), findsOneWidget);
    });

    testWidgets('teknisi: tidak berubah (Kelola lab tidak dibuka teknisi, '
        'predikat tidak menyentuhnya)', (tester) async {
      await pasang(
        tester,
        const KelolaLabScreen(),
        token: tokenTeknisi,
        izin: izinTeknisi,
      );
      debugDisableShadows = true; // tanpa potret: kembalikan
      expect(find.text('Pengelolaan Super Admin'), findsNothing);
      expect(find.text('Tanda Tangan Sertifikat'), findsOneWidget);
    });
  });

  group('hub Pengelolaan Super Admin', () {
    testWidgets('super admin: Pengguna & Pelanggan hilang, Ganti sandi tetap', (
      tester,
    ) async {
      final k = await pasang(
        tester,
        const PengelolaanSuperAdminScreen(),
        token: tokenSuperAdmin,
        izin: izinSuperAdmin,
        tinggi: 700,
      );
      await potret(tester, k, 'hub-sa-super-admin-SESUDAH');
      expect(find.byKey(const Key('pintu-pengguna')), findsNothing);
      expect(find.byKey(const Key('pintu-pelanggan')), findsNothing);
      expect(find.byKey(const Key('pintu-ganti-sandi')), findsOneWidget);
    });
  });

  group('Profil', () {
    testWidgets('daftar (lebar): super admin tanpa Pelanggan/Standar/Rumus/'
        'Ruangan/Metode, Organisasi + Tanda tangan tetap', (tester) async {
      final k = await pasang(
        tester,
        const ProfileScreen(),
        token: tokenSuperAdmin,
        izin: izinSuperAdmin,
        lebar: 800,
        tinggi: 2400,
      );
      await potret(tester, k, 'profil-daftar-super-admin-SESUDAH');
      for (final t in [
        'Pelanggan',
        'Standar Acuan',
        'Rumus Kalibrasi',
        'Ruangan Lab',
        'Metode Kalibrasi',
      ]) {
        expect(find.text(t), findsNothing, reason: t);
      }
      expect(find.text('Data Organisasi'), findsOneWidget);
      expect(find.text('Tanda Tangan Sertifikat'), findsOneWidget);
    });

    testWidgets('daftar (lebar): admin tidak berubah', (tester) async {
      final k = await pasang(
        tester,
        const ProfileScreen(),
        token: tokenAdmin,
        izin: izinAdmin,
        lebar: 800,
        tinggi: 2400,
      );
      await potret(tester, k, 'profil-daftar-admin-SESUDAH');
      for (final t in [
        'Pelanggan',
        'Standar Acuan',
        'Rumus Kalibrasi',
        'Ruangan Lab',
        'Metode Kalibrasi',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });

    for (final (peran, token, izin, ada) in [
      ('super admin', tokenSuperAdmin, izinSuperAdmin, false),
      ('admin', tokenAdmin, izinAdmin, true),
    ]) {
      testWidgets('carousel HP: $peran ${ada ? 'melihat' : 'tidak melihat'} '
          'pintasan Pelanggan & Standar', (tester) async {
        final k = await pasang(
          tester,
          const ProfileScreen(),
          token: token,
          izin: izin,
          tinggi: 800,
        );
        await potret(
          tester,
          k,
          'profil-carousel-${ada ? 'admin' : 'super-admin'}-SESUDAH',
        );
        // Halaman admin = halaman ketiga carousel.
        await tester.drag(find.byType(PageView), const Offset(-392, 0));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(PageView), const Offset(-392, 0));
        await tester.pumpAndSettle();
        expect(find.text('Tanda Tangan Sertifikat'), findsOneWidget);
        expect(find.text('Pelanggan'), ada ? findsOneWidget : findsNothing);
        expect(find.text('Standar Acuan'), ada ? findsOneWidget : findsNothing);
      });
    }
  });

  group('Panel desktop (sidebar)', () {
    Widget app(String token) => ProviderScope(
      overrides: [
        lewatiOnboarding,
        pakaiPanelDesktopProvider.overrideWithValue(true),
        tokenStorageProvider.overrideWithValue(InMemoryTokenStorage(token)),
        authServiceProvider.overrideWithValue(MockAuthService()),
        dashboardServiceProvider.overrideWithValue(
          MockDashboardService(jeda: Duration.zero),
        ),
        notificationServiceProvider.overrideWithValue(
          MockNotificationService(jeda: Duration.zero),
        ),
        equipmentServiceProvider.overrideWithValue(MockEquipmentService()),
        izinServiceProvider.overrideWithValue(MockIzinService()),
      ],
      child: const SidikApp(),
    );

    Future<void> buka(WidgetTester tester, String token) async {
      await tester.binding.setSurfaceSize(const Size(1440, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(app(token));
      await tester.pumpAndSettle();
    }

    testWidgets('super admin: Pelanggan/Standar/Teknisi/Rumus/Impor hilang', (
      tester,
    ) async {
      await buka(tester, tokenSuperAdmin);
      expect(find.text('DOKUMEN'), findsOneWidget);
      for (final t in [
        'Pelanggan',
        'Standar Acuan',
        'Data Teknisi',
        'Buat akun teknisi',
        'Rumus Kalibrasi',
        'Ruangan Lab',
        'Metode Kalibrasi',
        'Import Excel',
      ]) {
        expect(find.text(t), findsNothing, reason: t);
      }
      expect(find.text('Tanda Tangan Sertifikat'), findsOneWidget);
    });

    testWidgets('admin: entri tetap ada', (tester) async {
      await buka(tester, tokenAdmin);
      for (final t in [
        'Pelanggan',
        'Standar Acuan',
        'Data Teknisi',
        'Import Excel',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
    });
  });
}
