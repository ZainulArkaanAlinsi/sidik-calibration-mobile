/// Isian layar untuk lembar kerja berbentuk GRID SENSOR (Enclosure).
///
/// Bedanya dari [LembarKerjaState] yang biasa bukan cuma jumlah kotaknya. Di
/// sepuluh alat lain, baris tabel itu TITIK UKUR yang daftarnya dipatok
/// backend — teknisi cuma mengisi kolom pembacaan. Di sini yang dipatok cuma
/// jumlah KOLOM (pengulangan); barisnya sendiri — berapa termokopel dipasang
/// dan nomor berapa saja — baru ketahuan waktu teknisi menaruh sensornya di
/// chamber. Jadi barisnya bisa ditambah, dikurangi, dan dinomori bebas.
library;

import 'package:flutter/material.dart';

import '../../models/lembar_kerja.dart';
import '../../models/lembar_kerja_submission.dart';
import '../../services/peta_tabel_foto.dart';
import 'cek_bacaan_kamera.dart';

/// Identitas tabel grid di respons peta formulir asli (`tabel_id` = `grup` grid
/// Enclosure di server: `TemplateLembarKerja::gridJadiTabel`).
const idTabelGridServer = 'grid';

/// Jenis satu baris kertas formulir Enclosure (0504).
enum JenisBarisKertas { termokopel, indikator, suhuRuang }

/// Baris ke-[barisKe] (basis-1, urutan kertas = `baris_ke` server) -> jenis dan
/// urutannya. Susunan server: termokopel 1..[GridSensorBentuk.jumlahSensorSaran],
/// lalu Indikator (bila ada), lalu Suhu Ruang (bila ada). `null` = baris itu
/// tidak ada di lembar ini.
({JenisBarisKertas jenis, int urutan})? barisKertasGrid(
  GridSensorBentuk bentuk,
  int barisKe,
) {
  if (barisKe < 1) return null;
  final n = bentuk.jumlahSensorSaran < 1 ? 1 : bentuk.jumlahSensorSaran;
  if (barisKe <= n) {
    return (jenis: JenisBarisKertas.termokopel, urutan: barisKe);
  }

  var sisa = barisKe - n;
  if (bentuk.barisIndikator) {
    if (sisa == 1) return (jenis: JenisBarisKertas.indikator, urutan: 1);
    sisa--;
  }
  if (bentuk.barisSuhuRuang && sisa == 1) {
    return (jenis: JenisBarisKertas.suhuRuang, urutan: 1);
  }
  return null;
}

/// Satu baris termokopel di dalam satu set point.
class BarisSensorState {
  BarisSensorState({required this.jumlahPengulangan, int? no, int? channel})
    : pembacaan = List<double?>.filled(jumlahPengulangan, null),
      noCtl = TextEditingController(text: no?.toString() ?? ''),
      channelCtl = TextEditingController(text: channel?.toString() ?? ''),
      pembacaanCtl = List.generate(
        jumlahPengulangan,
        (_) => TextEditingController(),
        growable: false,
      );

  final int jumlahPengulangan;

  /// Nomor termokopel yang TERCETAK di sertifikat sensor lab — Type N mulai
  /// no. 3 (TCN3…TCN12), Type K mulai no. 1.
  ///
  /// Bukan nomor urut baris di layar. Nomor inilah yang menentukan koreksi
  /// mana yang dipakai, dan yang menentukan sensor mana jadi Sensor Acuan.
  final TextEditingController noCtl;

  /// Nomor kanal recorder (CH1..CH20). Cuma dipakai kalau kalibratornya
  /// Recorder — koreksi GL840 dibaca per kanal, bukan per tipe sensor.
  final TextEditingController channelCtl;

  final List<TextEditingController> pembacaanCtl;

  /// Nilai terurai dari [pembacaanCtl]. Sel kosong tetap `null` di posisinya,
  /// **nggak dibuang** — kalau Repeat 2 kosong lalu dibuang, Repeat 3 naik jadi
  /// Repeat 2 dan seluruh nomor pengulangan geser.
  final List<double?> pembacaan;

  /// Index pengulangan yang isinya datang dari FOTO, bukan diketik.
  ///
  /// Ditandai kuning di layar, alasan yang sama dengan `TandaSel.keyakinanRendah`
  /// di jalur tabel: angka hasil OCR itu **saran**, dan yang menandatangani
  /// sertifikatnya manusia.
  final Set<int> dariFoto = {};

