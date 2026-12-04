import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Part 9: foto diproses HANYA di HP. Penjaga statis: seluruh berkas yang
/// dijangkau (impor relatif, transitif) dari mesin pindai foto tidak memuat
/// klien HTTP, layanan API, atau OCR awan. Pelengkap uji runtime di
/// `alur_foto_ke_field_test.dart` (HttpOverrides: nol koneksi dibuat).
void main() {
  const akar = [
    'lib/services/jalankan_pindai_asli.dart',
    'lib/services/kenali_jenis_lembar.dart',
    'lib/services/keputusan_pindai_lembar.dart',
    'lib/services/identitas_kertas.dart',
    'lib/services/visual/normalisasi_angka.dart',
    'lib/services/visual/rapikan_sel.dart',
    'lib/services/visual/tetapkan_isi_sel.dart',
    'lib/services/visual/kenali_alat_dari_nama.dart',
    'lib/services/visual/bacaan_halaman_awal.dart',
  ];

  final terlarang = <RegExp>[
    RegExp(
      r'''import\s+['"]package:(http|dio|web_socket_channel|firebase_storage|cloud_functions)/''',
    ),
    RegExp(r'\bHttpClient\b'),
    RegExp(r'\bSocket\.connect\b'),
    RegExp(
      r'''import\s+['"][^'"]*(api_client|api_service|ocr_awan|saran_ocr_awan|worksheet_scan_service)[^'"]*['"]''',
    ),
  ];

  Set<String> jangkauan() {
    final hasil = <String>{};
    final antre = [...akar];
    final polaImpor = RegExp(
      r'''^(?:import|export|part)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    while (antre.isNotEmpty) {
      final p = File(antre.removeLast()).absolute.path.replaceAll(r'\', '/');
      if (!hasil.add(p)) continue;
      final isi = File(p).readAsStringSync();
      for (final m in polaImpor.allMatches(isi)) {
        final u = m.group(1)!;
        if (u.startsWith('dart:') || u.startsWith('package:')) {
          if (u.startsWith('package:sidik_calibration/')) {
            antre.add(
              'lib/${u.substring('package:sidik_calibration/'.length)}',
            );
          }
          continue;
        }
        final dir = File(p).parent.path;
        antre.add(Uri.file('$dir/').resolve(u).toFilePath());
      }
    }
    return hasil;
  }

  test('mesin pindai foto tidak menjangkau kode jaringan', () {
    final berkas = jangkauan();
    expect(berkas.length, greaterThan(akar.length));
    final langgar = <String>[];
    for (final p in berkas) {
      final isi = File(p).readAsStringSync();
      for (final r in terlarang) {
        if (r.hasMatch(isi)) langgar.add('$p :: ${r.pattern}');
      }
    }
    expect(langgar, isEmpty);
  });
}
