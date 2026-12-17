import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../services/pindai_lembar_awan_service.dart';
import 'auth_provider.dart';

/// Klien `POST /v1/pindai-lembar`. Mode mock memakai tiruan yang menjawab
/// "tidak aktif", jadi alurnya jatuh ke ML Kit seperti saat server mematikan
/// fiturnya.
final pindaiLembarAwanServiceProvider = Provider<PindaiLembarAwanService>((
  ref,
) {
  if (AppConfig.useMock) return MockPindaiLembarAwanService();

  return ApiPindaiLembarAwanService(ref.watch(apiClientProvider));
});

/// Jalur pembaca awan dicoba? Di aplikasi: selalu (server yang memutuskan
/// lewat 503 `pembaca_awan_tidak_aktif`). Di bawah `flutter test`: TIDAK,
/// supaya tes lama tidak membuka jaringan/isolate kompresi tanpa sengaja (pola
/// yang sama dengan `pakaiPanelDesktopProvider`). Tes jalur awan menimpa
/// [bacaLembarAwanProvider] langsung.
final pembacaAwanAktifProvider = Provider<bool>(
  (ref) => !Platform.environment.containsKey('FLUTTER_TEST'),
);

/// Pembaca awan siap pakai: kecilkan -> kirim -> urai. Tidak pernah melempar;
/// `bacaan == null` = pakai ML Kit. Test menimpa provider ini.
typedef BacaLembarAwan =
    Future<HasilBacaAwan> Function(
      Uint8List jpeg, {
      String? petunjukAlat,
      String? kodeProfil,
      int? equipmentId,
    });

final bacaLembarAwanProvider = Provider<BacaLembarAwan>((ref) {
  if (!ref.watch(pembacaAwanAktifProvider)) {
    return (jpeg, {petunjukAlat, kodeProfil, equipmentId}) async =>
        (bacaan: null, galat: const GalatPembacaAwan(JenisGalatAwan.dimatikan));
  }
  final service = ref.watch(pindaiLembarAwanServiceProvider);

  return (jpeg, {petunjukAlat, kodeProfil, equipmentId}) => bacaLembarAwanAman(
    service: service,
    bacaToken: () => ref.read(tokenStorageProvider).read(),
    jpeg: jpeg,
    petunjukAlat: petunjukAlat,
    kodeProfil: kodeProfil,
    equipmentId: equipmentId,
  );
});
