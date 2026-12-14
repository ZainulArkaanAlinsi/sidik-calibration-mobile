import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/worksheet_template.dart'
    show AturanSelAsli;
import 'package:sidik_calibration/services/ocr_angka/aturan_format_sel.dart';
import 'package:sidik_calibration/services/visual/normalisasi_angka.dart';

// Formulir 0541 (anak timbangan): resolusi neraca 0,00001 g -> 5 desimal.
// Gerbang bacaan Gemini/ML Kit dulu memakai batas mesin TFLite (8 karakter,
// 4 desimal) sehingga bacaan sah seperti `49.99992` selalu jadi kosong.
void main() {
  const lima = AturanSelAsli(desimal: 5);

  group('bentuk luas (Gemini / ML Kit)', () {
    test('5 desimal lolos dan digitnya tidak berubah', () {
      final f = AturanFormatSel.dariLuas(lima);
      final h = normalisasiAngka('49.99992', format: f);

      expect(h.teks, '49.99992');
      expect(h.diubah, isFalse);
      expect(normalisasiAngka('49,99992', format: f).teks, '49,99992');
    });

    test('lebih dari 8 karakter lolos bila desimalnya persis', () {
      final f = AturanFormatSel.dariLuas(const AturanSelAsli(desimal: 4))!;

      expect(f.lolos('1234.5678'), isTrue);
      expect(normalisasiAngka('1234.5678', format: f).teks, '1234.5678');
    });

    test('jumlah desimal TIDAK dicek: ditulis apa adanya (15 Des 2026)', () {
      final f = AturanFormatSel.dariLuas(lima);

      expect(normalisasiAngka('49.9999', format: f).teks, '49.9999');
      expect(normalisasiAngka('49.999921', format: f).teks, '49.999921');
    });

    test('sel tanpa desimal dari templat tetap memakai gerbang umum', () {
      expect(normalisasiAngka('4,01234').teks, '4,01234');
      expect(normalisasiAngka('123456789').teks, '123456789');
      expect(normalisasiAngka('49.99.992').teks, isNull);
    });
  });

  group('mesin angka TFLite tidak berubah', () {
    test(
      'mesin angka tetap tak dipakai untuk 5 desimal; bentuk tak dibatasi',
      () {
        expect(AturanFormatSel.dari(lima), isNull);
        final f = AturanFormatSel.dari(const AturanSelAsli(desimal: 4))!;

        expect(f.lolos('1234.5678'), isTrue);
        expect(AturanFormatSel.bentukUmumLolos('49.99992'), isTrue);
      },
    );
  });
}
