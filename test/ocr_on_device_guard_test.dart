import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Penjaga: jalur pembacaan formulir (identitas peralatan, deteksi coretan,
/// status sel, deteksi grid) berjalan di perangkat. Tes ini memeriksa SUMBER:
/// tidak ada klien jaringan, panggilan `/api/ocr/halaman`, atau alamat Google
/// di berkas-berkas itu. Awan hanya lewat backend dan sakelar pengembang yang
/// mati bawaan; tidak ada di jalur ini.
///
/// Ini bukti struktur (tidak ada jalan ke jaringan di berkas ini), bukan bukti
/// akurasi. Akurasi baca identitas di foto asli belum terukur.
void main() {
  const berkas = [
    'lib/services/identitas_kertas.dart',
    'lib/services/pembaca_halaman.dart',
    'lib/services/modul_pembaca_teks.dart',
    'lib/services/kenali_jenis_lembar.dart',
    'lib/services/jalankan_pindai_asli.dart',
    'lib/services/status_sel_asli.dart',
    'lib/services/ocr_angka/deteksi_coretan.dart',
    'lib/services/ocr_angka/deteksi_grid_tanpa_templat.dart',
    'lib/services/ocr_angka/geometri_dari_grid.dart',
    'lib/services/ocr_angka/status_sel_baca.dart',
  ];

  final terlarang = <String, RegExp>{
    'klien http/dio': RegExp(r'''import\s+['"]package:(http|dio)/'''),
    'api client app': RegExp(r'''import\s+['"][^'"]*(api_client|klien_http)'''),
    'HttpClient': RegExp(r'\bHttpClient\b'),
    'jalur awan backend': RegExp(r'ocr/halaman'),
    'alamat Google': RegExp(r'googleapis\.com|vision\.google'),
  };

  for (final path in berkas) {
    test('$path: tanpa jalan ke jaringan', () {
      final f = File(path);
      expect(f.existsSync(), isTrue, reason: '$path harus ada');

      final isi = f.readAsStringSync();
      for (final e in terlarang.entries) {
        expect(e.value.hasMatch(isi), isFalse, reason: '$path memuat ${e.key}');
      }
    });
  }
}
