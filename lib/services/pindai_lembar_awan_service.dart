import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../l10n/app_localizations.dart';
import '../models/bacaan_lembar_awan.dart';
import 'api_client.dart';
import 'auth_service.dart'
    show ApiException, AuthException, KoneksiAmanException, KoneksiException;

/// Klien `POST /v1/pindai-lembar`: foto lembar kerja UTUH dikirim ke server
/// Sidik, server meneruskannya ke Gemini (keputusan pemilik 4 Des 2026; kunci
/// API hanya di server, tidak ada URL/kunci Google di aplikasi).
///
/// Jalur ini UTAMA untuk mengisi lembar dari foto; ML Kit di HP tetap
/// CADANGAN. Gagal apa pun (fitur dimatikan 503, Gemini gagal 502, offline,
/// timeout, jawaban rusak) = jatuh ke ML Kit tanpa dialog
/// ([bacaLembarAwanAman] tidak pernah melempar).
///
/// Foto: dikecilkan dulu (sisi panjang [sisiPanjangAwan] px, JPEG mutu
/// [mutuJpegAwan]) di isolate latar, dikirim dari memori (tanpa berkas
/// sementara), tidak disimpan, tidak dicatat.
const pathPindaiLembar = '/v1/pindai-lembar';

/// Sisi panjang foto yang diunggah. Tulisan tangan KECIL di sel lembar A4 (angka
/// 2-3 mm) hanya sepuluhan piksel tingginya di 2000 px dan sering salah baca;
/// 3000 px memberi ~1,5x detail. Mutu tetap [mutuJpegAwan] 85: foto lembar
/// 3000 px lazimnya 1-3 MB, jauh di bawah batas unggah server 8 MB.
const sisiPanjangAwan = 3000;

/// Panjang paling banyak `petunjuk_alat` yang diterima server.
const batasPetunjukAlat = 120;

/// Panjang paling banyak `kode_profil` yang diterima server.
const batasKodeProfil = 60;

/// Mutu JPEG unggahan.
const mutuJpegAwan = 85;

/// Batas tunggu klien. Panggilan semantik server punya batas sendiri 85 detik
/// (jawabannya panjang) dan pembacaan penuh paralel 30 detik; terburuk server
/// menjawab sekitar 100 detik. Klien menunggu 130 detik supaya tidak menyerah
/// lebih dulu sementara server masih bekerja (jatah Gemini tetap terpakai);
/// sisanya untuk unggah di sinyal lapangan. Lewat batas = cadangan ML Kit.
const batasTungguAwan = Duration(seconds: 130);

/// Kenapa pembaca awan tidak dipakai.
enum JenisGalatAwan {
  /// Dimatikan di klien (`pembacaAwanAktifProvider`, mis. di bawah
  /// `flutter test`): tidak ada yang dikirim, tidak dicatat.
  dimatikan,

  /// 503 `pembaca_awan_tidak_aktif` (atau fitur dimatikan).
  tidakAktif,

  /// 502 `pembaca_awan_gagal`.
  gagal,

  /// 429: batas permintaan server/Gemini terlampaui. Tidak diulang di klien.
  terlaluSering,

  /// Server tidak terjangkau / timeout.
  offline,

  /// Jabat tangan TLS gagal (sertifikat/jam HP). Server terjangkau — bukan offline.
  koneksiAman,

  /// Belum login (tanpa token): tidak dikirim sama sekali.
  tanpaToken,

  /// Jawaban 200 yang tidak memuat apa pun yang bisa dipakai.
  jawabanKosong,

  /// Galat lain (4xx, foto rusak, ...).
  lain,
}

class GalatPembacaAwan implements Exception {
  const GalatPembacaAwan(this.jenis, {this.status, this.kode});

  final JenisGalatAwan jenis;
  final int? status;
  final String? kode;

  /// Petakan galat klien HTTP ke jenisnya.
  static GalatPembacaAwan dari(Object e) {
    if (e is GalatPembacaAwan) return e;
    if (e is KoneksiException) {
      return const GalatPembacaAwan(JenisGalatAwan.offline);
    }
    if (e is KoneksiAmanException) {
      return const GalatPembacaAwan(JenisGalatAwan.koneksiAman);
    }
    if (e is ApiException) {
      final kode = e.body['kode'] is String ? e.body['kode'] as String : null;
      final jenis = switch ((e.status, kode)) {
        (_, 'pembaca_awan_tidak_aktif') ||
        (_, 'fitur_dimatikan') => JenisGalatAwan.tidakAktif,
        (_, 'pembaca_awan_gagal') => JenisGalatAwan.gagal,
        (429, _) => JenisGalatAwan.terlaluSering,
        (503, _) => JenisGalatAwan.tidakAktif,
        (502, _) || (504, _) => JenisGalatAwan.gagal,
        _ => JenisGalatAwan.lain,
      };

      return GalatPembacaAwan(jenis, status: e.status, kode: kode);
    }
    // AuthException lain = gagal sebelum dijawab server (galat aplikasi), bukan
    // bukti offline: jangan diberi label yang tidak terbukti.
    if (e is AuthException) {
      return const GalatPembacaAwan(JenisGalatAwan.lain);
    }

    return const GalatPembacaAwan(JenisGalatAwan.lain);
  }

