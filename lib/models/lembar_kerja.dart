/// Bentuk baku Lembar Kerja (SIDIK-FM-CAL-0509_Rev.4), hasil
/// `GET /api/calibrations/lembar-kerja`.
///
/// **Kolomnya sengaja NGGAK di-hardcode di sini.** Backend yang punya definisi
/// formulirnya, dan responsnya udah beda sendiri per role — teknisi nggak
/// pernah nerima kolom administratif (Order Number, Calibration Methode,
/// Thermohygro used) sama sekali, bukan cuma disembunyiin. Jadi kalau
/// formulirnya direvisi (Rev.5, dst), layar input ikut berubah tanpa rilis
/// mobile baru.
library;

import '../core/utils/parse_list.dart';
import 'titik_sesi.dart';

/// Tipe kolom yang dikenali layar input. Tipe asing dari backend dianggap
/// [teks] — kolom baru tetap kelihatan & bisa diisi, nggak bikin layar kosong.
enum TipeField {
  teks,
  teksPanjang,
  angka,
  tanggal,
  pilihan,
  centang,

  /// Satu kotak, BEBERAPA angka — dikirim sebagai daftar, bukan teks.
  ///
  /// Lembar Timbangan yang pertama memakainya: tiap titik akurasi ditimbang
  /// dengan susunan keping yang berbeda (`20`, `20+20`, `20+20+10`), dan
  /// urutannya MENGIKAT — slot pertama dapat `ci` = 10 di varian substitusi
  /// dan jadi satu-satunya sumber `u` standar, jadi keping yang mendarat di
  /// slot yang salah menggeser budget tanpa satu pun error.
  ///
  /// Enam kotak terpisah per baris (Mass 1..6 seperti master) sudah dicoba dan
  /// dibuang: enam puluh kotak yang lima per enamnya kosong, di layar HP.
  ///
  /// Isinya dipecah `pecahDaftarAngka` — dan koma di situ koma DESIMAL, bukan
  /// pemisah.
  daftarAngka;

  static TipeField fromApi(String value) => switch (value) {
    'teks' => TipeField.teks,
    'teks_panjang' => TipeField.teksPanjang,
    'angka' => TipeField.angka,
    'tanggal' => TipeField.tanggal,
    'pilihan' => TipeField.pilihan,
    'centang' => TipeField.centang,
    'daftar_angka' => TipeField.daftarAngka,
    _ => TipeField.teks,
  };
}

/// Dari mana isi kolom datang. `otomatis` = ketarik dari data lain (alat,
/// pelanggan, akun yang login) dan **read-only** di layar.
enum SumberField {
  manual,
  otomatis,
  masterAlat,
  masterStandar,
  masterRuangan,
  masterMetode,

  /// Unit thermohygro yang tercetak di formulir. Pilihannya ikut di respons
  /// (`pilihan`, berkelompok Insitu/Inlab) — jadi layar nggak perlu narik
  /// `GET /standards` lalu nyaring sendiri mana yang thermohygro.
  masterThermohygro;

  static SumberField fromApi(String? value) => switch (value) {
    'otomatis' => SumberField.otomatis,
    'master_alat' => SumberField.masterAlat,
    'master_standar' => SumberField.masterStandar,
    'master_ruangan' => SumberField.masterRuangan,
    'master_metode' => SumberField.masterMetode,
    'master_thermohygro' => SumberField.masterThermohygro,
    _ => SumberField.manual,
  };

  /// Kolom yang isinya ketarik sistem — teknisi lihat, nggak ngetik.
  bool get readOnly => this == SumberField.otomatis;
}

/// Satu pilihan di kolom bertipe [TipeField.pilihan] yang daftarnya udah
/// dipatok backend (mis. Location: In lab / Insitu).
class PilihanField {
  const PilihanField({
    required this.nilai,
    required this.label,
    this.grup,
  });

  final String nilai;
  final String label;

  /// Kepala kelompok, mis. `Insitu` / `Inlab` di "6. Thermohygro used".
  /// Null = pilihan datar tanpa pengelompokan.
  ///
  /// Di kertas keempat unit thermohygro itu dipisah dua baris berlabel, dan
  /// pemisahan itu bukan hiasan: Insitu berarti unit yang dibawa ke lokasi
  /// pelanggan, Inlab yang tinggal di lab. Teknisi milih berdasarkan itu.
  final String? grup;

  factory PilihanField.fromJson(Map<String, dynamic> json) => PilihanField(
    nilai: '${json['nilai']}',
    label: json['label'] as String? ?? '${json['nilai']}',
    grup: json['grup'] as String?,
  );
}

/// Satu baris tabel "STANDARD" yang TERCETAK di lembar kerja.
///
/// Bukan hasil pilih dari katalog: kelima barisnya udah ada di formulirnya,
/// teknisi cuma nyentang Usage Check. [standardId] null berarti standar itu
/// belum kedaftar di master lab — barisnya tetap tampil (biar nggak ada
/// standar yang diam-diam hilang dari lembar resmi), tapi centangnya nggak
/// bisa ditautkan ke data master.
class BarisStandar {
  const BarisStandar({
    required this.label,
    required this.standardId,
    required this.terdaftar,
    this.labelCetak,
    this.serialNumber,
    this.noSertifikat,
    this.tertelusurKe,
  });

  final String label;

  /// Tulisan baris ini di lembar CETAK, kalau beda dari [label].
  ///
  /// Lembar Conductivity `Rev.5` masih menulis nominal botol lama
  /// (`Std Solution 84 µS`) dan readout lama (`Victor 14+`), sementara master
  /// sudah pindah ke larutan & alat yang sekarang. Yang dicentang tetap alat
  /// yang benar; yang dibaca teknisi tetap tulisan yang ada di kertas.
  final String? labelCetak;
  final int? standardId;
  final bool terdaftar;
  final String? serialNumber;
  final String? noSertifikat;
  final String? tertelusurKe;

  factory BarisStandar.fromJson(Map<String, dynamic> json) => BarisStandar(
    label: json['label'] as String? ?? '—',
    labelCetak: json['label_cetak'] as String?,
    standardId: (json['standard_id'] as num?)?.toInt(),
    terdaftar: json['terdaftar'] as bool? ?? (json['standard_id'] != null),
    serialNumber: json['serial_number'] as String?,
    noSertifikat: json['no_sertifikat'] as String?,
    tertelusurKe: json['tertelusur_ke'] as String?,
  );
}

/// Syarat TAMPIL satu kolom — dibaca "gambar kolom ini cuma kalau kolom [kode]
/// isinya salah satu dari [nilai]".
///
/// Datang dari `tampil_kalau` di kontrak field (backend:
/// `CalibrationProfile::TAMPIL_KALAU_INSITU` / `…_INLAB`). Sengaja GENERIK —
/// nggak kenal satu pun nama kolom — karena layar lembar kerja dulu
/// nge-hardcode `grup.first.kode == 'lokasi_nama'` buat mutusin kotak itu
/// digambar apa nggak. Akibatnya kolom bersyarat BERIKUTNYA nggak bisa dipasang
/// dari backend doang: satu kolom baru = satu rilis APK, dan teknisi yang belum
/// update nggak lihat kotaknya sama sekali.
///
/// [nilai] itu nilai API-nya (`lab` / `onsite`), BUKAN labelnya — label boleh
/// diseragamkan kapan aja (`In lab` → `Inlab`) tanpa mutusin aturan tampilnya.
class SyaratTampil {
  const SyaratTampil({required this.kode, required this.nilai});

  final String kode;
  final List<String> nilai;

  /// `null` kalau kuncinya nggak ada atau bentuknya nggak kebaca — server lama
  /// yang belum ngirim `tampil_kalau` sama sekali, atau isinya nggak lengkap.
  /// Jatuh ke "selalu tampil", persis perilaku sebelum penanda ini ada: kotak
  /// yang kegambar padahal nggak berlaku cuma ganggu, kotak yang ILANG bikin
  /// teknisi nggak bisa nyelesein lembarnya dan nggak tau kenapa.
  static SyaratTampil? fromJson(Object? json) {
    if (json is! Map) return null;

    final kode = json['kode'];
    if (kode is! String || kode.isEmpty) return null;

    final mentah = json['nilai'];
    final nilai = [
      for (final n in (mentah is List ? mentah : const []))
        if (n != null) '$n',
    ];
    if (nilai.isEmpty) return null;

    return SyaratTampil(kode: kode, nilai: nilai);
  }

  /// Syaratnya kepenuhan kalau kolom acuannya lagi berisi [nilaiSekarang]?
  ///
  /// `null` (kolom acuannya nggak ketemu / belum keisi) dianggap **kepenuhan**:
  /// kotaknya tetap digambar. Nyembunyiin kotak gara-gara kolom acuannya nggak
  /// kebaca berarti teknisi kehilangan isian yang seharusnya dia isi — dan
  /// karena yang disembunyiin juga DIKOSONGIN (lihat
  /// `LembarKerjaState.bersihkanFieldTersembunyi`), tebakan yang salah di sini
  /// bukan cuma soal tampilan.
  bool dipenuhi(String? nilaiSekarang) =>
      nilaiSekarang == null || nilai.contains(nilaiSekarang);
}

/// Satu kolom di lembar kerja.
class FieldLembarKerja {
  const FieldLembarKerja({
    required this.kode,
    required this.label,
    required this.tipe,
    required this.sumber,
    required this.wajib,
    this.satuan,
    this.satuanDari,
    this.pilihan = const [],
    this.catatan,
    this.tampilKalau,
    this.diLuarKertas = false,
  });

  /// Kode yang dipakai di payload, mis. `suhu_awal` atau `equipment.merk`.
  /// Yang bertitik = kolom turunan (read-only), bukan kunci payload.
  final String kode;

  final String label;
  final TipeField tipe;
  final SumberField sumber;
  final String? satuan;

  /// Kode field PILIHAN di lembar yang sama yang menentukan satuan kolom ini
  /// (Anak Timbangan: `spesifikasi_alat.anak_timbangan.satuan`, g/kg). Kalau
  /// field itu sudah dipilih, labelnya ikut; kalau belum, jatuh ke [satuan].
  final String? satuanDari;
  final List<PilihanField> pilihan;

  /// Kalimat penjelas dari backend, ditampilin apa adanya di bawah kolomnya.
  /// Dipakai kolom yang butuh alasan kenapa dia ada — mis. kolom di luar
  /// kertas, yang teknisi nggak akan nemu waktu nyocokin layar ke lembarnya.
  final String? catatan;

  /// **Backend selalu ngirim `false`.** Disimpen apa adanya, bukan diabaikan,
  /// biar kalau suatu saat ada kolom yang beneran wajib, layarnya udah siap —
  /// tapi tombol kirim tetap nggak pernah dikunci sama field ini (lihat
  /// docblock `LembarKerjaTemplate` di backend).
  final bool wajib;

  /// Kolom turunan kayak `equipment.merk` — diisi sistem dari alat yang
  /// dipilih, bukan dikirim balik sebagai kunci payload sendiri.
  ///
  /// `spesifikasi_alat.*` DIKECUALIKAN: titiknya di situ artinya
  /// PENGELOMPOKAN, bukan turunan. Rentang ukur, kapasitas, dan resolusi
  /// diketik teknisi dari badan alatnya — dulu ditarik otomatis dari master
  /// (`equipment.range_resolusi`), dan buat alat berskala dua (`%T` dan `nm`)
  /// master cuma bisa jawab separuh.
  bool get turunan => kode.contains('.') && !spesifikasiAlat;

