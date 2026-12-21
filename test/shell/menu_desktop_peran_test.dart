import 'package:flutter/material.dart';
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
import 'package:sidik_calibration/providers/pengendalian_provider.dart';
import 'package:sidik_calibration/providers/platform_provider.dart';
import 'package:sidik_calibration/services/dashboard_service.dart';
import 'package:sidik_calibration/services/equipment_service.dart';
import 'package:sidik_calibration/services/izin_service.dart';
import 'package:sidik_calibration/services/mock_auth_service.dart';
import 'package:sidik_calibration/services/notification_service.dart';
import 'package:sidik_calibration/services/pelacakan_service.dart';
import 'package:sidik_calibration/services/penugasan_service.dart';
import 'package:sidik_calibration/services/token_storage.dart';

import '../support/lewati_onboarding.dart';

/// Menu panel desktop per peran: admin/master-data dapat menu ringkas, super
/// admin tetap penuh. Penyaringan TAMPILAN saja; izin tetap di server.
void main() {
  Future<void> buka(WidgetTester tester, String token, UserRole peran) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          lewatiOnboarding,
          pakaiPanelDesktopProvider.overrideWithValue(true),
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage(token)),
          authServiceProvider.overrideWithValue(
            MockAuthService(jeda: Duration.zero),
          ),
          dashboardServiceProvider.overrideWithValue(
            MockDashboardService(jeda: Duration.zero),
          ),
          notificationServiceProvider.overrideWithValue(
            MockNotificationService(jeda: Duration.zero),
          ),
          equipmentServiceProvider.overrideWithValue(MockEquipmentService()),
          izinServiceProvider.overrideWithValue(
            MockIzinService(
              izin: Izin(role: peran, boleh: const {'x.y'}),
            ),
          ),
          pelacakanServiceProvider.overrideWithValue(MockPelacakanService()),
          penugasanServiceProvider.overrideWithValue(MockPenugasanService()),
        ],
        child: const SidikApp(),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('admin: tanpa Operasional, Penugasan, Dokumen, Data Organisasi', (
    tester,
  ) async {
    await buka(tester, 'mock-token-1', UserRole.admin);
    expect(find.text('KERJA HARIAN'), findsOneWidget);
    expect(find.text('OPERASIONAL'), findsNothing);
    expect(find.text('DOKUMEN'), findsNothing);
    expect(find.text('Penugasan'), findsNothing);
    expect(find.text('Data Organisasi'), findsNothing);
    expect(find.text('Tanda Tangan Sertifikat'), findsWidgets);
  });

  testWidgets('super admin: menu penuh tidak berubah', (tester) async {
    await buka(tester, 'mock-token-5', UserRole.superAdmin);
    expect(find.text('OPERASIONAL'), findsWidgets);
    expect(find.text('DOKUMEN'), findsWidgets);
    expect(find.text('Penugasan'), findsWidgets);
    expect(find.text('Data Organisasi'), findsWidgets);
  });
}
