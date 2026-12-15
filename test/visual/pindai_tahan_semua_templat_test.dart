import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/equipment_lookup.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/pindai/tambahan_foto_isian.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_aliran.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_anak_timbangan.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_analitik.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_enclosure.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_gaya.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_massa.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_piston.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_suhu.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_tekanan.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_waktu.dart';
import 'package:sidik_calibration/services/templat_ai_dari_cetak.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';
import 'package:sidik_calibration/services/visual/perluas_baris_foto.dart';

/// Ketahanan foto APA PUN di lembar APA PUN (keluhan pemilik 15 Des 2026:
/// "foto random error, ganti worksheet malah error"). Matriks silang: tiap
/// templat terbuka diberi respons dari templat lain, dokumen kosong, JSON
/// rusak, dan bidang asing. Syarat: nol exception, dan field yang sudah terisi
/// tidak pernah tertimpa.
List<File> _berkas() =>
    Directory('test/assets/templat-semua')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

Map<String, Object?> _selSem(SelTemplateAsli s, String v) {
  final titik = s.titikUkur;
  return {
    'kolom': s.fieldId,
    if (titik != null && titik != 0) ...{
      'titik_ukur': titik,
      'titik_teks': '$titik',
    } else
      'baris_ke': s.barisKe,
    'pengulangan': s.repeatNo,
    'raw_text': v,
    'nilai': double.tryParse(v.replaceAll(',', '.')),
    'status': 'terbaca',
    'confidence': 0.99,
    'ragu': false,
    'alasan': <String>[],
    'peringatan': <String>[],
  };
}

/// Respons semantik penuh milik templat [t] (seperti server memetakan foto
/// lembar jenis [t]) + tabel mentah + identitas/centang.
Map<String, Object?> _responsDari(WorksheetTemplate t, {String? kode}) {
  final perTabel = <String, List<Map<String, Object?>>>{};
  var i = 0;
  for (final s in t.selAsli) {
    (perTabel[s.tabelId] ??= []).add(_selSem(s, '${10 + i}.${i % 7}0'));
    i++;
  }

  return {
    'nama_alat': 'Alat ${t.templateId}',
    'judul': t.judul,
    'kode_profil_terdeteksi': ?kode,
    'identitas': [
      {'label': 'Merk', 'nilai': 'X'},
      {'label': 'Suhu', 'nilai': '25,50'},
    ],
    'centang': [
      {'label': 'Standar A', 'dicentang': true},
    ],
    'tabel': [
      {
        'judul': 'Pembacaan',
        'kolom': ['Setting', 'R1', 'R2'],
        'baris': [
          for (var r = 0; r < 4; r++)
            [
              {'teks': '${r + 1}', 'kosong': false, 'dicoret': false},
              {'teks': '1$r,50', 'kosong': false, 'dicoret': false},
              {'teks': '1$r,60', 'kosong': false, 'dicoret': false},
            ],
        ],
      },
    ],
    'semantik': {
      'versi': 1,
      'profil': t.templateId,
      'bidang': <String, Object?>{},
      'tabel': [
        for (final tb in t.tabel)
          if (perTabel[tb.tabelId] != null)
            {
              'key': tb.tabelId,
              'judul': tb.judul,
              'kolom_terpetakan': <String>[],
              'peringatan': <String>[],
              'sel': perTabel[tb.tabelId],
            },
      ],
      'tak_terpetakan': <Object?>[],
      'peringatan': <String>[],
    },
  };
}

Map<String, dynamic> _json(Object? data) =>
    jsonDecode(jsonEncode({'data': data})) as Map<String, dynamic>;

