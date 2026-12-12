/// Memilih implementasi `abiApkSaatIni()` sesuai platform:
///
///   - punya `dart:ffi` (Android, iOS, desktop) → `abi_apk_io.dart` (pakai `Abi`)
///   - tanpa `dart:ffi` (web)                   → `abi_apk_stub.dart` (selalu `null`)
///
/// Tanpa pemisahan ini, `import 'dart:ffi'` di jalur APK membuat
/// `flutter build web` gagal dikompilasi.
library;

export 'abi_apk_stub.dart' if (dart.library.ffi) 'abi_apk_io.dart';
