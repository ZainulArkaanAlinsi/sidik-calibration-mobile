import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/providers/kesiapan_pindai_lembar_provider.dart';
import 'package:sidik_calibration/services/templat_ai_dari_cetak.dart';

Map<String, dynamic> _entri(
  String id, {
  bool? bolehAi,
  bool ada = false,
  String judul = 'Alat',
}) => {
  'template_id': id,
  'versi': 1,
  'kode_dokumen': 'SIDIK-FM-CAL-0000',
  'judul': judul,
  'jumlah_sel': 4,
  'siap_pindai': false,
  'alasan_belum_siap': null,
  'asli': {
    'ada': ada,
    'kode_dokumen': null,
    'revisi': null,
    'siap_pindai': false,
    'mode_uji': false,
    'perlu_konfirmasi_lab': false,
    'mode': ada ? 'peta' : 'ai',
  },
  'boleh_ai': ?bolehAi,
};

KesiapanPindaiLembar _kesiapan(List<Map<String, dynamic>> e) =>
    KesiapanPindaiLembar.dari([
      for (final x in e) WorksheetTemplate.fromJson(x),
    ]);

void main() {
  group('pindai tanpa templat (boleh_ai)', () {
    test('jenis tanpa peta yang boleh_ai dapat dipindai lewat AI', () {
      final k = _kesiapan([_entri('height_gauge', bolehAi: true)]);

      expect(k.adaYangBoleh, isTrue);
      expect(k.bolehDipindai('height_gauge'), isTrue);
      expect(k.daftar.single.asli.mode, 'ai');
      expect(k.daftar.single.asli.boleh, isFalse); // semantik lama utuh
    });

    test('server lama tanpa boleh_ai: perilaku lama (tidak boleh)', () {
      final k = _kesiapan([_entri('height_gauge')]);

      expect(k.adaYangBoleh, isFalse);
      expect(k.bolehDipindai('height_gauge'), isFalse);
    });

    test('Temperatur Indikator tetap dikeluarkan walau boleh_ai', () {
      final k = _kesiapan([
        _entri(
          'tits',
          bolehAi: true,
          judul: 'Temperature Indicator tanpa Sensor',
        ),
        _entri(
          'tids',
          bolehAi: true,
          judul: 'Temperatur Indikator dengan Sensor',
        ),
      ]);

      expect(k.daftar, isEmpty);
      expect(k.adaYangBoleh, isFalse);
      expect(k.bolehDipindai('tits'), isFalse);
      expect(k.bolehDipindai('tids'), isFalse);
    });

    test('id asing tetap false', () {
      expect(
        _kesiapan([_entri('a', bolehAi: true)]).bolehDipindai('zzz'),
        isFalse,
      );
    });
  });

  group('templatAiDariCetak', () {
    test('kunci sel mengikuti format server dan lolos gerbang pindai', () {
      final cetak = WorksheetTemplate.fromJson({
        'template_id': 'height_gauge',
        'versi': 1,
        'kode_dokumen': 'X',
        'judul': 'Height Gauge',
        'tabel': [
          {
            'tabel_id': 'sesudah_adjustment',
            'tahap': 'sesudah_adjustment',
            'judul': 'T',
            'baris': [
              {'baris_ke': 1, 'titik_ukur': 10, 'label': '10'},
              {'baris_ke': 2, 'titik_ukur': 20, 'label': '20'},
            ],
            'kolom': [
              {'field_id': 'pembacaan', 'label': 'P'},
            ],
            'pengulangan': [1, 2],
          },
        ],
        'sel': <String, dynamic>{},
        'siap_pindai': false,
      });

      final ai = templatAiDariCetak(cetak)!;

      expect(ai.bolehDipindaiAsli, isTrue);
      expect(ai.selAsli.map((s) => s.kunci).toList(), [
        'sesudah_adjustment|1|1|pembacaan',
        'sesudah_adjustment|1|2|pembacaan',
        'sesudah_adjustment|2|1|pembacaan',
        'sesudah_adjustment|2|2|pembacaan',
      ]);
      expect(ai.selAsli.every((s) => s.kotak != null), isTrue);
    });

    test('tanpa tabel = null', () {
      final kosong = WorksheetTemplate.fromJson({
        'template_id': 'x',
        'tabel': <dynamic>[],
        'sel': <String, dynamic>{},
      });

      expect(templatAiDariCetak(kosong), isNull);
    });
  });
}
