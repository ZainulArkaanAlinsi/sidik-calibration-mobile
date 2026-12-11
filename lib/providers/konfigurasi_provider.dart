import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../models/izin.dart';
import 'auth_provider.dart';
import 'calibration_input_provider.dart';
import 'equipment_provider.dart';
import 'izin_provider.dart';
import 'lembar_kerja_provider.dart'
    show lembarKerjaProvider, lembarKotorProvider;
import 'master_data_provider.dart';

/// Kunci simpanan ringan untuk versi konfigurasi terakhir yang terlihat.
const kunciKonfigurasiVersi = 'konfigurasi_versi.v1';

/// Jeda minimum antar pemeriksaan bila server mengirim `konfigurasi_versi`.
const jedaPeriksaKonfigurasi = Duration(seconds: 30);

/// Jeda minimum bila server TIDAK mengirimnya (server lama): pemeriksaan
/// hanya memuat ulang izin, jadi dijarangkan.
const jedaPeriksaTanpaVersi = Duration(seconds: 60);

/// Jeda minimum antar pembatalan izin akibat `503 fitur_dimatikan` — satu
/// layar bisa melepas beberapa permintaan sekaligus.
const jedaBatalIzin503 = Duration(seconds: 5);

/// Mengetahui kapan konfigurasi lab di server (saklar fitur, standar,
/// kemampuan/CMC, alat, pelanggan, peran) berubah, lalu membuang salinan di
/// memori supaya ditarik ulang. TANPA tampilan: hanya perilaku.
///
/// Dipisah dari Riverpod supaya logika versi/debounce bisa diuji murni.
class PemantauKonfigurasi {
  PemantauKonfigurasi({
    required this.sudahMasuk,
    required this.ambilIzin,
    required this.bacaTersimpan,
    required this.tulisTersimpan,
    required this.setelahBerubah,
    DateTime Function()? jam,
  }) : _jam = jam ?? DateTime.now;

  final bool Function() sudahMasuk;

  /// Tarik `/me/permissions`. `segar: true` = paksa ke server;
  /// `false` = pakai yang baru saja dimuat (mis. sesaat sesudah login).
  final Future<Izin> Function({required bool segar}) ambilIzin;

  final Future<String?> Function() bacaTersimpan;
  final Future<void> Function(String versi) tulisTersimpan;

  /// Buang standar, kategori, alat, pelanggan. Izin sudah segar karena baru
  /// ditarik dalam pemeriksaan yang sama.
  final void Function() setelahBerubah;

  final DateTime Function() _jam;

  DateTime? _terakhir;
  Duration _jeda = jedaPeriksaKonfigurasi;
  String? _versi;
  bool _berjalan = false;

  /// Versi terakhir yang dikenal (memori, lalu simpanan).
  String? get versiTerakhir => _versi;

  /// Periksa versi konfigurasi. Aman dipanggil sesering apa pun: dilewati bila
  /// belum login, sedang berjalan, atau masih dalam jeda.
  ///
  /// [paksa] = lewati jeda (tetap tidak jalan bila belum login / sedang
  /// berjalan). Dipakai saat app kembali ke depan: pemilik menekan tombol di
  /// Studio lalu membuka HP, dan 30 dtk jeda dari pemeriksaan sebelumnya tidak
  /// boleh membuat perubahan standar baru tampak beberapa menit kemudian.
  Future<void> periksa({bool segar = true, bool paksa = false}) async {
    if (!sudahMasuk() || _berjalan) return;

    final sekarang = _jam();
    final terakhir = _terakhir;
    if (!paksa && terakhir != null && sekarang.difference(terakhir) < _jeda) {
      return;
    }

    _berjalan = true;
    _terakhir = sekarang;
    try {
      final izin = await ambilIzin(segar: segar);
      final baru = izin.konfigurasiVersi;

      if (baru == null) {
        // Server lama / tidak mengirim: "tidak tahu". Izin sudah dimuat ulang
        // oleh pemanggilan di atas; tidak ada yang lain dibuang.
        _jeda = jedaPeriksaTanpaVersi;
        return;
      }
      _jeda = jedaPeriksaKonfigurasi;

      final lama = _versi ?? await bacaTersimpan();
      _versi = baru;
      if (lama == baru) return;

      await tulisTersimpan(baru);
      // Tanpa pembanding sebelumnya = pertama kali: ini garis dasar, data yang
      // baru dimuat app sudah sesuai.
      if (lama != null) setelahBerubah();
    } catch (_) {
      // Pemeriksaan latar tidak boleh mengganggu layar. Coba lagi nanti.
    } finally {
      _berjalan = false;
    }
  }
}

