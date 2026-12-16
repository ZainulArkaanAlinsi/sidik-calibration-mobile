import 'dart:collection' show MapBase;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';

import '../../core/utils/angka.dart';
import '../../models/calibration_detail.dart'
    show
        IsianTeknisi,
        MeasurementResult,
        RawMeasurement,
        StatusStandar,
        TahapPembacaan;
import '../../models/calibration_draft.dart' show LokasiKalibrasi;
import '../../models/equipment_lookup.dart';
import '../../core/utils/jam_lembar.dart';
import '../../models/lembar_kerja.dart';
import 'cek_bacaan_kamera.dart';
import 'grid_sensor_state.dart';
import '../../models/lembar_kerja_submission.dart';
import '../../models/peran_isian_identitas.dart';
import '../../models/titik_sesi.dart';
import 'titik_sesi_state.dart';
import '../../models/worksheet_template.dart' show WorksheetTemplate;
import '../../models/worksheet_scan.dart';
import '../../services/gabung_tabel.dart';
import '../../services/peta_tabel_foto.dart';

/// Angka di lembar kerja diketik teknisi lapangan, yang kadang pakai koma
/// (`22,2`) karena itu yang dipakai di formulir kertasnya. Dua-duanya
/// diterima; yang dikirim ke backend selalu titik.
double? parseAngka(String teks) =>
    double.tryParse(teks.trim().replaceAll(',', '.'));

/// Pecah isi kotak [TipeField.daftarAngka] jadi daftar angka.
///
/// Pemisah utamanya `+` — itu yang ditulis teknisi karena itu yang dia lakukan
/// (menumpuk keping anak timbangan: `20+20+10`). Titik-koma dan spasi ikut
/// diterima; kertas masternya sendiri menulisnya campur, dan menolak salah
/// satunya cuma bikin isian yang benar hilang di lapangan.
///
/// **Koma BUKAN pemisah** di sini, dan itu bukan kelalaian: koma itu koma
/// desimal ([parseAngka] menerimanya), jadi `20,5+10` wajib jadi `[20.5, 10]`.
/// Dibaca sebagai pemisah, dia jadi `[20, 5, 10]` — tiga keping bukan dua,
/// jumlah nominalnya melar 14,5 jadi 35, dan slot Mass-nya geser semua. Nggak
/// ada satu pun error di jalur itu; yang salah cuma seluruh titiknya.
///
/// Potongan yang nggak kebaca sebagai angka dibuang, bukan bikin seluruh
/// kotaknya gagal.
List<double> pecahDaftarAngka(String isi) => [
  for (final bagian in isi.split(RegExp(r'[+;\s]+')))
    if (parseAngka(bagian) case final double n) n,
];

/// Balikin angka ke bentuk yang enak diketik ulang: `22.5`, bukan `22.500000`
/// — dan bilangan bulat tanpa `.0` yang bikin teknisi ngira ada desimal
/// tersembunyi.
String formatAngka(double nilai) =>
    nilai == nilai.roundToDouble() ? nilai.toStringAsFixed(0) : '$nilai';

/// Kuning "diisi kamera — PERIKSA".
///
/// SATU tempat buat tiga penggambar: sel tabel ([TandaSel.keyakinanRendah]),
/// kotak grid Enclosure, dan sel matriks Autoklaf. Sengaja dipusatkan: warnanya
/// itu satu-satunya yang membedakan angka yang diketik orang dari angka yang
/// ditebak mesin, dan tiga nada kuning yang mirip-tapi-beda mengajari mata
/// teknisi bahwa bedanya nggak berarti apa-apa.
///
/// Sempat disalin bertiga sebagai literal, lengkap dengan tiga komentar yang
/// sama-sama mewanti "warnanya wajib persis sama" — persis risiko yang mereka
/// peringatkan.
const kuningPerluDicek = Color(0xFFB8860B);

/// Penanda yang nempel di satu sel tabel. Tiga keadaan, dua arti yang beda.
enum TandaSel {
  tidakAda,

  /// Diisi hasil pindai dengan vonis server kuning/merah — **saran** buat
  /// dicek. Nggak ngunci apa pun.
  keyakinanRendah,

  /// Admin minta sel INI dibetulin (kode sel di `revisi_field`) — **perintah**.
  ///
  /// Menang atas [keyakinanRendah] kalau dua-duanya kena sel yang sama: yang
  /// satu tebakan mesin, yang satu keputusan orang yang mau nandatangani
  /// sertifikatnya.
  revisi,
}

/// Satu baris di layar konfirmasi sebelum kirim: larutan standar, berapa kotak
/// yang keisi, dan rata-rata pembacaan After adjustment.
///
/// **Sengaja NGGAK bawa koreksi.** Koreksi = nilai standar − rata-rata, dan
/// nilai standar buat pH itu hasil koreksi kurva suhu yang dihitung server
/// (buffer 7 di 22,2 °C jadi 6,9889072, bukan 7,00). Kalau layar ini nebak
/// sendiri pakai nominal, angkanya beda dari yang nanti kecetak di sertifikat —
/// bikin masalah baru "layar vs PDF beda" persis yang lagi diberesin. Rata-rata
/// doang udah cukup buat tujuannya: teknisi lihat `1,83 → 1,90` dan sadar dia
/// salah ketik.
class RingkasanTitik {
  const RingkasanTitik({
    required this.label,
    required this.satuan,
    required this.terisi,
    required this.total,
    required this.desimal,
    this.rataRata,
  });

  /// Label larutan standar seperti yang tercetak di lembar kerja (`1,83`).
  final String label;
  final String satuan;

  /// Berapa kotak pembacaan After adjustment yang keisi, dari [total].
  final int terisi;
  final int total;

  /// Desimal buat nampilin [rataRata].
  final int desimal;

  /// `null` = baris ini belum diisi sama sekali.
  final double? rataRata;

  bool get kosong => rataRata == null;

  /// Ada kotak yang dilewat — bukan salah, tapi hampir selalu nggak disengaja.
  bool get adaYangKosong => terisi > 0 && terisi < total;
}

/// Isian satu baris tabel hasil: satu larutan standar, dua tahap
/// (before & after adjustment), masing-masing n pengulangan × 2 kolom.
///
/// Controller-nya dibikin sekali di sini dan hidup selama layar kebuka —
/// bukan digenerate ulang tiap `build()`, yang bakal bikin isian keapus tiap
/// kali layar digambar ulang.
class TitikState {
  TitikState({
    required this.titikUkur,
    required this.label,
    required this.jumlahPengulangan,
    required this.satuan,
    this.tipe,
    this.desimal,
    this.standardIdTercetak,
    this.standardNama,
    this.eksklusifDengan,
    this.onKetik,
    this.parameter,
    this.titikDitentukan = true,
    this.petunjukNominal,
    int? noProbeAwal,
  }) : standardId = standardIdTercetak,
       noProbeCtl = TextEditingController(text: noProbeAwal?.toString() ?? ''),
       titikCtl = TextEditingController(),
       _kotak = {};

  /// Dipanggil tiap ANGKA di baris ini berubah.
  ///
  /// Sel angka nggak punya `onChanged` — sengaja: rebuild seluruh formulir tiap
  /// ketukan tombol bikin tabel 87 kotak (Spectrophotometer) tersendat di HP.
  /// Jadi kabarnya lewat listener controller, dan yang dengerin milih sendiri
  /// mau ngapain. Layar cuma pakai buat NJADWALIN pratinjau, tanpa `setState`.
  final VoidCallback? onKetik;

  final double titikUkur;

  /// [titikUkur] beneran set point, bukan cuma penanda posisi baris.
  ///
  /// `false` cuma di lembar TIDS: kertasnya mencetak tujuh baris `Setpoint`
  /// KOSONG, dan angkanya ditulis teknisi di lapangan. Lihat
  /// [BarisTabelHasil.titikDitentukan].
  final bool titikDitentukan;

  /// Nominal server yang cuma tampil sebagai petunjuk abu-abu; kotaknya
  /// sendiri mulai kosong. Lihat [BarisTabelHasil.petunjukNominal].
  final double? petunjukNominal;

  /// Kotak `Setpoint` baris ini — cuma dipakai waktu [titikDitentukan] `false`.
  final TextEditingController titikCtl;

  /// Set point yang BERLAKU buat baris ini. `null` = belum diisi teknisi.
  ///
  /// **Ini yang dikirim, bukan [titikUkur].** Buat sembilan belas lembar lain
  /// keduanya sama; buat TIDS, [titikUkur] cuma nomor barisnya, dan
  /// mengirimnya apa adanya menerbitkan set point "1 °C … 7 °C" — angka yang
  /// nggak pernah diketik siapa pun dan nggak ditolak apa pun.
  double? get titikUkurEfektif => titikDitentukan
      ? titikUkur
      : parseAngka(titikCtl.text.trim().replaceFirst(RegExp(r'\*+$'), ''));

  /// Nominal yang diketik berakhiran BINTANG (`20*`) — keping KEDUA dari
  /// pasangan bernominal sama, cara kertas Anak Timbangan membedakannya.
  /// Bintangnya bukan bagian angka: [titikUkurEfektif] membuangnya, dan dia
  /// dikirim terpisah sebagai `measurements[].bintang`.
  bool get berbintang =>
      !titikDitentukan && titikCtl.text.trim().endsWith('*');

  /// Baris ini boleh ikut dikirim.
  ///
  /// Baris bawaan SELALU boleh — termasuk yang sama sekali belum disentuh:
  /// backend menyimpan titiknya mentah, dan itu yang bikin lembar setengah jadi
  /// tetap kebaca utuh sama admin. Yang ditahan cuma baris yang set point-nya
  /// memang belum ada, karena baris begitu nggak punya identitas buat dihitung.
  bool get siapKirim => titikUkurEfektif != null;

  /// Besaran yang diukur baris ini: `suhu` / `kelembaban`.
  ///
  /// Cuma Thermohygrometer yang punya — satu lembar, dua besaran. Ikut ke
  /// `measurements[].parameter`, dan ikut jadi pembeda waktu memulihkan sesi:
  /// set point `50` ada di DUA tabel lembar itu (50 °C dan 50 %RH), jadi angka
  /// saja nggak cukup buat tahu baris mana yang dimaksud.
  final String? parameter;

  /// No. Termokopel probe standar yang dicelup di set point ini.
  ///
  /// Cuma Thermocouple. Penomorannya BEDA per tipe sensor dan itu dari
  /// kertasnya sendiri: Type K 1–16, Type N MULAI DARI 3 (TCN3…TCN12), RTD
  /// selalu 17. Nomor yang nggak menunjuk probe mana pun bikin backend menahan
  /// titiknya — bukan mengoreksinya nol.
  final TextEditingController noProbeCtl;

  int? get noProbe => int.tryParse(noProbeCtl.text.trim());

  /// Jenis isian baris ini kalau BUKAN angka — sejauh ini cuma `jam`, baris
  /// `Time` di lembar Autoklaf. `null` = angka biasa, seperti seluruh baris di
  /// delapan alat lain.
  final String? tipe;
  final String label;
  final int jumlahPengulangan;

  /// Satuan pembacaan yang ikut ke `measurements[].satuan`.
  ///
  /// **Bisa berubah di tengah jalan**, beda dari kolom lain di kelas ini. Satu
  /// refractometer bisa nampilin n20D atau °Brix, dan teknisi milihnya di
  /// formulir ("7. Satuan Refracto") — lihat [LembarKerjaState.satuan]. Alat
  /// lain nggak pernah nyentuh ini: bentuk lembar kerjanya nggak punya kolom
  /// itu, jadi isinya tetap `bentuk.satuan` dari awal sampai kirim.
  String satuan;

  /// Jumlah desimal resolusi titik ini (Turbidimeter 2/1/0). `null` = resolusi
  /// seragam. Dipakai buat mad pembacaan hasil kamera ke resolusi titik.
  final int? desimal;

  /// `titik_ukur` baris yang MENIADAKAN baris ini, atau null.
  ///
  /// Titik tengah Conductivity punya dua bentuk buat botol yang sama —
  /// `1412 µS/cm` & `1,412 mS/cm`. Yang diisi salah satu; kalau dua-duanya
  /// keisi, sistem nerima dua nilai buat satu botol.
  final double? eksklusifDengan;

  /// Ada pembacaan yang diisi tapi kolom suhunya di baris yang sama kosong?
  ///
  /// Nilai acuan larutan Conductivity DIGESER ikut suhu, jadi pembacaan tanpa
  /// suhu bukan sekadar data kurang — di master Excel-nya, kolom suhu kosong
  /// bikin polinomial dievaluasi pada T=0 dan keluar `0,738 mS/cm`: angka yang
  /// kelihatan wajar, bukan error, dan ikut tercetak di sertifikat.
  ///
  /// Dicek per (tahap, nomor repeat) — bukan per baris — supaya Repeat 3 yang
  /// bolong ketahuan walau Repeat 1 & 2 lengkap.
  bool get adaPembacaanTanpaSuhu {
    for (final entry in _kotak.entries) {
      final bagian = entry.key.split('|');
      if (bagian.length != 3 || bagian[1] != 'pembacaan') continue;
      if (entry.value.text.trim().isEmpty) continue;

      // Tabel yang NGGAK punya kolom suhu sama sekali dilewat.
      //
      // Turbidimeter & Chlorine dibaca nominal — lembarnya emang cuma satu
      // kolom. Tanpa penjaga ini tiap pembacaan mereka kebaca "suhunya
      // kosong" dan lembarnya nggak akan pernah bisa dikirim.
      final adaKolomSuhu = _kotak.keys.any(
        (k) => k.startsWith('${bagian[0]}|suhu|'),
      );
      if (!adaKolomSuhu) continue;

      final suhu = _kotak['${bagian[0]}|suhu|${bagian[2]}'];
      if (suhu == null || suhu.text.trim().isEmpty) return true;
    }

    return false;
  }

  /// Ada pembacaan yang meleset SATU ORDE atau lebih dari nominal barisnya.
  ///
  /// Nangkep salah satuan & koma kegeser, dan sengaja diadu ke [titikUkur]
  /// baris ini — bukan ke rentang alat. Dua-duanya udah dalam satuan yang SAMA
  /// PERSIS ([satuan] baris), jadi nggak perlu konversi apa pun, dan aturan
  /// metrologi di backend nggak perlu disalin ke sini buat melenceng belakangan.
  ///
  /// Kasus nyatanya sesi 53 (12 Agt 2026): teknisi milih baris varian
  /// **1,412 mS/cm** lalu ngetik **1413** — angka µS/cm, 1000× lipat. Backend
  /// ngitung Error = 1413 − 1,412 = 1411,588 dan itu nyampe admin sebagai
  /// lembar yang kelihatan sehat. Peringatan `pembacaan_di_luar_rentang` emang
  /// nyala 7×, tapi levelnya cuma peringatan dan orang yang bisa mbenerin —
  /// teknisi yang lagi berdiri di depan alatnya — udah nggak di situ.
  ///
  /// Faktor 10, bukan lebih ketat: alat yang beneran rusak parah masih boleh
  /// dikalibrasi dan hasilnya masih boleh jelek. Yang ditahan itu angka yang
  /// mustahil datang dari alat yang lagi diukur di titik ini.
  bool get adaPembacaanJauhDariTitik {
    // [titikUkurEfektif], BUKAN [titikUkur]. Bedanya cuma kelihatan di lembar
    // TIDS, dan di sana yang kedua nomor barisnya (1..7) — bukan set point.
    //
    // Dibandingkan ke nomor baris, teknisi yang mengetik set point 121,5 lalu
    // membaca 121,5 kena rasio 121,5 dan barisnya DITOLAK sebelum kirim.
    // Penjaga yang menahan angka sah persis kebalikan dari gunanya: yang dia
    // latih bukan ketelitian, tapi kebiasaan menekan lanjut tanpa membaca.
    final acuan = titikUkurEfektif;

    // Belum diisi = belum ada yang bisa dibandingkan. Barisnya juga nggak ikut
    // dikirim (lihat [siapKirim]), jadi nggak ada yang perlu ditahan.
    if (acuan == null || acuan == 0) return false;

    for (final entry in _kotak.entries) {
      final bagian = entry.key.split('|');
      if (bagian.length != 3 || bagian[1] != 'pembacaan') continue;

      final nilai = parseAngka(entry.value.text);
      if (nilai == null) continue;

      final rasio = nilai.abs() / acuan.abs();
      if (rasio >= 10 || rasio <= 0.1) return true;
    }

    return false;
  }

  /// Satu Repeat yang jauh menyimpang dari Repeat LAIN di baris yang sama.
  ///
  /// Beda dari [adaPembacaanJauhDariTitik], dan bedanya menentukan: yang itu
  /// mengadu ke NOMINAL titiknya (nangkep koma kegeser, 1000× lipat), yang ini
  /// mengadu antar-pembacaan (nangkep DIGIT KETUKER).
  ///
  /// Kejadian nyata `CAL/2026/08/0043`: titik 738,5 diketik
  /// `738,63 / 783,52 / 738,52`. `783,52` itu `738,52` dengan digit 3 & 8
  /// tertukar — cuma 6% dari nominalnya, jadi penjaga orde lolos mulus. Tapi
  /// STDEV baris itu meledak, dan buat alat yang U95-nya lahir per KELOMPOK
  /// (Spectrophotometer) satu angka itu menaikkan U95 sembilan titik saudaranya
  /// dari 0,40 nm ke 84,84 nm — 212× CMC lab. Sertifikatnya tetap terbit.
  ///
  /// Ambangnya dari RESOLUSI alat, bukan persen: alat resolusi 0,01 nm yang
  /// tiga bacaannya beda 45 nm itu mustahil, sementara beda 45 di alat
  /// resolusi 1 masih wajar. Faktor 1000 sengaja longgar — yang dicari salah
  /// ketik, bukan alat yang kurang stabil.
  bool get adaRepeatMenyimpang {
    final nilai = <double>[];

    for (final e in _kotak.entries) {
      final bagian = e.key.split('|');
      if (bagian.length != 3 || bagian[1] != 'pembacaan') continue;

      final n = parseAngka(e.value.text);
      if (n != null) nilai.add(n);
    }

    // Butuh minimal tiga: dengan dua angka, nggak ada cara tahu mana yang
    // nyasar — dua-duanya sama-sama "beda dari yang satunya".
    if (nilai.length < 3) return false;

    final urut = [...nilai]..sort();
    final tengah = urut[urut.length ~/ 2];

    // Sebaran yang masih masuk akal buat alat seresolusi ini.
    final batas = (desimal == null ? 0.01 : _langkah(desimal!)) * 1000;

    return nilai.any((n) => (n - tengah).abs() > batas);
  }

  static double _langkah(int desimal) {
    var l = 1.0;
    for (var i = 0; i < desimal; i++) {
      l /= 10;
    }

    return l;
  }

  /// Standar buffer khusus titik ini (buffer 4/7/10 beda-beda).
  ///
  /// Terisi otomatis dari pasangan tercetak di formulir; teknisi cuma nyentang
  /// buat mastiin larutan itu yang beneran dia pakai. Bisa ditimpa manual —
  /// kalau botolnya habis dan dia pakai lot lain, itu tetap harus bisa
  /// dicatat, tapi jadi keputusan sadar, bukan default yang gampang salah.
  int? standardId;

  /// Pasangan tercetak titik ini, dipegang terpisah dari [standardId] yang
  /// bisa berubah. Dipakai layar buat tau centangnya lagi nunjuk larutan yang
  /// tercetak atau udah ditimpa manual. Null = titik ini nggak punya pasangan.
  final int? standardIdTercetak;

  /// Nama standar pasangannya dari formulir, buat label centangnya. Nggak ikut
  /// berubah waktu [standardId] ditimpa manual — yang manual ambil namanya
  /// dari master standar.
  final String? standardNama;

  /// Centangnya lagi nunjuk larutan yang tercetak di formulir?
  bool get standarTercetakDipakai =>
      standardIdTercetak != null && standardId == standardIdTercetak;

  /// Kunci: `tahap|kolom|indexPengulangan`.
  final Map<String, TextEditingController> _kotak;

  TextEditingController kotak(String tahap, String kolom, int index) =>
      _kotak.putIfAbsent('$tahap|$kolom|$index', () {
        final controller = TextEditingController();
        if (onKetik != null) controller.addListener(onKetik!);

        return controller;
      });

  /// Isi satu kotak TANPA membuatnya kalau belum ada — beda dari [kotak].
  /// Dipakai ringkasan sebelum kirim, yang cuma membaca.
  String? teksKotakJikaAda(String tahap, String kolom, int index) =>
      _kotak['$tahap|$kolom|$index']?.text;

  /// Sudah ada isian apa pun di baris ini?
  ///
  /// [titikCtl] ikut dihitung: di lembar TIDS kotak `Setpoint` itu isian
  /// teknisi, bukan bagian bentuk lembar. Nggak ikut, teknisi yang baru
  /// mengetik ketujuh set point-nya lalu menekan back **kehilangan semuanya
  /// tanpa satu pun konfirmasi** — layar mengira lembarnya masih perawan.
  bool get adaIsian =>
      _kotak.values.any((c) => c.text.trim().isNotEmpty) ||
      titikCtl.text.trim().isNotEmpty ||
      standardId != null;

  /// Ada ANGKA yang diketik di baris ini? Beda dari [adaIsian], dan bedanya
  /// penting: [adaIsian] ikut ngitung `standardId`, yang KEISI SEJAK AWAL dari
  /// standar tercetak lembar kerja.
  ///
  /// Dipakai buat ngunci baris pasangan. Kalau pakai [adaIsian], dua varian
  /// satuan langsung saling ngunci begitu lembarnya kebuka — sebelum teknisi
  /// ngetik apa pun — dan nyentang standar malah MEMATIKAN barisnya.
  bool get adaPembacaan => _kotak.values.any((c) => c.text.trim().isNotEmpty);

  /// Salinan isian sel baris ini, buat diselamatkan waktu BENTUK lembar
  /// berubah (mis. teknisi milih alat, dan baris varian satuan menyusut).
  ///
  /// Yang kosong nggak ikut disalin — biar nempelnya nggak nimpa apa pun.
  /// Isian yang perlu selamat waktu tabelnya dibangun ulang.
  ///
  /// Kotak `Setpoint` ikut lewat kunci bersandi (`titik||0`) — bentuk yang sama
  /// dengan sel biasa supaya [tempelKotak] nggak butuh cabang kedua. Tanpa dia,
  /// set point yang barusan diketik teknisi hilang tiap bentuknya disegarkan.
  Map<String, String> salinKotak() => {
    for (final e in _kotak.entries)
      if (e.value.text.trim().isNotEmpty) e.key: e.value.text,
    if (!titikDitentukan && titikCtl.text.trim().isNotEmpty)
      kunciSetpoint: titikCtl.text,
  };

  /// Kunci sandi kotak `Setpoint` di dalam [salinKotak].
  static const kunciSetpoint = 'titik||0';

  /// Kebalikan [salinKotak]. Kunci yang bentuknya nggak dikenal dilewat, bukan
  /// bikin crash — salinan bisa datang dari bentuk lembar yang beda.
  void tempelKotak(Map<String, String> dari) {
    for (final e in dari.entries) {
      if (e.key == kunciSetpoint) {
        titikCtl.text = e.value;

        continue;
      }

      final bagian = e.key.split('|');
      if (bagian.length != 3) continue;
      final index = int.tryParse(bagian[2]);
      if (index == null) continue;
      kotak(bagian[0], bagian[1], index).text = e.value;
    }
  }

  /// Controller satu kotak tambahan baris ini.
  ///
  /// Nebeng [kotak] supaya ikut dapat semua yang sudah ada di sana sekaligus:
  /// listener pengetikan, pemulihan draft (`tahap|kolom|index`), dan
  /// pembuangan controller waktu layarnya ditutup. Awalan `kolombaris:`
  /// menjaganya nggak pernah bentrok dengan kode kolom tabel beneran.
  TextEditingController kotakBarisCtl(String tahap, String kode) =>
      kotak(tahap, 'kolombaris:$kode', 0);

  List<double?> _kolom(String tahap, String kolom) => List<double?>.generate(
    jumlahPengulangan,
    // Sel yang belum diisi jadi null, BUKAN dibuang — nomor Repeat-nya nggak
    // boleh geser. Lihat docblock TitikLembarKerja.
    (i) => parseAngka(kotak(tahap, kolom, i).text),
  );

  /// [kunciUtama] itu kunci sel tabel yang isinya jadi
  /// `measurements[].pembacaan` — lihat [LembarKerjaState.kunciTabelPembacaan].
  ///
  /// Dulu `sesudah_adjustment` MATI di sini. Sembilan belas lembar tabelnya
  /// memang bertahap `sesudah_adjustment`, jadi nggak ada yang kelihatan salah
  /// selama bertahun-tahun. Lembar TIDS tabelnya `pembacaan_uut`, dan
  /// akibatnya sunyi total: payloadnya terkirim dengan set point yang benar
  /// dan `pembacaan` NULL SEMUA — tiga puluh lima angka yang beneran diambil
  /// teknisi di lapangan nggak pernah nyampe server, di lembar yang penuh di
  /// layar dan tombol kirimnya jalan mulus.
  TitikLembarKerja toSubmission({
    String kunciUtama = 'sesudah_adjustment',
    List<FieldLembarKerja> kotakBaris = const [],
  }) {
    final titik = TitikLembarKerja(
      // `titikUkurEfektif`, bukan `titikUkur` — lihat docblock getternya.
      titikUkur: titikUkurEfektif ?? titikUkur,
      jumlahPengulangan: jumlahPengulangan,
      standardId: standardId,
      satuan: satuan.isEmpty ? null : satuan,
    );

    for (final f in kotakBaris) {
      final isi = kotakBarisCtl(kunciUtama, f.kode).text.trim();
      if (isi.isEmpty) continue;

      titik.kolomBaris[f.kode] = f.tipe == TipeField.daftarAngka
          ? pecahDaftarAngka(isi)
          : isi;
    }

    void salin(List<double?> dari, List<double?> ke) {
      for (var i = 0; i < ke.length && i < dari.length; i++) {
        ke[i] = dari[i];
      }
    }

    salin(_kolom(kunciUtama, 'pembacaan'), titik.pembacaan);
    for (var i = 0; i < titik.pembacaanTeks.length; i++) {
      final t = kotak(kunciUtama, 'pembacaan', i).text.trim();
      // Hanya teks yang benar-benar terbaca sebagai angka ikut dikirim.
      if (titik.pembacaan[i] != null && t.isNotEmpty) {
        titik.pembacaanTeks[i] = t;
      }
    }
    salin(_kolom(kunciUtama, 'suhu'), titik.suhu);
    salin(_kolom('sebelum_adjustment', 'pembacaan'), titik.pembacaanSebelum);
    salin(_kolom('sebelum_adjustment', 'suhu'), titik.suhuSebelum);

    return titik;
  }

  /// Payload satu titik lembar PASANGAN — dua deret, bukan satu.
  ///
  /// Bentuknya `Map` biasa, bukan [TitikLembarKerja], karena kunci `standar` &
  /// `uut` nggak ada di sana dan menambahkannya berarti tujuh belas alat lain
  /// ikut mengirim dua kunci kosong tiap titik. Lewat jalur yang sama dengan
  /// grid Enclosure (`measurementsGrid`).
  ///
  /// Sel kosong tetap `null` DI POSISINYA, sama seperti [toSubmission]: kalau
  /// Repeat 2 kosong lalu dibuang, Repeat 3 naik jadi Repeat 2 dan seluruh
  /// nomor pengulangan geser.
  ///
  /// ## Kunci selnya DATANG DARI BENTUK, nggak boleh dipatok
  ///
  /// Dulu method ini membaca `_kolom('standar', …)` & `_kolom('uut', …)` —
  /// dua string mati. Itu benar cuma karena kebetulan: Thermocouple dan
  /// Termometer Gelas memang ber-`grup` `standar`/`uut`, jadi
  /// [TabelHasil.kunciTabel] mereka sama persis dengan string yang dipatok.
  ///
  /// **Thermohygrometer tidak.** Lembarnya empat tabel — `suhu_standar`,
  /// `suhu_uut`, `kelembaban_standar`, `kelembaban_uut` — karena satu lembar
  /// memuat DUA parameter, dan tanpa `grup` yang berbeda keempatnya bakal
  /// berebut satu kunci sel. Akibatnya seratus sel yang diketik teknisi dibaca
  /// dari kunci yang tidak pernah ada:
  ///
  ///     sel diisi 100  →  payload berisi 0, KOSONG 100
  ///
  /// Dan karena [pasanganKosong] membaca kunci yang sama, tiap titiknya
  /// dianggap belum disentuh lalu **dibuang** dari `measurements` — jadi yang
  /// berangkat ke server bukan sekadar deret null, tapi lembar tanpa satu pun
  /// titik. Nol error di kedua sisi; lembarnya penuh di layar dan tombol
  /// kirimnya jalan mulus. Persis kelas kegagalan yang sudah dicatat dua kali
  /// di berkas ini.
  ///
  /// Jadi [deret] wajib dipasok pemanggil, dari bentuk lembarnya sendiri.
  Map<String, dynamic> toSubmissionPasangan(DeretPasangan deret) => {
    // `titikUkurEfektif`, bukan `titikUkur` — sama seperti [toSubmission].
    //
    // Buat tiga lembar pasangan pertama (Thermocouple, Gelas, Thermohygro)
    // keduanya SELALU sama: set point-nya tercetak di kertas, jadi `titikUkur`
    // memang set point. Lembar TIDS nggak: kertasnya nyetak tujuh baris
    // Setpoint KOSONG, dan `titikUkur` di situ cuma nomor barisnya (1..7).
    // Dibiarkan mentah, tiap sesi TIDS terkirim dengan set point 1, 2, 3…
    // — angkanya lengkap, kolom `Correction` terbit, dan yang salah cuma
    // titik yang diklaim sertifikat. Nggak ada satu pun error di jalur itu.
    'titik_ukur': titikUkurEfektif ?? titikUkur,
    if (satuan.isNotEmpty) 'satuan': satuan,
    if (standardId != null) 'standard_id': standardId,
    if (parameter != null) 'parameter': parameter,
    if (noProbe != null) 'no_probe': noProbe,
    'standar': _deret(deret, deret.kunciStandar),
    'uut': _deret(deret, deret.kunciUut),
  };

  /// Satu deret pembacaan, bentuknya ikut JUMLAH KOLOM tabelnya.
  ///
  ///  - **Satu kolom** (ketiga alat suhu): daftar angka apa adanya —
  ///    `[100.1, 100.2, null]`. Bentuk yang sudah dipakai sejak alat ke-18.
  ///  - **Banyak kolom** (Timer/Stopwatch): daftar OBJEK berkunci kode kolom —
  ///    `[{jam: 0, menit: 1, detik: 0, milidetik: 123}, …]`, karena satu
  ///    penunjukan stopwatch ditulis di empat kotak dan keempatnya satu angka.
  ///
  /// Ulangan yang keempat kotaknya kosong dikirim `null`, BUKAN objek kosong.
  /// Dua alasannya sama-sama mengikat: posisinya harus tetap (lihat docblock di
  /// atas), dan aturan `PenunjukanWaktu` di server MENOLAK objek yang keempat
  /// kotaknya kosong — objek kosong bikin lembar setengah jadi kena 422 di
  /// ulangan yang memang sengaja dilewati.
  List<dynamic> _deret(DeretPasangan bentuk, String kunci) {
    // Kolom milik SISI INI, bukan kolom pasangannya — lihat
    // [DeretPasangan.kolomUut].
    final kolom = bentuk.kolomUntuk(kunci);

    if (kolom.length == 1) {
      return _kolom(kunci, kolom.first);
    }

    return List<Map<String, double>?>.generate(jumlahPengulangan, (i) {
      final isi = <String, double>{};

      for (final kode in kolom) {
        final nilai = parseAngka(kotak(kunci, kode, i).text);
        if (nilai != null) isi[kode] = nilai;
      }

      return isi.isEmpty ? null : isi;
    });
  }

  /// Titik lembar pasangan yang sama sekali belum disentuh — nggak ikut
  /// dikirim, sama seperti set point grid Enclosure yang kosong.
  ///
  /// Kuncinya lewat [deret] dengan alasan yang sama seperti
  /// [toSubmissionPasangan]: kunci yang dipatok bikin SETIAP titik Thermohygro
  /// kelihatan kosong, dan seluruh lembarnya dibuang sebelum dikirim.
  bool pasanganKosong(DeretPasangan deret) =>
      _deret(deret, deret.kunciStandar).every((n) => n == null) &&
      _deret(deret, deret.kunciUut).every((n) => n == null);

  void dispose() {
    noProbeCtl.dispose();
    titikCtl.dispose();
    for (final c in _kotak.values) {
      c.dispose();
    }
  }
}

/// Kunci sel & kolom KEDUA tabel deret satu blok parameter lembar pasangan.
///
/// Ada supaya [TitikState.toSubmissionPasangan] nggak perlu tahu bentuk
/// lembarnya, dan supaya kunci selnya nggak dipatok jadi string mati — lihat
/// docblock method itu untuk kegagalan yang lahir dari mematoknya.
///
/// Satu blok parameter = satu pasang tabel. Thermohygrometer punya DUA blok
/// (`suhu` & `kelembaban`), jadi dua [DeretPasangan]; sisanya satu.
class DeretPasangan {
  const DeretPasangan({
    required this.kunciStandar,
    required this.kunciUut,
    required this.kolomStandar,
    required this.kolomUut,
  });

  /// [TabelHasil.kunciTabel] tabel sisi standar — `standar`, `suhu_standar`,
  /// atau `waktu_standar`, tergantung `grup` yang dikirim server.
  final String kunciStandar;

  final String kunciUut;

  /// Kode kolom per ulangan sisi STANDAR, urut seperti tercetak.
  /// `['pembacaan']` buat ketiga alat suhu; `['jam','menit','detik',
  /// 'milidetik']` buat Timer.
  final List<String> kolomStandar;

  /// Kode kolom sisi UUT. Kelima lembar pasangan yang ada sekarang mencetak
  /// kolom yang SAMA di kedua sisi, jadi isinya selalu sama dengan
  /// [kolomStandar] — tapi disimpan terpisah, bukan dianggap sama.
  ///
  /// Sebabnya bukan kerapian. Kalau suatu saat ada lembar yang kedua sisinya
  /// beda kolom, memakai daftar milik satu sisi buat sisi lain berarti membaca
  /// kunci sel yang nggak pernah digambar tabelnya: seluruh deret itu pulang
  /// `null`, `pasanganKosong` menyatakan titiknya belum disentuh, dan titiknya
  /// dibuang sebelum dikirim. Nol error — kegagalan yang bentuknya SAMA PERSIS
  /// dengan yang ditutup [TitikState.toSubmissionPasangan], cuma lewat sumbu
  /// kolom bukan sumbu kunci tabel.
  final List<String> kolomUut;

  /// Kode kolom sisi yang kunci selnya [kunci].
  List<String> kolomUntuk(String kunci) =>
      kunci == kunciStandar ? kolomStandar : kolomUut;
}

/// Isian satu baris "Usage Check".
class UsageCheckState {
  UsageCheckState({required this.standardId, this.dipakai = false})
    : keterangan = TextEditingController();

  final int standardId;
  bool dipakai;
  final TextEditingController keterangan;

  bool get adaIsian => dipakai || keterangan.text.trim().isNotEmpty;

  StandarDicek toSubmission() => StandarDicek(
    standardId: standardId,
    dipakai: dipakai,
    keterangan: keterangan.text,
  );

  void dispose() => keterangan.dispose();
}

/// Seluruh isian lembar kerja.
///
/// Sengaja dipisah dari widget-nya: layar cuma nampilin & manggil, penyusunan
/// payload-nya bisa diuji tanpa merender apa pun.
class LembarKerjaState {
  LembarKerjaState({
    required this.bentuk,
    required this.clientRequestId,
    this.profil,
    DateTime? tanggalKalibrasiAwal,
  }) {
    // Tanggal kalibrasi dikasih nilai awal HARI INI, bukan dibiarin kosong.
    // Ini satu-satunya kolom yang backend tolak kalau kosong waktu dikirim ke
    // admin (`required` di luar draft) — dan bikin teknisi kena 422 gara-gara
    // kolom yang jawabannya hampir selalu "hari ini" itu cuma bikin kesel.
    // Masih bisa dikosongin manual kalau dia mau nyimpen draft.
    tanggal.tulisSistem(
      'tanggal_kalibrasi',
      tanggalKalibrasiAwal ?? DateTime.now(),
    );
    _tanggalKalibrasiBawaan = tanggal['tanggal_kalibrasi'];

    _selaraskanKotakTeks();
    titikSesi.pasangBatasLembar(bentuk.batasTitik, bentuk.titikSesiBawaan);
    _terapkanSetKeDaftar();
    _bangunTitik();
    _selaraskanGrid();
  }

  /// Kolom yang isinya diketik butuh controller — dan `teks` itu satu-satunya
  /// tempat [spesifikasiAlat] & [kalimat] baca isiannya waktu payload disusun.
  bool _pakaiKotakTeks(FieldLembarKerja f) =>
      !f.turunan &&
      (f.tipe == TipeField.teks ||
          f.tipe == TipeField.teksPanjang ||
          f.tipe == TipeField.angka ||
          // `spesifikasi_alat.*` bertipe pilihan (mis. model & spindle
          // Viscometer) digambar `_BarisSpesifikasi`, bukan `_PilihanTetap`
          // — tanpa controller di sini kotaknya kepilih tapi nilainya nggak
          // pernah masuk `spesifikasiAlat` waktu dikirim.
          //
          // Kolom pilihan BIASA yang bawa daftar pilihannya sendiri juga ikut.
          // Autoklaf yang bikin ini perlu: `satuan_tekanan` & `display_tekanan`
          // nentuin arti angka tekanan (Bar vs Psi vs kPa), dan tanpa
          // controller di sini dua-duanya nggak pernah kekirim — angka
          // tekanannya sampai server tanpa satuan.
          //
          // Yang nggak bawa `pilihan` sengaja dilewat: itu kolom yang isinya
          // ditarik master (`thermohygro_standard_id`, `lokasi`,
          // `equipment.satuan`) dan punya jalur simpannya sendiri.
          (f.tipe == TipeField.pilihan &&
              (f.spesifikasiAlat || f.pilihan.isNotEmpty)));

  /// Samain isi `teks` sama bentuk yang lagi kepasang.
  ///
  /// Dipanggil ULANG dari [gantiBentuk], bukan cuma sekali di konstruktor.
  /// Dulu cuma di konstruktor, dan itu bolong: bentuk yang dipasang belakangan
  /// bisa bawa kolom yang bentuk awal nggak punya, dan kolom itu nggak dapat
  /// controller sama sekali. Akibatnya dua-duanya diam:
  /// `TextField(controller: null)` nampung ketikan di dalam dirinya sendiri
  /// terus ilang waktu dikirim (`teks[kode]` null → kolomnya dilewat), dan
  /// `_BarisSpesifikasi` yang butuh `teks[kode]!` buat dropdown malah matiin
  /// layarnya. Diadu ke bentuk pH → Spectrophotometer, ada 6 kolom yang
  /// kelewat — termasuk kelima `spesifikasi_alat.*` yang tercetak di
  /// sertifikat.
  void _selaraskanKotakTeks() {
    final dipakai = <String>{};

    for (final bagian in bentuk.bagian) {
      // Kolom "di luar kertas" ikut, bukan cuma `field`. Kolomnya nggak ada di
      // lembar cetak tapi tetap dikirim — `display_tekanan` di Autoklaf nentuin
      // cara baca manometer (Digital vs Analog 1/2/3), dan tanpa controller di
      // sini kotaknya nggak pernah digambar dan nilainya nggak pernah kekirim.
      for (final f in [...bagian.field, ...bagian.fieldDiLuarKertas]) {
        if (!_pakaiKotakTeks(f)) continue;
        dipakai.add(f.kode);
        teks.putIfAbsent(f.kode, TextEditingController.new);
      }
    }

    // Kolom yang udah nggak ada di bentuk baru dibuang — controller-nya nggak
    // ada yang megang lagi, dan `spesifikasiAlat` baca dari BENTUK, jadi
    // nyisainnya cuma bikin bocor.
    for (final kode in teks.keys.toList()) {
      if (dipakai.contains(kode)) continue;
      teks.remove(kode)!.dispose();
      _terisiDariAlat.remove(kode);
    }
  }

  /// Bikin baris tabel hasil buat [satuan] yang lagi kepilih.
  ///
  /// Dipisah dari konstruktor karena dipanggil lagi tiap satuan berubah:
  /// Refractometer ngirim titik standar yang beda per skala (1,33659/1,39986
  /// n20D vs 2,5/40 °Brix), jadi tabelnya ikut ganti — bukan cuma labelnya.
  /// Kunci `titik` buat satu baris tabel.
  ///
  /// Delapan alat lama: satu baris = satu TITIK UKUR (pH 4/7/10, Turbidimeter
  /// 1/100/1000), dan `titikUkur`-nya unik — jadi dia sendiri yang jadi kunci,
  /// sama persis kayak sebelum fungsi ini ada. Tabel Before & After yang
  /// urutan barisnya sama tetap berbagi satu `TitikState`, yang memang
  /// disengaja: satu titik memuat dua tahap.
  ///
  /// AUTOKLAF beda, dan bedanya bukan detail: kedelapan barisnya
  /// (`Time`, Disk 1-3, Indikator Suhu, Indikator Pressure, Tekanan atm awal,
  /// Suhu Ruang) itu BESARAN YANG BERBEDA, bukan tiga level dari besaran yang
  /// sama. Backend ngirim `titik_ukur: 0` buat kedelapannya karena emang nggak
  /// ada titik ukurnya. Dikunci pakai `titikUkur`, kedelapan baris itu jatuh
  /// ke satu `TitikState` dan saling nimpa — yang keliatan di layar cuma satu
  /// baris keisi, tujuh sisanya kosong tiap kali tabelnya dibangun ulang.
  ///
  /// Jadi: kunci pakai INDEKS baris cuma kalau `titikUkur`-nya ada yang
  /// kembar. Buat tabel yang titiknya unik — semua alat yang sudah ada —
  /// nilainya persis `titikUkur` seperti dulu, jadi nggak ada satu pun
  /// perilaku lama yang bergeser.
  ///
  /// Indeksnya sejajar antar-tabel karena urutan baris Before & After selalu
  /// sama; kalau suatu hari nggak sama lagi, yang pecah tabelnya, bukan diam-
  /// diam salah pasang.
  double kunciBaris(
    List<BarisTabelHasil> baris,
    int index, [
    TabelHasil? tabel,
  ]) {
    // Lembar PASANGAN dikunci ke POSISI baris di dalam blok parameternya,
    // bukan ke titik ukurnya.
    //
    // Sebabnya Thermohygrometer: set point `50` ada di DUA tabel lembar itu —
    // 50 °C di blok suhu dan 50 %RH di blok kelembapan. Dikunci ke angka,
    // dua baris itu berbagi satu `TitikState`, jadi barisnya tinggal sembilan
    // (bukan sepuluh) dan baris RH mewarisi satuan °C milik tetangganya. Nol
    // error; yang terbit sertifikat yang kehilangan satu titik.
    //
    // Deret standar & deret UUT SENGAJA berbagi kunci yang sama: dua-duanya
    // memang set point yang sama, dibaca bergantian. Yang membedakan isian
    // keduanya `TabelHasil.kunciTabel` di dalam `TitikState`, bukan kunci ini.
    if (tabel != null && tabel.berpasangan) {
      return (_offsetParameter(tabel.parameter) + index).toDouble();
    }

    // Tabel yang menyebut offsetnya sendiri — lihat `TabelHasil.offsetKunci`.
    // Dipakai lembar Timbangan supaya baris Repeatability (Middle 50 kg,
    // Maximum 100 kg) nggak berbagi `TitikState` dengan titik Accuracy 50 kg
    // & 100 kg yang nilainya kebetulan sama.
    if (tabel?.offsetKunci != null) {
      return (tabel!.offsetKunci! + index).toDouble();
    }

    final titikUnik = baris.map((b) => b.titikUkur).toSet().length;

    return titikUnik == baris.length
        ? baris[index].titikUkur
        : index.toDouble();
  }

  /// Kunci sel & kolom kedua tabel deret buat blok [parameter].
  ///
  /// Dibaca dari BENTUK tiap kali, bukan disimpan: bentuk lembar bisa diganti
  /// (mis. jumlah kolom pengulangan disetel ulang), dan deskriptor basi bikin
  /// payload dibaca dari kunci yang sudah nggak ada — kelas kegagalan yang
  /// persis sama dengan yang ditutup [TitikState.toSubmissionPasangan].
  ///
  /// `null` = lembar ini nggak punya blok pasangan untuk parameter itu. Titik
  /// yang jatuh ke situ nggak ikut dikirim, dan itu jawaban yang benar: tanpa
  /// tabel, nggak ada satu pun sel yang bisa dibaca.
  DeretPasangan? deretPasangan(String? parameter) {
    String? standar;
    String? uut;
    List<String>? kolomStandar;
    List<String>? kolomUut;

    for (final bagian in bentuk.bagian) {
      for (final t in bagian.tabel) {
        if (!t.berpasangan || (t.parameter ?? '') != (parameter ?? '')) {
          continue;
        }

        // Kolom diambil dari tabel SISINYA masing-masing. Dulu dari tabel mana
        // pun yang ketemu duluan lalu dipakai buat dua-duanya — benar buat
        // kelima lembar yang ada, tapi diam-diam mengikat keduanya harus sama.
        // Lihat [DeretPasangan.kolomUut].
        if (t.deretStandar) {
          standar ??= t.kunciTabel;
          kolomStandar ??= [for (final k in t.kolom) k.kode];
        }

        if (t.deretUut) {
          uut ??= t.kunciTabel;
          kolomUut ??= [for (final k in t.kolom) k.kode];
        }
      }
    }

    if (standar == null ||
        uut == null ||
        kolomStandar == null ||
        kolomStandar.isEmpty ||
        kolomUut == null ||
        kolomUut.isEmpty) {
      return null;
    }

    return DeretPasangan(
      kunciStandar: standar,
      kunciUut: uut,
      kolomStandar: kolomStandar,
      kolomUut: kolomUut,
    );
  }

  /// Nomor kunci pertama buat satu blok parameter lembar pasangan.
  ///
  /// Dihitung dari BENTUK, bukan disimpan: blok bisa berubah waktu bentuknya
  /// diganti, dan offset basi bikin dua blok tumpang tindih lagi.
  int _offsetParameter(String? parameter) {
    var offset = 0;

    for (final p in _urutanParameter()) {
      if (p == (parameter ?? '')) return offset;
      offset += _jumlahBarisParameter(p);
    }

    return offset;
  }

  /// Parameter lembar ini, urut seperti tercetak di kertas.
  List<String> _urutanParameter() {
    final urut = <String>[];

    for (final bagian in bentuk.bagian) {
      for (final t in bagian.tabel) {
        if (!t.berpasangan) continue;
        final p = t.parameter ?? '';
        if (!urut.contains(p)) urut.add(p);
      }
    }

    return urut;
  }

  int _jumlahBarisParameter(String parameter) {
    for (final bagian in bentuk.bagian) {
      for (final t in bagian.tabel) {
        if (t.berpasangan && (t.parameter ?? '') == parameter) {
          return barisTabel(t).length;
        }
      }
    }

    return 0;
  }

  /// Titik ukur yang DIATUR TEKNISI, buat lembar yang `titik_bisa_diubah`.
  ///
  /// Kosong = pakai baris bawaan dari backend. Cuma TITS yang mengisinya:
  /// rentang alat pelanggan beda-beda (sesi contohnya −20…1000 sembilan titik
  /// dan 0…1200 delapan titik), jadi baris yang datang dari backend cuma SARAN.
  ///
  /// Disimpan sebagai daftar angka, bukan daftar [BarisTabelHasil]: yang boleh
  /// diubah teknisi cuma nilainya — satuan, resolusi, dan standar acuannya tetap
  /// milik bentuk.
  ///
  /// Satu daftar per BAGIAN (kunci = `bagian.kode`), bukan satu untuk seluruh
  /// lembar. Thermohygro punya dua bagian bertitik-bisa-diubah — Suhu (°C) dan
  /// Kelembaban (%RH); dengan satu daftar, mengubah titik suhu ikut menimpa
  /// titik %RH tanpa error apa pun (audit 6 Okt 2026).
  final Map<String, List<double>> _titikKustom = {};

  /// Bagian ber-kartu yang sedang ditampilkan sebagai TABEL atas permintaan
  /// teknisi (kode bagian). Murni tampilan — tidak ikut payload maupun draft.
  final Set<String> bagianSebagaiTabel = {};

  /// Kode bagian pemilik [tabel], dicocokkan lewat identitas objek.
  String? _kodeBagianTabel(TabelHasil tabel) {
    for (final bagian in bentuk.bagian) {
      if (bagian.tabel.any((t) => identical(t, tabel))) return bagian.kode;
    }
    return null;
  }

  /// Bagian PERTAMA yang titiknya boleh diatur — bawaan [aturTitik] kalau
  /// pemanggil tidak menyebut bagian (lembar bertitik-ubah satu bagian, TITS).
  String? get _bagianTitikPertama {
    for (final bagian in bentuk.bagian) {
      if (bagian.tabel.any((t) => t.titikBisaDiubah)) return bagian.kode;
    }
    return null;
  }

  /// Baris tambahan di tabel yang nominalnya DIKETIK teknisi (`titik_ukur`
  /// null di bentuk — Anak Timbangan, TIDS).
  ///
  /// Kertasnya punya sepuluh baris, tapi satu set anak timbangan di lapangan
  /// bisa lima belas keping (laporan 5 Okt 2026). Barisnya ditambah di HP, bukan
  /// di bentuk server: server menomori keping berurutan dari `measurements[]`
  /// dan menerima sampai [batasBaris] entri, jadi sisi sana tidak perlu tahu
  /// berapa baris kertasnya.
  int barisTambahan = 0;

  /// Baris terbanyak yang sertifikatnya masih pas SATU halaman.
  ///
  /// Server menerima sampai 60 `measurements`, tapi sertifikat Anak Timbangan
  /// diukur dompdf: 40 keping muat, 45 meluap ke halaman dua
  /// (`AnakTimbanganSertifikatSatuHalamanTest`, 6 Okt 2026). Pemilik proyek
  /// mewajibkan sertifikat pas satu halaman, jadi HP berhenti di 40.
  static const batasBaris = 40;

  /// [TitikState] milik baris ke-[index] di [baris].
  ///
  /// Kuncinya WAJIB dihitung lewat [kunciBaris] — bukan dari `titikUkur`
  /// langsung. Dua bentuk lembar bikin keduanya beda: lembar pasangan
  /// (Thermohygro) mengunci ke posisi di dalam blok parameternya, dan tabel
  /// yang penanda barisnya kembar jatuh ke mode indeks. Mengambil pintasan di
  /// sini berarti kotak yang digambar dan kotak yang dikirim jadi dua objek
  /// yang beda — dan bedanya nggak memunculkan error di mana pun.
  ///
  /// `null` cuma kalau tabelnya belum dibangun; layar menggambar kotak mati.
  TitikState? titikUntukBaris(
    List<BarisTabelHasil> baris,
    int index,
    TabelHasil tabel,
  ) => titik[kunciBaris(baris, index, tabel)];

  /// Baris tabel yang BERLAKU sekarang — bawaan backend, atau hasil susunan
  /// teknisi kalau tabelnya boleh diubah.
  ///
  /// Semua yang butuh daftar baris lewat sini, BUKAN `tabel.barisUntuk()`
  /// langsung: kalau ada satu saja yang masih baca bentuk mentah, tabel yang
  /// digambar dan titik yang dikirim jadi beda isi — dan bedanya nggak
  /// memunculkan error di mana pun.
  List<BarisTabelHasil> barisTabel(TabelHasil tabel, [String? satuanCalon]) {
    final mentah = tabel.barisUntuk(satuanCalon ?? satuan);

    if (barisTambahan > 0 && _barisDiketik(tabel, mentah)) {
      return [...mentah, ..._barisLanjutan(mentah, barisTambahan)];
    }

    // Keputusan pemilik 16 Des 2026: kotak nominal SEMUA lembar mulai kosong.
    // Tabel yang titiknya diatur teknisi lewat pengatur titik (daftar titik
    // sesi) tidak disentuh — nominalnya memang pilihan teknisi.
    final bawaan = tabel.titikBisaDiubah
        ? mentah
        : [for (final b in mentah) b.denganNominalKosong()];

    final titikKustom = _titikKustom[_kodeBagianTabel(tabel)] ?? const [];
    if (!tabel.titikBisaDiubah || titikKustom.isEmpty) return bawaan;

    // Contoh dipakai buat mewarisi satuan/desimal/tipe/standar — yang berubah
    // cuma NILAI titiknya. Kalau bentuknya nggak punya baris sama sekali
    // (nggak pernah kejadian, tapi murah dijaga), baris kustomnya tetap jalan
    // dengan satuan lembar.
    final contoh = bawaan.isEmpty ? null : bawaan.first;

    return [
      for (final nilai in titikKustom)
        contoh == null
            ? BarisTabelHasil(titikUkur: nilai, label: _labelTitik(nilai))
            : contoh.salinDenganTitik(nilai, _labelTitik(nilai)),
    ];
  }

  /// Label baris buat titik yang diketik teknisi — `-20 °C`, `1000 °C`.
  ///
  /// Mengikuti bentuk label bawaan backend (`rtrim` nol di belakang koma) biar
  /// baris tambahan nggak kelihatan beda dari baris saran.
  String _labelTitik(double nilai) {
    final teks = nilai == nilai.roundToDouble()
        ? nilai.toInt().toString()
        : nilai.toString();
    final satuanBaris = bentuk.satuan;

    return satuanBaris.isEmpty ? teks : '$teks $satuanBaris';
  }

  /// Ganti seluruh daftar titik dengan [nilai], lalu bangun ulang tabelnya
  /// dengan isian yang sudah diketik tetap dipertahankan.
  ///
  /// Duplikat dibuang dan urutannya dinaikkan: dua baris bertitik sama bikin
  /// [kunciBaris] jatuh ke mode indeks, dan dari situ dua baris yang keliatan
  /// sama di layar nunjuk ke kotak yang beda-beda.
  ///
  /// [bagian] = kode bagian yang titiknya diatur. Null = bagian pertama yang
  /// bertitik-ubah (lembar satu bagian seperti TITS).
  void aturTitik(Iterable<double> nilai, {String? bagian}) {
    final kode = bagian ?? _bagianTitikPertama;
    if (kode == null) return;

    final baru = nilai.toSet().toList()..sort();

    // Tabel BERPASANGAN (Thermohygro) dikunci ke POSISI baris — lihat
    // [kunciBaris]. Tanpa peta ini, menghapus 25 °C dari 15/25/35 menggeser
    // bacaan 35 °C ke baris kedua, yang kini 35… lalu bacaan 25 °C mendarat di
    // set point 35 — tanpa error (tinjauan 6 Okt 2026). Isian dipindah menurut
    // NILAI titiknya; titik yang dihapus ikut kehilangan isiannya, seperti yang
    // dijanjikan pengatur titik.
    //
    // Peta disusun untuk SEMUA tabel berpasangan di lembar, bukan cuma yang
    // ada di bagian [kode]: kunci baris = offset blok parameter + posisi, dan
    // offset blok kelembapan = jumlah baris blok suhu. Menghapus titik suhu
    // menggeser KUNCI seluruh blok kelembapan; tanpa dipetakan isiannya
    // mendarat di set point tetangga (RH 30% di baris 49%) tanpa error.
    final petaKunci = _petaKunciBerpasangan(() {
      _titikKustom[kode] = baru;

      return true;
    })!;

    _bangunTitik(pertahankanIsian: true, petaKunci: petaKunci);
  }

  /// Peta kunci baris LAMA -> BARU untuk SEMUA tabel berpasangan di lembar,
  /// dihitung dari keadaan sebelum dan sesudah [ubah] (yang mengubah set titik
  /// dan memulangkan `false` kalau ternyata tidak ada yang berubah).
  ///
  /// Dicocokkan menurut NOMINAL baris di tabel yang sama; `null` = nominalnya
  /// sudah tidak ada (isiannya dibuang). `null` dipulangkan bila [ubah]
  /// memulangkan `false`.
  Map<double, double?>? _petaKunciBerpasangan(bool Function() ubah) {
    final lama = <TabelHasil, List<(double, double)>>{};
    for (final bagian in bentuk.bagian) {
      for (final t in bagian.tabel) {
        if (!t.berpasangan) continue;

        final baris = barisTabel(t);
        lama[t] = [
          for (var i = 0; i < baris.length; i++)
            (kunciBaris(baris, i, t), baris[i].titikUkur),
        ];
      }
    }

    if (!ubah()) return null;

    final peta = <double, double?>{};
    for (final e in lama.entries) {
      final baru = barisTabel(e.key);
      for (final (kunci, nominal) in e.value) {
        final j = baru.indexWhere((b) => nominalCocok(b.titikUkur, nominal));
        peta[kunci] = j < 0 ? null : kunciBaris(baru, j, e.key);
      }
    }

    return peta;
  }

  /// Tabel yang barisnya boleh DITAMBAH: titiknya diatur teknisi dan
  /// nominalnya diketik per baris (bukan daftar titik cetak seperti TITS).
  static bool _barisDiketik(TabelHasil tabel, List<BarisTabelHasil> bawaan) =>
      tabel.titikBisaDiubah &&
      bawaan.isNotEmpty &&
      !bawaan.every((b) => b.titikDitentukan);

  /// [jumlah] baris lanjutan, mewarisi bentuk baris terakhir. Labelnya
  /// meneruskan nomor baris terakhir (`Keping 10` → `Keping 11`).
  static List<BarisTabelHasil> _barisLanjutan(
    List<BarisTabelHasil> bawaan,
    int jumlah,
  ) {
    final contoh = bawaan.last;
    final cocok = RegExp(r'^(.*?)(\d+)$').firstMatch(contoh.label.trim());
    final awalan = cocok?.group(1) ?? '';
    final nomorTerakhir = int.tryParse(cocok?.group(2) ?? '') ?? bawaan.length;

    return [
      for (var k = 1; k <= jumlah; k++)
        BarisTabelHasil(
          titikUkur: contoh.titikUkur,
          titikDitentukan: false,
          label: '$awalan${nomorTerakhir + k}',
          desimal: contoh.desimal,
          resolusi: contoh.resolusi,
          standardId: contoh.standardId,
          standardNama: contoh.standardNama,
          satuan: contoh.satuan,
          tipe: contoh.tipe,
        ),
    ];
  }

  /// [tabel] ini boleh ditambah barisnya, dan belum menyentuh [batasBaris]?
  bool bisaTambahBaris(TabelHasil tabel) {
    final bawaan = tabel.barisUntuk(satuan);

    return _barisDiketik(tabel, bawaan) &&
        bawaan.length + barisTambahan < batasBaris;
  }

  /// Tambah [jumlah] baris ke SEMUA tabel bernominal-ketik sekaligus.
  ///
  /// Sekaligus, bukan per tabel: keempat tabel ABBA Anak Timbangan berbagi
  /// nomor baris — baris ke-i keempatnya mendarat di SATU `measurements[i]`.
  /// Satu tabel yang barisnya lebih panjang meninggalkan kepingnya tanpa tiga
  /// peran yang lain, dan titik itu ditolak server.
  void tambahBaris([int jumlah = 1]) {
    barisTambahan += jumlah;
    _bangunTitik(pertahankanIsian: true);
  }

  /// Pastikan tabel bernominal-ketik punya minimal [jumlah] baris — dipakai
  /// waktu draft dengan lebih dari sepuluh keping dibuka ulang.
  void _pastikanJumlahBaris(TabelHasil tabel, int jumlah) {
    final bawaan = tabel.barisUntuk(satuan);
    if (!_barisDiketik(tabel, bawaan)) return;

    final kurang = jumlah - (bawaan.length + barisTambahan);
    if (kurang > 0) tambahBaris(kurang);
  }

  /// Titik yang berlaku sekarang di bagian bertitik-ubah PERTAMA, urut.
  List<double> get titikBerlaku {
    final kode = _bagianTitikPertama;
    return kode == null ? const [] : titikBerlakuUntuk(kode);
  }

  /// Titik yang berlaku sekarang di bagian [kode], urut — buat pengatur titik
  /// bagian itu.
  List<double> titikBerlakuUntuk(String kode) {
    final kustom = _titikKustom[kode];
    if (kustom != null && kustom.isNotEmpty) return List.unmodifiable(kustom);

    for (final bagian in bentuk.bagian) {
      if (bagian.kode != kode) continue;
      for (final t in bagian.tabel) {
        if (t.titikBisaDiubah) {
          return [for (final b in t.barisUntuk(satuan)) b.titikUkur];
        }
      }
    }

    return const [];
  }

  /// Lembar ini titiknya boleh diatur teknisi?
  bool get titikBisaDiubah =>
      bentuk.bagian.any((bagian) => bagian.tabel.any((t) => t.titikBisaDiubah));

  // ------------------------------------------------- titik ukur SESI (§55)

  /// Set titik ukur sesi yang disimpan SERVER — sama di semua perangkat yang
  /// membuka sesi ini. Lihat [TitikSesiState] dan
  /// `docs/perintah-frontend-titik-ukur-sesi.md` di repo API.
  ///
  /// Cuma berlaku kalau [titikSesiAktif]; lembar lain jalan persis seperti
  /// sebelum fitur ini ada ([_titikKustom] + pengatur titik lama).
  final TitikSesiState titikSesi = TitikSesiState();

  /// Nominal yang punya pembacaan TERSIMPAN di server (`pembacaan_mentah`).
  final Set<double> _nominalTersimpan = {};

  /// Tabel bentuk yang barisnya titik ukur (bukan tabel `spesifikasi_alat.*`
  /// atau tabel tanpa tempat simpan).
  bool _tabelTitik(TabelHasil t) =>
      !t.tanpaTempatSimpan &&
      !(t.simpanKe?.startsWith('spesifikasi_alat') ?? false) &&
      t.barisUntuk(satuan).isNotEmpty;

  /// Bagian lembar tempat titik tabel batas [kode] digambar: bagian yang
  /// kodenya sama (Timbangan `akurasi`), lalu bagian bertitik-ubah pertama,
  /// lalu bagian pertama yang punya tabel titik.
  BagianLembarKerja? bagianTitikSesi(String kode) {
    for (final b in bentuk.bagian) {
      if (b.kode == kode && b.matriks == null && b.tabel.any(_tabelTitik)) {
        return b;
      }
    }
    for (final b in bentuk.bagian) {
      if (b.matriks == null && b.tabel.any((t) => t.titikBisaDiubah)) return b;
    }
    for (final b in bentuk.bagian) {
      if (b.matriks == null && b.tabel.any(_tabelTitik)) return b;
    }
    return null;
  }

  /// Cara baris tabel [kode] berhubungan dengan set titik. `null` = HP belum
  /// bisa memetakan bentuk ini (lembar pasangan bersetpoint-ketik seperti
  /// TIDS) — perilaku lama dipakai.
  ModeBarisTitikSesi? modeTitikSesi(String kode) {
    final bagian = bagianTitikSesi(kode);
    if (bagian == null) return null;

    final tabel = [
      for (final t in bagian.tabel)
        if (_tabelTitik(t)) t,
    ];
    if (tabel.isEmpty) return null;

    final baris = tabel.first.barisUntuk(satuan);
    if (baris.any((b) => !b.titikDitentukan)) {
      return tabel.any((t) => t.berpasangan) ? null : ModeBarisTitikSesi.ketik;
    }
    if (tabel.any((t) => t.titikBisaDiubah)) return ModeBarisTitikSesi.daftar;
    return ModeBarisTitikSesi.tetap;
  }

  /// Titik ukur sesi dipakai lembar ini: server bilang didukung DAN tiap
  /// tabelnya bisa dipetakan HP ke baris lembar.
  bool get titikSesiAktif {
    final b = titikSesi.batas;
    if (b == null || !b.didukung) return false;
    return b.tabel.every((t) => modeTitikSesi(t.kode) != null);
  }

  /// Tabel batas yang dikelola di [bagian], atau `null`.
  TabelBatasTitik? tabelTitikSesiDi(BagianLembarKerja bagian) {
    if (!titikSesiAktif) return null;
    for (final t in titikSesi.batas!.tabel) {
      if (bagianTitikSesi(t.kode)?.kode == bagian.kode) return t;
    }
    return null;
  }

  /// Alasan server lembar ini BELUM mendukung titik sesi — ditampilkan sekali
  /// di bagian tabel titik pertama, tanpa pengatur titik baru.
  String? alasanTitikSesiDi(BagianLembarKerja bagian) {
    final b = titikSesi.batas;
    if (b == null || b.didukung || b.alasan == null) return null;
    for (final x in bentuk.bagian) {
      if (x.matriks == null && x.tabel.any(_tabelTitik)) {
        return x.kode == bagian.kode ? b.alasan : null;
      }
    }
    return null;
  }

  /// Titik bernominal [nominal] dinonaktifkan di set sesi — barisnya dikunci
  /// (pembacaannya wajib dikirim balik apa adanya).
  bool titikSesiNonaktif(double nominal) =>
      titikSesiAktif && titikSesi.nonaktif(nominal);

  /// Nominal titik yang dimiliki baris [s]: set point tercetak, set point
  /// yang diketik, atau — tabel kedua dst. lembar ber-deret-bernama (DOWN
  /// Tekanan) yang tidak punya set point sendiri — set point baris acuannya.
  double? _nominalTitikState(TitikState s) {
    if (s.titikDitentukan) return s.titikUkur;
    final diketik = s.titikUkurEfektif;
    if (diketik != null) return diketik;

    for (final t in tabelDeretBernama) {
      final baris = barisTabel(t);
      for (var i = 0; i < baris.length; i++) {
        if (identical(titikUntukBaris(baris, i, t), s)) {
          final dariAcuan = acuanNominal(t, i)?.titikUkurEfektif;
          if (dariAcuan != null) return dariAcuan;
        }
      }
    }
    // Kotak masih kosong: titik sesi tetap dikenali dari nominal server.
    return s.petunjukNominal;
  }

  /// Alasan nonaktif titik sesi milik baris [s] (`'-'` kalau kosong), atau
  /// `null` kalau barisnya aktif / lembar tanpa titik sesi. SATU aturan untuk
  /// semua tampilan — tabel, kartu, kotak set point — sama dengan
  /// [titikBisaDiisi].
  String? alasanNonaktifUntuk(TitikState? s) {
    // Set dari SERVER tetap mengunci baris walau HP belum bisa memetakan
    // tabelnya (pengatur titik tidak tampil): titik nonaktifnya tetap beku.
    if (s == null || (!titikSesiAktif && !titikSesi.dariServer)) return null;
    final n = _nominalTitikState(s);
    if (n == null) return null;
    final t = titikSesi.titikDenganNominal(n);
    if (t == null || t.aktif) return null;
    final alasan = t.alasan?.trim() ?? '';
    return alasan.isEmpty ? '-' : alasan;
  }

  /// Isian yang TERSIMPAN di server per baris, ditangkap sesudah sesi dimuat
  /// ([tandaiIsianTersimpan]). Kunci `nominal|urutan` — beberapa baris bisa
  /// bernominal sama (UP & DOWN Tekanan), dan objek [TitikState] dibangun
  /// ulang tiap tabel berubah, jadi identitasnya tidak bisa dipakai.
  final Map<String, Map<String, String>> _isianTersimpan = {};

  /// Baris per nominal, urut map [titik] — pasangan kunci [_isianTersimpan].
  Map<String, TitikState> _barisPerNominal() {
    final hitung = <double, int>{};
    final hasil = <String, TitikState>{};
    for (final t in titik.values) {
      final n = _nominalTitikState(t);
      if (n == null) continue;
      final ke = hitung[n] = (hitung[n] ?? -1) + 1;
      hasil['$n|$ke'] = t;
    }
    return hasil;
  }

  static Map<String, String> _tanpaSetpoint(Map<String, String> isi) => {
    for (final e in isi.entries)
      if (e.key != TitikState.kunciSetpoint) e.key: e.value,
  };

  /// Tangkap isian sekarang sebagai "yang tersimpan di server". Dipanggil
  /// layar tepat sesudah sesi lama dimuat (sebelum salinan HP dipulihkan).
  void tandaiIsianTersimpan() {
    _isianTersimpan
      ..clear()
      ..addAll({
        for (final e in _barisPerNominal().entries)
          e.key: _tanpaSetpoint(e.value.salinKotak()),
      });
  }

  static bool _samaIsi(Map<String, String> a, Map<String, String> b) =>
      a.length == b.length &&
      a.entries.every((e) => b[e.key]?.trim() == e.value.trim());

  /// Titik yang di set SEKARANG nonaktif tapi barisnya memuat angka yang
  /// BELUM tersimpan (beda dari isian server). Terjadi sesudah 409: perangkat
  /// lain menonaktifkan titik yang sedang diisi di sini. Barisnya terkunci,
  /// jadi teknisi wajib memilih — aktifkan lagi, atau buang angka itu — dan
  /// tidak ada yang dibuang diam-diam.
  List<TitikSesi> titikNonaktifBerisiBelumTersimpan() {
    final baris = _barisPerNominal();
    final hasil = <TitikSesi>[];
    for (final t in titikSesi.titik) {
      if (t.aktif) continue;
      final beda = baris.entries.any((e) {
        final n = _nominalTitikState(e.value);
        if (n == null || !nominalCocok(n, t.nominal)) return false;
        return !_samaIsi(
          _tanpaSetpoint(e.value.salinKotak()),
          _isianTersimpan[e.key] ?? const {},
        );
      });
      if (beda) hasil.add(t);
    }
    return hasil;
  }

  /// Kembalikan baris titik [nominal] ke isian yang tersimpan di server —
  /// angka yang belum tersimpan di baris itu DIBUANG atas pilihan teknisi.
  void pulihkanIsianTersimpan(double nominal) {
    for (final e in _barisPerNominal().entries) {
      final n = _nominalTitikState(e.value);
      if (n == null || !nominalCocok(n, nominal)) continue;
      final simpan = _isianTersimpan[e.key] ?? const <String, String>{};
      e.value.tempelKotak({
        for (final k in _tanpaSetpoint(e.value.salinKotak()).keys) k: '',
        ...simpan,
      });
    }
  }

  /// Baris [s] milik titik sesi NONAKTIF — semua kotaknya baca-saja.
  bool titikStateNonaktif(TitikState? s) => alasanNonaktifUntuk(s) != null;

  /// Pengulangan tersimpan terjauh milik TITIK UKUR (bukan baris balok ukur
  /// Micrometer / keping nominal Timbangan) — batas bawah jumlah kotak, sama
  /// dengan hitungan server (`TitikUkurSesi::pengulangan`).
  int pengulanganTersimpanTerjauh(Iterable<RawMeasurement> mentah) {
    var maks = 0;
    for (final m in mentah) {
      if (peranBukanPengulangan.contains(m.peranSensor)) continue;
      if (titikSesi.titikDenganNominal(m.titikUkur) == null) continue;
      if (m.pembacaanKe > maks) maks = m.pembacaanKe;
    }
    return maks;
  }

  /// Titik ini punya pembacaan — tersimpan di server ATAU sudah diketik di
  /// layar. Nominalnya tidak boleh diubah (nonaktifkan + tambah titik baru).
  bool titikSesiPunyaPembacaan(double nominal) {
    if (_nominalTersimpan.any((n) => nominalCocok(n, nominal))) return true;

    for (final t in titik.values) {
      final v = t.titikUkurEfektif;
      if (v == null || !nominalCocok(v, nominal)) continue;
      final adaIsi = t.salinKotak().keys.any(
        (k) => k != TitikState.kunciSetpoint,
      );
      if (adaIsi) return true;
    }

    return false;
  }

  /// Pasang batas & titik bawaan dari bentuk lembar yang sedang terpasang.
  void _pasangTitikSesiLembar() {
    titikSesi.pasangBatasLembar(bentuk.batasTitik, bentuk.titikSesiBawaan);
    _terapkanSetKeDaftar();
  }

  /// Tabel bermode [ModeBarisTitikSesi.daftar]: baris = SELURUH titik set
  /// (termasuk nonaktif — pembacaannya tetap kelihatan & terkirim), urut set.
  /// Tidak membangun ulang tabel; pemanggil yang memutuskan.
  bool _terapkanSetKeDaftar() {
    if (!titikSesiAktif) return false;
    var berubah = false;

    for (final t in titikSesi.batas!.tabel) {
      if (modeTitikSesi(t.kode) != ModeBarisTitikSesi.daftar) continue;
      final bagian = bagianTitikSesi(t.kode)!;
      final daftar = [for (final p in titikSesi.titikTabel(t.kode)) p.nominal];
      if (daftar.isEmpty) continue;

      final lama = _titikKustom[bagian.kode];
      final sama =
          lama != null &&
          lama.length == daftar.length &&
          [for (var i = 0; i < daftar.length; i++) lama[i] == daftar[i]]
              .every((x) => x);
      if (sama) continue;

      _titikKustom[bagian.kode] = daftar;
      berubah = true;
    }

    return berubah;
  }

  /// Bangun ulang tabel sesudah set berubah — isian yang sudah diketik
  /// DIPERTAHANKAN (kunci baris = nominal).
  ///
  /// Tabel BERPASANGAN (Timer: deret standar & UUT) dikunci ke POSISI baris
  /// (lihat [kunciBaris]); isiannya dipindah menurut NOMINAL lewat peta kunci,
  /// sama seperti [aturTitik] — tanpa itu menyisipkan titik di tengah
  /// menggeser bacaan ke set point tetangganya.
  void _segarkanBarisTitikSesi() {
    // Semua tabel berpasangan, bukan cuma yang `titikBisaDiubah`: kunci blok
    // lain ikut bergeser kalau offsetnya berubah (lihat [aturTitik]).
    final petaKunci = _petaKunciBerpasangan(_terapkanSetKeDaftar);
    if (petaKunci == null) return;

    _bangunTitik(pertahankanIsian: true, petaKunci: petaKunci);
  }

  /// Baris ber-set-point-ketik (Tekanan) milik tabel [kode], urut lembar.
  List<TitikState> _barisKetik(String kode) {
    final bagian = bagianTitikSesi(kode);
    if (bagian == null) return const [];
    for (final t in bagian.tabel) {
      if (!_tabelTitik(t)) continue;
      final baris = barisTabel(t);
      return [
        for (var i = 0; i < baris.length; i++) ?titikUntukBaris(baris, i, t),
      ];
    }
    return const [];
  }

  /// Samakan set dengan isi lembar sebelum dikirim: set point yang diketik
  /// (mode ketik) dan fase `sebelum` untuk titik yang punya pembacaan as-found.
  void _selaraskanTitikSesiDariLembar() {
    if (!titikSesiAktif) return;

    for (final t in titikSesi.batas!.tabel) {
      if (modeTitikSesi(t.kode) != ModeBarisTitikSesi.ketik) continue;
      titikSesi.selaraskanDariBaris(
        t.kode,
        [for (final b in _barisKetik(t.kode)) ?b.titikUkurEfektif],
        punyaPembacaan: titikSesiPunyaPembacaan,
      );
    }

    titikSesi.pastikanFaseSebelum([
      for (final t in titik.values)
        if (t.titikUkurEfektif != null &&
            t.salinKotak().keys.any(
              (k) => k.startsWith('sebelum_adjustment|pembacaan|'),
            ))
          t.titikUkurEfektif!,
    ]);
  }

  /// Badan `titik_sesi` untuk simpan/preview, atau `null` (lembar tanpa
  /// titik sesi — kuncinya tidak dikirim, set tersimpan tidak berubah).
  Map<String, dynamic>? _payloadTitikSesi() {
    if (!titikSesiAktif) return null;
    _selaraskanTitikSesiDariLembar();

    // Jumlah pengulangan = jumlah kolom yang digambar lembar ini. Cuma
    // dikirim kalau tabelnya memang boleh dipilih dan angkanya di dalam batas;
    // selain itu kuncinya tidak dikirim dan server memakai yang tersimpan.
    final pengulangan = <String, int?>{
      for (final t in titikSesi.batas!.tabel)
        if (t.pengulangan case final p?
            when !p.dipatok &&
                bentuk.jumlahPengulangan >= p.min &&
                bentuk.jumlahPengulangan <= p.maks)
          t.kode: bentuk.jumlahPengulangan,
    };

    return titikSesi.payload(pengulangan: pengulangan);
  }

  /// Pulihkan set dari sesi yang dibuka ulang (`meta.titik_sesi`).
  ///
  /// Dipanggil SEBELUM [terapkanPembacaan]: titik tambahan (mis. 75 s
  /// permintaan pelanggan) harus sudah punya baris, atau pembacaannya
  /// terhitung "tidak ketemu barisnya".
  void muatTitikSesi(MetaTitikSesi? meta) {
    if (meta == null) return;
    titikSesi.muatMeta(meta);
    _segarkanBarisTitikSesi();
  }

  /// Ganti set lokal dengan set terbaru server (409 `titik_sesi_konflik`,
  /// atau realtime). Pembacaan yang sudah diketik teknisi TIDAK dibuang —
  /// barisnya mengikuti nominal, dan baris titik yang tidak ada lagi di set
  /// server tetap ditahan di layar sampai teknisi memutuskan.
  ///
  /// `false` kalau [json] bukan set yang terbaca.
  bool terapkanSetServer(Object? json, {List<String>? diLuarCmc}) {
    final batas = titikSesi.batas;
    final tunggal = batas != null && batas.tabel.length == 1
        ? batas.tabel.first.kode
        : null;
    final set = SetTitikSesi.dariJson(json, tabelBawaan: tunggal);
    if (set == null) {
      // Server belum punya set sama sekali (revisi dasar 0). Titik lokal
      // dipertahankan; kiriman berikutnya berdasar revisi 0.
      if (json == null) titikSesi.revisi = 0;
      return false;
    }

    // Titik yang cuma ada di HP ini tapi SUDAH diisi pembacaannya tidak ikut
    // dibuang bersama set lama — angka lapangan tidak pernah hilang diam-diam.
    // Titiknya tetap tercatat sebagai perubahan lokal yang harus disimpan
    // ulang oleh teknisi (bukan kiriman ulang otomatis).
    final dipertahankan = [
      for (final t in titikSesi.titik)
        if (!set.titik.any((s) => s.id == t.id) &&
            !set.titik.any((s) => nominalCocok(s.nominal, t.nominal)) &&
            titikSesiPunyaPembacaan(t.nominal))
          t,
    ];

    titikSesi.gantiDariServer(set, diLuarCmc: diLuarCmc);
    titikSesi.pertahankanTitikLokal(dipertahankan);
    _segarkanBarisTitikSesi();
    return true;
  }

  /// Sesudah simpan sukses: revisi & set terbaru dari respons jadi dasar
  /// kiriman berikutnya.
  void terapkanHasilSimpanTitikSesi(MetaTitikSesi? meta) {
    final set = meta?.set;
    if (meta == null || set == null) return;
    titikSesi.gantiDariServer(set, diLuarCmc: meta.diLuarCmc);
    _segarkanBarisTitikSesi();
  }

  /// Tambah titik dari pengatur titik. Mode ketik: nominalnya ikut ditulis
  /// ke baris set point kosong pertama.
  GalatTitikSesi? tambahTitikSesi({
    required String tabel,
    required double nominal,
    AsalTitik asal = AsalTitik.teknisi,
    String? alasan,
    bool denganSebelum = false,
  }) {
    final mode = modeTitikSesi(tabel);
    if (mode == ModeBarisTitikSesi.tetap) return GalatTitikSesi.tidakBolehTambah;
    // Set point yang sudah diketik di baris masuk set dulu — tanpa ini nominal
    // kembar dengan baris yang sudah ada lolos pemeriksaan.
    if (mode == ModeBarisTitikSesi.ketik) titikSesiTabel(tabel);

    TitikState? barisKosong;
    if (mode == ModeBarisTitikSesi.ketik) {
      for (final b in _barisKetik(tabel)) {
        if (b.titikUkurEfektif == null && b.salinKotak().isEmpty) {
          barisKosong = b;
          break;
        }
      }
      if (barisKosong == null) return GalatTitikSesi.barisPenuh;
    }

    final galat = titikSesi.tambah(
      tabel: tabel,
      nominal: nominal,
      asal: asal,
      alasan: alasan,
      denganSebelum: denganSebelum,
    );
    if (galat != null) return galat;

    barisKosong?.titikCtl.text = formatAngka(nominal);
    _segarkanBarisTitikSesi();
    return null;
  }

  /// Ubah nominal titik yang belum punya pembacaan.
  GalatTitikSesi? ubahNominalTitikSesi(String id, double nominal) {
    final awal = titikSesi.titikDenganId(id);
    if (awal == null) return GalatTitikSesi.titikTidakAda;
    if (modeTitikSesi(awal.tabel) == ModeBarisTitikSesi.ketik) {
      titikSesiTabel(awal.tabel);
    }
    final lama = titikSesi.titikDenganId(id);
    if (lama == null) return GalatTitikSesi.titikTidakAda;

    final galat = titikSesi.ubahNominal(
      id,
      nominal,
      punyaPembacaan: titikSesiPunyaPembacaan(lama.nominal),
    );
    if (galat != null) return galat;

    if (modeTitikSesi(lama.tabel) == ModeBarisTitikSesi.ketik) {
      for (final b in _barisKetik(lama.tabel)) {
        final v = b.titikUkurEfektif;
        if (v != null && nominalCocok(v, lama.nominal)) {
          b.titikCtl.text = formatAngka(nominal);
          break;
        }
      }
    }

    _segarkanBarisTitikSesi();
    return null;
  }

  /// Nonaktifkan dengan alasan. Pembacaan titik itu TIDAK dikosongkan —
  /// barisnya dikunci dan tetap dikirim apa adanya.
  GalatTitikSesi? nonaktifkanTitikSesi(String id, String alasan) =>
      titikSesi.nonaktifkan(id, alasan);

  GalatTitikSesi? aktifkanTitikSesi(String id) => titikSesi.aktifkan(id);

  GalatTitikSesi? aturJustifikasiCmc(String id, String? teks) =>
      titikSesi.aturJustifikasiCmc(id, teks);

  /// Titik tabel [kode] untuk pengatur titik. Mode ketik diselaraskan dulu
  /// dengan set point yang sudah diketik di baris — yang dilihat teknisi di
  /// panel harus sama dengan yang nanti dikirim.
  List<TitikSesi> titikSesiTabel(String kode) {
    if (modeTitikSesi(kode) == ModeBarisTitikSesi.ketik) {
      titikSesi.selaraskanDariBaris(
        kode,
        [for (final b in _barisKetik(kode)) ?b.titikUkurEfektif],
        punyaPembacaan: titikSesiPunyaPembacaan,
      );
    }
    return titikSesi.titikTabel(kode);
  }

  /// [petaKunci]: kunci lama → kunci baru untuk isian yang barisnya pindah
  /// posisi (`null` = titiknya dihapus, isiannya dibuang). Kunci yang tidak
  /// disebut tetap di kunci yang sama.
  int _bangunTitik({bool pertahankanIsian = false, Map<double, double?> petaKunci = const {}}) {
    // Gerbang "wajib dicek" mengikuti ISI sel: isi yang pindah kunci membawa
    // catatannya, isi yang dibuang membuang catatannya. Tanpa ini sel yang
    // bergeser tampak "sudah dicek" tanpa aksi (isi awalnya tertinggal di
    // kunci lama) dan tanda sel kamera lenyap dari gerbang.
    if (pertahankanIsian) {
      _petakanUlangGerbang(petaKunci);
    } else if (selKamera.isNotEmpty) {
      selKamera.clear();
      cekTabel.kosongkan();
    }

    // Isian sel disalin DULU, sebelum yang lama dibuang. Yang disalin cuma
    // angkanya — `TitikState`-nya sendiri dibikin ulang dari bentuk yang baru,
    // karena satuan/desimal/eksklusif-nya bisa berubah dan objek lama bakal
    // bawa metadata basi.
    final lama = <double, Map<String, String>>{};
    if (pertahankanIsian) {
      for (final e in titik.entries) {
        final salinan = e.value.salinKotak();
        if (salinan.isEmpty) continue;

        if (!petaKunci.containsKey(e.key)) {
          lama[e.key] = salinan;
        } else if (petaKunci[e.key] case final tujuan?) {
          lama[tujuan] = salinan;
        }
      }
    }

    for (final t in titik.values) {
      t.dispose();
    }
    titik.clear();
    _teksKameraSel.clear();

    for (final bagian in bentuk.bagian) {
      for (final t in bagian.tabel) {
        final baris = barisTabel(t);

        for (var i = 0; i < baris.length; i++) {
          final b = baris[i];

          titik.putIfAbsent(
            kunciBaris(baris, i, t),
            () => TitikState(
              titikUkur: b.titikUkur,
              // Baris yang set point-nya kosong di kertas dapat kotaknya
              // sendiri — lihat `TitikState.titikDitentukan`.
              titikDitentukan: b.titikDitentukan,
              petunjukNominal: b.petunjukNominal,
              tipe: b.tipe,
              label: b.label,
              jumlahPengulangan: t.pengulangan.length,
              // Lembar bersatuan CAMPUR ngambil dari barisnya; sisanya pakai
              // satuan yang lagi KEPILIH — bukan satuan lembar.
              //
              // Bedanya penting: Refractometer nggak campur, tapi satuannya
              // bisa dipindah teknisi (n20D ↔ °Brix). Kalau di sini dipatok ke
              // `bentuk.satuan`, pilihan °Brix-nya kebuang tiap tabel dibangun
              // ulang dan `measurements[].satuan` kekirim n20D.
              satuan: bentuk.satuanCampuran ? (b.satuan ?? satuan) : satuan,
              desimal: b.desimal,
              eksklusifDengan: b.eksklusifDengan,
              // Standar pasangan titik ini udah kepilih dari formulirnya —
              // teknisi tinggal nyentang, nggak milih ulang dari katalog.
              standardIdTercetak: b.standardId,
              standardNama: b.standardNama,
              // Besaran baris ini — pembeda blok suhu & blok kelembapan di
              // lembar Thermohygrometer. Null buat lembar lain.
              parameter: t.parameter,
              onKetik: () => onIsianDiketik?.call(),
            ),
          );
        }
      }
    }

    var kebuang = 0;

    for (final e in lama.entries) {
      final tujuan = titik[e.key];

      if (tujuan == null) {
        kebuang++;
        continue;
      }

      tujuan.tempelKotak(e.value);
    }

    _pangkasGerbangTanpaState();

    // Penanda sel dibangun dari KUNCI baris, dan kuncinya baru saja dibikin
    // ulang. Tanpa disusun ulang di sini, penanda merah dari admin nyangkut di
    // kunci lembar yang sudah nggak ada — persis di kasus yang paling butuh:
    // lembar generik Conductivity nyusut begitu alatnya kepilih, dan `titik_ke`
    // maupun kuncinya geser. Yang keliatan teknisi: lembar revisi tanpa satu
    // pun kotak merah, padahal admin sudah nandain.
    _susunSelRevisi();

    return kebuang;
  }

  /// Buang catatan gerbang untuk baris yang TIDAK punya [TitikState] lagi
  /// (titiknya dihapus). Tanpa ini kuncinya menunggu, dan begitu titik yang
  /// sama ditambah lagi, ketikan tangan di selnya tampil "sudah dicek" (isi
  /// awal tebakan lama masih tersimpan) atau, kalau kebetulan sama, menahan
  /// Kirim — sel ketikan tangan dilabeli hasil kamera.
  void _pangkasGerbangTanpaState() {
    bool yatim(String kunci) {
      final pisah = kunci.indexOf('|');
      final peta = pisah <= 0 ? null : double.tryParse(kunci.substring(0, pisah));

      return peta == null || !titik.containsKey(peta);
    }

    selKamera.removeWhere(yatim);
    cekTabel.buangJika(yatim);
  }

  /// Petakan ulang kunci peta di [selKamera] dan [cekTabel] — aturan yang
  /// SAMA dengan penyalinan isian di [_bangunTitik]: kunci yang tidak disebut
  /// tetap, `null` dibuang.
  void _petakanUlangGerbang(Map<double, double?> petaKunci) {
    if (petaKunci.isEmpty) return;

    String? peta(String kunci) {
      final pisah = kunci.indexOf('|');
      if (pisah <= 0) return kunci;

      final lama = double.tryParse(kunci.substring(0, pisah));
      if (lama == null || !petaKunci.containsKey(lama)) return kunci;

      final baru = petaKunci[lama];

      return baru == null ? null : '$baru${kunci.substring(pisah)}';
    }

    final baru = <String>{for (final k in selKamera) ?peta(k)};
    selKamera
      ..clear()
      ..addAll(baru);
    cekTabel.petakanUlang(peta);
  }

  /// Ganti bentuk lembar TANPA ngebuang isian yang udah diketik.
  ///
  /// Dipanggil waktu teknisi milih alat: backend ngirim bentuk yang disusutin
  /// ke alat itu. Conductivity generik punya baris `1412 µS/cm` DAN
  /// `1,412 mS/cm`; begitu alatnya kebaca, cuma satu yang tersisa — yang
  /// satuannya cocok sama resolusi alat pelanggan.
  ///
  /// Balikin JUMLAH TITIK yang isinya kebuang karena barisnya udah nggak ada.
  /// Angka itu wajib ditampilin ke teknisi: isian kalibrasi yang ilang
  /// diam-diam lebih bahaya daripada formulir yang bentuknya salah.
  ///
  /// Kotak teksnya ikut diselaraskan ([_selaraskanKotakTeks]): kolom yang cuma
  /// ada di bentuk baru dapat controller-nya di sini, bukan dibiarin yatim.
  ///
  /// Yang TIDAK ikut dipertahankan: pilihan standar per titik. Itu diturunkan
  /// ulang dari bentuk yang baru dan kelihatan di daftar centang, jadi
  /// perubahannya nggak diam-diam.
  int gantiBentuk(LembarKerja baru) {
    bentuk = baru;
    _selaraskanKotakTeks();
    _selaraskanGrid();
    _pasangTitikSesiLembar();

    return _bangunTitik(pertahankanIsian: true);
  }

  /// Isian GRID sensor, cuma ada di lembar yang backend-nya mengirim
  /// `grid_sensor` (Enclosure). Null buat sepuluh alat lain.
  GridSensorState? grid;

  /// Samain [grid] sama bentuk yang lagi kepasang.
  ///
  /// Dipanggil dari [gantiBentuk] juga, bukan cuma konstruktor: bentuk awal
  /// datang sebelum teknisi milih alat, jadi lembar Enclosure baru kelihatan
  /// ber-grid di panggilan KEDUA. Kalau cuma di konstruktor, gridnya nggak
  /// pernah lahir dan layarnya kosong.
  ///
  /// Isian yang sudah diketik DIPERTAHANKAN selama bentuknya masih ber-grid —
  /// sama alasannya dengan [_bangunTitik] yang `pertahankanIsian`: teknisi
  /// bisa mengganti alat sesudah mulai mengisi, dan angka lapangan nggak boleh
  /// hilang diam-diam.
  void _selaraskanGrid() {
    final bentukGrid = bentuk.gridSensor;

    if (bentukGrid == null) {
      grid?.dispose();
      grid = null;
      return;
    }

    if (grid == null) {
      grid = GridSensorState(bentuk: bentukGrid);
      return;
    }

    // Bentuk grid berubah (jumlah kolom pengulangan beda) — isian lama nggak
    // bisa dipetakan dengan jujur ke kolom baru, jadi dibangun ulang.
    if (grid!.bentuk.pengulangan.length != bentukGrid.pengulangan.length) {
      grid!.dispose();
      grid = GridSensorState(bentuk: bentukGrid);
    }
  }

  /// Titik ukur yang bakal kebentuk kalau satuannya [calon] — dipakai layar
  /// buat tau apakah ganti satuan bakal ngubah tabelnya sama sekali.
  Set<double> _titikUntuk(String calon) => {
    for (final bagian in bentuk.bagian)
      for (final t in bagian.tabel)
        // Kuncinya wajib dihitung sama kayak [_bangunTitik]; kalau di sini
        // pakai `titikUkur` mentah, perbandingan set-nya bilang tabelnya
        // berubah padahal nggak.
        for (var i = 0; i < barisTabel(t, calon).length; i++)
          kunciBaris(barisTabel(t, calon), i, t),
  };

  /// Ganti satuan ke [calon] bakal **ngosongin** tabel yang udah diisi?
  ///
  /// `true` cuma kalau dua-duanya kejadian: titik standarnya beda, DAN udah ada
  /// pembacaan yang diketik. Layar wajib nanya dulu sebelum manggil setter
  /// [satuan] — angka yang diketik di lapangan nggak boleh ilang diam-diam,
  /// walau angka n20D emang nggak ada artinya sebagai °Brix.
  bool gantiSatuanMenghapusIsian(String calon) =>
      !setEquals(_titikUntuk(calon), titik.keys.toSet()) &&
      titik.values.any((t) => t.adaIsian);

  /// **Nggak final.** Bentuk lembar bisa diganti di tengah jalan lewat
  /// [gantiBentuk] — begitu teknisi milih alat, backend ngirim bentuk yang
  /// disusutin ke alat itu (Conductivity: 4 baris → 3). State-nya sengaja
  /// DIPERTAHANKAN, bukan dibikin ulang, supaya isian teknisi nggak ilang.
  LembarKerja bentuk;

  /// Kode lembar kerja yang lagi dibuka (`tits`, `inkubator`, `ph_meter`, ...).
  ///
  /// Dibawa di state, bukan diturunkan lewat parameter widget, karena yang
  /// membutuhkannya (`_PilihAlat`) duduk di dalam `_Field` — dan `_Field`
  /// dibangun dari belasan tempat. Menambah satu parameter di sana berarti
  /// menyentuh semuanya, dan satu yang kelupaan bikin picker-nya diam-diam
  /// balik nggak tersaring.
  final String? profil;
  final String clientRequestId;

  /// Dipasang layar buat tau ada ANGKA yang baru diketik di tabel hasil.
  ///
  /// Dibaca lewat listener controller, bukan `onChanged` di tiap sel: yang
  /// dengerin (penjadwal pratinjau) nggak butuh rebuild, dan rebuild tiap
  /// ketukan tombol bikin tabel 87 kotak tersendat di HP.
  ///
  /// Dipegang di sini, bukan di tiap [TitikState], supaya tetap kepasang waktu
  /// tabelnya dibangun ulang ([gantiBentuk] / ganti satuan) — `TitikState`-nya
  /// dibikin baru di situ.
  VoidCallback? onIsianDiketik;

  EquipmentLookup? alat;
  LokasiKalibrasi lokasi = LokasiKalibrasi.lab;
  int? roomId;
  int? standardId;

  /// Satuan yang lagi ditampilin alatnya — dipilih teknisi lewat kolom
  /// `equipment.satuan` ("7. Satuan Refracto"), dan ikut ke tiap
  /// `measurements[].satuan`.
  ///
  /// Cuma Refractometer yang punya kolomnya: satu alat fisik bisa nampilin
  /// **n20D** (indeks bias) atau **°Brix** (kadar sukrosa), dan pilihannya
  /// ngubah semua angka hilirnya — koefisien suhu 0,00045/°C vs 0,07/°C, titik
  /// larutan standar, sampai CMC-nya. Makanya ditanya di depan, bukan ditebak
  /// dari angka yang masuk.
  ///
  /// Bawaannya `bentuk.satuan` dari backend, bukan `alat?.satuan`: yang kedua
  /// bakal ngubah perilaku tiga alat lama yang selama ini selalu ikut bentuk.
  /// Master alat cuma dipakai buat **milihin nilai awal** waktu alatnya
  /// dipilih, dan itu pun lewat [isiDariAlat] yang cuma ngisi yang masih
  /// kosong.
  String get satuan => _satuanPilihan ?? bentuk.satuan;

  set satuan(String nilai) {
    final titikBaru = _titikUntuk(nilai);
    _satuanPilihan = nilai;

    // Titik standarnya beda → tabelnya dibangun ulang. Refractometer di skala
    // °Brix diadu ke larutan 2,5 & 40, bukan 1,33659 & 1,39986 — larutan
    // fisiknya sama, angkanya beda. Pembacaan lama ikut kebuang, dan itu bukan
    // kehilangan data: angka n20D nggak punya arti sebagai °Brix. Layar wajib
    // konfirmasi dulu lewat [gantiSatuanMenghapusIsian].
    if (!setEquals(titikBaru, titik.keys.toSet())) {
      _bangunTitik();
      return;
    }

    // Titiknya sama (alat satu satuan, atau satuan yang nggak ngubah tabel) —
    // isian dipertahankan, cuma label satuannya yang ikut.
    //
    // Dibarengin sekarang juga, bukan pas nyusun payload: ringkasan sebelum
    // kirim baca `TitikState.satuan` langsung, jadi kalau cuma ditimpa waktu
    // submit, teknisi ganti ke °Brix tapi layar konfirmasinya tetap nulis n20D
    // — dan yang dia setujui bukan yang dikirim.
    // Lembar bersatuan CAMPUR nggak ikut: satuannya nempel per baris dari
    // backend, dan nimpa borongan di sini bikin 111 mS/cm kelabel µS/cm.
    if (bentuk.satuanCampuran) return;

    for (final t in titik.values) {
      t.satuan = nilai;
    }
  }

  String? _satuanPilihan;

  /// Baris [titikUkur] lagi TERKUNCI karena pasangannya udah mulai diisi?
  ///
  /// Titik tengah Conductivity dikirim dalam dua bentuk buat botol yang sama
  /// (`1412 µS/cm` & `1,412 mS/cm`). Begitu salah satu diisi, pasangannya
  /// dikunci — bukan disembunyikan, supaya teknisi lihat bahwa itu alternatif
  /// satuan, bukan titik yang hilang.
  ///
  /// Balik kebuka sendiri kalau isian baris aktifnya dikosongin lagi.
  bool titikTerkunci(double titikUkur) {
    final pasangan = titik[titikUkur]?.eksklusifDengan;
    if (pasangan == null) return false;

    // Sengaja `adaPembacaan`, BUKAN `adaIsian`: yang ngunci baris pasangan itu
    // ANGKA yang diketik teknisi, bukan standar tercetak yang emang udah keisi
    // dari lembar kerjanya.
    return titik[pasangan]?.adaPembacaan ?? false;
  }

  /// Baris ini boleh diketik?
  ///
  /// Dua syarat, dan dua-duanya dari lab:
  ///
  ///  1. **Standarnya dicentang.** Centang = "botol ini yang saya pakai". Baris
  ///     yang nggak dicentang tetap KELIHATAN — teknisi perlu tau titik itu ada
  ///     di lembar kerjanya — tapi kotaknya mati.
  ///  2. Pasangan satuannya belum diisi ([titikTerkunci]).
  ///
  /// Baris tanpa pasangan & tanpa standar tercetak (alat yang standarnya nggak
  /// dipilih per titik) tetap kebuka: `standardId` null di situ artinya "lembar
  /// ini emang nggak nanya", bukan "belum dicentang".
  bool titikBisaDiisi(double titikUkur) {
    final state = titik[titikUkur];
    if (state == null) return false;

    if (titikTerkunci(titikUkur)) return false;

    // Titik sesi NONAKTIF: pembacaannya dibekukan server — dikirim balik apa
    // adanya, tidak boleh diubah. Aktifkan titiknya dulu kalau mau mengoreksi.
    if (titikStateNonaktif(state)) return false;

    // Cuma dipakai kalau lembarnya emang nyodorin pilihan standar per titik.
    if (state.standardIdTercetak != null && state.standardId == null) {
      return false;
    }

    return true;
  }

  /// Baris yang pembacaannya keisi tapi suhunya kosong — penahan sebelum kirim.
  ///
  /// Kosong = boleh kirim. Lihat [TitikState.adaPembacaanTanpaSuhu] soal kenapa
  /// ini bukan formalitas.
  List<TitikState> get titikSuhuBelumLengkap => bentuk.suhuWajib
      ? titik.values
            .where(
              (t) => !titikTerkunci(t.titikUkur) && t.adaPembacaanTanpaSuhu,
            )
            .toList()
      : const [];

  /// Baris yang pembacaannya meleset satu orde dari nominalnya — penahan
  /// sebelum kirim, sejajar sama penjaga suhu & penjaga isian yatim.
  ///
  /// Lihat [TitikState.adaPembacaanJauhDariTitik] soal kenapa ini ditahan di HP
  /// dan bukan dibiarin jadi peringatan di admin.
  ///
  /// ## Tabel deret-bernama dikecualikan
  ///
  /// Penjaga ini mengandaikan isi kotak dan nominal baris SATU satuan. Di
  /// tabel `simpan_ke: measurements[].<deret>` itu tidak berlaku: Hydrometer
  /// menimbang MASSA (21 g) di baris bernominal densitas (0,61 g/ml), dan
  /// Volumetric Glassware menimbang berat wadah (g, sering 0 karena ditara) di
  /// baris bernominal volume (mL). Dialognya muncul di SETIAP sesi yang benar
  /// — dan peringatan yang selalu muncul melatih teknisi menekan lanjut tanpa
  /// membaca, persis kebiasaan yang mau dicegah.
  List<TitikState> get titikPembacaanJauh {
    final deretBernama = _titikTabelDeretBernama;

    return titik.values
        .where((t) => !deretBernama.contains(t))
        .where((t) => !titikTerkunci(t.titikUkur) && t.adaPembacaanJauhDariTitik)
        .toList();
  }

  /// Semua [TitikState] milik tabel deret-bernama ([tabelDeretBernama]).
  Set<TitikState> get _titikTabelDeretBernama {
    final hasil = <TitikState>{};

    for (final t in tabelDeretBernama) {
      final baris = barisTabel(t);
      for (var i = 0; i < baris.length; i++) {
        final ts = titikUntukBaris(baris, i, t);
        if (ts != null) hasil.add(ts);
      }
    }

    return hasil;
  }

  /// Baris yang satu Repeat-nya jauh menyimpang dari Repeat lain SEBARIS.
  ///
  /// Penjaga terpisah dari [titikPembacaanJauh] karena yang ditangkap beda:
  /// yang itu koma kegeser, yang ini digit ketuker. Lihat
  /// [TitikState.adaRepeatMenyimpang] — satu digit yang ketuker pernah bikin
  /// U95 sertifikat 212x CMC lab.
  List<TitikState> get titikRepeatMenyimpang => titik.values
      .where((t) => !titikTerkunci(t.titikUkur) && t.adaRepeatMenyimpang)
      .toList();

  /// Baris yang ANGKANYA keisi tapi standar acuannya belum dicentang.
  ///
  /// Keadaan ini mustahil secara maksud, tapi gampang kejadian: teknisi ngisi
  /// angka lalu lepas centangnya (atau sebaliknya). Hasilnya isian YATIM —
  /// kesimpen tapi nggak bisa dihitung, karena nilai acuan titik itu nggak
  /// ketauan dari botol mana.
  ///
  /// Dulu ini lolos sampai admin, dan baru ketahuan di sana sebagai
  /// `titik_tidak_terhitung` + `titik_kosong` yang MEMBLOKIR penerbitan —
  /// jauh dari lapangan, jauh dari orang yang bisa mbenerin. Sekarang ditahan
  /// di HP, sejajar sama penjaga suhu.
  ///
  /// Titik yang emang nggak dipakai alat pelanggan TIDAK kena: dia nggak
  /// dicentang DAN barisnya kosong, jadi nggak masuk daftar ini.
  List<TitikState> get titikTerisiTanpaStandar => titik.values
      .where(
        (t) =>
            t.adaPembacaan &&
            t.standardIdTercetak != null &&
            t.standardId == null,
      )
      .toList();

  /// Kunci sel tabel yang isinya jadi `measurements[].pembacaan`.
  ///
  /// ## Kenapa nggak boleh dipaku ke `sesudah_adjustment`
  ///
  /// Kunci sel tiap tabel itu [TabelHasil.kunciTabel], dan isinya `tahap` yang
  /// dikirim backend. Sembilan belas lembar mengirim `sesudah_adjustment`,
  /// jadi kunci mati di [TitikState.toSubmission] kebetulan benar selama
  /// bertahun-tahun. Lembar TIDS mengirim `pembacaan_uut`.
  ///
  /// Waktu dua sisi itu nggak ketemu, yang terjadi BUKAN error: kotaknya
  /// kesimpen di `pembacaan_uut|pembacaan|i`, payloadnya dirakit dari
  /// `sesudah_adjustment|pembacaan|i` yang memang nggak pernah ada, dan
  /// `measurements` terkirim berisi set point yang benar dengan `pembacaan`
  /// null semua. Kelas kegagalan yang sama dengan seluruh berkas ini: layar
  /// penuh, tombol jalan, datanya hilang di perjalanan.
  ///
  /// Yang ditanya BACKEND, bukan daftar nama alat di sini: `simpan_ke`
  /// menyatakan tujuannya eksplisit, jadi lembar ke-21 yang tahapnya beda lagi
  /// ikut benar tanpa berkas ini disentuh.
  ///
  /// Bawaannya `sesudah_adjustment` — lembar yang nggak mengirim `simpan_ke`
  /// sama sekali (semua yang sudah ada) nggak berubah perilakunya sedikit pun.
  String get kunciTabelPembacaan {
    for (final b in bentuk.bagian) {
      for (final t in b.tabel) {
        if (t.berpasangan || t.tanpaTempatSimpan) continue;
        if (t.simpanKe == 'measurements[].pembacaan') return t.kunciTabel;
      }
    }

    return 'sesudah_adjustment';
  }

  /// Kotak tambahan per baris (`tabel.kolom_baris`) yang isinya ikut ke
  /// `measurements[]` — di luar `no_probe`, yang punya jalur gambarnya sendiri.
  ///
  /// Cuma lembar Timbangan yang punya sejauh ini: kotak `nominal`, berisi
  /// susunan keping yang ditumpuk di titik itu (`20+20+10`). Server yang
  /// menjumlahkannya jadi `titik_ukur`, jadi kotak ini bukan pelengkap —
  /// tanpa dia titiknya bernilai nol dan seluruh koreksinya nggak berarti.
  ///
  /// Diambil dari tabel PEMBACAAN saja: kotak baris di tabel yang isinya
  /// mendarat di `spesifikasi_alat` nggak punya `measurements[]` buat
  /// ditumpangi.
  List<FieldLembarKerja> get kotakBarisPembacaan {
    for (final b in bentuk.bagian) {
      for (final t in b.tabel) {
        if (t.berpasangan || t.tanpaTempatSimpan) continue;
        if (t.simpanKe != null && t.simpanKe!.startsWith('spesifikasi_alat.')) {
          continue;
        }
        if (t.kolomBaris.isEmpty) continue;

        return [
          for (final f in t.kolomBaris)
            if (f.kode != 'no_probe') f,
        ];
      }
    }

    return const [];
  }

  /// Kunci baris yang isinya mendarat di `spesifikasi_alat`, BUKAN di
  /// `measurements[]`.
  ///
  /// `titik` itu satu peta datar buat seluruh lembar — semua tabel menaruh
  /// barisnya di situ, dibedakan kuncinya. Bagus buat sembilan belas lembar
  /// yang semua tabelnya memang tabel titik; salah buat lembar Timbangan,
  /// yang tabel Repeatability-nya berisi KAPASITAS (Middle & Maximum), bukan
  /// titik yang dikoreksi.
  ///
  /// Dibiarkan lolos, sertifikatnya terbit dengan dua baris titik tambahan
  /// yang nggak pernah diminta siapa pun — 50 kg & 100 kg yang isinya sepuluh
  /// pengulangan, bukan satu pembacaan. Nggak ada error di jalur itu: dua
  /// baris itu punya set point yang sah dan angka yang sah.
  ///
  /// Kunci yang JUGA dipakai tabel pembacaan biasa nggak ikut dibuang —
  /// membuang baris yang dipakai bersama berarti kehilangan titik beneran.
  /// Sejauh ini nggak pernah terjadi (`offset_kunci` yang menjaganya), tapi
  /// murah dijaga di sini juga.
  Set<double> get kunciTitikSpesifikasi {
    const awalan = 'spesifikasi_alat.';
    final milikSpek = <double>{};
    final milikTitik = <double>{};

    for (final bagian in bentuk.bagian) {
      for (final tabel in bagian.tabel) {
        final baris = barisTabel(tabel);
        final tujuan = tabel.simpanKe;
        final keSpek = tujuan != null && tujuan.startsWith(awalan);

        for (var i = 0; i < baris.length; i++) {
          (keSpek ? milikSpek : milikTitik).add(kunciBaris(baris, i, tabel));
        }
      }
    }

    return milikSpek.difference(milikTitik);
  }

  /// Tabel yang isinya mendarat di `measurements[]` lewat kunci BERNAMA —
  /// `simpan_ke: 'measurements[].<kunci>'`.
  ///
  /// ## Kenapa jalur ini ada
  ///
  /// Dua puluh enam lembar punya SATU tabel pembacaan: isinya jadi
  /// `measurements[].pembacaan`, dan tabel lain (kalau ada) mendarat di
  /// `spesifikasi_alat`. Lembar **Flowmeter** yang pertama memecahkannya —
  /// satu titiknya punya LIMA deret sejajar yang semuanya per-titik: pembacaan
  /// UUT, pembacaan totalizer standar, suhu air awal & akhir, dan densitas
  /// fluida.
  ///
  /// Sampai jalur ini ada, kelima tabel itu nggak menyebut tujuannya, jadi
  /// `kunciTabelPembacaan` jatuh ke bawaan dan [TitikState.toSubmission]
  /// mencari kolom bernama `pembacaan` yang di tabel UUT Flowrate memang nggak
  /// ada (kolomnya `durasi_1..3`). Hasilnya: tiap baris `kosongSemua`,
  /// seluruhnya dibuang, dan payloadnya terkirim dengan `measurements` KOSONG
  /// — di lembar yang penuh di layar dan tombol kirimnya jalan mulus.
  ///
  /// Kelas kegagalan yang sama persis dengan TIDS, Timbangan, dan Micrometer.
  /// Kejadian KEEMPAT.
  ///
  /// ## Bentuk deretnya diturunkan dari TABELNYA, bukan dari nama alat
  ///
  /// Tabel berkolom SATU keluar datar (`[a, b, c]`); tabel berkolom banyak
  /// keluar BERSARANG per ulangan (`[[d1,d2,d3], …]`). Itu yang dibutuhkan
  /// varian Flowrate, yang tiap ulangannya berisi tiga durasi — dan simpangan
  /// bakunya dihitung atas ketiga durasi ulangan ITU. Diratakan, komponen
  /// budgetnya berubah jadi sebaran antar-ulangan dan keluar jauh lebih besar
  /// tanpa satu pun error.
  ///
  /// Kosong buat dua puluh enam lembar lain — dan waktu kosong, seluruh jalur
  /// lama di [toSubmission] jalan persis seperti sebelumnya.
  List<TabelHasil> get tabelDeretBernama {
    const awalan = 'measurements[].';

    return [
      for (final bagian in bentuk.bagian)
        for (final t in bagian.tabel)
          if (!t.berpasangan && !t.tanpaTempatSimpan)
            if (t.simpanKe != null &&
                t.simpanKe!.startsWith(awalan) &&
                t.simpanKe! != '${awalan}pembacaan')
              t,
    ];
  }

  /// Susun `measurements[]` dari tabel ber-kunci-bernama, digabung per NOMOR
  /// BARIS.
  ///
  /// Kelima tabel Flowmeter kunci barisnya sengaja dipisah `offset_kunci`
  /// (0/1000/2000/3000/4000) supaya kotaknya nggak bertabrakan di layar — jadi
  /// "Titik 1" hidup sebagai LIMA [TitikState] yang berbeda. Yang menyatukannya
  /// kembali POSISI barisnya, bukan kuncinya.
  ///
  /// Deret yang seluruhnya kosong nggak ikut jadi kunci: server membedakan
  /// "belum diisi" dari "diisi nol", dan deret berisi null semua bikin dua hal
  /// itu kelihatan sama.
  List<TitikLembarKerja> _measurementsDeretBernama(List<TabelHasil> tabel) {
    const awalan = 'measurements[].';

    var jumlahBaris = 0;
    for (final t in tabel) {
      final n = barisTabel(t).length;
      if (n > jumlahBaris) jumlahBaris = n;
    }

    final hasil = <TitikLembarKerja>[];

    for (var i = 0; i < jumlahBaris; i++) {
      final isi = <String, dynamic>{};
      TitikState? acuan;

      for (final t in tabel) {
        final baris = barisTabel(t);
        if (i >= baris.length) continue;

        final ts = titikUntukBaris(baris, i, t);
        if (ts == null) continue;

        // Acuan identitas titiknya dari tabel PERTAMA yang punya baris ini — di
        // Flowmeter itu tabel UUT, dan `titik_ukur`-nya memang lahir dari
        // pembacaan UUT.
        acuan ??= ts;

        final kunci = t.simpanKe!.substring(awalan.length);
        final kolom = [for (final k in t.kolom) k.kode];
        final n = t.pengulangan.length;

        if (kolom.length == 1) {
          final deret = [
            for (var r = 0; r < n; r++)
              parseAngka(ts.kotak(t.kunciTabel, kolom.first, r).text),
          ];

          if (deret.any((x) => x != null)) isi[kunci] = deret;
        } else {
          final deret = [
            for (var r = 0; r < n; r++)
              [
                for (final k in kolom)
                  parseAngka(ts.kotak(t.kunciTabel, k, r).text),
              ],
          ];

          if (deret.any((u) => u.any((x) => x != null))) isi[kunci] = deret;
        }
      }

      if (acuan == null || isi.isEmpty) continue;

      // Kotak per baris milik tabel ACUAN (No. Identitas keping Anak
      // Timbangan) ikut terkirim — cuma di baris yang punya angka, persis
      // saringan server. Kotak teks dikirim walau KOSONG: server membedakan
      // "identitas dihapus" (kunci ada, kosong) dari klien lama yang tidak
      // tahu kotak ini (kunci tidak ada sama sekali).
      final tabelAcuan = tabel.first;
      final barisAcuan = barisTabel(tabelAcuan);
      final tsAcuan = i < barisAcuan.length
          ? titikUntukBaris(barisAcuan, i, tabelAcuan)
          : null;
      for (final f in tabelAcuan.kolomBaris) {
        if (f.kode == 'no_probe' || tsAcuan == null) continue;

        final teksKotak =
            tsAcuan.kotakBarisCtl(tabelAcuan.kunciTabel, f.kode).text.trim();

        if (f.tipe == TipeField.daftarAngka) {
          if (teksKotak.isNotEmpty) isi[f.kode] = pecahDaftarAngka(teksKotak);
        } else {
          isi[f.kode] = teksKotak;
        }
      }

      // Bintang nominal (`20*`, keping kedua bernominal sama) — dikirim di tiap
      // baris bernominal-ketik, true ATAU false, supaya server bisa membedakan
      // "bintangnya dicabut" dari klien lama yang tidak mengenalnya. Server
      // cuma memprosesnya di lembar Anak Timbangan.
      if (tsAcuan != null &&
          !tsAcuan.titikDitentukan &&
          tsAcuan.petunjukNominal == null) {
        isi['bintang'] = tsAcuan.berbintang;
      }

      // TIDAK disaring `siapKirim` di sini, dan itu keputusan — bukan
      // kelalaian.
      //
      // Baris tanpa `Point of Calibration` yang diketik memang berangkat dengan
      // `titik_ukur` dari `json['nomor']` (1..5). Di Flowmeter itu BENAR: set
      // point-nya tidak diketik siapa pun, nomor barisnya memang identitasnya,
      // dan kelima deret sejajarnya dicocokkan per posisi.
      //
      // Di Hydrometer itu salah — nomor baris 4 jadi nominal 4,0 g/ml — tapi
      // menyaringnya DI SINI ikut membuang baris Flowmeter yang sah, dan itu
      // sudah dibuktikan: `siapKirim` sempat dipasang di sini dan dua test
      // payload Flowmeter langsung merah (`Bad state: No element`).
      //
      // Yang bisa membedakan keduanya cuma sisi yang tahu FISIKANYA, dan di
      // sana penjaganya sudah ada: `HydrometerProfile::
      // peringatanKoreksiTidakMasukAkal()` mengadu densitas terbit ke lebar
      // skala alat, dan baris bernominal 4,0 g/ml di alat 0,600-0,650 muncul
      // sebagai koreksi 6792% lebar skala. Nomor baris yang menyamar jadi set
      // point tidak bisa lolos dari situ.

      final kirim = TitikLembarKerja(
        titikUkur: acuan.titikUkurEfektif ?? acuan.titikUkur,
        jumlahPengulangan: acuan.jumlahPengulangan,
        standardId: acuan.standardId,
        satuan: acuan.satuan.isEmpty ? null : acuan.satuan,
      );

      // Lewat `kolomBaris`, yang di `TitikLembarKerja.toJson()` disebar apa
      // adanya (`...kolomBaris`). Dia memang pembawa "kunci tambahan per
      // titik"; menambahkan lima medan baru ke kelasnya berarti dua puluh enam
      // lembar lain ikut mengirim lima kunci kosong tiap titik.
      kirim.kolomBaris.addAll(isi);
      hasil.add(kirim);
    }

    return hasil;
  }

  /// Baris yang ANGKANYA keisi tapi kotak `Setpoint`-nya kosong atau nggak
  /// kebaca sebagai angka.
  ///
  /// Kena di lembar yang set point-nya diketik teknisi — TIDS, dan sejak alat
  /// ke-33 juga Hydrometer. Akibatnya sunyi: baris tanpa set point nggak punya
  /// identitas buat dihitung, jadi [TitikState.siapKirim] MEMBUANG SELURUH
  /// BARISNYA — kotak pembacaan yang sudah diisi ikut hilang, tanpa satu pun
  /// tanda, di lembar yang kelihatan penuh di layar.
  ///
  /// Itu kelas kerusakan yang paling mahal di berkas ini, jadi penjaganya
  /// MENAHAN (bukan bertanya), sejajar sama [titikTerisiTanpaStandar]: yang
  /// hilang bukan dugaan soal kewajaran angka, tapi angka yang beneran ada di
  /// tangan teknisi dan beneran nggak jadi terkirim.
  ///
  /// ## Baris tabel-SPEK dikecualikan
  ///
  /// [kunciTitikSpesifikasi] dibuang lebih dulu, dan tanpa itu lembar
  /// Hydrometer NGGAK BISA DIKIRIM sama sekali. Tabel "D Stem" ada di
  /// `pre_condition` dan menyatakan `simpan_ke:
  /// spesifikasi_alat.hydrometer.diameter_stem` — dia bukan titik ukur, cuma
  /// blok spesifikasi yang kebetulan digambar sebagai tabel. Barisnya
  /// `titik_ukur: null` (jadi `titikDitentukan == false`), ketiga selnya terisi
  /// (`adaPembacaan == true`), dan kotak set point kirinya memang dibiarkan
  /// kosong karena nggak ada angka yang masuk akal di situ — jadi
  /// `siapKirim == false` dan penjaga ini menahan seluruh sesinya dengan pesan
  /// "Set Point kosong: D Stem".
  ///
  /// Satu-satunya jalan keluar teknisi bakal mengetik angka karangan di kotak
  /// yang nggak dibaca siapa pun — `_tanamTabelSpesifikasi` mengirimnya sebagai
  /// `titik_ukur`, dan server cuma membaca `pembacaan`.
  ///
  /// Dibuang lewat [kunciTitikSpesifikasi] yang SAMA dengan yang dipakai jalur
  /// payload (lihat pemakaiannya di [toSubmission]), bukan lewat daftar nama
  /// tabel: satu sumber kebenaran buat "baris ini blok spek, bukan titik".
  List<TitikState> get titikTanpaSetPoint {
    final bukanTitik = kunciTitikSpesifikasi;
    final ikutAcuan = _barisIkutNominalAcuan;

    return titik.entries
        .where((e) => !bukanTitik.contains(e.key))
        .map((e) => e.value)
        .where((t) => !ikutAcuan.contains(t))
        .where((t) => !t.titikDitentukan && t.adaPembacaan && !t.siapKirim)
        .toList();
  }

  /// Baris tabel deret-bernama KEDUA dan seterusnya yang baris sejajarnya di
  /// tabel PERTAMA sudah punya nominal.
  ///
  /// [_measurementsDeretBernama] mengambil `titik_ukur` dari tabel pertama
  /// (`acuan ??= ts`) dan menggabung tabel lain per POSISI baris — nominal yang
  /// diketik di tabel kedua & ketiga tidak pernah dibaca. Tanpa pengecualian
  /// ini, penjaga di atas menahan baris-baris itu dan teknisi Hydrometer
  /// (dua tabel) dan Volumetric Glassware (tiga tabel) dipaksa mengetik
  /// nominal yang SAMA berkali-kali — dan salah ketik di salah satunya tidak
  /// pernah ketahuan, karena yang dikirim cuma yang pertama.
  ///
  /// Cuma MELONGGARKAN untuk baris yang identitasnya memang sudah ada. Baris
  /// yang tabel pertamanya juga tanpa nominal tetap ditahan.
  Set<TitikState> get _barisIkutNominalAcuan {
    final tabel = tabelDeretBernama;
    if (tabel.length < 2) return const {};

    final acuan = tabel.first;
    final barisAcuan = barisTabel(acuan);
    final hasil = <TitikState>{};

    for (var i = 0; i < barisAcuan.length; i++) {
      final ta = titikUntukBaris(barisAcuan, i, acuan);
      if (ta == null || !ta.siapKirim) continue;

      for (final t in tabel.skip(1)) {
        final baris = barisTabel(t);
        if (i >= baris.length) continue;

        final ts = titikUntukBaris(baris, i, t);
        if (ts != null) hasil.add(ts);
      }
    }

    return hasil;
  }

  /// Baris ke-[index] tabel PERTAMA deret-bernama — acuan nominal baris yang
  /// sama di [tabel]. `null` kalau [tabel] sendiri acuannya, atau bukan tabel
  /// deret-bernama sama sekali.
  ///
  /// Kembaran tampilan dari [_barisIkutNominalAcuan]. Yang dikirim cuma
  /// nominal tabel pertama ([_measurementsDeretBernama], `acuan ??= ts`), jadi
  /// kotak Nominal tabel kedua dst. dulu menerima ketikan yang TIDAK PERNAH
  /// dibaca siapa pun: empat kotak per titik di lembar Gaya, dan angka yang
  /// beda di salah satunya hilang tanpa tanda. Sekarang kotaknya menampilkan
  /// nominal acuan, bukan kotak isian (chaos review 25 Sep 2026).
  TitikState? acuanNominal(TabelHasil tabel, int index) {
    final semua = tabelDeretBernama;
    if (semua.length < 2 || identical(semua.first, tabel)) return null;
    if (!semua.any((t) => identical(t, tabel))) return null;

    final acuan = semua.first;
    final baris = barisTabel(acuan);
    if (index >= baris.length) return null;

    return titikUntukBaris(baris, index, acuan);
  }

  /// Lembar kerja ini punya kolom "7. Satuan Refracto"?
  ///
  /// Yang nentuin **bentuk dari backend**, bukan daftar nama alat di sini —
  /// begitu ada alat kelima yang satuannya bisa dipindah, dia ikut jalan tanpa
  /// nyentuh file ini. Dipakai buat mutusin `equipment_satuan` ikut dikirim
  /// atau nggak; lihat `LembarKerjaSubmission.equipmentSatuan` soal kenapa
  /// ngirimnya terus-terusan itu merusak.
  bool get satuanBisaDipilih => bentuk.bagian
      .expand((b) => b.field)
      .any((f) => f.kode == 'equipment.satuan');

  /// Kolom administratif — cuma kebentuk kalau backend ngirimin bagiannya
  /// (yaitu waktu yang login admin).
  int? calibrationMethodId;
  int? thermohygroStandardId;

  final Map<String, TextEditingController> teks = {};
  /// Tulis lewat `[]=` = pilihan/isian teknisi (dilacak, walau nilainya sama
  /// dengan bawaan); [TanggalIsian.tulisSistem] = bawaan sistem atau kamera.
  final TanggalIsian tanggal = TanggalIsian();

  /// Isi bawaan `tanggal_kalibrasi` (hari ini) — bukan pilihan teknisi.
  DateTime? _tanggalKalibrasiBawaan;

  /// Tanggal yang ditaruh kamera per kode field; dipakai membuktikan tanggal
  /// itu belum diubah teknisi sebelum pindai ulang boleh memperbaikinya.
  final Map<String, DateTime> tanggalDariKamera = {};

  /// [kode] kosong, masih isi bawaan, atau masih persis tanggal kamera
  /// sebelumnya — artinya tidak ada pilihan teknisi yang akan tertimpa.
  bool tanggalBolehDiisiKamera(String kode) {
    final kini = tanggal[kode];
    if (kini == null) return true;
    bool sama(DateTime a, DateTime? b) =>
        b != null && a.year == b.year && a.month == b.month && a.day == b.day;
    final kamera = tanggalDariKamera[kode];
    if (kamera != null) return sama(kini, kamera);

    // Bawaan sistem yang BELUM disentuh teknisi (walau teknisi memilih tanggal
    // yang sama dengan bawaan, itu tetap pilihannya).
    return kode == 'tanggal_kalibrasi' &&
        !tanggal.dipilihTeknisi.contains(kode) &&
        sama(kini, _tanggalKalibrasiBawaan);
  }

  /// Sel tabel matriks (besaran × titik waktu), keyed [kunciMatriks].
  ///
  /// Kepisah dari [titik] karena barisnya bukan titik ukur: `Temp. Disk 1` dan
  /// `Indikator Pressure` besaran yang beda, bukan dua level dari besaran yang
  /// sama. Dipaksa masuk [titik], kedelapan barisnya berbagi satu `TitikState`
  /// dan saling nimpa.
  final Map<String, TextEditingController> matriks = {};

  /// Sel matriks yang isinya datang dari FOTO, belum diadu ke kertas — keyed
  /// sama dengan [matriks]. Ditandai kuning di layar, alasan yang sama dengan
  /// [selRendahKeyakinan] di tabel biasa: hasil OCR itu saran, dan yang
  /// menandatangani sertifikatnya manusia.
  final Set<String> matriksDariFoto = {};

  /// Tebakan mesin per sel matriks yang keisi dari foto. Kuncinya
  /// [kunciMatriks], sama persis kayak [matriksDariFoto].
  ///
  /// Sengaja nggak pernah dihapus waktu teknisi mengetik ulang — lihat
  /// [bacaanMesinSel] soal kenapa pasangan (tebakan, angka final) itu
  /// satu-satunya bahan buat mengukur akurasi kamera.
  final Map<String, BacaanMesin> bacaanMesinMatriks = {};

  /// Keyed by nilai larutan standar (4.00 / 7.00 / 10.01).
  final Map<double, TitikState> titik = {};

  /// Ada minimal satu sel yang pernah diisi hasil **pindai lembar (OCR
  /// lokal)**, walau sesudah itu dibetulin manual teknisi.
  ///
  /// Dipakai buat `input_method` yang dikirim ke backend. Dulu kolom itu dipatok
  /// `manual` terus, jadi sesi yang tabelnya dibaca mesin kecatat sama persis
  /// kayak yang diketik tangan. Waktu ada angka sertifikat yang kelihatan aneh,
  /// nggak ada satu pun cara buat tahu angka itu datang dari mana — 6 Agt 2026
  /// mesti ngubek log server buat mastiin satu sesi chlorine bukan hasil salah
  /// baca mesin. Backend nerima `manual|ocr|ai_vision`
  /// (`CalibrationRequest`); sesudah jalur AI Vision dicabut, yang mungkin
  /// tinggal `manual` & `ocr`.
  bool adaIsianDariFoto = false;

  /// Id standar yang dicentang dari FOTO (satu bacaan, label dicocokkan
  /// kira-kira). Selalu "perlu dicek" di gerbang sampai teknisi mengonfirmasi,
  /// karena standar yang dicentang menentukan sertifikat.
  final Set<int> centangDariFoto = {};

  /// Lembar ini berisi bacaan kamera: pernah diisi lewat jalur yang menyalakan
  /// [adaIsianDariFoto], ATAU ada sel yang masih ditandai di gerbang. Yang
  /// kedua menutup jalur yang tidak menyalakan bendera pertama (foto grid per
  /// set point): tanpa itu `input_method` kembali `manual` dan konfirmasi
  /// pasca-kirim tidak jalan, padahal barisnya lahir `is_verified=false`.
  bool get adaBacaanKamera => adaIsianDariFoto || daftarSelCek().isNotEmpty;

  /// Sel yang diisi hasil pindai dengan vonis server **kuning atau merah** —
  /// ditandai di layar biar teknisi ngecek angka itu saja, bukan seluruh tabel.
  /// Kuncinya [kunciSel]. Dibersihin kalau selnya diisi ulang dengan vonis
  /// bagus di pindai berikutnya.
  final Set<String> selRendahKeyakinan = {};

  /// Tebakan mesin per sel yang keisi dari foto. Kuncinya [kunciSel], sama
  /// persis kayak [selRendahKeyakinan].
  ///
  /// **Sengaja nggak pernah dihapus waktu teknisi mengetik ulang.** Itu bukan
  /// kelalaian: pasangan (tebakan mesin, angka yang akhirnya dikirim) justru
  /// SATU-SATUNYA bahan buat menghitung akurasi kamera. Sebelum ini teknisi
  /// mengoreksi di kotak yang sama, tebakannya tertimpa, dan yang sampai server
  /// cuma hasil akhir — jadi tidak ada yang bisa menjawab "kameranya sering
  /// salah atau nggak", termasuk buat metrik yang paling menentukan: sel yang
  /// keisi otomatis dengan keyakinan tinggi padahal salah.
  ///
  /// Dikirim lewat `measurements[].ocr[]`; lihat [BacaanMesin].
  final Map<String, BacaanMesin> bacaanMesinSel = {};

  /// Gerbang "wajib dicek": catatan per sel hasil kamera di tabel biasa. Kunci
  /// sama dengan [selRendahKeyakinan] (penanda "dari kamera"-nya). Lihat
  /// [CatatanCek] soal arti "sudah dicek".
  final CatatanCek cekTabel = CatatanCek();

  /// IDENTITAS gerbang untuk sel tabel hasil kamera: `kunciPeta|tahap|kolom|
  /// index`, dengan kunci PETA [titik] (bukan `titikUkur`). `titikUkur` tidak
  /// unik antar baris/tabel (Pressure Gauge naik & turun, Flowmeter, Anak
  /// Timbangan, Thermohygro 50 C / 50 %RH): dua sel berbeda berbagi satu kunci,
  /// catatan satu menimpa yang lain, dan sel kamera hilang dari gerbang tanpa
  /// satu pun galat. [selRendahKeyakinan] tetap ada untuk jalur lama (warna
  /// statis, `bacaanMesinSel`) tetapi BUKAN lagi yang menentukan gerbang.
  final Set<String> selKamera = {};

  /// Idem untuk sel matriks (kunci [kunciMatriks], penanda [matriksDariFoto]).
  final CatatanCek cekMatriks = CatatanCek();

  /// Isian kolom (header/Env.) yang angkanya datang dari foto — kode kolom.
  /// Sebelumnya isian ini masuk tanpa tanda apa pun.
  final Set<String> isianDariFoto = {};

  /// Catatan gerbang untuk [isianDariFoto], berkunci kode kolom.
  final CatatanCek cekIsian = CatatanCek();

  /// Naik tiap ada perubahan yang bisa menggeser status "sudah dicek" — panel
  /// gerbang, tombol Kirim, dan tanda di tiap sel mendengarkan ini supaya
  /// tidak perlu membangun ulang seluruh lembar tiap ketukan.
  final ValueNotifier<int> revisiCek = ValueNotifier<int>(0);
  int _perluCekTerakhir = -1;

  /// Sel yang **admin** minta dibetulin — dibangun dari kode sel di
  /// [revisiField]. Kuncinya [kunciSel], sama persis kayak
  /// [selRendahKeyakinan], jadi tabelnya nggak perlu tau dua bentuk kunci.
  ///
  /// Dua penanda yang beda arti, dan sengaja dipisah:
  /// [selRendahKeyakinan] itu "mesin nggak yakin, tolong dicek";
  /// yang ini "admin bilang yang ini salah". Yang kedua lebih kuat, jadi
  /// warnanya menang di [TandaSel].
  ///
  /// Ini yang bikin revisi berhenti jadi "ulangi tabelnya". Sebelumnya
  /// `revisi_field` cuma bisa nunjuk KOLOM identitas, jadi angka yang salah di
  /// tengah tabel cuma bisa diceritain lewat prosa — dan teknisi yang nggak
  /// nemu kotaknya milih jalan aman: ngosongin tabel, ngetik ulang semuanya,
  /// termasuk angka yang udah bener.
  final Set<String> selRevisi = {};

  /// Slot cetak bersatuan dobel: kunci [kunciSlot] → index varian yang kepilih.
  ///
  /// Kertas Conductivity nyetak `1413 µS` dan `1.413 mS` berdampingan dengan
  /// "ceklis salah satu" — botol yang sama, dua satuan. Pilihannya nentuin
  /// angka yang masuk mendarat di titik `1412` atau `1,412`.
  ///
  /// Ditaruh DI SINI, bukan di state widget tabelnya, karena dua tempat butuh
  /// jawabannya: tabel yang digambar, dan tombol foto tabel yang mesti tahu
  /// kolom itu lagi nunjuk titik yang mana. Bonusnya pilihan teknisi nggak
  /// hilang waktu widgetnya kebangun ulang.
  final Map<String, int> pilihanSlot = {};

  /// Kunci satu slot cetak di dalam satu tabel.
  static String kunciSlot(String tahap, int index) => '$tahap|$index';

  /// Kunci satu sel tabel — sama persis dengan yang dibangun widget tabel biar
  /// penandaan keyakinan-rendah nyambung ke kotak yang benar.
  static String kunciSel(
    double titikUkur,
    String tahap,
    String kolom,
    int index,
  ) => '$titikUkur|$tahap|$kolom|$index';

  /// Titik yang lagi aktif buat satu slot cetak — jawaban yang sama buat tabel
  /// yang digambar dan buat tombol foto tabel.
  ///
  /// Bukan cuma baca [pilihanSlot]: kalau salah satu varian udah keisi (draft
  /// yang dipulihkan, atau hasil pindai), yang keisi itu yang menang — teknisi
  /// nggak boleh lihat kolom kosong padahal angkanya ada di titik sebelah.
  double? titikAktifSlot(String tahap, int index, SlotCetak slot) {
    if (slot.mati) return null;
    if (slot.titikUkur.length == 1) return slot.titikUkur.first;

    for (final t in slot.titikUkur) {
      if (titikTerkunci(t)) continue;
      if (!titikBisaDiisi(t)) continue;

      // Yang pasangannya udah kekunci = yang lagi dipakai. Ini menang atas
      // pilihan manual supaya angka yang udah diketik nggak ketutup.
      if (slot.titikUkur.any(titikTerkunci)) return t;
    }

    final dipilih = pilihanSlot[kunciSlot(tahap, index)] ?? 0;

    return slot.titikUkur[dipilih.clamp(0, slot.titikUkur.length - 1)];
  }

  /// Kunci `TitikState` buat satu SLOT CETAK — bukan nilai titik ukurnya
  /// langsung.
  ///
  /// ## Kenapa dua hal ini bisa berbeda
  ///
  /// Di lembar Conductivity keduanya sama: slot menunjuk baris lewat
  /// `titik_ukur`, dan kunci barisnya memang nilai itu. Lembar TIMBANGAN
  /// memakai `offset_kunci` — baris Repeatability dikunci `1000`/`1001` supaya
  /// tidak rebutan dengan titik Accuracy 50 kg & 100 kg yang nilainya
  /// kebetulan sama.
  ///
  /// Dibiarkan mencari `titik[50]`, yang ketemu **null** dan seluruh empat
  /// puluh selnya digambar MATI: kotaknya ada, garisnya ada, teknisi mengetik
  /// dan tidak ada satu pun karakter yang masuk. Tanpa error, dan tanpa cara
  /// menebak sebabnya dari layar.
  ///
  /// Tabel yang menyebut `offset_kunci` dipasangkan lewat URUTAN — slot ke-i
  /// milik baris ke-i. Itu janji yang dinyatakan bentuknya (`slotKeterulangan`
  /// mengirim Middle dulu, Maximum kedua, sejajar dengan `baris`), dan cuma
  /// berlaku di situ: Conductivity yang slotnya tidak sejajar baris tetap
  /// lewat jalur lama, persis seperti sebelumnya.
  double? kunciTitikSlot(TabelHasil tabel, int index, SlotCetak slot) {
    if (tabel.offsetKunci == null) return titikAktifSlot(tabel.kunciTabel, index, slot);

    final baris = barisTabel(tabel);

    if (index < 0 || index >= baris.length) return null;

    return kunciBaris(baris, index, tabel);
  }

  /// Prefiks kode sel di `revisi_field`. Sama persis dengan `KodeSelRevisi`
  /// di backend — dua sisi mesti sepakat, dan yang nulis kontraknya di sana.
  static const prefiksKodeSel = 'sel:';

  /// Terjemahin kode sel dari [revisiField] jadi kunci [kunciSel].
  ///
  /// Bentuk kodenya: `sel:<tahap>:<titik_ukur>:<kolom>:<pembacaan_ke>`,
  /// mis. `sel:sesudah_adjustment:1412:pembacaan:3`. `pembacaan_ke` 1-based
  /// (sama kayak nomor Repeat yang tercetak di kertas); yang jadi index 0-based
  /// cuma di sini, satu tempat.
  ///
  /// Kode yang bentuknya rusak DIABAIKAN, bukan bikin error. Yang ngirim ini
  /// layar admin, dan versi HP bisa lebih tua dari versi admin yang ngirim —
  /// nolak seluruh lembar gara-gara satu penanda yang nggak kebaca itu jauh
  /// lebih merugikan daripada satu kotak yang nggak kesorot. Catatan prosanya
  /// tetap nyampe apa adanya.
  void _susunSelRevisi() {
    selRevisi.clear();

    for (final kode in revisiField) {
      if (!kode.startsWith(prefiksKodeSel)) continue;

      final bagian = kode.split(':');
      if (bagian.length != 5) continue;

      final tahap = bagian[1];
      final titik = double.tryParse(bagian[2]);
      final kolom = bagian[3];
      final ulang = int.tryParse(bagian[4]);

      if (tahap.isEmpty || kolom.isEmpty || titik == null) continue;
      if (ulang == null || ulang < 1) continue;

      // Titiknya dicocokin ke baris yang BENERAN ada di lembar ini, bukan
      // dipakai apa adanya: `kunciSel` dibangun dari nilai titik milik bentuk
      // lembar, dan angka yang sama bisa beda di digit terakhir sesudah
      // bolak-balik lewat JSON & `decimal(20,8)`. Tanpa ini penandanya nyangkut
      // di kunci yang nggak pernah kegambar.
      final kunci = _kunciTitikTerdekat(titik);
      if (kunci == null) continue;

      selRevisi.add(kunciSel(kunci, tahap, kolom, ulang - 1));
    }
  }

  /// Penanda yang berlaku buat satu sel. Permintaan admin menang atas keraguan
  /// mesin: yang satu perintah, yang satu saran.
  TandaSel tandaSel(double titikUkur, String tahap, String kolom, int index) {
    final kunci = kunciSel(titikUkur, tahap, kolom, index);

    if (selRevisi.contains(kunci)) return TandaSel.revisi;
    if (selRendahKeyakinan.contains(kunci)) return TandaSel.keyakinanRendah;

    return TandaSel.tidakAda;
  }

  /// Kunci penanda buat kolom non-tabel & baris usage check. Prefiks-nya bikin
  /// nggak mungkin bentrok sama [kunciSel] yang diawali angka titik ukur.
  static String kunciField(String kode) => 'field|$kode';
  static String kunciUsage(int standardId) => 'usage|$standardId';

  final Map<int, UsageCheckState> usageCheck = {};

  /// Kode kolom yang diminta admin dibetulin (sesi `perlu_revisi`). Dipakai
  /// layar buat nyorot kolomnya — bukan buat nahan kirim. Teknisi tetap boleh
  /// ngirim tanpa nyentuh semuanya: kadang yang diminta admin ternyata udah
  /// bener dan yang salah hal lain.
  final Set<String> revisiField = {};

  /// Catatan admin waktu ngembaliin lembar ini — alasannya, apa adanya.
  ///
  /// Wajib ada di layar tempat teknisi MEMBETULKAN, bukan cuma di notifikasi
  /// & layar detail sesi. Kolom bergaris merah cuma nunjukin MANA yang salah;
  /// yang bikin teknisi ngerti harus diapain itu alasannya. Tanpa ini dia
  /// mesti mundur ke layar lain sambil ngingat-ngingat, atau ngira-ngira.
  ///
  /// Bisa null: admin boleh nolak dengan catatan tanpa nandain kolom.
  String? catatanRevisi;

  /// Status sertifikat standar sesi yang dibuka lagi — banner kepala lembar.
  ///
  /// Ditaruh di sini, bukan dioper turun lewat konstruktor, karena persis
  /// itu yang sudah dilakukan [catatanRevisi] & [revisiField] buat banner di
  /// sebelahnya: dua tata letak (satu & dua kolom) sama-sama menerima `isian`,
  /// jadi menambah satu parameter berarti menambahnya di empat tempat.
  ///
  /// Null buat lembar BARU — sesinya belum ada, jadi belum ada standar yang
  /// bisa dicek statusnya.
  StatusStandar? statusStandar;

  /// Lembar ini dikembalikan admin — entah lewat kolom yang ditandai, catatan,
  /// atau dua-duanya.
  ///
  /// Sengaja BUKAN `revisiField.isNotEmpty`: `revisi_field` boleh null di
  /// backend, jadi penolakan yang cuma bawa catatan bikin bannernya nggak
  /// muncul sama sekali. Teknisi dapat lembar yang kelihatan normal padahal
  /// admin udah ngembaliin — dan alasannya cuma ada di notifikasi yang
  /// gampang kelewat.
  bool get adaRevisi =>
      revisiField.isNotEmpty || (catatanRevisi?.trim().isNotEmpty ?? false);

  UsageCheckState usage(int standardId) => usageCheck.putIfAbsent(
    standardId,
    () => UsageCheckState(standardId: standardId),
  );

  /// Isi ulang formulir dari sesi yang udah ada — lanjut draft, atau perbaiki
  /// lembar kerja yang dikembalikan admin.
  ///
  /// Yang DITIMPA cuma kolom yang masih kosong. Alasannya: layar ini bisa
  /// kebuka duluan (teknisi langsung ngetik) sebelum detail sesinya nyampe dari
  /// jaringan yang lelet. Kalau data lama nimpa apa yang barusan diketik,
  /// koreksi teknisi ilang di depan matanya sendiri — kejadian paling bikin
  /// nggak percaya sama app.
  ///
  /// Pengukurannya sendiri (tabel Before/After) nggak diisi di sini: bentuknya
  /// beda per tahap & pengulangan, dan itu urusan `terapkanPembacaan` yang
  /// dipanggil layar sesudah tabelnya kebentuk.
  void muatDariSesi(IsianTeknisi isi) {
    void isiTeks(String kode, String? nilai) {
      final kotak = teks[kode];
      if (kotak == null || nilai == null || nilai.trim().isEmpty) return;
      if (kotak.text.trim().isNotEmpty) return;
      kotak.text = nilai;
    }

    void isiAngka(String kode, double? nilai) {
      if (nilai != null) isiTeks(kode, formatAngka(nilai));
    }

    isiTeks('alat_model', isi.alatModel);
    isiTeks('alat_serial_number', isi.alatSerialNumber);
    isiTeks('alat_merk', isi.alatMerk);
    isiTeks('pemilik_nama', isi.pemilikNama);
    isiTeks('pemilik_alamat', isi.pemilikAlamat);
    isiTeks('catatan_teknisi', isi.catatanTeknisi);
    isiTeks('lokasi_nama', isi.lokasiNama);
    // Cuma DITAMPILKAN (kotaknya baca saja) — tidak pernah ikut terkirim dari
    // lembar ini. Order Number diisi Master Data di layar periksa (K-49-14).
    isiTeks('nomor_order', isi.nomorOrder);

    // Kuncinya dari bentuk lembar kerja, jadi kolom yang udah nggak ada di
    // bentuk baru dilewat begitu aja — bukan bikin controller yatim.
    for (final e in isi.spesifikasiAlat.entries) {
      isiTeks('spesifikasi_alat.${e.key}', e.value);
    }

    _spesifikasiDimuat = Map.of(isi.spesifikasiAlat);
    _pulihkanKotakBarisBernama();

    isiAngka('suhu_awal', isi.suhuAwal);
    isiAngka('suhu_akhir', isi.suhuAkhir);
    isiAngka('kelembaban_awal', isi.kelembabanAwal);
    isiAngka('kelembaban_akhir', isi.kelembabanAkhir);
    isiAngka('tekanan_awal', isi.tekananAwal);
    isiAngka('tekanan_akhir', isi.tekananAkhir);

    standardId ??= isi.standardId;
    roomId ??= isi.roomId;
    thermohygroStandardId ??= isi.thermohygroStandardId;
    tanggal['tanggal_terima'] ??= isi.tanggalTerima;

    if (isi.lokasi == 'onsite') lokasi = LokasiKalibrasi.onsite;

    revisiField
      ..clear()
      ..addAll(isi.revisiField);
    _susunSelRevisi();
    catatanRevisi = isi.catatanRevisi;

    isi.standarDicek.forEach((standardId, baris) {
      final state = usage(standardId);
      if (state.adaIsian) return;
      state.dipakai = baris.dipakai;
      if (baris.keterangan != null) state.keterangan.text = baris.keterangan!;
    });
  }

  double? angka(String kode) {
    final c = teks[kode];
    return c == null ? null : parseAngka(c.text);
  }

  String? kalimat(String kode) {
    final t = teks[kode]?.text.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  /// Satuan yang DIPILIH teknisi di field [LembarKerja.satuanDari] (Anak
  /// Timbangan: g/kg), atau `null` kalau lembarnya nggak punya pilihan itu
  /// atau belum dipilih.
  ///
  /// Server menghitung dalam satuan pilihan itu (dikonversi di sana), jadi
  /// label di layar WAJIB ikut — kotak berlabel `(g)` yang diisi angka kg
  /// persis bentuk salah ketik yang menahan sesi produksi 5 Okt 2026.
  String? get satuanDipilih {
    final dari = bentuk.satuanDari;
    return dari == null ? null : kalimat(dari);
  }

  /// Satuan label tingkat lembar: pilihan teknisi kalau ada, selain itu
  /// `bentuk.satuan`.
  String get satuanTampil => satuanDipilih ?? bentuk.satuan;

  /// Satuan label satu baris tabel — pilihan teknisi kalau ada, selain itu
  /// aturan per baris yang lama (`satuanUntuk`).
  String satuanTampilUntuk(BarisTabelHasil baris) =>
      satuanDipilih ?? bentuk.satuanUntuk(baris);

  /// Satuan label satu field — ikut [FieldLembarKerja.satuanDari] kalau ada.
  String? satuanField(FieldLembarKerja f) {
    final dari = f.satuanDari;
    return (dari == null ? null : kalimat(dari)) ?? f.satuan;
  }

  /// Nilai kolom [kode] dalam bentuk API-nya — buat NGEJAWAB syarat tampil
  /// ([SyaratTampil]), bukan buat nyusun payload.
  ///
  /// `lokasi` diladenin sendiri karena dia satu-satunya kolom pilihan yang
  /// nggak disimpen di [teks]: dia punya slot bertipe ([lokasi]) supaya
  /// payload-nya nggak bergantung ejaan teks. Sisanya lewat [teks] apa adanya,
  /// jadi kolom bersyarat berikutnya nggak perlu nambah cabang di sini.
  ///
  /// `null` = kolomnya nggak ketemu atau belum keisi; [SyaratTampil.dipenuhi]
  /// nganggep itu "tampilkan".
  String? nilaiSyarat(String kode) {
    if (kode == 'lokasi') return lokasi.toApi();
    return kalimat(kode);
  }

  /// Kolom ini digambar di layar sekarang?
  ///
  /// SATU-SATUNYA aturan tampil bersyarat di app, dan dia nggak kenal satu pun
  /// nama kolom — lihat [SyaratTampil] soal kenapa yang lama (hardcode
  /// `lokasi_nama`) mesti dicabut.
  bool fieldTampil(FieldLembarKerja f) =>
      f.tampilKalau == null ||
      f.tampilKalau!.dipenuhi(nilaiSyarat(f.tampilKalau!.kode));

  /// Tabel [t] digambar sekarang? Aturannya sama dengan [fieldTampil].
  ///
  /// Beda dengan field, isi tabel yang disembunyikan TIDAK dikosongkan: yang
  /// menyembunyikannya ganti metode (UFM ↔ Gravimetri), dan teknisi yang
  /// kembali ke metode semula berhak menemukan angkanya utuh — pemilik proyek
  /// 6 Okt 2026: data yang sedang dikerjakan tidak boleh ter-reset.
  bool tabelTampil(TabelHasil t) =>
      t.tampilKalau == null ||
      t.tampilKalau!.dipenuhi(nilaiSyarat(t.tampilKalau!.kode));

  /// Kosongin kolom yang lagi NGGAK tampil.
  ///
  /// Disembunyiin doang nggak cukup, dan itu bukan teori: dropdown `Ruangan`
  /// dulu tetap kekirim waktu teknisi milih Insitu, jadi sertifikat kunjungan
  /// ke pelanggan kecetak nama RUANG LAB — tempat yang alatnya nggak pernah ke
  /// sana. Kolom tersembunyi yang masih nyimpen nilai = nilai yang nggak bisa
  /// dilihat, nggak bisa dibetulin, tapi tetap nyampe ke dokumen.
  ///
  /// Dipanggil dua kali dan dua-duanya perlu: waktu isian berubah (biar teknisi
  /// LIHAT kotaknya kosong kalau syaratnya balik kepenuhan) dan waktu payload
  /// disusun (draft lama yang datanya udah terlanjur kotor nggak pernah
  /// disentuh dropdown-nya sama sekali).
  ///
  /// [alat] sengaja NGGAK ikut dikosongin walau kolomnya bersyarat: seluruh
  /// bentuk lembar disusutin ke alat itu, jadi ngosongin dia berarti ngebuang
  /// tabel beserta isinya — kerusakan yang jauh lebih besar dari kolom nyasar.
  void bersihkanFieldTersembunyi() {
    for (final bagian in bentuk.bagian) {
      // Kolom di luar kertas ikut disapu: dia digambar di panel sendiri, tapi
      // nyimpen nilainya di slot yang sama. Dilewat di sini, kolom bersyarat
      // pertama yang mendarat di sana bakal ngulang bug yang persis sama —
      // kotaknya ilang dari layar, isinya tetap kekirim.
      for (final f in [...bagian.field, ...bagian.fieldDiLuarKertas]) {
        if (fieldTampil(f)) continue;

        teks[f.kode]?.clear();
        if (tanggal.containsKey(f.kode)) tanggal[f.kode] = null;

        switch (f.sumber) {
          case SumberField.masterRuangan:
            roomId = null;
          case SumberField.masterMetode:
            calibrationMethodId = null;
          case SumberField.masterStandar:
          case SumberField.masterThermohygro:
            // Dua kolom standar berbagi satu `sumber`, dan yang bener-bener
            // dipakai dibedain lewat KODE-nya di layar (`_PilihStandar`).
            // Ditiru di sini biar nggak ada yang kekosongin salah slot.
            if (f.kode == 'thermohygro_standard_id') {
              thermohygroStandardId = null;
            } else {
              standardId = null;
            }
          case SumberField.masterAlat:
          case SumberField.manual:
          case SumberField.otomatis:
            break;
        }
      }
    }
  }

  /// Mode kalibrasi yang lagi kepilih (`measure`/`source`), atau null.
  ///
  /// Dibaca widget tabel buat milih judul kolom: dua kolom TITS BERTUKAR sisi
  /// antar mode, dan judul yang salah bikin teknisi ngisi kolom yang keliru
  /// tanpa satu pun error muncul. Getter, bukan field tersimpan — sumbernya
  /// tetap satu (`teks['mode_kalibrasi']`), jadi nggak ada dua salinan yang
  /// bisa nggak sinkron waktu dropdown-nya diubah.
  String? get modeKalibrasi => kalimat('mode_kalibrasi');

  /// Kode field yang nentuin ANGKA, bukan catatan — kalau kosong, hitungannya
  /// nggak jalan sama sekali.
  ///
  /// Dua yang pertama milik TITS. Backend nandainya `wajib: false` (lembar
  /// setengah jadi tetap boleh dikirim dari lapangan), tapi tanpa keduanya
  /// SELURUH titik pulang di `belum_dihitung`: arah perhitungan koreksi
  /// berbalik antara mode measure & source, dan koreksi kalibrator beda per
  /// tipe sensor — jadi backend menolak nebak.
  ///
  /// Yang ketiga milik Micrometer, dan bahayanya BEDA — lebih sunyi. Satuan
  /// alat mengalikan SETIAP pembacaan lembar itu (mm ×1, inch ×25,4, µm
  /// ×0,001), dan yang kosong nggak bikin titiknya masuk `belum_dihitung`:
  /// server jatuh ke `mm`. Jadi mikrometer berskala inch yang satuannya
  /// kelupaan dipilih menghitung mulus, terbit mulus, dan salah 25,4×. Master
  /// lab sendiri kena bentuk kebalikannya — satuan `inch` dengan angka
  /// milimeter — dan yang tercetak koreksi −61 mm pada balok ukur 2,5 mm,
  /// tanpa satu pun sel memprotes.
  ///
  /// Daftar kode, bukan daftar nama alat: yang nentuin lembar ini nanya atau
  /// nggak tetap BENTUK dari backend ([pilihanPenentuAngkaKosong] cuma lihat
  /// field yang beneran ada), jadi lembar lain nggak kesenggol.
  /// Yang KEEMPAT milik Micrometer juga, dan bahayanya paling licin dari
  /// semuanya: kotak resolusi yang kosong terbaca NOL di server, jadi komponen
  /// resolusi budget ikut nol. Pada sesi 25-50 mm U95 turun dari 0,8722 µm ke
  /// 0,6638 µm — lalu **ditutupi lantai CMC 0,87 µm**, sehingga yang tercetak
  /// 0,8700 dan selisihnya cuma 0,25 %. Lantai yang seharusnya jadi penjaga
  /// malah menyamarkan komponen yang hilang.
  ///
  /// Server sekarang MEMBLOKIR sesi begitu, jadi teknisi yang nggak ditanya di
  /// sini baru tau lembarnya nggak keitung sesudah sampai admin — dan waktu itu
  /// dia udah nggak di depan alatnya.
  static const _kodePenentuAngka = {
    'mode_kalibrasi',
    'tipe_sensor',
    'spesifikasi_alat.micrometer.satuan',
    'spesifikasi_alat.micrometer.resolusi_mm',
    // Height Gauge — alasannya sama dengan Micrometer di atas, tapi AKIBATNYA
    // lebih berat: alat ini di luar lampiran akreditasi, jadi U95-nya TIDAK
    // punya lantai CMC.
    //
    // Di Micrometer, satuan yang kelupaan dipilih atau resolusi yang kosong
    // masih mendarat di lantai CMC — angkanya salah, tapi tertampung. Di sini
    // tidak ada yang menampung: satuan yang jatuh ke `mm` bikin sesi berskala
    // inch salah 25,4x, dan resolusi kosong menghapus satu komponen budget.
    // Dua-duanya terbit tanpa satu pun angka yang terlihat ganjil.
    'spesifikasi_alat.height_gauge.satuan',
    'spesifikasi_alat.height_gauge.resolusi_mm',
    // Flowmeter Ultrasonic (alat ke-27 & ke-28) — LIMA kode, dan taruhannya
    // paling tinggi dari seluruh lembar.
    //
    // `mode` menentukan budgetnya 8 komponen (Totalizer) atau 9 (Flowrate);
    // salah mode, angkanya tetap keluar dan tetap terlihat wajar. `satuan`
    // mengalikan SELURUH pembacaan — `m3/h` vs `LPM` beda 16,67x. `resolusi`
    // kosong bikin komponen resolusi nol.
    //
    // Dan yang paling gampang kelupaan: `diameter_pipa_mm` dan
    // `ketebalan_pipa_mm`. Dari keduanya lahir `u_A`, dan salah satunya kosong
    // bikin DUA komponen budget lenyap sekaligus — bukan satu.
    //
    // Server memang MEMBLOKIR titiknya kalau resolusi atau geometri pipa
    // kosong, jadi angka yang salah nggak bakal terbit. Yang dicegah di sini
    // hal lain: teknisi menyelesaikan seluruh lembar, mengirim, lalu baru tahu
    // titiknya nggak terbit.
    'spesifikasi_alat.flowmeter.mode',
    'spesifikasi_alat.flowmeter.satuan',
    'spesifikasi_alat.flowmeter.resolusi',
    'spesifikasi_alat.flowmeter.diameter_pipa_mm',
    'spesifikasi_alat.flowmeter.ketebalan_pipa_mm',
    // Varian metode (10 Sep 2026) — dan ini yang paling menentukan dari
    // ketujuhnya, karena dia memilih RANTAI HITUNGNYA, bukan cuma satu angka.
    //
    // `ufm` = perbandingan langsung dengan Krohne UFC300, 8/9 komponen budget,
    // dan yang dibaca `flow_std_pembacaan`. `gravimetri` = penimbangan statis
    // ISO 4185, 9/11 komponen, dan yang dibaca `flow_berat_isi` /
    // `flow_berat_kosong` / `flow_waktu_menit`. Dua metode, dua kertas
    // (`SIDIK-FM-CAL-0538_Rev.0` lawan `0538.A/B_Rev.3`), dua kotak isian yang
    // sama sekali berbeda — tapi SATU nama alat. Jadi cabangnya HARUS dipilih
    // dari kode ini, bukan dari nama alat.
    //
    // Bawaannya `gravimetri`, sejak masternya yang divalidasi Technical Manager
    // 21 Mei 2026; workbook UFM kolom VALIDATION-nya masih kosong.
    //
    // `kode_timbangan` cuma hidup di varian gravimetri, dan sekali dipilih dia
    // menentukan tabel koreksi, U95, kestabilan, DAN drift sekaligus. Kode 1
    // (Dini Argeo) ber-U95 0,52 kg; kode 3 (Mettler) ber-U95 0,00017 kg — tiga
    // ribu kali lebih kecil. Salah pilih, angkanya tetap keluar dan tetap
    // terlihat wajar.
    //
    // Server memblokir sesi yang variannya tidak dikenal dan sesi gravimetri
    // yang kode timbangannya kosong. Yang dicegah di sini sama seperti lima
    // kode di atas: teknisi menyelesaikan seluruh lembar, mengirim, lalu baru
    // tahu titiknya nggak terbit — dan waktu itu dia udah nggak di depan alatnya.
    'spesifikasi_alat.flowmeter.varian_metode',
    'spesifikasi_alat.flowmeter.kode_timbangan',
    // Anak Timbangan (alat ke-29) — TIGA kode, dan dua di antaranya nentuin
    // BARIS TABEL MANA yang dibaca server, bukan cuma satu angka di budget.
    //
    // `kelas_uut` kepake dua kali: milih KOLOM di tabel densitas OIML R111
    // (E1…M3 punya kolomnya sendiri-sendiri) dan milih BARIS di tabel MPE.
    // `kelas_standar` masuk ke sisi lain rumus apung yang sama —
    // `b = (rho_udara - 1,2) * (1/rho_UUT - 1/rho_std) * ms` — jadi dua densitas,
    // dua kelas, dan yang satu nggak bisa nutupin yang lain.
    //
    // `timbangan` masok DUA dari enam komponen budget: keterulangan neraca dan
    // resolusinya. Di lembar ini keterulangan komponen TERBESAR (0,0464 mg dari
    // uc 0,0639 mg), jadi neraca yang salah pilih nggeser U95 seluruh sesi.
    //
    // Server memblokir SESINYA, bukan titiknya: ketiga kotak ini prasyarat
    // tingkat sesi di `AnakTimbanganCalculator::hitungSesi()`, dan satu pun yang
    // kosong bikin `boleh_terbit` false dengan SEMUA titik masuk `ditolak`.
    // Alasannya densitas udara masuk ke setiap keping dan neraca masok dua
    // komponen ke setiap keping — nggak ada yang bisa dihitung sebagian.
    //
    // Jadi yang dicegah di sini sama seperti Flowmeter di atas, cuma taruhannya
    // lebih besar: bukan satu titik yang nggak terbit, tapi seluruh lembar —
    // sepuluh keping, empat tabel, tiga ulangan — dan teknisi baru tahu sesudah
    // dia nggak di depan neraca lagi.
    'spesifikasi_alat.anak_timbangan.kelas_uut',
    'spesifikasi_alat.anak_timbangan.kelas_standar',
    'spesifikasi_alat.anak_timbangan.timbangan',
    // Satuan g/kg (7 Okt 2026). Kosong dibaca GRAM oleh server — jadi lembar
    // keping kilogram yang satuannya kelupaan dipilih terhitung sebagai keping
    // GRAM. Ditanya sebelum kirim, sama seperti kelas.
    'spesifikasi_alat.anak_timbangan.satuan',
  };

  /// Kolom ini WAJIB di layar? Dipakai cuma buat WARNA isian — gerbang kirim
  /// tetap milik `LembarKerjaScreen._submit`.
  ///
  /// Tiga sumber, dan cuma tiga: `wajib: true` dari server (hari ini selalu
  /// `false`, tapi dibaca supaya kolom wajib pertama langsung berwarna tanpa
  /// rilis APK), field penentu angka yang ditanyakan sebelum kirim, dan
  /// identitas alat yang tercetak di sertifikat ([fieldIdentitas]). Kolom lain
  /// TIDAK ditebak wajib.
  bool fieldWajib(FieldLembarKerja f) =>
      f.wajib || _kodePenentuAngka.contains(f.kode) || fieldIdentitas(f);

  /// Kolom ini identitas alat yang tercetak di sertifikat (nomor seri, merek,
  /// tipe, kapasitas, resolusi, lokasi, tanggal kalibrasi, pelanggan, …)?
  ///
  /// Daftarnya `peranIsianIdentitas` (SATU tempat). Kolom yang server tandai
  /// `di_luar_kertas` dikecualikan: ia dipakai olah data, bukan identitas
  /// tercetak (mis. Rentang Ukur Timbangan).
  ///
  /// Hanya PENANDA WARNA — bukan gerbang kirim.
  bool fieldIdentitas(FieldLembarKerja f) =>
      adalahIdentitasWajib(f.kode) && !f.diLuarKertas;

  /// Field penentu angka yang ada di lembar ini tapi belum dipilih.
  ///
  /// Kosong = aman, atau lembarnya emang nggak nanya. Dipakai buat NANYA
  /// sebelum kirim, bukan buat nahan: `wajib: false` itu kontrak backend, dan
  /// teknisi yang kelupaan tipe sensornya di lapangan tetap harus bisa nyimpen
  /// apa yang udah dia ukur.
  List<FieldLembarKerja> get pilihanPenentuAngkaKosong => [
    for (final bagian in bentuk.bagian)
      for (final f in bagian.field)
        if (_kodePenentuAngka.contains(f.kode) && kalimat(f.kode) == null) f,
  ];

  /// Ada yang udah diketik sama sekali? Dipakai buat konfirmasi waktu teknisi
  /// nekan back — bukan buat nahan tombol kirim.
  bool get adaIsian =>
      alat != null ||
      roomId != null ||
      standardId != null ||
      teks.values.any((c) => c.text.trim().isNotEmpty) ||
      titik.values.any((t) => t.adaIsian) ||
      usageCheck.values.any((u) => u.adaIsian);

  /// Salinan seluruh isian sel, dikunci per TITIK UKUR (bukan per posisi
  /// baris) — posisinya bisa geser waktu bentuk lembar berubah, nilai titiknya
  /// nggak.
  Map<double, Map<String, String>> salinIsianTitik() => {
    for (final e in titik.entries)
      if (e.value.salinKotak().isNotEmpty) e.key: e.value.salinKotak(),
  };

  /// Isi tabel Before/After dari pembacaan yang udah tersimpan di server —
  /// lanjut draft, atau perbaiki lembar yang dikembalikan admin.
  ///
  /// Ini bagian yang selama ini BOLONG. [muatDariSesi] cuma mulangin kolom
  /// header (model, serial, suhu ruang, catatan); docblock-nya nunjuk ke
  /// "terapkanPembacaan" buat tabel pengukurannya, dan metode itu nggak pernah
  /// ditulis. Akibatnya teknisi yang mbuka draft-nya lagi — atau yang lembarnya
  /// dibalikin admin buat dibetulin — dapat tabel KOSONG, dan mesti ngetik
  /// ulang semua angka dari kertas. Di sesi revisi efeknya lebih parah lagi:
  /// yang dia kirim balik ke admin cuma sisa yang sempat diketik ulang.
  ///
  /// Dicocokin per **titik ukur**, bukan `titik_ke`. Alasannya sama kayak
  /// [salinIsianTitik]: `titik_ke` itu posisi baris, dan posisinya geser tiap
  /// bentuk lembar berubah — baris varian satuan Conductivity nyusut begitu
  /// alatnya kepilih, dan baris yang nggak keisi nggak nyimpen apa-apa di
  /// server sama sekali.
  ///
  /// Sel yang teknisinya SUDAH ngetik nggak ditimpa, sama kayak [muatDariSesi]:
  /// layar ini bisa kebuka duluan sebelum detail sesinya nyampe dari jaringan
  /// lelet, dan angka yang barusan diketik ilang di depan mata itu kerusakan
  /// yang lebih besar daripada satu sel yang nggak kepulihkan.
  ///
  /// Balikin JUMLAH pembacaan yang nggak ketemu barisnya — layar wajib ngasih
  /// tau teknisi kalau ada, karena diam-diam ngilangin angka kalibrasi itu
  /// persis kerusakan yang lagi ditutup di sini.
  int terapkanPembacaan(Iterable<RawMeasurement> mentah) {
    var kebuang = 0;
    final kunciUtama = kunciTabelPembacaan;

    // Baris ber-GRID dipisah duluan. Dia nggak punya kolom `pembacaan`/`suhu`
    // buat ditaruhi — angkanya duduk di sel (sensor ke-N, repeat ke-M) di dalam
    // grid termokopel — jadi menjalankannya lewat jalur di bawah bikin tiap
    // baris dianggap kebuang, dan gridnya tetap kosong.
    final bergrid = <RawMeasurement>[];
    final datar = <RawMeasurement>[];
    final bernama = <RawMeasurement>[];
    final kunciBernama = {
      for (final t in tabelDeretBernama)
        if (t.kolom.length == 1) t.simpanKe!.substring('measurements[].'.length): t,
    };

    for (final m in mentah) {
      // Dicatat buat aturan titik sesi: nominal titik yang SUDAH punya
      // pembacaan tersimpan tidak boleh diubah (server menolak juga).
      _nominalTersimpan.add(m.titikUkur);

      if (m.peranSensor != null && kunciBernama.containsKey(m.peranSensor)) {
        bernama.add(m);
      } else {
        (m.bagianGrid ? bergrid : datar).add(m);
      }
    }

    if (bernama.isNotEmpty) kebuang += _terapkanDeretBernama(bernama, kunciBernama);
    if (bergrid.isNotEmpty) kebuang += _terapkanGrid(bergrid);

    for (final m in datar) {
      final tujuan = m.bagianPasangan
          ? _titikPasangan(m.titikUkur, m.satuan)
          // Baris yang set point-nya diketik teknisi (TIDS) NGGAK bisa ketemu
          // lewat [_titikTerdekat] — lihat [_titikBelumDitentukan].
          : (_titikTerdekat(m.titikUkur) ?? _titikBelumDitentukan(m.titikUkur));

      if (tujuan == null) {
        kebuang++;
        continue;
      }

      _isiNominalDariBacaan(tujuan, m.titikUkur);

      // No. Termokopel ikut pulih — dia nempel ke deret STANDAR dan nentuin
      // koreksi probe mana yang dipakai. Nggak dipulihkan, teknisi membuka
      // lembar revisi dengan kolomnya kosong lalu memilih yang pertama di
      // daftar, dan koreksi probe yang terpakai bukan milik probe yang beneran
      // dicelup — nol error di sepanjang jalur itu.
      final sensorKe = m.sensorKe;

      if (sensorKe != null && tujuan.noProbeCtl.text.trim().isEmpty) {
        tujuan.noProbeCtl.text = sensorKe.toString();
      }

      // Centang standar acuannya ikut pulih. Tanpa ini teknisi mesti nyentang
      // ulang tiap buka draft — dan kalau kelewat, sesinya kekirim tanpa nilai
      // acuan, nggak ada titik yang bisa dihitung, dan admin dapat lembar yang
      // keblokir `titik_kosong`.
      tujuan.standardId ??= m.standardId;

      // `pembacaan_ke` dari server itu 1-based; kotaknya 0-based.
      final index = m.pembacaanKe - 1;

      if (index < 0 || index >= tujuan.jumlahPengulangan) {
        kebuang++;
        continue;
      }

      // Kunci kotaknya: PERAN dulu, baru tahap.
      //
      // Lembar pasangan (Thermocouple, Termometer Gelas, Thermohygrometer)
      // menyimpan dua deret yang `tahap`-nya SAMA — yang membedakan
      // `peran_sensor`. Dikunci ke tahap, kedua deret jatuh ke kotak yang sama:
      // deret UUT menimpa deret standar, dan yang kelihatan cuma satu tabel
      // yang isinya angka deret sebelah. Nol pesan error — angkanya wajar,
      // tempatnya salah.
      //
      // Nilainya sama persis dengan `TabelHasil.kunciTabel` di sisi bentuk
      // lembar kerja, dan itu yang bikin dua sisi ini ketemu.
      // Kunci utamanya dari BENTUK lembar ([kunciTabelPembacaan]), bukan
      // dipaku — kembarannya di [TitikState.toSubmission]. Dua sisi ini wajib
      // memakai kunci yang sama: yang dipulihkan ke kotak yang salah sama
      // saja dengan nggak dipulihkan, cuma tanpa ada yang kehitung `kebuang`.
      final tahap = m.bagianPasangan
          ? m.peranSensor!
          : (m.tahap == TahapPembacaan.sebelumAdjustment
                ? 'sebelum_adjustment'
                : kunciUtama);

      final kotakPembacaan = tujuan.kotak(tahap, 'pembacaan', index);

      if (kotakPembacaan.text.trim().isEmpty) {
        kotakPembacaan.text = _teksPembacaan(m);

        // Hasil kamera yang belum dicek tetap "perlu dicek" sesudah dimuat dari
        // server — di HP yang sama pun: Simpan draf online menghapus salinan HP,
        // dan tanpa ini angka kamera kembali sebagai ketikan biasa.
        _pulihkanTandaKamera(
          m,
          tujuan,
          tahap,
          'pembacaan',
          index,
          kotakPembacaan.text,
        );
      }

      final suhu = m.suhu;

      if (suhu != null) {
        final kotakSuhu = tujuan.kotak(tahap, 'suhu', index);
        if (kotakSuhu.text.trim().isEmpty) kotakSuhu.text = formatAngka(suhu);
      }
    }

    // Tanda yang dipulihkan dari baris server: kabari bilah gerbang.
    if (adaIsianDariFoto) _cekBerubah();

    return kebuang;
  }

  /// Isi GRID sensor (Enclosure) dari pembacaan yang udah tersimpan di server.
  ///
  /// Sepuluh lembar bertabel datar pulih lewat [terapkanPembacaan] sejak lama:
  /// dicocokin per titik ukur, angkanya masuk ke kolom `pembacaan`/`suhu`.
  /// Lembar Enclosure nggak punya kolom itu. Yang dipulihkan di sini SEL —
  /// (set point, sensor ke-N, repeat ke-M) — dan yang membedakan satu baris
  /// dari yang lain justru `sensor_ke` plus `peran_sensor`.
  ///
  /// Tanpa ini, teknisi yang lembarnya dikembalikan admin dapat grid KOSONG dan
  /// ngetik ulang 9 termokopel x 5 repeat x tiap set point — 180 sel buat sesi
  /// Inkubator 4 set point, termasuk angka yang udah bener. Bahayanya bukan
  /// capeknya: yang kekirim balik ke admin cuma sisa yang sempat diketik ulang,
  /// dan sel yang kelewat nggak ninggalin jejak apa pun.
  ///
  /// **Peran yang nggak dikenal DIBUANG, bukan ditaruh di kotak termokopel.**
  /// Grid Enclosure nggak cuma termokopel — baris Suhu Ruang duduk di tabel
  /// yang sama dengan peran yang beda. Menaruh angka yang perannya nggak
  /// dikenali ke kotak termokopel bikin dia mendarat di sel yang salah:
  /// bentuknya wajar, tempatnya salah, dan nggak ada yang bakal teriak. Lebih
  /// baik dihitung kebuang — angkanya masih ada di server, dan teknisinya
  /// diomongin.
  ///
  /// Balikin JUMLAH baris yang nggak ketemu selnya, ikut dijumlah ke hitungan
  /// [terapkanPembacaan].
  int _terapkanDeretBernama(
    List<RawMeasurement> mentah,
    Map<String, TabelHasil> kunciBernama,
  ) {
    var kebuang = 0;
    final acuan = tabelDeretBernama.first;

    // Urutan `titik_ke` PER DERET → posisi baris. Per deret, bukan gabungan:
    // tabel Jangka Sorong menyimpan `titik_ke`-nya di rentang terpisah
    // (1.., 101.., 201..), sementara Hydrometer & Volumetric berbagi 1..n.
    final urutan = <String, List<int>>{};
    for (final m in mentah) {
      final daftar = urutan.putIfAbsent(m.peranSensor!, () => []);
      if (!daftar.contains(m.titikKe)) daftar.add(m.titikKe);
    }
    for (final daftar in urutan.values) {
      daftar.sort();
    }

    // Draft yang kepingnya lebih banyak dari baris kertas: barisnya ditambah
    // dulu, sebelum angkanya ditaruh. Tanpa ini keping ke-11 dan seterusnya
    // dihitung kebuang — angkanya masih di server, tapi lembar yang dibuka
    // ulang tidak menampilkannya, dan simpan berikutnya mengirim tanpa mereka.
    final perluBaris = urutan.values.fold<int>(
      0,
      (maks, d) => d.length > maks ? d.length : maks,
    );
    for (final t in kunciBernama.values) {
      _pastikanJumlahBaris(t, perluBaris);
    }

    _urutanTitikBernama = {
      for (final d in urutan.values) ...d,
    }.toList()..sort();

    for (final m in mentah) {
      final t = kunciBernama[m.peranSensor]!;
      final baris = barisTabel(t);

      // Baris bernominal CETAK dicocokkan per nominal; baris yang nominalnya
      // diketik teknisi (`titik_ukur: null`) per urutan — urutan yang sama
      // dengan waktu [_measurementsDeretBernama] merakitnya.
      var posisi = -1;
      if (baris.isNotEmpty &&
          baris.every((b) => b.titikDitentukan || b.petunjukNominal != null)) {
        posisi = baris.indexWhere((b) => _titikSama(b.titikUkur, m.titikUkur));
      } else {
        posisi = urutan[m.peranSensor]!.indexOf(m.titikKe);
      }

      final ts = posisi < 0 || posisi >= baris.length ? null : titikUntukBaris(baris, posisi, t);
      final index = m.pembacaanKe - 1;

      if (ts == null || index < 0 || index >= t.pengulangan.length) {
        kebuang++;
        continue;
      }

      // Nominal ketikan dipulihkan ke tabel ACUAN saja — cuma itu yang
      // dibaca payload (lihat [_barisIkutNominalAcuan]).
      if (identical(t, acuan) && ts.titikCtl.text.trim().isEmpty && !baris[posisi].titikDitentukan) {
        ts.titikCtl.text = formatAngka(m.titikUkur);
      }

      ts.standardId ??= m.standardId;

      final kotak = ts.kotak(t.kunciTabel, t.kolom.first.kode, index);
      if (kotak.text.trim().isEmpty) {
        kotak.text = _teksPembacaan(m);
        _pulihkanTandaKamera(
          m,
          ts,
          t.kunciTabel,
          t.kolom.first.kode,
          index,
          kotak.text,
        );
      }
    }

    _pulihkanKotakBarisBernama();

    return kebuang;
  }

  /// `spesifikasi_alat` (datar, kunci bertitik) dari sesi yang terakhir dimuat.
  Map<String, String> _spesifikasiDimuat = const {};

  /// `titik_ke` deret bernama yang terakhir dipulihkan, urut — posisi di daftar
  /// ini = posisi baris di tabel.
  List<int> _urutanTitikBernama = const [];

  /// Pulihkan kotak per baris tabel ACUAN deret bernama (No. Identitas keping
  /// Anak Timbangan) dari `spesifikasi_alat`.
  ///
  /// Server menyimpannya per `titik_ke` (`anak_timbangan.identitas.<n>`),
  /// bukan di baris mentah. Jalan dari DUA pintu — [muatDariSesi] dan
  /// [terapkanPembacaan] — karena butuh keduanya (spesifikasi DAN urutan
  /// titik), dan urutan pemanggilannya bukan janji siapa pun.
  ///
  /// Kode kotak `no_identitas` dicocokkan ke kunci simpan `identitas`
  /// (awalan `no_` dibuang); kotak yang sudah berisi tidak ditimpa.
  void _pulihkanKotakBarisBernama() {
    if (_spesifikasiDimuat.isEmpty || _urutanTitikBernama.isEmpty) return;

    final daftarTabel = tabelDeretBernama;
    if (daftarTabel.isEmpty) return;

    final t0 = daftarTabel.first;
    final baris = barisTabel(t0);

    // Bintang nominal (`anak_timbangan.bintang.<titik_ke>`) kembali menempel di
    // kotak Nominal keping itu — persis seperti waktu diketik (`20*`).
    for (var pos = 0; pos < _urutanTitikBernama.length && pos < baris.length; pos++) {
      final titikKe = _urutanTitikBernama[pos];
      final berbintang = _spesifikasiDimuat.entries.any(
        (e) =>
            e.key.endsWith('.bintang.$titikKe') &&
            const {'true', '1'}.contains(e.value.trim().toLowerCase()),
      );
      if (!berbintang) continue;

      final ctl = titikUntukBaris(baris, pos, t0)?.titikCtl;
      final teksNominal = ctl?.text.trim() ?? '';
      if (ctl != null && teksNominal.isNotEmpty && !teksNominal.endsWith('*')) {
        ctl.text = '$teksNominal*';
      }
    }

    for (final f in t0.kolomBaris) {
      if (f.kode == 'no_probe') continue;

      final nama = f.kode.startsWith('no_') ? f.kode.substring(3) : f.kode;

      for (var pos = 0; pos < _urutanTitikBernama.length && pos < baris.length; pos++) {
        final titikKe = _urutanTitikBernama[pos];
        String? nilai;

        for (final e in _spesifikasiDimuat.entries) {
          if (e.key.endsWith('.$nama.$titikKe') ||
              e.key.endsWith('.${f.kode}.$titikKe')) {
            nilai = e.value;
            break;
          }
        }

        if (nilai == null) continue;

        final ctl = titikUntukBaris(baris, pos, t0)
            ?.kotakBarisCtl(t0.kunciTabel, f.kode);
        if (ctl != null && ctl.text.trim().isEmpty) ctl.text = nilai;
      }
    }
  }

  int _terapkanGrid(List<RawMeasurement> mentah) {
    final g = grid;

    // Lembar yang lagi kepasang nggak ber-grid, tapi barisnya ber-peran: nggak
    // ada tempat yang jujur buat naruhnya. Kejadian kalau layarnya kebuka
    // dengan profil yang beda dari sesinya — dan kalau itu kejadian, seluruh
    // lembarnya emang salah, jadi diam bukan pilihan.
    if (g == null) return mentah.length;

    var kebuang = 0;

    // Dikelompokin per SET POINT dulu. Nilainya bolak-balik lewat JSON dan
    // `decimal(20,8)`, jadi dicocokin dengan toleransi yang sama kayak
    // [_titikTerdekat] — bukan `==`.
    final perTitik = <double, List<RawMeasurement>>{};

    for (final m in mentah) {
      final kunci = perTitik.keys.firstWhere(
        (k) => _titikSama(k, m.titikUkur),
        orElse: () => m.titikUkur,
      );
      (perTitik[kunci] ??= []).add(m);
    }

    final urut = perTitik.keys.toList()..sort();

    for (final titikUkur in urut) {
      final baris = perTitik[titikUkur]!
        // Termokopel duluan dan urut nomor, biar baris kosong bawaan layar
        // kepakai berurutan. Nomornya sendiri yang nentuin koreksi & Sensor
        // Acuan — bukan posisinya — tapi grid yang urutannya acak bikin
        // teknisi susah nyocokin sama kertas yang lagi dia pegang.
        ..sort((a, b) {
          final peran =
              _urutanPeran(a.peranSensor) - _urutanPeran(b.peranSensor);
          if (peran != 0) return peran;
          final no = (a.sensorKe ?? 0) - (b.sensorKe ?? 0);
          return no != 0 ? no : a.pembacaanKe - b.pembacaanKe;
        });

      for (final m in baris) {
        if (!_taruhSelGrid(g, titikUkur, m)) kebuang++;
      }
    }

    // Kotak teksnya udah keisi, tapi `pembacaan`/`nilai` di baliknya belum —
    // dan itu yang dibaca `sensorTerisi`, lencana Sensor Acuan, dan daftar
    // peringatan pra-kirim. Tanpa ini teknisi ngeliat grid penuh angka sambil
    // diomongin "belum ada termokopel yang diisi" sampai dia ngetuk satu sel.
    g.bacaUlang();

    return kebuang;
  }

  /// Termokopel dulu (0), baris deret belakangan (1).
  static int _urutanPeran(String? peran) => peran == 'termokopel' ? 0 : 1;

  /// Set point buat [titikUkur] — yang udah ada, yang masih kosong, atau baru.
  SetPointGridState _setPointUntuk(GridSensorState g, double titikUkur) {
    for (final sp in g.setPoint) {
      final t = sp.titikUkur;
      if (t != null && _titikSama(t, titikUkur)) return sp;
    }

    // Set point kosong bawaan layar dipakai ulang — bukan ditinggal jadi baris
    // hampa di atas hasil pemulihan.
    for (final sp in g.setPoint) {
      if (sp.kosongSemua) {
        sp.titikCtl.text = formatAngka(titikUkur);
        return sp;
      }
    }

    g.tambahSetPoint();
    final sp = g.setPoint.last;
    sp.titikCtl.text = formatAngka(titikUkur);
    return sp;
  }

  /// Taruh satu baris mentah ke selnya. `false` = nggak ketemu tempatnya.
  ///
  /// Set point-nya dibikin BELAKANGAN, cuma kalau barisnya beneran mendarat.
  /// Kalau dibikin di depan, satu baris yang ujungnya kebuang meninggalkan set
  /// point kosong berlabel "30 °C" yang ikut kekirim ke server dan bikin
  /// peringatan "belum ada termokopel yang diisi" — kebisingan yang dilahirkan
  /// pemulihan itu sendiri, di layar yang justru sedang dipakai membetulkan.
  ///
  /// [_setPointUntuk] aman dipanggil berkali-kali: panggilan kedua ketemu set
  /// point yang sama lewat nilai titiknya.
  bool _taruhSelGrid(GridSensorState g, double titikUkur, RawMeasurement m) {
    // `pembacaan_ke` dari server 1-based; kotaknya 0-based.
    final index = m.pembacaanKe - 1;

    // Diadu ke bentuknya, bukan ke panjang kotak satu baris — dua-duanya
    // dibangun dari `bentuk.pengulangan`, jadi angkanya sama persis, dan yang
    // ini kebaca tanpa perlu bikin barisnya dulu.
    if (index < 0 || index >= g.bentuk.pengulangan.length) return false;

    if (m.peranSensor == 'termokopel') {
      final no = m.sensorKe;

      // Termokopel tanpa nomor nggak bisa ditaruh: nomornya yang nentuin
      // koreksi mana yang dipakai, jadi nebak posisinya = nebak koreksinya.
      if (no == null) return false;

      final baris = _barisSensorUntuk(_setPointUntuk(g, titikUkur), no);

      if (_isiKalauKosong(baris.pembacaanCtl[index], m.pembacaan)) {
        _pulihkanTandaKameraGrid(
          m,
          index,
          baris.pembacaanCtl[index],
          baris.dariFoto,
          baris.cek,
          baris.bacaanMesin,
        );

        // Baris server hanya membawa `sensor_ke`: nomor termokopel dari foto
        // tidak bisa dibedakan dari ketikan. Kalau salah satu pembacaannya
        // hasil kamera yang belum dicek, nomornya ikut ditandai — nomor yang
        // salah baca memindahkan SELURUH baris ke termokopel lain.
        if (m.dariKameraBelumDicek && !baris.noDariFoto) {
          baris.noDariFoto = true;
          baris.cek.tandai(BarisSensorState.kunciNoCek, baris.noCtl.text);
        }
      }

      // Kanal recorder ikut pulih. Tanpa ini sesi Recorder yang dikembalikan
      // bikin teknisi diteriakin "Channel wajib diisi" buat baris yang udah dia
      // isi bener — dan kalau dia ngetik ulang salah, koreksi kanal lain yang
      // kepakai tanpa satu pun error.
      final kanal = m.channel;

      if (kanal != null && baris.channelCtl.text.trim().isEmpty) {
        baris.channelCtl.text = '$kanal';
      }

      return true;
    }

    // Peran yang HP versi ini belum kenal dibuang. Lihat docblock
    // [_terapkanGrid] soal kenapa, bukan ditaruh di kotak terdekat.
    if (m.peranSensor != 'indikator' && m.peranSensor != 'suhu_ruang') {
      return false;
    }

    final sp = _setPointUntuk(g, titikUkur);
    final deret = m.peranSensor == 'indikator' ? sp.indikator : sp.suhuRuang;

    if (_isiKalauKosong(deret.ctl[index], m.pembacaan)) {
      _pulihkanTandaKameraGrid(
        m,
        index,
        deret.ctl[index],
        deret.dariFoto,
        deret.cek,
        deret.bacaanMesin,
      );
    }

    return true;
  }

  /// Teks kotak untuk pembacaan [m] dari server: teks asli (`25,50`) bila ada
  /// dan nilainya sama dengan angka tersimpan, selain itu angka dirapikan.
  static String _teksPembacaan(RawMeasurement m) {
    final t = m.pembacaanTeks;
    if (t != null) {
      final n = parseAngka(t);
      if (n != null && (n - m.pembacaan).abs() < 1e-9) return t;
    }

    return formatAngka(m.pembacaan);
  }

  /// Pulihkan tanda "perlu dicek" sebuah sel TABEL dari baris server
  /// ([RawMeasurement.dariKameraBelumDicek]): sel ditandai di gerbang, tebakan
  /// mesinnya dipasang lagi (supaya simpan berikutnya tetap membawa `ocr[]`),
  /// dan lembar tercatat berisi hasil kamera (`input_method: ocr`).
  void _pulihkanTandaKamera(
    RawMeasurement m,
    TitikState state,
    String tahap,
    String kolom,
    int index,
    String teks,
  ) {
    if (!m.dariKameraBelumDicek) return;

    final kunci = kunciSel(state.titikUkur, tahap, kolom, index);
    _tandai(kunci, _kunciGerbang(state, tahap, kolom, index), true, teks);
    bacaanMesinSel[kunci] = BacaanMesin(
      teksMentah: m.ocrRawText!,
      keyakinan: m.ocrConfidence,
    );
    adaIsianDariFoto = true;
  }

  /// Idem untuk sel GRID (termokopel / indikator / suhu ruang).
  void _pulihkanTandaKameraGrid(
    RawMeasurement m,
    int index,
    TextEditingController kotak,
    Set<int> dariFoto,
    CatatanCek cek,
    Map<int, BacaanMesin> bacaanMesin,
  ) {
    if (!m.dariKameraBelumDicek) return;

    dariFoto.add(index);
    cek.tandai('$index', kotak.text);
    bacaanMesin[index] = BacaanMesin(
      teksMentah: m.ocrRawText!,
      keyakinan: m.ocrConfidence,
    );
    adaIsianDariFoto = true;
  }

  /// Baris termokopel bernomor [no] — yang udah ada, yang masih kosong, atau
  /// baru.
  ///
  /// Nomornya yang dicari, BUKAN posisi barisnya: sembilan termokopel yang sama
  /// dipindah ke set point berikutnya, dan urutan ngisinya bebas.
  BarisSensorState _barisSensorUntuk(SetPointGridState sp, int no) {
    for (final b in sp.sensor) {
      if (b.no == no) return b;
    }

    for (final b in sp.sensor) {
      if (b.kosongSemua) {
        b.noCtl.text = '$no';
        return b;
      }
    }

    sp.tambahSensor();
    final b = sp.sensor.last;
    b.noCtl.text = '$no';
    return b;
  }

  /// Sel yang teknisinya SUDAH ngetik nggak ditimpa — aturan yang sama dengan
  /// [terapkanPembacaan] dan [muatDariSesi]. Layar ini bisa kebuka duluan
  /// sebelum detail sesinya nyampe dari jaringan lelet, dan angka yang barusan
  /// diketik ilang di depan mata itu kerusakan yang lebih besar daripada satu
  /// sel yang nggak kepulihkan.
  static bool _isiKalauKosong(TextEditingController kotak, double nilai) {
    if (kotak.text.trim().isNotEmpty) return false;

    kotak.text = formatAngka(nilai);

    return true;
  }

  /// Cadangan buat sesi yang dikirim SEBELUM `raw_measurements.standard_id`
  /// ada: centang standarnya cuma kerekam di hasil hitung.
  ///
  /// Cuma kena titik yang berhasil dihitung — sesi draft lama yang nggak punya
  /// hasil hitung emang nggak nyimpen pilihan standarnya di mana pun, dan
  /// nggak ada yang bisa mulangin itu.
  void terapkanStandarDariHasil(Iterable<MeasurementResult> hasil) {
    for (final h in hasil) {
      final tujuan = _titikTerdekat(h.titikUkur);
      if (tujuan == null) continue;
      tujuan.standardId ??= h.standardId;
    }
  }

  /// Baris buat satu nilai titik, toleran sama beda pembulatan.
  ///
  /// Kunci [titik] itu `double`, dan angkanya datang dari dua sumber yang
  /// nggak dijamin bit-identik: bentuk lembar dari backend, dan kolom
  /// `decimal(20,8)` yang dibaca ulang dari DB. `111.193568` yang bolak-balik
  /// lewat JSON gampang meleset di digit terakhir, dan `Map` nggak peduli
  /// selisihnya sekecil apa — barisnya dianggap nggak ada, angkanya kebuang.
  /// Angka FINAL satu sel MATRIKS (Autoklaf) — label buat potongan fotonya.
  ///
  /// Alamatnya beda dari lembar bertabel: baris matriks itu BESARAN
  /// (`suhu.disk.0`), bukan titik ukur, dan penanda barisnya karangan
  /// ([MatriksHasil.kunciBarisFoto]). Makanya penerjemahannya harus lewat
  /// [_barisMatriks], persis seperti waktu angkanya ditempatkan — dua cara
  /// yang beda bikin labelnya meleset diam-diam.
  ///
  /// Balikin `null` kalau barisnya nggak ketemu, barisnya kolom jam (bukan
  /// angka ukur), atau titik waktunya nggak ada di lembar itu.
  String? labelSelMatriks(MatriksHasil m, double penanda, int titikWaktu) {
    if (!m.titikWaktu.contains(titikWaktu)) return null;

    final b = _barisMatriks(m.semuaBaris, penanda);
    if (b == null || b.tipe == 'jam') return null;

    return kotakMatriks(b.kodeData, titikWaktu).text;
  }

  /// Angka FINAL di satu sel — label buat potongan yang ditahan sejak difoto.
  ///
  /// [repeatNo] diterjemahkan jadi posisi kolom lewat [pengulangan] DI SINI,
  /// bukan di pemanggil — tanda tangannya sengaja dibikin sama dengan
  /// [terapkanHasilFotoTabel] supaya dua-duanya nggak bisa berselisih.
  ///
  /// Ditaruh di pemanggil, penerjemahannya jadi lem yang nggak diuji, dan
  /// kelas bug `repeatNo - 1` punya tempat baru buat muncul.
  ///
  /// Titiknya dicari lewat [titikBarisTabel], BUKAN `titik[...]` — jalur foto
  /// menempatkan angkanya dengan cara yang sama, dan dua cara yang beda bikin
  /// labelnya meleset diam-diam di baris yang titiknya cuma cocok dalam
  /// toleransi.
  ///
  /// Teksnya dibalikin APA ADANYA, bukan lewat `parseAngka`: yang dilatih
  /// nantinya membaca coretan jadi TULISAN, dan `25,3` yang diketik teknisi
  /// itu label yang benar — bukan `25.3` hasil bolak-balik lewat `double`.
  ///
  /// Balikin `null` kalau titiknya nggak ada atau posisinya di luar jangkauan;
  /// pemanggil yang menghitungnya sebagai "tanpa label".
  String? labelSelFoto({
    required TabelHasil tabel,
    required double titikUkur,
    required int repeatNo,
    required String fieldId,
  }) {
    final t = titikBarisTabel(tabel, titikUkur);
    if (t == null) return null;

    final posisi = tabel.pengulangan.indexOf(repeatNo);
    if (posisi < 0 || posisi >= t.jumlahPengulangan) return null;

    return t.kotak(tabel.kunciTabel, fieldId, posisi).text;
  }

  /// Baris TABEL INI yang titik ukurnya [titikUkur]. `null` = nggak ada.
  ///
  /// ## Kenapa nggak lewat `titik[x]` atau [_titikTerdekat]
  ///
  /// Kunci peta [titik] itu [kunciBaris], dan di lembar BERPASANGAN isinya
  /// POSISI baris (0, 1, 2, …), bukan titik ukurnya — dua deret memang berbagi
  /// satu baris. Jadi `titik[60.0]` di lembar Timer dicari di antara kunci
  /// 0.0/1.0/2.0 dan nggak pernah ketemu, sementara angka yang datang dari
  /// foto SELALU titik ukur asli (pemetanya dikasih
  /// `[for (final t in titikTabel(tabel)) t.titikUkur]`).
  ///
  /// Akibatnya diukur, bukan dikira-kira: sebelum 1 Sep 2026 tombol "FOTO
  /// TABEL INI" mengisi NOL sel di lembar Timer, Thermohygrometer,
  /// Thermocouple, dan Termometer Gelas — dan di TIDS malah melaporkan "1 sel
  /// terisi" sambil meninggalkan kotaknya kosong, karena angkanya mendarat di
  /// baris lain yang kebetulan kuncinya cocok.
  ///
  /// Dibatasi ke baris TABEL INI, bukan seluruh lembar: set point `50` ada di
  /// dua blok Thermohygrometer (50 °C dan 50 %RH), jadi pencarian se-lembar
  /// bisa menaruh angka kelembapan di baris suhu. Alasan yang sama sudah
  /// dipakai [titikTabel] waktu memberi makan pemeta fotonya.
  ///
  /// [_titikSama], bukan `==`: `double` dari server bisa pulang sebagai
  /// 1018,0000000001, dan pembulatan itu bukan baris yang berbeda.
  TitikState? titikBarisTabel(TabelHasil tabel, double titikUkur) {
    final baris = barisTabel(tabel);

    for (var i = 0; i < baris.length; i++) {
      final t = titik[kunciBaris(baris, i, tabel)];
      if (t != null && _titikSama(t.titikUkur, titikUkur)) return t;
    }

    return null;
  }

  TitikState? _titikTerdekat(double titikUkur) {
    final persis = titik[titikUkur];
    if (persis != null) return persis;

    for (final e in titik.entries) {
      if (_titikSama(e.key, titikUkur)) return e.value;
    }

    return null;
  }

  /// Cari baris lembar PASANGAN dari titik ukur + satuannya.
  ///
  /// Nggak bisa lewat [_titikTerdekat]: di lembar pasangan kunci `titik` itu
  /// POSISI baris (lihat [kunciBaris]), bukan titik ukurnya, jadi
  /// `titik[50.0]` nggak pernah ketemu dan SELURUH pembacaan sesi yang
  /// dikembalikan admin dianggap kebuang.
  ///
  /// Satuan ikut jadi kunci karena set point `50` ada di dua blok lembar
  /// Thermohygrometer — 50 °C dan 50 %RH. Tanpa satuan, angka blok kelembapan
  /// mendarat di baris suhu: bentuknya wajar, tempatnya salah.
  TitikState? _titikPasangan(double titikUkur, String? satuan) {
    TitikState? cadangan;

    for (final t in titik.values) {
      if (!_titikSama(t.titikUkur, titikUkur)) continue;

      if (satuan == null || satuan.isEmpty || t.satuan == satuan) return t;

      cadangan ??= t;
    }

    // Satuannya nggak cocok sama satu pun baris — dipakai yang titiknya sama.
    // Sesi lama bisa tersimpan sebelum kolom satuan per baris ada, dan angka
    // yang mendarat di baris yang benar TAPI satuannya nggak kecatat lebih
    // baik daripada angka yang hilang.
    return cadangan;
  }

  /// Cari baris TIDS buat set point tersimpan [titikUkur] — dan tulis balik
  /// angkanya ke kotak `Setpoint`-nya.
  ///
  /// ## Kenapa [_titikTerdekat] nggak bisa dipakai
  ///
  /// Di lembar TIDS kunci `titik` itu NOMOR BARIS (1..7): kertasnya mencetak
  /// tujuh baris `Setpoint` kosong, jadi bentuk lembar dari server memang
  /// nggak punya angka buat dikunci. Yang DIKIRIM waktu sesinya disimpan
  /// [TitikState.titikUkurEfektif] — angka yang diketik teknisi, mis. `121,5`.
  ///
  /// Dua sisi itu nggak ketemu. `titik[121.5]` nggak ada, `_titikTerdekat`
  /// pulang null, dan tiap baris kehitung `kebuang`: teknisi yang membuka lagi
  /// draf TIDS-nya — atau lembar yang dikembalikan admin buat dibetulkan —
  /// dapat tabel KOSONG, dan yang dia kirim balik cuma sisa yang sempat
  /// diketik ulang dari kertas. Kelas kerusakan yang sama persis dengan yang
  /// ditutup [terapkanPembacaan] sendiri, cuma di lembar yang lolos karena
  /// barisnya nggak punya identitas angka.
  ///
  /// ## Aturannya, dan kenapa urutannya begitu
  ///
  ///  1. Baris yang kotak `Setpoint`-nya SUDAH berisi angka yang sama →
  ///     itu barisnya. Ini yang bikin lima pembacaan satu set point mendarat
  ///     di baris yang sama, bukan memakan lima baris.
  ///  2. Belum ada → baris pertama yang kotaknya masih kosong, dan angkanya
  ///     ditulis ke situ. Kotaknya diisi DULUAN, sebelum sel pembacaannya —
  ///     baris tanpa set point nggak ikut dikirim ([TitikState.siapKirim]),
  ///     jadi urutan terbalik memulihkan angka ke baris yang langsung dibuang
  ///     lagi waktu disimpan.
  ///  3. Kehabisan baris kosong → null, dan pemanggilnya menghitungnya
  ///     `kebuang`. Sengaja nggak menambah baris: tujuh baris itu bentuk
  ///     kertasnya, dan diam-diam menumbuhkannya menyembunyikan bahwa data
  ///     tersimpannya nggak muat.
  ///
  /// Lembar yang SEMUA barisnya ber-set point tetap pulang null di baris
  /// pertama loop — sembilan belas lembar lain nggak berubah perilakunya.
  TitikState? _titikBelumDitentukan(double titikUkur) {
    TitikState? kosong;

    for (final t in titik.values) {
      // Baris bernominal-server (kotak nominal cuma kosong awal) punya
      // identitas sendiri; jangan dijadikan tempat nominal asing.
      if (t.titikDitentukan || t.petunjukNominal != null) continue;

      final terisi = parseAngka(t.titikCtl.text);

      if (terisi != null) {
        if (_titikSama(terisi, titikUkur)) return t;

        continue;
      }

      kosong ??= t;
    }

    if (kosong == null) return null;

    kosong.titikCtl.text = formatAngka(titikUkur);

    return kosong;
  }

  /// Sama kayak [_titikTerdekat], tapi balikin KUNCI-nya.
  ///
  /// Kuncinya nggak selalu sama dengan nilai titiknya: tabel yang titiknya
  /// kembar (matriks Autoklaf — delapan baris besaran dengan `titik_ukur` nol
  /// semua) dikunci pakai INDEKS baris. Penanda sel dibangun dari kunci itu,
  /// jadi yang dicari di sini kuncinya.
  double? _kunciTitikTerdekat(double titikUkur) {
    if (titik.containsKey(titikUkur)) return titikUkur;

    for (final k in titik.keys) {
      if (_titikSama(k, titikUkur)) return k;
    }

    return null;
  }

  /// Dua nilai titik ukur menunjuk baris yang sama?
  ///
  /// Toleransinya RELATIF, bukan absolut: titiknya berkisar dari 1,412 sampai
  /// 12880, jadi satu ambang tetap bakal kelewat longgar di ujung bawah dan
  /// kelewat ketat di ujung atas.
  static bool _titikSama(double a, double b) =>
      (a - b).abs() <= math.max(a.abs(), b.abs()) * 1e-6;

  /// Tempel balik salinan dari [salinIsianTitik] sesudah bentuk lembar diganti.
  ///
  /// Balikin JUMLAH TITIK yang isinya kebuang karena barisnya udah nggak ada di
  /// bentuk yang baru. Angka itu WAJIB dipakai buat ngasih tau teknisi — isian
  /// kalibrasi yang ilang diam-diam jauh lebih bahaya daripada formulir yang
  /// bentuknya salah, karena nggak ada yang tau angkanya pernah ada.
  ///
  /// Kasus nyatanya: lembar generik Conductivity punya baris `1412 µS/cm` DAN
  /// `1,412 mS/cm`; begitu alatnya dipilih, cuma satu yang tersisa.
  int tempelIsianTitik(Map<double, Map<String, String>> dari) {
    var kebuang = 0;

    for (final e in dari.entries) {
      final tujuan = titik[e.key];

      if (tujuan == null) {
        kebuang++;
        continue;
      }

      tujuan.tempelKotak(e.value);
    }

    return kebuang;
  }

  /// Rentang ukur / kapasitas / resolusi yang diketik teknisi, siap kirim.
  ///
  /// Kuncinya diambil dari BENTUK lembar kerja (`spesifikasi_alat.<kunci>`),
  /// bukan didaftar di sini: alat berikutnya bisa punya baris yang beda, dan
  /// daftar kedua di HP itu tempat paling gampang dua sisi jadi nggak sama.
  ///
  /// Yang kosong nggak ikut — biar `PUT` draft bertahap nggak ngosongin yang
  /// udah keisi sebelumnya.
  Map<String, dynamic> get spesifikasiAlat {
    final hasil = <String, dynamic>{};

    for (final bagian in bentuk.bagian) {
      for (final f in bagian.field) {
        if (!f.spesifikasiAlat) continue;

        final isi = teks[f.kode]?.text.trim() ?? '';
        if (isi.isEmpty) continue;

        _tanamSpesifikasi(hasil, f.kunciSpesifikasi.split('.'), isi);
      }
    }

    _tanamTabelSpesifikasi(hasil);

    return hasil;
  }

  /// Tanam satu nilai ke [induk] mengikuti [jalur] — `['eksentrisitas',
  /// 'baca', 'center']` jadi `{eksentrisitas: {baca: {center: …}}}`.
  ///
  /// ## Kenapa titik di dalam `spesifikasi_alat.*` artinya BERSARANG
  ///
  /// Di kode kolom biasa, titik artinya "kolom turunan" — read-only, diisi
  /// sistem dari alat yang dipilih, dan nggak pernah ikut payload
  /// (`FieldLembarKerja.turunan`). `spesifikasi_alat.*` sudah dikecualikan dari
  /// aturan itu sejak Refractometer: di sana titiknya PENGELOMPOKAN.
  ///
  /// Lembar Timbangan yang bikin pengelompokan itu perlu lebih dari satu
  /// tingkat. Lima bloknya dibaca backend sebagai objek bersarang
  /// (`eksentrisitas.baca.center`, `histeresis.baca1.0`), dan yang mengirimkan
  /// mereka sebagai kunci DATAR bertuliskan titik bakal lolos validasi tanpa
  /// error — `spesifikasi_alat` itu kolom JSON tanpa skema — lalu dibaca nol
  /// oleh kalkulatornya. Komponen Eccentricity-nya nol di setiap sesi, dan
  /// nggak ada satu pun tanda di layar maupun di sertifikat.
  ///
  /// Segmen yang seluruhnya angka tetap jadi kunci teks (`"0"`, `"7"`);
  /// PHP membaca `{"0": …, "7": …}` sebagai array berindeks, jadi
  /// `count($b) >= 8` dan `$b[0]` di sisi sana tetap benar.
  ///
  /// Kalau satu jalur menabrak nilai yang sudah ada (`a.b` dan `a.b.c`
  /// dua-duanya dikirim), yang DULUAN menang dan yang belakangan dibuang —
  /// bukan bentuknya yang ditimpa. Bentuk begitu cuma bisa lahir dari lembar
  /// yang kodenya salah tulis, dan menimpa berarti kehilangan kotak yang
  /// teknisi memang isi.
  static void _tanamSpesifikasi(
    Map<String, dynamic> induk,
    List<String> jalur,
    String nilai,
  ) {
    if (jalur.isEmpty) return;

    if (jalur.length == 1) {
      induk.putIfAbsent(jalur.first, () => nilai);

      return;
    }

    final anak = induk[jalur.first];

    if (anak != null && anak is! Map<String, dynamic>) return;

    final peta = (anak as Map<String, dynamic>?) ?? <String, dynamic>{};
    induk[jalur.first] = peta;

    _tanamSpesifikasi(peta, jalur.sublist(1), nilai);
  }

  /// Tabel yang `simpan_ke`-nya nunjuk ke dalam `spesifikasi_alat` dikirim
  /// sebagai **cerminan tabelnya**, bukan sebagai titik ukur.
  ///
  /// Tabel Repeatability lembar Timbangan begitu: dua barisnya KAPASITAS
  /// (Middle & Maximum), bukan dua titik yang dikoreksi — besaran satu per
  /// sesi, jadi nggak punya `titik_ke` dan nggak bisa lewat `measurements`.
  ///
  /// Bentuk yang dikirim sengaja nggak menyebut "mid" maupun "maks":
  ///
  ///     {baris: [{titik_ukur, <kode kolom>: [nilai per ulangan]}, …]}
  ///
  /// Nama slot itu kosakata master alatnya, dan menaruhnya di layar yang
  /// menggambar dua puluh lembar berarti daftar tulis-tangan yang menyusut
  /// diam-diam tiap ada alat baru — persis pola yang dijaga docblock
  /// [LembarKerja.berpasangan]. Yang menerjemahkannya profil alat di server.
  ///
  /// Baris yang sama sekali kosong tetap ikut DI POSISINYA: urutan barislah
  /// yang menentukan mana Middle dan mana Maximum di sisi sana.
  void _tanamTabelSpesifikasi(Map<String, dynamic> hasil) {
    const awalan = 'spesifikasi_alat.';

    for (final bagian in bentuk.bagian) {
      for (final tabel in bagian.tabel) {
        final tujuan = tabel.simpanKe;

        if (tujuan == null || !tujuan.startsWith(awalan)) continue;

        final baris = barisTabel(tabel);
        final isi = <Map<String, dynamic>>[];

        for (var i = 0; i < baris.length; i++) {
          final t = titikUntukBaris(baris, i, tabel);

          isi.add({
            'titik_ukur': t?.titikUkurEfektif ?? baris[i].titikUkur,
            // Indeksnya POSISI (0-based), bukan nomor Repeat yang tercetak —
            // sama persis dengan kunci yang dipakai kotaknya waktu digambar
            // (`tahap|kolom|index`). Memakai nomor tercetak di sini bikin
            // sepuluh kotak dibaca dari kunci yang nggak pernah ada, dan yang
            // terkirim sepuluh null tanpa satu pun error.
            for (final kolom in tabel.kolom)
              kolom.kode: [
                for (var r = 0; r < tabel.pengulangan.length; r++)
                  parseAngka(
                    t?.kotak(tabel.kunciTabel, kolom.kode, r).text ?? '',
                  ),
              ],
            // Tebakan mesin per kolom, sejajar indeks sama deret nilainya.
            // Cuma ikut kalau ADA yang datang dari foto.
            for (final kolom in tabel.kolom)
              '${kolom.kode}_ocr': ?_ocrKolomSpesifikasi(t, tabel, kolom.kode),
          });
        }

        if (isi.isEmpty) continue;

        _tanamSpesifikasi(
          hasil,
          tujuan.substring(awalan.length).split('.'),
          '',
        );

        // Ditulis lewat jalur yang sama supaya kunci bersarang
        // (`a.b.keterulangan`) tetap jalan, lalu nilainya diganti — `_tanam`
        // cuma tahu teks.
        var induk = hasil;
        final jalur = tujuan.substring(awalan.length).split('.');

        for (var i = 0; i < jalur.length - 1; i++) {
          induk = induk[jalur[i]] as Map<String, dynamic>;
        }

        induk[jalur.last] = {'baris': isi};
      }
    }
  }

  /// Deret tebakan mesin buat satu kolom tabel yang disimpan ke
  /// `spesifikasi_alat` — blok keterulangan / eksentrisitas / histeresis
  /// lembar Timbangan.
  ///
  /// ## Kenapa tabel ini nggak lewat `measurements`
  ///
  /// Kamera lembar Timbangan mendarat di blok-blok ini, BUKAN di deret
  /// pembacaan. Angkanya disimpan sebagai JSON di `spesifikasi_alat`, jadi
  /// `raw_measurements.ocr_raw_text` — tempat tebakan dua puluh alat lain —
  /// nggak pernah kesentuh sama sekali.
  ///
  /// Kalau blok ini nggak ikut membawa tebakannya, seluruh lembar Timbangan
  /// hilang dari pengukuran akurasi, dan diamnya bakal kebaca sebagai
  /// "kameranya bagus di Timbangan" — padahal artinya nol data.
  ///
  /// Balik `null`, bukan deret berisi null, kalau nggak ada satu pun sel yang
  /// datang dari foto: kunci kosong bikin pembacanya mengira ada jalur kamera
  /// di kolom itu.
  List<Map<String, dynamic>?>? _ocrKolomSpesifikasi(
    TitikState? t,
    TabelHasil tabel,
    String kolom,
  ) {
    if (t == null) return null;

    // Indeksnya POSISI, sama persis dengan kunci yang dipakai deret nilainya
    // di atas. Memakai nomor Repeat tercetak bikin tebakannya dibaca dari
    // kunci yang nggak pernah ada.
    final bacaan = [
      for (var r = 0; r < tabel.pengulangan.length; r++)
        bacaanMesinSel[kunciSel(t.titikUkur, tabel.kunciTabel, kolom, r)]
            ?.toJson(),
    ];

    return bacaan.any((b) => b != null) ? bacaan : null;
  }

  /// Susun payload. **Nggak ada validasi di sini** — apa pun kondisinya, isian
  /// yang ada dikirim apa adanya. Yang nahan sertifikat terbit itu pemeriksaan
  /// admin, bukan formulirnya.
  /// Alasan koreksi yang ikut terkirim di [toSubmission] — diisi layar tepat
  /// sebelum menyimpan sesi `menunggu_approval` yang dibuka admin/super admin,
  /// lalu dikosongkan lagi supaya tidak ikut ke pratinjau berikutnya.
  String? alasanKoreksi;

  LembarKerjaSubmission toSubmission({required bool draft}) {
    // Kirim final: sel hasil kamera yang terbaca jelas dikonfirmasi otomatis
    // (jejak audit massal) supaya server (`is_verified`) dan gerbang sejalan.
    // Sel ragu tidak pernah disentuh.
    if (!draft) konfirmasiSemuaBenar((_) => true);

    // Kolom yang syarat tampilnya nggak kepenuhan dikosongin DI SINI juga,
    // bukan cuma waktu dropdown-nya diubah: draft yang dipulihkan bisa bawa
    // `room_id` dari sebelum aturan ini ada, dan teknisi yang cuma ngelanjutin
    // ngisi nggak pernah nyentuh dropdown lokasinya. Lihat
    // [bersihkanFieldTersembunyi] soal sertifikat Insitu yang kecetak nama
    // ruang lab.
    bersihkanFieldTersembunyi();

    // Urutan LEMBAR, bukan urutan angka.
    //
    // `titik` dibangun ngikut baris di `bentuk`, jadi urutan aslinya udah
    // bener; dulu di sini diurut ulang naik berdasarkan `titikUkur` dan itu
    // yang ngerusak. Backend ngasih `titik_ke` dari posisi array ini, dan
    // sertifikat nyetak barisnya per `titik_ke` — jadi urutannya mendarat
    // langsung di dokumen.
    //
    // Buat lembar yang satuannya CAMPUR, urutan angka bukan urutan lembar:
    //
    //  - varian µS/cm → 25 < 111 < 1412, titik tengah kelempar ke baris 3
    //  - varian mS/cm → 1,412 < 25 < 111, titik tengah naik ke baris 1
    //
    // Master lab-nya sendiri urut `25 µS/cm → 1412 µS/cm → 111 mS/cm`. Sesi 51
    // yang angkanya udah cocok sama master tetap kesimpen `[25, 111.193568,
    // 1412]` gara-gara ini.
    //
    // Baris yang sama sekali belum disentuh tetap ikut dikirim: backend nyimpen
    // titiknya mentah (nggak dihitung) dan itu yang bikin lembar kerja setengah
    // jadi tetap kebaca utuh sama admin — kolom mana yang kosong kelihatan,
    // bukan ilang dari tabel.
    // `siapKirim` menahan SATU hal saja: baris yang set point-nya memang belum
    // ada (tujuh baris kosong lembar TIDS). Baris bawaan yang belum disentuh
    // tetap ikut — backend menyimpan titiknya mentah, dan itu yang bikin lembar
    // setengah jadi tetap kebaca utuh sama admin.
    final kunciUtama = kunciTabelPembacaan;

    final kotakBaris = kotakBarisPembacaan;
    final bukanTitik = kunciTitikSpesifikasi;

    // Lembar yang tabelnya MENYEBUT tujuannya (`measurements[].<kunci>`) lewat
    // jalur sendiri — sejauh ini cuma Flowmeter, yang satu titiknya punya LIMA
    // deret sejajar. Lihat [tabelDeretBernama]; kosong buat dua puluh enam
    // lembar lain, dan waktu kosong jalur di bawah jalan persis seperti
    // sebelumnya.
    final deretBernama = tabelDeretBernama;

    final measurements = deretBernama.isNotEmpty
        ? _measurementsDeretBernama(deretBernama)
        : titik.entries
              .where((e) => !bukanTitik.contains(e.key) && e.value.siapKirim)
              .map((e) {
                final payload = e.value.toSubmission(
                  kunciUtama: kunciUtama,
                  kotakBaris: kotakBaris,
                );
                _lampirkanBacaanMesin(payload, e.value, kunciUtama);

                return payload;
              })
              .toList();

    // Lembar ber-GRID nggak punya `titik` sama sekali — bentuknya nggak
    // mengirim `tabel`, jadi `measurements` di atas selalu kosong. Set point-nya
    // disusun dari isian grid, dan yang benar-benar kosong dibuang di sana.
    // Lembar PASANGAN lewat jalur `measurementsGrid` yang sama dengan
    // Enclosure — bukan karena bentuknya mirip (nggak mirip sama sekali), tapi
    // karena dua-duanya butuh mengirim kunci yang `TitikLembarKerja` nggak
    // punya. Menambahkan `standar`/`uut` ke sana berarti 17 alat lain ikut
    // mengirim dua kunci kosong tiap titik.
    //
    // Titik yang sama sekali belum disentuh DIBUANG, sama seperti set point
    // grid yang kosong: backend memakai urutan `measurements` sebagai
    // `titik_ke`, jadi baris kosong di tengah bikin nomor titik sesudahnya
    // geser.
    //
    // `siapKirim` ikut menyaring DI SINI, sejajar dengan jalur datar di atas —
    // dan tanpa itu baris yang angkanya keisi tapi kotak `Setpoint`-nya kosong
    // lolos dengan set point KARANGAN. Rantainya:
    //
    //  1. `pasanganKosong` false (angkanya memang ada), jadi barisnya ikut.
    //  2. `toSubmissionPasangan()` jatuh ke cadangan `?? titikUkur` — di TIDS
    //     itu nomor barisnya (1..7).
    //  3. Penjaga `titikTanpaSetPoint` cuma jalan di `if (!draft)`, jadi
    //     SIMPAN DRAFT lewat tanpa ditahan.
    //  4. Draftnya dibuka lagi: `_titikBelumDitentukan()` menulis angka itu
    //     ke kotak `Setpoint` yang tadinya kosong.
    //  5. Sekarang kotaknya KEISI, `siapKirim` jadi true, dan penjaga di
    //     langkah 3 nggak bunyi lagi. Sertifikatnya terbit dengan set point 3
    //     buat pembacaan yang diambil di 121,5.
    //
    // Nomor baris nggak pernah boleh menyamar jadi set point; baris tanpa
    // identitas lebih baik nggak terkirim, persis seperti sembilan belas
    // lembar lain. Yang menjaga teknisi nggak kehilangan angkanya diam-diam
    // tetap `titikTanpaSetPoint`, yang MENAHAN kiriman sungguhan.
    final measurementsPasangan = bentuk.berpasangan
        ? [
            for (final t in titik.values)
              if (deretPasangan(t.parameter) case final d?)
                if (!t.pasanganKosong(d) && t.siapKirim)
                  _lampirkanBacaanMesinPasangan(t.toSubmissionPasangan(d), t, d),
          ]
        : null;

    grid?.bacaUlang();
    final measurementsGrid = grid?.payload(
      satuan: bentuk.satuanSuhu,
      // Kolom Channel cuma diisi kalau kalibratornya berkanal. Kalau merk-nya
      // belum ketahuan (standar belum dipilih), kanal yang terlanjur diketik
      // tetap dikirim — backend yang menolaknya kalau memang nggak relevan,
      // dan itu lebih jujur daripada layar diam-diam membuang angka yang
      // sudah diketik teknisi.
      pakaiChannel: true,
    );

    return LembarKerjaSubmission(
      equipmentId: alat!.id,
      clientRequestId: clientRequestId,
      simpanSebagaiDraft: draft,
      standardId: standardId,
      roomId: roomId,
      lokasi: lokasi,
      lokasiNama: kalimat('lokasi_nama'),
      tanggalKalibrasi: tanggal['tanggal_kalibrasi'],
      tanggalTerima: tanggal['tanggal_terima'],
      suhuAwal: angka('suhu_awal'),
      suhuAkhir: angka('suhu_akhir'),
      kelembabanAwal: angka('kelembaban_awal'),
      kelembabanAkhir: angka('kelembaban_akhir'),
      // Cuma Gas Detector yang lembarnya punya dua kolom ini; alat lain nggak
      // punya kotaknya, `angka()` balikin null, dan kuncinya nggak kekirim.
      // Buat Gas Detector dua angka ini nentuin komponen suhu & tekanan di
      // budget-nya — kalau kelewat, U95-nya keluar terlalu kecil tanpa satu
      // pun error.
      tekananAwal: angka('tekanan_awal'),
      tekananAkhir: angka('tekanan_akhir'),
      // Dua-duanya nentuin ANGKA, bukan catatan: mode nentuin arah
      // perhitungan koreksi (kolom Standard & UUT bertukar sisi), tipe sensor
      // nentuin tabel koreksi kalibrator mana yang dibaca. Kalau kelewat,
      // backend nolak ngitung seluruh titiknya — bukan ngeluarin angka yang
      // salah diam-diam.
      //
      // `mode_kalibrasi` cuma dipunyai TITS. `tipe_sensor` dipunyai TITS DAN
      // Enclosure — dikirim dari sini buat dua-duanya, jadi lembar Enclosure
      // nggak perlu jalur simpan sendiri. Lembar yang nggak punya kolomnya
      // ngirim null, dan backend memang nerima itu.
      modeKalibrasi: kalimat('mode_kalibrasi'),
      tipeSensor: kalimat('tipe_sensor'),
      alatBantu: kalimat('alat_bantu'),
      tipePencelupan: kalimat('tipe_pencelupan'),
      // Tiga kotak terpisah (`titik_es.0`..`.2`), bukan satu kotak berkoma:
      // yang dibaca server rentangnya, dan rentang dari teks berkoma berarti
      // satu typo memisahkan angka jadi dua nilai tanpa ada yang sadar.
      titikEs: [for (var i = 1; i <= 3; i++) angka('titik_es_$i')],
      catatanTeknisi: kalimat('catatan_teknisi'),
      thermohygroStandardId: thermohygroStandardId,
      alatModel: kalimat('alat_model'),
      alatSerialNumber: kalimat('alat_serial_number'),
      alatMerk: kalimat('alat_merk'),
      pemilikNama: kalimat('pemilik_nama'),
      pemilikAlamat: kalimat('pemilik_alamat'),
      equipmentSatuan: satuanBisaDipilih ? satuan : null,
      spesifikasiAlat: spesifikasiAlat,
      standarDicek: usageCheck.values
          .where((u) => u.adaIsian)
          .map((u) => u.toSubmission())
          .toList(),
      measurements: measurements,
      measurementsGrid: measurementsGrid ?? measurementsPasangan,
      inputMethod: adaBacaanKamera ? MetodeInput.ocr : MetodeInput.manual,
      alasanKoreksi: alasanKoreksi,
      titikSesi: _payloadTitikSesi(),
      cekBacaan: ringkasanCekBacaan(),
    );
  }

  /// Ringkasan buat layar konfirmasi sebelum kirim — satu baris per larutan
  /// standar, urutannya sama kayak tabelnya.
  ///
  /// Yang dirata-rata cuma tahap **After adjustment**: itu yang jadi Unit Under
  /// Test di sertifikat. As-found (Before) sengaja nggak ikut biar angka yang
  /// dilihat teknisi di sini sama dengan yang nanti kecetak.
  List<RingkasanTitik> ringkasanKirim() => [
    for (final t in titikUrut)
      () {
        // Kunci yang sama dengan yang dirakit [TitikState.toSubmission] —
        // ringkasan yang membaca kotak lain bilang "0 dari 5 terisi" di lembar
        // yang penuh, atau lebih buruk, "5 dari 5" di lembar yang isinya nggak
        // ikut terkirim.
        final isi = [
          for (var i = 0; i < t.jumlahPengulangan; i++)
            parseAngka(t.kotak(kunciTabelPembacaan, 'pembacaan', i).text),
        ].whereType<double>().toList();

        return RingkasanTitik(
          label: t.label,
          satuan: t.satuan,
          terisi: isi.length,
          total: t.jumlahPengulangan,
          // Alat yang resolusinya beda per titik (Turbidimeter) ngirim
          // `desimal` sendiri per baris; yang nggak ngirim itu alat resolusi
          // seragam, dan yang bener dipakai resolusi alatnya.
          //
          // Dulu di sini angkanya dipatok 2, waktu tiga alat pertama
          // resolusinya 0,01 semua. Refractometer resolusinya 0,0001, dan
          // pematokan itu bikin `1,3362` tampil `1,34` — teknisi mbandingin ke
          // kertas, ketemu angka yang beda, padahal isiannya bener.
          desimal: t.desimal ?? desimalDariResolusi(alat?.resolusi) ?? 2,
          rataRata: isi.isEmpty
              ? null
              : isi.reduce((a, b) => a + b) / isi.length,
        );
      }(),
  ];

  /// Titik diurut naik (4 / 7 / 10,01) — urutan yang sama dipakai parser OCR
  /// waktu misahin kolom, dan urutan yang dikirim ke backend.
  List<TitikState> get titikUrut =>
      titik.values.toList()..sort((a, b) => a.titikUkur.compareTo(b.titikUkur));

  /// Titik milik SATU tabel, urut nilai — bukan seluruh titik lembar.
  ///
  /// Bedanya baru kelihatan di alat yang punya lebih dari satu tabel dengan
  /// titik yang beda-beda. Spectrophotometer punya TIGA (Holmium 10 titik nm,
  /// Didynium 9 titik nm, %T 5 titik): [titikUrut] ngasih 24 titik campur dua
  /// satuan, jadi foto satu tabel dikasih tahu "harap 24 kolom" dan angkanya
  /// diadu ke nilai standar milik tabel lain.
  ///
  /// Alat satu-tabel lewat sini juga dan hasilnya sama persis kayak dulu.
  List<TitikState> titikTabel(TabelHasil tabel) {
    final punyaTabel = {for (final b in barisTabel(tabel)) b.titikUkur};

    return [
      for (final t in titikUrut)
        if (punyaTabel.contains(t.titikUkur)) t,
    ];
  }

  /// Berapa sel yang bisa diisi satu tabel — buat pesan "x dari y sel".
  /// Dua kolom per pengulangan: pH & °C.
  int get selPerTabel =>
      titikUrut.fold(0, (jumlah, t) => jumlah + t.jumlahPengulangan * 2);

  /// Versi [selPerTabel] yang ngitung SATU tabel — dipakai pesan "x dari y sel"
  /// sesudah foto, biar angkanya nggak ngitung tabel yang nggak difoto.
  int selPerTabelIni(TabelHasil tabel) => titikTabel(
    tabel,
  ).fold(0, (jumlah, t) => jumlah + t.jumlahPengulangan * tabel.kolom.length);

  /// Tuang angka hasil pindai yang UDAH lewat layar review ke kotak isian.
  /// Balikin jumlah sel yang beneran keisi.
  ///
  /// Yang masuk ke sini bukan bacaan mentah OCR: [sel] isinya angka yang
  /// teknisi setujui di `PindaiReviewScreen`, sesudah dia mbandingin tiap sel
  /// kuning & merah sama potongan citranya. Hasil pindai itu USULAN — yang
  /// bikin dia jadi data cuma persetujuan orang.
  ///
  /// **Selnya dicari lewat titik ukur + kunci tabel + nomor Repeat, bukan
  /// urutan array.** Aturannya sama kayak kunci sel di sisi server: begitu ada
  /// satu tahap yang ngandelin urutan, angka bisa mendarat di baris sebelah
  /// tanpa satu pun error muncul. Sel yang titik ukurnya nggak ada di lembar
  /// ini DIBUANG, bukan dipaksa masuk ke baris terdekat.
  int terapkanHasilPindai(List<SelDipakaiPindai> sel) {
    var terisi = 0;

    for (final s in sel) {
      // Tabelnya diresolusi SEKALI, lalu dipakai buat dua hal yang harus
      // sejalan: cara nyari barisnya dan alamat kotaknya. Dihitung
      // sendiri-sendiri, yang satu bisa bilang "baris ke-3 blok kelembapan"
      // sementara yang lain nulis ke kunci blok suhu.
      final tabel = _tabelPindai(s.tabelId, tahap: s.tahap);

      // Server menyebut tabel (`tabel_id` terisi) tapi lembar ini tidak punya
      // tabel itu: buang selnya. Jatuh ke `_titikTerdekat` di sini sama dengan
      // menebak tabel dari `tahap`, dan itulah jalan angka tabel After masuk
      // ke Before. Fallback hanya untuk server lama yang tak mengirim id.
      if (s.tabelId.isNotEmpty && tabel == null) continue;

      final state = tabel != null
          ? titikBarisTabel(tabel, s.titikUkur)
          : _titikTerdekat(s.titikUkur);
      if (state == null) continue;

      // `repeat_no` di server 1-based, index kotak di sini 0-based —
      // diterjemahkan lewat `pengulangan` TABELNYA, bukan `repeatNo - 1`.
      //
      // Dua-duanya sama selama daftarnya `[1, 2, 3, …]`, dan semua lembar yang
      // ada sekarang memang begitu. Tapi daftarnya datang dari server, dan
      // lembar yang Repeat-nya nggak mulai dari 1 bikin tiap angka mendarat di
      // kolom sebelah — tanpa satu pun error, dengan tabel yang penuh dan wajar
      // di layar. Kelas bug yang sama sudah ditutup di `grid_sensor_state.dart`
      // lalu di [terapkanHasilFotoTabel]; ini sisa terakhirnya.
      //
      // Tabel nggak ketemu (server lama) = balik ke perilaku lama.
      final index = tabel != null
          ? tabel.pengulangan.indexOf(s.repeatNo)
          : s.repeatNo - 1;
      if (index < 0 || index >= state.jumlahPengulangan) continue;

      terisi += _isiSel(
        state,
        tabel?.kunciTabel ?? s.tahap,
        s.fieldId,
        index,
        s.nilai,
        s.perluDicek,
      );
    }

    if (terisi > 0) {
      adaIsianDariFoto = true;
      _cekBerubah();
    }

    return terisi;
  }

  /// Tabel lembar yang identitas servernya [tabelId] — versi publik
  /// [_tabelPindai] buat alur foto lembar kerja.
  TabelHasil? tabelUntukId(String tabelId, {String? tahap}) =>
      _tabelPindai(tabelId, tahap: tahap);

  /// Tuang hasil foto SATU LEMBAR (banyak tabel) yang sudah lewat review.
  /// Tiap tabel lewat [terapkanHasilFotoTabel] — penempatan sel dan tanda
  /// "bacaan mesin" persis sama dengan tombol foto per tabel.
  int terapkanHasilFotoBanyakTabel(Map<String, List<SelTabelFoto>> perTabel) {
    var terisi = 0;

    for (final e in perTabel.entries) {
      final tabel = _tabelPindai(e.key);
      if (tabel == null) continue;

      terisi += terapkanHasilFotoTabel(e.value, tabel: tabel);
    }

    return terisi;
  }

  /// Label baris ke-[barisKe] (1-based, urutan kertas = urutan server) di
  /// tabel [tabelId], buat judul baris review. `null` = tabel/baris tak ada.
  String? labelBarisFotoAsli(String tabelId, int barisKe, {String? tahap}) {
    final g = grid;
    if (g != null && tabelId == idTabelGridServer) {
      final posisi = barisKertasGrid(g.bentuk, barisKe);
      if (posisi == null) return null;

      return switch (posisi.jenis) {
        JenisBarisKertas.termokopel => 'Termokopel ${posisi.urutan}',
        JenisBarisKertas.indikator => SetPointGridState.labelIndikator,
        JenisBarisKertas.suhuRuang => SetPointGridState.labelSuhuRuang,
      };
    }

    final tabel = _tabelPindai(tabelId, tahap: tahap);
    if (tabel == null) return null;

    final baris = barisTabel(tabel);
    if (barisKe < 1 || barisKe > baris.length) return null;

    return baris[barisKe - 1].label;
  }

  /// Label field isian [kode] di bentuk lembar (mis. `suhu_awal`), atau `null`.
  String? labelFieldIsian(String kode) {
    for (final bagian in bentuk.bagian) {
      for (final f in bagian.field) {
        if (f.kode == kode) return f.label;
      }
    }

    return null;
  }

  /// Tuang hasil foto FORMULIR ASLI yang sudah lewat review.
  ///
  /// Beda dari [terapkanHasilFotoTabel]: baris dialamatkan lewat POSISI
  /// (`baris_ke` dari server, urutan kertas), BUKAN lewat titik ukur. Titik
  /// ukur cuma pembeda yang aman di lembar bertitik tetap (pH, Conductivity);
  /// di lembar bertitik ketik-sendiri (Pressure, Micrometer, TIDS, Enclosure)
  /// server mengirim `titik_ukur` 0 untuk SEMUA baris, dan pencarian lewat
  /// titik mendaratkan sebelas baris di satu kotak. Kunci kotaknya tetap
  /// [kunciBaris] — satu-satunya cara lembar ini menamai baris.
  ///
  /// Aturan lain sama dengan jalur foto per tabel: sel yang sudah terisi tidak
  /// pernah ditimpa, SEMUA yang masuk ditandai perlu dicek, dan bacaan mesin
  /// disimpan terpisah dari kotaknya.
  int terapkanHasilFotoAsli(
    List<
      ({
        String tabelId,
        String? tahap,
        int barisKe,
        int repeatNo,
        String fieldId,
        String teks,
        double? keyakinan,
      })
    >
    sel,
  ) {
    var terisi = 0;

    // Grid Enclosure: SATU lembar kertas = SATU set point. Semua sel hasil
    // satu foto mendarat di set point yang sama (yang pertama belum berisi,
    // atau yang baru). Set point yang dibuat tapi tidak menerima apa pun
    // dibuang lagi.
    final g = grid;
    if (g != null) {
      final selGrid = [
        for (final s in sel)
          if (s.tabelId == idTabelGridServer)
            (
              barisKe: s.barisKe,
              repeatNo: s.repeatNo,
              teks: s.teks,
              keyakinan: s.keyakinan,
            ),
      ];
      if (selGrid.isNotEmpty) {
        final tujuan = g.setPointUntukFoto();
        final masuk = tujuan.sp.terapkanHasilFotoPosisi(selGrid);
        if (masuk == 0 && tujuan.baru) g.hapusSetPoint(g.setPoint.length - 1);
        terisi += masuk;
      }
    }

    for (final s in sel) {
      if (g != null && s.tabelId == idTabelGridServer) continue;

      final tujuan = _tujuanFotoAsli(
        s.tabelId,
        s.barisKe,
        s.repeatNo,
        tahap: s.tahap,
      );
      if (tujuan == null) continue;

      final nilai = parseAngka(s.teks);
      if (nilai == null) continue;

      terisi += _isiSel(
        tujuan.state,
        tujuan.tabel.kunciTabel,
        s.fieldId,
        tujuan.index,
        nilai,
        true,
        teksAsli: s.teks,
        bacaanMesin: BacaanMesin(teksMentah: s.teks, keyakinan: s.keyakinan),
      );
    }

    if (terisi > 0) {
      adaIsianDariFoto = true;
      _cekBerubah();
    }

    return terisi;
  }

  /// Tempat mendarat satu alamat sel formulir asli, atau `null` kalau lembar
  /// ini tidak punya (tabelnya bukan tabel lembar — mis. grid Enclosure —,
  /// barisnya melewati jumlah baris lembar, atau Repeat-nya tidak ada).
  ({TabelHasil tabel, TitikState state, int index})? _tujuanFotoAsli(
    String tabelId,
    int barisKe,
    int repeatNo, {
    String? tahap,
  }) {
    final tabel = _tabelPindai(tabelId, tahap: tahap);
    if (tabel == null) return null;

    final baris = barisTabel(tabel);
    final i = barisKe - 1;
    if (i < 0 || i >= baris.length) return null;

    final state = titikUntukBaris(baris, i, tabel);
    if (state == null) return null;

    final index = tabel.pengulangan.indexOf(repeatNo);
    if (index < 0 || index >= state.jumlahPengulangan) return null;

    return (tabel: tabel, state: state, index: index);
  }

  /// Alamat ini punya kotak di lembar? Dipakai alur foto supaya baris yang
  /// tak punya tempat (Baris kertas melebihi baris lembar) tidak masuk review.
  bool alamatFotoAsliAda(
    String tabelId,
    int barisKe,
    int repeatNo, {
    String? tahap,
  }) {
    // Grid Enclosure (0504): alamatnya posisi kertas, bukan tabel lembar.
    final g = grid;
    if (g != null && tabelId == idTabelGridServer) {
      return barisKertasGrid(g.bentuk, barisKe) != null &&
          g.bentuk.pengulangan.contains(repeatNo);
    }

    return _tujuanFotoAsli(tabelId, barisKe, repeatNo, tahap: tahap) != null;
  }

  /// Teks nominal baris kertas [barisKe] tabel [tabelId] di lembar APA ADANYA
  /// (boleh berbintang `20*`), atau `null` kalau belum diketik / tidak ada
  /// barisnya. Untuk baris yang titiknya ditentukan backend, titik itu sendiri.
  /// Dipakai aturan nalar formulir asli (Anak Timbangan 0541): nominal blok
  /// tidak dibaca dari foto.
  String? teksNominalFotoAsli(String tabelId, int barisKe, {String? tahap}) {
    final tabel = _tabelPindai(tabelId, tahap: tahap);
    if (tabel == null) return null;

    final baris = barisTabel(tabel);
    final i = barisKe - 1;
    if (i < 0 || i >= baris.length) return null;

    final st = titikUntukBaris(baris, i, tabel);
    if (st == null) return null;
    if (st.titikDitentukan) return '${st.titikUkur}';

    final teks = st.titikCtl.text.trim();
    if (teks.isEmpty && st.petunjukNominal != null) {
      return '${st.petunjukNominal}';
    }

    return teks.isEmpty ? null : teks;
  }

  /// Lembar ini bisa menerima SETIDAKNYA satu sel dari [template]? `false` =
  /// pintu "Foto lembar kerja" tidak digambar — daripada teknisi memotret lalu
  /// mendapat nol sel. Grid Enclosure (0504) menerima lewat posisi kertas.
  bool bisaMenerimaFotoAsli(WorksheetTemplate template) => template.selAsli.any(
    (s) =>
        alamatFotoAsliAda(s.tabelId, s.barisKe, s.repeatNo, tahap: s.tahap),
  );

  /// Tuang isian Env./header hasil foto (kode → teks yang sudah direview).
  ///
  /// Kotak yang sudah ada isinya tidak ditimpa; kode yang tidak punya kotak di
  /// lembar ini dilewati (bukan dibuatkan kotak baru). Yang dikembalikan =
  /// jumlah kotak yang benar-benar terisi.
  int terapkanIsianFotoAsli(Map<String, String> perKode) {
    var terisi = 0;

    for (final e in perKode.entries) {
      final kotak = teks[e.key];
      final nilai = parseAngka(e.value);
      if (kotak == null || nilai == null) continue;
      if (kotak.text.trim().isNotEmpty) continue;

      // Teks asli, bukan angka: nol belakang koma tetap ada.
      kotak.text = e.value.trim();
      isianDariFoto.add(e.key);
      cekIsian.tandai(e.key, kotak.text);
      terisi++;
    }

    if (terisi > 0) {
      adaIsianDariFoto = true;
      _cekBerubah();
    }

    return terisi;
  }

  /// Tabel lembar yang identitas servernya [tabelId] (`grup ?? tahap` — lihat
  /// `TemplateLembarKerja::tabel`). `null` = nggak ada yang cocok.
  ///
  /// ## Kenapa nggak boleh pakai `tahap` langsung
  ///
  /// Server dan HP menamai tabel yang sama dengan cara yang beda:
  ///
  /// | lembar        | `tahap` server       | kunci kotak di HP |
  /// |---------------|----------------------|-------------------|
  /// | pH Meter      | `sesudah_adjustment` | `sesudah_adjustment` |
  /// | TIDS          | `pembacaan_uut`      | `uut`             |
  /// | Thermohygro   | `sesudah_adjustment` | `suhu_standar`, `suhu_uut`, `kelembaban_standar`, `kelembaban_uut` |
  /// | Timer         | `sesudah_adjustment` | `waktu_standar`, `waktu_uut` |
  ///
  /// Buat sembilan belas lembar yang satu tahap = satu tabel keduanya
  /// kebetulan sama, jadi menuang pakai `tahap` benar selama bertahun-tahun.
  /// Buat lima lembar BERPASANGAN dia salah dua kali sekaligus: kuncinya beda
  /// (angka mendarat di controller yang nggak digambar siapa-siapa), dan empat
  /// tabel Thermohygro punya `tahap` yang SAMA — jadi kalaupun kuncinya benar,
  /// suhu dan kelembapan bakal saling menimpa.
  ///
  /// Gagalnya diam, dan itu yang bikin dia mahal: `_isiSel` tetap balik 1
  /// karena controller barunya memang kosong, jadi teknisi dikasih tahu "x sel
  /// terisi dari foto" dan `input_method` sesinya jadi `ocr` — di atas lembar
  /// yang sebenarnya masih kosong.
  ///
  /// Dicocokin ke BENTUK lembar, bukan ke daftar nama alat: `TabelHasil` sudah
  /// tau kedua namanya, jadi lembar berikutnya yang tahapnya beda lagi ikut
  /// benar tanpa berkas ini disentuh.
  ///
  /// Nggak ketemu = pemanggilnya balik ke perilaku lama (`tahap` +
  /// [_titikTerdekat]) — respons server lama yang belum ngirim `tabel_id`, dan
  /// di lembar satu-tahap dua-duanya memang sama.
  ///
  /// **Dicocokkan lewat `tabel_id` DAN `tahap`.** Before/After 0515 satu grup
  /// (`pembacaan_standar`): server memberi tiap tabel id unik
  /// (`pembacaan_standar_{tahap}`), dan HP menurunkan id yang sama dengan aturan
  /// yang sama ([_idTabelServer]). Tidak pernah "ambil yang pertama": id yang
  /// tidak cocok persis (server lama yang masih mengirim id kembar) = null,
  /// supaya angka tidak mendarat di tabel sebelah.
  TabelHasil? _tabelPindai(String tabelId, {String? tahap}) {
    if (tabelId.isEmpty) return null;

    final semua = [for (final bagian in bentuk.bagian) ...bagian.tabel];

    for (final t in semua) {
      if (_idTabelServer(t, semua) != tabelId) continue;
      if (tahap != null && tahap.isNotEmpty && t.tahap != tahap) continue;

      return t;
    }

    return null;
  }

  /// Cermin `TemplateLembarKerja::idTabelUnik()` di API: `grup ?? tahap`,
  /// ditambah `_{tahap}` kalau lebih dari satu tabel lembar berdasar sama.
  static String _idTabelServer(TabelHasil t, List<TabelHasil> semua) {
    final dasar = t.grup ?? t.tahap;
    final kembar = semua.where((o) => (o.grup ?? o.tahap) == dasar).length > 1;

    return kembar ? '${dasar}_${t.tahap}' : dasar;
  }

  /// Baris matriks yang penanda fotonya [penanda]. `null` = bukan penanda baris
  /// mana pun di matriks ini.
  static BarisMatriks? _barisMatriks(List<BarisMatriks> baris, double penanda) {
    for (var i = 0; i < baris.length; i++) {
      if (MatriksHasil.kunciBarisFoto(i) == penanda) return baris[i];
    }

    return null;
  }

  /// Tuang hasil FOTO SATU TABEL ke kotak isian tabel itu.
  ///
  /// Bedanya dari [terapkanHasilPindai]: yang ini nggak lewat server. Fotonya
  /// dibaca di HP, dipetakan `PetaTabelFoto` lewat jangkar yang tercetak di
  /// tabelnya sendiri, dan hasilnya langsung masuk kotak — **semuanya ditandai
  /// perlu dicek**, tanpa kecuali.
  ///
  /// Nggak ada vonis hijau di jalur ini, dan itu disengaja: tanpa server nggak
  /// ada yang mengadu angkanya ke rentang titik, resolusi alat, atau sebaran
  /// antar-Repeat. Yang tersisa cuma mata teknisi, jadi tiap sel yang keisi
  /// dari foto ditandai — bukan sebagian.
  ///
  /// Sel yang sudah ada isinya nggak pernah ditimpa, sama seperti jalur lain.
  /// Nomor Repeat diterjemahkan jadi posisi kolom lewat `tabel.pengulangan`,
  /// URUT seperti kolomnya tercetak.
  ///
  /// Dulu di sini `index = repeatNo - 1`, dan itu benar cuma selama daftarnya
  /// `[1, 2, 3, …]`. Daftarnya datang dari server (`json['pengulangan']`),
  /// jadi lembar yang Repeat-nya nggak mulai dari 1 atau nggak berurutan bikin
  /// tiap angka hasil foto mendarat di kolom yang salah — tanpa satu pun
  /// error, dengan tabel yang penuh dan wajar di layar.
  ///
  /// Bentuk bug yang SAMA sudah pernah menggigit `grid_sensor_state.dart` dan
  /// diperbaiki di sana dengan `indexOf`. Yang di sini kelewat karena semua
  /// lembar yang ada sekarang kebetulan `[1, 2, 3, …]` — jadi salahnya nggak
  /// pernah kelihatan, dan bakal muncul pertama kali di lembar baru yang
  /// nggak ada hubungannya dengan foto.
  int terapkanHasilFotoTabel(
    List<SelTabelFoto> sel, {
    required TabelHasil tabel,
  }) {
    var terisi = 0;

    for (final s in sel) {
      // Tabelnya sendiri yang jadi ruang cari, bukan seluruh lembar — lihat
      // [titikBarisTabel]. Sebelum ini `_titikTerdekat`, dan itu yang bikin
      // tombol foto lima lembar berpasangan mengisi nol sel.
      final state = titikBarisTabel(tabel, s.titikUkur);
      if (state == null) continue;

      final index = tabel.pengulangan.indexOf(s.repeatNo);
      if (index < 0 || index >= state.jumlahPengulangan) continue;

      // Teksnya dibaca jadi angka DI SINI, bukan di pemetanya: yang di sana
      // cuma menjawab "tempatnya di mana", dan mencampur dua urusan itu bikin
      // aturan angka tersebar di dua tempat.
      //
      // Teks KOSONG ikut lewat sini, dan itu disengaja. `FotoReviewScreen`
      // memulangkan SELURUH sel — termasuk yang teknisi kosongkan — supaya
      // keputusan "kosong = nggak usah ditaruh" cuma ada di satu tempat, yaitu
      // baris ini. Kosong berarti **jangan taruh apa-apa**, BUKAN "hapus isi
      // kotaknya": sel yang sudah ada isinya nggak pernah disentuh jalur foto
      // (lihat `GabungTabel.nilaiBaru` di `_isiSel`), jadi mengosongkan di
      // layar review nggak bisa dan nggak boleh menghapus angka yang sudah
      // diketik teknisi sebelumnya.
      final nilai = parseAngka(s.teks);
      if (nilai == null) continue;

      terisi += _isiSel(
        state,
        tabel.kunciTabel,
        s.fieldId,
        index,
        nilai,
        true,
        teksAsli: s.teks,
        // Teks APA ADANYA, bukan `nilai` yang sudah jadi angka: yang mau diukur
        // nanti persis apa yang dilihat pengenalnya, termasuk waktu dia salah.
        bacaanMesin: BacaanMesin(teksMentah: s.teks, keyakinan: s.keyakinan),
      );
    }

    if (terisi > 0) {
      adaIsianDariFoto = true;
      _cekBerubah();
    }

    return terisi;
  }

  /// Tempelin tebakan mesin ke payload lembar BERPASANGAN (`standar_ocr` &
  /// `uut_ocr`), sejajar indeks sama deret sisinya masing-masing.
  ///
  /// ## Kenapa dua sisi dipisah
  ///
  /// Sisi standar dan sisi UUT punya tebakan yang beda, dan menukarnya bikin
  /// kolom `Correction` — selisih dua sisi itu — bergeser tanpa satu pun
  /// error. Kuncinya karena itu dibangun dari [DeretPasangan.kunciStandar] /
  /// [DeretPasangan.kunciUut], bukan dari satu kunci yang dipakai dua kali.
  ///
  /// ## Dua bentuk, ikut deret nilainya
  ///
  ///  - **Satu kolom** (ketiga alat suhu): satu tebakan per ulangan.
  ///  - **Banyak kolom** (Timer/Stopwatch): satu penunjukan ditulis di EMPAT
  ///    kotak, jadi tebakannya juga PER KOTAK — `{jam: {…}, menit: {…}, …}`.
  ///
  /// Yang menyusun empat kotak jadi satu penunjukan **server**, lewat
  /// `waktuKeMilidetik` yang sama dengan yang menyusun nilai finalnya. Kalau
  /// layar yang menyusunnya, dua sisi memakai jalan yang beda — dan begitu
  /// salah satunya berubah, yang diadu bukan lagi dua besaran yang sama.
  Map<String, dynamic> _lampirkanBacaanMesinPasangan(
    Map<String, dynamic> payload,
    TitikState state,
    DeretPasangan deret,
  ) {
    for (final (kunci, nama) in [
      (deret.kunciStandar, 'standar'),
      (deret.kunciUut, 'uut'),
    ]) {
      final kolom = deret.kolomUntuk(kunci);
      final nilai = payload[nama] as List<dynamic>;
      final bacaan = <Map<String, dynamic>?>[];

      for (var i = 0; i < nilai.length; i++) {
        // Cuma buat sel yang angkanya beneran ikut terkirim — tebakan tanpa
        // angka final nggak punya pasangan buat diadu.
        if (nilai[i] == null) {
          bacaan.add(null);

          continue;
        }

        if (kolom.length == 1) {
          bacaan.add(
            bacaanMesinSel[kunciSel(state.titikUkur, kunci, kolom.first, i)]
                ?.toJson(),
          );

          continue;
        }

        final perKotak = <String, dynamic>{};

        for (final kode in kolom) {
          final b = bacaanMesinSel[kunciSel(state.titikUkur, kunci, kode, i)];
          if (b != null) perKotak[kode] = b.toJson();
        }

        // Kosong = nggak ada satu kotak pun yang datang dari foto.
        bacaan.add(perKotak.isEmpty ? null : perKotak);
      }

      if (bacaan.any((b) => b != null)) payload['${nama}_ocr'] = bacaan;
    }

    return payload;
  }

  /// Tempelin tebakan mesin ke deret `ocr` payload, sejajar indeks sama
  /// `pembacaan`.
  ///
  /// Dua hal di sini gampang salah dan dua-duanya gagal TANPA error:
  ///
  ///  - Kuncinya dibangun dari [TitikState.titikUkur], **bukan**
  ///    `titikUkurEfektif` yang dipakai payload. Yang dipakai [_isiSel] waktu
  ///    menyimpan yang pertama, dan di lembar yang titiknya bervarian dua nilai
  ///    itu beda — memakai yang salah bikin seluruh tebakan hilang diam-diam.
  ///  - Tahapnya [kunciTabelPembacaan], bukan tabel mana pun yang kebetulan
  ///    difoto. Foto tabel As-found nggak punya padanan di `measurements[].ocr`
  ///    (server memang selalu nulis tahap itu manual), jadi dia memang harus
  ///    nggak nempel — bukan nempel di deret yang salah.
  void _lampirkanBacaanMesin(
    TitikLembarKerja payload,
    TitikState state,
    String kunciUtama,
  ) {
    for (var i = 0; i < payload.ocr.length; i++) {
      // Cuma buat sel yang angkanya beneran ikut terkirim. Tebakan buat sel
      // yang akhirnya dikosongkan teknisi nggak punya pasangan buat diadu, dan
      // server juga melewatinya — `pembacaan` null berarti barisnya nggak lahir
      // sama sekali.
      if (payload.pembacaan[i] == null) continue;

      final bacaan =
          bacaanMesinSel[kunciSel(state.titikUkur, kunciUtama, 'pembacaan', i)];

      if (bacaan != null) payload.ocr[i] = bacaan;
    }
  }

  void _tandai(
    String kunci,
    String kunciGerbang,
    bool perluDicek,
    String teks,
  ) {
    if (perluDicek) {
      selRendahKeyakinan.add(kunci);
      selKamera.add(kunciGerbang);
      cekTabel.tandai(kunciGerbang, teks);
    } else {
      selRendahKeyakinan.remove(kunci);
      selKamera.remove(kunciGerbang);
      cekTabel.lepas(kunciGerbang);
    }
  }

  /// Kunci PETA [titik] milik [state] (pencarian identitas, bukan nilai).
  double _kunciPeta(TitikState state) {
    for (final e in titik.entries) {
      if (identical(e.value, state)) return e.key;
    }

    return state.titikUkur;
  }

  /// Identitas gerbang satu sel tabel — lihat [selKamera].
  String _kunciGerbang(
    TitikState state,
    String tahap,
    String kolom,
    int index,
  ) => kunciSel(_kunciPeta(state), tahap, kolom, index);

  /// Kotak nominal baris bernominal-server mulai kosong. Begitu kamera (atau
  /// pemulihan sesi) menaruh bacaan di baris ini, nominal yang BERPASANGAN
  /// dengan bacaan itu ikut ditulis — tapi cuma kalau kotaknya masih kosong:
  /// yang sudah diketik teknisi tidak pernah ditimpa.
  void _isiNominalDariBacaan(TitikState state, double? nominal) {
    if (state.titikDitentukan || state.petunjukNominal == null) return;
    if (state.titikCtl.text.trim().isNotEmpty) return;
    final n = nominal ?? state.petunjukNominal;
    if (n == null) return;
    state.titikCtl.text = formatAngka(n);
  }

  /// Teks yang kamera taruh di tiap sel tabel (kunci gerbang). Pembeda
  /// "sel ini hasil kamera yang belum disentuh teknisi" dari "diketik
  /// teknisi" — termasuk sel yang vonisnya hijau dan tidak masuk [selKamera].
  /// Dikosongkan tiap tabel dibangun ulang (kunci baris bisa bergeser).
  final Map<String, String> _teksKameraSel = {};

  /// [teksSekarang] sel [kunci] masih persis yang ditaruh kamera dan teknisi
  /// belum menekan "Sudah saya cek" — aman diperbaiki pindai ulang.
  bool _selMasihBacaanKamera(String kunci, String teksSekarang) =>
      teksSekarang.trim().isNotEmpty &&
      _teksKameraSel[kunci] == teksSekarang &&
      !cekTabel.sudahDikonfirmasi(kunci);

  int _isiSel(
    TitikState state,
    String tahap,
    String kolom,
    int index,
    double? nilai,
    bool perluDicek, {
    BacaanMesin? bacaanMesin,
    String? teksAsli,
  }) {
    // Titik sesi NONAKTIF: pembacaannya dibekukan server. Foto/OCR tidak
    // boleh mengisi kotak kosongnya — satu-satunya pintu semua jalur foto.
    if (titikStateNonaktif(state)) return 0;

    final kotak = state.kotak(tahap, kolom, index);
    // Pembacaan dipad ke resolusi titiknya (4,60), suhu nggak.
    //
    // Titik yang nggak ngirim `desimal` sendiri (alat resolusi seragam) ikut
    // resolusi ALATNYA — aturan yang sama kayak di `ringkasanKirim`. Tanpa ini
    // Refractometer jatuh ke jalur tanpa desimal, dan pembacaannya kepotong.
    final desimal = kolom == 'pembacaan'
        ? state.desimal ?? desimalDariResolusi(alat?.resolusi)
        : null;
    // Teks asli (`25,50`) menang atas angka: nol di belakang koma ADALAH data
    // (resolusi alat), dan `double` membuangnya. Angka hanya untuk validasi.
    final asli = teksAsli?.trim();
    // Sel yang SEKARANG masih persis bacaan kamera sebelumnya (belum diubah
    // atau dikonfirmasi teknisi) boleh diperbaiki pindai ulang; yang diketik
    // teknisi tidak pernah.
    final kunciKamera = _kunciGerbang(state, tahap, kolom, index);
    final timpa = _selMasihBacaanKamera(kunciKamera, kotak.text);
    final baru = asli != null && asli.isNotEmpty
        ? GabungTabel.nilaiBaruTeks(kotak.text, asli, timpaKamera: timpa)
        : GabungTabel.nilaiBaru(
            kotak.text,
            nilai,
            desimal: desimal,
            timpaKamera: timpa,
          );
    if (baru == null) return 0;

    kotak.text = baru;
    _teksKameraSel[kunciKamera] = baru;
    _isiNominalDariBacaan(state, null);

    final kunci = kunciSel(state.titikUkur, tahap, kolom, index);

    // Sel yang vonis servernya kuning/merah ditandai; kalau pindai ulang
    // mengisinya dengan vonis bagus, tandanya dilepas.
    _tandai(
      kunci,
      _kunciGerbang(state, tahap, kolom, index),
      perluDicek,
      kotak.text,
    );

    // Disimpan TERPISAH dari kotaknya — lihat [bacaanMesinSel] soal kenapa dia
    // harus selamat waktu teknisi mengetik ulang isinya.
    if (bacaanMesin != null) bacaanMesinSel[kunci] = bacaanMesin;

    return 1;
  }

  // ------------------------------------------- gerbang "wajib dicek"

  static const _awalanTabel = 'tabel|';
  static const _awalanMatriks = 'matriks|';
  static const _awalanIsian = 'isian|';
  static const _awalanGrid = 'grid|';

  /// Semua sel hasil kamera yang ADA ISINYA, dengan statusnya. Sel kosong tidak
  /// ikut: tidak ada angka yang perlu dicek, dan sel kosong tetap kosong.
  ///
  /// Satu-satunya sumber untuk panel gerbang, tombol Kirim, ringkasan sebelum
  /// kirim, dan payload — supaya empat tempat itu tidak bisa berbeda pendapat.
  List<SelCek> daftarSelCek() {
    final hasil = <SelCek>[];

    // 1. Isian kolom (header / kondisi ruang) yang dibaca dari foto.
    for (final kode in isianDariFoto) {
      final isi = teks[kode]?.text ?? '';
      final status = cekIsian.status(kode, ditandai: true, teks: isi);
      if (status == StatusCekSel.tanpaTanda) continue;

      hasil.add(
        SelCek(
          kunci: '$_awalanIsian$kode',
          jenis: JenisSelCek.isian,
          judul: labelFieldIsian(kode) ?? kode,
          teks: isi,
          status: status,
          // Kolom isian sudah punya sasaran lompat sendiri (kodenya).
          sasaranLompat: kode,
          bagianKode: _bagianKolom(kode),
        ),
      );
    }

    // 1b. Centang standar dari foto.
    for (final id in centangDariFoto) {
      if (!(usageCheck[id]?.dipakai ?? false)) continue;
      final kode = 'standar|$id';
      final status = cekIsian.status(kode, ditandai: true, teks: 'dipakai');
      if (status == StatusCekSel.tanpaTanda) continue;
      var nama = 'Standar $id';
      for (final b in bentuk.bagian) {
        for (final r in b.baris) {
          if (r.standardId == id) nama = r.label;
        }
      }
      hasil.add(
        SelCek(
          kunci: '$_awalanIsian$kode',
          jenis: JenisSelCek.isian,
          judul: nama,
          teks: 'dipakai',
          status: status,
          sasaranLompat: 'usage_check',
          bagianKode: 'usage_check',
        ),
      );
    }

    // 2. Sel tabel biasa.
    for (final kunci in selKamera) {
      final bagian = kunci.split('|');
      final kunciPeta = bagian.length == 4 ? double.tryParse(bagian[0]) : null;
      final index = bagian.length == 4 ? int.tryParse(bagian[3]) : null;
      final state = kunciPeta == null ? null : titik[kunciPeta];

      // Sel yatim: ditandai dari foto, tapi titik petanya sudah tidak ada
      // (titik dihapus/digeser) atau kuncinya tidak terbaca. TIDAK boleh
      // dibuang diam-diam: tanpa isi yang bisa dibandingkan, statusnya
      // "perlu dicek" sampai teknisi menekan konfirmasi eksplisit. Masuk
      // `perlu_cek` di payload, jadi server juga menahannya (`tanpa_titik`).
      if (state == null || kunciPeta == null || index == null) {
        final unik = '$_awalanTabel$kunci';
        hasil.add(
          SelCek(
            kunci: unik,
            jenis: JenisSelCek.tabel,
            judul: bagian.take(3).join(' · '),
            teks: '',
            status: cekTabel.sudahDikonfirmasi(kunci)
                ? StatusCekSel.sudahDicek
                : StatusCekSel.perluCek,
            sasaranLompat: kodeLompatCek(unik),
          ),
        );
        continue;
      }

      final isi = state.teksKotakJikaAda(bagian[1], bagian[2], index) ?? '';
      final status = cekTabel.status(kunci, ditandai: true, teks: isi);
      if (status == StatusCekSel.tanpaTanda) continue;

      final tabel = _tabelDariGerbang(kunciPeta, bagian[1]);
      final unik = '$_awalanTabel$kunci';
      hasil.add(
        SelCek(
          kunci: unik,
          jenis: JenisSelCek.tabel,
          judul: _judulSelTabel(state, tabel, bagian[2]),
          nomor: index + 1,
          teks: isi,
          status: status,
          sasaranLompat: kodeLompatCek(unik),
          bagianKode: _bagianTabel(bagian[1], tabel),
          ragu:
              cekTabel.adaRagu(kunci) ||
              !selYakin(_keyakinanTabel(state, bagian[1], bagian[2], index)),
          massal: cekTabel.dikonfirmasiMassal(kunci),
        ),
      );
    }

    // 3. Sel matriks (Autoklaf).
    final bagianMx = bagianMatriks;
    for (final kunci in matriksDariFoto) {
      final pisah = kunci.lastIndexOf('#');
      final waktu = pisah <= 0
          ? null
          : int.tryParse(kunci.substring(pisah + 1));
      if (waktu == null) continue;

      final isi = matriks[kunci]?.text ?? '';
      final status = cekMatriks.status(kunci, ditandai: true, teks: isi);
      if (status == StatusCekSel.tanpaTanda) continue;

      final kodeData = kunci.substring(0, pisah);
      final baris = bagianMx?.matriks?.semuaBaris
          .where((b) => b.kodeData == kodeData)
          .firstOrNull;
      final unik = '$_awalanMatriks$kunci';
      hasil.add(
        SelCek(
          kunci: unik,
          jenis: JenisSelCek.matriks,
          judul: baris?.label ?? kodeData,
          nomor: waktu,
          teks: isi,
          status: status,
          sasaranLompat: kodeLompatCek(unik),
          bagianKode: bagianMx?.kode,
          ragu:
              cekMatriks.adaRagu(kunci) ||
              !selYakin(bacaanMesinMatriks[kunci]?.keyakinan),
          massal: cekMatriks.dikonfirmasiMassal(kunci),
        ),
      );
    }

    // 4. Grid sensor (Enclosure).
    final g = grid;
    if (g != null) {
      final bagianGrid = bentuk.bagian.where(bentuk.pemilikGrid).firstOrNull;

      for (var p = 0; p < g.setPoint.length; p++) {
        final sp = g.setPoint[p];
        // Judul sel grid = nilai set point yang diketik teknisi (data); kata
        // "Set point" / "Termokopel" disusun di lapisan tampilan lewat l10n.
        final titikSp = sp.titikCtl.text.trim();

        void deret(
          String jenisKode,
          int barisKe,
          PeranSelGrid peran,
          CatatanCek catatan,
          Set<int> dariFoto,
          List<TextEditingController> ctl,
          Map<int, BacaanMesin> mesin,
        ) {
          for (final i in dariFoto.toList()..sort()) {
            if (i < 0 || i >= ctl.length) continue;

            final isi = ctl[i].text;
            final status = catatan.status('$i', ditandai: true, teks: isi);
            if (status == StatusCekSel.tanpaTanda) continue;

            final unik = '$_awalanGrid$p|$jenisKode|$barisKe|$i';
            hasil.add(
              SelCek(
                kunci: unik,
                jenis: JenisSelCek.grid,
                judul: titikSp,
                peranGrid: peran,
                setPoint: p + 1,
                urutanBaris: peran == PeranSelGrid.termokopel ? barisKe + 1 : null,
                nomor: i < g.bentuk.pengulangan.length
                    ? g.bentuk.pengulangan[i]
                    : i + 1,
                teks: isi,
                status: status,
                sasaranLompat: kodeLompatCek(unik),
                bagianKode: bagianGrid?.kode,
                ragu: catatan.adaRagu('$i') || !selYakin(mesin[i]?.keyakinan),
                massal: catatan.dikonfirmasiMassal('$i'),
              ),
            );
          }
        }

        for (var b = 0; b < sp.sensor.length; b++) {
          final baris = sp.sensor[b];

          if (baris.noDariFoto) {
            final isi = baris.noCtl.text;
            final status = baris.cek.status(
              BarisSensorState.kunciNoCek,
              ditandai: true,
              teks: isi,
            );
            if (status != StatusCekSel.tanpaTanda) {
              final unik = '$_awalanGrid$p|t|$b|${BarisSensorState.kunciNoCek}';
              hasil.add(
                SelCek(
                  kunci: unik,
                  jenis: JenisSelCek.grid,
                  judul: titikSp,
                  peranGrid: PeranSelGrid.nomorTermokopel,
                  setPoint: p + 1,
                  urutanBaris: b + 1,
                  teks: isi,
                  status: status,
                  sasaranLompat: kodeLompatCek(unik),
                  bagianKode: bagianGrid?.kode,
                ),
              );
            }
          }

          deret(
            't',
            b,
            PeranSelGrid.termokopel,
            baris.cek,
            baris.dariFoto,
            baris.pembacaanCtl,
            baris.bacaanMesin,
          );
        }

        deret(
          'i',
          0,
          PeranSelGrid.indikator,
          sp.indikator.cek,
          sp.indikator.dariFoto,
          sp.indikator.ctl,
          sp.indikator.bacaanMesin,
        );
        deret(
          'r',
          0,
          PeranSelGrid.suhuRuang,
          sp.suhuRuang.cek,
          sp.suhuRuang.dariFoto,
          sp.suhuRuang.ctl,
          sp.suhuRuang.bacaanMesin,
        );
      }
    }

    return hasil;
  }

  /// Keyakinan bacaan mesin sel tabel (kunci bacaan = `titikUkur`, bukan kunci
  /// peta — lihat [_lampirkanBacaanMesin]). `null` = tidak diketahui.
  double? _keyakinanTabel(
    TitikState state,
    String tahap,
    String kolom,
    int index,
  ) =>
      bacaanMesinSel[kunciSel(state.titikUkur, tahap, kolom, index)]?.keyakinan;

  /// Tabel yang barisnya berkunci peta [kunciPeta] dan bertahap [tahap] —
  /// tempat sel gerbang itu sebenarnya duduk (dua tabel boleh berbagi `tahap`,
  /// tetapi tidak berbagi pasangan kunci-peta + tahap).
  TabelHasil? _tabelDariGerbang(double kunciPeta, String tahap) {
    for (final b in bentuk.bagian) {
      for (final t in b.tabel) {
        if (t.kunciTabel != tahap) continue;

        final baris = barisTabel(t);
        for (var i = 0; i < baris.length; i++) {
          if (kunciBaris(baris, i, t) == kunciPeta) return t;
        }
      }
    }

    return null;
  }

  /// Judul sel tabel di lembar pemeriksa: label baris, ditambah judul tabel
  /// bila lembarnya punya lebih dari satu tabel (baris yang sama di tabel
  /// naik dan turun harus bisa dibedakan), dan nama kolom bila bukan
  /// pembacaan. Semuanya data lembar dari server.
  String _judulSelTabel(TitikState state, TabelHasil? tabel, String kolom) {
    final bagian = <String>[state.label];

    final banyakTabel = bentuk.bagian.expand((b) => b.tabel).length > 1;
    if (banyakTabel && tabel != null && tabel.judul.trim().isNotEmpty) {
      bagian.add(tabel.judul.trim());
    }

    if (kolom != 'pembacaan') {
      final nama = tabel?.kolom.where((k) => k.kode == kolom).firstOrNull;
      bagian.add(nama?.label ?? kolom);
    }

    return bagian.join(' · ');
  }

  String? _bagianTabel(String kunciTabelSel, [TabelHasil? tabel]) {
    for (final b in bentuk.bagian) {
      if (tabel != null
          ? b.tabel.any((t) => identical(t, tabel))
          : b.tabel.any((t) => t.kunciTabel == kunciTabelSel)) {
        return b.kode;
      }
    }

    return null;
  }

  String? _bagianKolom(String kode) {
    for (final b in bentuk.bagian) {
      if (b.field.any((f) => f.kode == kode)) return b.kode;
    }

    return null;
  }

  /// Status gerbang untuk payload ([LembarKerjaSubmission.cekBacaan]); `null`
  /// kalau lembar ini tidak punya sel hasil kamera.
  Map<String, dynamic>? ringkasanCekBacaan() {
    final semua = daftarSelCek();
    if (semua.isEmpty) return null;

    return {
      'perlu_cek': [
        for (final s in semua)
          if (s.status == StatusCekSel.perluCek) s.kunci,
      ],
      'sudah_dicek': [
        for (final s in semua)
          if (s.status == StatusCekSel.sudahDicek) s.kunci,
      ],
      // Jejak audit: subset `sudah_dicek` yang dikonfirmasi lewat "Semua
      // benar" (bukan ketukan per sel).
      'sudah_dicek_massal': [
        for (final s in semua)
          if (s.status == StatusCekSel.sudahDicek && s.massal) s.kunci,
      ],
    };
  }

  /// Berapa sel hasil kamera yang BELUM dicek teknisi. Selama > 0, "Kirim
  /// final" ditahan (draf tetap boleh disimpan).
  ///
  /// Hanya sel RAGU sungguhan (pembaca sendiri ragu) yang menahan; sel yang
  /// terbaca jelas dikonfirmasi otomatis saat kirim ([toSubmission], tercatat
  /// `sudah_dicek_massal`). Keputusan pemilik 15 Des 2026: foto -> isi langsung.
  int get jumlahPerluCek => daftarSelCek()
      .where((s) => s.status == StatusCekSel.perluCek && s.ragu)
      .length;

  /// Sel yang perlu dicek sesudah [setelah] (urutan lembar, memutar ke awal);
  /// tanpa [setelah], yang pertama. `null` = semuanya sudah dicek.
  SelCek? selCekBerikutnya({String? setelah}) {
    final semua = daftarSelCek();
    if (semua.isEmpty) return null;

    final mulai = setelah == null
        ? 0
        : (semua.indexWhere((s) => s.kunci == setelah) + 1) % semua.length;

    for (var n = 0; n < semua.length; n++) {
      final sel = semua[(mulai + n) % semua.length];
      if (sel.status == StatusCekSel.perluCek && sel.ragu) return sel;
    }

    return null;
  }

  /// Teknisi menekan konfirmasi pada SATU sel ([kunciUnik] = [SelCek.kunci]).
  /// Hanya sel yang memang sedang "perlu dicek" yang berubah. Konfirmasi
  /// banyak sel sekaligus hanya lewat [konfirmasiSemuaBenar] (sel yakin).
  /// `true` = berubah.
  bool konfirmasiSelCek(String kunciUnik) {
    final sel = daftarSelCek().where((s) => s.kunci == kunciUnik).firstOrNull;
    if (sel == null || sel.status != StatusCekSel.perluCek) return false;

    if (!_catatKonfirmasi(kunciUnik, massal: false)) return false;

    _cekBerubah();

    return true;
  }

  /// Tombol "Semua benar": konfirmasi SEMUA sel hasil kamera yang masih
  /// "perlu dicek", YAKIN (bukan ragu), dan lolos [saring] (satu tabel / satu
  /// bagian). Sel ragu tidak pernah disentuh: tetap butuh ketukan atau ubahan
  /// per sel. Dicatat sebagai konfirmasi massal (`sudah_dicek_massal`).
  /// Mengembalikan jumlah sel yang berubah.
  int konfirmasiSemuaBenar(bool Function(SelCek sel) saring) {
    var n = 0;

    for (final sel in daftarSelCek()) {
      if (sel.status != StatusCekSel.perluCek || sel.ragu || !saring(sel)) {
        continue;
      }
      if (_catatKonfirmasi(sel.kunci, massal: true)) n++;
    }

    if (n > 0) _cekBerubah();

    return n;
  }

  /// Berapa sel yang akan dikonfirmasi [konfirmasiSemuaBenar] untuk [saring].
  int jumlahYakinPerluCek(bool Function(SelCek sel) saring) => daftarSelCek()
      .where((s) => s.status == StatusCekSel.perluCek && !s.ragu && saring(s))
      .length;

  /// Sel [sel] (jenis tabel) duduk di [tabel] ini? Kunci sel:
  /// `tabel|kunciPeta|tahap|kolom|index`; tabel dikenali dari tahap + baris.
  bool selDiTabel(SelCek sel, TabelHasil tabel) {
    if (sel.jenis != JenisSelCek.tabel) return false;

    final b = sel.kunci.split('|');
    if (b.length != 5 || b[2] != tabel.kunciTabel) return false;

    final kp = double.tryParse(b[1]);
    if (kp == null) return false;

    final baris = barisTabel(tabel);
    for (var i = 0; i < baris.length; i++) {
      if (kunciBaris(baris, i, tabel) == kp) return true;
    }

    return false;
  }

  /// Catat konfirmasi sel [kunciUnik] ke catatan yang tepat (tanpa memeriksa
  /// status). `false` = kunci tidak dikenal.
  bool _catatKonfirmasi(String kunciUnik, {required bool massal}) {
    if (kunciUnik.startsWith(_awalanTabel)) {
      cekTabel.konfirmasi(
        kunciUnik.substring(_awalanTabel.length),
        massal: massal,
      );
    } else if (kunciUnik.startsWith(_awalanMatriks)) {
      cekMatriks.konfirmasi(
        kunciUnik.substring(_awalanMatriks.length),
        massal: massal,
      );
    } else if (kunciUnik.startsWith(_awalanIsian)) {
      cekIsian.konfirmasi(
        kunciUnik.substring(_awalanIsian.length),
        massal: massal,
      );
    } else if (kunciUnik.startsWith(_awalanGrid)) {
      final bagian = kunciUnik.split('|');
      final g = grid;
      if (bagian.length != 5 || g == null) return false;

      final p = int.tryParse(bagian[1]);
      final b = int.tryParse(bagian[3]);
      if (p == null || b == null || p < 0 || p >= g.setPoint.length) {
        return false;
      }

      final sp = g.setPoint[p];
      final CatatanCek? catatan = switch (bagian[2]) {
        't' => b >= 0 && b < sp.sensor.length ? sp.sensor[b].cek : null,
        'i' => sp.indikator.cek,
        'r' => sp.suhuRuang.cek,
        _ => null,
      };
      if (catatan == null) return false;

      catatan.konfirmasi(bagian[4], massal: massal);
    } else {
      return false;
    }

    return true;
  }

  /// Beri tahu pendengar (panel gerbang, tombol Kirim) bahwa status berubah.
  void _cekBerubah() {
    _perluCekTerakhir = jumlahPerluCek;
    revisiCek.value++;
  }

  /// Dipanggil tiap ketukan di kotak isian: menggeser pendengar hanya kalau
  /// jumlah sel yang masih perlu dicek benar-benar berubah.
  void segarkanCek() {
    if (selKamera.isEmpty &&
        matriksDariFoto.isEmpty &&
        isianDariFoto.isEmpty &&
        grid == null) {
      return;
    }

    final n = jumlahPerluCek;
    if (n == _perluCekTerakhir) return;

    _perluCekTerakhir = n;
    revisiCek.value++;
  }

  /// Pemantau reaktif untuk satu sel tabel, atau `null` kalau sel itu bukan
  /// hasil kamera.
  ///
  /// [kunciPeta] = kunci peta [titik] (yang dipakai widget tabel lewat
  /// [kunciBaris]), BUKAN `titikUkur`.
  PemantauCek? pemantauCekTabel(
    double kunciPeta,
    String tahap,
    String kolom,
    int index,
  ) {
    final kunci = kunciSel(kunciPeta, tahap, kolom, index);
    if (!selKamera.contains(kunci)) return null;

    final state = titik[kunciPeta];
    if (state == null) return null;

    return PemantauCek(
      controller: state.kotak(tahap, kolom, index),
      catatan: cekTabel,
      kunci: kunci,
      sasaranLompat: kodeLompatCek('$_awalanTabel$kunci'),
      keyakinan: _keyakinanTabel(state, tahap, kolom, index),
    );
  }

  /// Idem, untuk widget yang memegang [TitikState]-nya langsung (kartu per
  /// baris) dan bukan kunci petanya.
  PemantauCek? pemantauCekState(
    TitikState state,
    String tahap,
    String kolom,
    int index,
  ) => pemantauCekTabel(_kunciPeta(state), tahap, kolom, index);

  /// Idem untuk satu sel matriks.
  PemantauCek? pemantauCekMatriks(String kodeData, int titikWaktu) {
    final kunci = kunciMatriks(kodeData, titikWaktu);
    if (!matriksDariFoto.contains(kunci)) return null;

    return PemantauCek(
      controller: kotakMatriks(kodeData, titikWaktu),
      catatan: cekMatriks,
      kunci: kunci,
      sasaranLompat: kodeLompatCek('$_awalanMatriks$kunci'),
      keyakinan: bacaanMesinMatriks[kunci]?.keyakinan,
    );
  }

  /// Idem untuk satu kolom isian.
  PemantauCek? pemantauCekIsian(String kode) {
    final kotak = teks[kode];
    if (!isianDariFoto.contains(kode) || kotak == null) return null;

    return PemantauCek(
      controller: kotak,
      catatan: cekIsian,
      kunci: kode,
      sasaranLompat: kode,
    );
  }

  /// Kode lompat sel grid — format yang sama dengan [daftarSelCek].
  static String kodeLompatGrid(
    int setPoint,
    String jenisKode,
    int baris,
    Object kunciCatatan,
  ) => kodeLompatCek('$_awalanGrid$setPoint|$jenisKode|$baris|$kunciCatatan');

  /// Isi kolom yang ditandai `sumber: otomatis` di formulir. Kode-nya bertitik
  /// (`equipment.merk`), jadi nggak pernah jadi kunci payload — murni tampilan.
  /// Alat dipilih → identitas alat & pemilik keisi sendiri dari master.
  ///
  /// Kompromi yang disengaja antara dua kebutuhan yang kelihatan bertabrakan:
  ///
  /// - Data master **udah ada** waktu pelanggannya didaftarin, jadi nyuruh
  ///   teknisi ngetik ulang nama PT & alamatnya di lapangan itu kerja dobel
  ///   yang bikin salah ketik.
  /// - Tapi yang sah di dokumen kalibrasi tetap yang **dibaca teknisi dari
  ///   badan alat & surat jalan** — master diisi admin dan sering beda sama
  ///   unit fisik yang beneran datang.
  ///
  /// Jadi: keisi otomatis, TAPI tetap bisa diedit. Teknisi mulai dari data
  /// yang benar dan cuma nyentuh yang beda — bukan ngetik dari nol, bukan juga
  /// kekunci sama data master yang mungkin basi.
  ///
  /// Yang ditulis ulang cuma kolom yang **kosong** atau yang isinya masih persis
  /// seperti yang kita isi sendiri dari alat sebelumnya. Kolom yang teknisi
  /// ketik sendiri nggak pernah disentuh.
  ///
  /// Dulu aturannya cuma "isi yang kosong", dan itu bocor waktu teknisi GANTI
  /// alat: kolom yang keisi otomatis dari alat pertama ikut bertahan di lembar
  /// alat kedua. Kejadian nyatanya di HP 7 Agt 2026 — pilih Jangka Sorong,
  /// ganti ke Refractometer Atago, hasilnya Type/Model & Merk ikut alat baru
  /// (dua kolom itu kosong di Jangka Sorong) tapi Serial Number nyisa
  /// `MT-500-196-30` punya si jangka sorong. Satu blok identitas berisi dua
  /// alat berbeda, di dokumen yang justru gunanya nyatet alat mana yang
  /// dikalibrasi — dan nggak ada satu pun yang error.
  ///
  /// Nilai kosong dari alat baru **mengosongkan** kolomnya, bukan dilewat.
  /// Alat yang serial-nya belum kecatat di master mesti nampilin kotak kosong
  /// supaya teknisi ngisi dari badan alat; nyisain serial alat sebelumnya itu
  /// persis kegagalan yang bikin catatan ini ditulis.
  void isiDariAlat() {
    void isi(String kode, String? nilai) {
      final kotak = teks[kode];
      if (kotak == null) return;

      // Teknisi udah nyentuh kolom ini → berhenti, apa pun kata master.
      final sekarang = kotak.text.trim();
      if (sekarang.isNotEmpty && sekarang != _terisiDariAlat[kode]) return;

      final baru = nilai?.trim() ?? '';
      kotak.text = baru;

      if (baru.isEmpty) {
        _terisiDariAlat.remove(kode);
      } else {
        _terisiDariAlat[kode] = baru;
      }
    }

    isi('alat_model', alat?.model);
    isi('alat_serial_number', alat?.serialNumber);
    isi('alat_merk', alat?.merk);
    isi('pemilik_nama', alat?.pelangganNama);
    isi('pemilik_alamat', alat?.pelangganAlamat);

    _pilihkanSatuanDariAlat();
  }

  /// Nilai terakhir yang **kita** tulis ke tiap kolom dari master alat.
  ///
  /// Ini yang bikin [isiDariAlat] bisa mbedain "keisi otomatis dari alat
  /// sebelumnya" (boleh diperbarui) dari "diketik teknisi" (haram disentuh) —
  /// dua hal yang di `TextEditingController` kelihatan sama persis.
  final Map<String, String> _terisiDariAlat = {};

  /// Setel "7. Satuan Refracto" ke satuan yang kecatat di master alat.
  ///
  /// Alat yang didaftarin sebagai °Brix mesti kebuka sebagai °Brix, bukan
  /// balik ke bawaan formulir (n20D) dan nunggu teknisi sadar sendiri —
  /// pilihannya ngubah koefisien suhu, jadi yang kelewat nggak bikin error,
  /// cuma bikin sertifikatnya meleset.
  ///
  /// Aturannya sama persis kayak kolom teks di [isiDariAlat], dan karena alasan
  /// yang sama: pilihan yang **teknisi** buat sendiri haram disentuh, tapi yang
  /// **kita** setel sendiri waktu alat sebelumnya dipilih boleh diperbarui.
  ///
  /// Tanpa pembedaan itu, ganti dari alat n20D ke alat yang kecatat °Brix bakal
  /// ninggalin "n20D" di layar — dan satuan itu yang nentuin koefisien
  /// normalisasi suhu di backend (0,00045/°C vs 0,07/°C, beda 155 kali).
  void _pilihkanSatuanDariAlat() {
    // Pernah disetel, dan yang nyetel bukan kita → itu pilihan teknisi.
    if (_satuanPilihan != null && _satuanPilihan != _satuanDariAlat) return;

    final dariMaster = alat?.satuan.trim();
    if (dariMaster == null || dariMaster.isEmpty) return;

    for (final f in bentuk.bagian.expand((b) => b.field)) {
      if (f.kode != 'equipment.satuan') continue;

      for (final p in f.pilihan) {
        if (_satuanSama(p.nilai, dariMaster)) {
          satuan = p.nilai;
          _satuanDariAlat = p.nilai;
          return;
        }
      }
      return;
    }
  }

  /// Satuan terakhir yang **kita** setel dari master alat — pasangannya
  /// [_terisiDariAlat], buat kolom yang bukan kotak teks.
  String? _satuanDariAlat;

  /// Dua tulisan satuan ini menunjuk hal yang sama?
  ///
  /// Klausa `brix`-nya **nyontek `RefractometerProfile::satuan()` di backend**,
  /// yang nganggep ejaan apa pun yang mengandung "brix" sebagai °Brix. Bukan
  /// kerapian: labnya nulis `oBrix` di Excel, `°Brix` di lampiran akreditasi,
  /// jadi master alat bisa nyimpen salah satunya. Tanpa klausa ini yang `oBrix`
  /// nggak kecocok ke pilihan mana pun dan diam-diam jatuh ke n20D.
  static bool _satuanSama(String a, String b) {
    final x = a.toLowerCase().trim();
    final y = b.toLowerCase().trim();

    return x == y || (x.contains('brix') && y.contains('brix'));
  }

  String nilaiTurunan(
    String kode, {
    String? namaTeknisi,
    String? namaReviewer,
    String? kodeTeknisi,
  }) {
    return switch (kode) {
      'equipment.nama_alat' => alat?.namaAlat ?? '',
      'equipment.range_resolusi' => alat?.rangeResolusi ?? '',
      'equipment.model' => alat?.model ?? '',
      'equipment.serial_number' => alat?.serialNumber ?? '',
      'equipment.merk' => alat?.merk ?? '',
      'customer.nama' => alat?.pelangganNama ?? '',
      'customer.alamat' => alat?.pelangganAlamat ?? '',
      'teknisi.nama' => namaTeknisi ?? '',
      // "Technician ID" — inisial dari akun yang lagi login, dikirim backend.
      // Teknisi cuma lihat: yang kecetak di sertifikat diambil dari sesi, jadi
      // ngasih kotak isian di sini cuma bikin dua sumber yang bisa beda.
      'teknisi.kode' => kodeTeknisi ?? '',
      // "Checked by" sengaja kosong sampai admin nyetujuin — biar nggak ada
      // yang bisa ngaku-ngaku udah diperiksa.
      'reviewer.nama' => namaReviewer ?? '',
      'dimensi.volume' => _volumeEnclosure(),
      _ => '',
    };
  }

  /// Volume enclosure — DIHITUNG dari kotak dimensi, bukan diketik.
  ///
  /// Rumusnya persis masternya, dalam METER, tanpa satu pun faktor konversi:
  ///
  ///     balok    = P × L × T
  ///     silinder = π · r² · t
  ///
  /// ## Tiga hal yang sengaja BEDA dari master
  ///
  /// **1. Kosong tetap kosong.** Di master penjaganya bocor: rumusnya
  /// `IF(AND(r=0,t=0), P*L*T, "-")` dan kebalikannya, jadi waktu SEMUA kotak
  /// kosong dua-duanya kondisinya benar dan hasilnya `0`, bukan `"-"`. Di master
  /// Recorder itu beneran kejadian — blok dimensinya kosong total tapi volumenya
  /// terbaca `0 m³`. "Nol meter kubik" dan "belum diisi" itu dua hal beda, dan
  /// yang satu nggak boleh menyamar jadi yang lain.
  ///
  /// **2. Dua bentuk keisi barengan = nggak nampilin apa-apa.** Master milih
  /// diam-diam lewat urutan guard-nya. Di sini isian yang saling bertentangan
  /// nggak dijawab dengan salah satunya — teknisi yang ngisi P/L/T DAN jari-jari
  /// lagi bilang dua hal yang beda, dan nebak maksudnya bikin angka yang keluar
  /// nggak bisa ditelusuri balik ke yang dia ketik.
  ///
  /// **3. π-nya 3,14, bukan `math.pi`.** Ini niru masternya apa adanya — di sana
  /// π sel input biasa berisi 3,14, bukan fungsi `PI()`. Selisihnya ~0,05% di
  /// volume. Dipakai angka lab, bukan angka yang "lebih benar", supaya hasilnya
  /// sama dengan yang mereka hitung sendiri di kertas.
  ///
  /// Angkanya sendiri nggak masuk perhitungan ketidakpastian dan nggak kecetak
  /// di sertifikat — sudah ditelusuri dua arah di dua master, sel volumenya nol
  /// konsumen. Jadi ini murni catatan lembar kerja.
  String _volumeEnclosure() {
    double? angka(String kode) {
      final teksnya = teks[kode]?.text.trim().replaceAll(',', '.');
      if (teksnya == null || teksnya.isEmpty) return null;
      final n = double.tryParse(teksnya);

      return (n == null || n <= 0) ? null : n;
    }

    final p = angka('dimensi_panjang');
    final l = angka('dimensi_lebar');
    final t = angka('dimensi_tinggi');
    final r = angka('dimensi_jari_jari');
    final ts = angka('dimensi_tinggi_silinder');

    final balok = (p != null && l != null && t != null) ? p * l * t : null;
    final silinder = (r != null && ts != null) ? 3.14 * r * r * ts : null;

    // Dua-duanya keisi = isian saling bertentangan. Lihat catatan 2 di atas.
    if (balok != null && silinder != null) return '';

    final volume = balok ?? silinder;
    if (volume == null) return '';

    // Dipotong 4 desimal lalu nol di belakang dibuang: 0,125 tetap `0,125`,
    // bukan `0,1250`. Koma, bukan titik — ini yang dibaca teknisi, dan seluruh
    // lembar lain juga pakai koma.
    final dipotong = volume
        .toStringAsFixed(4)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');

    return dipotong.replaceAll('.', ',');
  }

  /// Kunci satu sel matriks: jalur data barisnya + nomor titik waktu.
  ///
  /// Jalur data (`suhu.disk.0`) yang dipakai, bukan index baris — supaya
  /// urutan baris di layar nggak memikul arti. Baris kegeser cuma bikin
  /// tampilannya beda urutan, bukan bikin angkanya pindah besaran.
  static String kunciMatriks(String kodeData, int titikWaktu) =>
      '$kodeData#$titikWaktu';

  TextEditingController kotakMatriks(String kodeData, int titikWaktu) =>
      matriks.putIfAbsent(
        kunciMatriks(kodeData, titikWaktu),
        () =>
            TextEditingController()..addListener(() => onIsianDiketik?.call()),
      );

  /// Tempelkan hasil foto matriks ke kotak-kotaknya. Balik berapa sel keisi.
  ///
  /// Penanda barisnya karangan ([MatriksHasil.kunciBarisFoto]) karena baris
  /// matriks itu besaran, bukan titik ukur — jadi yang menerjemahkannya balik
  /// ke `kodeData` cuma boleh method ini, dan urutan `semuaBaris` yang dipakai
  /// wajib SAMA dengan yang dipakai waktu penandanya dibikin.
  ///
  /// Dua hal yang sengaja dilewat:
  ///
  ///  - **Baris `Time`.** Isinya jam (`HH:mm:ss`), bukan hasil ukur. Dia tetap
  ///    ikut sebagai JANGKAR supaya angka yang kebetulan jatuh di barisnya
  ///    diklaim lalu dibuang di sini — bukan melayang ke baris tetangganya.
  ///  - **Kotak yang sudah ada isinya.** Angka yang sudah diketik orang
  ///    keputusan orang; foto cuma jalan pintas.
  int terapkanHasilFotoMatriks(MatriksHasil m, List<SelTabelFoto> sel) {
    final baris = m.semuaBaris;
    var terisi = 0;

    for (final s in sel) {
      if (!m.titikWaktu.contains(s.repeatNo)) continue;

      final b = _barisMatriks(baris, s.titikUkur);
      if (b == null || b.tipe == 'jam') continue;

      final nilai = double.tryParse(s.teks.trim().replaceAll(',', '.'));
      if (nilai == null) continue;

      final kotak = kotakMatriks(b.kodeData, s.repeatNo);
      if (kotak.text.trim().isNotEmpty) continue;

      kotak.text = s.teks.trim();

      final kunci = kunciMatriks(b.kodeData, s.repeatNo);
      matriksDariFoto.add(kunci);
      cekMatriks.tandai(kunci, kotak.text);
      // Teks APA ADANYA, bukan `nilai` yang sudah jadi angka.
      bacaanMesinMatriks[kunci] = BacaanMesin(
        teksMentah: s.teks,
        keyakinan: s.keyakinan,
      );
      terisi++;
    }

    if (terisi > 0) {
      adaIsianDariFoto = true;
      _cekBerubah();
    }

    return terisi;
  }

  /// Rakit blok data ukur untuk lembar bertabel matriks (Autoklaf).
  ///
  /// Angkanya ditulis ke jalur yang DITENTUKAN BACKEND (`BarisMatriks.kodeData`
  /// — `suhu.disk.0`, `tekanan.indikator_pressure`), bukan ke jalur yang
  /// dihafal layar. Bedanya kelihatan waktu formulirnya direvisi: baris yang
  /// pindah urutan di kertas cuma mengubah tampilannya, nggak mengubah besaran
  /// mana yang dikirim ke mana.
  ///
  /// Blok `suhu` dan `tekanan` cuma ikut kalau ADA ISINYA. Blok kosong yang
  /// tetap dikirim bikin backend menghitung rata-rata dari daftar null.
  ///
  /// `tekanan.uut_setting` sengaja NGGAK dikirim: di kertas angka itu ada di
  /// baris Indikator Pressure, dan backend yang mutusin — kalau kelima
  /// kolomnya sama, itu yang kepakai; kalau beda, kirimannya ditolak dengan
  /// pesan jelas. Merata-rata di layar bikin angka yang nggak pernah ditulis
  /// siapa pun ikut ke sertifikat.
  Map<String, dynamic> payloadMatriks(
    MatriksHasil m,
    TabelSatuBaris? tambahan,
  ) {
    final hasil = <String, dynamic>{};

    void tulis(String jalur, List<dynamic> nilai, {bool paksa = false}) {
      // `paksa` cuma dipakai deret `ocr`, dan alasannya bukan kenyamanan —
      // lihat komentar di pemanggilnya. Deret nilai yang kosong semua tetap
      // dibuang seperti biasa.
      if (!paksa && nilai.every((v) => v == null)) return;

      final bagian = jalur.split('.');
      dynamic wadah = hasil;

      for (var i = 0; i < bagian.length - 1; i++) {
        final kunci = bagian[i];
        final berikutnyaIndex = int.tryParse(bagian[i + 1]) != null;

        wadah = (wadah as Map<String, dynamic>).putIfAbsent(
          kunci,
          () => berikutnyaIndex ? <String, dynamic>{} : <String, dynamic>{},
        );
      }

      (wadah as Map<String, dynamic>)[bagian.last] = nilai;
    }

    // Blok `ocr` cuma ada kalau memang ada yang difoto — lembar yang seluruhnya
    // diketik tangan nggak menitip kunci kosong.
    final adaFoto = bacaanMesinMatriks.isNotEmpty;

    for (final b in m.semuaBaris) {
      if (b.kodeData.isEmpty) continue;

      final nilai = [
        for (final t in m.titikWaktu)
          _nilaiSelMatriks(b, LembarKerjaState.kunciMatriks(b.kodeData, t)),
      ];

      // Baris yang sama sekali kosong nggak dikirim — dan karena itu, deret
      // `ocr`-nya juga nggak boleh dikirim. Lihat di bawah kenapa itu penting.
      if (nilai.every((v) => v == null)) continue;

      tulis(b.kodeData, nilai);

      if (!adaFoto) continue;

      /*
       * Tebakan mesin ditulis ke jalur yang SAMA, cuma berawalan `ocr.` — jadi
       * pasangannya di server ketemu lewat jalur yang identik, bukan lewat
       * kunci datar yang harus diurai ulang.
       *
       * `paksa: true`, dan ini BUKAN kelalaian. `_ratakanWadahBernomor`
       * meratakan wadah bernomor (`suhu.disk`) jadi List **menurut urutan
       * kunci yang ada**, bukan menurut nomornya. Jadi kalau cuma Temp Disk 3
       * yang difoto sementara ketiga disknya terisi, deret `ocr` yang cuma
       * berisi satu kunci bakal mendarat di indeks 0 — dan tebakan Disk 3
       * tercatat sebagai tebakan Disk 1.
       *
       * Salah pasangan begitu nggak pernah kelihatan: angkanya wajar,
       * jumlahnya pas, dan yang bohong cuma pasangannya. Dengan `paksa`, deret
       * `ocr` punya kunci yang SAMA PERSIS dengan deret nilainya, jadi
       * dua-duanya rata jadi List dengan panjang & urutan yang sama.
       */
      tulis('ocr.${b.kodeData}', [
        for (final t in m.titikWaktu)
          bacaanMesinMatriks[LembarKerjaState.kunciMatriks(
            b.kodeData,
            t,
          )]?.toJson(),
      ], paksa: true);
    }

    if (tambahan != null && tambahan.kodeData.isNotEmpty) {
      tulis(tambahan.kodeData, [
        for (final t in tambahan.pengulangan)
          parseAngka(
            matriks[LembarKerjaState.kunciMatriks(tambahan.kodeData, t)]
                    ?.text ??
                '',
          ),
      ]);
    }

    // Dua kolom pressure yang jalur payload-nya beda dari kode kolomnya. Ditulis
    // terang di sini, bukan disembunyiin di pemetaan umum: cuma ini yang nggak
    // bisa diturunkan dari `kode_data`, dan sisanya jangan ikut-ikutan.
    const jalurField = {
      'satuan_tekanan': 'tekanan.satuan',
      'display_tekanan': 'tekanan.display',
    };

    for (final e in jalurField.entries) {
      final nilai = teks[e.key]?.text.trim();
      if (nilai == null || nilai.isEmpty) continue;
      if (!hasil.containsKey('tekanan')) continue;
      (hasil['tekanan'] as Map<String, dynamic>)[e.value.split('.').last] =
          nilai;
    }

    // `suhu.disk` di API itu daftar-di-dalam-daftar (`suhu.disk.*.*`), jadi
    // wadah bernomor yang kebentuk dari jalur `suhu.disk.0` diratakan jadi
    // List sesuai urutan nomornya.
    _ratakanWadahBernomor(hasil);

    final setPoint = parseAngka(teks['set_point']?.text ?? '');
    if (setPoint != null) hasil['set_point'] = setPoint;

    return hasil;
  }

  /// Baris `Time` dirapikan jadi `HH:MM:SS`; sisanya jadi angka.
  ///
  /// Dulu jamnya dikirim APA ADANYA, dan itu jalan buntu yang diam: backend
  /// nuntut `date_format:H:i,H:i:s`, jadi `8:30` ditolak dengan `The waktu.0
  /// field must match the format H:i` — nama kolom yang nggak ada di kertas
  /// kerja teknisi.
  ///
  /// Sekarang kotaknya sendiri udah nyisipin titik dua sambil diketik
  /// ([FormatJamLembar]), jadi normalisasi di sini perannya jaring pengaman
  /// buat draft yang terlanjur kesimpen sebelum formatter itu ada.
  ///
  /// Yang nggak bisa dirapikan dikirim apa adanya, BUKAN dibuang diam-diam:
  /// jam ngawur yang hilang sendiri bikin teknisi ngira isiannya kesimpen.
  /// Biar backend yang nolak — dan [jamMatriksNgawur] yang nahan duluan di
  /// layar dengan pesan yang nyebut kolomnya.
  dynamic _nilaiSelMatriks(BarisMatriks b, String kunci) {
    final teksSel = matriks[kunci]?.text.trim() ?? '';
    if (teksSel.isEmpty) return null;
    if (!b.jam) return parseAngka(teksSel);

    return normalisasiJam(teksSel) ?? teksSel;
  }

  /// Titik waktu ke-berapa saja yang keisi tapi bentuknya nggak kebaca.
  ///
  /// Dipakai buat nahan di layar sebelum ngirim, dengan pesan yang nyebut
  /// kolomnya — bukan `waktu.0` punya server.
  List<int> jamMatriksNgawur() {
    final bagian = bagianMatriks;
    final m = bagian?.matriks;
    if (m == null) return const [];

    final ngawur = <int>[];

    for (final b in m.semuaBaris.where((b) => b.jam)) {
      for (final t in m.titikWaktu) {
        final teksSel =
            matriks[LembarKerjaState.kunciMatriks(b.kodeData, t)]?.text
                .trim() ??
            '';
        if (teksSel.isEmpty) continue;
        if (normalisasiJam(teksSel) == null) ngawur.add(t);
      }
    }

    return ngawur;
  }

  void _ratakanWadahBernomor(Map<String, dynamic> wadah) {
    for (final kunci in wadah.keys.toList()) {
      final isi = wadah[kunci];
      if (isi is! Map<String, dynamic>) continue;

      final nomor = isi.keys.map(int.tryParse).toList();

      if (nomor.isNotEmpty && nomor.every((n) => n != null)) {
        final urut = [...isi.keys]
          ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
        wadah[kunci] = [for (final k in urut) isi[k]];
      } else {
        _ratakanWadahBernomor(isi);
      }
    }
  }

  /// Bagian yang punya tabel matriks. Null buat sembilan alat lain.
  BagianLembarKerja? get bagianMatriks {
    for (final b in bentuk.bagian) {
      if (b.matriks != null) return b;
    }
    return null;
  }

  /// Ada minimal satu sel matriks yang keisi — syarat minta pratinjau.
  ///
  /// Kepisah dari [titik] karena teknisi ngetik ke [matriks], bukan ke sana.
  /// Dipakai `titik` sebagai syarat, pratinjaunya nggak pernah kepanggil dan
  /// panel hasilnya diam terus tanpa satu pun tanda kenapa.
  bool get adaIsianMatriks =>
      matriks.values.any((c) => c.text.trim().isNotEmpty);

  /// Payload simpan lembar bermatriks: data ukur + identitas sesi.
  ///
  /// Bentuknya ngikut `POST /calibrations/autoclave` — alat, tanggal, dan
  /// kondisi lingkungan di level atas, bukan dibungkus `measurements[]`.
  /// Alat & tanggal kalibrasi wajib buat kirim; sisanya opsional, karena kolom
  /// yang belum keisi di lapangan nggak boleh nahan kiriman.
  Map<String, dynamic> payloadSimpanMatriks(
    BagianLembarKerja bagian, {
    required bool draft,
    String? alasanKoreksi,
  }) {
    final tanggalKalibrasi = tanggal['tanggal_kalibrasi'];
    final tanggalTerima = tanggal['tanggal_terima'];

    return {
      ...payloadMatriks(bagian.matriks!, bagian.tabelTambahan),
      'equipment_id': alat?.id,
      'client_request_id': clientRequestId,
      // Koreksi admin atas lembar `menunggu_approval` (min. 10 karakter).
      'alasan_koreksi': ?alasanKoreksi,
      // Draft ditandai lewat `status`, dan itu yang melonggarkan kolom wajib
      // di server. Tanpa kunci ini, draft setengah jadi ditolak 422 karena
      // `set_point` & tanggal kalibrasi belum keisi.
      if (draft) 'status': 'draft',
      // Gerbang "Tahan sampai dicek" di server (422 sel_foto_belum_dicek).
      'cek_bacaan': ?ringkasanCekBacaan(),
      if (tanggalKalibrasi != null)
        'tanggal_kalibrasi': tanggalKalibrasi.toIso8601String().substring(
          0,
          10,
        ),
      if (tanggalTerima != null)
        'tanggal_terima': tanggalTerima.toIso8601String().substring(0, 10),
      'lokasi': lokasi.name,
      if (thermohygroStandardId != null)
        'thermohygro_standard_id': thermohygroStandardId,
      if (angka('suhu_awal') != null) 'suhu_awal': angka('suhu_awal'),
      if (angka('suhu_akhir') != null) 'suhu_akhir': angka('suhu_akhir'),
      if (angka('kelembaban_awal') != null)
        'kelembaban_awal': angka('kelembaban_awal'),
      if (angka('kelembaban_akhir') != null)
        'kelembaban_akhir': angka('kelembaban_akhir'),
      if (kalimat('pemilik_nama') != null)
        'pemilik_nama': kalimat('pemilik_nama'),
      if (kalimat('pemilik_alamat') != null)
        'pemilik_alamat': kalimat('pemilik_alamat'),
      if (kalimat('alat_merk') != null) 'alat_merk': kalimat('alat_merk'),
      if (kalimat('alat_model') != null) 'alat_model': kalimat('alat_model'),
      if (kalimat('alat_serial_number') != null)
        'alat_serial_number': kalimat('alat_serial_number'),
      if (kalimat('catatan_teknisi') != null)
        'catatan_teknisi': kalimat('catatan_teknisi'),
    };
  }

  /// Isi ulang kotak matriks dari lembar mentah yang tersimpan di server
  /// (`hasil_autoclave.lembar`) — kebalikan [payloadMatriks].
  ///
  /// ## Kenapa ini ada
  ///
  /// Draft Autoklaf yang dibuka ulang dulu nampilin matriks KOSONG: Autoklaf
  /// nggak nulis `raw_measurements`, jadi [terapkanPembacaan] nggak punya apa
  /// pun buat dipulihkan. Selama simpan ulangnya `POST`, akibatnya "cuma" sesi
  /// kembar. Begitu simpan ulangnya `PUT` ke sesi yang sama, matriks kosong
  /// itu MENIMPA lembar yang tersimpan — draft yang dibuka lalu disimpan tanpa
  /// diketik ulang kehilangan seluruh angkanya.
  ///
  /// Jalurnya dibaca dari `kode_data` bentuk yang sama dengan yang dipakai
  /// [payloadMatriks], jadi dua arah ini nggak bisa beda pendapat soal sel
  /// mana nyimpen apa. Kotak yang sudah diketik nggak ditimpa — aturan yang
  /// sama dengan [muatDariSesi].
  ///
  /// Balikin jumlah sel yang terisi.
  int terapkanLembarMatriks(
    Map<String, dynamic> lembar, {
    Map<String, dynamic>? ocr,
  }) {
    final bagian = bagianMatriks;
    final m = bagian?.matriks;
    if (bagian == null || m == null) return 0;

    var terisi = 0;

    void isiDeret(String kodeData, List<int> titik, {required bool jam}) {
      final deret = _ambilJalur(lembar, kodeData);
      if (deret is! List) return;

      for (var i = 0; i < titik.length && i < deret.length; i++) {
        final nilai = deret[i];
        final teksSel = switch (nilai) {
          final num n when !jam => formatAngka(n.toDouble()),
          final String s when s.trim().isNotEmpty => s.trim(),
          _ => null,
        };
        if (teksSel == null) continue;

        final kotak = kotakMatriks(kodeData, titik[i]);
        if (kotak.text.trim().isNotEmpty) continue;
        kotak.text = teksSel;
        terisi++;
      }
    }

    for (final b in m.semuaBaris) {
      if (b.kodeData.isEmpty) continue;
      isiDeret(b.kodeData, m.titikWaktu, jam: b.jam);
    }

    final tambahan = bagian.tabelTambahan;
    if (tambahan != null && tambahan.kodeData.isNotEmpty) {
      isiDeret(tambahan.kodeData, tambahan.pengulangan, jam: false);
    }

    void isiTeks(String kode, Object? nilai) {
      final kotak = teks[kode];
      if (kotak == null || kotak.text.trim().isNotEmpty) return;
      final isi = switch (nilai) {
        final num n => formatAngka(n.toDouble()),
        final String s => s.trim(),
        _ => '',
      };
      if (isi.isNotEmpty) kotak.text = isi;
    }

    // Kembaran `jalurField` di [payloadMatriks] + set point.
    isiTeks('satuan_tekanan', _ambilJalur(lembar, 'tekanan.satuan'));
    isiTeks('display_tekanan', _ambilJalur(lembar, 'tekanan.display'));
    isiTeks('set_point', lembar['set_point']);

    if (ocr != null) _terapkanOcrMatriks(m, ocr);

    return terisi;
  }

  /// Pulihkan tebakan mesin per sel matriks dari `hasil_autoclave.ocr` —
  /// kebalikan deret `ocr.<kode_data>` di [payloadMatriks].
  ///
  /// Tanpa ini simpan ulang draf Autoklaf yang sel-selnya dari foto mengirim
  /// `ocr` KOSONG, dan server menggantinya: pasangan (tebakan mesin, angka
  /// final) yang jadi satu-satunya bahan mengukur akurasi kamera hilang.
  ///
  /// Penanda kuning ([matriksDariFoto]) ikut kembali, dan itu bukan tebakan:
  /// jalur foto ([terapkanHasilFotoMatriks]) selalu mengisi penanda dan
  /// tebakannya BERSAMAAN, dan dua-duanya nggak pernah dihapus sesudahnya —
  /// jadi sel bertebakan = sel dari foto. ([selRendahKeyakinan] milik tabel
  /// biasa, bukan matriks.)
  void _terapkanOcrMatriks(MatriksHasil m, Map<String, dynamic> ocr) {
    for (final b in m.semuaBaris) {
      if (b.kodeData.isEmpty) continue;

      final deret = _ambilJalur(ocr, b.kodeData);
      if (deret is! List) continue;

      for (var i = 0; i < m.titikWaktu.length && i < deret.length; i++) {
        final j = deret[i];
        if (j is! Map || j['raw_text'] is! String) continue;

        final kunci = LembarKerjaState.kunciMatriks(
          b.kodeData,
          m.titikWaktu[i],
        );
        bacaanMesinMatriks.putIfAbsent(
          kunci,
          () => BacaanMesin(
            teksMentah: j['raw_text'] as String,
            keyakinan: (j['confidence'] as num?)?.toDouble(),
          ),
        );
        // Hanya yang BARU ditandai: salinan HP yang sudah memulihkan penanda
        // (dan catatan cek-nya) tidak boleh dikembalikan ke "perlu dicek".
        if (matriksDariFoto.add(kunci)) {
          cekMatriks.tandai(kunci, matriks[kunci]?.text ?? '');
        }
      }
    }
  }

  /// Ambil nilai di jalur bertitik (`suhu.disk.0`) — segmen angka jadi index
  /// List, karena wadah bernomor diratakan jadi List waktu dikirim
  /// ([_ratakanWadahBernomor]).
  static Object? _ambilJalur(Map<String, dynamic> akar, String jalur) {
    Object? isi = akar;

    for (final segmen in jalur.split('.')) {
      final index = int.tryParse(segmen);
      if (isi is Map) {
        isi = isi[segmen];
      } else if (isi is List && index != null) {
        isi = index >= 0 && index < isi.length ? isi[index] : null;
      } else {
        return null;
      }
    }

    return isi;
  }

  // ------------------------------------------------------- salinan di HP

  /// Seluruh isian MENTAH formulir, siap ditulis ke HP (draf offline, F3).
  ///
  /// ## Kenapa bukan payload server
  ///
  /// Payload server ([toSubmission] / [payloadSimpanMatriks]) itu hasil olah:
  /// sel kosong dibuang, angka yang nggak kebaca dibuang, centang standar yang
  /// DILEPAS teknisi nggak kelihatan bedanya dengan yang belum pernah
  /// dicentang, dan penanda kamera (`selRendahKeyakinan`) nggak ikut sama
  /// sekali. Lembar yang dipulihkan dari situ kelihatan mirip, tapi bukan yang
  /// diketik teknisi.
  ///
  /// Yang disimpan di sini isi tiap KOTAK apa adanya — teks, bukan angka —
  /// dengan kunci yang sama yang dipakai layar ([TitikState.salinKotak],
  /// [kunciMatriks], kode field). Nggak satu pun aturan payload dilewati:
  /// waktu dikirim, kiriman tetap dirakit dari state yang dipulihkan ini.
  Map<String, dynamic> salinanLokal() {
    Map<String, dynamic> bacaan(BacaanMesin b) => {
      't': b.teksMentah,
      if (b.keyakinan != null) 'k': b.keyakinan,
    };

    Map<String, dynamic> deret(
      List<TextEditingController> ctl,
      Set<int> dariFoto,
      Map<int, BacaanMesin> mesin,
      CatatanCek cek,
    ) => {
      'nilai': [for (final c in ctl) c.text],
      'dari_foto': [...dariFoto],
      'mesin': {for (final e in mesin.entries) '${e.key}': bacaan(e.value)},
      'cek': cek.toJson(),
    };

    final g = grid;

    return {
      'alat': alat?.toJson(),
      'terisi_dari_alat': Map.of(_terisiDariAlat),
      'satuan_pilihan': _satuanPilihan,
      'satuan_dari_alat': _satuanDariAlat,
      'lokasi': lokasi.toApi(),
      'room_id': roomId,
      'standard_id': standardId,
      'calibration_method_id': calibrationMethodId,
      'thermohygro_standard_id': thermohygroStandardId,
      'ada_isian_dari_foto': adaIsianDariFoto,
      'titik_kustom': {
        for (final e in _titikKustom.entries) e.key: [...e.value],
      },
      'baris_tambahan': barisTambahan,
      'titik_sesi': titikSesi.salinanLokal(),
      'nominal_tersimpan': [..._nominalTersimpan],
      'bagian_sebagai_tabel': [...bagianSebagaiTabel],
      'pilihan_slot': Map.of(pilihanSlot),
      // SEMUA titik, termasuk yang kosong: `standardId` bawaannya pasangan
      // tercetak, jadi centang yang dilepas teknisi (null) cuma bisa kembali
      // kalau nilainya ikut tertulis.
      'titik': {
        for (final e in titik.entries)
          '${e.key}': {
            'kotak': e.value.salinKotak(),
            'standard_id': e.value.standardId,
            'no_probe': e.value.noProbeCtl.text,
          },
      },
      'teks': {for (final e in teks.entries) e.key: e.value.text},
      'tanggal': {
        for (final e in tanggal.entries)
          e.key: e.value?.toIso8601String(),
      },
      'matriks': {
        for (final e in matriks.entries)
          if (e.value.text.isNotEmpty) e.key: e.value.text,
      },
      'matriks_dari_foto': [...matriksDariFoto],
      'bacaan_mesin_matriks': {
        for (final e in bacaanMesinMatriks.entries) e.key: bacaan(e.value),
      },
      'sel_rendah_keyakinan': [...selRendahKeyakinan],
      // Gerbang "wajib dicek": tanpa ini tanda hilang waktu draf dimuat ulang
      // atau diantrekan offline, dan sel kamera lolos tanpa dicek.
      'cek_bacaan': {
        'tabel': cekTabel.toJson(),
        'matriks': cekMatriks.toJson(),
        'isian': cekIsian.toJson(),
        'isian_dari_foto': [...isianDariFoto],
        'sel_kamera': [...selKamera],
        'centang_dari_foto': [...centangDariFoto],
      },
      'bacaan_mesin_sel': {
        for (final e in bacaanMesinSel.entries) e.key: bacaan(e.value),
      },
      // Cuma yang berisi: entri kosong dibikin malas oleh layar waktu baris
      // centangnya digambar ([usage]), jadi ikut menulisnya bikin salinan
      // "berubah" tanpa teknisi menyentuh apa pun. Pemulihan mengosongkan
      // semua centang dulu, jadi yang nggak tertulis memang kosong.
      'usage': {
        for (final e in usageCheck.entries)
          if (e.value.adaIsian)
          '${e.key}': {
            'dipakai': e.value.dipakai,
            'keterangan': e.value.keterangan.text,
          },
      },
      'grid': g == null
          ? null
          : [
              for (final sp in g.setPoint)
                {
                  'titik': sp.titikCtl.text,
                  'sensor': [
                    for (final s in sp.sensor)
                      {
                        'no': s.noCtl.text,
                        'channel': s.channelCtl.text,
                        'no_dari_foto': s.noDariFoto,
                        ...deret(
                          s.pembacaanCtl,
                          s.dariFoto,
                          s.bacaanMesin,
                          s.cek,
                        ),
                      },
                  ],
                  'indikator': deret(
                    sp.indikator.ctl,
                    sp.indikator.dariFoto,
                    sp.indikator.bacaanMesin,
                    sp.indikator.cek,
                  ),
                  'suhu_ruang': deret(
                    sp.suhuRuang.ctl,
                    sp.suhuRuang.dariFoto,
                    sp.suhuRuang.bacaanMesin,
                    sp.suhuRuang.cek,
                  ),
                },
            ],
    };
  }

  /// Pulihkan isian dari [salinanLokal] — MENGGANTI isi formulir, bukan
  /// mengisi yang kosong saja.
  ///
  /// Beda sengaja dengan [muatDariSesi]: di sana data server cuma mengisi
  /// kotak kosong karena teknisi mungkin sudah mengetik duluan. Salinan di HP
  /// justru YANG TERAKHIR diketik teknisi, jadi dia yang menang — termasuk
  /// kotak yang sengaja dikosongkan.
  ///
  /// Balikin jumlah baris yang isinya nggak ketemu tempatnya di bentuk yang
  /// lagi kepasang (layar wajib bilang ke teknisi kalau ada).
  int pulihkanSalinanLokal(Map<String, dynamic> s) {
    BacaanMesin? bacaan(Object? j) => j is Map && j['t'] is String
        ? BacaanMesin(
            teksMentah: j['t'] as String,
            keyakinan: (j['k'] as num?)?.toDouble(),
          )
        : null;

    int? angkaBulat(Object? n) => n is num ? n.toInt() : null;

    // 1. Identitas & pilihan yang menentukan BENTUK tabel — duluan, karena
    //    baris tabel dibangun dari sini.
    alat = switch (s['alat']) {
      final Map<String, dynamic> a => EquipmentLookup.fromJson(a),
      _ => null,
    };
    _terisiDariAlat
      ..clear()
      ..addAll({
        for (final e in (s['terisi_dari_alat'] as Map? ?? const {}).entries)
          '${e.key}': '${e.value}',
      });
    _satuanPilihan = s['satuan_pilihan'] as String?;
    _satuanDariAlat = s['satuan_dari_alat'] as String?;
    lokasi = s['lokasi'] == 'onsite'
        ? LokasiKalibrasi.onsite
        : LokasiKalibrasi.lab;
    roomId = angkaBulat(s['room_id']);
    standardId = angkaBulat(s['standard_id']);
    calibrationMethodId = angkaBulat(s['calibration_method_id']);
    thermohygroStandardId = angkaBulat(s['thermohygro_standard_id']);
    adaIsianDariFoto = s['ada_isian_dari_foto'] == true;

    _titikKustom
      ..clear()
      ..addAll({
        for (final e in (s['titik_kustom'] as Map? ?? const {}).entries)
          '${e.key}': [
            for (final n in (e.value as List? ?? const []))
              if (n is num) n.toDouble(),
          ],
      });
    barisTambahan = angkaBulat(s['baris_tambahan']) ?? 0;
    // Set titik sesi duluan — barisnya ikut menentukan tabel di bawah.
    // Kunci isian baris berpasangan (posisi) di salinan → kunci di set yang
    // berlaku sekarang, kalau set server menggantikan set salinan.
    final petaKunciDraf = <double, double?>{};
    if (s.containsKey('titik_sesi')) {
      final kustomDraf = {
        for (final e in _titikKustom.entries) e.key: List.of(e.value),
      };
      // Set server yang LEBIH BARU dari salinan HP menang — salinan bisa
      // ditulis sebelum perangkat lain mengubah titiknya. Titik yang cuma
      // lahir di salinan (belum pernah tersimpan) tetap dibawa supaya
      // pembacaannya punya baris.
      final server = titikSesi.dariServer ? titikSesi.setServer : null;
      titikSesi.pulihkanSalinan(s['titik_sesi']);
      if (server != null && server.revisi > titikSesi.revisi) {
        final lokalBaru = [
          for (final t in titikSesi.titik)
            if (!titikSesi.idTersimpan(t.id)) t,
        ];
        titikSesi.gantiDariServer(server);
        titikSesi.pertahankanTitikLokal(lokalBaru);
      }
      // Gabungan, bukan ganti: yang dicatat dari server barusan tetap berlaku.
      _nominalTersimpan.addAll([
        for (final n in (s['nominal_tersimpan'] as List? ?? const []))
          if (n is num) n.toDouble(),
      ]);
      _terapkanSetKeDaftar();

      for (final bagian in bentuk.bagian) {
        final lama = kustomDraf[bagian.kode];
        final baru = _titikKustom[bagian.kode];
        if (lama == null || baru == null) continue;
        for (final t in bagian.tabel) {
          if (!t.berpasangan || !t.titikBisaDiubah) continue;
          final offset = _offsetParameter(t.parameter);
          for (var i = 0; i < lama.length; i++) {
            final j = baru.indexWhere((n) => nominalCocok(n, lama[i]));
            petaKunciDraf[(offset + i).toDouble()] =
                j < 0 ? null : (offset + j).toDouble();
          }
        }
      }
    }
    bagianSebagaiTabel
      ..clear()
      ..addAll([for (final k in (s['bagian_sebagai_tabel'] as List? ?? [])) '$k']);
    pilihanSlot
      ..clear()
      ..addAll({
        for (final e in (s['pilihan_slot'] as Map? ?? const {}).entries)
          if (e.value is num) '${e.key}': (e.value as num).toInt(),
      });

    // 2. Tabel dibangun ulang dari pilihan di atas, lalu selnya ditempel.
    _bangunTitik();

    var kebuang = 0;
    for (final e in (s['titik'] as Map? ?? const {}).entries) {
      final kunciDraf = double.tryParse('${e.key}');
      final isi = e.value;
      if (kunciDraf == null || isi is! Map) continue;

      final kunci = petaKunciDraf.containsKey(kunciDraf)
          ? petaKunciDraf[kunciDraf]
          : kunciDraf;
      final tujuan = kunci == null ? null : titik[kunci];
      final kotak = {
        for (final k in (isi['kotak'] as Map? ?? const {}).entries)
          '${k.key}': '${k.value}',
      };

      if (tujuan == null) {
        if (kotak.isNotEmpty) kebuang++;
        continue;
      }

      tujuan.tempelKotak(kotak);
      if (isi.containsKey('standard_id')) {
        tujuan.standardId = angkaBulat(isi['standard_id']);
      }
      tujuan.noProbeCtl.text = isi['no_probe'] as String? ?? '';
    }

    // 3. Kotak teks & tanggal — yang nggak ada di bentuk sekarang dilewat.
    for (final e in (s['teks'] as Map? ?? const {}).entries) {
      final kotak = teks['${e.key}'];
      if (kotak != null) kotak.text = '${e.value ?? ''}';
    }
    for (final e in (s['tanggal'] as Map? ?? const {}).entries) {
      tanggal['${e.key}'] = switch (e.value) {
        final String t => DateTime.tryParse(t),
        _ => null,
      };
    }

    // 4. Matriks (Autoklaf).
    for (final c in matriks.values) {
      c.text = '';
    }
    for (final e in (s['matriks'] as Map? ?? const {}).entries) {
      final kunci = '${e.key}';
      final pisah = kunci.lastIndexOf('#');
      final titikWaktu = int.tryParse(kunci.substring(pisah + 1));
      if (pisah <= 0 || titikWaktu == null) continue;
      kotakMatriks(kunci.substring(0, pisah), titikWaktu).text = '${e.value}';
    }
    matriksDariFoto
      ..clear()
      ..addAll([for (final k in (s['matriks_dari_foto'] as List? ?? [])) '$k']);
    bacaanMesinMatriks
      ..clear()
      ..addAll({
        for (final e in (s['bacaan_mesin_matriks'] as Map? ?? const {}).entries)
          '${e.key}': ?bacaan(e.value),
      });

    // 5. Penanda kamera di tabel biasa.
    selRendahKeyakinan
      ..clear()
      ..addAll([
        for (final k in (s['sel_rendah_keyakinan'] as List? ?? [])) '$k',
      ]);
    bacaanMesinSel
      ..clear()
      ..addAll({
        for (final e in (s['bacaan_mesin_sel'] as Map? ?? const {}).entries)
          '${e.key}': ?bacaan(e.value),
      });

    // Catatan gerbang "wajib dicek". Salinan lama (sebelum gerbang ada) tidak
    // punya blok ini: penanda kamera-nya tetap pulih, dan tanpa catatan isi
    // awal sel-sel itu kembali "perlu dicek" — arah yang aman.
    final cekBacaan = s['cek_bacaan'];
    final cekMap = cekBacaan is Map ? cekBacaan : const {};
    cekTabel.pulihkan(cekMap['tabel']);
    cekMatriks.pulihkan(cekMap['matriks']);
    cekIsian.pulihkan(cekMap['isian']);
    isianDariFoto
      ..clear()
      ..addAll([
        for (final k in (cekMap['isian_dari_foto'] as List? ?? [])) '$k',
      ]);
    centangDariFoto
      ..clear()
      ..addAll([
        for (final k in (cekMap['centang_dari_foto'] as List? ?? []))
          ?int.tryParse('$k'),
      ]);
    selKamera.clear();
    if (cekMap['sel_kamera'] case final List<dynamic> daftar) {
      selKamera.addAll([for (final k in daftar) '$k']);
      // Isi sel di atas sudah dipindah lewat `petaKunciDraf` (titik sesi yang
      // berubah sejak salinan ditulis); catatannya ikut pindah.
      _petakanUlangGerbang(petaKunciDraf);
    } else {
      // Salinan sebelum identitas gerbang berkunci-peta: kunci lamanya
      // `titikUkur|tahap|kolom|index` bisa menunjuk lebih dari satu baris.
      // Semua baris yang cocok dan MASIH berisi ikut ditandai (arah aman:
      // lebih banyak dicek, bukan lebih sedikit).
      for (final kunci in selRendahKeyakinan) {
        final b = kunci.split('|');
        if (b.length != 4) continue;

        final tu = double.tryParse(b[0]);
        final index = int.tryParse(b[3]);
        if (tu == null || index == null) continue;

        for (final e in titik.entries) {
          if (e.key != tu && !_titikSama(e.value.titikUkur, tu)) continue;

          final isi = e.value.teksKotakJikaAda(b[1], b[2], index);
          if (isi == null || isi.trim().isEmpty) continue;

          selKamera.add(kunciSel(e.key, b[1], b[2], index));
        }
      }
    }

    // 6. Usage check.
    for (final u in usageCheck.values) {
      u.dipakai = false;
      u.keterangan.text = '';
    }
    for (final e in (s['usage'] as Map? ?? const {}).entries) {
      final id = int.tryParse('${e.key}');
      final isi = e.value;
      if (id == null || isi is! Map) continue;
      final u = usage(id);
      u.dipakai = isi['dipakai'] == true;
      u.keterangan.text = isi['keterangan'] as String? ?? '';
    }

    // 7. Grid sensor (Enclosure).
    final g = grid;
    final gridLokal = s['grid'];
    if (g != null && gridLokal is List) {
      for (final sp in g.setPoint) {
        sp.dispose();
      }
      g.setPoint.clear();

      void isiDeret(
        Object? j,
        List<TextEditingController> ctl,
        Set<int> dariFoto,
        Map<int, BacaanMesin> mesin,
        CatatanCek cek,
      ) {
        if (j is! Map) return;
        cek.pulihkan(j['cek']);
        final nilai = j['nilai'] as List? ?? const [];
        for (var i = 0; i < ctl.length && i < nilai.length; i++) {
          ctl[i].text = '${nilai[i] ?? ''}';
        }
        for (final n in (j['dari_foto'] as List? ?? const [])) {
          if (n is num && n.toInt() < ctl.length) dariFoto.add(n.toInt());
        }
        for (final e in (j['mesin'] as Map? ?? const {}).entries) {
          final i = int.tryParse('${e.key}');
          final b = bacaan(e.value);
          if (i != null && b != null) mesin[i] = b;
        }
      }

      for (final j in gridLokal) {
        if (j is! Map) continue;
        final sensor = j['sensor'] as List? ?? const [];
        final sp = SetPointGridState(
          bentuk: g.bentuk,
          jumlahSensorAwal: sensor.length,
        );
        sp.titikCtl.text = '${j['titik'] ?? ''}';

        for (var i = 0; i < sensor.length; i++) {
          final js = sensor[i];
          if (js is! Map) continue;
          final baris = sp.sensor[i];
          baris.noCtl.text = '${js['no'] ?? ''}';
          baris.channelCtl.text = '${js['channel'] ?? ''}';
          baris.noDariFoto = js['no_dari_foto'] == true;
          isiDeret(
            js,
            baris.pembacaanCtl,
            baris.dariFoto,
            baris.bacaanMesin,
            baris.cek,
          );
        }

        isiDeret(
          j['indikator'],
          sp.indikator.ctl,
          sp.indikator.dariFoto,
          sp.indikator.bacaanMesin,
          sp.indikator.cek,
        );
        isiDeret(
          j['suhu_ruang'],
          sp.suhuRuang.ctl,
          sp.suhuRuang.dariFoto,
          sp.suhuRuang.bacaanMesin,
          sp.suhuRuang.cek,
        );

        g.setPoint.add(sp);
      }

      if (g.setPoint.isEmpty) g.tambahSetPoint();

      // Teks kotaknya keisi, tapi nilai terurai di baliknya belum — aturan
      // pemulihan F3: grid WAJIB dibaca ulang, bukan cuma ditulisi teksnya.
      g.bacaUlang();
    }

    return kebuang;
  }

  /// Ada isian APA PUN — termasuk matriks & grid, yang nggak dihitung
  /// [adaIsian]. Dipakai supaya lembar baru yang belum disentuh sama sekali
  /// nggak menitipkan salinan kosong di HP.
  bool get adaIsianApaPun =>
      adaIsian ||
      adaIsianMatriks ||
      (grid?.setPoint.any((sp) => !sp.kosongSemua) ?? false);

  /// Lembar ini sudah dibuang (teknisi ganti worksheet). Respons pindai yang
  /// datang terlambat memeriksanya dan tidak menyentuh controller lagi.
  bool sudahDibuang = false;

  void dispose() {
    sudahDibuang = true;
    cekTabel.dispose();
    cekMatriks.dispose();
    cekIsian.dispose();
    revisiCek.dispose();
    for (final c in teks.values) {
      c.dispose();
    }
    for (final c in matriks.values) {
      c.dispose();
    }
    for (final t in titik.values) {
      t.dispose();
    }
    for (final u in usageCheck.values) {
      u.dispose();
    }
    grid?.dispose();
  }
}


/// Peta tanggal lembar yang membedakan tulisan teknisi (`[]=`, termasuk dari
/// pemilih tanggal di layar) dari tulisan sistem/kamera ([tulisSistem]).
class TanggalIsian extends MapBase<String, DateTime?> {
  final Map<String, DateTime?> _isi = {};

  /// Kode field yang pernah ditulis teknisi.
  final Set<String> dipilihTeknisi = {};

  @override
  DateTime? operator [](Object? key) => _isi[key];

  @override
  void operator []=(String key, DateTime? value) {
    dipilihTeknisi.add(key);
    _isi[key] = value;
  }

  /// Tulis tanpa menandai sebagai pilihan teknisi.
  void tulisSistem(String key, DateTime? value) => _isi[key] = value;

  @override
  void clear() => _isi.clear();

  @override
  Iterable<String> get keys => _isi.keys;

  @override
  DateTime? remove(Object? key) => _isi.remove(key);
}