  /// Kolom yang masuk ke `spesifikasi_alat` di payload, dikelompokkan lewat
  /// awalan kodenya. Kuncinya bagian sesudah titik.
  bool get spesifikasiAlat => kode.startsWith('spesifikasi_alat.');

  /// Kunci kolom ini di dalam `spesifikasi_alat`.
  String get kunciSpesifikasi => kode.substring('spesifikasi_alat.'.length);

  /// Syarat tampilnya, atau `null` = selalu tampil. Lihat [SyaratTampil].
  final SyaratTampil? tampilKalau;

  /// Kolom ini TIDAK tercetak di kertas lembar kerjanya — dipakai olah data
  /// saja (`di_luar_kertas: true` dari server, mis. Rentang Ukur Timbangan).
  /// Dipakai warna identitas: kolom di luar kertas bukan identitas tercetak,
  /// jadi tidak ikut diwarnai.
  final bool diLuarKertas;

  factory FieldLembarKerja.fromJson(Map<String, dynamic> json) {
    return FieldLembarKerja(
      kode: json['kode'] as String,
      label: json['label'] as String? ?? json['kode'] as String,
      tipe: TipeField.fromApi(json['tipe'] as String? ?? 'teks'),
      sumber: SumberField.fromApi(json['sumber'] as String?),
      wajib: json['wajib'] as bool? ?? false,
      satuan: json['satuan'] as String?,
      satuanDari: json['satuan_dari'] as String?,
      pilihan: parseListAman(json['pilihan'], PilihanField.fromJson),
      catatan: json['catatan'] as String?,
      tampilKalau: SyaratTampil.fromJson(json['tampil_kalau']),
      diLuarKertas: json['di_luar_kertas'] as bool? ?? false,
    );
  }
}

/// Satu baris di tabel hasil — larutan standar yang tercetak di lembar kerja.
class BarisTabelHasil {
  const BarisTabelHasil({
    required this.titikUkur,
    required this.label,
    this.titikDitentukan = true,
    this.petunjukNominal,
    this.desimal,
    this.resolusi,
    this.standardId,
    this.standardNama,
    this.satuan,
    this.eksklusifDengan,
    this.tipe,
  });

  final double titikUkur;
  final String label;

  /// Nominal dari server yang cuma jadi PETUNJUK abu-abu di kotak nominal
  /// (keputusan pemilik 16 Des 2026: kotak nominal mulai KOSONG, diisi
  /// teknisi atau kamera). `null` = baris ini tidak punya nominal server.
  /// Bukan nilai: yang dikirim/dihitung tetap isian teknisi.
  final double? petunjukNominal;

  /// Salinan baris bernominal tetap dengan kotak nominal KOSONG: yang berlaku
  /// jadi isian teknisi ([titikDitentukan] `false`), nominal server turun
  /// jadi [petunjukNominal]. [titikUkur] tetap — itu identitas baris.
  BarisTabelHasil denganNominalKosong() => !titikDitentukan
      ? this
      : BarisTabelHasil(
          titikUkur: titikUkur,
          titikDitentukan: false,
          petunjukNominal: titikUkur,
          label: label,
          desimal: desimal,
          resolusi: resolusi,
          standardId: standardId,
          standardNama: standardNama,
          satuan: satuan,
          eksklusifDengan: eksklusifDengan,
          tipe: tipe,
        );

  /// Salinan baris ini dengan titik & label baru, sisanya diwarisi.
  ///
  /// Dipakai lembar yang titiknya boleh diatur teknisi (`titik_bisa_diubah`):
  /// yang berubah cuma NILAI titiknya — satuan, resolusi, desimal, dan standar
  /// acuannya tetap milik bentuk dari backend, karena tiga hal itu properti
  /// alat & kalibratornya, bukan pilihan teknisi.
  ///
  /// [eksklusifDengan] sengaja TIDAK ikut: pasangan eksklusif nunjuk titik lain
  /// yang mungkin sudah nggak ada di daftar baru, dan pasangan yang nunjuk
  /// titik hantu bikin barisnya terkunci selamanya tanpa alasan yang kelihatan.
  BarisTabelHasil salinDenganTitik(double titik, String labelBaru) =>
      BarisTabelHasil(
        titikUkur: titik,
        // Angka yang diketik teknisi itu set point beneran, bukan penanda
        // posisi — apa pun asal barisnya.
        titikDitentukan: true,
        label: labelBaru,
        desimal: desimal,
        resolusi: resolusi,
        standardId: standardId,
        standardNama: standardNama,
        satuan: satuan,
        tipe: tipe,
      );

  /// Jenis isian baris ini kalau BUKAN angka biasa.
  ///
  /// Sejauh ini cuma `jam` yang dipakai — baris `Time` di lembar Autoklaf,
  /// yang tiap kolomnya diisi jam sterilisasi (`HH:mm`), bukan hasil ukur.
  ///
  /// `null` = baris angka seperti delapan alat lain, dan seluruh perilaku lama
  /// jalan persis kayak sebelumnya.
  ///
  /// Ditaruh di BARIS, bukan di tabel: satu tabel Autoklaf memuat baris jam DAN
  /// baris angka sekaligus, jadi jenisnya properti baris.
  final String? tipe;

  /// Satuan baris INI, buat alat yang nyampur satuan dalam satu lembar.
  ///
  /// Conductivity baca 25 & 1412 dalam µS/cm tapi 111 dalam mS/cm — lembarnya
  /// ngirim `satuan: null` di level atas plus `satuan_campuran: true`, dan
  /// satuan yang bener nempel di tiap baris. Ambil dari level lembar = seluruh
  /// kolom salah label.
  ///
  /// `null` = alat bersatuan seragam (pH, Turbidimeter, Chlorine,
  /// Refractometer); layar jatuh ke satuan lembar seperti biasa.
  final String? satuan;

  /// Titik ukur baris pasangan yang **meniadakan** baris ini, atau `null`.
  ///
  /// Titik tengah Conductivity punya dua bentuk buat botol larutan yang SAMA:
  /// `1412 µS/cm` dan `1,412 mS/cm`. Teknisi ngisi salah satu, nggak pernah
  /// dua-duanya — kalau dua-duanya keisi, sistem nerima dua nilai buat satu
  /// botol dan sertifikatnya jadi ambigu.
  ///
  /// Nilainya `titik_ukur` pasangannya, jadi layar bisa nyari barisnya tanpa
  /// perlu id tambahan.
  final double? eksklusifDengan;

  /// Larutan standar yang TERCETAK berpasangan sama titik ini di formulir —
  /// titik 7,00 pakai pH Buffer Solution 7, titik 100 NTU pakai botol 100 NTU.
  ///
  /// Dulu nggak ada, dan teknisi milih sendiri per titik dari dropdown berisi
  /// seluruh master standar. Salah pilih nggak kelihatan salah di layar: sesi
  /// pH 7 Agt 2026 kepilih Buffer 4 di titik 7,00, dan baru ketahuan di
  /// sertifikat sebagai Correction `-2,99` (= 4,0092 − 7,00).
  ///
  /// Null = backend nggak nemu standarnya di master (belum didaftarin, atau
  /// alatnya emang nggak punya pasangan tetap). Layar jatuh ke pilihan manual
  /// buat titik itu doang.
  final int? standardId;

  /// Nama standar pasangannya, buat ditampilin tanpa nunggu `GET /standards`.
  final String? standardNama;

  /// Jumlah desimal resolusi titik ini (Turbidimeter: 2/1/0 buat 1/100/1000
  /// NTU). Dipakai [formatNilai] buat mad pembacaan ke resolusi tanpa buang nol
  /// belakang — `4,60` tetap `4,60`. `null` = alat resolusi seragam (mis. pH),
  /// layar jatuh ke perilaku lama.
  final int? desimal;
  final double? resolusi;

  /// Set point baris ini SUDAH ditentukan bentuknya.
  ///
  /// `false` = kertasnya mencetak baris itu KOSONG, dan angkanya ditulis
  /// teknisi di lapangan. Sejauh ini cuma lembar TIDS
  /// (`SIDIK-FM-CAL-0506 Rev.4`): tujuh baris `Setpoint` tanpa satu angka pun
  /// tercetak, beda dari lembar pH (4/7/10) atau Turbidimeter (1/100/1000).
  ///
  /// ## Kenapa ini nggak cukup dijawab `titikUkur` yang nullable
  ///
  /// Baris tanpa set point tetap butuh IDENTITAS — dia kotak isian yang harus
  /// bisa dibedakan dari enam baris lain di tabel yang sama. Jadi [titikUkur]
  /// tetap berisi (nomor barisnya, dari `nomor`), dan penanda ini yang bilang
  /// angka itu **penanda posisi, bukan set point**.
  ///
  /// Yang membaca ini wajib memakai `TitikState.titikUkurEfektif` waktu
  /// menyusun payload. Mengirim [titikUkur] apa adanya menerbitkan set point
  /// "1 °C … 7 °C" — angka yang nggak pernah diketik siapa pun, dan nggak
  /// ditolak apa pun.
  final bool titikDitentukan;

  /// Kunci `titik_ukur` yang ADA tapi berisi `null` beda artinya dari kunci
  /// yang NGGAK DIKIRIM sama sekali, dan bedanya menentukan:
  ///
  ///  - **Ada, berisi null** — pernyataan sengaja: "set point baris ini
  ///    ditentukan teknisi". Cuma lembar TIDS yang begitu. Barisnya dipakai,
  ///    ditandai [titikDitentukan] `false`.
  ///  - **Nggak ada** — baris cacat. Dilempar, dan `parseListAman` membuang
  ///    barisnya sambil membiarkan tabel lainnya tetap tampil. Perilaku ini
  ///    sudah dijaga `lembar_kerja_test.dart`, dan sengaja dipertahankan:
  ///    bentuk yang rusak sebagian nggak boleh menjatuhkan seluruh formulir.
  ///
  /// Cast keras di sini dulu membuang SELURUH baris lembar TIDS — ketujuhnya,
  /// di dua tabel sekaligus — dan lembarnya terbuka dengan dua kepala tabel
  /// tanpa satu pun kotak isian, tanpa satu pun error.
  factory BarisTabelHasil.fromJson(Map<String, dynamic> json) {
    final titik = json['titik_ukur'];

    if (!json.containsKey('titik_ukur')) {
      throw const FormatException(
        'Baris tabel tanpa kunci `titik_ukur` — baris cacat, bukan set point '
        'yang sengaja dikosongkan.',
      );
    }

    // Kuncinya ADA tapi isinya bukan angka dan bukan null — itu bentuk yang
    // rusak, bukan pernyataan "diisi teknisi".
    //
    // Dibedakan karena akibat menyamakannya mahal: barisnya lolos sebagai
    // baris TIDS, kotak `Setpoint`-nya digambar KOSONG, dan set point yang
    // dikirim server ke HP hilang tanpa satu pun tanda. Baris yang dibuang
    // setidaknya kelihatan hilang.
    if (titik != null && titik is! num) {
      throw FormatException(
        'Baris tabel `titik_ukur`-nya bukan angka (${titik.runtimeType}) — '
        'baris cacat. Null yang disengaja tetap diterima.',
      );
    }

    return BarisTabelHasil(
        titikUkur: titik is num
            ? titik.toDouble()
            : ((json['nomor'] as num?)?.toDouble() ?? 0),
        titikDitentukan: titik is num,
        label: json['label'] as String? ?? '${json['titik_ukur']}',
        desimal: (json['desimal'] as num?)?.toInt(),
        resolusi: (json['resolusi'] as num?)?.toDouble(),
        standardId: (json['standard_id'] as num?)?.toInt(),
        standardNama: json['standard_nama'] as String?,
        satuan: json['satuan'] as String?,
        eksklusifDengan: (json['eksklusif_dengan'] as num?)?.toDouble(),
        tipe: json['tipe'] as String?,
    );
  }
}

