import 'package:flutter/material.dart';

import '../models/notification_item.dart';
import '../screens/notification/notification_screen.dart';

/// Kunci navigator aplikasi — satu-satunya cara berpindah layar dari LUAR
/// pohon widget.
///
/// Dibutuhkan karena notifikasi diketuk di tempat yang nggak punya
/// `BuildContext`: bilah notifikasi sistem operasi, dan pesan Firebase yang
/// membuka aplikasi dari keadaan mati. Dua-duanya masuk lewat callback biasa,
/// bukan lewat widget.
///
/// Dipakai SEMPIT — cuma dua hal: tautan notifikasi di atas, dan membuka
/// layar kamera "Foto lembar kerja" dari `KameraAplikasiSumberFoto`
/// (`SumberFoto.ambil` tidak membawa `BuildContext`; hanya aktif bila saklar
/// `KAMERA_SENDIRI` menyala). Navigasi di dalam layar tetap lewat
/// `Navigator.of(context)`, karena yang lewat kunci global nggak kelihatan di
/// pohon widget dan lebih susah dilacak waktu ada yang salah.
final navigatorKey = GlobalKey<NavigatorState>();

/// Buka layar tujuan notifikasi dari luar pohon widget.
///
/// Diam kalau navigatornya belum terpasang — itu keadaan nyata, bukan
/// kemungkinan: pesan yang membuka aplikasi dari keadaan mati sampai duluan
/// sebelum `MaterialApp` selesai dibangun. Yang salah bukan tautannya; cuma
/// belum ada layar buat mendarat.
void bukaTautanDariLuar(NotifTautan? tautan) {
  if (tautan == null) return;

  final context = navigatorKey.currentContext;
  if (context == null) return;

  bukaTautanNotifikasi(context, tautan);
}

/// Bentuk tautan yang dibawa notifikasi sistem: `tipe:id`.
///
/// Satu bentuk buat dua jalur — muatan `payload` notifikasi lokal (yang
/// dinyalakan Reverb) dan `data` pesan Firebase. Kalau dibedakan, cepat atau
/// lambat satu jalur ikut berubah dan yang lain ketinggalan, dan gejalanya
/// cuma "ketukannya nggak ngapa-ngapain" — nggak ada error sama sekali.
String? sandiTautan(NotifTautan? tautan) =>
    tautan == null ? null : '${tautan.tipe}:${tautan.id}';

/// Kebalikan [sandiTautan]. `null` kalau bentuknya nggak dikenal — lebih baik
/// diam daripada mendarat di layar yang salah.
NotifTautan? bacaTautan(String? sandi) {
  if (sandi == null || sandi.isEmpty) return null;

  final potong = sandi.split(':');
  if (potong.length != 2) return null;

  final id = int.tryParse(potong[1]);
  if (id == null) return null;

  return NotifTautan(tipe: potong[0], id: id);
}

/// Tipe tautan untuk layar "Akun menunggu".
const tipeTautanAkunMenunggu = 'akun_menunggu';

/// Push "akun baru menunggu persetujuan" → [NotifTautan] ke layar daftar.
/// Diterima: `tautan_tipe` = `akun_menunggu`/`akun-menunggu` (id boleh
/// kosong atau id akunnya), atau `tujuan` = `akun-menunggu`,
/// `/akun-menunggu`, `akun_menunggu`, dengan atau tanpa `/id`. `null` bila
/// bukan.
NotifTautan? tautanAkunMenunggu(String? tujuan, Object? tipe) {
  bool cocok(String s) {
    final b = s.trim().replaceFirst(RegExp(r'^/+'), '').split(RegExp('[/:]'));
    return b.isNotEmpty &&
        b.first.replaceAll('-', '_') == tipeTautanAkunMenunggu;
  }

  if ((tipe is String && cocok(tipe)) || (tujuan != null && cocok(tujuan))) {
    return const NotifTautan(tipe: tipeTautanAkunMenunggu, id: 0);
  }
  return null;
}

/// Tujuan deep-link dari server (`data.tujuan` pada push FCM): `tipe:id`,
/// `tipe/id`, atau `/tipe/id`. `null` kalau bentuknya tidak dikenal — diam,
/// bukan menebak layar.
NotifTautan? bacaTujuan(String? tujuan) {
  if (tujuan == null) return null;
  final bersih = tujuan.trim().replaceFirst(RegExp(r'^/+'), '');
  return bacaTautan(bersih.replaceFirst('/', ':'));
}
