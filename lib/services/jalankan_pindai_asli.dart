import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:image/image.dart' as img;

import '../models/worksheet_template.dart';
import 'jalankan_pindai.dart' show AmbangMutu, GagalPindai;
import 'baca_paralel.dart';
import 'foto_untuk_ocr.dart';
import 'jenis_lembar.dart' show FormulirDikenal;
import 'kenali_formulir_teks.dart';
import 'modul_pembaca_teks.dart';
import 'pembaca_halaman.dart';
import 'ocr_angka/aturan_format_sel.dart' show AturanFormatSel;
import 'ocr_angka/deteksi_coretan.dart' show DeteksiCoretan;
import 'ocr_angka/deteksi_grid_tanpa_templat.dart';
import 'ocr_angka/geometri_dari_grid.dart';
import 'ocr_angka/pemotong_sel.dart'
    show HasilPotongSel, KotakPiksel, PemotongSel;
import 'pembaca_sel.dart'
    show BacaanSel, PembacaSel, PembacaSelBerformat, PembacaSelMesin;
import 'pindai_lembar.dart';
import 'registrasi_jangkar_teks.dart';
import 'ocr_angka/pagar_tinta.dart' show PagarTinta;
import 'visual/bacaan_halaman_awal.dart';
import 'visual/rapikan_sel.dart';
import 'visual/tetapkan_isi_sel.dart';

/// Kenapa pindai formulir ASLI berhenti sebelum sampai server.
///
/// Dipisah dari [GagalPindai] (jalur cetak bermarker) karena sebabnya beda:
/// tidak ada marker & QR di sini; pengenalnya kode FM tercetak, penyelarasnya
/// tulisan cetak formulir.
enum GagalPindaiAsli {
  /// Template tidak `siap_pindai` dan mode uji server mati.
  belumSiap,

  /// Ada kotak (sel/isian/centang) tanpa koordinat — server pasti menolak.
  geometriBelumLengkap,

  /// Kode formulir (`SIDIK-FM-CAL-xxxx`) tidak terbaca di foto.
  kodeTidakTerbaca,

  /// Yang terbaca kode formulir LAIN.
  formulirLain,

  /// Revisi tercetak beda dengan yang dipegang sistem.
  revisiBeda,

  /// Teks revisi tidak terbaca di foto — tidak boleh dilewati diam-diam.
  revisiTidakTerbaca,

  /// Tulisan cetak yang cocok kurang dari [JalankanPindaiAsli.jangkarMin].
  jangkarKurang,

  /// Cukup jangkar, tapi tidak menyebar ke keempat kuadran halaman.
  jangkarTidakMenyebar,

  /// Mutu foto — rinciannya di [PindaiAsliGagal.mutu].
  mutu,

  /// Sisi atas halaman di foto (sesudah [JalankanPindaiAsli] memutarnya tegak)
  /// tidak mendatar: bingkai teks ML Kit dan citra Dart berbeda 180° (atau
  /// lebih dari 45°). Dipotong terus, sel diambil dari posisi simetris yang
  /// salah.
  fotoTerbalik,

  /// SEMUA potongan sel/isian gagal dibaca — pengenal teks tidak jalan.
  pembacaMati,
}

class PindaiAsliGagal implements Exception {
  const PindaiAsliGagal(
    this.sebab, {
    this.mutu,
    this.terbaca,
    this.jumlah,
    this.kandidat = const [],
  });

  final GagalPindaiAsli sebab;

  /// Sebab mutu foto, kalau [sebab] = [GagalPindaiAsli.mutu]. Ambangnya
  /// salinan server ([AmbangMutu]), sama dengan jalur cetak.
  final GagalPindai? mutu;

  /// Teks yang terbaca — kode formulir lain, atau revisi yang beda.
  final String? terbaca;

  /// Jumlah jangkar cocok / kotak hilang.
  final int? jumlah;

  /// Kode dokumen semua varian yang sama-sama cocok dengan JUDUL tercetak
  /// ketika kodenya sendiri tidak terbaca ([GagalPindaiAsli.kodeTidakTerbaca]
  /// dengan [kandidat] terisi = "varian ambigu", bukan "tidak terbaca apa-apa").
  /// Mesin tidak menebak varian; pemanggil yang menampilkannya lewat jalur
  /// pesan yang sudah ada.
  final List<String> kandidat;

  @override
  String toString() => 'PindaiAsliGagal(${sebab.name})';
}

/// Revisi tercetak di foto dibanding revisi template. Tidak pernah menolak
/// sendirian: formulir dikenali dari judul/kodenya, revisi hanya CATATAN.
enum StatusRevisiAsli {
  /// Angka revisi tercetak = revisi template.
  sesuai,

  /// Angka revisi tercetak BEDA dengan template: tata letak lembar bisa saja
  /// berubah. Perataan masih dijaga gerbang jangkar (>= 8, 4 kuadran) dan
  /// [AmbangMutu]; usulannya tetap wajib dikonfirmasi.
  beda,

  /// Formulirnya mencetak revisi tetapi angkanya tidak terbaca.
  tidakTerbaca,

  /// Formulir ini memang tidak mencetak revisi.
  tidakDicetak,
}

/// Satu sel hasil baca — teks mentah ML Kit + keyakinannya. Hanya USULAN.
typedef SelAsliTerbaca = ({SelTemplateAsli sel, BacaanSel bacaan});

/// Satu isian di luar tabel (Env. Condition) hasil baca — juga hanya USULAN.
typedef IsianAsliTerbaca = ({IsianTemplate isian, BacaanSel bacaan});

/// Kunci potongan isian di [HasilBacaAsli.potongan] — sama dengan bentuk kunci
/// isian di rute crop server (`isian|{kode}`), supaya tidak bertabrakan dengan
/// kunci sel tabel.
String kunciPotonganIsian(String kode) => 'isian|$kode';

/// Hasil baca satu foto formulir asli. Tidak memuat citra: foto tidak pernah
/// keluar dari HP dan tidak disimpan di sini (K-50-11).
class HasilBacaAsli {
  const HasilBacaAsli({
    required this.sel,
    required this.kodeTerbaca,
    this.dasarKenali = DasarKenali.kode,
    this.revisiTerbaca,
    this.statusRevisi = StatusRevisiAsli.sesuai,
    this.isian = const [],
    this.potongan = const {},
    this.gagalDibaca = const {},
    this.dicoret = const {},
    this.pemotongGagal = false,
    this.geometriDariGrid = false,
    this.statusIsi = const {},
    this.ukur = UkurPindaiAsli.kosong,
    this.catatanPemetaan = 0,
    this.tabelTakCocok = false,
    this.nilaiTakDitempatkan = 0,
  });

  /// Pembaca awan membaca tabel berangka yang TIDAK mendarat di tabel templat
  /// mana pun, sementara sedikitnya satu tabel templat tetap kosong. Layar
  /// memberi tahu teknisi (isi manual / foto ulang), bukan lembar kosong
  /// diam-diam.
  final bool tabelTakCocok;

  /// Jumlah nilai bernilai dari foto (jalur semantik) yang tidak bisa
  /// ditempatkan di sel mana pun dengan pasti. Layar memberi tahu teknisi
  /// ("cek manual"); tidak pernah dibuang diam-diam.
  final int nilaiTakDitempatkan;

  /// Jumlah catatan pemetaan semantik pembaca awan (kolom/judul tak dikenal,
  /// peringatan server, sel tanpa tempat di lembar). 0 = tidak ada / jalur lama.
  final int catatanPemetaan;

  /// Keadaan isi tiap kotak (kunci sel / [kunciPotonganIsian]): kosong, angka,
  /// ragu, tak terbaca, dicoret tanpa/dengan pengganti (`tetapkanIsiSel`).
  final Map<String, StatusIsiSel> statusIsi;

