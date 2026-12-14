import 'package:flutter_test/flutter_test.dart';

import 'package:sidik_calibration/services/ocr_angka/aturan_format_sel.dart';
import 'package:sidik_calibration/services/visual/normalisasi_angka.dart';

/// Normalisasi angka sadar konteks (Part 3B). Label = bentuk yang DITULIS
/// teknisi; semua label di berkas ini buatan agen, bukan label lab.
void main() {
  final satuDesimal = AturanFormatSel(desimal: 1, bolehNegatif: false);
  final duaDesimal = AturanFormatSel(desimal: 2, bolehNegatif: false);
  final minusSatu = AturanFormatSel(desimal: 1, bolehNegatif: true);

  String? n(String s, {AturanFormatSel? f, bool Function(double)? batas}) =>
      normalisasiAngka(s, format: f, bolehNilai: batas).teks;

  group('desimal dan tanda tidak pernah diubah', () {
    test('25,5 tetap 25,5 (bukan 255)', () {
      expect(n('25,5', f: satuDesimal), '25,5');
      expect(n('25,5'), '25,5');
      expect(normalisasiAngka('25,5').diubah, isFalse);
    });

    test('0,05 tetap 0,05 (bukan 0,5)', () {
      expect(n('0,05', f: duaDesimal), '0,05');
      expect(n('0,05'), '0,05');
      // Format 1 desimal TIDAK menolak dan TIDAK memotong (15 Des 2026).
      expect(n('0,05', f: satuDesimal), '0,05');
    });

    test('minus dipertahankan, termasuk minus tipografi', () {
      expect(n('-3,2', f: minusSatu), '-3,2');
      expect(n('−3,2', f: minusSatu), '-3,2');
      expect(normalisasiAngka('−3,2', format: minusSatu).diubah, isTrue);
      expect(n('-18.5'), '-18.5');
    });

    test('minus di tengah ditolak', () {
      expect(n('3-2'), isNull);
    });

    test('dua kelompok digit dipisah spasi = dua nilai, bukan 255', () {
      final r = normalisasiAngka('25 5');
      expect(r.teks, isNull);
      expect(r.alasan, 'dua_nilai');
    });

    test('spasi di sekitar pemisah dirapikan', () {
      expect(n('25 ,5'), '25,5');
      expect(n('25, 5'), '25,5');
    });

    test('dua nilai dalam satu sel (99.8/99.7) ditolak', () {
      expect(normalisasiAngka('99.8/99.7').alasan, 'dua_nilai');
    });

    test('dua pemisah ditolak', () {
      expect(n('1.234,5'), isNull);
    });
  });

  group('karakter mirip digit (bacaan rusak dari video 4 Des)', () {
    test('(00.0 → 100.0: kurung kiri = angka 1, karena 00.0 mustahil', () {
      expect(n('(00.0', f: satuDesimal), '100.0');
    });

    test('B,8 → 8,8 (ditandai diubah)', () {
      final r = normalisasiAngka('B,8', format: satuDesimal);
      expect(r.teks, '8,8');
      expect(r.diubah, isTrue);
    });

    test('O8,3 ditolak: 08,3 tidak ditebak jadi 98,3 atau 8,3', () {
      final r = normalisasiAngka('O8,3', format: satuDesimal);
      expect(r.teks, isNull);
      expect(r.alasan, 'nol_di_depan');
    });

    test('lo0, ditolak: desimal yang tidak tertulis tidak dikarang', () {
      expect(n('lo0,', f: satuDesimal), isNull);
    });

    test('(r32.2 ditolak: r bukan bentuk digit', () {
      expect(n('(r32.2', f: satuDesimal), isNull);
    });

    test('1OO.0 → 100.0, 2S.4 → 25.4', () {
      expect(n('1OO.0', f: satuDesimal), '100.0');
      expect(n('2S.4', f: satuDesimal), '25.4');
    });

    test('huruf tanpa digit sama sekali tidak dipetakan (Bath bukan 8ath)', () {
      expect(normalisasiAngka('Bath').alasan, 'bukan_angka');
      expect(n('lO'), isNull);
    });

    test('tidak ada pemetaan ke 7', () {
      expect(n('T.5'), isNull);
      expect(n('1.5'), '1.5');
    });
  });

  group('garis tabel di tepi: dua tafsiran, konteks memutuskan', () {
    test('|23.7 dengan batas sel 20..30 → 23.7 (bukan 123.7)', () {
      expect(
        n('|23.7', f: satuDesimal, batas: (v) => v >= 20 && v <= 30),
        '23.7',
      );
    });

    test('|23.7 tanpa batas = ambigu, ditolak', () {
      expect(normalisasiAngka('|23.7', format: satuDesimal).alasan, 'ambigu');
    });

    test('23.7) dengan format 1 desimal → 23.7', () {
      expect(n('23.7)', f: satuDesimal), '23.7');
    });

    test('derau murni di tepi dibuang', () {
      expect(n('"25,4"', f: satuDesimal), '25,4');
      expect(n('25,4°', f: satuDesimal), '25,4');
    });

    test('kurung saja atau strip saja = bukan angka', () {
      expect(n('('), isNull);
      expect(n('-'), isNull);
      expect(n('O) )'), isNull);
    });
  });

  group('format hanya bentuk; batas menolak', () {
    test('401 di sel 2 desimal tidak jadi 4,01 dan tidak ditolak', () {
      expect(n('401', f: duaDesimal), '401');
    });

    test('lebih banyak desimal / digit bulat dari templat: apa adanya', () {
      expect(n('4,123456', f: duaDesimal), '4,123456');
      expect(n('12345678,5', f: satuDesimal), '12345678,5');
      expect(n('123456789012', f: duaDesimal), '123456789012');
      expect(n('4', f: duaDesimal), '4');
    });

    test('di luar batas = tolak', () {
      expect(
        normalisasiAngka(
          '99.8',
          format: satuDesimal,
          bolehNilai: (v) => v < 50,
        ).alasan,
        'di_luar_batas',
      );
    });
  });

  group('properti', () {
    test('angka yang sudah bersih tidak pernah berubah (round-trip)', () {
      for (var i = -500; i <= 500; i += 7) {
        for (final d in [0, 1, 2]) {
          final v = (i / 10).toStringAsFixed(d);
          final f = AturanFormatSel(desimal: d, bolehNegatif: true);
          expect(n(v, f: f), v, reason: v);
          final koma = v.replaceAll('.', ',');
          expect(n(koma, f: f), koma, reason: koma);
        }
      }
    });

    test('jumlah digit desimal hasil = jumlah digit desimal tertulis', () {
      for (final s in ['0,05', '12,345', '7.1', '100.00', 'B,8', '2S.4']) {
        final r = normalisasiAngka(s);
        if (r.teks == null) continue;
        String ekor(String x) {
          final i = x.indexOf(RegExp('[.,]'));
          return i < 0 ? '' : x.substring(i + 1);
        }

        expect(ekor(r.teks!).length, ekor(s).length, reason: s);
      }
    });
  });

  group('temuan peninjau PR #270', () {
    test('#2 peta huruf hanya O/o→0, l/I/|→1, B→8, S→5', () {
      expect(n('5g'), isNull);
      expect(n('b5'), isNull);
      expect(n('g9'), isNull);
      expect(n('2Z.4'), isNull);
      expect(n('G,5'), isNull);
      expect(n('1Q.0'), isNull);
      // Yang lazim tetap dipetakan.
      expect(n('1OO.0', f: satuDesimal), '100.0');
      expect(n('2o.4', f: satuDesimal), '20.4');
      expect(n('B,8', f: satuDesimal), '8,8');
      expect(n('2S.4', f: satuDesimal), '25.4');
      expect(n('1l.5', f: satuDesimal), '11.5');
    });

    test('#3 em/en dash di kiri tidak menjadi minus', () {
      // Sel boleh negatif: dash bisa minus atau garis tabel = ambigu.
      expect(normalisasiAngka('—25,5', format: minusSatu).teks, isNull);
      expect(normalisasiAngka('–25,5', format: minusSatu).teks, isNull);
      expect(normalisasiAngka('—25,5').teks, isNull);
      // Sel tidak boleh negatif: dash hanya bisa garis, dibuang (ragu).
      final r = normalisasiAngka('—25,5', format: satuDesimal);
      expect(r.teks, '25,5');
      expect(r.diubah, isTrue);
    });

    test('#3 minus jelas tetap minus; minus terpisah spasi = ambigu', () {
      expect(n('-25,5', f: minusSatu), '-25,5');
      expect(n('−25,5', f: minusSatu), '-25,5');
      expect(normalisasiAngka('- 25,5', format: minusSatu).teks, isNull);
    });

    test('#5 satuan di belakang angka dibuang (ragu)', () {
      for (final s in ['25,5°C', '25,5 °C', '25,5 C', '25,5%', '25,5 %']) {
        final r = normalisasiAngka(s, format: satuDesimal);
        expect(r.teks, '25,5', reason: s);
        expect(r.diubah, isTrue, reason: s);
      }
      // Huruf lain tetap ditolak.
      expect(n('25,5 x', f: satuDesimal), isNull);
    });
  });
}