  /// Tebakan mesin per index pengulangan, buat sel yang keisi dari foto.
  ///
  /// Sengaja TERPISAH dari [pembacaanCtl] dan nggak pernah dihapus waktu
  /// teknisi mengetik ulang: pasangan (tebakan, angka final) itu satu-satunya
  /// bahan buat mengukur akurasi kamera. Lihat [BacaanMesin].
  final Map<int, BacaanMesin> bacaanMesin = {};

  /// Catatan gerbang "wajib dicek" untuk sel-sel [dariFoto] baris ini. Kunci
  /// pembacaan = index pengulangan (`'3'`); kunci nomor termokopel = [kunciNoCek].
  /// Lihat [CatatanCek].
  final CatatanCek cek = CatatanCek();

  /// Kunci catatan [cek] untuk kotak nomor termokopel ([noDariFoto]).
  static const kunciNoCek = 'no';

  /// Nomor termokopelnya sendiri datang dari FOTO.
  ///
  /// Ini yang paling penting ditandai di seluruh baris. Nomor yang salah baca
  /// memindahkan SELURUH baris ke termokopel yang salah — dan nomor itu yang
  /// menentukan koreksi mana yang dipakai serta sensor mana jadi Sensor Acuan.
  /// Ditandai kuning, dia kelihatan dan bisa dibetulkan di satu tempat;
  /// membetulkannya memindahkan barisnya utuh, pembacaannya ikut.
  bool noDariFoto = false;

  int? get no => int.tryParse(noCtl.text.trim());
  int? get channel => int.tryParse(channelCtl.text.trim());

  /// Berapa sel pembacaan yang benar-benar terisi.
  int get jumlahTerisi => pembacaan.where((n) => n != null).length;

  bool get kosongSemua => no == null && channel == null && jumlahTerisi == 0;

  /// Baris ini bakal ditolak hitung backend karena pembacaannya kurang dari 4.
  ///
  /// Master memetakan kolom `[1,2,3,3,4]`; di bawah 4 kolom yang hilang harus
  /// ditebak, dan tebakan itu mendarat di kolom Sebaran Suhu yang TERCETAK.
  /// Ditandai di layar supaya teknisi melengkapinya sekarang — bukan menerima
  /// set point-nya balik sebagai `belum_dihitung` sesudah submit.
  bool get pembacaanKurang => jumlahTerisi > 0 && jumlahTerisi < 4;

  void bacaUlang() {
    for (var i = 0; i < pembacaan.length; i++) {
      final teks = pembacaanCtl[i].text.trim().replaceAll(',', '.');
      pembacaan[i] = teks.isEmpty ? null : double.tryParse(teks);
    }
  }

  void dispose() {
    cek.dispose();
    noCtl.dispose();
    channelCtl.dispose();
    for (final c in pembacaanCtl) {
      c.dispose();
    }
  }
}

/// Satu baris non-termokopel di dalam set point (Indikator enclosure / Suhu
/// Ruang). Nggak punya nomor sensor maupun kanal.
class BarisDeretState {
  BarisDeretState({required this.jumlahPengulangan})
    : nilai = List<double?>.filled(jumlahPengulangan, null),
      ctl = List.generate(
        jumlahPengulangan,
        (_) => TextEditingController(),
        growable: false,
      );

  final int jumlahPengulangan;
  final List<double?> nilai;
  final List<TextEditingController> ctl;

  /// Index pengulangan yang isinya datang dari FOTO — lihat
  /// [BarisSensorState.dariFoto].
  final Set<int> dariFoto = {};

  /// Tebakan mesin per index — lihat [BarisSensorState.bacaanMesin].
  final Map<int, BacaanMesin> bacaanMesin = {};

  /// Catatan gerbang "wajib dicek" — lihat [BarisSensorState.cek].
  final CatatanCek cek = CatatanCek();

  int get jumlahTerisi => nilai.where((n) => n != null).length;
  bool get kosongSemua => jumlahTerisi == 0;

  void bacaUlang() {
    for (var i = 0; i < nilai.length; i++) {
      final teks = ctl[i].text.trim().replaceAll(',', '.');
      nilai[i] = teks.isEmpty ? null : double.tryParse(teks);
    }
  }

