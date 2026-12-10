import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/providers/catatan_identifikasi_provider.dart';
import 'package:sidik_calibration/providers/pindai_lembar_awan_provider.dart';
import 'package:sidik_calibration/providers/worksheet_scan_provider.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/calibration/pindai_formulir_asli_flow.dart';
import 'package:sidik_calibration/screens/pindai/identitas_foto_isian.dart';
import 'package:sidik_calibration/services/catatan_identifikasi_lembar.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/pindai_lembar_awan_service.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

/// ALAT UKUR (bukan tes kontrak): jawaban API `POST /pindai-lembar` yang sudah
/// disimpan sebagai berkas -> pemetaan HP -> field lembar, lalu menulis hitungan
/// per tahap ke `<nama>.mobile.json`. Jalan hanya bila `SIDIK_UKUR_DIR` diset;
/// tanpa itu dilewati. Tanpa jaringan, tanpa foto: hanya JSON.
///
/// Per kasus (`<nama>.api.json` = isi kunci `hasil.data` dari API,
/// `<nama>.tpl.json` = template formulir asli, `<nama>.bentuk.json` = bentuk
/// lembar kerja profil):
///  - `sel`/`isian` pada tahap pemetaan ([bacaanAwanKeHasilAsli]),
///  - `identitas` (kolom teks lembar yang diisi [terapkanIdentitasKertas]),
///  - hasil akhir di field (`terisi` + teks mentah per sel).
class _HalamanKosong implements PembacaHalaman {
  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async =>
      const [];

  @override
  Future<void> tutup() async {}
}

class _SelKosong implements PembacaSel {
  @override
  Future<BacaanSel> baca(img.Image potongan) async =>
      (teks: null, keyakinan: null, didalamKotak: true);

  @override
  Future<void> tutup() async {}
}

void main() {
  final dir = Platform.environment['SIDIK_UKUR_DIR'];
  if (dir == null || dir.isEmpty) {
    test('ukur awan (dilewati: SIDIK_UKUR_DIR kosong)', () {}, skip: true);

    return;
  }

  final kasus = [
    for (final f in Directory(dir).listSync())
      if (f is File && f.path.endsWith('.api.json'))
        f.path.substring(0, f.path.length - '.api.json'.length),
  ]..sort();

  for (final dasar in kasus) {
    final nama = dasar.split(RegExp(r'[\\/]')).last;
    testWidgets('ukur $nama', (tester) async {
      final api =
          jsonDecode(File('$dasar.api.json').readAsStringSync())
              as Map<String, dynamic>;
      final tplMentah =
          jsonDecode(File('$dasar.tpl.json').readAsStringSync())
              as Map<String, dynamic>;
      final bentukMentah =
          jsonDecode(File('$dasar.bentuk.json').readAsStringSync())
              as Map<String, dynamic>;
      final template = WorksheetTemplate.fromJson({'data': tplMentah});
      final bacaan = BacaanLembarAwan.fromJson({'data': api});

      // Tahap pemetaan.
      final asli = bacaanAwanKeHasilAsli(bacaan, template);
      final sel = <String, Object?>{};
      final isianPeta = <String, Object?>{};
      if (asli != null) {
        for (final b in asli.sel) {
          if (b.bacaan.teks != null || asli.gagalDibaca.contains(b.sel.kunci)) {
            sel[b.sel.kunci] = {
              'teks': b.bacaan.teks,
              'keyakinan': b.bacaan.keyakinan,
              'status': asli.statusIsi[b.sel.kunci]?.name,
            };
          }
        }
        for (final b in asli.isian) {
          if (b.bacaan.teks != null) {
            isianPeta[b.isian.kode] = {
              'teks': b.bacaan.teks,
              'keyakinan': b.bacaan.keyakinan,
            };
          }
        }
      }

      // Identitas -> kolom teks lembar.
      final isian = LembarKerjaState(
        bentuk: LembarKerja.fromJson(bentukMentah),
        clientRequestId: 'uuid-ukur',
      );
      final id = identitasDariAwan(bacaan);
      final idTerisi = isian.terapkanIdentitasKertas(id);

      // Tahap akhir: alur foto yang sama dengan aplikasi.
      var terisi = -1;
      final png = Uint8List.fromList(
        img.encodePng(img.Image(width: 40, height: 30)),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            catatanIdentifikasiLembarProvider.overrideWithValue(
              CatatanIdentifikasiMemori(),
            ),
            pembacaAwanAktifProvider.overrideWithValue(true),
            bacaLembarAwanProvider.overrideWithValue((
              jpeg, {
              petunjukAlat,
              kodeProfil,
            }) async => (bacaan: bacaan, galat: null)),
            pabrikPembacaPindaiProvider.overrideWithValue((
              sel: _SelKosong.new,
              qr: () => throw UnimplementedError(),
              halaman: _HalamanKosong.new,
            )),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('id'),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => ElevatedButton(
                  onPressed: () async => terisi = await pindaiFormulirAsli(
                    context: context,
                    ref: ref,
                    isian: isian,
                    template: template,
                    bitaAwal: png,
                    tanpaDialogFotoUlang: true,
                  ),
                  child: const Text('foto'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('foto'));
      for (var i = 0; i < 600 && terisi < 0; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(seconds: 1));

      final akhir = <Object?>[
        for (final b in isian.bacaanMesinSel.values)
          {'teks': b.teksMentah, 'keyakinan': b.keyakinan},
      ];
      final kolomId = <String, String>{
        for (final k in kolomIdentitasKertas)
          if ((isian.teks[k]?.text.trim() ?? '').isNotEmpty)
            k: isian.teks[k]!.text.trim(),
      };

      File('$dasar.mobile.json').writeAsStringSync(
        jsonEncode({
          'peta_sel': sel,
          'peta_isian': isianPeta,
          'identitas_id': {
            'namaAlat': id.namaAlat,
            'merk': id.merk,
            'model': id.model,
            'seri': id.seri,
            'pemilik': id.pemilik,
            'alamat': id.alamat,
            'lokasi': id.lokasi,
          },
          'identitas_kolom': kolomId,
          'identitas_terisi': idTerisi,
          'terisi_akhir': terisi,
          'akhir': akhir,
          'catatan_pemetaan': asli?.catatanPemetaan ?? 0,
          'semantik_ada': bacaan.semantik != null,
        }),
      );
    });
  }
}
