import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/services/identifikasi_lembar.dart';
import 'package:sidik_calibration/services/identitas_kertas.dart';
import 'package:sidik_calibration/services/keputusan_pindai_lembar.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/visual/kenali_alat_dari_nama.dart';

/// Identifikasi alat dari NAMA di kepala kertas, bukan kode formulir bersama.
/// Teks cetak 0504 diambil dari `test/assets/jenis-lembar-fixture.json`
/// (teks formulir master); nama tulisan tangan "BATH" = label agen.
void main() {
  final fixture =
      jsonDecode(
            File('test/assets/jenis-lembar-fixture.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final dikenal = [
    for (final d in fixture['dikenal'] as List)
      (
        templateId: d['template_id'] as String,
        kodeDokumen: d['kode_dokumen'] as String,
        judul: d['judul'] as String,
      ),
  ];
  final teks0504 =
      (fixture['lembar'] as List).cast<Map<String, dynamic>>().firstWhere(
            (l) => l['kode'] == 'SIDIK-FM-CAL-0504',
          )['teks']
          as String;

  final calon0504 = [
    for (final d in dikenal)
      if (d.kodeDokumen.startsWith('SIDIK-FM-CAL-0504')) d,
  ];

  group('pilihDariNamaAlat', () {
    test(
      'fixture: 0504 memang dipakai lima jenis (akar dialog "Pilih salah satu")',
      () {
        expect(calon0504.map((d) => d.templateId).toSet(), {
          'bath',
          'furnace',
          'inkubator',
          'oven',
          'refrigerator',
        });
      },
    );

    for (final (tulis, harap) in [
      ('BATH', 'bath'),
      ('Bath', 'bath'),
      ('Water Bath', 'bath'),
      ('WATERBATH', 'bath'),
      ('Incubator', 'inkubator'),
      ('Inkubator', 'inkubator'),
      ('Furnace', 'furnace'),
      ('Furnase', 'furnace'), // satu huruf salah baca
      ('OVEN', 'oven'),
      ('Refrigerator', 'refrigerator'),
    ]) {
      test('"$tulis" → $harap', () {
        expect(pilihDariNamaAlat(tulis, calon0504)?.templateId, harap);
      });
    }

    for (final tulis in [
      null,
      '',
      'Oven/Furnace/Chiller/Water Bath', // judul cetak bersama: banyak cocok
      'Chiller', // tidak ada jenis bernama itu: tetap ditanyakan
      'BAT', // terlalu pendek untuk ditebak dari 4 huruf
      'Alat',
      'Fumace', // rn -> m = dua huruf: di luar toleransi, tidak ditebak
    ]) {
      test('"$tulis" → tidak memilih', () {
        expect(pilihDariNamaAlat(tulis, calon0504), isNull);
      });
    }
  });

  group('putuskanPindaiLembar dengan nama alat', () {
    final hasil = identifikasiLembar(teks0504, dikenal: dikenal);

    test('tanpa nama: kode bersama → PilihSatu (perilaku lama)', () {
      final k = putuskanPindaiLembar(hasil, boleh: (_) => true);
      expect(k, isA<PilihSatu>());
    });

    test('nama BATH di kepala kertas → Bath dibuka tanpa dialog', () {
      final k = putuskanPindaiLembar(
        hasil,
        boleh: (_) => true,
        namaAlat: 'BATH',
      );
      expect(k, isA<BukaOtomatis>());
      expect((k as BukaOtomatis).formulir.templateId, 'bath');
    });

    test('nama cocok jenis yang belum boleh dipindai → tetap bertanya', () {
      final k = putuskanPindaiLembar(
        hasil,
        boleh: (id) => id != 'bath',
        namaAlat: 'BATH',
      );
      expect(k, isA<PilihSatu>());
    });

    test(
      'nama dari jenis lain (kode 0504, nama pH Meter) tidak membuka pH',
      () {
        final k = putuskanPindaiLembar(
          hasil,
          boleh: (_) => true,
          namaAlat: 'pH Meter',
        );
        expect(k, isA<PilihSatu>());
      },
    );
  });

  group('identitas: tulisan tangan terangkat dari garis label', () {
    // Baris cetak tinggi 20 px; tulisan tangan 34 px dengan pusat 16 px di
    // atas pusat label (di luar toleransi baris lama 0,6 x 20 = 12 px).
    TeksTerbaca t(String s, double x, double y, double w, double h) =>
        (teks: s, kotak: Rect.fromLTWH(x, y, w, h), keyakinan: null);

    final cetak = <TeksTerbaca>[
      t('Nama', 40, 100, 50, 20),
      t('Alat', 95, 100, 40, 20),
      t(':', 140, 100, 6, 20),
      t('Rentang', 520, 100, 70, 20),
      t('Ukur', 595, 100, 40, 20),
      t(':', 640, 100, 6, 20),
      t('Merk', 40, 140, 45, 20),
      t(':', 140, 140, 6, 20),
      t('Nama', 40, 300, 50, 20),
      t('Customer', 95, 300, 80, 20),
      t(':', 180, 300, 6, 20),
    ];

    test('nilai terangkat tetap terbaca sebagai Nama Alat', () {
      final id = bacaIdentitasKertas([
        ...cetak,
        t('BATH', 170, 77, 90, 34), // pusat y 94 vs label 110
        t('Memmert', 170, 125, 110, 34), // Merk, terangkat juga
        t('PT', 200, 280, 30, 30),
        t('Contoh', 235, 280, 80, 30),
      ]);
      expect(id.namaAlat, 'BATH');
      expect(id.merk, 'Memmert');
      expect(id.pemilik, 'PT Contoh');
    });

    test('nilai label lain di baris tetangga tidak dicuri', () {
      final id = bacaIdentitasKertas([
        ...cetak,
        // Nama Alat kosong; hanya Merk yang terisi sebaris labelnya.
        t('Memmert', 170, 140, 110, 20),
      ]);
      expect(id.namaAlat, isNull);
      expect(id.merk, 'Memmert');
    });
  });
}
