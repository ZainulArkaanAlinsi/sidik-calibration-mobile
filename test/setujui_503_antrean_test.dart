// Approve yang dijawab 503 + `data` = sesi SUDAH disetujui, hanya antrean
// sertifikat gagal dimulai (API CalibrationController::approve). Tidak boleh
// dianggap galat: Setujui tidak boleh menyala lagi.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sidik_calibration/services/api_client.dart';
import 'package:sidik_calibration/services/auth_service.dart';
import 'package:sidik_calibration/services/perhitungan_service.dart';

ApiPerhitunganService _service(int status, Map<String, dynamic> body) {
  final klien = MockClient(
    (_) async => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    ),
  );
  return ApiPerhitunganService(ApiClient(client: klien, baseUrl: 'http://x'));
}

void main() {
  test('503 dengan data sesi = disetujui + peringatan sertifikat', () async {
    final hasil = await _service(503, {
      'message': 'Sesi sudah disetujui, tapi penerbitan sertifikatnya gagal.',
      'data': {'id': 7, 'status': 'disetujui'},
      'validasi': {'valid': true},
    }).setujui('t', 7);

    expect(hasil.disetujui, isTrue);
    expect(hasil.butuhKonfirmasi, isFalse);
    expect(hasil.peringatanSertifikat, contains('sudah disetujui'));
  });

  test('503 dengan data sesi yang belum disetujui tetap galat', () async {
    expect(
      _service(503, {
        'message': 'x',
        'data': {'id': 7, 'status': 'menunggu'},
      }).setujui('t', 7),
      throwsA(isA<ApiException>()),
    );
  });

  test('503 tanpa data (server tidur) tetap galat', () async {
    expect(
      _service(503, {'message': 'Service Unavailable'}).setujui('t', 7),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 503)),
    );
  });

  test('200 biasa tanpa peringatan', () async {
    final hasil = await _service(200, {
      'data': {'id': 7},
      'validasi': {'valid': true},
    }).setujui('t', 7);
    expect(hasil.disetujui, isTrue);
    expect(hasil.peringatanSertifikat, isNull);
  });
}
