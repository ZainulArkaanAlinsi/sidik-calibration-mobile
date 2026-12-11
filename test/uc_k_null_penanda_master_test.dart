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

/// uc / k / U95 `null` dari API (master `#REF!`) tampil `#REF!`, tidak pernah 0.
void main() {
  Map<String, dynamic> titikJson({bool galat = true}) => {
    'titik_ke': 2,
    'titik_ukur': 10,
    'rata_rata': 10.01,
    'jumlah_pengulangan': 5,
    'ketidakpastian_gabungan': galat ? null : 0.0123,
    'faktor_cakupan_k': galat ? null : 2.0,
    'ketidakpastian_diperluas': galat ? null : 0.0246,
    'derajat_kebebasan_efektif': null,
  };

  test('parse null -> tetap null, bukan 0', () {
    final t = MeasurementResult.fromJson(titikJson());
    expect(t.ketidakpastianGabungan, isNull);
    expect(t.faktorCakupanK, isNull);
    expect(t.ketidakpastianDiperluas, isNull);
    expect(t.adaGalatMaster, isTrue);
    expect(penandaGalatMaster, '#REF!');
  });

  test('parse angka tetap angka', () {
    final t = MeasurementResult.fromJson(titikJson(galat: false));
    expect(t.ketidakpastianGabungan, 0.0123);
    expect(t.faktorCakupanK, 2.0);
    expect(t.adaGalatMaster, isFalse);
  });

  testWidgets('layar detail menulis #REF! untuk uc, k, U95 null', (
    tester,
  ) async {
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
          historyServiceProvider.overrideWithValue(_HistoryGalat(titikJson())),
          approvalServiceProvider.overrideWithValue(MockApprovalService()),
          pdfDownloaderProvider.overrideWithValue(MockPdfDownloader()),
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CalibrationDetailScreen(calibrationId: 71),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // uc, k, U95 di rantai hitung + U95 di tabel hasil.
    expect(find.text('#REF!'), findsAtLeastNWidgets(3));
  });
}

class _HistoryGalat extends MockHistoryService {
  _HistoryGalat(this.titik);
  final Map<String, dynamic> titik;

  @override
  Future<CalibrationDetail> ambilDetail(String token, int id) async =>
      CalibrationDetail.fromJson({
        'id': 71,
        'nomor_sesi': 'DEMO-TIMER',
        'tanggal_kalibrasi': '2024-12-03T00:00:00.000Z',
        'status': 'disetujui',
        'desimal': 2,
        'equipment': {'nama_alat': 'Timer'},
        'teknisi': {'nama': 'Teknisi Sidik'},
        'hasil': {'keputusan': null},
        'titik': [titik],
      });
}
