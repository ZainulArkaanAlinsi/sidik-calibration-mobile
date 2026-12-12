/// Pengganti `abi_apk_io.dart` untuk platform TANPA `dart:ffi` (web).
///
/// `package:tflite_flutter` dan `Abi` dari `dart:ffi` tidak bisa dikompilasi
/// untuk web (`flutter build web` gagal: "Dart library 'dart:ffi' is not
/// available on this platform"). Web tidak pernah mengunduh atau memasang APK,
/// jadi tidak ada ABI yang relevan: selalu `null`.
String? abiApkSaatIni() => null;
