import '../core/utils/parse_list.dart';
import 'api_client.dart';

/// Jenis akun yang menunggu persetujuan (`jenis` di `GET /akun-menunggu`).
enum JenisAkun {
  pelanggan,
  lab;

  static JenisAkun dariApi(Object? jenis, Object? role) => switch (jenis) {
    'pelanggan' => JenisAkun.pelanggan,
    'lab' => JenisAkun.lab,
    // Server lama tanpa `jenis`: peran `pelanggan` = akun aplikasi pelanggan,
    // selain itu orang lab.
    _ => role == 'pelanggan' ? JenisAkun.pelanggan : JenisAkun.lab,
  };

  String get label => switch (this) {
    JenisAkun.pelanggan => 'Pelanggan',
    JenisAkun.lab => 'Lab',
  };
}

/// Satu akun `pending` (pelanggan dari Masuk dengan Google, atau karyawan lab
/// yang mendaftar sendiri). Kontrak 5 Des 2026.
class AkunMenunggu {
  const AkunMenunggu({
    required this.id,
    required this.nama,
    required this.email,
    required this.jenis,
    this.employeeId,
    this.departemen,
    this.dibuatPada,
  });

  final int id;
  final String nama;
  final String email;
  final JenisAkun jenis;
  final String? employeeId;
  final String? departemen;
  final DateTime? dibuatPada;

  static String? _teks(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  factory AkunMenunggu.fromJson(Map<String, dynamic> j) => AkunMenunggu(
    id: (j['id'] as num).toInt(),
    nama: _teks(j['name']) ?? _teks(j['nama']) ?? '-',
    email: _teks(j['email']) ?? '-',
    jenis: JenisAkun.dariApi(j['jenis'], j['role']),
    employeeId: _teks(j['employee_id']),
    departemen: _teks(j['departemen']) ?? _teks(j['department']),
    dibuatPada: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
  );
}

/// Satu halaman `GET /akun-menunggu` (paginator Laravel: `data` + `meta`).
class HalamanAkunMenunggu {
  const HalamanAkunMenunggu({
    required this.isi,
    required this.halaman,
    required this.halamanTerakhir,
    required this.total,
  });

  final List<AkunMenunggu> isi;
  final int halaman;
  final int halamanTerakhir;
  final int total;

  bool get adaLagi => halaman < halamanTerakhir;

  factory HalamanAkunMenunggu.fromJson(Map<String, dynamic> j) {
    final isi = parseListAman(
      j['data'] as List<dynamic>? ?? const [],
      AkunMenunggu.fromJson,
    );
    // Paginator Laravel bisa menaruh angka di `meta` (Resource) atau di
    // akar (paginator mentah).
    final meta = j['meta'] is Map ? j['meta'] as Map : j;
    int angka(Object? v, int cadangan) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? cadangan;
    return HalamanAkunMenunggu(
      isi: isi,
      halaman: angka(meta['current_page'], 1),
      halamanTerakhir: angka(meta['last_page'], 1),
      total: angka(meta['total'], isi.length),
    );
  }
}

/// Akun yang menunggu persetujuan admin / super admin. Server yang
/// menegakkan peran (`role:admin` + super admin); layar hanya pintunya.
abstract class AkunMenungguService {
  Future<HalamanAkunMenunggu> daftar(
    String token, {
    String? cari,
    JenisAkun? jenis,
    int halaman = 1,
  });

  /// Pelanggan: [customerId] wajib. Lab: [role] wajib (`admin`/`teknisi`).
  Future<void> setujui(String token, int id, {int? customerId, String? role});

  Future<void> tolak(String token, int id, {String? alasan});
}

class ApiAkunMenungguService implements AkunMenungguService {
  ApiAkunMenungguService(this._api);

  final ApiClient _api;

  @override
  Future<HalamanAkunMenunggu> daftar(
    String token, {
    String? cari,
    JenisAkun? jenis,
    int halaman = 1,
  }) async {
    final kata = cari?.trim() ?? '';
    final q = <String, String>{
      if (kata.isNotEmpty) 'q': kata,
      if (jenis != null) 'jenis': jenis.name,
      if (halaman > 1) 'page': '$halaman',
    };
    final path = q.isEmpty
        ? '/akun-menunggu'
        : '/akun-menunggu?${Uri(queryParameters: q).query}';
    return HalamanAkunMenunggu.fromJson(await _api.get(path, token: token));
  }

  @override
  Future<void> setujui(
    String token,
    int id, {
    int? customerId,
    String? role,
  }) async {
    await _api.post(
      '/akun-menunggu/$id/setujui',
      token: token,
      body: {'customer_id': ?customerId, 'role': ?role},
    );
  }

  @override
  Future<void> tolak(String token, int id, {String? alasan}) async {
    final a = alasan?.trim() ?? '';
    await _api.post(
      '/akun-menunggu/$id/tolak',
      token: token,
      body: {if (a.isNotEmpty) 'alasan': a},
    );
  }
}

/// Data tiruan untuk mode mock dan render layar.
class MockAkunMenungguService implements AkunMenungguService {
  MockAkunMenungguService({List<AkunMenunggu>? awal})
    : _akun =
          awal ??
          [
            AkunMenunggu(
              id: 31,
              nama: 'Rina Kartika',
              email: 'rina.kartika@gmail.com',
              jenis: JenisAkun.pelanggan,
              dibuatPada: DateTime(2026, 12, 5, 9, 12),
            ),
            AkunMenunggu(
              id: 30,
              nama: 'Fajar Nugroho',
              email: 'fajar@pt-sidik.com',
              jenis: JenisAkun.lab,
              employeeId: 'SDK-0031',
              departemen: 'Kalibrasi',
              dibuatPada: DateTime(2026, 12, 5, 8, 40),
            ),
            AkunMenunggu(
              id: 29,
              nama: 'Siti Rahma',
              email: 'siti.rahma@contoh.example',
              jenis: JenisAkun.pelanggan,
              dibuatPada: DateTime(2026, 12, 4, 16, 5),
            ),
          ];

  final List<AkunMenunggu> _akun;

  @override
  Future<HalamanAkunMenunggu> daftar(
    String token, {
    String? cari,
    JenisAkun? jenis,
    int halaman = 1,
  }) async {
    final kata = cari?.trim().toLowerCase() ?? '';
    final isi = _akun
        .where((a) => jenis == null || a.jenis == jenis)
        .where(
          (a) =>
              kata.isEmpty ||
              a.nama.toLowerCase().contains(kata) ||
              a.email.toLowerCase().contains(kata),
        )
        .toList();
    return HalamanAkunMenunggu(
      isi: isi,
      halaman: 1,
      halamanTerakhir: 1,
      total: isi.length,
    );
  }

  @override
  Future<void> setujui(
    String token,
    int id, {
    int? customerId,
    String? role,
  }) async => _akun.removeWhere((a) => a.id == id);

  @override
  Future<void> tolak(String token, int id, {String? alasan}) async =>
      _akun.removeWhere((a) => a.id == id);
}
