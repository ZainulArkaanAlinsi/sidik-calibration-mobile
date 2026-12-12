import 'semantik_awan.dart';

/// Hasil baca SATU foto lembar kerja oleh pembaca awan server
/// (`POST /v1/pindai-lembar`, server meneruskan ke Gemini; keputusan pemilik
/// 4 Des 2026). Bentuknya struktur, bukan koordinat: identitas, lalu tabel
/// berisi baris dan sel dengan tanda kosong / dicoret / ragu.
///
/// Semua isinya USULAN. Klien tidak mengubah teks di sini (tidak ada
/// penggantian huruf ke digit): normalisasi angka dikerjakan pipeline lembar
/// yang sama dengan jalur ML Kit (`normalisasiAngka`, `tetapkanIsiSel`).
///
/// Parsing sengaja toleran: field yang hilang atau bertipe salah menjadi
/// kosong/ragu, tidak pernah menjadi angka.
class BacaanLembarAwan {
  const BacaanLembarAwan({
    this.namaAlat,
    this.judul,
    this.identitas = const [],
    this.centang = const [],
    this.tabel = const [],
    this.model = '',
    this.durasiMs = 0,
    this.semantik,
    this.kodeProfilTerdeteksi,
    this.sumberDeteksi,
  });

  /// Kode profil/form hasil resolver server (`data.kode_profil_terdeteksi`),
  /// atau `null`. Usulan: dipakai hanya bila dikenal daftar formulir klien.
  final String? kodeProfilTerdeteksi;

  /// Asal deteksi di server ("kode_form", "nama", "petunjuk", ...), catatan saja.
  final String? sumberDeteksi;

  /// Nama alat yang tertulis di kepala kertas ("BATH"), atau `null`.
  final String? namaAlat;

  /// Judul lembar tercetak, atau `null`.
  final String? judul;

  final List<IdentitasAwan> identitas;

  /// Kotak centang tercetak (standar yang dipakai, dst.) dengan tandanya.
  final List<CentangAwan> centang;
  final List<TabelAwan> tabel;

  /// Model yang dipakai server (catatan saja).
  final String model;
  final int durasiMs;

  /// Lapisan pemetaan menurut kunci skema (`data.semantik`), atau `null` =
  /// jalur lama (bentuk tabel + ML Kit) tidak berubah.
  final SemantikAwan? semantik;

  factory BacaanLembarAwan.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    return BacaanLembarAwan(
      namaAlat: _teks(data['nama_alat']),
      judul: _teks(data['judul']),
      identitas: [
        for (final e in _daftar(data['identitas']))
          if (e is Map<String, dynamic>) IdentitasAwan.fromJson(e),
      ],
      centang: [
        for (final e in _daftar(data['centang']))
          if (e is Map<String, dynamic>) CentangAwan.fromJson(e),
      ],
      tabel: [
        for (final e in _daftar(data['tabel']))
          if (e is Map<String, dynamic>) TabelAwan.fromJson(e),
      ],
      model: data['model'] is String ? data['model'] as String : '',
      durasiMs: data['durasi_ms'] is num
          ? (data['durasi_ms'] as num).toInt()
          : 0,
      semantik: SemantikAwan.dari(data['semantik']),
      kodeProfilTerdeteksi: _teks(data['kode_profil_terdeteksi']),
      sumberDeteksi: _teks(data['sumber_deteksi']),
    );
  }
}

/// Satu kotak centang tercetak. [dicentang] `true` = ada tanda di kotak,
/// `false` = kotak kosong, `null` = tidak jelas. Hanya `true` TANPA [ragu]
/// yang boleh dipakai mencentang sesuatu di lembar.
class CentangAwan {
  const CentangAwan({required this.label, this.dicentang, this.ragu = false});

  final String label;
  final bool? dicentang;
  final bool ragu;

  factory CentangAwan.fromJson(Map<String, dynamic> json) => CentangAwan(
    label: _teks(json['label']) ?? '',
    dicentang: json['dicentang'] is bool ? json['dicentang'] as bool : null,
    ragu: json['ragu'] == true,
  );
}

/// Satu baris identitas ("Merk" : "Memmert").
class IdentitasAwan {
  const IdentitasAwan({required this.label, this.nilai, this.ragu = false});

  final String label;
  final String? nilai;
  final bool ragu;

  factory IdentitasAwan.fromJson(Map<String, dynamic> json) => IdentitasAwan(
    label: _teks(json['label']) ?? '',
    nilai: _teks(json['nilai']),
    ragu: json['ragu'] == true,
  );
}

/// Satu tabel: judul (opsional), judul kolom, dan baris sel.
class TabelAwan {
  const TabelAwan({this.judul, this.kolom = const [], this.baris = const []});

  final String? judul;
  final List<String> kolom;
  final List<List<SelAwan>> baris;

  factory TabelAwan.fromJson(Map<String, dynamic> json) => TabelAwan(
    judul: _teks(json['judul']),
    kolom: [
      for (final k in _daftar(json['kolom'])) k is String ? k.trim() : '',
    ],
    baris: [
      for (final b in _daftar(json['baris']))
        [
          for (final s in _daftar(b))
            s is Map<String, dynamic>
                ? SelAwan.fromJson(s)
                : SelAwan.takTerbaca,
        ],
    ],
  );
}

/// Satu sel. [teks] = nilai AKHIR yang tertulis (pengganti bila ada coretan),
/// `null` bila kosong, tak terbaca, atau dicoret tanpa pengganti.
class SelAwan {
  const SelAwan({
    this.teks,
    this.kosong = false,
    this.dicoret = false,
    this.ragu = false,
  });

  /// Sel yang bentuknya tidak dikenali: ada sesuatu, tidak terbaca.
  static const takTerbaca = SelAwan(ragu: true);

  final String? teks;
  final bool kosong;
  final bool dicoret;
  final bool ragu;

  factory SelAwan.fromJson(Map<String, dynamic> json) {
    final teks = _teks(json['teks']);

    return SelAwan(
      teks: teks,
      // `kosong` hanya dipercaya bila memang tanpa teks.
      kosong: json['kosong'] == true && teks == null,
      dicoret: json['dicoret'] == true,
      // Ada teks tetapi model bilang kosong = bertentangan: ragu.
      ragu: json['ragu'] == true || (json['kosong'] == true && teks != null),
    );
  }
}

/// Teks yang sudah dibuang spasi ujungnya; string kosong/bukan string = `null`.
/// Angka JSON (bukan string) tidak diterima: bentuk tulisannya ("1,50") sudah
/// hilang, jadi dianggap tak terbaca, bukan ditebak.
String? _teks(Object? v) {
  if (v is! String) return null;
  final t = v.trim();

  return t.isEmpty ? null : t;
}

List<Object?> _daftar(Object? v) => v is List ? v : const [];