  void dispose() {
    cek.dispose();
    for (final c in ctl) {
      c.dispose();
    }
  }
}

/// Satu SET POINT: suhu yang dituju, grid termokopelnya, baris Indikator, dan
/// baris Suhu Ruang.
class SetPointGridState {
  SetPointGridState({
    required this.bentuk,
    double? titikUkur,
    int? jumlahSensorAwal,
  }) : titikCtl = TextEditingController(
         text: titikUkur == null ? '' : _angka(titikUkur),
       ),
       indikator = BarisDeretState(
         jumlahPengulangan: bentuk.pengulangan.length,
       ),
       suhuRuang = BarisDeretState(
         jumlahPengulangan: bentuk.pengulangan.length,
       ) {
    final n = jumlahSensorAwal ?? bentuk.jumlahSensorSaran;
    for (var i = 0; i < n; i++) {
      sensor.add(
        BarisSensorState(jumlahPengulangan: bentuk.pengulangan.length),
      );
    }
  }

  final GridSensorBentuk bentuk;

  /// Set point dalam °C — `titik_ukur` di payload.
  final TextEditingController titikCtl;

  final List<BarisSensorState> sensor = [];
  final BarisDeretState indikator;

  /// Digambar karena ada di kertas, TAPI nggak ikut dikirim — backend belum
  /// punya tempat menampungnya. Lihat [GridSensorBentuk.barisSuhuRuang].
  final BarisDeretState suhuRuang;

  double? get titikUkur {
    final teks = titikCtl.text.trim().replaceAll(',', '.');
    return teks.isEmpty ? null : double.tryParse(teks);
  }

  /// Belum ada satu pembacaan pun (termokopel, Indikator, Suhu Ruang). Titik
  /// ukur yang sudah diketik tidak dihitung: set point begini masih boleh
  /// menampung hasil foto satu lembar.
  bool get tanpaPembacaan =>
      sensor.every((s) => s.pembacaanCtl.every(_kosong)) &&
      indikator.ctl.every(_kosong) &&
      suhuRuang.ctl.every(_kosong);

  // Dibaca dari TEKS kotak, bukan nilai terurai: ketikan terakhir belum tentu
  // sudah lewat `bacaUlang()`.
  static bool _kosong(TextEditingController c) => c.text.trim().isEmpty;

  /// Tuang hasil foto FORMULIR ASLI (0504) ke set point INI.
  ///
  /// Alamat sel = POSISI di kertas: barisKe (urutan kertas) x repeatNo (nomor
  /// kolom tercetak, diterjemahkan lewat `bentuk.pengulangan`, bukan dikurangi
  /// satu). Peta 0504 tidak membaca nomor termokopel yang ditulis tangan, jadi
  /// baris yang terisi TIDAK diberi nomor: teknisi mengetik nomor dari
  /// sertifikat sensor (nomor menentukan koreksi dan Sensor Acuan).
  ///
  /// Kotak yang sudah berisi tidak pernah ditimpa; angka yang masuk ditandai
  /// "dari foto" beserta tebakan mesinnya. Balik jumlah sel yang terisi.
  int terapkanHasilFotoPosisi(
    List<({int barisKe, int repeatNo, String teks, double? keyakinan})> sel,
  ) {
    var terisi = 0;

    for (final s in sel) {
      final index = bentuk.pengulangan.indexOf(s.repeatNo);
      if (index < 0) continue;

      final nilai = double.tryParse(s.teks.trim().replaceAll(',', '.'));
      if (nilai == null) continue;

      final posisi = barisKertasGrid(bentuk, s.barisKe);
      if (posisi == null) continue;

      final TextEditingController ctl;
      final Set<int> dariFoto;
      final Map<int, BacaanMesin> mesin;
      final CatatanCek cek;

      switch (posisi.jenis) {
        case JenisBarisKertas.termokopel:
          while (sensor.length < posisi.urutan) {
            tambahSensorBaris();
          }
          final b = sensor[posisi.urutan - 1];
          ctl = b.pembacaanCtl[index];
          dariFoto = b.dariFoto;
          mesin = b.bacaanMesin;
          cek = b.cek;
        case JenisBarisKertas.indikator:
          ctl = indikator.ctl[index];
          dariFoto = indikator.dariFoto;
          mesin = indikator.bacaanMesin;
          cek = indikator.cek;
        case JenisBarisKertas.suhuRuang:
          ctl = suhuRuang.ctl[index];
          dariFoto = suhuRuang.dariFoto;
          mesin = suhuRuang.bacaanMesin;
          cek = suhuRuang.cek;
      }

      if (ctl.text.trim().isNotEmpty) continue;

      ctl.text = s.teks.trim();
      dariFoto.add(index);
      cek.tandai('$index', ctl.text);
      mesin[index] = BacaanMesin(teksMentah: s.teks, keyakinan: s.keyakinan);
      terisi++;
    }

    if (terisi > 0) {
      for (final b in sensor) {
        b.bacaUlang();
      }
      indikator.bacaUlang();
      suhuRuang.bacaUlang();
    }

    return terisi;
  }

