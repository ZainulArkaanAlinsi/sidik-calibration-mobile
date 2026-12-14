import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../models/worksheet_template.dart';
import '../services/jalankan_pindai_asli.dart' show JalankanPindaiAsli;
import '../services/pembaca_halaman.dart';
import '../services/pembaca_qr.dart';
import '../services/templat_ai_dari_cetak.dart';
import '../services/ocr_angka/muat_mesin_bawaan.dart';
import '../services/pembaca_sel.dart';
import '../services/pembaca_sel_onnx.dart';
import '../services/worksheet_scan_service.dart';
import 'auth_provider.dart';
import 'dashboard_provider.dart' show TokenHilangException;
import 'sakelar_ocr_provider.dart';

final worksheetScanServiceProvider = Provider<WorksheetScanService>((ref) {
  if (AppConfig.useMock) return MockWorksheetScanService();
  return ApiWorksheetScanService(ref.watch(apiClientProvider));
});

/// [AppConfig.pindaiLembarAktif], tapi lewat provider — supaya test alur
/// pindai masih punya jalan masuk.
///
/// `bool.fromEnvironment` itu const waktu compile: nggak ada cara nyetel dia
/// dari dalam `flutter test`. Tanpa seam ini, matiin dua tombolnya berarti
/// ikut membuang enam test yang menjaga sambungan kamera → server → layar
/// review → formulir — dan waktu jalurnya dinyalain lagi nanti, dia balik
/// tanpa penjaga sama sekali. Alasannya sama persis kayak
/// [pabrikPembacaPindaiProvider] di bawah.
///
/// Cuma test yang boleh nge-override; produksi selalu baca saklarnya.
final pindaiLembarAktifProvider = Provider<bool>(
  (ref) => AppConfig.pindaiLembarAktif,
);

/// [AppConfig.fotoPerTabelAktif] lewat provider, alasannya sama dengan
/// [pindaiLembarAktifProvider]: `bool.fromEnvironment` itu const waktu compile.
/// Bawaan MATI (satu pintu foto); tes jalur per-tabel yang lama menyalakannya.
final fotoPerTabelAktifProvider = Provider<bool>(
  (ref) => AppConfig.fotoPerTabelAktif,
);

/// Pabrik pembaca ML Kit — **bikin baru tiap pindai, tutup sesudahnya**.
///
/// Yang dipegang provider ini fungsinya, bukan pembacanya: `TextRecognizer` &
/// `BarcodeScanner` megang sumber daya di sisi native, jadi satu instans yang
/// hidup selama app jalan itu kebocoran yang cuma kelihatan di HP.
typedef PabrikPembacaPindai = ({
  PembacaSel Function() sel,
  PembacaQr Function() qr,
  PembacaHalaman Function() halaman,
});

/// Disuntik lewat provider supaya seluruh jalur pindai bisa dijalanin di test
/// tanpa perangkat.
///
/// Sebelum ini `MlKitPembacaSel()` dibikin langsung di dalam widget, dan
/// akibatnya bukan cuma "susah dites": SATU-SATUNYA cara nguji sambungan
/// kamera → server → layar review → formulir adalah lewat HP fisik, dan itu
/// bukan penjaga harian. Yang paling mahal justru sambungannya — angka yang
/// nyampe formulir tapi sesinya nggak ditandai butuh verifikasi, misalnya,
/// nggak ngasih gejala apa pun sampai admin keblokir.
final pabrikPembacaPindaiProvider = Provider<PabrikPembacaPindai>((ref) {
  final sakelar = ref.watch(sakelarOcrProvider);
  final buatSesi = ref.watch(buatSesiOcrAngkaProvider);
  final pabrikSesi = ref.watch(pabrikSesiOcrAngkaProvider);

  return (
    // ML Kit tetap pembaca bawaan. Mesin angka hanya bila sakelar developer
    // menyala; gagal muat = ML Kit (lihat `PembacaSelOnnx`).
    sel: sakelar.pakaiMesinAngkaOnnx
        ? () => PembacaSelOnnx(
            cadangan: MlKitPembacaSel(),
            muatMesin: () => muatMesinAngkaBawaan(
              buatSesi,
              izinkanSintetis: sakelar.pakaiMesinAngkaOnnx,
              menyerah: pabrikSesi == null ? null : () => pabrikSesi.menyerah,
            ),
          )
        : MlKitPembacaSel.new,
    qr: MlKitPembacaQr.new,
    halaman: MlKitPembacaHalaman.new,
  );
});