  /// Hitungan kerja dan waktu pindai ini (tanpa isi foto).
  final UkurPindaiAsli ukur;

  final List<SelAsliTerbaca> sel;

  /// Isian Env./header yang dibuka server (`tahap: 1`) dan ada kotaknya di
  /// peta. Kotak centang TIDAK dibaca: dibiarkan untuk diisi manual.
  final List<IsianAsliTerbaca> isian;

  /// Kode formulir tercetak yang terbaca, atau `null` bila lembar dikenali dari
  /// judulnya saja ([dasarKenali] = [DasarKenali.judul]).
  final String? kodeTerbaca;

  /// Apa yang membuat lembar ini dikenali: kode, judul, atau keduanya.
  final DasarKenali dasarKenali;

  final String? revisiTerbaca;

  /// Revisi tercetak vs template. Catatan, bukan gerbang.
  final StatusRevisiAsli statusRevisi;

  /// Potongan PNG per kunci sel (dari halaman yang sudah diratakan), buat
  /// layar review (jalur foto tabel; alur formulir asli sejak 28 Nov 2026
  /// langsung ke lembar tanpa layar) — hanya di memori.
  final Map<String, Uint8List> potongan;

  /// Kunci sel (`SelTemplateAsli.kunci`) dan isian ([kunciPotonganIsian])
  /// yang pembacaannya GAGAL (ML Kit melempar galat), bukan yang kosong di
  /// kertas. Bacaannya `teks: null`; yang membedakannya dari sel kosong cuma
  /// himpunan ini. Penampil/penerap wajib menjadikannya MERAH dan kosong —
  /// kalau diperlakukan seperti sel kosong, sel yang tak terbaca hilang
  /// diam-diam dari review.
  ///
  /// Sejak mesin angka v2 himpunan ini juga memuat sel BERTINTA yang tidak
  /// menghasilkan bacaan (`BacaanSelMesin.perluCekTanpaBacaan`: coretan,
  /// timpaan, strip, pemotong tak yakin), potongan yang tampak dicoret
  /// menurut `DeteksiCoretan` (tidak dibaca), dan potongan yang detektor
  /// coretannya sendiri gagal (galat detektor BUKAN coretan; dihitung sebagai
  /// gagal dibaca). Nasibnya di review sama: merah
  /// dan kosong, teknisi yang memutuskan. Memakai himpunan yang sama karena alur
  /// formulir asli (`pindai_formulir_asli_flow.dart`) hanya mengenal ini.
  final Set<String> gagalDibaca;

  /// Bagian dari [gagalDibaca]: kunci potongan yang tampak dicoret menurut
  /// `DeteksiCoretan` (tidak dibaca). Dipisah supaya status per sel
  /// (`StatusSelBaca.lowConfidence` dengan alasan coretan) bisa membedakannya
  /// dari sel yang pembacanya (atau detektornya) gagal. Hanya coretan sungguhan
  /// yang masuk sini. Perilaku review tidak berubah: keduanya
  /// tetap merah dan kosong lewat [gagalDibaca].
  final Set<String> dicoret;

  /// `PemotongSel` melempar galat pada foto ini (di isolate perataan). Pindai
  /// TIDAK jatuh: semua sel dibaca dari crop apa adanya lewat jalur sebelum mesin
  /// angka v2 (lebar > 320 px → ML Kit). Penanda ini supaya kegagalannya tidak
  /// senyap: pemanggil/diagnostik boleh mencatatnya; tidak mengubah review.
  final bool pemotongGagal;

  /// Jangkar teks GAGAL (kurang dari [JalankanPindaiAsli.jangkarMin] atau
  /// tidak menyebar) dan halaman diratakan dari garis tabel yang cocok dengan
  /// kotak sel templat (`GeometriDariGrid`). Tidak senyap: status per sel
  /// menurunkan bacaan yang lolos gerbang menjadi `needsValidation`
  /// (`AlasanStatusSel.geometriCadangan`). Akurasi jalur ini di foto asli
  /// belum terukur.
  final bool geometriDariGrid;
}

/// Ukuran kerja satu pindai: berapa kali halaman dibaca ML Kit (0 = bacaan
/// halaman beranda dipakai ulang), berapa potongan sel yang dibaca ML Kit,
/// berapa sel yang diputuskan dari bacaan halaman, dan durasi per tahap (ms).
/// Hanya angka; tidak ada teks atau citra.
class UkurPindaiAsli {
  const UkurPindaiAsli({
    this.bacaHalaman = 0,
    this.bacaSel = 0,
    this.dariHalaman = 0,
    this.selDirapikan = 0,
    this.durasiMs = const {},
  });

  static const kosong = UkurPindaiAsli();

  final int bacaHalaman;
  final int bacaSel;
  final int dariHalaman;

  /// Sel yang sedikitnya satu tepinya ditemukan di garis tabel foto.
  final int selDirapikan;
  final Map<String, int> durasiMs;

  Map<String, Object> keJson() => {
    'baca_halaman': bacaHalaman,
    'baca_sel': bacaSel,
    'dari_halaman': dariHalaman,
    'sel_dirapikan': selDirapikan,
    'durasi_ms': durasiMs,
  };
}

/// Satu foto formulir SIDIK-FM-CAL ASLI → bacaan per sel, SELURUHNYA di HP
/// (ML Kit on-device, K-50-11). Tidak ada yang dikirim ke server.
///
/// ```
/// KENALI  → ML Kit sehalaman, cari kode formulir tercetak
/// RATAKAN → jangkar teks unik → homography RANSAC → kanvas halaman
/// POTONG  → kotak dari geometri server (ternormal), BUKAN tebakan posisi
/// BACA    → sel & isian: ML Kit per potongan; centang: rasio piksel gelap
/// ```
///
/// Mesinnya GENERIK: tidak ada satu pun nama alat, kode formulir, atau kunci
/// sel di sini. Formulir berikutnya yang geometrinya dipetakan di server ikut
/// jalan tanpa HP diubah.
///
/// Tidak mengirim sendiri — sama dengan [JalankanPindai], supaya seluruh
/// urutan ini bisa diuji tanpa jaringan.
class JalankanPindaiAsli {
  const JalankanPindaiAsli({
    required this.halaman,
    required this.pembaca,
    this.mesin = const PindaiLembar(),
    this.registrasi = const RegistrasiJangkarTeks(),
    this.skalaPxPerPt = 3.0,
    this.potongSemua = PemotongSel.potongSemua,
    this.cariCoretanFn = cariCoretanDiIsolate,
    this.cariGridFn = cariGridDiIsolate,
    this.dikenal = const [],
  });

  /// ML Kit SEHALAMAN — buat mengenali formulir & mencari jangkar.
  final PembacaHalaman halaman;

  /// ML Kit PER POTONGAN — buat angka di sel & isian.
  final PembacaSel pembaca;

  final PindaiLembar mesin;
  final RegistrasiJangkarTeks registrasi;

  /// Resolusi kanvas hasil perataan. 3 px/pt: sel tabel pH (±22 pt) jadi
  /// ±66 px, baris Env. (±9,5 pt) ±28 px — dua-duanya masih di atas batas
  /// yang dibesarkan [PembacaSel] sebelum dibaca, dan kanvas Letter lanskap
  /// (2376×1836) masih jauh di bawah batas unggah server setelah JPEG.
  final double skalaPxPerPt;