/// Satu kolom di dalam sel tabel hasil. Tiap sel isinya DUA angka (pH & °C),
/// jadi ini yang nentuin ada berapa kotak per pengulangan.
class KolomTabelHasil {
  const KolomTabelHasil({
    required this.kode,
    required this.label,
    this.satuan,
  });

  /// `pembacaan` atau `suhu` — dipetakan ke kunci payload per tahap.
  final String kode;
  final String label;
  final String? satuan;

  factory KolomTabelHasil.fromJson(Map<String, dynamic> json) =>
      KolomTabelHasil(
        kode: json['kode'] as String,
        label: json['label'] as String? ?? json['kode'] as String,
        satuan: json['satuan'] as String?,
      );
}

/// Kolom kiri yang nilainya SAMA buat seluruh tabel, dan di lembar cetak
/// digambar sebagai satu sel yang kegabung ke bawah.
///
/// Blok %T yang pertama punya: `λ (nm)` = `560`. Itu bukan data per baris —
/// seluruh titik %T diukur di panjang gelombang yang sama, dan angkanya bagian
/// dari identitas tabelnya.
class KolomTetap {
  const KolomTetap({required this.label, required this.nilai});

  final String label;
  final String nilai;

  factory KolomTetap.fromJson(Map<String, dynamic> json) => KolomTetap(
    label: json['label'] as String? ?? '',
    nilai: '${json['nilai'] ?? ''}',
  );
}

/// Satu tabel hasil: Before atau After adjustment.
class TabelHasil {
  const TabelHasil({
    required this.tahap,
    required this.judul,
    required this.baris,
    required this.kolom,
    required this.pengulangan,
    this.barisPerSatuan = const {},
    this.nomorBaris = false,
    this.judulNilai,
    this.judulPengulangan,
    this.prefiksPengulangan,
    this.pengulanganPerBaris,
    this.kolomTetap,
    this.catatan,
    this.sumbuPengulangan = 'kolom',
    this.slotCetak = const [],
    this.judulNilaiPerMode = const {},
    this.judulPengulanganPerMode = const {},
    this.pengulanganArah = const {},
    this.tanpaTempatSimpan = false,
    this.simpanKe,
    this.titikBisaDiubah = false,
    this.grup,
    this.peran,
    this.parameter,
    this.chamberPerBaris = const {},
    this.kolomBaris = const [],
    this.offsetKunci,
    this.tampilKalau,
    this.terlipat = false,
    this.pindaiFoto,
    this.kumulatif = false,
  });

  /// Syarat tampil TABEL ini — kosakata yang sama dengan field.
  ///
  /// Flowmeter memakai satu lembar untuk dua metode (UFM & Gravimetri, kertas
  /// 0538); tabel khusus metode ditandai server dengan `tampil_kalau`. Dulu
  /// penanda ini hanya dibaca di field, jadi kedua set tabel tergambar
  /// bersamaan dan teknisi tidak tahu yang mana yang diisi (audit 6 Okt 2026).
  /// Null = selalu tampil.
  final SyaratTampil? tampilKalau;

  /// Tabel ini digambar TERLIPAT (bisa dibuka) secara bawaan.
  ///
  /// TITS: kertas 0505 cuma punya satu tabel, sementara lembar app membawa
  /// tabel "Before Adjustment" yang tidak dihitung maupun dicetak. Keputusan
  /// pemilik 6 Okt 2026: dilipat, JANGAN dihapus — isiannya tetap tersimpan dan
  /// tetap bisa dibuka saat pemeriksaan.
  final bool terlipat;

  /// `sebelum_adjustment` / `sesudah_adjustment`.
  final String tahap;
  final String judul;
  final List<BarisTabelHasil> baris;
  final List<KolomTabelHasil> kolom;

  /// Baris tabel per satuan alat — cuma Refractometer yang ngirim ini.
  ///
  /// Satuan alat nentuin titik standarnya, bukan cuma koefisien suhunya:
  /// larutan fisik yang sama dibaca **2,5 °Brix** atau **1,33659 n20D**
  /// (`BSAG2.5-0034`). Tanpa ini, sesi °Brix ngirim `titik_ukur: 1,33659`
  /// bareng `satuan: "°Brix"` — nilai standar satu skala, pembacaan skala lain.
  ///
  /// Backend ngirim SEMUA set sekaligus, bukan lembar kerjanya diambil ulang
  /// tiap satuan diganti: satuannya dipilih di dalam formulir ini, jadi waktu
  /// bentuknya diambil backend belum tahu mana yang bakal dipakai — dan ngambil
  /// ulang bakal ngereset semua yang udah diketik teknisi di lapangan.
  ///
  /// Kosong = alat satu satuan; [baris] yang dipakai, persis kayak dulu.
  final Map<String, List<BarisTabelHasil>> barisPerSatuan;

  /// Baris buat [satuan], jatuh ke [baris] kalau satuannya nggak dikenal —
  /// bukan bikin tabel kosong. Alat satu satuan lewat sini juga.
  List<BarisTabelHasil> barisUntuk(String satuan) =>
      barisPerSatuan[satuan] ?? baris;

  /// Geser kunci baris tabel ini supaya nggak rebutan dengan tabel lain di
  /// lembar yang sama. Null = kunci biasa (nilai titik ukurnya).
  ///
  /// Lembar TIMBANGAN yang bikin ini perlu, dan tabrakannya nyata bukan
  /// teoretis: blok Accuracy sesi contoh memuat titik 50 kg & 100 kg,
  /// sementara blok Repeatability memuat Middle 50 kg & Maximum 100 kg. Dua
  /// tabel, empat baris, DUA kunci — jadi baris keterulangan dan baris akurasi
  /// berbagi satu `TitikState`, dan angka yang diketik di salah satunya muncul
  /// di kotak satunya lagi.
  ///
  /// Kelas kegagalan yang sama sudah pernah kejadian di Thermohygrometer (set
  /// point `50` ada di blok suhu DAN blok kelembapan), dan di sana ditutup
  /// dengan offset yang dihitung dari urutan parameter. Yang itu terikat ke
  /// `berpasangan`; ini bentuk umumnya — tabel yang menyebut offsetnya sendiri.
  ///
  /// Kuncinya jadi `offsetKunci + indeks baris`, jadi nilainya nggak perlu
  /// punya arti — cukup nggak bertabrakan. Yang dikirim ke server tetap
  /// `titik_ukur` aslinya; kunci ini cuma hidup di dalam layar.
  final int? offsetKunci;

  /// Tombol `FOTO TABEL INI` boleh digambar di atas tabel INI?
  ///
  /// Null = server nggak menyebut apa-apa buat tabel ini, dan itu keadaan
  /// normal buat dua puluh lembar yang lain: gerbangnya balik ke penanda
  /// tingkat-lembar (`pindai_foto.lokal`), persis kayak sebelum kunci ini ada.
  ///
  /// Penanda ini cuma bisa MENYEMPITKAN, nggak pernah melebarkan. `true` di
  /// sini nggak menyalakan tombol di lembar yang `pindai_foto.lokal`-nya mati
  /// — dia cuma berhenti mematikannya. Arahnya sengaja satu: kalau suatu saat
  /// lembar dimatikan di tingkat lembar, nggak ada satu tabel pun yang
  /// diam-diam kebal.
  ///
  /// Lembar TIMBANGAN yang bikin ini perlu, dan bedanya ada di KERTASNYA:
  ///
  ///  - blok **Repeatability** grid sempurna — nomor `1`..`10` turun di kolom
  ///    `No.`, dua kapasitas berjajar ke samping, masing-masing dengan
  ///    sub-kolom `Zero (kg)` & `Reading (kg)`. Ketiga jangkarnya tercetak.
  ///  - blok **Accuracy** BUKAN grid — di kertas dia daftar menurun:
  ///    `z1`, `m1`, `m1'`, `z2`, `m2`, `m2'`, `z3`, … Pembedanya TULISAN per
  ///    baris, bukan nomor kolom, jadi pemeta yang ada nggak punya sumbu buat
  ///    menjangkarnya.
  ///
  /// Menyalakan dua-duanya nggak balik error: yang muncul persis gejala yang
  /// dicatat §12 permintaan 7 — *"tabelnya dikenali, tapi selnya masih
  /// kosong"* — dan teknisi menyangka fotonya yang kurang terang, lalu
  /// mengulang jepretan sampai menyerah.
  final bool? pindaiFoto;

  /// Angka yang diketik itu massa KUMULATIF di timbangan (`M0`..`M10`,
  /// lembar piston volume `SIDIK-FM-CAL-0528`/`0529`) — bukan sepuluh
  /// pembacaan yang berdiri sendiri.
  ///
  /// Yang dihitung server adalah selisihnya, `M_i − M_{i−1}`. Satu digit salah
  /// ketik di M1..M9 (30,1368 → 30,7368) tidak menggeser rata-rata sama
  /// sekali — selisih berurutan saling meniadakan — jadi tidak ada yang
  /// kelihatan janggal di layar, padahal dua selisih di kiri-kanannya
  /// melenceng 0,6 g ke arah berlawanan. Karena itu layar WAJIB menggambar
  /// selisihnya di bawah tiap kotak.
  final bool kumulatif;

  /// Nomor Repeat yang tercetak di lembar kerja, biasanya 1..5.
  final List<int> pengulangan;

  /// Kolom "No." di kiri tabel — nomor urut baris seperti di lembar cetak.
  final bool nomorBaris;

  /// Kepala kolom nilai standar, mis. `Std Value (λ1)`. Null = pakai label
  /// bawaan layar (`Standard`).
  final String? judulNilai;

  /// Kepala yang memayungi seluruh kolom pengulangan, mis.
  /// `Measurement Result`. Null = nggak ada baris kepala gabungan.
  final String? judulPengulangan;

  /// Awalan nomor pengulangan yang TERCETAK di kertas — `X` bikin `X1 X2 X3`.
  /// Null = pakai `Repeat n` seperti alat lain.
  final String? prefiksPengulangan;

  /// Judul kolom nilai per MODE kalibrasi — cuma TITS yang ngirim.
  ///
  /// Alat itu punya dua mode yang kolomnya BERTUKAR sisi: mode `measure` kolom
  /// kirinya setpoint kalibrator (`Standard Indication`) dan kolom pengulangan
  /// bacaan alat pelanggan; mode `source` kebalikannya. Judul yang salah bikin
  /// teknisi ngisi kolom yang keliru, dan angkanya tetap masuk tanpa error.
  ///
  /// Kosong = alat satu judul; [judulNilai] yang dipakai, persis kayak dulu.
  final Map<String, String> judulNilaiPerMode;

