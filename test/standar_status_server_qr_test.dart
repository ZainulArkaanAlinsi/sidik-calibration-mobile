import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/calibration_detail.dart';
import 'package:sidik_calibration/models/standard.dart';

Map<String, dynamic> _standar({Map<String, dynamic> tambahan = const {}}) => {
  'id': 1,
  'nama': 'Gauge Block',
  'masih_berlaku': true,
  'faktor_cakupan': 2,
  ...tambahan,
};

void main() {
  group('Standard: status kedaluwarsa dari server', () {
    test('membaca status_kalibrasi dan hari_menuju_kadaluarsa', () {
      final s = Standard.fromJson(
        _standar(
          tambahan: {
            'status_kalibrasi': 'warning',
            'hari_menuju_kadaluarsa': 45,
          },
        ),
      );
      expect(s.statusKalibrasi, 'warning');
      expect(s.hariMenujuKadaluarsa, 45);
    });

    test('server lama tanpa field itu tetap terbaca (null)', () {
      final s = Standard.fromJson(_standar());
      expect(s.statusKalibrasi, isNull);
      expect(s.hariMenujuKadaluarsa, isNull);
    });

    test('hari negatif (sudah lewat) tidak dibuang', () {
      final s = Standard.fromJson(
        _standar(
          tambahan: {
            'status_kalibrasi': 'expired',
            'hari_menuju_kadaluarsa': -3,
          },
        ),
      );
      expect(s.hariMenujuKadaluarsa, -3);
    });
  });

  group('CertificateRef: URL QR', () {
    test('qr_payload dari server dipakai sebagai qrUrl', () {
      final c = CertificateRef.fromJson({
        'id': 7,
        'nomor': 'CAL/1',
        'qr_token': 'tok',
        'qr_payload': 'https://verifikasi.example/tok',
      });
      expect(c.qrUrl, 'https://verifikasi.example/tok');
    });

    test('qr_url nama lama tetap diterima', () {
      final c = CertificateRef.fromJson({
        'id': 7,
        'nomor': 'CAL/1',
        'qr_url': 'https://lama.example/tok',
      });
      expect(c.qrUrl, 'https://lama.example/tok');
    });

    test('tanpa keduanya qrUrl null', () {
      final c = CertificateRef.fromJson({'id': 7, 'nomor': 'CAL/1'});
      expect(c.qrUrl, isNull);
    });
  });
}