  /// Formulir lain yang dikenal aplikasi (dari daftar yang sudah ada di HP,
  /// tidak diambil dari jaringan di sini). Dipakai [kenaliFormulirDariTeks]
  /// supaya judul formulir LAIN yang lebih mirip menolak, dan varian bernama
  /// sama dikenali sebagai ambigu. Kosong = hanya judul template ini yang
  /// dibandingkan: tetap tidak meloloskan kertas jenis lain, tetapi tidak bisa
  /// menyebut "ini formulir X".
  final List<FormulirDikenal> dikenal;

  /// Pemotong sel v2. Hanya untuk test: ditukar fungsi yang melempar untuk
  /// membuktikan pindai tidak jatuh. HARUS fungsi puncak/statik (dikirim ke
  /// isolate perataan).
  @visibleForTesting
  final List<HasilPotongSel> Function(img.Image, List<KotakPiksel>) potongSemua;

  /// Pencari potongan dicoret. Hanya untuk test: ditukar fungsi yang melaporkan
  /// detektor gagal, untuk mengunci bahwa detektor mati total berujung
  /// `pembacaMati` dan satu sel gagal tidak pernah dianggap coretan. Bawaannya
  /// menjalankan detektor sungguhan di isolate latar.
  @visibleForTesting
  final Future<HasilCariCoretan> Function(Map<String, img.Image> gambar)
  cariCoretanFn;

  /// Syarat jangkar — PANDUAN §3 ("≥8 jangkar, menyebar di 4 kuadran"),
  /// angka yang sama dengan `ocr.geometri.jangkar_teks.jumlah_min` server.
  static const jangkarMin = 8;

  /// Pencari garis tabel untuk cadangan perataan saat jangkar teks gagal.
  /// Hanya untuk test: ditukar fungsi yang mengembalikan `null` untuk
  /// membuktikan tanpa grid perilakunya sama dengan sebelum cadangan ada.
  /// Bawaannya [DeteksiGridTanpaTemplat] di isolate latar.
  @visibleForTesting
  final Future<HasilGridTanpaTemplat?> Function(img.Image citra) cariGridFn;

  /// Pintu bertipe: hanya [FotoAsliKamera] / [FotoHasilWarp] — keluaran
  /// kompresi ([SalinanArsip]) bukan [FotoUntukOcr], jadi tidak lolos
  /// kompilasi. Perilakunya sama persis dengan [baca].
  Future<HasilBacaAsli> bacaFoto(
    FotoUntukOcr foto, {
    required WorksheetTemplate template,
  }) => baca(foto.citra, template: template, jpegAsli: foto.jpegAsli);

