import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import 'auth_service.dart';

/// Pengamat jawaban gagal: `(status, jalur, body, tokenYangDipakai)`.
typedef PengamatGagal =
    void Function(
      int status,
      String jalur,
      Map<String, dynamic> body,
      String? token,
    );

/// Pembungkus HTTP buat semua panggilan ke `sidik-calibration-api`.
///
/// Tugasnya cuma dua: nempelin header yang bener (termasuk token Sanctum),
/// dan **nerjemahin error HTTP jadi pesan yang layak dibaca manusia**.
/// Layar nggak boleh lihat status code mentah — itu tugas file ini.
class ApiClient {
  ApiClient({
    http.Client? client,
    String? baseUrl,
    bool bangunkanDulu = false,
    this.pengamatGagal,
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl ?? AppConfig.apiBaseUrl,
       _bangunkanDulu = bangunkanDulu;

  /// Dipanggil untuk setiap jawaban non-2xx yang SAMPAI dari server (bukan
  /// galat koneksi), sebelum [ApiException] dilempar. Pemanggil tetap
  /// menerima exception yang sama persis; ini hanya jalur samping supaya
  /// aplikasi bisa bereaksi pada `401` (sesi dicabut) dan `503
  /// fitur_dimatikan` tanpa tiap layar menanganinya sendiri.
  ///
  /// Tidak boleh melempar: galat di pengamat ditelan.
  final PengamatGagal? pengamatGagal;

  void _beritahu(
    int status,
    String? jalur,
    Map<String, dynamic> body,
    String? token,
  ) {
    final pengamat = pengamatGagal;
    if (pengamat == null || status < 300) return;
    try {
      pengamat(status, jalur ?? '', body, token);
    } catch (e) {
      debugPrint('ApiClient: pengamat gagal: $e');
    }
  }

  final http.Client _client;
  final String _baseUrl;

  /// Bangunkan server lewat `GET /health` sebelum kiriman yang TIDAK boleh
  /// diulang. Lihat [_pastikanBangun].
  ///
  /// Bawaan `false` supaya client yang disuntik di test tetap menghitung
  /// panggilan persis seperti dulu; produksi menyalakannya di
  /// `apiClientProvider`.
  final bool _bangunkanDulu;

  /// Terakhir kali server benar-benar menjawab (bukan 502/503/504 dari
  /// proxy Render yang servernya belum siap).
  DateTime? _terakhirTersambung;

  /// Render paket gratis menidurkan layanan sesudah ~15 menit nganggur. Di
  /// bawah 10 menit servernya pasti masih bangun, jadi pemanasan dilewati.
  static const _anggapMasihBangun = Duration(minutes: 10);

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$_baseUrl$path').replace(queryParameters: query);

  Map<String, String> _headers(String? token) => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    // Sanctum: token dikirim apa adanya sebagai Bearer. Bentuknya
    // `1|JpQDXLhSEz...`, bukan JWT — tapi caranya sama persis.
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> get(String path, {String? token}) async {
    // Pembacaan aman diulang berapa kali pun — nggak ada yang berubah di
    // server. Ini juga yang paling sering kena pergantian & bangun-tidur
    // server, karena tiap layar dibuka pasti ngambil data dulu.
    return _kirim(
      () => _client.get(_uri(path), headers: _headers(token)),
      bolehUlang: true,
      jalur: path,
      token: token,
    );
  }

  /// [timeout] dinaikin buat endpoint yang kerjanya SINKRON — mis. kirim
  /// email sertifikat, yang balik sesudah SMTP beneran ngirim, bukan sesudah
  /// masuk antrean. Timeout bawaan 20 detik gampang kelewat di situ, dan
  /// kalau kita nyerah duluan admin ngira gagal padahal servernya masih jalan.
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Duration? timeout,
  }) async {
    // Cuma kiriman ber-`client_request_id` yang diulang. Backend nyari sesi
    // dengan kunci sama sebelum bikin baru, jadi kiriman kedua mendarat di
    // sesi yang itu-itu juga — bukan sesi kalibrasi kembar.
    //
    // `POST` lain (approve, reject, kirim email) SENGAJA nggak diulang:
    // nggak ada kunci yang bikin server tau itu kiriman yang sama, dan email
    // sertifikat yang kekirim dua kali ke pelanggan nggak bisa ditarik balik.
    return _kirim(
      () => _client.post(
        _uri(path),
        headers: _headers(token),
        body: jsonEncode(body ?? {}),
      ),
      timeout: timeout,
      bolehUlang: body != null && body['client_request_id'] != null,
      jalur: path,
      token: token,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    // `PUT` mengganti isi sumber daya, bukan nambah yang baru — dijalankan
    // dua kali hasilnya sama persis. Ini yang dipakai "lanjutkan draft" dan
    // "perbaiki lembar kerja".
    return _kirim(
      () => _client.put(
        _uri(path),
        headers: _headers(token),
        body: jsonEncode(body ?? {}),
      ),
      bolehUlang: true,
      jalur: path,
      token: token,
    );
  }

  /// Dipakai kolom administratif sesi (`PATCH /calibrations/{id}/admin`) —
  /// PATCH, bukan PUT, karena yang dikirim cuma kolom yang diubah.
  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    return _kirim(
      () => _client.patch(
        _uri(path),
        headers: _headers(token),
        body: jsonEncode(body ?? {}),
      ),
      jalur: path,
      token: token,
    );
  }