  /// Tambah satu baris termokopel kosong di akhir.
  void tambahSensorBaris() => sensor.add(
    BarisSensorState(jumlahPengulangan: bentuk.pengulangan.length),
  );

  /// Baris termokopel yang benar-benar terisi — yang dikirim ke backend.
  List<BarisSensorState> get sensorTerisi =>
      sensor.where((s) => s.no != null && s.jumlahTerisi > 0).toList();

  /// Set point yang sama sekali belum disentuh: nggak ada pembacaan termokopel
  /// MAUPUN Indikator. Backend mengabaikannya; layar juga nggak mengirimnya.
  bool get kosongSemua =>
      sensorTerisi.isEmpty &&
      indikator.kosongSemua &&
      suhuRuang.kosongSemua &&
      titikUkur == null;

  /// Nomor termokopel yang KEMBAR di set point ini — ditolak backend 422.
  ///
  /// Nomor yang sama di set point LAIN normal dan diterima; memang begitu cara
  /// alat ini dipakai (sembilan termokopel yang sama dipindah ke set point
  /// berikutnya). Jadi pengecekannya per set point, bukan sesi.
  List<int> get nomorKembar {
    final hitung = <int, int>{};
    for (final s in sensorTerisi) {
      hitung[s.no!] = (hitung[s.no!] ?? 0) + 1;
    }
    final kembar = [
      for (final e in hitung.entries)
        if (e.value > 1) e.key,
    ]..sort();
    return kembar;
  }

  /// Nomor termokopel yang jadi **Sensor Acuan** — yang TERKECIL di antara
  /// yang terisi. Keseragaman diukur relatif ke sensor ini.
  ///
  /// Dihitung ulang tiap kali, bukan disimpan: sensor yang kolomnya dikosongkan
  /// keluar dari hitungan, dan kalau nomor terkecil yang keluar, acuannya
  /// memang pindah ke nomor berikutnya. Layar harus menunjukkan yang berlaku
  /// SEKARANG, bukan yang berlaku waktu barisnya pertama diketik.
  int? get nomorAcuan {
    final nomor = sensorTerisi.map((s) => s.no!).toList()..sort();
    return nomor.isEmpty ? null : nomor.first;
  }

  /// Baris termokopel yang pembacaannya masih di bawah 4.
  List<BarisSensorState> get sensorPembacaanKurang =>
      sensorTerisi.where((s) => s.pembacaanKurang).toList();

  /// Alasan set point ini bakal masuk `belum_dihitung` kalau dikirim apa
  /// adanya. Kosong = aman.
  ///
  /// Sengaja memakai kalimat yang sama dengan `alasan` dari backend, supaya
  /// teknisi nggak ketemu dua penjelasan berbeda untuk satu kondisi yang sama.
  List<String> peringatan(String? merkKalibrator) {
    if (kosongSemua) return const [];
    final pesan = <String>[];

    final terisi = sensorTerisi;
    if (terisi.isEmpty) {
      pesan.add(
        'Belum ada termokopel yang diisi — set point ini nggak dihitung.',
      );
    } else if (terisi.length < 2) {
      pesan.add(
        'Baru 1 termokopel. Keseragaman & Variasi itu selisih antar-posisi — '
        'dengan satu sensor keduanya keluar 0,0 seolah sudah terbukti seragam. '
        'Minimal 2.',
      );
    }

    if (terisi.isNotEmpty && indikator.kosongSemua) {
      pesan.add('Baris Indikator masih kosong — nggak ada bahan buat budget.');
    }

    final kurang = sensorPembacaanKurang;
    if (kurang.isNotEmpty) {
      final daftar = kurang
          .map((s) => 'no. ${s.no} (${s.jumlahTerisi}×)')
          .join(', ');
      pesan.add('Pembacaan kurang dari 4: $daftar.');
    }

    final kembar = nomorKembar;
    if (kembar.isNotEmpty) {
      pesan.add(
        'Nomor termokopel kembar: ${kembar.join(", ")}. Ditolak server.',
      );
    }

    if (bentuk.butuhChannel(merkKalibrator)) {
      final tanpaKanal = terisi.where((s) => s.channel == null).toList();
      if (tanpaKanal.isNotEmpty) {
        final daftar = tanpaKanal.map((s) => 'no. ${s.no}').join(', ');
        pesan.add(
          'Kalibrator Recorder: Channel wajib diisi. Belum ada di $daftar.',
        );
      }
    }

    return pesan;
  }