  /// [jpegAsli] = bita JPEG kamera yang di-decode jadi [foto] (sebelum EXIF
  /// dipanggang). Kalau ada, ML Kit sehalaman membaca JPEG itu langsung —
  /// tanpa encode ulang ke PNG dan tanpa menurunkan resolusi. `null` (test,
  /// sumber non-JPEG) = jalur PNG lama.
  @visibleForTesting
  Future<HasilBacaAsli> baca(
    img.Image foto, {
    required WorksheetTemplate template,
    Uint8List? jpegAsli,
  }) async {
    // Bacaan sehalaman dari pengenalan jenis di beranda, ditempel pada byte
    // JPEG yang SAMA (`tempelBacaanHalaman`): halaman tidak dibaca ML Kit dua
    // kali untuk satu foto.
    final bacaanAwal = ambilBacaanHalaman(jpegAsli);
    final jam = Stopwatch()..start();
    final durasi = <String, int>{};
    void tandai(String tahap) {
      durasi[tahap] =
          jam.elapsedMilliseconds - durasi.values.fold(0, (a, b) => a + b);
    }

    // Kunci: hasil kompresi (salinan arsip) tidak boleh dibaca OCR.
    pastikanBukanSalinanArsip(citra: foto, jpeg: jpegAsli);

    if (!template.bolehDipindaiAsli) {
      throw const PindaiAsliGagal(GagalPindaiAsli.belumSiap);
    }

    final halamanPt = template.halamanPt;
    final hilang = template.kotakAsliHilang;

    if (halamanPt == null ||
        template.jangkarTeks.isEmpty ||
        template.selAsli.isEmpty ||
        hilang > 0) {
      throw PindaiAsliGagal(
        GagalPindaiAsli.geometriBelumLengkap,
        jumlah: hilang,
      );
    }

    // ---- 1. KENALI --------------------------------------------------------
    final dikenali = await _kenali(
      foto,
      template,
      halamanPt,
      jpegAsli,
      bacaanAwal,
    );
    final citra = dikenali.citra;
    final terbaca = dikenali.terbaca;
    tandai('kenali');

    // ---- 2. RATAKAN -------------------------------------------------------
    final calonJangkar = registrasi.calon(
      jangkar: template.jangkarTeks,
      halamanPt: halamanPt,
      terbaca: terbaca,
    );
    final reg = registrasi.cocokkan(calonJangkar);

    final sebabJangkar = reg == null || reg.inlier.length < jangkarMin
        ? GagalPindaiAsli.jangkarKurang
        : !reg.menyebar
        ? GagalPindaiAsli.jangkarTidakMenyebar
        : null;

    final Homografi templateKeFoto;
    final Homografi fotoKeTemplate;
    if (sebabJangkar == null) {
      templateKeFoto = reg!.templateKeFoto;
      fotoKeTemplate = reg.fotoKeTemplate;
    } else {
      // Cadangan: garis tabel yang cocok dengan kotak sel templat DAN
      // didukung >= 2 tulisan cetak di tempatnya (jangkar yang terlalu sedikit
      // untuk perataan penuh). Tidak cocok / ragu = sebab jangkar semula.
      // Galat detektor grid = cadangan tidak tersedia, bukan galat umum: sebab
      // jangkar semula tetap dipakai (pesannya menyarankan foto ulang).
      HasilGridTanpaTemplat? grid;
      try {
        grid = await cariGridFn(citra);
      } catch (_) {
        grid = null;
      }
      final peta = grid == null
          ? null
          : GeometriDariGrid.petakan(
              grid: grid,
              sel: template.selAsli,
              halamanPt: halamanPt,
              jangkar: [
                for (final c in calonJangkar)
                  (template: c.template, foto: c.foto),
              ],
            );
      if (peta == null) {
        throw PindaiAsliGagal(sebabJangkar, jumlah: reg?.inlier.length ?? 0);
      }
      templateKeFoto = peta.templateKeFoto;
      fotoKeTemplate = peta.fotoKeTemplate;
    }
    final geometriDariGrid = sebabJangkar != null;

    // Penjaga salah-putar 180° (temuan peninjau M01 #1). Rotasi 180° tetap
    // homografi yang sah — residualnya rendah dan `_sudutSisaDeg` menormalkan
    // 180 jadi 0 — jadi dia lolos semua gerbang lain. Karena [_kenali] sudah
    // memutar citra tegak, sudut MENTAH sisi atas halaman harus dekat 0.
    final sudutMentah = sudutMentahSisiAtasDeg(templateKeFoto, halamanPt);
    if (sudutMentah == null || sudutMentah.abs() >= sudutMentahMaksDeg) {
      throw const PindaiAsliGagal(GagalPindaiAsli.fotoTerbalik);
    }

    // Revisi dibaca SESUDAH homography: tempatnya ditentukan relatif ke kata
    // "Revise" tercetak di ruang halaman, jadi kemiringan foto tidak
    // menggeser apa yang dibaca.
    final revisiTerbaca = bacaRevisi(
      terbaca: terbaca,
      fotoKeTemplate: fotoKeTemplate,
      jangkar: template.jangkarTeks,
      halamanPt: halamanPt,
    );
    final angkaRevisi = revisiTerbaca == null
        ? null
        : RegExp(r'\d+').firstMatch(revisiTerbaca)?.group(0);

    // Revisi hanya CATATAN. Dulu revisi beda/tidak terbaca menghentikan pindai,
    // padahal kode dan revisi formulir sering berganti sementara judulnya tetap;
    // lembar yang jelas jenisnya jadi ditolak. Perlindungan terhadap tata letak
    // revisi lama (kotak bergeser) kini: gerbang jangkar (>= 8, empat kuadran,
    // penjaga 180°) di atas, [AmbangMutu] di bawah, dan semua isi tetap usulan
    // yang wajib dikonfirmasi. Status dibawa di hasil supaya tidak hilang.
    final statusRevisi = revisiTerbaca == null && !template.revisiTercetak
        ? StatusRevisiAsli.tidakDicetak
        : revisiTerbaca == null || angkaRevisi == null
        ? StatusRevisiAsli.tidakTerbaca
        : int.tryParse(angkaRevisi) != int.tryParse(template.revisi ?? '')
        ? StatusRevisiAsli.beda
        : StatusRevisiAsli.sesuai;

    // Perataan kanvas 4,4 MP + ukuran mutunya = kerja per piksel terberat di
    // alur ini → isolate latar, supaya layar tidak beku beberapa detik.
    // Kodenya sama persis; yang pindah cuma tempat jalannya.
    // Argumen disalin ke variabel lokal dulu: closure yang menyebut field
    // instans membawa `this` (dan pembaca ML Kit native) ke isolate lain.
    final skala = skalaPxPerPt;
    final mesinLokal = mesin;
    final potongLokal = potongSemua;

    // Mesin angka v2: sel yang akan dibaca mesin (templat menyebut format-nya)
    // dipotong oleh PemotongSel DI ISOLATE YANG SAMA dengan perataan, jadi
    // halaman 4,4 MP tidak disalin ke isolate lain dan isolate UI tidak
    // menanggung kerja per piksel. Pembaca biasa (ML Kit): tidak ada kerja
    // tambahan sama sekali.
    final indeksMesin = <int>[];
    if (pembaca is PembacaSelMesin) {
      for (var k = 0; k < template.selAsli.length; k++) {
        if (AturanFormatSel.dari(template.selAsli[k].aturan) != null) {
          indeksMesin.add(k);
        }
      }
    }
    final kotakMesin = <KotakSel>[
      for (final k in indeksMesin) template.selAsli[k].kotak!,
    ];

    final (
      :warp,
      :mutu,
      potong: potongMesin,
      :potongGagal,
      :rapi,
    ) = await _ratakanDanUkurDiIsolate((
      foto: citra,
      templateKeFoto: templateKeFoto,
      halamanPt: halamanPt,
      skala: skala,
      mesin: mesinLokal,
      kotakPotong: kotakMesin,
      potongSemua: potongLokal,
      kotakRapikan: [
        for (final s in template.selAsli) s.kotak!,
        for (final i in template.isian) i.kotak!,
      ],
    ));
    tandai('ratakan');
    // Pemotong gagal (daftar kosong, [potongGagal]) = sel dibaca dari crop apa
    // adanya oleh jalur lama pembaca; bukan alasan menggugurkan pindai.
    final potongPerSel = <int, HasilPotongSel>{
      if (potongMesin.length == indeksMesin.length)
        for (var j = 0; j < indeksMesin.length; j++)
          indeksMesin[j]: potongMesin[j],
    };

    // ---- Mutu: dihitung di HP, diputuskan server ---------------------------
    final sudut = _sudutSisaDeg(templateKeFoto, halamanPt);
    final pxPerSel = _pxPerSelTinggi(template, templateKeFoto, halamanPt);

    final sebabMutu = AmbangMutu.periksa(
      mutu,
      sudutMiringDeg: sudut,
      pxPerSelTinggi: pxPerSel,
    );
    if (sebabMutu != null) {
      throw PindaiAsliGagal(GagalPindaiAsli.mutu, mutu: sebabMutu);
    }

    // ---- 3. STRUKTUR & BUKTI VISUAL ----------------------------------------
    //
    // Alamat sel = templat (tabel, baris, Repeat, field: TUJUAN data di
    // lembar). Batas kotaknya di foto = garis tabel yang terdeteksi ([rapi],
    // `RapikanSel`), bukan koordinat perkiraan. Isi tiap kotak diputuskan dari
    // bukti visual (`tetapkanIsiSel`): teks sehalaman yang pusatnya di kotak
    // itu, tinta di bagian dalam kotak, dan coretan. Potongan sel hanya dibaca
    // ML Kit bila bukti halaman belum cukup — bukan semua sel.
    final jumlahSel = template.selAsli.length;
    final kunciSemua = <String>[
      for (final s in template.selAsli) s.kunci,
      for (final i in template.isian) kunciPotonganIsian(i.kode),
    ];
    final formatSemua = <AturanFormatSel?>[
      for (final s in template.selAsli) AturanFormatSel.dariLuas(s.aturan),
      for (final _ in template.isian) null,
    ];
    final batasSemua = <bool Function(double)?>[
      for (final s in template.selAsli) s.aturan?.lolos,
      for (final _ in template.isian) null,
    ];
    final n = kunciSemua.length;

    final gambar = <String, img.Image>{};
    final tinta = List<bool>.filled(n, true);
    for (var k = 0; k < n; k++) {
      final potong = _potong(warp, rapi[k].dalam);
      gambar[kunciSemua[k]] = potong;
      tinta[k] = _adaTinta(potong);
    }

    // Teks sehalaman → kanvas perataan (homografi yang SAMA dengan kanvas,
    // jadi lengkung kertas yang ikut terbawa ke kanvas juga terbawa ke teks).
    final sx = warp.width / halamanPt.w;
    final sy = warp.height / halamanPt.h;
    final elemen = <({String teks, KotakPx kotak, double? keyakinan})>[];
    for (final t in terbaca) {
      if (t.teks.trim().isEmpty) continue;
      final r = t.kotak;
      final pojok = [
        fotoKeTemplate.terapkan((x: r.left, y: r.top)),
        fotoKeTemplate.terapkan((x: r.right, y: r.top)),
        fotoKeTemplate.terapkan((x: r.right, y: r.bottom)),
        fotoKeTemplate.terapkan((x: r.left, y: r.bottom)),
      ];
      if (pojok.any((p) => p == null)) continue;
      final xs = [for (final p in pojok) p!.x * sx];
      final ys = [for (final p in pojok) p!.y * sy];
      final x0 = xs.reduce(math.min), x1 = xs.reduce(math.max);
      final y0 = ys.reduce(math.min), y1 = ys.reduce(math.max);
      elemen.add((
        teks: t.teks.trim(),
        kotak: (x: x0, y: y0, w: x1 - x0, h: y1 - y0),
        keyakinan: t.keyakinan,
      ));
    }
    // Pemilik tiap elemen = kotak yang memuat PUSATNYA (tulisan yang keluar
    // kotak tetap milik kotak asalnya).
    final pemilik = List<int>.filled(elemen.length, -1);
    for (var j = 0; j < elemen.length; j++) {
      for (var k = 0; k < n; k++) {
        if (pusatDiDalam(elemen[j].kotak, rapi[k].luar)) {
          pemilik[j] = k;
          break;
        }
      }
    }
    // Teks cetak templat di kanvas: tidak pernah calon pengganti coretan.
    final teksCetak = <KotakPx>[
      for (final j in template.jangkarTeks)
        (
          x: j.kotak.x * warp.width,
          y: j.kotak.y * warp.height,
          w: j.kotak.w * warp.width,
          h: j.kotak.h * warp.height,
        ),
    ];
    bool dekat(KotakPx e, KotakPx sel) =>
        calonPenggantiDekat(e, sel, teksCetak: teksCetak);

    final pembacaLokal = pembaca;
    final perluCek = <String>{};
    final gagalDibaca = <String>{};

    // Coretan per kotak (detektor yang sudah ada), lalu per ELEMEN di kotak
    // yang dicoret: membedakan angka lama yang dibatalkan dari penggantinya.
    final deteksi = await cariCoretanFn(gambar);
    final kunciCoretan = deteksi.coretan;
    final detektorGagal = deteksi.gagal;
    final elemenDicoret = <int>{};
    final calonElemen = <String, img.Image>{};
    for (var k = 0; k < n; k++) {
      if (!kunciCoretan.contains(kunciSemua[k])) continue;
      for (var j = 0; j < elemen.length; j++) {
        if (pemilik[j] == k ||
            (pemilik[j] == -1 && dekat(elemen[j].kotak, rapi[k].luar))) {
          calonElemen['el|$j'] = _potong(warp, elemen[j].kotak);
        }
      }
    }
    if (calonElemen.isNotEmpty) {
      final d = await cariCoretanFn(calonElemen);
      for (final kunci in d.coretan) {
        elemenDicoret.add(int.parse(kunci.substring(3)));
      }
    }
    tandai('struktur');

    List<ElemenHalaman> milikDari(bool Function(int j) pilih) => [
      for (var j = 0; j < elemen.length; j++)
        if (pilih(j))
          (
            teks: elemen[j].teks,
            kotak: elemen[j].kotak,
            keyakinan: elemen[j].keyakinan,
            dicoret: elemenDicoret.contains(j),
          ),
    ];

    IsiSel putuskan(int k, BacaanPotongan? bacaanSel) {
      final dicoret = kunciCoretan.contains(kunciSemua[k]);

      return tetapkanIsiSel(
        sel: rapi[k].luar,
        milik: milikDari((j) => pemilik[j] == k),
        sekitar: dicoret
            ? milikDari(
                (j) => pemilik[j] == -1 && dekat(elemen[j].kotak, rapi[k].luar),
              )
            : const [],
        adaTinta: tinta[k],
        selDicoret: dicoret,
        bacaanSel: bacaanSel,
        format: formatSemua[k],
        bolehNilai: batasSemua[k],
      );
    }

    final keputusan = List<IsiSel?>.filled(n, null);
    final perluBaca = <int>[];
    for (var k = 0; k < n; k++) {
      if (detektorGagal.contains(kunciSemua[k])) {
        // Detektor rusak, bukan coretan: sel tidak dibaca, dicatat gagal.
        gagalDibaca.add(kunciSemua[k]);
        continue;
      }
      final r = putuskan(k, null);
      if (r.butuhBacaSel) {
        perluBaca.add(k);
      } else {
        keputusan[k] = r;
      }
    }
    final dariHalaman = keputusan
        .where((r) => r != null && r.teks != null)
        .length;

    // ---- 4. BACA POTONGAN: hanya sel yang butuh -----------------------------
    // Hasil dipasangkan menurut INDEKS — urutan selesai ML Kit tidak pernah
    // menentukan sel mana mendapat bacaan mana.
    final gagalBaca = <int>{};
    final bacaanPotong = await petaTerbatas<int, BacaanSel>(perluBaca, (
      k,
    ) async {
      final potong = gambar[kunciSemua[k]]!;
      try {
        if (pembacaLokal is PembacaSelMesin) {
          final r = await pembacaLokal.bacaMesin(
            potong,
            k < jumlahSel ? potongPerSel[k] : null,
            formatSemua[k],
          );
          if (r.perluCekTanpaBacaan) perluCek.add(kunciSemua[k]);

          return r.bacaan;
        }

        return pembacaLokal is PembacaSelBerformat
            ? await pembacaLokal.bacaBerformat(potong, formatSemua[k])
            : await pembacaLokal.baca(potong);
      } on ModulPembacaTeksBelumSiap {
        rethrow;
      } on LayananGooglePlayTidakSiap {
        rethrow;
      } catch (_) {
        // Satu sel gagal TIDAK menggugurkan sel lain: kosong, dicatat.
        gagalBaca.add(k);

        return (teks: null, keyakinan: null, didalamKotak: true);
      }
    });
    for (var i = 0; i < perluBaca.length; i++) {
      final k = perluBaca[i];
      if (gagalBaca.contains(k)) {
        gagalDibaca.add(kunciSemua[k]);
        continue;
      }
      final b = bacaanPotong[i];
      var r = putuskan(k, (teks: b.teks, keyakinan: b.keyakinan));
      // Tulisan potongan yang menyentuh tepi potongan: tetap usulan, ragu.
      if (!b.didalamKotak && r.status == StatusIsiSel.angka) {
        r = (
          status: StatusIsiSel.ragu,
          teks: r.teks,
          keyakinan: r.keyakinan == null
              ? null
              : math.min(r.keyakinan!, keyakinanRagu),
          keluarKotak: true,
          butuhBacaSel: false,
        );
      }
      keputusan[k] = r;
    }
    tandai('baca_sel');

    // Semua yang dicoba gagal = pengenalnya mati, bukan kertasnya — kecuali
    // halaman sendiri sudah memberi angka.
    final dicoba = perluBaca.length + detektorGagal.length;
    final gagalSemua = gagalBaca.length + detektorGagal.length;
    if (dicoba > 0 && gagalSemua == dicoba && dariHalaman == 0) {
      throw const PindaiAsliGagal(GagalPindaiAsli.pembacaMati);
    }

    final statusIsi = <String, StatusIsiSel>{};
    final bacaan = <BacaanSel>[];
    final dicoret = <String>{...kunciCoretan};
    for (var k = 0; k < n; k++) {
      final r = keputusan[k];
      if (r == null) {
        bacaan.add((teks: null, keyakinan: null, didalamKotak: true));
        continue;
      }
      statusIsi[kunciSemua[k]] = r.status;
      switch (r.status) {
        case StatusIsiSel.takTerbaca:
          // Ada tulisan, tidak bisa dijadikan satu angka: field dibiarkan.
          perluCek.add(kunciSemua[k]);
        case StatusIsiSel.dicoretTanpaPengganti:
          dicoret.add(kunciSemua[k]);
          perluCek.add(kunciSemua[k]);
        case StatusIsiSel.dicoretDenganPengganti:
          dicoret.remove(kunciSemua[k]);
        case StatusIsiSel.kosong || StatusIsiSel.angka || StatusIsiSel.ragu:
          break;
      }
      bacaan.add((
        teks: r.teks,
        keyakinan: r.teks == null ? null : r.keyakinan,
        didalamKotak: true,
      ));
    }

    final hasil = <SelAsliTerbaca>[
      for (var k = 0; k < jumlahSel; k++)
        (sel: template.selAsli[k], bacaan: bacaan[k]),
    ];
    final hasilIsian = <IsianAsliTerbaca>[
      for (var k = 0; k < template.isian.length; k++)
        (isian: template.isian[k], bacaan: bacaan[jumlahSel + k]),
    ];

    // Encode PNG puluhan potongan di isolate latar, bukan isolate UI.
    final potongan = await encodePotonganDiIsolate(gambar);

    return HasilBacaAsli(
      sel: hasil,
      kodeTerbaca: dikenali.kenali.kodeTerbaca,
      dasarKenali: dikenali.kenali.dasar!,
      revisiTerbaca: revisiTerbaca,
      statusRevisi: statusRevisi,
      isian: hasilIsian,
      potongan: potongan,
      gagalDibaca: {...gagalDibaca, ...perluCek},
      dicoret: dicoret,
      pemotongGagal: potongGagal,
      geometriDariGrid: geometriDariGrid,
      statusIsi: statusIsi,
      ukur: UkurPindaiAsli(
        bacaHalaman: dikenali.bacaHalaman,
        bacaSel: perluBaca.length,
        dariHalaman: dariHalaman,
        selDirapikan: rapi.where((r) => r.garis > 0).length,
        durasiMs: {...durasi, 'total': jam.elapsedMilliseconds},
      ),
    );
  }