  /// Pasangan [judulNilaiPerMode] buat kepala kolom pengulangan.
  final Map<String, String> judulPengulanganPerMode;

  /// Label kepala tiap nomor pengulangan — `{1: "UP X1", 4: "DOWN X1"}`.
  ///
  /// TITS membaca tiap titik naik tiga kali lalu turun tiga kali, dan arah itu
  /// yang tercetak di kertasnya. Datang dari backend, bukan dihitung layar dari
  /// indeks: kalau lab suatu saat baca empat kali per arah, yang berubah cukup
  /// di sana.
  ///
  /// Kosong = kepala kolom pakai `Repeat n` / prefiks seperti alat lain.
  final Map<int, String> pengulanganArah;

  /// Tabel ini digambar di layar tapi isinya **belum punya tempat di server**.
  ///
  /// Backend menyatakannya eksplisit lewat `simpan_ke: null` — kunci yang
  /// SENGAJA dikirim berisi null, bukan dihilangkan, supaya bedanya dari
  /// "tabel biasa" bisa dibaca. Tabel `Pembacaan Standard` lembar TIDS begitu:
  /// `raw_measurements.tahap` artinya as-found/as-left, bukan standar/UUT, jadi
  /// deret standarnya nggak ada kolomnya.
  ///
  /// Docblock backend-nya mewanti persis: *"Layar HP wajib membaca kunci ini
  /// sebelum menyalakan tombol kirim untuk tabel ini — kalau tidak, teknisi
  /// mengisi 35 kotak yang hilang tanpa pesan apa pun."*
  ///
  /// Kotaknya TIDAK dimatikan: teknisi memang mencatatnya di kertas, dan layar
  /// yang menolak angka yang sudah ada di tangannya lebih membingungkan
  /// daripada layar yang jujur. Yang ditambah keterangannya.
  final bool tanpaTempatSimpan;

  /// KE MANA isi tabel ini disimpan di server — `measurements[].pembacaan`.
  ///
  /// Null berarti dua hal yang berbeda, dan [tanpaTempatSimpan] yang
  /// membedakannya: kuncinya nggak dikirim (lembar biasa, tempatnya bawaan),
  /// atau dikirim berisi null (tabel yang memang belum punya tempat).
  ///
  /// Dibaca, bukan cuma dicatat. Kunci sel di [LembarKerjaState] itu
  /// [kunciTabel] — `pembacaan_uut` buat lembar TIDS — sementara payload-nya
  /// dulu dirakit dari kunci MATI `sesudah_adjustment`. Dua sisi itu nggak
  /// ketemu, dan yang terjadi bukan error: `measurements` terkirim berisi set
  /// point yang benar dengan `pembacaan` NULL SEMUA. Lembarnya penuh di layar,
  /// tombol kirimnya jalan, dan tiga puluh lima angka yang beneran diambil
  /// teknisi di lapangan nggak pernah ada di server.
  final String? simpanKe;

  /// Teknisi boleh menambah, menghapus, dan mengubah titik ukurnya.
  ///
  /// Cuma TITS. Sepuluh alat lain titiknya konstanta (pH 4/7/10, gas
  /// 101/25/50/17,9); di TITS rentang alat pelanggan beda-beda dan [baris] yang
  /// datang cuma SARAN.
  final bool titikBisaDiubah;

  /// Judul kolom nilai buat [mode] yang lagi kepilih, jatuh ke [judulNilai]
  /// kalau modenya belum dipilih atau alatnya nggak bermode.
  String? judulNilaiUntuk(String? mode) =>
      (mode == null ? null : judulNilaiPerMode[mode]) ?? judulNilai;

  /// Pasangan [judulNilaiUntuk] buat kepala kolom pengulangan.
  String? judulPengulanganUntuk(String? mode) =>
      (mode == null ? null : judulPengulanganPerMode[mode]) ?? judulPengulangan;

  /// Berapa kolom pengulangan yang digambar PER BARIS.
  ///
  /// Bedanya sama [pengulangan]: yang itu bentuk DATA-nya, yang ini bentuk
  /// KERTASNYA. Blok %T Spectrophotometer punya enam pengulangan, tapi di
  /// lembar cetak digambar **dua baris X1..X3** per nilai standar — dan dua
  /// baris itu yang dilihat teknisi waktu nyalin angka.
  ///
  /// Datang dari backend, bukan dihitung di layar: motong tiap 3 kolom itu
  /// tebakan yang kebetulan bener buat satu alat, dan bakal salah di alat
  /// berikutnya yang polanya beda. Null = satu baris, seperti biasa.
  final int? pengulanganPerBaris;

  /// Kolom kiri yang di kertas KEGABUNG buat seluruh tabel — di blok %T isinya
  /// `λ (nm)` = `560`, panjang gelombang tempat seluruh titik diukur.
  final KolomTetap? kolomTetap;

  /// Catatan yang tercetak di bawah tabel, mis. `*) Measured at 25°C…`.
  /// Ditampilin apa adanya; ini bagian dari dokumen, bukan tulisan layar.
  final String? catatan;

  /// Arah nomor Repeat di lembar CETAK: `kolom` = berjajar ke kanan (bentuk
  /// pH, `SIDIK-FM-CAL-0509`), `baris` = turun ke bawah (bentuk Conductivity,
  /// `SIDIK-FM-CAL-0510`).
  ///
  /// Datang dari backend, bukan disimpulin layar dari nama alat: dua bentuk itu
  /// sama-sama sah, dan yang tahu bentuk kertasnya cuma profil alatnya.
  /// Bawaannya `kolom` supaya empat alat yang sudah jalan nggak berubah.
  final String sumbuPengulangan;

  /// Kepala kolom "Solution Standard" seperti TERCETAK, dipakai kalau
  /// [pengulanganKeBawah]. Kosong = pakai [baris] seperti biasa.
  final List<SlotCetak> slotCetak;

  /// Nama kelompok tabel — yang bikin dua tabel ber-[tahap] SAMA nggak saling
  /// menimpa.
  ///
  /// Dipakai tiga alat suhu ber-pasangan (Thermocouple, Termometer Gelas,
  /// Thermohygrometer) yang kedua tabelnya sama-sama `sesudah_adjustment` —
  /// yang beda SIAPA yang membaca, bukan tahapnya. Spectrophotometer memakainya
  /// lebih dulu buat tiga blok filter yang `tahap`-nya juga sama.
  final String? grup;

  /// Siapa yang membaca baris tabel ini: `standar` (probe acuan lab) atau
  /// `uut` (alat pelanggan). Null = lembar datar biasa, satu deret per titik.
  final String? peran;

  /// Parameter yang diukur tabel ini: `suhu` / `kelembaban`.
  ///
  /// Cuma Thermohygrometer yang mengirimnya — satu lembar, dua besaran, dua
  /// U95 sendiri-sendiri.
  final String? parameter;

  /// Kolom tambahan yang diisi PER BARIS, di luar kolom pembacaan.
  ///
  /// Sejauh ini cuma `no_probe` di tabel standar Thermocouple: probe standar
  /// mana yang dicelup di set point itu. Bukan hiasan — nomor itu yang
  /// menentukan koreksi probe mana yang dipakai, dan nomor yang nggak menunjuk
  /// probe mana pun bikin server MENAHAN titiknya (bukan mengoreksinya nol).
  ///
  /// Pilihannya bawa `grup` = nama tipe sensornya, jadi layar menyaring dari
  /// situ — bukan menulis ulang "Type N mulai dari 3" di HP. Daftar yang
  /// ditulis tangan menyusut diam-diam waktu probe lab nambah.
  final List<FieldLembarKerja> kolomBaris;

  /// Chamber yang dipakai tiap set point, `{titik_ukur: nama_chamber}`.
  ///
  /// Ditentukan SERVER dari set point-nya (Biobase ≥ 50 %RH, GEA < 50 %RH),
  /// bukan dipilih teknisi — satu sesi memakai dua-duanya sekaligus dan
  /// masing-masing punya stabilitas & homogenitas sendiri. Digambar di sebelah
  /// set point supaya teknisi tahu unit mana yang dipakai baris itu.
  final Map<double, String> chamberPerBaris;

  /// Kunci penyimpanan isian tabel ini di [LembarKerjaState].
  ///
  /// **Cuma lembar PASANGAN yang menyimpang dari [tahap]** — dan batas itu
  /// penting, bukan kehati-hatian berlebihan.
  ///
  /// Yang butuh menyimpang: dua tabel lembar pasangan ber-`tahap` SAMA
  /// (`sesudah_adjustment`) DAN berbaris titik ukur sama. Dikunci ke tahap,
  /// keduanya menulis ke kotak yang sama — angka deret UUT mendarat di kotak
  /// deret standar, dan yang kelihatan cuma satu tabel yang isinya berubah
  /// sendiri waktu tabel satunya diketik.
  ///
  /// Yang TIDAK boleh ikut menyimpang: tiga tabel Spectrophotometer. `tahap`-nya
  /// juga sama dan `grup`-nya juga beda, tapi BARIS titiknya beda — jadi
  /// ketiganya sudah dipisah oleh `titik` map dan nggak pernah bentrok.
  /// Memindahkannya ke `grup` bikin `TitikState.toSubmission()` — yang membaca
  /// SATU kunci utama saja — pulang kosong, dan 24 titik yang sudah diketik
  /// teknisi kekirim sebagai lembar kosong. Sudah kejadian sekali waktu aturan
  /// ini ditulis terlalu longgar; dijaga
  /// `spectrophotometer_lembar_kerja_test.dart`.
  ///
  /// Kunci utamanya sendiri sekarang datang dari [simpanKe]
  /// (`LembarKerjaState.kunciTabelPembacaan`), bukan dipaku
  /// `sesudah_adjustment`. Lembar TIDS kena persis lubang yang dijelaskan di
  /// atas — `tahap`-nya `pembacaan_uut` — cuma tanpa `grup` sama sekali.
  String get kunciTabel => berpasangan ? (grup ?? peran!) : tahap;

  /// Lembar ini membaca DUA deret per titik (standar & UUT).
  bool get berpasangan => peran != null;

  bool get deretStandar => peran == 'standar';

  /// Kolom `no_probe` tabel ini, atau null kalau lembarnya nggak punya.
  FieldLembarKerja? get kolomNoProbe {
    for (final f in kolomBaris) {
      if (f.kode == 'no_probe') return f;
    }

    return null;
  }

  bool get deretUut => peran == 'uut';

  bool get pengulanganKeBawah => sumbuPengulangan == 'baris';

  bool get sebelumAdjustment => tahap == 'sebelum_adjustment';

  /// Nomor pengulangan dipotong jadi baris-baris sesuai [pengulanganPerBaris].
  /// Satu baris utuh kalau backend nggak nyebut apa-apa.
  List<List<int>> get pengulanganPerBarisnya {
    final n = pengulanganPerBaris;
    if (n == null || n <= 0 || n >= pengulangan.length) return [pengulangan];

    return [
      for (var i = 0; i < pengulangan.length; i += n)
        pengulangan.sublist(i, (i + n).clamp(0, pengulangan.length)),
    ];
  }

