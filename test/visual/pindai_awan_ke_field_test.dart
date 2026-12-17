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

/// Ujung ke ujung tanpa kamera/jaringan: jawaban pembaca awan (fixture
/// kontrak) -> `pindaiFormulirAsli` -> field `LembarKerjaState` pH 0509.
/// Lalu cadangan: pembaca awan 503 -> ML Kit (pembaca palsu) dipanggil, tanpa
/// dialog pilihan.
class _HalamanHitung implements PembacaHalaman {
  int dipanggil = 0;

  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async {
    dipanggil++;
    return const [];
  }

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

Map<String, Object?> _s(
  String? teks, {
  bool kosong = false,
  bool dicoret = false,
  bool ragu = false,
}) => {'teks': teks, 'kosong': kosong, 'dicoret': dicoret, 'ragu': ragu};

void main() {
  final template = WorksheetTemplate.fromJson(
    jsonDecode(
          File(
            'test/assets/template-asli-ph_meter-0509.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  );

  // Repeat 1 saja yang terisi; sisanya kosong.
  List<List<Map<String, Object?>>> baris(List<Map<String, Object?>> r1) => [
    [_s('1'), ...r1],
    for (var r = 2; r <= 5; r++)
      [_s('$r'), for (var c = 0; c < 6; c++) _s(null, kosong: true)],
  ];

  final jawaban = BacaanLembarAwan.fromJson(
    jsonDecode(
          jsonEncode({
            'data': {
              'nama_alat': 'pH Meter',
              'judul': 'Calibration Worksheet - pH Meter',
              'identitas': <Object>[],
              'tabel': [
                {
                  'judul': 'Before adjustment Reading',
                  'kolom': ['No', '4,00', '°C', '7,00', '°C', '10,01', '°C'],
                  'baris': baris([
                    _s('4,O2', ragu: true),
                    _s(null, kosong: true),
                    _s('7,05', dicoret: true),
                    _s(null, kosong: true),
                    _s(null, kosong: true),
                    _s(null, kosong: true),
                  ]),
                },
                {
                  'judul': 'After adjustment Reading',
                  'kolom': ['No', '4,00', '°C', '7,00', '°C', '10,01', '°C'],
                  'baris': baris([
                    _s('4,01'),
                    _s(null, kosong: true),
                    // Tak terbaca: nilai lama 7,00 di field TIDAK boleh hilang.
                    _s(null, ragu: true),
                    _s(null, kosong: true),
                    _s(null, kosong: true),
                    _s(null, kosong: true),
                  ]),
                },
              ],
              'model': 'gemini-uji',
              'durasi_ms': 8000,
            },
          }),
        )
        as Map<String, dynamic>,
  );

  Future<({int terisi, _HalamanHitung halaman, List<String?> petunjuk})>
  jalankan(
    WidgetTester tester, {
    required LembarKerjaState isian,
    required HasilBacaAwan Function() awan,
    Uint8List? bita,
  }) async {
    final halaman = _HalamanHitung();
    final petunjuk = <String?>[];
    var terisi = -1;
    final png =
        bita ??
        Uint8List.fromList(img.encodePng(img.Image(width: 40, height: 30)));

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
            petunjuk.add(petunjukAlat);
            return awan();
          }),
          pabrikPembacaPindaiProvider.overrideWithValue((
            sel: _SelKosong.new,
            qr: () => throw UnimplementedError(),
            halaman: () => halaman,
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

    return (terisi: terisi, halaman: halaman, petunjuk: petunjuk);
  }

  LembarKerjaState lembar() => LembarKerjaState(
    bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
    clientRequestId: 'uuid-test',
  );

  testWidgets('jawaban awan langsung masuk field; ML Kit tidak dipanggil', (
    tester,
  ) async {
    final isian = lembar();
    isian.titik[7.00]!.kotak('sesudah_adjustment', 'pembacaan', 0).text =
        '7,00';

    final r = await jalankan(
      tester,
      isian: isian,
      awan: () => (bacaan: jawaban, galat: null),
    );

    String nilai(double titik, String tabel) =>
        isian.titik[titik]!.kotak(tabel, 'pembacaan', 0).text;

    expect(r.terisi, 3);
    expect(r.halaman.dipanggil, 0, reason: 'jalur awan berhasil: tanpa ML Kit');
    expect(r.petunjuk, ['pH Meter']);
    expect(nilai(4.00, 'sesudah_adjustment'), '4,01');
    expect(nilai(4.00, 'sebelum_adjustment'), '4,02');
    // Coretan: nilai akhir pengganti dipakai.
    expect(nilai(7.00, 'sebelum_adjustment'), '7,05');
    // Tak terbaca: nilai lama tetap.
    expect(nilai(7.00, 'sesudah_adjustment'), '7,00');
    // Kosong tetap kosong.
    expect(nilai(10.01, 'sebelum_adjustment'), isEmpty);
    // Ragu ditandai di field (keyakinan di bawah ambang kuning).
    final ragu = isian.bacaanMesinSel.values
        .where((b) => b.teksMentah == '4,02')
        .single;
    expect(ragu.keyakinan, lessThan(0.7));
    final yakin = isian.bacaanMesinSel.values
        .where((b) => b.teksMentah == '4,01')
        .single;
    expect(yakin.keyakinan, greaterThanOrEqualTo(0.7));
    // Tanpa layar tinjau / dialog.
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('beranda gagal (502): lembar TIDAK mengunggah ulang, langsung '
      'ML Kit', (tester) async {
    final png = Uint8List.fromList(
      img.encodePng(img.Image(width: 40, height: 30)),
    );
    // Yang dikerjakan beranda sesudah percobaan awan yang gagal.
    tandaiAwanDicoba(png);
    var dipanggil = 0;
    final r = await jalankan(
      tester,
      isian: lembar(),
      bita: png,
      awan: () {
        dipanggil++;
        return (
          bacaan: null,
          galat: const GalatPembacaAwan(JenisGalatAwan.gagal, status: 502),
        );
      },
    );
    expect(dipanggil, 0);
    expect(r.halaman.dipanggil, greaterThan(0), reason: 'ML Kit dipakai');
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('bacaan awan dari beranda tanpa semantik: SATU panggilan ulang '
      'dengan kode_profil lembar ini (butir 1 audit 16 Des)', (tester) async {
    final png = Uint8List.fromList(
      img.encodePng(img.Image(width: 40, height: 30)),
    );
    tempelBacaanAwan(png, jawaban);
    var dipanggil = 0;
    final r = await jalankan(
      tester,
      isian: lembar(),
      bita: png,
      awan: () {
        dipanggil++;
        return (bacaan: null, galat: null);
      },
    );
    expect(dipanggil, 1, reason: 'maks 1 panggilan ulang per foto');
    expect(r.terisi, 3);
  });

  for (final g in [
    const GalatPembacaAwan(JenisGalatAwan.tidakAktif, status: 503),
    const GalatPembacaAwan(JenisGalatAwan.gagal, status: 502),
    const GalatPembacaAwan(JenisGalatAwan.offline),
  ]) {
    testWidgets('${g.jenis.name}: cadangan ML Kit, tanpa dialog pilihan', (
      tester,
    ) async {
      final isian = lembar();
      final r = await jalankan(
        tester,
        isian: isian,
        awan: () => (bacaan: null, galat: g),
      );
      expect(r.petunjuk, hasLength(1));
      expect(r.halaman.dipanggil, greaterThan(0), reason: 'ML Kit dipakai');
      // Halaman palsu kosong: tidak ada yang terisi, hanya pesan singkat.
      expect(r.terisi, 0);
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        isian.titik[4.00]!.kotak('sebelum_adjustment', 'pembacaan', 0).text,
        isEmpty,
      );
    });
  }
  testWidgets('tabel foto tidak cocok: alasannya TAMPIL, bukan lembar kosong '
      'diam-diam', (tester) async {
    // 3 kolom data (templat 6) dan tanpa label baris yang dikenal: tidak bisa
    // dijodohkan dengan pasti.
    final salah = BacaanLembarAwan.fromJson(
      jsonDecode(
            jsonEncode({
              'data': {
                'nama_alat': 'pH Meter',
                'tabel': [
                  {
                    'judul': 'Before adjustment Reading',
                    'kolom': ['No', 'a', 'b', 'c'],
                    'baris': [
                      for (var r = 1; r <= 5; r++)
                        [_s('$r'), _s('4,01'), _s('25'), _s('7,01')],
                    ],
                  },
                ],
              },
            }),
          )
          as Map<String, dynamic>,
    );
    final isian = lembar();
    final r = await jalankan(
      tester,
      isian: isian,
      awan: () => (bacaan: salah, galat: null),
    );
    expect(r.terisi, 0);
    expect(
      find.textContaining(
        'Tabel foto tidak cocok dengan formulir ini — isi manual atau foto '
        'ulang.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('foto kurang baris: baris yang cocok diisi dan ditandai ragu', (
    tester,
  ) async {
    final empat = BacaanLembarAwan.fromJson(
      jsonDecode(
            jsonEncode({
              'data': {
                'nama_alat': 'pH Meter',
                'tabel': [
                  {
                    'judul': 'Before adjustment Reading',
                    'kolom': ['No', '4,00', '°C', '7,00', '°C', '10,01', '°C'],
                    'baris': [
                      for (var r = 1; r <= 4; r++)
                        [
                          _s('$r'),
                          _s('4,0$r'),
                          _s('25'),
                          _s('7,0$r'),
                          _s('25'),
                          _s('10,0$r'),
                          _s('25'),
                        ],
                    ],
                  },
                ],
              },
            }),
          )
          as Map<String, dynamic>,
    );
    final isian = lembar();
    final r = await jalankan(
      tester,
      isian: isian,
      awan: () => (bacaan: empat, galat: null),
    );
    String nilai(int ke) =>
        isian.titik[4.00]!.kotak('sebelum_adjustment', 'pembacaan', ke).text;
    expect(r.terisi, greaterThan(0));
    expect(nilai(0), '4,01');
    expect(nilai(3), '4,04');
    expect(nilai(4), isEmpty, reason: 'Repeat 5 tidak ada di foto');
    final b = isian.bacaanMesinSel.values
        .where((x) => x.teksMentah == '4,03')
        .single;
    expect(b.keyakinan, lessThan(0.7), reason: 'jalur cadangan = ragu');
    expect(find.textContaining('tidak cocok'), findsNothing);
  });
}