  /// Potongan bagian [k] kanvas (dijepit ke dalam citra).
  static img.Image _potong(img.Image warp, KotakPx k) {
    final x = k.x.round().clamp(0, warp.width - 1);
    final y = k.y.round().clamp(0, warp.height - 1);
    final w = k.w.round().clamp(1, warp.width - x);
    final h = k.h.round().clamp(1, warp.height - y);

    return img.copyCrop(warp, x: x, y: y, width: w, height: h);
  }

  /// Ada tinta di bagian dalam sel? Potongan tanpa kontras sama sekali (kertas
  /// kosong, atau gelap seragam) tidak membuktikan tinta. Hanya membedakan
  /// "kosong" dari "ada tulisan tetapi tak terbaca"; potongan tetap dibaca.
  static bool _adaTinta(img.Image p) {
    var min = 255.0, maks = 0.0, n = 0;
    final langkah = math.max(1, (p.width * p.height) ~/ 4000);
    var i = 0;
    for (final px in p) {
      if (i++ % langkah != 0) continue;
      final l = (px.luminanceNormalized * 255).toDouble();
      if (l < min) min = l;
      if (l > maks) maks = l;
      n++;
    }
    if (n == 0) return false;
    if (maks - min < 24) return false;

    return PagarTinta.adaTinta(PagarTinta.ukur(p));
  }