  @override
  String toString() => 'GalatPembacaAwan(${jenis.name}, $status, $kode)';
}

/// Kalimat untuk galat yang penyebabnya bisa dikoreksi pengguna; `null` =
/// tidak ada pesan khusus (jatuh diam-diam ke ML Kit seperti biasa).
String? pesanGalatAwan(AppLocalizations l10n, GalatPembacaAwan? galat) =>
    galat?.jenis == JenisGalatAwan.koneksiAman
    ? l10n.pindaiAwanKoneksiAman
    : null;

abstract class PindaiLembarAwanService {
  /// Kirim [jpeg] (SUDAH dikecilkan) ke server. Melempar galat klien HTTP apa
  /// adanya; pemanggil biasa memakai [bacaLembarAwanAman].
  Future<BacaanLembarAwan> baca(
    String token, {
    required Uint8List jpeg,
    String? petunjukAlat,
    String? kodeProfil,
    int? equipmentId,
  });
}

class ApiPindaiLembarAwanService implements PindaiLembarAwanService {
  ApiPindaiLembarAwanService(this._api);

  final ApiClient _api;

  @override
  Future<BacaanLembarAwan> baca(
    String token, {
    required Uint8List jpeg,
    String? petunjukAlat,
    String? kodeProfil,
    int? equipmentId,
  }) async {
    var petunjuk = petunjukAlat?.trim();
    // Server menolak `petunjuk_alat` > 120 karakter dengan 422 (seluruh bacaan
    // awan hilang): petunjuk hanya konteks, jadi dipotong, bukan menggagalkan.
    if (petunjuk != null && petunjuk.length > batasPetunjukAlat) {
      petunjuk = petunjuk.substring(0, batasPetunjukAlat).trim();
    }
    // Kode profil lembar yang aktif (`ph_meter`): skema sasaran pemetaan di
    // server. Tanpa itu server hanya menebak dari `petunjuk_alat`.
    var kode = kodeProfil?.trim();
    if (kode != null && kode.length > batasKodeProfil) {
      kode = kode.substring(0, batasKodeProfil);
    }
    // Tidak diulang otomatis: tiap panggilan memakai jatah Gemini.
    final json = await _api.unggahBanyak(
      pathPindaiLembar,
      token: token,
      timeout: batasTungguAwan,
      body: {
        if (petunjuk != null && petunjuk.isNotEmpty) 'petunjuk_alat': petunjuk,
        if (kode != null && kode.isNotEmpty) 'kode_profil': kode,
        // Alat sesi aktif (server membangun titik ukur dari rentang alat,
        // dibatasi organisasi). Tidak pernah 0/kosong: hanya id positif.
        if (equipmentId != null && equipmentId > 0)
          'equipment_id': equipmentId.toString(),
      },
      berkas: {'foto': (namaBerkas: 'lembar.jpg', isi: jpeg)},
    );

    return BacaanLembarAwan.fromJson(json);
  }
}

/// Tiruan untuk mode mock & test. Bawaannya meniru server yang fiturnya mati
/// (503), jadi alur teruji jatuh ke ML Kit.
class MockPindaiLembarAwanService implements PindaiLembarAwanService {
  MockPindaiLembarAwanService({this.hasil, this.galat});

  final BacaanLembarAwan? hasil;
  final Object? galat;

  /// Petunjuk alat tiap panggilan (urut).
  final List<String?> petunjukDiterima = [];

  /// Kode profil tiap panggilan (urut).
  final List<String?> kodeProfilDiterima = [];

  /// Id alat tiap panggilan (urut); `null` = tidak dikirim.
  final List<int?> equipmentIdDiterima = [];

