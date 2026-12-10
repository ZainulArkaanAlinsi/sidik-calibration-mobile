/// Lapisan SEMANTIK jawaban `POST /v1/pindai-lembar` (`data.semantik`, API
/// PR #362): server memetakan kolom foto ke KUNCI SKEMA profil menurut makna
/// judulnya, jadi HP mengisi lembar menurut kunci (tabel / kolom / titik ukur
/// / pengulangan / bidang), bukan menurut bentuk tabel di kertas.
///
/// Semua isinya USULAN. Parsing toleran: field hilang atau bertipe salah
/// menjadi kosong, tidak pernah menjadi angka. Teks tidak diubah klien.
class SemantikAwan {
  const SemantikAwan({
    this.profil,
    this.bidang = const {},
    this.tabel = const [],
    this.takTerpetakan = const [],
    this.peringatan = const [],
  });

  /// Kode profil yang dipakai server (`ph_meter`).
  final String? profil;

  /// Bidang di luar tabel, per kunci field skema (`suhu_awal`).
  final Map<String, BuktiAwan> bidang;
  final List<TabelSemantik> tabel;

  /// Judul/field/kolom di foto yang tidak dikenal skema (tanpa nilai).
  final List<TakTerpetakan> takTerpetakan;
  final List<String> peringatan;

  /// Ada sesuatu yang bisa dipakai mengisi lembar?
  bool get adaIsi => bidang.isNotEmpty || tabel.any((t) => t.sel.isNotEmpty);

  /// `null` bila [json] bukan objek (server mengirim `null` bila lapisan ini
  /// gagal; kunci hilang = profil tidak dikenal): jalur lama dipakai.
  static SemantikAwan? dari(Object? json) {
    if (json is! Map<String, dynamic>) return null;

    final bidang = <String, BuktiAwan>{};
    final mentah = json['bidang'];
    if (mentah is Map<String, dynamic>) {
      for (final e in mentah.entries) {
        final v = e.value;
        if (v is Map<String, dynamic>) bidang[e.key] = BuktiAwan.fromJson(v);
      }
    }

    return SemantikAwan(
      profil: _teks(json['profil']),
      bidang: bidang,
      tabel: [
        for (final e in _daftar(json['tabel']))
          if (e is Map<String, dynamic>) TabelSemantik.fromJson(e),
      ],
      takTerpetakan: [
        for (final e in _daftar(json['tak_terpetakan']))
          if (e is Map<String, dynamic>) TakTerpetakan.fromJson(e),
      ],
      peringatan: [
        for (final e in _daftar(json['peringatan']))
          if (e is String && e.trim().isNotEmpty) e.trim(),
      ],
    );
  }
}

class TakTerpetakan {
  const TakTerpetakan({required this.jenis, required this.teks});

  /// `field` | `kolom` | `tabel`.
  final String jenis;
  final String teks;

  factory TakTerpetakan.fromJson(Map<String, dynamic> json) => TakTerpetakan(
    jenis: _teks(json['jenis']) ?? '',
    teks: _teks(json['teks']) ?? '',
  );
}

/// Satu tabel skema (`key` = `tahap` tabel di profil).
class TabelSemantik {
  const TabelSemantik({
    required this.key,
    this.judul,
    this.sel = const [],
    this.peringatan = const [],
  });

  final String key;
  final String? judul;
  final List<SelSemantik> sel;
  final List<String> peringatan;

  factory TabelSemantik.fromJson(Map<String, dynamic> json) => TabelSemantik(
    key: _teks(json['key']) ?? '',
    judul: _teks(json['judul']),
    sel: [
      for (final e in _daftar(json['sel']))
        if (e is Map<String, dynamic>) SelSemantik.fromJson(e),
    ],
    peringatan: [
      for (final e in _daftar(json['peringatan']))
        if (e is String && e.trim().isNotEmpty) e.trim(),
    ],
  );
}

/// Satu sel semantik: alamat menurut kunci skema + bukti nilainya.
class SelSemantik {
  const SelSemantik({
    required this.kolom,
    required this.bukti,
    this.titikUkur,
    this.titikTeks,
    this.barisKe,
    this.pengulangan = 0,
  });

  /// Urutan baris (1..n) bila titik skema tak berangka (Titik 1/MIN, Termokopel n).
  final int? barisKe;

  /// Kunci kolom skema (= `field_id` sel templat).
  final String kolom;

  /// Titik ukur skema bila tercetak dan dikenal; `null` bila tidak.
  final double? titikUkur;
  final String? titikTeks;

  /// Nomor pengulangan (1..n), 0 = tidak berlaku.
  final int pengulangan;
  final BuktiAwan bukti;

  factory SelSemantik.fromJson(Map<String, dynamic> json) => SelSemantik(
    kolom: _teks(json['kolom']) ?? '',
    titikUkur: json['titik_ukur'] is num
        ? (json['titik_ukur'] as num).toDouble()
        : null,
    titikTeks: _teks(json['titik_teks']),
    barisKe: json['baris_ke'] is num ? (json['baris_ke'] as num).toInt() : null,
    pengulangan: json['pengulangan'] is num
        ? (json['pengulangan'] as num).toInt()
        : 0,
    bukti: BuktiAwan.fromJson(json),
  );
}

/// Bukti satu nilai. [nilai] != null berarti server sudah memeriksa [rawText]
/// (angka murni); yang DIISI ke lembar tetap [rawText] (bentuk tulisan, mis.
/// "4,0", tidak hilang lewat double).
class BuktiAwan {
  const BuktiAwan({
    this.rawText,
    this.nilai,
    this.status = 'tak_terbaca',
    this.confidence,
    this.ragu = false,
    this.alasan = const [],
  });

  final String? rawText;

  /// Angka (kolom/field angka) atau teks; `null` = tidak ada nilai.
  final Object? nilai;

  /// `terbaca` | `kosong` | `dicoret_diganti` | `tak_terbaca`.
  final String status;
  final double? confidence;
  final bool ragu;
  final List<String> alasan;

  bool get kosong => status == 'kosong';
  bool get dicoretDiganti => status == 'dicoret_diganti';

  /// Hanya bukti dengan nilai dan teks asal yang boleh mengisi field.
  bool get bisaDiisi =>
      nilai != null && !kosong && (rawText != null || nilai is String);

  /// Teks yang dituang: tulisan asli bila ada.
  String? get teks => rawText ?? (nilai is String ? nilai as String : null);

  factory BuktiAwan.fromJson(Map<String, dynamic> json) {
    final n = json['nilai'];

    return BuktiAwan(
      rawText: _teks(json['raw_text']),
      nilai: n is num || n is String ? n : null,
      status: _teks(json['status']) ?? 'tak_terbaca',
      confidence: json['confidence'] is num
          ? (json['confidence'] as num).toDouble()
          : null,
      ragu: json['ragu'] == true,
      alasan: [
        for (final e in _daftar(json['alasan']))
          if (e is String && e.trim().isNotEmpty) e.trim(),
      ],
    );
  }
}

String? _teks(Object? v) {
  if (v is! String) return null;
  final t = v.trim();

  return t.isEmpty ? null : t;
}

List<Object?> _daftar(Object? v) => v is List ? v : const [];