  /// Cari orientasi yang membuat formulir ini dikenali dari tulisan cetaknya:
  /// kode formulir ATAU judul/nama alat ([kenaliFormulirDariTeks]).
  ///
  /// Formulir lanskap yang difoto dengan HP tegak muncul TERBARING di foto, dan
  /// ML Kit membaca teks terbaring jauh lebih buruk daripada teks tegak. Jadi
  /// fotonya diputar dulu — kelipatan 90° saja, dipilih dari bentuk fotonya:
  /// foto yang bentuknya sama dengan halaman dicoba 0° lalu 180°, yang
  /// bentuknya beda dicoba 90° lalu 270°. Paling banyak dua kali baca.
  Future<
    ({
      img.Image citra,
      List<TeksTerbaca> terbaca,
      HasilKenaliTeks kenali,
      int bacaHalaman,
    })
  >
  _kenali(
    img.Image foto,
    WorksheetTemplate template,
    ({double w, double h}) halamanPt,
    Uint8List? jpegAsli,
    BacaanHalamanAwal? bacaanAwal,
  ) async {
    // EXIF orientasi harus dipanggang: `decodeImage` membiarkan piksel apa
    // adanya dan cuma mencatat orientasinya. Panggang & putar menyalin seluruh
    // foto → isolate latar.
    //
    // Memori (HP RAM kecil): foto 4200 px ≈ 40 MB RGB per salinan. Dulu
    // `bakeOrientation` (yang sendiri menyalin DUA kali) lalu `copyRotate`
    // terpisah, dan hasil panggangan (`tegak`) ikut ditahan di isolate UI
    // selama semua percobaan sudut — puncaknya 4 salinan penuh. Untuk
    // orientasi kamera biasa (1/3/6/8, tanpa cermin) panggang + putar kini
    // digabung jadi SATU putaran kelipatan 90° dari foto mentah
    // ([tegakkanDanPutar]): pikselnya identik (putaran 90° = permutasi piksel
    // persis), salinan antaranya tidak pernah lahir, dan kandidat sudut yang
    // gagal langsung lepas sebelum kandidat berikutnya dibuat. Resolusi tidak
    // diubah. Orientasi bercermin (2/4/5/7, jarang dari kamera) tetap jalur
    // lama.
    final ifd = foto.exif.imageIfd;
    final orientasiAsal = ifd.hasOrientation ? ifd.orientation ?? 1 : 1;
    final sudutExif = sudutExifTanpaCermin(orientasiAsal);
    final tegakCermin = sudutExif == null
        ? await _panggangDiIsolate(foto)
        : null;

    final tegakLanskap = switch (sudutExif) {
      null => tegakCermin!.width >= tegakCermin.height,
      90 || 270 => foto.height >= foto.width,
      _ => foto.width >= foto.height,
    };

    final halamanLanskap = halamanPt.w >= halamanPt.h;
    final sudutBentuk = halamanLanskap == tegakLanskap
        ? const [0, 180]
        : const [90, 270];
    // Sudut yang sudah dibaca di beranda dicoba PERTAMA dengan teksnya sendiri
    // (bingkai citranya identik: EXIF dipanggang lalu diputar sudut itu).
    final awal = bacaanAwal;
    final sudut = [
      ?awal?.sudut,
      for (final s in sudutBentuk)
        if (s != awal?.sudut) s,
    ];
    var bacaHalaman = 0;

    // Hasil gagal PERTAMA yang punya bukti (kode/judul formulir lain, atau
    // varian ambigu). Orientasi lain yang cocok tetap menang atasnya.
    HasilKenaliTeks? gagalPertama;

    for (final s in sudut) {
      final img.Image citra;
      if (tegakCermin != null) {
        citra = s == 0 ? tegakCermin : await _putarDiIsolate(tegakCermin, s);
      } else if (orientasiAsal == 1 && s == 0) {
        citra = foto;
      } else {
        citra = await _tegakkanDanPutarDiIsolate(foto, s);
      }
      // JPEG asli + orientasi EXIF yang membuat ML Kit melihat bingkai yang
      // SAMA dengan [citra] (EXIF dipanggang lalu diputar [s]).
      final List<TeksTerbaca> terbaca;
      if (awal != null && s == awal.sudut) {
        terbaca = awal.terbaca;
      } else if (ambilBacaanSudut(jpegAsli, s) case final sudahDibaca?) {
        terbaca = sudahDibaca;
      } else {
        bacaHalaman++;
        terbaca = await halaman.baca(
          citra,
          asli: jpegAsli == null
              ? null
              : (
                  jpeg: jpegAsli,
                  orientasi: orientasiSetelahPutar(orientasiAsal, s),
                ),
        );
      }
      final kenali = kenaliFormulirDariTeks(
        terbaca: terbaca,
        template: template,
        kode: cariKodeDokumen(terbaca, template.kodeDokumen),
        dikenal: dikenal,
      );

      if (kenali.keputusan == KeputusanKenali.cocok) {
        return (
          citra: citra,
          terbaca: terbaca,
          kenali: kenali,
          bacaHalaman: bacaHalaman,
        );
      }

      if (kenali.keputusan != KeputusanKenali.tidakTerbaca) {
        gagalPertama ??= kenali;
      }
    }

    switch (gagalPertama?.keputusan) {
      case KeputusanKenali.formulirLain:
        throw PindaiAsliGagal(
          GagalPindaiAsli.formulirLain,
          terbaca: gagalPertama!.terbaca,
        );
      case KeputusanKenali.ambigu:
        // Bukan tebakan: varian bernama sama dan kodenya tidak terbaca. Sebab
        // yang dipakai tetap [GagalPindaiAsli.kodeTidakTerbaca] (pesannya minta
        // memotret kode formulir), kandidatnya dibawa untuk pemanggil.
        throw PindaiAsliGagal(
          GagalPindaiAsli.kodeTidakTerbaca,
          kandidat: gagalPertama!.kandidat,
        );
      case KeputusanKenali.cocok:
      case KeputusanKenali.tidakTerbaca:
      case null:
        throw const PindaiAsliGagal(GagalPindaiAsli.kodeTidakTerbaca);
    }
  }