  /// Label baris deret seperti digambar layar — dan tulisan yang dicari di FOTO
  /// buat menjangkar kedua baris itu. Satu sumber, dipakai dua-duanya: label
  /// yang digambar beda dari label yang dicari berarti barisnya nggak pernah
  /// kejangkar, dan nggak ada yang memberitahu.
  static const labelIndikator = 'Indikator';
  static const labelSuhuRuang = 'Suhu Ruang';

  /// Penanda baris buat kedua baris deret.
  ///
  /// [PetaTabelFoto] menjangkar baris lewat ANGKA di kolom kiri, sementara dua
  /// baris ini di kertas ditandai TULISAN. Jalur `labelTercetak` yang sudah ada
  /// (dibikin buat Viscometer) mencocokkan teks, tapi tetap butuh angka sebagai
  /// kuncinya — jadi keduanya diberi angka yang **mustahil jadi pembacaan**.
  ///
  /// Bukan `-1` / `-2`: toleransi jangkar baris itu 0,5% RELATIF, jadi di dekat
  /// nol dia praktis jadi kecocokan persis — dan lembar Refrigerator memang
  /// mencatat suhu −1 °C. Sejuta menjauhkan keduanya dari rentang mana pun yang
  /// bisa muncul di chamber.
  static const kunciIndikator = -1000001.0;
  static const kunciSuhuRuang = -1000002.0;

  /// Penanda baris + tulisan tercetaknya, buat memetakan foto blok INI.
  ///
  /// [nomorTerbaca] nomor termokopel yang KEBACA DI FOTO
  /// ([PetaTabelFoto.nomorBarisTerbaca]), bukan yang ada di layar. Urutan
  /// kerjanya memang begitu — pemilik lab memutuskan teknisi **motret dulu,
  /// nomornya belakangan** (27 Agt 2026), jadi waktu tombolnya ditekan layarnya
  /// masih kosong dan nggak ada yang bisa dicocokkan.
  ///
  /// Dua baris deret ikut dengan penanda karangan, dijangkar TULISANNYA.
  ({List<double> penanda, Map<double, String> label}) penandaBarisFoto(
    List<int> nomorTerbaca,
  ) {
    final penanda = [for (final n in nomorTerbaca) n.toDouble()];
    final label = <double, String>{};

    if (bentuk.barisIndikator) {
      penanda.add(kunciIndikator);
      label[kunciIndikator] = labelIndikator;
    }

    if (bentuk.barisSuhuRuang) {
      penanda.add(kunciSuhuRuang);
      label[kunciSuhuRuang] = labelSuhuRuang;
    }

    return (penanda: penanda, label: label);
  }

