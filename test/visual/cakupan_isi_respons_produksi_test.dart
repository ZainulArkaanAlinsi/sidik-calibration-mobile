import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

/// Penjaga regresi CAKUPAN PEMETAAN (bukan akurasi OCR): berapa nilai dalam
/// respons server produksi nyata (water bath, 11 Des) yang mendarat di field
/// lembar lewat fungsi pemetaan publik. Angka lantai = hasil ukur saat tes ini
/// ditulis; turun berarti pemetaan memburuk.
void main() {
  test('cakupan isi respons produksi waterbath 11 Des', () {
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

    final selTersedia = [
      for (final tb in b.tabel)
        for (final baris in tb.baris)
          for (final s in baris)
            if (!s.kosong && (s.teks ?? '').trim().isNotEmpty) s,
    ].length;
    final selTerisi = h.sel.where((x) => x.bacaan.teks != null).length;

    final idTersedia = b.identitas
        .where((i) => (i.nilai ?? '').trim().isNotEmpty)
        .length;
    final id = identitasDariAwan(b);
    final idTerisi = [
      id.namaAlat,
      id.merk,
      id.model,
      id.seri,
      id.idAlat,
      id.pemilik,
      id.alamat,
      id.lokasi,
      id.tanggalKalibrasi,
      id.tanggalTerima,
    ].where((v) => v != null).length;

    final isianTerisi = h.isian.where((x) => x.bacaan.teks != null).length;

    // ignore: avoid_print
    print(
      'CAKUPAN sel: $selTerisi terisi dari $selTersedia tersedia; '
      'identitas: $idTerisi bidang dari $idTersedia baris; '
      'isian luar tabel: $isianTerisi; '
      'centang tersedia: ${b.centang.length} (pemetaan centang di luar tes ini)',
    );

    expect(selTerisi, greaterThanOrEqualTo(55)); // lantai: terukur 11 Des
    expect(idTerisi, greaterThanOrEqualTo(9));
    expect(isianTerisi, greaterThanOrEqualTo(2));
  });
}