  /// Kemiringan sisa sisi atas halaman di foto, dalam derajat, sesudah
  /// orientasi kelipatan 90° dinormalkan.
  ///
  /// Yang dikirim sebagai `sudut_kemiringan_deg`. Ambang server (8°) menjaga
  /// foto yang DIAMBIL MIRING — perspektif yang menggepengkan tulisan. Halaman
  /// yang terbaring 90° bukan foto miring: kanvasnya diratakan utuh dan
  /// potongan selnya tegak, jadi yang dilaporkan cuma sisa di luar kelipatan
  /// 90°. Normalnya sudah nol karena [_kenali] memutar fotonya lebih dulu.
  static double _sudutSisaDeg(
    Homografi templateKeFoto,
    ({double w, double h}) halamanPt,
  ) {
    final a = templateKeFoto.terapkan((x: 0, y: 0));
    final b = templateKeFoto.terapkan((x: halamanPt.w, y: 0));
    if (a == null || b == null) return 0;

    final deg = math.atan2(b.y - a.y, b.x - a.x) * 180 / math.pi;

    return deg - (deg / 90).round() * 90;
  }

  /// Tinggi rata-rata satu sel tabel dalam piksel FOTO — bukan piksel kanvas,
  /// alasannya sama dengan `JalankanPindai._pxPerSelTinggi`: di kanvas, tinggi
  /// sel selalu sama berapa pun jauhnya HP.
  static int _pxPerSelTinggi(
    WorksheetTemplate template,
    Homografi templateKeFoto,
    ({double w, double h}) halamanPt,
  ) {
    var total = 0.0;
    var n = 0;

    for (final s in template.selAsli) {
      final k = s.kotak;
      if (k == null) continue;

      final cx = (k.x + k.w / 2) * halamanPt.w;
      final atas = templateKeFoto.terapkan((x: cx, y: k.y * halamanPt.h));
      final bawah = templateKeFoto.terapkan((
        x: cx,
        y: (k.y + k.h) * halamanPt.h,
      ));
      if (atas == null || bawah == null) continue;

      total += math.sqrt(
        math.pow(bawah.x - atas.x, 2) + math.pow(bawah.y - atas.y, 2),
      );
      n++;
    }

    return n == 0 ? 0 : (total / n).round();
  }
}

/// Kode formulir di teks halaman.
///
/// [cocok] = teks MENTAH yang dinormalkan sama persis dengan [kode] (dikirim
/// apa adanya sebagai `kode_dokumen_terbaca`; server menormalkan ulang).
/// [lain] = kode formulir lain berawalan sama yang terbaca — buat pesan
/// "yang difoto formulir X", bukan "kode tidak terbaca".
///
/// Kata yang dipecah ML Kit (`SIDIK-FM-CAL-` `0509`) ikut dicoba sampai tiga
/// kata berurutan. Tidak ada koreksi karakter: `O5O9` bukan `0509`.
///
/// "Formulir lain" cuma kalau yang terbaca BERBENTUK kode sah (awalan sama +
/// empat angka). `SIDIK-FM-CAL-O5O9` itu salah baca, bukan formulir lain —
/// pesannya harus "foto ulang", bukan "salah formulir".
({String? cocok, String? lain}) cariKodeDokumen(
  List<TeksTerbaca> terbaca,
  String kode,
) {
  final target = normalisasiKodeDokumen(kode);
  if (target.isEmpty) return (cocok: null, lain: null);

  final pisah = target.lastIndexOf('-');
  final awalan = pisah > 0 ? target.substring(0, pisah + 1) : null;
  final kodeSah = awalan == null
      ? null
      : RegExp('^${RegExp.escape(awalan)}\\d{4}');
  String? lain;

  for (var i = 0; i < terbaca.length; i++) {
    for (var n = 1; n <= 3 && i + n <= terbaca.length; n++) {
      final mentah = [
        for (var k = i; k < i + n; k++) terbaca[k].teks,
      ].join(' ');
      final norm = normalisasiKodeDokumen(mentah);

      if (norm == target) return (cocok: mentah, lain: null);

      if (n == 1 && lain == null && (kodeSah?.hasMatch(norm) ?? false)) {
        lain = mentah;
      }
    }
  }

  return (cocok: null, lain: lain);
}

/// Teks revisi tercetak di kanan kata "Revise"/"Revisi", atau `null` kalau
/// formulirnya tidak mencetaknya (12 dari 41 formulir — PANDUAN §2 butir 5).
///
/// Dicari di RUANG HALAMAN lewat homography: kata yang pusatnya jatuh di
/// pita baris yang sama, sampai 80 pt di kanan kata itu.
String? bacaRevisi({
  required List<TeksTerbaca> terbaca,
  required Homografi fotoKeTemplate,
  required List<JangkarTeks> jangkar,
  required ({double w, double h}) halamanPt,
}) {
  const kata = {'REVISE', 'REVISI', 'REVISION', 'REV'};

  final calon = [
    for (final j in jangkar)
      if (kata.contains(normalisasiJangkar(j.teks))) j,
  ];
  if (calon.length != 1) return null;

  final k = calon.single.kotak;
  final x0 = (k.x + k.w) * halamanPt.w;
  final x1 = x0 + 80;
  final tinggi = k.h * halamanPt.h;
  final y0 = k.y * halamanPt.h - tinggi * 0.5;
  final y1 = (k.y + k.h) * halamanPt.h + tinggi * 0.5;

  final kena = <({double x, String teks})>[];

  for (final e in terbaca) {
    if (kata.contains(normalisasiJangkar(e.teks))) continue;

    final p = fotoKeTemplate.terapkan((
      x: e.kotak.center.dx,
      y: e.kotak.center.dy,
    ));
    if (p == null) continue;

    if (p.x > x0 - 2 && p.x <= x1 && p.y >= y0 && p.y <= y1) {
      kena.add((x: p.x, teks: e.teks));
    }
  }

  if (kena.isEmpty) return null;

  kena.sort((a, b) => a.x.compareTo(b.x));
  final teks = kena.map((e) => e.teks).join(' ').trim();

  return teks.isEmpty ? null : teks;
}

/// Batas sudut MENTAH sisi atas halaman di foto, dalam derajat.
const sudutMentahMaksDeg = 45.0;

/// Sudut sisi atas halaman (template (0,0)→(w,0)) di foto, derajat, TANPA
/// dinormalkan ke kelipatan 90°. `null` = tidak terpetakan.
double? sudutMentahSisiAtasDeg(
  Homografi templateKeFoto,
  ({double w, double h}) halamanPt,
) {
  final a = templateKeFoto.terapkan((x: 0, y: 0));
  final b = templateKeFoto.terapkan((x: halamanPt.w, y: 0));
  if (a == null || b == null) return null;

  return math.atan2(b.y - a.y, b.x - a.x) * 180 / math.pi;
}

// ---- Isolate latar ---------------------------------------------------------
//
// Fungsi puncak (bukan closure di dalam metode) supaya yang dikirim ke isolate
// cuma argumennya — closure di metode instans bisa ikut membawa `this`,
// termasuk pembaca ML Kit yang memegang sumber daya native.

img.Image _putar(({img.Image citra, int sudut}) a) =>
    img.copyRotate(a.citra, angle: a.sudut);

// Pembungkus `Isolate.run` sebagai fungsi PUNCAK (temuan peninjau M01 #2):
// closure yang dibuat di dalam `baca` ikut membawa konteks scope-nya —
// termasuk pembaca ML Kit dan himpunan yang ditangkap lambda lain — dan bisa
// ditolak "unsendable". Di sini scope-nya cuma argumennya sendiri.