final pemantauKonfigurasiProvider = Provider<PemantauKonfigurasi>((ref) {
  // Lahir ulang per akun: ganti akun = garis dasar baru.
  ref.watch(authProvider.select((s) => s.value?.id));

  return PemantauKonfigurasi(
    sudahMasuk: () => ref.read(authProvider).value != null,
    ambilIzin: ({required bool segar}) => segar
        ? ref.refresh(izinProvider.future)
        : ref.read(izinProvider.future),
    bacaTersimpan: () async {
      try {
        final prefs = await SharedPreferences.getInstance().timeout(
          const Duration(seconds: 2),
        );
        return prefs.getString(kunciKonfigurasiVersi);
      } catch (_) {
        return null;
      }
    },
    tulisTersimpan: (v) async {
      try {
        final prefs = await SharedPreferences.getInstance().timeout(
          const Duration(seconds: 2),
        );
        await prefs.setString(kunciKonfigurasiVersi, v);
      } catch (_) {
        // Hanya optimasi garis dasar antar-peluncuran.
      }
    },
    setelahBerubah: () {
      ref.invalidate(standardListProvider);
      // Layar Standar Acuan (CRUD) dan lembar kerja yang terbuka: baris
      // "Standard Used" dibangun server dari tautan standar ↔ alat (Studio).
      // Lembar yang sedang diketik tidak ditarik ulang (lihat `lembarKotorProvider`);
      // dibuka berikutnya menarik sendiri.
      ref.invalidate(standardCrudProvider);
      if (!ref.read(lembarKotorProvider.notifier).ada) {
        ref.invalidate(lembarKerjaProvider);
      }
      ref.invalidate(categoryListProvider);
      ref.invalidate(categoryDetailProvider);
      ref.invalidate(equipmentProvider);
      ref.invalidate(customerProvider);
    },
  );
});

/// Jalur yang 401-nya BUKAN tanda sesi mati (kredensial salah, dll).
const _jalurAuthTanpaSesi = {
  '/login',
  '/logout',
  '/logout-all',
  '/forgot-password',
  '/reset-password',
  '/daftar', // pendaftaran mandiri (5 Des); API tidak punya /register
};

/// Menangani jawaban gagal dari [ApiClient.pengamatGagal].
///
/// - `503` + `kode: fitur_dimatikan` → izin dimuat ulang segera.
/// - `401` pada permintaan bertoken, bukan endpoint auth → sesi dibuang.
class PenangkapGagalApi {
  PenangkapGagalApi(this._ref, {DateTime Function()? jam})
    : _jam = jam ?? DateTime.now;

  final Ref _ref;
  final DateTime Function() _jam;
  DateTime? _terakhirBatalIzin;

  void tangani(
    int status,
    String jalur,
    Map<String, dynamic> body,
    String? token,
  ) {
    if (status == 503 && body['kode'] == 'fitur_dimatikan') {
      _batalkanIzin();
    } else if (status == 401 && token != null) {
      if (_jalurAuthTanpaSesi.contains(jalur)) return;
      unawaited(_sesiBerakhir(token));
    }
  }

  void _batalkanIzin() {
    if (_ref.read(authProvider).value == null) return;
    final sekarang = _jam();
    final terakhir = _terakhirBatalIzin;
    if (terakhir != null && sekarang.difference(terakhir) < jedaBatalIzin503) {
      return;
    }
    _terakhirBatalIzin = sekarang;
    _ref.invalidate(izinProvider);
  }

  Future<void> _sesiBerakhir(String tokenDipakai) async {
    try {
      // Hanya bila token yang ditolak = token yang sedang berlaku. Jawaban 401
      // terlambat milik sesi lama tidak boleh menendang sesi baru.
      final sekarang = await _ref.read(tokenStorageProvider).read();
      if (sekarang != tokenDipakai) return;
      await _ref.read(authProvider.notifier).sesiBerakhir();
    } catch (_) {
      // Penanganan latar; jangan melempar ke pemanggil request.
    }
  }
}

final penangkapGagalApiProvider = Provider<PenangkapGagalApi>(
  PenangkapGagalApi.new,
);

/// Pemicu dari daur hidup app: sekali saat masuk/dibuka, dan tiap kembali ke
/// layar depan. Ditonton dari akar app (umurnya seumur aplikasi). Tidak
/// menampilkan apa pun.
final konfigurasiSyncProvider = Provider<void>((ref) {
  final userId = ref.watch(authProvider.select((s) => s.value?.id));
  if (userId == null || AppConfig.useMock) return;

  final pemantau = ref.watch(pemantauKonfigurasiProvider);

  final siklus = AppLifecycleListener(
    onResume: () => unawaited(pemantau.periksa(paksa: true)),
  );
  ref.onDispose(siklus.dispose);

  // App dibuka / baru masuk: izin baru saja dimuat provider-nya sendiri,
  // cukup baca versinya.
  unawaited(pemantau.periksa(segar: false));
});
