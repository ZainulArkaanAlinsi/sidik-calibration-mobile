import 'dart:ffi' show Abi;

/// Nama ABI APK terpisah (`--split-per-abi`) yang cocok dengan aplikasi yang
/// SEDANG JALAN, atau `null` bila bukan Android ARM.
///
/// Memakai `Abi.current()` (ABI proses Dart ini), bukan ABI perangkat: aplikasi
/// yang terpasang adalah APK ABI itu, jadi penggantinya harus ABI yang sama.
///
/// Versi untuk platform dengan `dart:ffi` (Android, iOS, desktop). Web memakai
/// `abi_apk_stub.dart` lewat `abi_apk.dart`, karena `dart:ffi` tidak ada di web.
String? abiApkSaatIni() {
  if (Abi.current() == Abi.androidArm64) return 'arm64-v8a';
  if (Abi.current() == Abi.androidArm) return 'armeabi-v7a';

  return null;
}
