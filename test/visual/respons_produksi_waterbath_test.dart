import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

void main() {
  test('respons produksi water bath 11 Des mendarat di sel templat', () {
    final b = BacaanLembarAwan.fromJson(
      jsonDecode(
            File(
              'test/assets/respons-pindai-waterbath-11des.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>,
    );
    final t = WorksheetTemplate.fromJson(
      jsonDecode(
            File('test/assets/template-asli-oven-0504.json').readAsStringSync(),
          )
          as Map<String, dynamic>,
    );
    final h = bacaanAwanKeHasilAsli(b, t)!;
    String? teks(String kunci) =>
        h.sel.firstWhere((x) => x.sel.kunci == kunci).bacaan.teks;

    // Kertas mencetak 15 baris TC, templat alat hanya 9 + Indikator + Suhu
    // Ruang: sebelum perbaikan SEMUA 55 sel kosong (bentuk tidak pas).
    expect(h.sel.where((x) => x.bacaan.teks != null), hasLength(55));
    expect(teks('grid|1|1|pembacaan'), '50.1');
    expect(teks('grid|9|2|pembacaan'), '52.0');
    expect(teks('grid|10|5|pembacaan'), '50.0'); // Indikator
    expect(teks('grid|11|5|pembacaan'), '24.0'); // Suhu ruang
    final isian = {for (final i in h.isian) i.isian.kode: i.bacaan.teks};
    expect(isian['suhu_akhir'], '24.1');
    expect(isian['kelembaban_akhir'], '60');
  });
}
