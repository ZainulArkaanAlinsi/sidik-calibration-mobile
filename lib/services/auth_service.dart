import '../models/user.dart';

/// Hasil login: token + user yang login.
class AuthSession {
  const AuthSession({required this.token, required this.user});

  final String token;
  final User user;
}

/// Error yang pesannya layak ditampilin ke user apa adanya.
/// Beda dari exception teknis (timeout, parsing) yang mesti disembunyiin.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// [AuthException] yang **masih bawa isi respons servernya**.
///
/// Perlu karena sebagian jawaban gagal itu bukan sekadar pesan: `POST
/// /calibrations/{id}/approve` nolak sekali dengan `422` + `butuh_konfirmasi:
/// true` + seluruh hasil `validasi`-nya, dan admin harus lihat temuannya buat
/// mutusin lanjut atau nggak. Kalau body-nya dibuang, satu-satunya jalan
/// nampilin temuan itu nembak `/validasi` lagi — padahal barusan dikirim.
///
/// Turunan [AuthException] **dengan sengaja**: semua `catch (AuthException)`
/// yang udah ada tetap jalan tanpa disentuh.
class ApiException extends AuthException {
  const ApiException(
    super.message, {
    required this.status,
    this.body = const {},
  });

  final int status;
  final Map<String, dynamic> body;

  /// Server minta konfirmasi sadar sebelum lanjut (mis. approve yang hasil
  /// hitung ulangnya beda dari yang tersimpan).
  bool get butuhKonfirmasi => body['butuh_konfirmasi'] == true;
}

/// [AuthException] buat permintaan yang GAGAL SAMPAI ke server (sinyal hilang,
/// timeout, koneksi terputus) — bukan yang ditolak server.
///
/// Turunan [AuthException] dengan sengaja, sama alasannya dengan
/// [ApiException]: semua `catch (AuthException)` yang sudah ada tetap jalan,
/// pesannya sama persis. Bedanya cuma bisa DIKENALI — dan itu yang dibutuhkan
/// antrean draf offline: "server nggak terjangkau" boleh disimpan di HP dan
/// dikirim nanti, "server menolak isinya" nggak.
class KoneksiException extends AuthException {
  const KoneksiException(super.message);
}

/// Jabat tangan TLS gagal (sertifikat tidak dipercaya, biasanya jam/tanggal HP
/// salah). Server TERJANGKAU tapi koneksinya tidak aman — BUKAN offline, jadi
/// tidak masuk [gagalJaringan] dan tidak disimpan ke antrean offline.
class KoneksiAmanException extends AuthException {
  const KoneksiAmanException(super.message);
}

/// Galat ini artinya server NGGAK TERJANGKAU (bukan menolak)?
///
/// Diputuskan dari hasil permintaannya, bukan dari `connectivity_plus`: wifi
/// tersambung belum tentu servernya bisa dicapai, dan server Render yang lagi
/// tidur menjawab 502/503/504 walau sinyalnya penuh.
bool gagalJaringan(Object? galat) =>
    galat is KoneksiException ||
    (galat is ApiException && const {502, 503, 504}.contains(galat.status));

/// `kode` 403 dari `POST /login` untuk akun yang mendaftar sendiri dan belum
/// disetujui admin (kontrak 5 Des 2026).
const kodeAkunMenungguPersetujuan = 'akun_menunggu_persetujuan';

/// Pesan app untuk [kodeAkunMenungguPersetujuan]. Kalimat app, bukan pesan
/// server, supaya selalu jelas apa yang harus ditunggu.
const pesanAkunMenungguPersetujuan =
    'Akun kamu sudah terdaftar, tapi belum disetujui admin. Kamu bisa '
    'masuk setelah admin menyetujui dan memilih peranmu.';

/// Isi link reset sandi dari email: `token` dan `email`.
///
/// Server membentuk link `sidik://reset-password?token=...&email=...`
/// (`RESET_PASSWORD_URL` di API). Pengguna menyalin link itu dari email lalu
/// menempelnya di layar "Atur sandi baru"; yang ditempel boleh link utuh
/// (skema apa pun, termasuk `https://...?...`) atau tokennya saja.
class TautanReset {
  const TautanReset({required this.token, this.email});