  @override
  Future<BacaanLembarAwan> baca(
    String token, {
    required Uint8List jpeg,
    String? petunjukAlat,
    String? kodeProfil,
    int? equipmentId,
  }) async {
    equipmentIdDiterima.add(equipmentId);
    petunjukDiterima.add(petunjukAlat);
    kodeProfilDiterima.add(kodeProfil);
    final g = galat;
    if (g != null) throw g;
    final h = hasil;
    if (h != null) return h;

    throw const ApiException(
      'Pembaca awan tidak aktif.',
      status: 503,
      body: {'kode': 'pembaca_awan_tidak_aktif'},
    );
  }
}

/// Hasil [bacaLembarAwanAman]: [bacaan] terisi, ATAU [galat] terisi.
typedef HasilBacaAwan = ({BacaanLembarAwan? bacaan, GalatPembacaAwan? galat});

/// Kecilkan, kirim, urai — TIDAK PERNAH melempar. `bacaan == null` = pemanggil
/// memakai ML Kit (tanpa dialog).
///
/// [kecilkan] disuntik hanya oleh test (bawaannya [kecilkanFotoAwanDiIsolate]).
Future<HasilBacaAwan> bacaLembarAwanAman({
  required PindaiLembarAwanService service,
  required Future<String?> Function() bacaToken,
  required Uint8List jpeg,
  String? petunjukAlat,
  String? kodeProfil,
  int? equipmentId,
  Future<Uint8List> Function(Uint8List jpeg)? kecilkan,
}) async {
  try {
    final String? token;
    try {
      token = await bacaToken();
    } catch (_) {
      return (
        bacaan: null,
        galat: const GalatPembacaAwan(JenisGalatAwan.tanpaToken),
      );
    }
    if (token == null || token.isEmpty) {
      return (
        bacaan: null,
        galat: const GalatPembacaAwan(JenisGalatAwan.tanpaToken),
      );
    }

    final kecil = await (kecilkan ?? kecilkanFotoAwanDiIsolate)(jpeg);
    final bacaan = await service.baca(
      token,
      jpeg: kecil,
      petunjukAlat: petunjukAlat,
      kodeProfil: kodeProfil,
      equipmentId: equipmentId,
    );
    if (bacaan.tabel.isEmpty &&
        !(bacaan.semantik?.adaIsi ?? false) &&
        bacaan.identitas.isEmpty &&
        bacaan.namaAlat == null &&
        bacaan.judul == null) {
      return (
        bacaan: null,
        galat: const GalatPembacaAwan(JenisGalatAwan.jawabanKosong),
      );
    }

    return (bacaan: bacaan, galat: null);
  } catch (e) {
    return (bacaan: null, galat: GalatPembacaAwan.dari(e));
  }
}

/// [kecilkanFotoAwan] di isolate latar (decode foto kamera 4200 px berat).
Future<Uint8List> kecilkanFotoAwanDiIsolate(Uint8List jpeg) =>
    Isolate.run(() => kecilkanFotoAwan(jpeg));

/// Foto kamera -> JPEG tegak (EXIF dipanggang), sisi panjang paling banyak
/// [sisiPanjangAwan], mutu [mutuJpegAwan]. Foto yang sudah lebih kecil tidak
/// dibesarkan. Melempar [FormatException] bila bukan citra.
Uint8List kecilkanFotoAwan(Uint8List jpeg) {
  final asli = img.decodeImage(jpeg);
  if (asli == null) throw const FormatException('foto tidak terbaca');
  var citra = img.bakeOrientation(asli);
  // Orientasi sudah dipanggang; buang SEMUA EXIF (GPS, merk/model HP, waktu)
  // supaya tidak ikut terunggah. Piksel tidak berubah.
  citra.exif.clear();
  final panjang = citra.width >= citra.height ? citra.width : citra.height;
  if (panjang > sisiPanjangAwan) {
    citra = citra.width >= citra.height
        ? img.copyResize(
            citra,
            width: sisiPanjangAwan,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            citra,
            height: sisiPanjangAwan,
            interpolation: img.Interpolation.average,
          );
  }

  // Foto lembar lazimnya 1-3 MB di mutu 85. Citra berderau berat (kertas
  // bertekstur, cahaya redup) bisa melewati batas 8 MB server; mutu diturunkan
  // bertahap hanya bila perlu, supaya unggahan tidak ditolak.
  var mutu = mutuJpegAwan;
  var hasil = Uint8List.fromList(img.encodeJpg(citra, quality: mutu));
  while (hasil.length > batasUnggahAman && mutu > 55) {
    mutu -= 10;
    hasil = Uint8List.fromList(img.encodeJpg(citra, quality: mutu));
  }

  return hasil;
}

/// Ukuran unggahan yang dianggap aman (batas server 8 MB).
const batasUnggahAman = 6 * 1024 * 1024;