final _sampah = <String, Map<String, dynamic>>{
  'kosong': {},
  'data kosong': _json(<String, Object?>{}),
  'data null': {'data': null},
  'data string': {'data': 'bukan dokumen'},
  'tipe salah': _json({
    'nama_alat': 12,
    'identitas': 'x',
    'centang': {'a': 1},
    'tabel': [
      1,
      'x',
      null,
      {'kolom': 5, 'baris': 'z'},
    ],
    'semantik': [1, 2],
    'kode_profil_terdeteksi': 7,
  }),
  'tabel rusak': _json({
    'tabel': [
      {
        'judul': null,
        'kolom': [null, 1, 'a'],
        'baris': [
          [
            null,
            1,
            {'teks': 5},
            {'teks': 'abc', 'ragu': 'ya'},
          ],
          'x',
          [],
        ],
      },
    ],
  }),
  'semantik rusak': _json({
    'semantik': {
      'versi': 1,
      'profil': 'tidak_ada',
      'tabel': [
        {
          'key': 'asing',
          'sel': [
            {'kolom': 'zzz', 'baris_ke': -3, 'pengulangan': 0, 'raw_text': ''},
            {'kolom': null, 'titik_ukur': 'x', 'raw_text': 5},
            {
              'kolom': 'pembacaan',
              'baris_ke': 99999,
              'pengulangan': 99,
              'raw_text': '1',
            },
          ],
        },
        'x',
        null,
      ],
      'bidang': {'zzz': 1, 'suhu': []},
    },
  }),
  'bidang asing': _json({
    'nama_alat': 'Foto kucing',
    'identitas': [
      {'label': '', 'nilai': ''},
      {'label': 'Kucing', 'nilai': 'oyen'},
    ],
    'centang': [
      {'label': '', 'dicentang': null},
    ],
    'tabel': <Object?>[],
  }),
};

List<(String, Map<String, dynamic> Function())> _bentuk() => [
  ('oven', () => contohBentukLembarKerjaOven()),
  ('bath', () => contohBentukLembarKerjaBath()),
  ('thermocouple', () => contohBentukLembarKerjaThermocouple()),
  ('thermohygro', () => contohBentukLembarKerjaThermohygro()),
  ('tids', () => contohBentukLembarKerjaTids()),
  ('timbangan', () => contohBentukLembarKerjaTimbangan()),
  ('anak_timbangan', () => contohBentukLembarKerjaAnakTimbangan()),
  ('pressure', () => contohBentukLembarKerjaPressureGauge()),
  ('conductivity', () => contohBentukLembarKerjaConductivity()),
  ('timer', () => contohBentukLembarKerjaTimer()),
  ('flowrate', () => contohBentukLembarKerjaFlowmeterFlowrate()),
  ('piston', () => contohBentukLembarKerjaPistonPipette()),
  ('utm', () => contohBentukLembarKerjaUtm()),
];

LembarKerjaState _state(Map<String, dynamic> Function() f) =>
    LembarKerjaState(
        bentuk: LembarKerja.fromJson(f()),
        clientRequestId: 'uji-tahan',
      )
      ..alat = const EquipmentLookup(
        id: 1,
        namaAlat: 'Alat Uji',
        serialNumber: 'UJI-1',
        kategori: 'uji',
        status: 'aktif',
        satuan: 'g',
      );

/// Jalankan seluruh jalur penerapan pindai (sama dengan alur layar).
void _terapkan(
  LembarKerjaState s,
  WorksheetTemplate pakaiTemplat,
  Map<String, dynamic> json,
) {
  final awan = BacaanLembarAwan.fromJson(json);
  var t = pakaiTemplat;
  final luas = perluasGridDariFoto(t, awan, idTabelGrid: 'grid');
  if (luas != null && s.grid != null) {
    s.grid!.bentuk.perluasSensor(luas.jumlahTermokopel);
    t = luas.template;
  }
  final h = bacaanAwanKeHasilAsli(awan, t);
  s.terapkanBidangAwan(awan);
  s.terapkanCentangAwan(awan.centang);
  s.terapkanCentangPilihanAwan(awan.centang);
  if (h == null) return;
  s.terapkanHasilFotoAsli([
    for (final x in h.sel)
      if ((x.bacaan.teks ?? '').isNotEmpty)
        (
          tabelId: x.sel.tabelId,
          tahap: x.sel.tahap,
          barisKe: x.sel.barisKe,
          repeatNo: x.sel.repeatNo,
          fieldId: x.sel.fieldId,
          teks: x.bacaan.teks!,
          keyakinan: x.bacaan.keyakinan,
        ),
  ]);
  s.terapkanIsianFotoAsli({
    for (final i in h.isian)
      if ((i.bacaan.teks ?? '').isNotEmpty) i.isian.kode: i.bacaan.teks!,
  });
}