  factory TabelHasil.fromJson(Map<String, dynamic> json) => TabelHasil(
    tahap: json['tahap'] as String,
    judul: json['judul'] as String? ?? '',
    nomorBaris: json['nomor_baris'] as bool? ?? false,
    judulNilai: json['judul_nilai'] as String?,
    judulPengulangan: json['judul_pengulangan'] as String?,
    prefiksPengulangan: json['prefiks_pengulangan'] as String?,
    pengulanganPerBaris: (json['pengulangan_per_baris'] as num?)?.toInt(),
    kolomTetap: json['kolom_tetap'] == null
        ? null
        : KolomTetap.fromJson(json['kolom_tetap'] as Map<String, dynamic>),
    catatan: json['catatan'] as String?,
    sumbuPengulangan: json['sumbu_pengulangan'] as String? ?? 'kolom',
    slotCetak: parseListAman(json['slot_cetak'], SlotCetak.fromJson),
    baris: parseListAman(json['baris'], BarisTabelHasil.fromJson),
    barisPerSatuan: {
      for (final e in (json['baris_per_satuan'] as Map<String, dynamic>? ??
              const <String, dynamic>{})
          .entries)
        e.key: parseListAman(e.value, BarisTabelHasil.fromJson),
    },
    kolom: parseListAman(json['kolom'], KolomTabelHasil.fromJson),
    pengulangan: (json['pengulangan'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((e) => e.toInt())
        .toList(),
    judulNilaiPerMode: _petaTeks(json['judul_nilai_per_mode']),
    judulPengulanganPerMode: _petaTeks(json['judul_pengulangan_per_mode']),
    // `pengulangan_uut` isinya konsep yang SAMA — tulisan yang tercetak di atas
    // tiap kolom pengulangan — cuma nama kuncinya beda karena lembar TIDS
    // kolomnya UUT, bukan ulangan. Dibaca ke peta yang sama supaya jangkar
    // kolom fotonya ikut hidup; dibiarkan terpisah, kertas TIDS yang nyetak
    // `0" (UUT1)` nggak akan pernah kejangkar dan tiap jepretan pulang nol sel.
    pengulanganArah: {
      ..._arahPengulangan(json['pengulangan_uut']),
      ..._arahPengulangan(json['pengulangan_arah']),
    },
    // Kunci yang ADA tapi berisi null — bukan kunci yang nggak dikirim.
    tanpaTempatSimpan:
        json.containsKey('simpan_ke') && json['simpan_ke'] == null,
    simpanKe: json['simpan_ke'] as String?,
    titikBisaDiubah: json['titik_bisa_diubah'] as bool? ?? false,
    grup: json['grup'] as String?,
    peran: json['peran'] as String?,
    parameter: json['parameter'] as String?,
    chamberPerBaris: _chamberPerBaris(json['chamber_per_baris']),
    kolomBaris: parseListAman(json['kolom_baris'], FieldLembarKerja.fromJson),
    offsetKunci: (json['offset_kunci'] as num?)?.toInt(),
    tampilKalau: SyaratTampil.fromJson(json['tampil_kalau']),
    terlipat: json['terlipat'] == true,
    pindaiFoto: json['pindai_foto'] is bool ? json['pindai_foto'] as bool : null,
    kumulatif: json['kumulatif'] == true,
  );
}

/// Peta `{titik_ukur: chamber}` yang tahan isi aneh.
///
/// Baris yang bentuknya nggak dikenal DIBUANG, bukan bikin seluruh lembar
/// gagal: kunci ini baru dipakai satu alat, dan set point tanpa label chamber
/// jauh lebih baik daripada layar kalibrasi yang kosong.
Map<double, String> _chamberPerBaris(dynamic nilai) {
  if (nilai is! List) return const {};

  final hasil = <double, String>{};

  for (final baris in nilai) {
    if (baris is! Map) continue;
    final titik = baris['titik_ukur'];
    final chamber = baris['chamber'];
    if (titik is num && chamber is String && chamber.isNotEmpty) {
      hasil[titik.toDouble()] = chamber;
    }
  }

  return hasil;
}

/// Peta `{mode: judul}` yang tahan isi aneh.
///
/// Nilai yang bukan teks DIBUANG, bukan bikin seluruh lembar gagal: kunci ini
/// baru dipakai satu alat, dan lembar yang kebuka dengan satu judul salah jauh
/// lebih baik daripada layar kalibrasi yang kosong.
Map<String, String> _petaTeks(dynamic nilai) {
  if (nilai is! Map) return const {};

  return {
    for (final e in nilai.entries)
      if (e.key is String && e.value is String) e.key as String: e.value as String,
  };
}

/// `pengulangan_arah` → `{nomor: label}`.
///
/// Baris tanpa `ke` atau tanpa `label` dilewat. Label kosong juga dilewat —
/// kepala kolom kosong lebih membingungkan daripada `Repeat n` bawaan.
Map<int, String> _arahPengulangan(dynamic nilai) {
  if (nilai is! List) return const {};

  final hasil = <int, String>{};

  for (final baris in nilai) {
    if (baris is! Map) continue;

    final ke = baris['ke'];
    final label = baris['label'];

    if (ke is num && label is String && label.trim().isNotEmpty) {
      hasil[ke.toInt()] = label.trim();
    }
  }

  return hasil;
}

/// Satu kepala kolom "Solution Standard" seperti TERCETAK di lembar kerja.
///
/// Ada karena tulisan di kertas nggak sama dengan titik yang dihitung. Formulir
/// Conductivity `Rev.5` (Des 2023) masih menulis nominal botol lama —
/// `84 / 1413 / 5000 / 80000` — sementara master pindah ke tiga titik
/// (`25 / 1412 / 111`) pada April 2024. Layar mencetak [label] supaya cocok
/// sama kertas di tangan teknisi, dan [titikUkur] yang nentuin angkanya masuk
/// ke titik yang mana.
class SlotCetak {
  const SlotCetak({
    required this.label,
    required this.titikUkur,
    this.varian,
    this.satuan,
    this.resolusi,
    this.desimal,
  });

  /// Tulisan di kertas, mis. `1413 µS`.
  final String label;

  /// Pasangan satuan yang di kertas punya kotak "ceklis salah satu", mis.
  /// `1.413 mS`. Null = slot ini cuma satu satuan (`84`).
  final String? varian;

  /// Titik yang beneran dihitung buat slot ini. **Kosong = slot mati** —
  /// kotaknya tetap digambar karena ada di kertas, tapi nggak bisa diisi.
  ///
  /// Bisa berisi DUA nilai kalau backend ngirim dua varian satuan buat botol
  /// yang sama (`1412` µS/cm dan `1,412` mS/cm); yang saling mengunci tetap
  /// `eksklusif_dengan` di barisnya.
  final List<double> titikUkur;

  final String? satuan;
  final double? resolusi;
  final int? desimal;

  bool get mati => titikUkur.isEmpty;

  factory SlotCetak.fromJson(Map<String, dynamic> json) => SlotCetak(
    label: json['label'] as String? ?? '',
    varian: json['varian'] as String?,
    titikUkur: (json['titik_ukur'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((e) => e.toDouble())
        .toList(),
    satuan: json['satuan'] as String?,
    resolusi: (json['resolusi'] as num?)?.toDouble(),
    desimal: (json['desimal'] as num?)?.toInt(),
  );
}

/// Satu bagian (section) lembar kerja, mis. "EQUIPMENT IDENTITY AND CUSTOMER
/// DATA". Bagian hasil punya [tabel] bukan [field].
/// Satu baris di tabel matriks Autoklaf.
///
/// Bedanya dari [BarisTabelHasil]: baris di sini bukan "titik ukur" melainkan
/// **besaran tersendiri** (`Temp. Disk 1`, `Indikator Pressure`, `Suhu Ruang`),
/// dan yang berjajar ke kanan bukan pengulangan pembacaan melainkan **titik
/// waktu** selama proses sterilisasi.
///
/// [kodeData] itu yang bikin layar nggak perlu tahu apa-apa soal Autoklaf:
/// jalur bertitik ke tempat angkanya di payload (`suhu.disk.0`,
/// `tekanan.indikator_pressure`), ditentukan backend. Sebelum ini pemetaan
/// baris → payload ditulis ulang di layar, dan urutan barisnya jadi memikul
/// arti — satu baris kegeser berarti bacaan manometer masuk ke kolom suhu, dan
/// angka itu jalan terus sampai sertifikat.
class BarisMatriks {
  const BarisMatriks({
    required this.kode,
    required this.label,
    required this.kodeData,
    this.tipe,
    this.satuan,
    this.satuanDari,
    this.kurungSatuan = false,
    this.format,
  });

  final String kode;
  final String label;

  /// Jalur bertitik ke tempat nilainya di payload, mis. `suhu.disk.0`.
  final String kodeData;

  final String? tipe;
  final String? satuan;

  /// Satuannya nggak tetap — ikut kolom lain di lembar yang sama
  /// (`satuan_tekanan`). Baris tekanan begini: angkanya sama, artinya beda
  /// tergantung Bar/Psi/kPa yang dipilih teknisi.
  final String? satuanDari;

  final bool kurungSatuan;

  /// Format isian buat baris bertipe `jam`, mis. `HH:mm:ss`.
  final String? format;

  bool get jam => tipe == 'jam';

  factory BarisMatriks.fromJson(Map<String, dynamic> json) => BarisMatriks(
    kode: json['kode'] as String? ?? '',
    label: json['label'] as String? ?? '',
    kodeData: json['kode_data'] as String? ?? '',
    tipe: json['tipe'] as String?,
    satuan: json['satuan'] as String?,
    satuanDari: json['satuan_dari'] as String?,
    kurungSatuan: json['kurung_satuan'] as bool? ?? false,
    format: json['format'] as String?,
  );
}

/// Tabel tambahan yang isinya SATU baris berulang, di luar matriks utama.
///
/// Autoklaf: `Pressure Disk Logger — hasil unduh`. Nggak ada di kertas —
/// angkanya diunduh dari alat, bukan ditulis teknisi — tapi tanpa baris ini
/// olah data tekanannya nggak jalan sama sekali.
class TabelSatuBaris {
  const TabelSatuBaris({
    required this.label,
    required this.kodeData,
    required this.pengulangan,
    this.satuan,
    this.diLuarKertas = false,
    this.catatan,
  });

  final String label;
  final String kodeData;
  final List<int> pengulangan;
  final String? satuan;
  final bool diLuarKertas;
  final String? catatan;

  static TabelSatuBaris? fromJson(Map<String, dynamic> json) {
    final kolom = json['kolom'];
    if (kolom is! Map<String, dynamic>) return null;

    final kode = kolom['kode'] as String?;
    if (kode == null || kode.isEmpty) return null;

    return TabelSatuBaris(
      label: json['label'] as String? ?? kolom['label'] as String? ?? '',
      kodeData: kode,
      satuan: kolom['satuan'] as String?,
      diLuarKertas: json['di_luar_kertas'] as bool? ?? false,
      catatan: json['catatan'] as String?,
      pengulangan: [
        for (final n in (json['pengulangan'] as List<dynamic>? ?? []))
          if (n is num) n.toInt(),
      ],
    );
  }
}

/// Tabel matriks: satu baris = satu besaran, satu kolom = satu titik waktu.
///
/// Dipakai Autoklaf, dan sengaja dibaca sebagai BENTUK UMUM — bukan dicocokin
/// ke kode profil `autoclave`. Alat berikutnya yang satu sesinya mengukur dua
/// besaran sekaligus dapat layar yang sama tanpa nambah cabang di sini.
class MatriksHasil {
  const MatriksHasil({
    required this.judulKolom,
    required this.titikWaktu,
    required this.baris,
    this.barisWaktu,
  });

  final String judulKolom;
  final List<int> titikWaktu;

  /// Baris `Time` di paling atas — jam pengambilan tiap kolom. Nggak ikut
  /// dihitung, tapi tanpa jamnya lima kolom angka nggak bisa diadu balik ke
  /// rekaman disk.
  final BarisMatriks? barisWaktu;

  final List<BarisMatriks> baris;

  /// Semua baris yang punya kotak isian, `Time` duluan persis kayak kertasnya.
  List<BarisMatriks> get semuaBaris => [?barisWaktu, ...baris];

  /// Penanda baris + tulisan tercetaknya, buat memetakan FOTO matriks ini.
  ///
  /// ## Kenapa penandanya dikarang, bukan diambil dari `titik_ukur`
  ///
  /// Backend mengirim matriks ini juga sebagai `tabel` (buat pipeline OCR), dan
  /// di situ `titik_ukur` kedelapan barisnya **nol semua** — memang begitu:
  /// baris matriks itu BESARAN (`Temp. Disk 1`, `Indikator Pressure`), bukan
  /// titik ukur. Dipakai apa adanya, kedelapan baris berbagi satu penanda, dan
  /// [PetaTabelFoto] menolak seluruh tabel yang penanda barisnya kembar —
  /// dengan benar, karena angkanya memang nggak bisa dipastikan masuk baris
  /// yang mana.
  ///
  /// Jadi tiap baris diberi penanda karangan yang **mustahil jadi pembacaan**,
  /// dan yang beneran menjangkarnya TULISAN di kolom kiri kertas. Jaraknya
  /// dibikin lebar supaya toleransi 0,5% yang relatif itu nggak bikin dua
  /// penanda saling rebut.
  ({List<double> penanda, Map<double, String> label}) penandaBarisFoto() {
    final penanda = <double>[];
    final label = <double, String>{};

    for (var i = 0; i < semuaBaris.length; i++) {
      final kunci = kunciBarisFoto(i);
      penanda.add(kunci);
      label[kunci] = semuaBaris[i].label;
    }

    return (penanda: penanda, label: label);
  }

  /// Penanda baris ke-[i] — lihat [penandaBarisFoto].
  static double kunciBarisFoto(int i) => -1000000.0 - i * 1000;

  static MatriksHasil? fromJson(Map<String, dynamic> json) {
    final baris = parseListAman(json['baris'], BarisMatriks.fromJson);
    if (baris.isEmpty) return null;

    final waktu = json['baris_waktu'];

    return MatriksHasil(
      judulKolom: json['judul_kolom'] as String? ?? '',
      titikWaktu: [
        for (final n in (json['titik_waktu'] as List<dynamic>? ?? []))
          if (n is num) n.toInt(),
      ],
      barisWaktu: waktu is Map<String, dynamic>
          ? BarisMatriks.fromJson(waktu)
          : null,
      baris: baris,
    );
  }
}

class BagianLembarKerja {
  const BagianLembarKerja({
    required this.kode,
    required this.judul,
    required this.halaman,
    required this.field,
    required this.tabel,
    required this.baris,
    this.matriks,
    this.tabelTambahan,
    this.fieldDiLuarKertas = const [],
    this.sumber,
    this.status,
    this.catatan,
    this.tampilan,
    this.kartuSejajar = false,
    this.nominalBerbintang = false,
    this.kartuVertikal = false,
  });

  final String kode;
  final String judul;

  /// Di layar lebar (tablet/Windows), tabel-tabel di kartu digambar
  /// BERDAMPINGAN — `UP 1-3 | DOWN 1-3` seperti satu baris kertas Tekanan —
  /// bukan bertumpuk. Di HP tetap bertumpuk supaya kotaknya tidak menyempit.
  final bool kartuSejajar;

  /// Nominal boleh diberi bintang (`20*`) — cara kertas Anak Timbangan
  /// membedakan keping kedua bernominal sama. Lembar lain tidak punya bintang.
  final bool nominalBerbintang;

  /// Pengulangan di kartu digambar MENURUN — satu baris per bacaan berlabel
  /// (`z`, `m`, `m'`, `z'`) — bukan sebaris. Kertas Timbangan menulis blok
  /// Accuracy begitu: tiap titik beban satu blok, bacaannya bertumpuk ke bawah.
  final bool kartuVertikal;

  /// Cara menggambar tabel bagian ini, kalau BUKAN tabel per tabel biasa.
  ///
  /// `kartu_per_baris` (Anak Timbangan): satu kartu per baris berisi nominal,
  /// kotak per baris, lalu satu baris tiap tabel × pengulangan — susunan kertas
  /// SIDIK-FM-CAL-0541. Cuma tampilan: kotak dan payload-nya tetap milik
  /// [tabel]. Null = tabel per tabel seperti lembar lain.
  ///
  /// `kartu_per_set_point` (Tekanan, Gaya, Thermohygro, Flowmeter — 6 Okt
  /// 2026) digambar dengan widget yang sama. Nilainya SENGAJA berbeda: APK
  /// lama mengenal `kartu_per_baris` dengan kartu khusus Anak Timbangan
  /// (bintang, satu kolom), jadi lembar-lembar baru ini harus jatuh ke tabel
  /// biasa di sana, bukan ke kartu yang kehilangan kolom durasi Flowmeter.
  final String? tampilan;

  bool get kartuPerBaris =>
      tampilan == 'kartu_per_baris' || tampilan == 'kartu_per_set_point';

  /// Halaman lembar kerja tempat bagian ini dicetak: 1 atau 2.
  ///
  /// Ikut backend, bukan dihitung di sini — kalau formulirnya direvisi
  /// (Rev.5, dst) susunan halamannya berubah di satu tempat.
  final int halaman;

  final List<FieldLembarKerja> field;
  final List<TabelHasil> tabel;

  /// Baris tercetak tabel STANDARD. Kosong di bagian lain.
  final List<BarisStandar> baris;

  /// Tabel matriks (besaran × titik waktu). Null di bagian yang tabelnya
  /// bentuk biasa — sembilan alat lain nggak punya ini.
  final MatriksHasil? matriks;

  /// Tabel satu-baris di luar matriks (`Pressure Disk Logger`).
  final TabelSatuBaris? tabelTambahan;

  /// Kolom yang **nggak ada di kertas** tapi dibutuhkan olah datanya.
  /// Digambar terpisah dengan penanda, biar teknisi nggak nyariin di lembar.
  final List<FieldLembarKerja> fieldDiLuarKertas;

  /// Mis. `master_standar` — daftarnya diambil dari master data lab, bukan
  /// dipatok di formulirnya. Null di bagian yang barisnya udah tercetak.
  final String? sumber;

  /// Bagian yang **ada di lembar kertas tapi belum bisa diisi**, mis.
  /// `sumber_belum_ada`.
  ///
  /// SRE (Stray Radiant Energy) di Spectrophotometer yang pertama: di master
  /// Excel nilai standarnya `#REF!` dan budget-nya `#DIV/0!`, jadi backend
  /// nolak nyetak angka SRE sampai lab nyediakan lembar sumber yang sah.
  ///
  /// Dibaca sebagai KUNCI UMUM, bukan dicocokin ke [kode] `sre`: bagian mana
  /// pun yang datang berstatus begini diperlakukan sama, sekarang dan buat alat
  /// berikutnya.
  final String? status;

  /// Alasan yang ditulis backend buat [status] — ditampilin apa adanya.
  /// Teknisi nyariin blok ini karena ada di lembar kertasnya; nyembunyiin
  /// diam-diam bikin dia ngira layarnya yang rusak.
  final String? catatan;

  /// Bagian ini cuma buat dibaca — nggak nerima input sama sekali.
  bool get belumBisaDiisi => status == 'sumber_belum_ada';

  factory BagianLembarKerja.fromJson(Map<String, dynamic> json) =>
      BagianLembarKerja(
        kode: json['kode'] as String,
        judul: json['judul'] as String? ?? '',
        status: json['status'] as String?,
        catatan: json['catatan'] as String?,
        tampilan: json['tampilan'] as String?,
        kartuSejajar: json['kartu_sejajar'] == true,
        kartuVertikal: json['kartu_vertikal'] == true,
        // Server yang belum mengirim penanda ini (sebelum 6 Okt 2026) cuma
        // memakai kartu di lembar Anak Timbangan — dan di sana bintang memang
        // berlaku. Jadi ketiadaan penanda di bagian berkartu dibaca "ya".
        nominalBerbintang: json['nominal_berbintang'] as bool? ??
            (json['tampilan'] == 'kartu_per_baris' && !json.containsKey('kartu_sejajar')),
        // Default 1: lembar kerja versi backend lama nggak ngirim `halaman`,
        // dan satu halaman penuh lebih baik daripada layar kosong.
        halaman: (json['halaman'] as num?)?.toInt() ?? 1,
        sumber: json['sumber'] as String?,
        field: parseListAman(json['field'], FieldLembarKerja.fromJson),
        tabel: parseListAman(json['tabel'], TabelHasil.fromJson),
        baris: parseListAman(json['baris'], BarisStandar.fromJson),
        matriks: json['matriks'] is Map<String, dynamic>
            ? MatriksHasil.fromJson(json['matriks'] as Map<String, dynamic>)
            : null,
        tabelTambahan: json['tabel_tekanan'] is Map<String, dynamic>
            ? TabelSatuBaris.fromJson(
                json['tabel_tekanan'] as Map<String, dynamic>,
              )
            : null,
        fieldDiLuarKertas: parseListAman(
          json['field_di_luar_kertas'],
          FieldLembarKerja.fromJson,
        ),
      );
}

/// `satuan_campuran` datang dalam DUA bentuk, dan dua-duanya sah.
///
/// Conductivity ngirim `true`. Spectrophotometer ngirim daftar satuan yang
/// dipakai (`["nm", "%T"]`) — kunci yang sama, tipe yang beda.
///
/// Waktu ini masih `json['satuan_campuran'] as bool?`, daftar itu ngelempar
/// `TypeError`, dan yang gagal bukan satu kolom melainkan **seluruh lembar**:
/// `LembarKerja.fromJson` di luar jangkauan [parseListAman], jadi layar
/// kalibrasinya kosong sebelum satu baris pun sempat digambar.
///
/// Daftar KOSONG dianggap `false`: itu bacanya "nggak ada satuan campur",
/// bukan "campur tapi nggak ada satuannya".
bool _campuran(dynamic nilai) => switch (nilai) {
  final bool b => b,
  final List<dynamic> l => l.isNotEmpty,
  _ => false,
};

/// Bentuk GRID termokopel — satu set point diisi BANYAK sensor sekaligus,
/// bukan satu deret pembacaan.
///
/// Dipakai Enclosure (Oven/Furnace/Bath/Inkubator/Refrigerator), dan sengaja
/// dibaca sebagai BENTUK UMUM — bukan dicocokin ke kode profil `oven` dkk.
/// Alat berikutnya yang satu set point-nya menaruh banyak sensor di banyak
/// posisi dapat layar yang sama tanpa nambah cabang di sini.
///
/// Bedanya dari [MatriksHasil] bukan cuma jumlah baris. Di matriks, tiap baris
/// itu BESARAN yang berbeda (`Temp. Disk 1`, `Indikator Pressure`) dan
/// barisnya dipatok backend. Di sini tiap baris itu SENSOR YANG SAMA JENISNYA
/// di posisi berbeda, jumlahnya ikut berapa termokopel yang benar-benar
/// dipasang teknisi — jadi barisnya bisa ditambah & dikurangi di layar.
class GridSensorBentuk {
  GridSensorBentuk({
    required this.jumlahSensorSaran,
    required this.pengulangan,
    required this.butuhChannelUntuk,
    required this.barisIndikator,
    required this.barisSuhuRuang,
    required this.catatanSensorAcuan,
  });

  /// Berapa termokopel yang BIASANYA dipasang (master: 9). Cuma saran jumlah
  /// baris awal — bukan batas. Chamber kecil boleh kurang, dan backend
  /// menerima sampai 40 per set point.
  int jumlahSensorSaran;

  /// Nomor kolom pembacaan yang tercetak, mis. `[1, 2, 3, 4, 5]`.
  ///
  /// Lima kolom tetap digambar walau backend cuma butuh 4 (master membuang
  /// pembacaan ke-5), supaya layar sama persis dengan kertas yang lagi dipegang
  /// teknisi.
  final List<int> pengulangan;

  /// Merk kalibrator yang koreksinya dibaca PER KANAL — kolom Channel cuma
  /// digambar buat merk ini. Kosong = nggak ada yang butuh kanal.
  ///
  /// Datang sebagai string tunggal (`"recorder"`) dari backend; disimpan
  /// sebagai himpunan supaya merk kedua nanti nggak perlu ganti tipe.
  final Set<String> butuhChannelUntuk;

  final bool barisIndikator;

  /// Baris Suhu Ruang digambar **dan sekarang ikut dikirim**.
  ///
  /// Dulu digambar tapi dibuang sebelum kirim, karena backend cuma mengenal
  /// `sensor_grid` & `indikator` — angkanya lenyap tanpa satu pun pesan.
  /// Sekarang `measurements[].suhu_ruang` diterima dan mendarat di
  /// `raw_measurements` dengan `peran_sensor = 'suhu_ruang'`.
  ///
  /// Yang nggak berubah: angkanya cuma DICATAT. Nol rumus di master
  /// membacanya, jadi dia nggak ikut ngitung apa pun.
  final bool barisSuhuRuang;

  /// Kalimat aturan Sensor Acuan apa adanya dari backend.
  ///
  /// Sengaja NGGAK ditulis ulang di sini: aturannya pernah berubah (dulu
  /// "sensor pertama", sekarang "nomor terkecil"), dan layar yang menyimpan
  /// salinannya sendiri bakal terus menampilkan aturan lama sesudah backend
  /// dibetulkan.
  final String catatanSensorAcuan;

  /// Foto kertas memuat lebih banyak termokopel daripada saran server:
  /// naikkan jumlah baris termokopel (alamat baris foto ikut). Tidak pernah
  /// mengurangi. Berlaku untuk lembar yang sedang diisi saja.
  void perluasSensor(int jumlah) {
    if (jumlah > jumlahSensorSaran) jumlahSensorSaran = jumlah;
  }

  /// Kalibrator [merk] butuh nomor Channel per termokopel?
  bool butuhChannel(String? merk) {
    if (merk == null || merk.trim().isEmpty) return false;
    final m = merk.toLowerCase();
    return butuhChannelUntuk.any((k) => m.contains(k));
  }

  static GridSensorBentuk? fromJson(Map<String, dynamic> json) {
    final ulang = [
      for (final n in (json['pengulangan'] as List<dynamic>? ?? const []))
        if (n is num) n.toInt(),
    ];
    if (ulang.isEmpty) return null;

    // `butuh_channel_untuk` dikirim string tunggal sekarang, tapi daftar juga
    // diterima — supaya nambah merk berkanal kedua nggak perlu rilis mobile.
    final channel = switch (json['butuh_channel_untuk']) {
      final String s when s.trim().isNotEmpty => {s.trim().toLowerCase()},
      final List<dynamic> l => {
        for (final e in l)
          if (e is String && e.trim().isNotEmpty) e.trim().toLowerCase(),
      },
      _ => <String>{},
    };

    return GridSensorBentuk(
      jumlahSensorSaran:
          (json['jumlah_sensor_saran'] as num?)?.toInt() ?? ulang.length,
      pengulangan: ulang,
      butuhChannelUntuk: channel,
      barisIndikator: json['baris_indikator'] as bool? ?? true,
      barisSuhuRuang: json['baris_suhu_ruang'] as bool? ?? false,
      catatanSensorAcuan: json['catatan_sensor_acuan'] as String? ?? '',
    );
  }
}

/// Formulir lembar kerja utuh.
class LembarKerja {
  const LembarKerja({
    required this.kodeDokumen,
    this.kodeMetode,
    required this.judul,
    required this.untuk,
    required this.jumlahPengulangan,
    required this.larutanStandar,
    required this.satuan,
    this.satuanDari,
    this.satuanCampuran = false,
    this.suhuWajib = false,
    required this.satuanSuhu,
    required this.semuaKolomOpsional,
    required this.catatanPengisian,
    required this.bagian,
    this.gridSensor,
    this.fotoTabelDidukung = true,
    this.alatBaru,
    this.versiAcuan,
    this.batasTitik,
    this.titikSesiBawaan = const [],
  });

  final String kodeDokumen;

  /// `batas_titik` — aturan titik ukur SESI lembar ini (tambah/nonaktifkan/
  /// pengulangan). `null` = server lama tanpa kunci ini; `didukung: false` =
  /// lembar ini memakai perilaku lama. Lihat `models/titik_sesi.dart`.
  final BatasTitik? batasTitik;

  /// `titik_sesi_bawaan` — set titik pertama sebelum teknisi menyesuaikannya.
  final List<TitikSesi> titikSesiBawaan;

  /// Nomor instruksi kerja yang TERCETAK di lembar ("2. Calibration Methode :
  /// SIDIK-IK-CAL-0507"), buat ditampilkan apa adanya.
  ///
  /// Beda dari [kodeDokumen], yang nomor FORMULIR-nya (`SIDIK-FM-CAL-…`). Dua
  /// nomor ini pernah ketuker di profil Conductivity — makanya dipisah, dan
  /// `null` di alat yang backend-nya belum ngirim.
  final String? kodeMetode;

  final String judul;

  /// `teknisi` atau `admin` — backend yang mutusin dari role token.
  final String untuk;

  final int jumlahPengulangan;
  final List<double> larutanStandar;
  final String satuan;

  /// Kode field PILIHAN yang menentukan satuan seluruh lembar — mis. Anak
  /// Timbangan (g/kg). Label tabel & kartu ikut pilihan itu begitu dipilih;
  /// sebelum dipilih, [satuan] yang tampil. Lihat `LembarKerjaState.satuanTampil`.
  final String? satuanDari;

  /// Lembar ini memakai **lebih dari satu satuan**, jadi [satuan] di level
  /// lembar nggak mewakili dan yang berlaku ada di tiap baris.
  ///
  /// Conductivity yang pertama: 25 & 1412 dibaca µS/cm, 111 dibaca mS/cm.
  /// Backend ngirim `satuan: null` + `satuan_campuran: true` supaya layar nggak
  /// diam-diam melabeli semua kolom dengan satu satuan.
  ///
  /// Spectrophotometer ngirim kunci yang sama dalam bentuk **daftar satuan**
  /// (`["nm", "%T"]`) plus `satuan` level lembar yang keisi satuan blok
  /// pertama. Lihat [_campuran] buat kenapa dua bentuk itu dua-duanya harus
  /// kebaca.
  final bool satuanCampuran;

  /// Suhu larutan WAJIB diisi buat tiap baris yang pembacaannya diisi.
  ///
  /// Dikirim backend, bukan disimpulin layar dari nama alat: keempat alat
  /// sama-sama punya kolom `suhu`, yang beda cuma apakah suhunya masuk
  /// hitungan. Conductivity nilai acuannya digeser ikut suhu; Turbidimeter &
  /// Chlorine dibaca nominal.
  final bool suhuWajib;

  final String satuanSuhu;

  /// Selalu true dari backend. Dipakai layar buat mastiin tombol kirim nggak
  /// pernah dikunci — bukan buat dibalik jadi validasi.
  final bool semuaKolomOpsional;

  final String catatanPengisian;
  final List<BagianLembarKerja> bagian;

  /// Bentuk GRID termokopel, kalau lembar ini memakainya. Null buat sepuluh
  /// alat lain yang satu titiknya cuma satu deret pembacaan.
  final GridSensorBentuk? gridSensor;

  /// Kertas alat ini masih muat di bentuk yang bisa dituturkan ke pembaca foto.
  ///
  /// Datang dari `pindai_foto.didukung` — backend yang tahu, karena dua penanda
  /// bentuk (`kolom_suhu`, `standar_di_baris`) cuma sanggup menggambarkan
  /// lembar "titik ukur × Repeat". Lembar Autoklaf bentuknya matriks tujuh
  /// besaran × lima titik waktu, dan TIDS dua tabel interval waktu; nggak ada
  /// kombinasi dua penanda itu yang menggambarkan keduanya.
  ///
  /// Kenapa ini harus dibaca layar, bukan cuma dikirim ke endpoint: tanpa
  /// gerbang ini tombol FOTO TABEL INI tetap digambar buat lembar itu, dan
  /// yang balik ke teknisi bukan error — tapi angka ngawur yang kelihatan
  /// wajar, hasil model membaca tabel yang nggak pernah ada di kertasnya.
  ///
  /// Default `true`: server lama yang belum ngirim kunci ini tetap berperilaku
  /// seperti sebelumnya, dan alat yang kertasnya normal nggak ikut kekunci
  /// gara-gara satu kunci hilang.
  final bool fotoTabelDidukung;

  /// Lembar ini diisi sebagai grid sensor, bukan tabel titik datar.
  ///
  /// Dibaca dari ADA-nya `grid_sensor` di respons — bukan dari nama atau kode
  /// alat. Backend yang tahu alat mana berbentuk grid; layar cuma menggambar
  /// apa yang dikirim.
  bool get pakaiGrid => gridSensor != null;

  bool get untukAdmin => untuk == 'admin';

  /// Bagian yang isinya tabel hasil (Before/After adjustment).
  BagianLembarKerja? get bagianHasil {
    for (final b in bagian) {
      if (b.tabel.isNotEmpty) return b;
    }
    return null;
  }

  /// Nomor halaman yang beneran ada, urut. Dihitung dari isi — bukan dipatok
  /// `[1, 2]` — supaya lembar kerja alat lain yang halamannya lebih banyak
  /// (atau cuma satu) nggak perlu nyentuh layar ini.
  List<int> get halaman {
    final nomor = bagian.map((b) => b.halaman).toSet().toList()..sort();
    return nomor.isEmpty ? const [1] : nomor;
  }

  /// Satuan yang berlaku buat [baris].
  ///
  /// Lembar bersatuan campur ([satuanCampuran]) ngambil dari barisnya; sisanya
  /// pakai [satuan] lembar seperti biasa. Satu pintu supaya nggak ada layar
  /// yang lupa dan melabeli 111 mS/cm sebagai µS/cm.
  String satuanUntuk(BarisTabelHasil baris) =>
      satuanCampuran ? (baris.satuan ?? satuan) : satuan;

  /// Lembar ini membaca DUA deret per titik (standar & UUT).
  ///
  /// Tiga alat suhu: Thermocouple, Termometer Gelas, Thermohygrometer. Dibaca
  /// dari BENTUK yang datang server (`tabel[].peran`), bukan dari daftar kode
  /// profil yang ditulis di layar — daftar yang ditulis tangan menyusut
  /// diam-diam waktu alat baru nambah, dan yang ketinggalan justru yang paling
  /// baru.
  bool get berpasangan =>
      bagian.any((b) => b.tabel.any((t) => t.berpasangan));

  /// Bagian di satu halaman, urutannya ngikut backend.
  List<BagianLembarKerja> bagianDiHalaman(int nomor) =>
      bagian.where((b) => b.halaman == nomor).toList();

  /// [b] itu bagian yang menggambar GRID sensor lembar ini?
  ///
  /// Gridnya milik lembar, bukan milik bagian, jadi tanpa penanda begini dia
  /// kegambar sekali per bagian. Pemiliknya bagian PERTAMA di halaman
  /// TERAKHIR: sejak server membelah semua lembar jadi persiapan | pengukuran
  /// (26 Sep 2026, `CalibrationProfile::susunDuaHalaman`), grid pengukuran
  /// Enclosure ikut halaman pengukuran — bukan nempel di identitas alat di
  /// halaman 1. Lembar satu halaman (server lama) tetap persis seperti dulu:
  /// halaman terakhirnya ya halaman 1, bagian pertamanya ya bagian pertama.
  ///
  /// Dibandingkan lewat `kode` (bukan `identical`) karena dua tata letak
  /// halaman membangun daftar bagiannya masing-masing.
  bool pemilikGrid(BagianLembarKerja b) {
    final akhir = bagianDiHalaman(halaman.last);
    return akhir.isNotEmpty && akhir.first.kode == b.kode;
  }

  /// Bekal buat BIKIN ALAT BARU dari lembar ini — null kalau server versi
  /// lama.
  ///
  /// Lihat [BekalAlatBaru]. Null bukan kesalahan: HP-nya tetap jalan, cuma
  /// tombol "Alat baru" nggak digambar, dan teknisi kembali ke jalan lama lewat
  /// menu Master Alat.
  final BekalAlatBaru? alatBaru;

  /// Versi data acuan yang dipakai MEMBANGUN lembar ini (kontrak §4, FR-21) —
  /// kaki lembar menampilkannya.
  ///
  /// `null` dua arti yang sama-sama bukan galat: profil yang data acuannya
  /// belum berversi (server mengirim `versi_acuan: null`), atau server lama
  /// yang belum mengenal kuncinya sama sekali.
  final VersiAcuanLembar? versiAcuan;

  factory LembarKerja.fromJson(Map<String, dynamic> json) => LembarKerja(
    kodeDokumen: json['kode_dokumen'] as String? ?? '',
    kodeMetode: json['kode_metode'] as String?,
    judul: json['judul'] as String? ?? '',
    untuk: json['untuk'] as String? ?? 'teknisi',
    jumlahPengulangan: (json['jumlah_pengulangan'] as num?)?.toInt() ?? 5,
    larutanStandar: (json['larutan_standar'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((e) => e.toDouble())
        .toList(),
    satuan: json['satuan'] as String? ?? '',
    satuanDari: json['satuan_dari'] as String?,
    satuanCampuran: _campuran(json['satuan_campuran']),
    suhuWajib: json['suhu_wajib'] as bool? ?? false,
    satuanSuhu: json['satuan_suhu'] as String? ?? '°C',
    semuaKolomOpsional: json['semua_kolom_opsional'] as bool? ?? true,
    catatanPengisian: json['catatan_pengisian'] as String? ?? '',
    bagian: parseListAman(json['bagian'], BagianLembarKerja.fromJson),
    alatBaru: json['alat_baru'] is Map<String, dynamic>
        ? BekalAlatBaru.fromJson(json['alat_baru'] as Map<String, dynamic>)
        : null,
    gridSensor: json['grid_sensor'] is Map<String, dynamic>
        ? GridSensorBentuk.fromJson(json['grid_sensor'] as Map<String, dynamic>)
        : null,
    fotoTabelDidukung: _fotoTabelDidukung(json['pindai_foto']),
    versiAcuan: VersiAcuanLembar.dariJson(json['versi_acuan']),
    batasTitik: BatasTitik.dariJson(json['batas_titik']),
    titikSesiBawaan: parseTitikSesi(
      json['titik_sesi_bawaan'],
      tabelBawaan: _tabelTunggal(json['batas_titik']),
    ),
  );

  /// Kode tabel titik kalau batasnya cuma punya satu tabel — titik bawaan
  /// tanpa `tabel` jatuh ke situ.
  static String? _tabelTunggal(Object? batas) {
    final b = BatasTitik.dariJson(batas);
    return b != null && b.tabel.length == 1 ? b.tabel.first.kode : null;
  }
}

/// `versi_acuan` di `GET /calibrations/lembar-kerja`:
/// `{paket, data: {nomor, sha256} | null, bentuk: null}` (kontrak §4/§15).
class VersiAcuanLembar {
  const VersiAcuanLembar({required this.paket, this.data, this.bentuk});

  /// Kode paket = kode profil (`micrometer`).
  final String paket;

  /// Versi data yang berlaku HARI INI di lab pemanggil. `null` kalau server
  /// masih membaca berkas JSON (`DATA_ACUAN_SUMBER=json`) atau belum ada versi
  /// berlaku — lembarnya tetap sah, cuma tidak berversi.
  final NomorVersiAcuan? data;

  /// Versi bentuk lembar (lapis 3). Masih selalu `null` dari server; lahir di
  /// P6. Dibaca kalau ada supaya server baru tidak bikin parsing meledak.
  final NomorVersiAcuan? bentuk;

  static VersiAcuanLembar? dariJson(Object? json) {
    if (json is! Map) return null;
    final paket = json['paket'];
    if (paket is! String || paket.isEmpty) return null;

    return VersiAcuanLembar(
      paket: paket,
      data: NomorVersiAcuan.dariJson(json['data']),
      bentuk: NomorVersiAcuan.dariJson(json['bentuk']),
    );
  }
}

/// `{nomor, sha256}` satu versi acuan.
class NomorVersiAcuan {
  const NomorVersiAcuan({required this.nomor, this.sha256});

  final int nomor;
  final String? sha256;

  static NomorVersiAcuan? dariJson(Object? json) {
    if (json is! Map) return null;
    final nomor = json['nomor'];
    if (nomor is! num) return null;
    final sha = json['sha256'];

    return NomorVersiAcuan(nomor: nomor.toInt(), sha256: sha is String ? sha : null);
  }
}

/// Tombol `FOTO TABEL INI` boleh digambar buat lembar ini?
///
/// ## DUA penanda, dan yang dibaca di sini yang benar
///
/// `pindai_foto` membawa dua gerbang yang menjawab pertanyaan berbeda:
///
///  - **`lokal`** — "pemeta di HP bisa menjangkar baris & kolom kertas ini?"
///    Itu yang menentukan tombol ini. Jalurnya ML Kit, **sepenuhnya di
///    perangkat**; citra lembar kerja pelanggan tidak pernah keluar HP.
///  - **`didukung`** — "kertas ini muat di bentuk `titik ukur × Repeat` yang
///    bisa dituturkan ke pembaca foto CLOUD?" Itu menggerbangi endpoint
///    `raw-measurements/extract-from-photo`, yang **mengirim fotonya ke layanan
///    pihak ketiga**. Aplikasi ini tidak pernah memanggilnya lagi.
///
/// Membaca `didukung` di sini pernah memaksa keduanya jadi satu angka — dan
/// menyalakan tombol lokal buat lembar TIDS berarti menaikkan `didukung`, yang
/// diam-diam ikut melebarkan batas data ke luar. Gerbangnya sekarang terpisah;
/// yang dibaca layar yang lokal.
///
/// Server lama yang cuma mengirim `didukung` tetap dimengerti: nilainya dipakai
/// sebagai `lokal`, yaitu perilaku sebelum pemisahan ini. Tidak ada penanda
/// sama sekali dibaca `true` — perilaku paling lama, dan salah di sisi yang
/// aman (tombolnya muncul, jangkarnya yang menolak kalau kertasnya tidak cocok).
bool _fotoTabelDidukung(dynamic pindaiFoto) {
  if (pindaiFoto is! Map) return true;

  final lokal = pindaiFoto['lokal'];
  if (lokal is bool) return lokal;

  final didukung = pindaiFoto['didukung'];

  return didukung is bool ? didukung : true;
}

/// Bekal yang dikirim server supaya teknisi bisa BIKIN ALAT BARU langsung dari
/// lembar kerja yang lagi dia buka.
///
/// ## Kenapa ini ada
///
/// Dropdown "Pilih alat" disaring ke lembar yang lagi dibuka — dan itu benar:
/// sebelum ada saringan, teknisi yang membuka lembar Refrigerator disodori
/// SELURUH alat lab, dan salah pilih di situ nggak bikin error di mana pun.
/// Sesinya tersimpan, lalu dihitung pakai aturan alat lain.
///
/// Tapi saringan itu bikin kategori yang belum punya satu alat pun jadi
/// **buntu**: dropdown-nya mati ("Belum ada alat."), dan tombol kirim menahan
/// sesi yang alatnya belum dipilih. Lembar Bath persis begitu — bisa dibuka,
/// bisa dibaca, nggak bisa dipakai.
///
/// Jalan keluarnya nggak boleh "buka menu Master Alat, tebak kategorinya, balik
/// lagi ke sini". Kategori & nama kemampuan itu properti LEMBAR, dan server
/// yang tahu — jadi server yang mengirimnya, dan form alatnya kebuka dengan dua
/// kotak teratas sudah terisi.
class BekalAlatBaru {
  const BekalAlatBaru({required this.namaAlatKemampuan, this.kategori});

  /// Kode kategori alat (`suhu`, `instrumen-analitik`, …).
  ///
  /// Null kalau lab belum mendaftarkan kemampuan ini di master. Bukan error:
  /// formnya tetap kebuka, teknisi memilih kategorinya sendiri — satu dropdown
  /// yang harus diisi jauh lebih murah daripada lembar yang buntu.
  final String? kategori;

  /// Nama JENIS alat menurut lampiran akreditasi (`Bath`, `Temperature
  /// Indicator tanpa Sensor`, …).
  ///
  /// Ini kunci yang dipakai server buat memilih profil, jadi ejaannya harus
  /// mendarat apa adanya di alat yang baru dibikin. Alat yang jenisnya meleset
  /// satu huruf jatuh ke form generik — persis masalah yang saringan tadi mau
  /// cegah.
  final String namaAlatKemampuan;

  factory BekalAlatBaru.fromJson(Map<String, dynamic> json) => BekalAlatBaru(
    kategori: json['kategori'] as String?,
    namaAlatKemampuan: json['nama_alat_kemampuan'] as String? ?? '',
  );
}
