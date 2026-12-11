import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

// Kotak "Environment Condition" kertas asli: baris First / End. Server (prompt
// 6d) mengirim empat pasangan berlabel tetap; label lama "First"/"End" polos
// dan nilai satuan ("°C") tidak boleh mendarat di kotak mana pun.
BacaanLembarAwan _jawab(List<List<String>> identitas) =>
    BacaanLembarAwan.fromJson(
      jsonDecode(
            jsonEncode({
              'data': {
                'nama_alat': 'Micropipette',
                'judul': null,
                'identitas': [
                  for (final p in identitas)
                    {
                      'label': p[0],
                      'nilai': p[1].isEmpty ? null : p[1],
                      'ragu': false,
                    },
                ],
                'tabel': <Object>[],
              },
            }),
          )
          as Map<String, dynamic>,
    );

Map<String, String?> _isian(List<List<String>> identitas) {
  final t = WorksheetTemplate.fromJson(
    jsonDecode(
          File(
            'test/assets/template-asli-piston_pipette-0528.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  );
  final h = bacaanAwanKeHasilAsli(_jawab(identitas), t)!;

  return {for (final i in h.isian) i.isian.kode: i.bacaan.teks};
}

void main() {
  test('Temperature/Humidity First/End mendarat di awal/akhir yang benar', () {
    final i = _isian([
      ['Temperature First', '20.4'],
      ['Temperature End', '20.5'],
      ['Humidity First', '56'],
      ['Humidity End', '55'],
    ]);
    expect(i['suhu_awal'], '20.4');
    expect(i['suhu_akhir'], '20.5');
    expect(i['kelembaban_awal'], '56');
    expect(i['kelembaban_akhir'], '55');
  });

  test(
    'satuan sebagai nilai dan label polos First/End tidak mengisi apa pun',
    () {
      final i = _isian([
        ['Temperature First', '°C'],
        ['Humidity End', '%RH'],
        ['First', '24.8'],
        ['End', '52'],
        ['Temperature End', '20.5'],
      ]);
      expect(i['suhu_awal'], isNull);
      expect(i['kelembaban_akhir'], isNull);
      expect(i['suhu_akhir'], '20.5');
    },
  );
}