  /// [body] opsional — dipakai `DELETE /device-tokens`, yang butuh nyebut
  /// token perangkat MANA yang dicabut. Pemanggil lama nggak berubah: tanpa
  /// [body], badannya nggak ikut dikirim sama sekali, sama persis kayak dulu.
  Future<Map<String, dynamic>> delete(
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    return _kirim(
      () => _client.delete(
        _uri(path),
        headers: _headers(token),
        body: body == null ? null : jsonEncode(body),
      ),
      jalur: path,
      token: token,
    );
  }

  /// Unggah file (multipart) — dipakai Import Excel & foto OCR.
  ///
  /// Nggak lewat [_headers]: `Content-Type` harus dibiarin `http` yang nyusun
  /// (dia yang tau boundary multipart-nya). Kalau dipaksa
  /// `application/json` kayak endpoint lain, server nolak sebelum baca filenya.
  ///
  /// [timeout] lebih longgar dari request biasa: file 10 MB lewat sinyal
  /// lapangan nggak bakal kelar dalam 20 detik.
  Future<Map<String, dynamic>> unggahFile(
    String path, {
    required String field,
    required String filePath,
    Map<String, String> fields = const {},
    String? token,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    return _kirim(
      () async {
        final request = http.MultipartRequest('POST', _uri(path))
          ..headers.addAll({
            'Accept': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          })
          ..fields.addAll(fields)
          ..files.add(await http.MultipartFile.fromPath(field, filePath));

        // `request.send()` sengaja NGGAK dipakai: dia bikin `http.Client()`
        // BARU sendiri di dalam, jadi client yang disuntik lewat konstruktor
        // nggak kepakai sama sekali di jalur unggah. Efeknya jalur ini satu-
        // satunya yang nggak bisa dites — mock client di test nggak pernah
        // kena, jadi unggah foto & Import Excel lolos tanpa uji apa pun.
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      },
      // Timeout-nya dioper ke [_kirim], BUKAN dipasang di dalam closure.
      // Dulu dipasang di dalam, dan itu nggak ada efeknya: `_kirim` membungkus
      // seluruh closure dengan batas bawaan 20 detik, jadi 20 detik yang
      // menang dan unggahan >20 detik selalu mati duluan dengan "Server nggak
      // nyaut" — persis di sinyal lapangan yang bikin batas 60 detik ini ada.
      timeout: timeout,
      jalur: path,
      token: token,
    );
  }

  /// Unggah beberapa berkas SEKALIGUS sama bodi bersarang — dipakai kiriman
  /// hasil pindai lembar kerja (`POST /worksheet-scans`).
  ///
  /// Beda dari [unggahFile] yang cuma bawa satu berkas + kolom datar: bodinya
  /// di sini array bersarang (80+ sel, tiap sel punya kotak sendiri), dan
  /// citranya lampiran yang boleh nggak ada. `multipart` nggak kenal JSON, jadi
  /// bodinya diratakan jadi kolom bertanda kurung (`sel[0][kotak][x]`) — bentuk
  /// yang Laravel rakit balik jadi array yang sama persis.
  Future<Map<String, dynamic>> unggahBanyak(
    String path, {
    required Map<String, dynamic> body,
    Map<String, ({String namaBerkas, Uint8List isi})> berkas = const {},
    String? token,
    Duration timeout = const Duration(seconds: 90),
  }) async {
    return _kirim(
      () async {
        final request = http.MultipartRequest('POST', _uri(path))
          ..headers.addAll({
            'Accept': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          })
          ..fields.addAll(ratakanUntukMultipart(body));

        for (final e in berkas.entries) {
          request.files.add(
            http.MultipartFile.fromBytes(
              e.key,
              e.value.isi,
              filename: e.value.namaBerkas,
            ),
          );
        }

        final streamed = await _client.send(request);

        return http.Response.fromStream(streamed);
      },
      timeout: timeout,
      jalur: path,
      token: token,
    );
  }

  /// Ambil **byte mentah**, bukan JSON — buat gambar yang dilayani di balik
  /// auth (tanda tangan sertifikat).
  ///
  /// Kenapa nggak `Image.network` aja: `Image.network` nggak bawa header
  /// `Authorization`, jadi endpoint yang butuh Bearer token bakal balikin
  /// `401` dan gambarnya nggak pernah muncul. Byte-nya ditarik di sini, terus
  /// dipasang lewat `Image.memory`.
  ///
  /// Balikin `null` kalau `404` — itu jawaban sah buat "belum ada tanda
  /// tangan yang diunggah", bukan error yang perlu diteriakin ke user.
  Future<Uint8List?> ambilBytes(String path, {String? token}) async {
    final http.Response res;

    try {
      res = await _client
          .get(
            _uri(path),
            headers: {if (token != null) 'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 20));
    } on SocketException {
      throw const KoneksiException(
        'Nggak bisa nyambung ke server. Cek koneksi kamu.',
      );
    } catch (_) {
      throw const KoneksiException('Server nggak nyaut. Coba lagi sebentar.');
    }

    if (res.statusCode == 404) return null;

    if (res.statusCode >= 200 && res.statusCode < 300) return res.bodyBytes;

    _beritahu(res.statusCode, path, _decode(res), token);

    throw ApiException(
      _pesanError(res.statusCode, _decode(res)),
      status: res.statusCode,
      body: const {},
    );
  }

  /// Jeda antar percobaan. Naik supaya percobaan pertama cepat (kedipan
  /// sedetik nggak usah bikin nunggu lama) tapi yang terakhir masih nutup
  /// pergantian server yang makan puluhan detik.
  static const _jedaUlang = [
    Duration(seconds: 1),
    Duration(seconds: 3),
    Duration(seconds: 8),
  ];

  /// Kode HTTP yang artinya "servernya lagi nggak siap", BUKAN "permintaanmu
  /// salah".
  ///
  /// 502/503/504 itu persis yang dibalikin Render waktu container lama
  /// dimatikan dan yang baru belum siap, dan waktu layanan paket gratis
  /// dibangunkan dari tidur. 500 SENGAJA nggak masuk: itu aplikasinya yang
  /// meledak, dan ngulang cuma ngulang ledakan yang sama.
  static const _kodeServerBelumSiap = {502, 503, 504};

  /// `GET` BERSYARAT: kirim `If-None-Match` kalau [etag] ada, dan terima
  /// `304 Not Modified` sebagai jawaban SAH — bukan galat.
  ///
  /// Dipakai lembar kerja (kontrak §4, FR-21): server mengirim `ETag` =
  /// sha256 badan final + `Cache-Control: private, no-cache`, dan menjawab
  /// `304` tanpa badan bila tidak ada yang berubah. [get] biasa melempar
  /// [ApiException] untuk apa pun di luar 2xx — termasuk 304 — makanya jalur
  /// ini terpisah, dan [get] sendiri tidak disentuh.
  ///
  /// Penanganan koneksi, pengulangan (`GET` aman diulang), dan pesan galat
  /// sama persis dengan [get]: lewat [_kirimMentah] yang sama.
  Future<ResponsBersyarat> getBersyarat(
    String path, {
    String? token,
    String? etag,
  }) async {
    final res = await _kirimMentah(
      () => _client.get(
        _uri(path),
        headers: {
          ..._headers(token),
          if (etag != null && etag.isNotEmpty) 'If-None-Match': etag,
        },
      ),
      bolehUlang: true,
      jalur: path,
      token: token,
    );

    // `package:http` menyimpan nama header dalam huruf kecil.
    final etagBaru = res.headers['etag'];

    if (res.statusCode == 304) {
      return ResponsBersyarat(
        status: 304,
        json: const {},
        badan: '',
        // 304 boleh mengulang ETag-nya; kalau tidak, yang lama tetap berlaku.
        etag: etagBaru ?? etag,
      );
    }

    final json = _decode(res);

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return ResponsBersyarat(
        status: res.statusCode,
        json: json,
        badan: res.body,
        etag: etagBaru,
      );
    }

    throw ApiException(
      _pesanError(res.statusCode, json),
      status: res.statusCode,
      body: json,
    );
  }

  Future<Map<String, dynamic>> _kirim(
    Future<http.Response> Function() request, {
    Duration? timeout,
    bool bolehUlang = false,
    String? jalur,
    String? token,
  }) async {
    final res = await _kirimMentah(
      request,
      timeout: timeout,
      bolehUlang: bolehUlang,
      jalur: jalur,
      token: token,
    );

    final json = _decode(res);

    if (res.statusCode >= 200 && res.statusCode < 300) return json;

    // Body-nya ikut dilempar, bukan cuma pesannya: sebagian jawaban gagal
    // isinya data yang harus ditampilin (mis. `validasi` + `butuh_konfirmasi`
    // di approve). Lihat ApiException.
    throw ApiException(
      _pesanError(res.statusCode, json),
      status: res.statusCode,
      body: json,
    );
  }

  /// Kirim + terjemahkan galat KONEKSI jadi pesan manusia; status HTTP apa pun
  /// dipulangkan apa adanya. Dipisah dari [_kirim] supaya [getBersyarat] bisa
  /// membaca header & status 304 lewat jalur koneksi yang sama persis.
  Future<http.Response> _kirimMentah(
    Future<http.Response> Function() request, {
    Duration? timeout,
    bool bolehUlang = false,
    String? jalur,
    String? token,
  }) async {
    final http.Response res;

    if (!bolehUlang && _bangunkanDulu) await _pastikanBangun();

    try {
      res = await _dengarUlang(
        request,
        timeout: timeout,
        bolehUlang: bolehUlang,
      );
    } on SocketException {
      // Paling sering kejadian: teknisi di lapangan sinyalnya ilang, atau
      // `php artisan serve` di laptop belum dinyalain.
      //
      // `KoneksiException` (turunan AuthException, pesan sama): antrean draf
      // offline perlu membedakan "server nggak terjangkau" dari "ditolak".
      throw const KoneksiException(
        'Nggak bisa nyambung ke server. Cek koneksi kamu.',
      );
    } on TimeoutException {
      throw const KoneksiException('Server nggak nyaut. Coba lagi sebentar.');
    } on HandshakeException catch (e) {
      debugPrint('ApiClient: TLS gagal: $e');
      throw const KoneksiAmanException(
        'Koneksi aman ke server gagal (sertifikat). Cek jam & tanggal perangkat.',
      );
    } on http.ClientException catch (e) {
      debugPrint('ApiClient: koneksi terputus: $e');
      throw KoneksiException('Koneksi ke server terputus: ${e.message}');
    } catch (e, st) {
      // DULU semua jatuh ke "Server nggak nyaut" — termasuk galat yang
      // lahir di APLIKASI sendiri sebelum satu byte pun terkirim (mis. isian
      // yang gagal di-`jsonEncode`). 15 Sep 2026 laporan "semua tombol error,
      // server nggak nyaut" datang dari laptop yang koneksi Dart-nya ke server
      // terbukti sehat — pesan yang menyamaratakan itu membuat akar sebabnya
      // tidak bisa dilacak dari layar. Jenis galatnya sekarang ikut tertulis.
      debugPrint('ApiClient: galat tak terduga: $e\n$st');
      throw AuthException(
        'Permintaan gagal sebelum dijawab server (${e.runtimeType}). '
        'Kirim tangkapan layar pesan ini ke admin.',
      );
    }

    if (res.statusCode >= 400) {
      _beritahu(res.statusCode, jalur, _decode(res), token);
    }

    return res;
  }

  /// Coba lagi waktu yang gagal SERVERNYA, bukan permintaannya.
  ///
  /// ## Kenapa ini ada
  ///
  /// Sebelumnya satu kali gagal langsung jadi pesan merah di layar teknisi.
  /// Itu bikin dua keadaan yang sebenarnya normal kebaca sebagai kerusakan:
  ///
  ///  1. **Server lagi diganti.** Tiap deploy, container lama dimatikan dan
  ///     yang baru butuh belasan detik buat siap. Selama itu Render jawab
  ///     502/503/504.
  ///  2. **Server lagi bangun.** Paket gratis Render menidurkan layanannya
  ///     sesudah ~15 menit nganggur; permintaan pertama sesudah itu butuh
  ///     30–60 detik.
  ///
  /// Dua-duanya sembuh sendiri kalau ditunggu. Yang salah bukan servernya,
  /// tapi aplikasinya yang nyerah di percobaan pertama.
  ///
  /// ## Kenapa nggak semua diulang
  ///
  /// [bolehUlang] dipasang PER PEMANGGIL, bukan dinyalain borongan. Ngulang
  /// permintaan yang sudah terlanjur sampai ke server bisa bikin kerjaan
  /// dobel — dan buat alat ukur, sesi kalibrasi dobel itu lebih buruk daripada
  /// satu pesan gagal.
  ///
  /// Yang aman diulang cuma yang hasilnya sama berapa kali pun dijalankan:
  /// pembacaan (`GET`), penggantian utuh (`PUT`), penghapusan (`DELETE`), dan
  /// `POST` yang bawa `client_request_id` — backend mendedup yang itu
  /// (`CalibrationController` nyari sesi ber-`client_request_id` sama sebelum
  /// bikin baru).
  Future<http.Response> _dengarUlang(
    Future<http.Response> Function() request, {
    Duration? timeout,
    required bool bolehUlang,
  }) async {
    // Bawaan dibedakan per jenis. Diukur di produksi 15 Sep 2026: server Render
    // gratis mengantre permintaan — 12 sekaligus menunggu sampai 13,7 detik —
    // jadi batas 20 detik lama menyerah di tengah antrean singkat.
    //
    // - Yang boleh diulang (baca): 30 detik, karena sesudahnya masih dicoba lagi.
    // - Yang TIDAK boleh diulang (kirim lembar kerja, approve, email): 60 detik.
    //   Menyerah terlalu cepat di sini paling mahal — servernya mungkin sudah
    //   menyimpan, sementara teknisi melihat "gagal" dan mengirim ulang.
    final batas =
        timeout ??
        (bolehUlang
            ? const Duration(seconds: 30)
            : const Duration(seconds: 60));

    for (var percobaan = 0; ; percobaan++) {
      final bolehLagi = bolehUlang && percobaan < _jedaUlang.length;

      try {
        final res = await request().timeout(batas);

        // 503 `fitur_dimatikan` = keputusan Super Admin, bukan server yang
        // lagi bangun: diulang pun jawabannya sama. Langsung dikembalikan.
        final belumSiap =
            _kodeServerBelumSiap.contains(res.statusCode) &&
            !(res.statusCode == 503 && _fiturDimatikan(res));

        if (!belumSiap) _terakhirTersambung = DateTime.now();

        if (bolehLagi && belumSiap) {
          await Future<void>.delayed(_jedaUlang[percobaan]);
          continue;
        }

        return res;
      } on SocketException {
        if (!bolehLagi) rethrow;
        await Future<void>.delayed(_jedaUlang[percobaan]);
      } on TimeoutException {
        if (!bolehLagi) rethrow;
        await Future<void>.delayed(_jedaUlang[percobaan]);
      }
    }
  }

  /// Pemanasan saat layar yang SEGERA butuh server dibuka (lembar kerja &
  /// pindai). Tidak ditunggu pemanggil, tidak pernah melempar, dan dilewati
  /// kalau server baru saja menjawab ([_pastikanBangun]).
  ///
  /// Hanya jalan bila [_bangunkanDulu] nyala (produksi): client yang disuntik
  /// test menghitung panggilan, dan `/health` tambahan merusak hitungannya.
  Future<void> panaskan() async {
    if (!_bangunkanDulu) return;
    await _pastikanBangun();
  }

  /// Pastikan server bangun SEBELUM kiriman yang tidak boleh diulang.
  ///
  /// ## Kenapa ini ada
  ///
  /// Kiriman `POST` tanpa `client_request_id` (approve, tolak, simpan
  /// pelanggan, kirim email) sengaja tidak diulang — lihat [_dengarUlang].
  /// Akibatnya kiriman pertama sesudah server Render gratis tertidur mati di
  /// batas 20 detik, padahal bangunnya butuh 30–60 detik: teknisi menekan
  /// tombol, dapat "Server nggak nyaut", dan isiannya kelihatan mental balik.
  ///
  /// Yang dipanaskan di sini `GET /health` — pembacaan, jadi AMAN diulang
  /// sampai servernya bangun. Kiriman aslinya baru berangkat sesudah itu,
  /// tetap sekali saja.
  ///
  /// Gagal memanaskan sengaja ditelan: kalau servernya memang tidak
  /// terjangkau, kiriman aslinya yang melaporkan dengan pesannya sendiri.
  Future<void> _pastikanBangun() async {
    final terakhir = _terakhirTersambung;
    if (terakhir != null &&
        DateTime.now().difference(terakhir) < _anggapMasihBangun) {
      return;
    }

    try {
      await _dengarUlang(
        () => _client.get(_uri('/health'), headers: _headers(null)),
        timeout: const Duration(seconds: 30),
        bolehUlang: true,
      );
    } catch (_) {
      // Lihat docblock.
    }
  }

  /// Bodi bersarang → kolom multipart bertanda kurung.
  ///
  /// `{"sel": [{"kotak": {"x": 1}}]}` jadi `sel[0][kotak][x] = "1"`. Bentuk itu
  /// yang dirakit balik Laravel jadi array yang sama persis, jadi aturan
  /// validasinya (`sel.*.kotak.x`) tetap kena.
  ///
  /// **`null` dibuang, bukan dikirim string `"null"`.** Multipart nggak punya
  /// nilai kosong yang beda dari teks; `"null"` bakal lolos `nullable|string`
  /// sebagai teks empat huruf, dan sel yang memang KOSONG di kertasnya berubah
  /// jadi sel berisi. `bool` jadi `"1"`/`"0"` — dua-duanya diterima aturan
  /// `boolean` Laravel, sementara `"true"`/`"false"` cuma diterima sebagian.
  @visibleForTesting
  static Map<String, String> ratakanUntukMultipart(Map<String, dynamic> body) {
    final hasil = <String, String>{};

    void isi(String kunci, dynamic nilai) {
      if (nilai == null) return;

      if (nilai is Map) {
        nilai.forEach((k, v) => isi('$kunci[$k]', v));
      } else if (nilai is List) {
        for (var i = 0; i < nilai.length; i++) {
          isi('$kunci[$i]', nilai[i]);
        }
      } else if (nilai is bool) {
        hasil[kunci] = nilai ? '1' : '0';
      } else {
        hasil[kunci] = '$nilai';
      }
    }

    body.forEach(isi);

    return hasil;
  }

  bool _fiturDimatikan(http.Response res) =>
      _decode(res)['kode'] == 'fitur_dimatikan';

  Map<String, dynamic> _decode(http.Response res) {
    if (res.body.isEmpty) return {};
    try {
      final decoded = jsonDecode(res.body);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      // Body-nya bukan JSON — biasanya halaman error HTML dari Laravel.
      // Jangan lempar mentah ke user.
      return {};
    }
  }

  /// Pesan dari backend dipakai kalau ada — dia yang paling tahu konteksnya
  /// (mis. beda pesan buat akun `pending` vs `nonaktif`). Kalau kosong, baru
  /// pakai pesan cadangan per status code.
  String _pesanError(int status, Map<String, dynamic> json) {
    // Dicek pakai `is String`, BUKAN `as String?`. Nggak semua yang balikin
    // `message` itu Laravel-nya sendiri: proxy, load balancer, atau paket lain
    // bisa naruh objek/array di situ. `as String?` bakal ngelempar TypeError
    // DI DALAM penanganan error — jadi status 500 yang harusnya kebaca "Server
    // lagi bermasalah" malah jadi crash mentah yang naik ke layar.
    final dariServer = json['message'];
    if (dariServer is String && dariServer.isNotEmpty) return dariServer;

    return switch (status) {
      401 => 'ID pegawai / email atau password salah.',
      403 => 'Kamu nggak punya akses ke sini.',
      404 => 'Data nggak ketemu.',
      // Rate limit Sanctum: login 10x/menit, reset sandi 5x/menit.
      429 => 'Kebanyakan percobaan. Tunggu sebentar terus coba lagi.',
      422 => 'Data yang dikirim nggak valid.',
      >= 500 => 'Server lagi bermasalah. Coba lagi sebentar.',
      _ => 'Ada yang salah. Coba lagi.',
    };
  }
}

/// Jawaban [ApiClient.getBersyarat].
class ResponsBersyarat {
  const ResponsBersyarat({
    required this.status,
    required this.json,
    required this.badan,
    this.etag,
  });

  /// 2xx, atau `304`.
  final int status;

  /// Badan terurai. Kosong (`{}`) untuk 304 — server tidak mengirim badan.
  final Map<String, dynamic> json;

  /// Badan mentah apa adanya (`''` untuk 304). Dipakai pembanding "isinya
  /// sama persis" untuk server lama yang belum mengirim ETag.
  final String badan;

  /// Header `ETag` apa adanya (termasuk tanda kutip / awalan `W/`) — dikirim
  /// balik tanpa diubah di `If-None-Match`. `null` = server tidak mengirimnya
  /// (server lama, atau header tidak diekspos CORS di build web).
  final String? etag;

  /// Server bilang salinan yang dipegang klien masih berlaku.
  bool get tidakBerubah => status == 304;
}