  /// Tempelkan hasil foto ke kotak-kotaknya. Balik berapa sel yang keisi.
  ///
  /// ## Barisnya DICARIKAN tempat, bukan dicocokkan ke yang sudah ada
  ///
  /// Karena nomornya datang dari foto (lihat [penandaBarisFoto]), baris
  /// tujuannya belum tentu ada di layar. Aturannya satu, dan dia melayani dua
  /// urutan kerja sekaligus:
  ///
  ///  1. Sudah ada baris bernomor sama → yang diisi cuma kotak KOSONG-nya, dan
  ///     nomornya nggak disentuh: itu angka yang diketik orang.
  ///  2. Belum ada → dipakai baris pertama yang masih kosong SAMA SEKALI,
  ///     nomornya ikut ditulis dan ditandai kuning. Kalau nggak ada baris
  ///     kosong tersisa, barisnya ditambah.
  ///
  /// Kotak yang sudah ada isinya tidak pernah ditimpa. Foto itu jalan pintas;
  /// angka yang sudah diketik orang adalah keputusan orang, dan menimpanya
  /// diam-diam menghapus koreksi yang baru saja dia betulkan tanpa satu pun
  /// tanda.
  int terapkanHasilFoto(List<SelTabelFoto> sel) {
    var terisi = 0;

    for (final s in sel) {
      // Nomor pengulangan yang TERCETAK di kertas, diterjemahkan lewat
      // `bentuk.pengulangan` — bukan `repeatNo - 1`.
      //
      // Pengurangan satu diam-diam mengandaikan deretnya selalu `1, 2, 3, …`.
      // `GridSensorBentuk.fromJson` nerima deret apa pun, dan lembar yang
      // kertasnya bernomor `2, 4, 6` bikin dua hal salah sekaligus: angka
      // kolom `2` mendarat di kolom `4` (posisi 1), dan kolom `4` & `6`
      // kebuang di pemeriksaan batas. Salah tempat itu yang lebih mahal —
      // angkanya wajar, kolomnya bukan miliknya.
      final index = bentuk.pengulangan.indexOf(s.repeatNo);
      if (index < 0) continue;

      // Teksnya diurai di sini, bukan di pemetanya: yang di sana cuma menjawab
      // "tempatnya di mana". Yang nggak jadi angka dilewat — bukan ditulis
      // mentah ke kotak yang cuma nerima angka.
      final nilai = double.tryParse(s.teks.trim().replaceAll(',', '.'));
      if (nilai == null) continue;

      final ctl = _kotakFoto(s.titikUkur, index);
      if (ctl == null || ctl.text.trim().isNotEmpty) continue;

      ctl.text = s.teks.trim();
      // Teks APA ADANYA, bukan `nilai` yang sudah jadi angka: yang mau diukur
      // nanti persis apa yang dilihat pengenalnya, termasuk waktu dia salah.
      _tandaiFoto(
        s.titikUkur,
        index,
        BacaanMesin(teksMentah: s.teks, keyakinan: s.keyakinan),
      );
      terisi++;
    }

    if (terisi > 0) bacaUlang();

    return terisi;
  }

  /// Angka FINAL satu sel — label buat potongan yang ditahan sejak difoto.
  ///
  /// Nomor pengulangannya diterjemahkan lewat `bentuk.pengulangan` yang SAMA
  /// PERSIS dipakai [terapkanHasilFoto]. Dua cara yang beda bikin labelnya
  /// menempel di potongan sel yang salah — dan di data latih, salah alamat
  /// nggak pernah kelihatan.
  ///
  /// Balikin `null` kalau nomor Repeat-nya nggak ada di lembar ini, atau
  /// selnya memang nggak ada (baris indikator yang dimatikan, misalnya).
  String? labelSelFoto(double penanda, int repeatNo) {
    final index = bentuk.pengulangan.indexOf(repeatNo);
    if (index < 0) return null;

    return _kotakFoto(penanda, index)?.text;
  }

  /// Kotak isian buat satu (penanda baris, index pengulangan).
  ///
  /// Baris termokopel yang belum ada **dibikin di sini** — lihat aturan di
  /// [terapkanHasilFoto]. `null` cuma buat baris deret yang lembar ini memang
  /// nggak punya.
  TextEditingController? _kotakFoto(double penanda, int index) {
    if (penanda == kunciIndikator) {
      return bentuk.barisIndikator ? indikator.ctl[index] : null;
    }

    if (penanda == kunciSuhuRuang) {
      return bentuk.barisSuhuRuang ? suhuRuang.ctl[index] : null;
    }

    return _barisNomor(penanda).pembacaanCtl[index];
  }

  /// Baris termokopel bernomor [penanda] — dicari, atau dibikin.
  BarisSensorState _barisNomor(double penanda) {
    final no = penanda.round();

    for (final s in sensor) {
      if (s.no == no) return s;
    }

    // Baris pertama yang masih kosong SAMA SEKALI. Baris yang sudah dipakai
    // teknisi (nomornya diketik, atau angkanya sudah masuk) nggak diambil alih.
    for (final s in sensor) {
      if (s.kosongSemua) {
        s.noCtl.text = '$no';
        s.noDariFoto = true;
        s.cek.tandai(BarisSensorState.kunciNoCek, s.noCtl.text);

        return s;
      }
    }

    tambahSensor();
    sensor.last.noCtl.text = '$no';
    sensor.last.noDariFoto = true;
    sensor.last.cek.tandai(BarisSensorState.kunciNoCek, sensor.last.noCtl.text);

    return sensor.last;
  }

