import '../../models/worksheet_template.dart' show AturanSelAsli;

/// Aturan format SATU sel angka, diambil dari templat server.
///
/// Keputusan pemilik 15 Des 2026: JUMLAH digit di depan/belakang koma TIDAK
/// pernah jadi alasan menolak atau menandai bacaan. Angka apa pun (diketik atau
/// difoto) diterima apa adanya. Yang dijaga hanya BENTUK angka: digit ASCII,
/// satu pemisah `.` atau `,` di antara digit, minus di depan selalu diterima (pemilik 15 Des 2026:
/// angka berapa pun, termasuk negatif dan "0" polos, tanpa tanda).
/// Sisa tinta/garis tabel (`.`, `-`, `4.`, `.5`, `4.0.1`) tetap ditolak.
class AturanFormatSel {
  AturanFormatSel({
    required this.desimal,
    required this.bolehNegatif,
    this.nolBulat = false,
    this.luas = false,
  }) : assert(
         desimal >= 0 && desimal <= (luas ? desimalMaksLuas : desimalMaks),
       ),
       _pola = RegExp(r'^-?\d+(?:[.,]\d+)?$');

  /// Bentuk LUAS: tanpa batas 8 karakter dan sampai [desimalMaksLuas] desimal.
  /// Hanya untuk teks yang BUKAN keluaran mesin angka TFLite (Gemini, ML Kit):
  /// batas 8 karakter / 4 desimal diukur di rig untuk mesin itu saja, dan di
  /// formulir 0541 (resolusi 0,00001 g) membuang bacaan sah seperti `49.99992`.
  /// Jumlah desimal tetap HARUS persis sama dengan templat.
  final bool luas;

  /// Jumlah angka di belakang pemisah; 0 = bilangan bulat tanpa pemisah.
  final int desimal;

  /// Sel ini boleh bertanda minus.
  final bool bolehNegatif;

  /// Tulisan "0" polos (tanpa pemisah dan tanpa desimal) juga lolos. Hanya bila
  /// templat server MENYATAKANNYA per sel lewat `boleh_bulat` (kasus: baris M0
  /// timbangan Piston, teknisi menulis "0", bukan "0.0000"). Field itu BELUM
  /// ada di server (usulan), jadi sekarang selalu `false`. Dulu diturunkan dari
  /// `nominal == 0`, dicabut: server mengirim `nominal = 0` untuk SEMUA baris
  /// grid Enclosure/Autoklaf, sehingga "0" polos lolos di sel suhu. Tanpa
  /// penanda, "0" di sel berdesimal ditahan (`perluCek`), arah yang aman. Hanya
  /// string persis "0" yang diloloskan: nilainya sama dengan 0,0000.
  final bool nolBulat;

  final RegExp _pola;

  /// Jumlah desimal terbanyak yang ada di set uji rig (format `d4`). Sel
  /// dengan desimal lebih banyak TIDAK dibaca mesin ini: tidak ada buktinya.
  static const desimalMaks = 4;

  /// Batas bentuk [luas] (kolom backend `decimal(20,8)`).
  static const desimalMaksLuas = 8;
  static const digitBulatMaksLuas = 10;

  /// Aturan dari `aturan` sel di templat server, atau `null` bila templat
  /// belum menyebut format sel ini — jangan ditebak.
  ///
  /// `null` terjadi bila: sel tanpa `aturan` desimal (jam, suhu), `desimal`
  /// kosong (server tidak tahu resolusi alat), atau desimal di luar jangkauan
  /// yang diukur. Rig menunjukkan gerbang umum (tanpa jumlah desimal) jauh lebih
  /// longgar: sisa tulisan tetangga lolos ±19% lawan ±3% dengan desimal
  /// diketahui. Maka tanpa desimal mesin ini tidak dipakai.
  ///
  /// [bolehNegatif]: server mengirim `izinkan_minus` (kini selalu `false` untuk
  /// pembacaan alat) dan `min`. Minus dianggap boleh bila server mengizinkannya
  /// ATAU rentang `min` memang menjangkau bilangan negatif.
  static AturanFormatSel? dari(AturanSelAsli? aturan) {
    final d = aturan?.desimal;
    if (aturan == null || d == null || d < 0 || d > desimalMaks) return null;

    return AturanFormatSel(
      desimal: d,
      bolehNegatif: aturan.izinkanMinus == true || (aturan.min ?? 0) < 0,
      nolBulat: aturan.bolehBulat == true,
    );
  }

  /// Seperti [dari] tetapi bentuk [luas]: `desimal` 0..8 dan tanpa batas 8
  /// karakter. Untuk gerbang bacaan Gemini/ML Kit; mesin angka TFLite tetap
  /// memakai [dari].
  static AturanFormatSel? dariLuas(AturanSelAsli? aturan) {
    final d = aturan?.desimal;
    if (aturan == null || d == null || d < 0 || d > desimalMaksLuas) {
      return null;
    }

    return AturanFormatSel(
      desimal: d,
      bolehNegatif: aturan.izinkanMinus == true || (aturan.min ?? 0) < 0,
      nolBulat: aturan.bolehBulat == true,
      luas: true,
    );
  }

  static final _polaUmum = RegExp(r'^-?\d+(?:[.,]\d+)?$');

  /// Gerbang bentuk UMUM untuk sel yang templat servernya belum menyebut
  /// jumlah desimal: hanya angka ASCII, satu pemisah `.` atau `,` di antara
  /// digit, minus hanya di depan. Jumlah digit bebas.
  ///
  /// Menolak sisa tinta dan keluaran `double.tryParse` yang terlalu longgar:
  /// `4.`, `.5`, `+4`, `1e1`, `4,,01`, `4.0.1`, `-`, `NaN`.
  static bool bentukUmumLolos(String teks) => _polaUmum.hasMatch(teks);

  /// Bentuk teks hasil mesin berupa angka yang sah untuk sel ini? Jumlah digit
  /// dan desimal tidak diperiksa.
  ///
  /// "0" polos di sel ber-desimal tetap DITOLAK kecuali [nolBulat]: server
  /// mengirim nominal 0 untuk grid suhu Enclosure/Autoklaf, dan "0" di sana
  /// hampir selalu artefak sel kosong. Ini penjaga sel kosong, bukan aturan
  /// jumlah digit.
  bool lolos(String teks) => _pola.hasMatch(teks);

  /// Jumlah desimal teks persis sama dengan templat? HANYA untuk memilih di
  /// antara dua tafsiran satu tulisan (mis. `23.7)` = 23.7 atau 23.71);
  /// tidak pernah dipakai menolak atau menandai bacaan tunggal.
  bool jumlahDesimalSama(String teks) {
    final m = RegExp(r'[.,](\d+)$').firstMatch(teks);

    return (m?.group(1)?.length ?? 0) == desimal;
  }
}