/// Mesin baca formulir asli yang DISUNTIKKAN tes ke "Foto lembar kerja" yang
/// dijalankan dari layar lembar kerja (alur foto beranda membacanya sendiri, jadi
/// tes tidak punya jalan lain untuk memberi hasil baca yang pasti). Produksi
/// selalu `null` = mesin sungguhan dari [pabrikPembacaPindaiProvider]; alasannya
/// sama dengan seam di atasnya, dan cuma test yang boleh meng-override.
final mesinPindaiAsliProvider = Provider<JalankanPindaiAsli?>((ref) => null);

/// Kunci [worksheetTemplateProvider]: kode lembar + alat yang lagi dipilih.
///
/// `equipmentId` masuk kunci karena satuan, resolusi, dan desimal per baris
/// lahir dari alat pelanggan — template tanpa alat balikin ketiganya `null`,
/// dan layar nggak boleh ngisi nilai bawaan sendiri.
///
/// `kodeDokumen` = kode formulir yang dibaca dari kertas (`null` = tidak ada,
/// peta bawaan alat). Ia memilih peta VARIAN di server tanpa perlu alat, jadi
/// foto yang dibuka tanpa alat tetap memakai peta kertas yang sebenarnya.
typedef KunciTemplatePindai = ({
  String kode,
  int? equipmentId,
  String? kodeDokumen,
});

/// Bentuk + kesiapan lembar buat dipindai.
///
/// Sengaja provider terpisah dari lembar kerjanya: kesiapan pindai itu urusan
/// GEOMETRI (koordinat sel diukur dari formulir cetak asli), bukan urusan
/// bentuk formulirnya — dan sekarang keenam lembar masih
/// `geometri_belum_diverifikasi`.
final worksheetTemplateProvider =
    FutureProvider.family<WorksheetTemplate, KunciTemplatePindai>((
      ref,
      kunci,
    ) async {
      // Ikut akun yang login: ganti akun → data lab sebelumnya nggak ikut.
      ref.watch(authProvider);

      final token = await ref.read(tokenStorageProvider).read();
      if (token == null) throw const TokenHilangException();

      return ref
          .read(worksheetScanServiceProvider)
          .template(token, kunci.kode, equipmentId: kunci.equipmentId);
    }, retry: (retryCount, error) => null);

/// Formulir ASLI lab (geometri untuk pindai di HP) — `GET
/// /worksheet-templates/{kode}?kertas=asli`. `null` = alat ini belum punya
/// peta formulir asli, atau server belum menyalakannya: pintu "Foto lembar
/// kerja" tidak digambar. Hanya geometri yang diunduh; foto tidak pernah naik.
final formulirAsliProvider =
    FutureProvider.family<WorksheetTemplate?, KunciTemplatePindai>((
      ref,
      kunci,
    ) async {
      ref.watch(authProvider);

      final token = await ref.read(tokenStorageProvider).read();
      if (token == null) throw const TokenHilangException();

      final layanan = ref.read(worksheetScanServiceProvider);
      final asli = await layanan.templateAsli(
        token,
        kunci.kode,
        equipmentId: kunci.equipmentId,
        kodeDokumen: kunci.kodeDokumen,
      );
      if (asli != null && asli.bolehDipindaiAsli) return asli;

      // Tanpa peta formulir yang boleh dipakai: jalur AI (tanpa geometri
      // kertas). Bentuk lembarnya dari templat bawaan profil, kotaknya
      // sintetis. Gagal mengambilnya = tetap jawaban lama.
      try {
        final cetak = await layanan.template(
          token,
          kunci.kode,
          equipmentId: kunci.equipmentId,
        );

        return templatAiDariCetak(cetak) ?? asli;
      } catch (_) {
        return asli;
      }
    }, retry: (retryCount, error) => null);