  void _tandaiFoto(double penanda, int index, BacaanMesin bacaan) {
    if (penanda == kunciIndikator) {
      indikator.dariFoto.add(index);
      indikator.bacaanMesin[index] = bacaan;
      indikator.cek.tandai('$index', indikator.ctl[index].text);

      return;
    }

    if (penanda == kunciSuhuRuang) {
      suhuRuang.dariFoto.add(index);
      suhuRuang.bacaanMesin[index] = bacaan;
      suhuRuang.cek.tandai('$index', suhuRuang.ctl[index].text);

      return;
    }

    final baris = _barisNomor(penanda);
    baris.dariFoto.add(index);
    baris.bacaanMesin[index] = bacaan;
    baris.cek.tandai('$index', baris.pembacaanCtl[index].text);
  }

  void bacaUlang() {
    for (final s in sensor) {
      s.bacaUlang();
    }
    indikator.bacaUlang();
    suhuRuang.bacaUlang();
  }

  void tambahSensor() => sensor.add(
    BarisSensorState(jumlahPengulangan: bentuk.pengulangan.length),
  );

  void hapusSensor(int index) {
    if (index < 0 || index >= sensor.length) return;
    sensor.removeAt(index).dispose();
  }

  void dispose() {
    titikCtl.dispose();
    for (final s in sensor) {
      s.dispose();
    }
    indikator.dispose();
    suhuRuang.dispose();
  }

  static String _angka(double n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();
}

/// Seluruh isian grid satu sesi — daftar set point.
class GridSensorState {
  GridSensorState({required this.bentuk, int jumlahSetPointAwal = 1}) {
    for (var i = 0; i < jumlahSetPointAwal; i++) {
      setPoint.add(SetPointGridState(bentuk: bentuk));
    }
  }

  final GridSensorBentuk bentuk;
  final List<SetPointGridState> setPoint = [];

  /// Set point yang layak dikirim. Yang benar-benar kosong dibuang di sini —
  /// backend mengabaikannya juga, tapi mengirimnya cuma bikin payload gemuk
  /// dan bikin daftar `belum_dihitung` penuh baris yang teknisi memang nggak
  /// berniat isi.
  List<SetPointGridState> get setPointTerisi =>
      setPoint.where((sp) => !sp.kosongSemua).toList();

  /// Semua peringatan pra-kirim, sudah berlabel set point-nya.
  List<String> peringatan(String? merkKalibrator) {
    final pesan = <String>[];
    for (var i = 0; i < setPoint.length; i++) {
      final sp = setPoint[i];
      if (sp.kosongSemua) continue;
      final label = sp.titikUkur == null
          ? 'Set Point ${i + 1}'
          : 'Set Point ${SetPointGridState._angka(sp.titikUkur!)} °C';
      for (final p in sp.peringatan(merkKalibrator)) {
        pesan.add('$label: $p');
      }
    }
    return pesan;
  }

  void bacaUlang() {
    for (final sp in setPoint) {
      sp.bacaUlang();
    }
  }

  void tambahSetPoint() => setPoint.add(SetPointGridState(bentuk: bentuk));

  /// Set point tujuan satu lembar foto: yang pertama belum punya pembacaan,
  /// kalau tidak ada dibuatkan baru (satu lembar kertas = satu set point).
  /// `baru` = set point-nya baru dibuat di sini.
  ({SetPointGridState sp, bool baru}) setPointUntukFoto() {
    for (final sp in setPoint) {
      if (sp.tanpaPembacaan) return (sp: sp, baru: false);
    }
    tambahSetPoint();
    return (sp: setPoint.last, baru: true);
  }

  void hapusSetPoint(int index) {
    if (index < 0 || index >= setPoint.length) return;
    setPoint.removeAt(index).dispose();
  }