Map<String, String> _potret(LembarKerjaState s) => {
  for (final e in s.teks.entries) 'teks|${e.key}': e.value.text,
  for (final e in s.matriks.entries) 'matriks|${e.key}': e.value.text,
  for (final (i, m) in s.toSubmission(draft: true).measurements.indexed)
    'm|$i': jsonEncode(m.toJson()),
};

void main() {
  final templat = <String, WorksheetTemplate>{};
  for (final f in _berkas()) {
    final nama = f.uri.pathSegments.last.replaceAll('.json', '');
    final cetak = WorksheetTemplate.fromJson(
      jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
    );
    templat[nama] = templatAiDariCetak(cetak) ?? cetak;
  }
  final nama = templat.keys.toList();
  final acak = Random(20261215);

  test(
    'pemeta murni: tiap templat terbuka x respons templat lain + sampah',
    () {
      for (final buka in nama) {
        final lain = [
          for (var i = 0; i < 3; i++) nama[acak.nextInt(nama.length)],
          nama[(nama.indexOf(buka) + 1) % nama.length],
          buka,
        ];
        for (final dari in lain) {
          final j = _json(_responsDari(templat[dari]!, kode: dari));
          expect(
            () {
              final awan = BacaanLembarAwan.fromJson(j);
              perluasGridDariFoto(templat[buka]!, awan);
              bacaanAwanKeHasilAsli(awan, templat[buka]!);
            },
            returnsNormally,
            reason: 'buka=$buka respons=$dari',
          );
        }
        for (final e in _sampah.entries) {
          expect(
            () {
              final awan = BacaanLembarAwan.fromJson(e.value);
              perluasGridDariFoto(templat[buka]!, awan);
              bacaanAwanKeHasilAsli(awan, templat[buka]!);
            },
            returnsNormally,
            reason: 'buka=$buka sampah=${e.key}',
          );
        }
      }
    },
  );

  group('state lembar x respons', () {
    for (final b in _bentuk()) {
      test('${b.$1}: respons templat lain + sampah tanpa exception', () {
        for (final dari in nama) {
          final s = _state(b.$2);
          expect(
            () => _terapkan(
              s,
              templat[dari]!,
              _json(_responsDari(templat[dari]!, kode: dari)),
            ),
            returnsNormally,
            reason: 'state=${b.$1} respons=$dari',
          );
        }
        for (final e in _sampah.entries) {
          final s = _state(b.$2);
          for (final buka in nama.take(6)) {
            expect(
              () => _terapkan(s, templat[buka]!, e.value),
              returnsNormally,
              reason: 'state=${b.$1} sampah=${e.key} templat=$buka',
            );
          }
        }
      });

      test('${b.$1}: isian yang ada tidak tertimpa/dikosongkan', () {
        final s = _state(b.$2);
        // Isi dulu lewat respons 1 templat, potret, lalu suapi sampah.
        _terapkan(
          s,
          templat[nama.first]!,
          _json(_responsDari(templat[nama.first]!)),
        );
        final sebelum = _potret(s);
        for (final e in _sampah.entries) {
          _terapkan(s, templat[nama.first]!, e.value);
        }
        final sesudah = _potret(s);
        sebelum.forEach((k, v) {
          if (k.startsWith('m|')) return;
          if (v.trim().isNotEmpty) expect(sesudah[k], v, reason: k);
        });
      });
    }
  });
}