Future<img.Image> _panggangDiIsolate(img.Image foto) =>
    Isolate.run(() => img.bakeOrientation(foto));

Future<img.Image> _putarDiIsolate(img.Image citra, int sudut) =>
    Isolate.run(() => _putar((citra: citra, sudut: sudut)));

Future<img.Image> _tegakkanDanPutarDiIsolate(img.Image foto, int sudut) =>
    Isolate.run(() => tegakkanDanPutar(foto, sudut));

/// Sudut putar (searah jarum jam) yang setara `img.bakeOrientation` untuk
/// orientasi EXIF TANPA cermin. `null` = orientasi bercermin (2/4/5/7) atau
/// tak dikenal — pakai `bakeOrientation` apa adanya.
int? sudutExifTanpaCermin(int orientasi) => switch (orientasi) {
  1 => 0,
  3 => 180,
  6 => 90,
  8 => 270,
  _ => null,
};

/// `copyRotate(bakeOrientation(foto), angle: sudut)` dalam SATU salinan,
/// untuk orientasi EXIF tanpa cermin. Pikselnya identik dengan jalur dua
/// langkah (dijaga test `pindai_asli_orientasi_test.dart`): putaran kelipatan
/// 90° di paket `image` adalah permutasi piksel persis, jadi dua putaran sama
/// dengan satu putaran jumlahnya. Orientasi di EXIF hasil dihapus, sama seperti
/// `bakeOrientation`.
@visibleForTesting
img.Image tegakkanDanPutar(img.Image foto, int sudut) {
  final ifd = foto.exif.imageIfd;
  final orientasi = ifd.hasOrientation ? ifd.orientation ?? 1 : 1;
  final sudutExif = sudutExifTanpaCermin(orientasi);
  if (sudutExif == null) {
    return img.copyRotate(img.bakeOrientation(foto), angle: sudut);
  }

  final hasil = img.copyRotate(foto, angle: (sudutExif + sudut) % 360);
  if (orientasi != 1) hasil.exif.imageIfd.orientation = null;
  return hasil;
}

Future<
  ({
    img.Image warp,
    ({double blur, double kecerahan, double glare}) mutu,
    List<HasilPotongSel> potong,
    bool potongGagal,
    List<SelRapi> rapi,
  })
>
_ratakanDanUkurDiIsolate(
  ({
    img.Image foto,
    Homografi templateKeFoto,
    ({double w, double h}) halamanPt,
    double skala,
    PindaiLembar mesin,
    List<KotakSel> kotakPotong,
    List<HasilPotongSel> Function(img.Image, List<KotakPiksel>) potongSemua,
    List<KotakSel> kotakRapikan,
  })
  a,
) => Isolate.run(() => _ratakanDanUkur(a));

/// Hasil pemeriksaan coretan per potongan. [coretan]: potongan yang tampak
/// dicoret. [gagal]: potongan yang detektornya melempar galat. Dua himpunan ini
/// sengaja TERPISAH: detektor yang rusak bukan bukti kertasnya dicoret.
typedef HasilCariCoretan = ({Set<String> coretan, Set<String> gagal});

/// Garis tabel foto [citra] di isolate latar (kerja per piksel), untuk
/// cadangan perataan [JalankanPindaiAsli.cariGridFn].
Future<HasilGridTanpaTemplat?> cariGridDiIsolate(img.Image citra) =>
    Isolate.run(() => DeteksiGridTanpaTemplat.cari(citra));

/// Kunci potongan yang tampak dicoret, dihitung di isolate latar (puluhan
/// potongan, tidak boleh memblokir isolate UI). Yang dikirim cuma [gambar].
Future<HasilCariCoretan> cariCoretanDiIsolate(Map<String, img.Image> gambar) =>
    Isolate.run(() => cariCoretan(gambar, _periksaCoretan));

bool _periksaCoretan(img.Image potongan) =>
    DeteksiCoretan.periksa(potongan).coretan;

/// Pisahkan potongan yang tampak dicoret dari potongan yang detektornya gagal.
/// Detektor yang gagal pada satu potongan tidak menggugurkan pindai dan TIDAK
/// dihitung sebagai coretan: kuncinya masuk [HasilCariCoretan.gagal], supaya
/// pemanggil mencatatnya sebagai sel yang gagal dibaca (ikut hitungan
/// `pembacaMati`). [periksa] dipisah dari `DeteksiCoretan` supaya galatnya bisa
/// disuntikkan di test.
@visibleForTesting
HasilCariCoretan cariCoretan(
  Map<String, img.Image> gambar,
  bool Function(img.Image potongan) periksa,
) {
  final coretan = <String>{};
  final gagal = <String>{};
  for (final e in gambar.entries) {
    try {
      if (periksa(e.value)) coretan.add(e.key);
    } catch (_) {
      gagal.add(e.key);
    }
  }
  return (coretan: coretan, gagal: gagal);
}

/// Encode PNG tiap potongan di isolate latar. Yang dikirim cuma [gambar].
Future<Map<String, Uint8List>> encodePotonganDiIsolate(
  Map<String, img.Image> gambar,
) => Isolate.run(() => _encodePotongan(gambar));

Map<String, Uint8List> _encodePotongan(Map<String, img.Image> gambar) => {
  for (final e in gambar.entries)
    e.key: Uint8List.fromList(img.encodePng(e.value)),
};

({
  img.Image warp,
  ({double blur, double kecerahan, double glare}) mutu,
  List<HasilPotongSel> potong,
  bool potongGagal,
  List<SelRapi> rapi,
})
_ratakanDanUkur(
  ({
    img.Image foto,
    Homografi templateKeFoto,
    ({double w, double h}) halamanPt,
    double skala,
    PindaiLembar mesin,
    List<KotakSel> kotakPotong,
    List<HasilPotongSel> Function(img.Image, List<KotakPiksel>) potongSemua,
    List<KotakSel> kotakRapikan,
  })
  a,
) {
  final warp = ratakanHalaman(
    a.foto,
    a.templateKeFoto,
    halamanPt: a.halamanPt,
    skala: a.skala,
  );

  // Kotak templat (ternormal 0..1) → piksel kanvas. Kosong = tidak ada kerja.
  final kotak = <KotakPiksel>[
    for (final k in a.kotakPotong)
      (
        x: k.x * warp.width,
        y: k.y * warp.height,
        w: k.w * warp.width,
        h: k.h * warp.height,
      ),
  ];

  // Galat tak terduga di pemotong tidak boleh menjatuhkan seluruh pindai:
  // daftar kosong → pembaca memakai crop sel apa adanya (jalur sebelum v2).
  // Tidak senyap: [potongGagal] sampai ke `HasilBacaAsli.pemotongGagal`.
  List<HasilPotongSel> potong;
  var potongGagal = false;
  try {
    potong = kotak.isEmpty ? const [] : a.potongSemua(warp, kotak);
  } catch (_) {
    potong = const [];
    potongGagal = true;
  }

  // Struktur tabel dinamis: tepi tiap sel dicari dari garis tabel di kanvas
  // ini (bukan dipercaya dari koordinat perkiraan). Di isolate yang sama:
  // kanvas 4,4 MP tidak disalin lagi.
  final rapi = RapikanSel.rapikan(warp, [
    for (final k in a.kotakRapikan)
      (
        x: k.x * warp.width,
        y: k.y * warp.height,
        w: k.w * warp.width,
        h: k.h * warp.height,
      ),
  ]);

  return (
    warp: warp,
    mutu: a.mesin.mutu(warp),
    potong: potong,
    potongGagal: potongGagal,
    rapi: rapi,
  );
}
