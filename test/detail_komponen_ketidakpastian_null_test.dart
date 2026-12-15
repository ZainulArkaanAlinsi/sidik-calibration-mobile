import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/calibration_detail.dart';
import 'package:sidik_calibration/providers/auth_provider.dart';
import 'package:sidik_calibration/providers/history_provider.dart';
import 'package:sidik_calibration/screens/history/calibration_detail_screen.dart';
import 'package:sidik_calibration/services/approval_service.dart';
import 'package:sidik_calibration/services/history_service.dart';
import 'package:sidik_calibration/services/mock_auth_service.dart';
import 'package:sidik_calibration/services/pdf_downloader.dart';
import 'package:sidik_calibration/services/token_storage.dart';

/// Type A/B, uc, dan k yang `null` dari server (jenis alat yang masternya tak
/// punya kolom itu) tidak boleh dibaca 0 dan tidak boleh tampil "0.000000".
Map<String, dynamic> _sesi({required bool lengkap}) => {
  'id': 72,
  'nomor_sesi': 'DEMO-NULL',
  'tanggal_kalibrasi': '2026-08-26T00:00:00.000Z',
  'status': 'disetujui',
  'desimal': 2,
  'equipment': {'nama_alat': 'pH Meter'},
  'teknisi': {'nama': 'Teknisi Sidik'},
  'hasil': {'keputusan': null},
  'titik': [
    {
      'titik_ke': 1,
      'titik_ukur': 4.01,
      'satuan': 'pH',
      'desimal': 2,
      'rata_rata': 4.02,
      'koreksi': -0.01,
      'standar_deviasi': 0.1,
      'ketidakpastian_diperluas': 0.05,
      if (lengkap) ...{
        'type_a': 0.0123,
        'type_b': 0.0234,
        'ketidakpastian_gabungan': 0.0345,
        'faktor_cakupan_k': 2.0,
      },
    },
  ],
  'pembacaan_mentah': const <Map<String, dynamic>>[],
};

class _Hist extends MockHistoryService {
  _Hist(this.lengkap);
  final bool lengkap;

  @override
  Future<CalibrationDetail> ambilDetail(String token, int id) async =>
      CalibrationDetail.fromJson(_sesi(lengkap: lengkap));
}

void main() {
  Future<void> buka(WidgetTester tester, HistoryService service) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(
            InMemoryTokenStorage('mock-token-1'),
          ),
          authServiceProvider.overrideWithValue(MockAuthService()),
          historyServiceProvider.overrideWithValue(service),
          approvalServiceProvider.overrideWithValue(MockApprovalService()),
          pdfDownloaderProvider.overrideWithValue(MockPdfDownloader()),
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CalibrationDetailScreen(calibrationId: 72),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
  }

  test('model: type_a/type_b/uc/k null tetap null, bukan 0', () {
    final t = CalibrationDetail.fromJson(_sesi(lengkap: false)).titik.first;
    expect(t.typeA, isNull);
    expect(t.typeB, isNull);
    expect(t.ketidakpastianGabungan, isNull);
    expect(t.faktorCakupanK, isNull);
    final l = CalibrationDetail.fromJson(_sesi(lengkap: true)).titik.first;
    expect(l.typeA, 0.0123);
    expect(l.typeB, 0.0234);
  });

  testWidgets('layar: nilai ada tampil, null tampil tanda strip', (
    tester,
  ) async {
    await buka(tester, _Hist(true));
    expect(find.text('0.012300'), findsWidgets);
    expect(find.text('0.023400'), findsWidgets);
  });

  testWidgets('layar: null tidak tampil 0.000000', (tester) async {
    await buka(tester, _Hist(false));
    expect(find.text('0.000000'), findsNothing);
    expect(find.text('—'), findsWidgets);
  });
}
