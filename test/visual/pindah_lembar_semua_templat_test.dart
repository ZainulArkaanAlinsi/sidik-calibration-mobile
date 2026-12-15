import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/providers/kesiapan_pindai_lembar_provider.dart';
import 'package:sidik_calibration/screens/calibration/pindai_formulir_asli_flow.dart';

/// Sapuan SEMUA templat: tiap `kode_profil_terdeteksi` yang sama dengan id
/// templat mana pun bisa dipetakan ke lembar jenis itu (pindah otomatis), dan
/// jawaban yang memetakan profil lain selalu memicu panggilan ulang (sekali).
void main() {
  final berkas =
      Directory('test/assets/templat-semua')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  final id = <String>{};
  final entri = <WorksheetTemplate>[];
  for (final f in berkas) {
    final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
    final t = WorksheetTemplate.fromJson(j);
    if (id.add(t.templateId)) {
      // Entri daftar server: id + judul + kode, jalur AI menyala.
      entri.add(
        WorksheetTemplate.fromJson({
          'template_id': t.templateId,
          'judul': t.judul,
          'kode_dokumen': t.kodeDokumen,
          'boleh_ai': true,
        }),
      );
    }
  }
  final kesiapan = KesiapanPindaiLembar.dari(entri);

  test('sapuan mencakup semua jenis templat uji', () {
    expect(id.length, greaterThanOrEqualTo(40));
  });

  for (final kode in id) {
    test('$kode: kode terdeteksi dipetakan ke lembarnya', () {
      final tidakTerpakai = kesiapan.daftar.any((t) => t.templateId == kode);
      if (!tidakTerpakai) {
        // Temperatur Indikator sengaja tidak ikut pindai (varian dipilih
        // teknisi): kodenya TIDAK boleh membuka lembar otomatis.
        expect(
          cariFormulirPindahan(
            kesiapan.dikenal,
            kode,
            boleh: kesiapan.bolehDipindai,
          ),
          isNull,
        );
        return;
      }
      final f = cariFormulirPindahan(
        kesiapan.dikenal,
        kode,
        boleh: kesiapan.bolehDipindai,
      );
      expect(f, isNotNull, reason: '$kode tak terpetakan');
      expect(f!.templateId, kode);

      // Jawaban yang memetakan profil LAIN: perlu satu panggilan ulang;
      // yang sudah memetakan profil ini: tidak.
      BacaanLembarAwan jawab(String profil) => BacaanLembarAwan.fromJson({
        'data': {
          'kode_profil_terdeteksi': kode,
          'profil_beda': true,
          'semantik': {
            'versi': 1,
            'profil': profil,
            'bidang': <String, Object?>{},
            'tabel': <Object?>[],
          },
        },
      });
      expect(perluPanggilUlangUntukProfil(jawab('profil_lain'), kode), isTrue);
      expect(perluPanggilUlangUntukProfil(jawab(kode), kode), isFalse);
    });
  }

  test('kode tak dikenal / kosong tidak memindahkan', () {
    for (final k in [null, '', '  ', 'xx_tidak_ada']) {
      expect(
        cariFormulirPindahan(
          kesiapan.dikenal,
          k,
          boleh: kesiapan.bolehDipindai,
        ),
        isNull,
      );
    }
  });
}
