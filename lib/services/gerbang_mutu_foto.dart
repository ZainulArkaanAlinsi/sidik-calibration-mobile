import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'jalankan_pindai.dart' show AmbangMutu;
import 'petunjuk_kamera.dart';

/// Masalah mutu yang CUKUP JELAS untuk menawarkan jepret ulang sebelum foto
/// dikirim ke server (tiap panggilan Gemini = jatah bulanan yang terbatas).
enum MasalahFoto { buram, gelap, silau }

/// Batas gerbang pasca-jepret. SENGAJA lebih longgar dari saran langsung di
/// [AmbangFotoLembar]: gerbang ini menanyakan teknisi, jadi foto yang baik
/// tidak boleh pernah tertahan. Dipakai bersama oleh foto kamera dan galeri.
///
/// ## Asal angka (11 Des 2026) — terukur pada 3 foto lembar nyata, BUKAN foto HP mentah
///
/// Sumber: `Downloads/sidik-ocr-poc/hasil/tanpa_templat/tt_foto1-3.jpg`
/// (halaman sudah diluruskan, jadi bukan jepretan HP mentah). Blur dibuat
/// sintetis (gaussian) dari foto itu; gelap = kecerahan dikali faktor.
/// Semua besaran dihitung pada sisi panjang 1000 px, skala yang sama dengan
/// [AmbangFotoLembar].
///
/// | besaran | foto baik | batas | sintetis bermasalah |
/// |---|---|---|---|
/// | ketajaman ÷ kecerahan² | 0,037–0,087 (gelap 0,4×: 0,025) | < 0,008 | blur gaussian r=1 pada 1000 px: 0,008–0,010 (di batas); r=2: 0,001–0,008; resolusi 35%: 0,004–0,007 |
/// | anisotropi (blur gerak) | 0,57–0,97 | < 0,15 | gerak 15 px: 0,02–0,03 |
/// | kecerahan kertas | 164–175 | < 60 | 0,3×: 49–51 |
/// | porsi jenuh | 0,000 | > 0,15 | kecerahan 1,6×: 0,80–0,85 |
///
/// Ketajaman dinormalkan dengan kecerahan² karena variansi Laplacian turun
/// kuadratik bersama kontras: foto gelap tapi tajam tidak boleh dianggap buram.
///
/// TIDAK ADA gerbang "terpotong": ukuran sisi-menyentuh-tepi pada foto baik
/// nyata sudah 1–4 sisi, jadi tak bisa memisahkan halaman yang pas bingkai dari
/// yang terpotong. Perlu foto HP mentah berlabel sebelum diaktifkan.
///
/// Belum terukur pada foto HP mentah. Pemakaian nyata dicatat
/// (`gerbang_foto` di catatan identifikasi) untuk kalibrasi ulang.
abstract final class AmbangGerbangFoto {
  /// Gelap: kecerahan kertas di bawah ini. Angka yang sama dengan
  /// `AmbangMutu.kecerahanMin` (satu sumber).
  static const kecerahanGelapMaks = AmbangMutu.kecerahanMin;

  /// Silau: porsi piksel jenuh di kertas di atas ini (saran langsung: 0,10).
  static const glareMaks = 0.15;

  /// Buram: variansi Laplacian ÷ kecerahan² di bawah ini.
  static const ketajamanRelMin = 0.008;

  /// Buram gerak: rasio min÷maks energi gradien di bawah ini (saran langsung: 0,25).
  static const gerakRasioMin = 0.15;
}

/// Putusan murni dari satu hasil ukur. `null` = foto lolos. Urutan: gelap
/// (percuma menilai yang lain), silau, buram.
MasalahFoto? masalahFotoDari(UkuranFrame u) {
  if (u.kecerahanKertas < AmbangGerbangFoto.kecerahanGelapMaks) {
    return MasalahFoto.gelap;
  }
  if (u.glare > AmbangGerbangFoto.glareMaks) return MasalahFoto.silau;

  if (u.kertasTerlihat) {
    final tajam = u.ketajaman;
    if (tajam != null &&
        tajam / (u.kecerahanKertas * u.kecerahanKertas) <
            AmbangGerbangFoto.ketajamanRelMin) {
      return MasalahFoto.buram;
    }
    final gerak = u.anisotropi;
    if (gerak != null && gerak < AmbangGerbangFoto.gerakRasioMin) {
      return MasalahFoto.buram;
    }
  }

  return null;
}

/// JPEG/PNG -> [UkuranFrame] pada skala analisis yang sama dengan petunjuk
/// langsung (sisi panjang [AmbangFotoLembar.sisiPanjangAnalisisPx]). `null`
/// bila tak bisa didecode atau terlalu kecil. Sinkron; berat untuk foto 4200 px,
/// jadi layar memakai [periksaMutuFoto].
UkuranFrame? ukurFotoBita(Uint8List bita) {
  final asli = img.decodeImage(bita);
  if (asli == null) return null;
  final sisi = AmbangFotoLembar.sisiPanjangAnalisisPx;
  final kecil = asli.width <= sisi && asli.height <= sisi
      ? asli
      : img.copyResize(
          asli,
          width: asli.width >= asli.height ? sisi : null,
          height: asli.height > asli.width ? sisi : null,
          interpolation: img.Interpolation.average,
        );
  final abu = kecil.numChannels == 1 ? kecil : img.grayscale(kecil);
  final w = abu.width;
  final h = abu.height;
  final luma = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      luma[y * w + x] = abu.getPixel(x, y).r.toInt().clamp(0, 255);
    }
  }

  return UkurFrame.ukur(
    FrameLuma(bita: luma, lebar: w, tinggi: h, barisBita: w),
  );
}

/// Pemeriksa yang dipakai alur pindai; bisa disuntik di test.
typedef PemeriksaMutuFoto = Future<MasalahFoto?> Function(Uint8List bita);

/// Periksa foto di isolate lain. Galat apa pun = `null` (lolos): gerbang tidak
/// pernah boleh menggagalkan alur; pembaca di hilir punya penanganan galatnya.
Future<MasalahFoto?> periksaMutuFoto(Uint8List bita) async {
  try {
    return await Isolate.run(() {
      final u = ukurFotoBita(bita);

      return u == null ? null : masalahFotoDari(u);
    });
  } catch (_) {
    return null;
  }
}
