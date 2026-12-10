import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/core/theme/app_theme.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/user.dart';
import 'package:sidik_calibration/providers/auth_provider.dart';
import 'package:sidik_calibration/providers/master_data_provider.dart';
import 'package:sidik_calibration/screens/penugasan/penugasan_buat_screen.dart';
import 'package:sidik_calibration/services/mock_auth_service.dart';
import 'package:sidik_calibration/services/token_storage.dart';
import 'package:sidik_calibration/services/user_service.dart';

class _UserMacet implements UserService {
  final selesai = Completer<List<User>>();

  @override
  Future<List<User>> daftar(String token, {String? status}) => selesai.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UserGagal implements UserService {
  @override
  Future<List<User>> daftar(String token, {String? status}) async =>
      throw Exception('x');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _buka(WidgetTester tester, UserService svc) async {
  await tester.binding.setSurfaceSize(const Size(800, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tokenStorageProvider.overrideWithValue(
          InMemoryTokenStorage('mock-token-1'),
        ),
        authServiceProvider.overrideWithValue(
          MockAuthService(jeda: Duration.zero),
        ),
        userServiceProvider.overrideWithValue(svc),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PenugasanBuatScreen(),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('daftar teknisi masih dimuat: bukan "belum ada teknisi"', (
    tester,
  ) async {
    await _buka(tester, _UserMacet());
    expect(find.text('Belum ada teknisi aktif.'), findsNothing);
    expect(
      find.byType(LinearProgressIndicator, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('daftar teknisi gagal dimuat: pesan galat + coba lagi', (
    tester,
  ) async {
    await _buka(tester, _UserGagal());
    await tester.pumpAndSettle();
    expect(find.text('Belum ada teknisi aktif.'), findsNothing);
    expect(find.text('Daftar teknisi belum bisa dimuat.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
