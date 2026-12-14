import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/services/gabung_tabel.dart';

/// Keputusan pemilik 15 Des 2026: angka apa pun diterima apa adanya. Pad ke
/// resolusi boleh, memotong atau membulatkan digit tidak.
void main() {
  test('desimal lebih banyak dari resolusi titik: tidak dipotong', () {
    expect(GabungTabel.nilaiBaru('', 4.123456, desimal: 2), '4,123456');
    expect(GabungTabel.nilaiBaru('', 0.12345678, desimal: 1), '0,12345678');
    expect(GabungTabel.nilaiBaru('', 4.123456), '4,123456');
  });

  test('digit bulat lebih banyak dari resolusi: tidak dipotong', () {
    expect(GabungTabel.nilaiBaru('', 123456789.5, desimal: 2), '123456789,50');
    expect(GabungTabel.nilaiBaru('', 12345.0, desimal: 0), '12345');
  });

  test('pad hanya menambah nol: 4,6 jadi 4,60', () {
    expect(GabungTabel.nilaiBaru('', 4.6, desimal: 2), '4,60');
  });

  test('sel yang sudah berisi tidak ditimpa', () {
    expect(GabungTabel.nilaiBaru('4,5', 4.123456, desimal: 2), isNull);
  });
}