  final String token;
  final String? email;

  /// `null` kalau [teks] kosong atau link tanpa `token`.
  static TautanReset? baca(String teks) {
    final t = teks.trim();
    if (t.isEmpty) return null;
    if (!t.contains('token=')) {
      // Token saja. Token Laravel = 64 heksadesimal; yang lain (spasi, link
      // tanpa `token=`) ditolak supaya tidak terkirim sebagai token.
      return RegExp(r'^[A-Za-z0-9]+$').hasMatch(t)
          ? TautanReset(token: t)
          : null;
    }
    final tanya = t.indexOf('?');
    final kueri = tanya >= 0 ? t.substring(tanya + 1) : t;
    final Map<String, String> p;
    try {
      p = Uri.splitQueryString(kueri.split('#').first);
    } on FormatException {
      return null;
    }
    final token = p['token']?.trim();
    if (token == null || token.isEmpty) return null;
    final email = p['email']?.trim();
    return TautanReset(
      token: token,
      email: email == null || email.isEmpty ? null : email,
    );
  }
}

/// Kontrak auth. UI & provider ngomongnya ke sini, bukan ke implementasi —
/// jadi ganti dari mock ke API asli cukup ganti satu baris di
/// `authServiceProvider`.
abstract class AuthService {
  /// [identifier] bisa **Employee ID** (mis. `SDK-0001`) **atau email** —
  /// teknisi di lapangan hafal nomor pegawainya, bukan emailnya. Backend yang
  /// nentuin itu ID atau email (lihat `docs/kontrak-api.md`).
  Future<AuthSession> login({
    required String identifier,
    required String password,
  });

  /// Daftar akun lab baru (`POST /daftar`, keputusan pemilik 5 Des 2026:
  /// karyawan lab boleh mendaftar sendiri). Akunnya lahir `pending`; admin /
  /// super admin yang menyetujui dan memilih perannya. Tidak ada token yang
  /// diterima — orangnya baru bisa masuk sesudah disetujui.
  ///
  /// Lempar [ApiException] (422 berisi `errors` per kolom, 429 throttle).
  Future<void> daftar({
    required String name,
    required String email,
    required String password,
    String? employeeId,
    String? departemen,
  });

  /// Minta link reset password dikirim ke email.
  ///
  /// Lempar [AuthException] kalau emailnya nggak terdaftar — ini permintaan
  /// eksplisit di catatan harian (state "error email nggak terdaftar").
  ///
  /// Catatan keamanan yang perlu diomongin sama backend: bilang "email nggak
  /// terdaftar" itu ngebocorin email mana yang punya akun (user enumeration).
  /// Praktik yang lebih aman: selalu jawab "kalau emailnya terdaftar, link
  /// udah dikirim". Sementara ini ngikutin catatan harian dulu.
  Future<void> requestPasswordReset(String email);

  /// Set password baru buat akun [email] (`POST /reset-password`).
  ///
  /// [token] = token reset dari link di email
  /// (`sidik://reset-password?token=...&email=...`, lihat [TautanReset]).
  /// Tanpa token server menjawab 422 — kepemilikan email dibuktikan oleh
  /// token itu. Token salah/kedaluwarsa juga 422.
  Future<void> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  });

  /// Validasi token yang tersimpan waktu app dibuka (splash).
  Future<User> me(String token);

  Future<void> logout(String token);

  /// Cabut **semua** sesi user ini di semua perangkat — termasuk yang lagi
  /// dipakai sekarang. Balikin jumlah sesi yang kecabut (`sesi_dicabut`).
  ///
  /// Kenapa ini perlu ada: token Sanctum **nggak kadaluarsa sendiri**. Jadi
  /// kalau HP teknisi ilang atau dicuri, sesinya di HP itu hidup selamanya —
  /// dan nggak ada cara nyabutnya selain nonaktifin akunnya (kelewat keras,
  /// orangnya jadi nggak bisa kerja). Ini jalan keluarnya.
  Future<int> logoutAll(String token);
}
