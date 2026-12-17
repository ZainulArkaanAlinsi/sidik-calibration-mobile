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
import 'package:sidik_calibration/services/catatan_identifikasi_lembar.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/pindai_lembar_awan_service.dart';
import 'package:sidik_calibration/services/visual/bacaan_halaman_awal.dart';

/// Pindah lembar OTOMATIS saat foto ternyata jenis lain (15 Des 2026): server
/// menjawab `kode_profil_terdeteksi` jenis lain, app yang mengenalinya
/// memindahkan lembar dan mengisinya dari foto yang SAMA, tanpa menyuruh
/// teknisi memilih ulang. Tanpa kamera dan jaringan: awan, ML Kit, dan
/// kesiapan jenis palsu.
class _Halaman implements PembacaHalaman {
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

Map<String, Object?> _s(String? teks, {bool kosong = false}) => {
  'teks': teks,
  'kosong': kosong,
  'dicoret': false,
  'ragu': false,
};

/// Jawaban server untuk foto lembar pH: tabel + `kode_profil_terdeteksi`.
/// [semantikProfil] = profil yang dipakai server memetakan semantik (profil
/// yang DIMINTA klien), `null` = tanpa semantik.
BacaanLembarAwan _jawab({String? kode, String? semantikProfil}) {
  List<List<Map<String, Object?>>> baris(String s) => [
    [_s('1'), _s(s), for (var c = 0; c < 5; c++) _s(null, kosong: true)],
    for (var r = 2; r <= 5; r++)
      [_s('$r'), for (var c = 0; c < 6; c++) _s(null, kosong: true)],
  ];

  return BacaanLembarAwan.fromJson(
    jsonDecode(
          jsonEncode({
            'data': {
              'nama_alat': 'pH Meter',
              'judul': 'Calibration Worksheet - pH Meter',
              'tabel': [
                {
                  'judul': 'After adjustment Reading',
                  'kolom': ['No', '4,00', '°C', '7,00', '°C', '10,01', '°C'],
                  'baris': baris('4,01'),
                },
              ],
              'model': 'gemini-uji',
              'kode_profil_terdeteksi': ?kode,
              'profil_beda': kode != null,
              'semantik': semantikProfil == null
                  ? null
                  : {
                      'versi': 1,
                      'profil': semantikProfil,
                      'bidang': <String, Object?>{},
                      'tabel': <Object?>[],
                      'tak_terpetakan': <Object?>[],
                      'peringatan': <String>[],
                    },
            },
          }),
        )
        as Map<String, dynamic>,
  );
}

void main() {
  late WorksheetTemplate phAsli;

  setUpAll(() {
    phAsli = WorksheetTemplate.fromJson(
      jsonDecode(
            File(
              'test/assets/template-asli-ph_meter-0509.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>,
    );
  });

  LembarKerjaState lembar() => LembarKerjaState(
    bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
    clientRequestId: 'uuid-test',
  );

  Uint8List foto() =>
      Uint8List.fromList(img.encodePng(img.Image(width: 40, height: 30)));

  Future<List<String?>> jalankan(
    WidgetTester tester, {
    required LembarKerjaState isian,
    required Uint8List bita,
    required HasilBacaAwan Function(int ke) awan,
  }) async {
    final kodeDiminta = <String?>[];
    int? terisi;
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
            equipmentId,
          }) async {
            kodeDiminta.add(kodeProfil);
            return awan(kodeDiminta.length);
          }),
          pabrikPembacaPindaiProvider.overrideWithValue((
            sel: _SelKosong.new,
            qr: () => throw UnimplementedError(),
            halaman: () => _Halaman(),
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
                  template: phAsli,
                  bitaAwal: bita,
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
    for (var i = 0; i < 600 && terisi == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(seconds: 1));

    return kodeDiminta;
  }

  group('butir 1: panggil ulang awan untuk profil lembar ini', () {
    testWidgets(
      'jawaban beranda tanpa semantik -> 1 panggilan ulang kode_profil lembar',
      (tester) async {
        final bita = foto();
        tempelBacaanAwan(bita, _jawab());
        final isian = lembar();
        final kode = await jalankan(
          tester,
          isian: isian,
          bita: bita,
          awan: (_) =>
              (bacaan: _jawab(semantikProfil: 'ph_meter'), galat: null),
        );
        expect(kode, ['ph_meter']);
        expect(fotoSudahPanggilUlang(bita), isTrue);
      },
    );

    testWidgets('semantik sudah untuk profil ini -> tanpa panggilan ulang', (
      tester,
    ) async {
      final bita = foto();
      tempelBacaanAwan(bita, _jawab(semantikProfil: 'ph_meter'));
      final kode = await jalankan(
        tester,
        isian: lembar(),
        bita: bita,
        awan: (_) => (bacaan: null, galat: null),
      );
      expect(kode, isEmpty);
    });

    testWidgets(
      'panggilan ulang gagal: jawaban lama dipakai, tidak ada panggilan kedua',
      (tester) async {
        final bita = foto();
        tempelBacaanAwan(bita, _jawab(semantikProfil: 'profil_lain'));
        final isian = lembar();
        final kode = await jalankan(
          tester,
          isian: isian,
          bita: bita,
          awan: (_) => (
            bacaan: null,
            galat: const GalatPembacaAwan(JenisGalatAwan.gagal, status: 502),
          ),
        );
        expect(kode, ['ph_meter'], reason: 'maks 1 panggilan ulang per foto');
        expect(
          isian.titik[4.00]!.kotak('sesudah_adjustment', 'pembacaan', 0).text,
          '4,01',
          reason: 'jawaban lama tetap terpakai',
        );
      },
    );
  });

  group('butir 6: gagal sementara di beranda boleh dicoba sekali lagi', () {
    testWidgets('502/timeout: lembar mencoba awan sekali', (tester) async {
      final bita = foto();
      tandaiAwanDicoba(bita);
      tandaiAwanGagalSementara(bita);
      final kode = await jalankan(
        tester,
        isian: lembar(),
        bita: bita,
        awan: (_) => (bacaan: _jawab(semantikProfil: 'ph_meter'), galat: null),
      );
      expect(kode, ['ph_meter']);
      expect(awanBolehCobaUlang(bita), isFalse, reason: 'sekali saja');
    });

    testWidgets('kuota habis / ditolak: langsung ML Kit, tanpa unggah', (
      tester,
    ) async {
      final bita = foto();
      tandaiAwanDicoba(bita);
      final kode = await jalankan(
        tester,
        isian: lembar(),
        bita: bita,
        awan: (_) => (bacaan: null, galat: null),
      );
      expect(kode, isEmpty);
    });
  });
}