  /// `measurements[]` siap kirim.
  ///
  /// Baris **Suhu Ruang sekarang ikut dikirim**. Dulu nggak, karena backend
  /// belum punya tempat menampungnya — dan mengirim ke tempat yang nggak ada
  /// berarti angkanya hilang tanpa satu pun pesan. Sekarang tempatnya ada:
  /// `raw_measurements.peran_sensor = 'suhu_ruang'`.
  ///
  /// Yang TETAP berlaku: angkanya cuma DICATAT, nggak ikut ngitung apa pun.
  /// Di master dia nol konsumen — nol rumus membacanya — jadi membuatnya
  /// berpengaruh justru bikin hasil aplikasi beda dari hitungan lab di kertas.
  /// Yang kecetak di sertifikat itu Suhu Ruangan awal/akhir di blok Kondisi
  /// Lingkungan; nama mirip, hal beda.
  /// Deret tebakan mesin siap kirim, sejajar indeks sama deret angkanya.
  ///
  /// Balikin `null` — bukan deret berisi null — kalau nggak ada satu pun sel
  /// yang datang dari foto. Kunci kosong yang tetap terkirim bikin pembacanya
  /// mengira ada jalur kamera di baris itu, dan buat baris grid yang jumlahnya
  /// sampai 40 per set point, itu juga beban yang nggak dibayar apa pun.
  ///
  /// Panjangnya SELALU sepanjang deret angkanya. Server membaca
  /// `$deret[$urutan]` dengan indeks yang sama persis, jadi deret yang
  /// dirapatkan bikin tebakan Repeat 3 tercatat sebagai tebakan Repeat 1 —
  /// pasangan yang salah, tanpa satu pun error.
  Map<String, dynamic>? _ocr(
    String kunci,
    Map<int, BacaanMesin> bacaan,
    int panjang,
  ) {
    if (bacaan.isEmpty) return null;

    return {
      kunci: [for (var i = 0; i < panjang; i++) bacaan[i]?.toJson()],
    };
  }

  /// `pembacaan_teks`: teks apa adanya tiap pembacaan, sejajar [nilai]. `null`
  /// bila tidak ada satu pun yang terbaca sebagai angka.
  Map<String, dynamic>? _teksAsli(
    List<TextEditingController> ctl,
    List<double?> nilai,
  ) {
    final teks = <String?>[
      for (var i = 0; i < nilai.length; i++)
        nilai[i] != null && ctl[i].text.trim().isNotEmpty
            ? ctl[i].text.trim()
            : null,
    ];
    if (teks.every((t) => t == null)) return null;

    return {'pembacaan_teks': teks};
  }

  List<Map<String, dynamic>> payload({
    required String satuan,
    required bool pakaiChannel,
  }) {
    final hasil = <Map<String, dynamic>>[];

    for (final sp in setPointTerisi) {
      final grid = <Map<String, dynamic>>[];
      for (final s in sp.sensorTerisi) {
        grid.add({
          'no': s.no,
          if (pakaiChannel && s.channel != null) 'channel': s.channel,
          // Dikirim penuh sepanjang kolom, termasuk null-nya. Backend yang
          // menyaring; layar nggak boleh menggeser nomor pengulangan.
          'pembacaan': s.pembacaan,
          // Teks apa adanya (nol belakang koma utuh); server lama mengabaikan.
          ...?_teksAsli(s.pembacaanCtl, s.pembacaan),
          ...?_ocr('ocr', s.bacaanMesin, s.pembacaan.length),
        });
      }

      hasil.add({
        'titik_ukur': sp.titikUkur,
        'satuan': satuan,
        if (grid.isNotEmpty) 'sensor_grid': grid,
        if (!sp.indikator.kosongSemua) 'indikator': sp.indikator.nilai,
        if (!sp.indikator.kosongSemua)
          ...?_ocr(
            'indikator_ocr',
            sp.indikator.bacaanMesin,
            sp.indikator.nilai.length,
          ),
        if (!sp.suhuRuang.kosongSemua) 'suhu_ruang': sp.suhuRuang.nilai,
        if (!sp.suhuRuang.kosongSemua)
          ...?_ocr(
            'suhu_ruang_ocr',
            sp.suhuRuang.bacaanMesin,
            sp.suhuRuang.nilai.length,
          ),
      });
    }

    return hasil;
  }

  void dispose() {
    for (final sp in setPoint) {
      sp.dispose();
    }
  }
}
