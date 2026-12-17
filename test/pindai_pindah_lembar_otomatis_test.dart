import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/equipment_lookup.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/providers/auth_provider.dart';
import 'package:sidik_calibration/providers/autoclave_provider.dart';
import 'package:sidik_calibration/providers/calibration_input_provider.dart';
import 'package:sidik_calibration/providers/catatan_identifikasi_provider.dart';
import 'package:sidik_calibration/providers/draf_lokal_provider.dart';
import 'package:sidik_calibration/providers/history_provider.dart';
import 'package:sidik_calibration/providers/kesiapan_pindai_lembar_provider.dart';
import 'package:sidik_calibration/providers/lembar_kerja_provider.dart';
import 'package:sidik_calibration/providers/pindai_lembar_awan_provider.dart';
import 'package:sidik_calibration/providers/versi_provider.dart';
import 'package:sidik_calibration/providers/worksheet_scan_provider.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_screen.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/calibration/pindai_formulir_asli_flow.dart';
import 'package:sidik_calibration/screens/pindai/dari_foto_lembar.dart';
import 'package:sidik_calibration/services/auth_service.dart';
import 'package:sidik_calibration/services/autoclave_service.dart';
import 'package:sidik_calibration/services/catatan_identifikasi_lembar.dart';
import 'package:sidik_calibration/services/draf_lokal.dart';
import 'package:sidik_calibration/services/equipment_lookup_service.dart';
import 'package:sidik_calibration/services/history_service.dart';
import 'package:sidik_calibration/services/jenis_lembar.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart';
import 'package:sidik_calibration/services/mock_auth_service.dart';
import 'package:sidik_calibration/services/mock_store.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/pengirim_draf_service.dart';
import 'package:sidik_calibration/services/pindai_lembar_awan_service.dart';
import 'package:sidik_calibration/services/room_service.dart';
import 'package:sidik_calibration/services/standard_service.dart';
import 'package:sidik_calibration/services/token_storage.dart';
import 'package:sidik_calibration/services/versi_service.dart';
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
  late WorksheetTemplate lembarLama;
  late KesiapanPindaiLembar kesiapan;

  Map<String, dynamic> muat(String path) =>
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

  setUpAll(() {
    final ph = muat('test/assets/template-asli-ph_meter-0509.json');
    phAsli = WorksheetTemplate.fromJson(ph);
    // Lembar yang sedang terbuka: templat lain (id beda) yang boleh dipindai.
    lembarLama = WorksheetTemplate.fromJson({
      'data': {
        ...(ph['data'] as Map<String, dynamic>? ?? ph),
        'template_id': 'lembar_lama_uji',
        'judul': 'Calibration Worksheet - Lama',
      },
    });
    expect(lembarLama.templateId, 'lembar_lama_uji');
    // Entri daftar `GET /worksheet-templates` (bentuk ringkas).
    Map<String, dynamic> entri(String id, {required bool boleh}) => {
      'template_id': id,
      'judul': 'Calibration Worksheet - $id',
      'kode_dokumen': 'SIDIK-FM-CAL-0509',
      'boleh_ai': boleh,
    };
    kesiapan = KesiapanPindaiLembar.dari([
      WorksheetTemplate.fromJson(entri('ph_meter', boleh: true)),
      WorksheetTemplate.fromJson(entri('lembar_lama_uji', boleh: true)),
      // Dikenal tetapi belum boleh dipindai.
      WorksheetTemplate.fromJson(entri('belum_siap', boleh: false)),
    ]);
  });

  LembarKerjaState lembar() => LembarKerjaState(
    bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
    clientRequestId: 'uuid-test',
  );

  Uint8List foto() =>
      Uint8List.fromList(img.encodePng(img.Image(width: 40, height: 30)));

  // Jalankan alur pindai di lembar lama [isian], jawaban awan dari [awan]
  // (urutan panggilan ke-1, ke-2, ...).
  Future<({int? terisi, List<String?> kodeDiminta, List<DariFotoLembar> baru})>
  jalankan(
    WidgetTester tester, {
    required LembarKerjaState isian,
    required Uint8List bita,
    required HasilBacaAwan Function(int ke) awan,
    List<String>? urutan,
  }) async {
    final kodeDiminta = <String?>[];
    final baru = <DariFotoLembar>[];
    int? terisi;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catatanIdentifikasiLembarProvider.overrideWithValue(
            CatatanIdentifikasiMemori(),
          ),
          pembacaAwanAktifProvider.overrideWithValue(true),
          kesiapanPindaiLembarProvider.overrideWith((ref) async => kesiapan),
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
                  template: lembarLama,
                  bitaAwal: bita,
                  tanpaDialogFotoUlang: true,
                  bangunLembar: (ctx, formulir, dariFoto) {
                    baru.add(dariFoto);

                    return Scaffold(
                      body: Text('LEMBAR-BARU:${formulir.templateId}'),
                    );
                  },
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
    await tester.pump(const Duration(seconds: 1));

    return (terisi: terisi, kodeDiminta: kodeDiminta, baru: baru);
  }

  testWidgets('profil dikenali: panggilan ulang SEKALI dengan kode terdeteksi, '
      'lembar berganti, field terisi dari foto yang sama tanpa unggah lagi', (
    tester,
  ) async {
    final bita = foto();
    final lama = lembar();
    final r = await jalankan(
      tester,
      isian: lama,
      bita: bita,
      awan: (ke) => ke == 1
          // Jawaban pertama: dipetakan ke profil yang DIMINTA (lembar lama).
          ? (
              bacaan: _jawab(
                kode: 'ph_meter',
                semantikProfil: 'lembar_lama_uji',
              ),
              galat: null,
            )
          : (
              bacaan: _jawab(kode: 'ph_meter', semantikProfil: 'ph_meter'),
              galat: null,
            ),
    );

    expect(r.terisi, 0);
    expect(r.kodeDiminta, ['lembar_lama_uji', 'ph_meter']);
    expect(find.text('LEMBAR-BARU:ph_meter'), findsOneWidget);
    expect(r.baru, hasLength(1));
    expect(identical(r.baru.single.jpeg, bita), isTrue);
    expect(r.baru.single.otomatis, isTrue);
    // Lembar lama tidak diisi apa pun dari jenis yang salah.
    expect(
      lama.titik[4.00]!.kotak('sesudah_adjustment', 'pembacaan', 0).text,
      isEmpty,
    );

    // Lembar baru membaca foto yang SAMA (seperti `_fotoLembar` di layar):
    // memakai bacaan tersimpan, nol panggilan awan tambahan, field terisi.
    final baruIsian = lembar();
    late int terisi;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catatanIdentifikasiLembarProvider.overrideWithValue(
            CatatanIdentifikasiMemori(),
          ),
          pembacaAwanAktifProvider.overrideWithValue(true),
          kesiapanPindaiLembarProvider.overrideWith((ref) async => kesiapan),
          bacaLembarAwanProvider.overrideWithValue((
            jpeg, {
            petunjukAlat,
            kodeProfil,
            equipmentId,
          }) async {
            r.kodeDiminta.add(kodeProfil);
            return (bacaan: null, galat: null);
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
                  isian: baruIsian,
                  template: phAsli,
                  bitaAwal: r.baru.single.jpeg,
                  tanpaDialogFotoUlang: true,
                ),
                child: const Text('foto2'),
              ),
            ),
          ),
        ),
      ),
    );
    terisi = -1;
    await tester.tap(find.text('foto2'));
    for (var i = 0; i < 600 && terisi < 0; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(terisi, greaterThan(0));
    expect(
      baruIsian.titik[4.00]!.kotak('sesudah_adjustment', 'pembacaan', 0).text,
      '4,01',
    );
    expect(r.kodeDiminta, hasLength(2), reason: 'tanpa unggah ketiga');
  });

  testWidgets('jawaban pertama sudah memetakan profil terdeteksi: pindah tanpa '
      'panggilan ulang', (tester) async {
    final r = await jalankan(
      tester,
      isian: lembar(),
      bita: foto(),
      awan: (_) => (
        bacaan: _jawab(kode: 'ph_meter', semantikProfil: 'ph_meter'),
        galat: null,
      ),
    );
    expect(r.kodeDiminta, hasLength(1));
    expect(find.text('LEMBAR-BARU:ph_meter'), findsOneWidget);
  });

  for (final kode in ['jenis_tak_dikenal', 'belum_siap']) {
    testWidgets('kode "$kode" tidak boleh dipindahi: pesan singkat, lembar '
        'tetap, tanpa panggilan ulang', (tester) async {
      final r = await jalankan(
        tester,
        isian: lembar(),
        bita: foto(),
        awan: (_) => (
          bacaan: _jawab(kode: kode, semantikProfil: 'lembar_lama_uji'),
          galat: null,
        ),
      );
      expect(r.terisi, 0);
      expect(r.kodeDiminta, hasLength(1));
      expect(find.textContaining('LEMBAR-BARU'), findsNothing);
      expect(r.baru, isEmpty);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining(kode), findsOneWidget);
    });
  }

  testWidgets('panggilan ulang gagal: tidak pindah, pesan singkat, tetap satu '
      'panggilan ulang', (tester) async {
    final r = await jalankan(
      tester,
      isian: lembar(),
      bita: foto(),
      awan: (ke) => ke == 1
          ? (
              bacaan: _jawab(
                kode: 'ph_meter',
                semantikProfil: 'lembar_lama_uji',
              ),
              galat: null,
            )
          : (
              bacaan: null,
              galat: const GalatPembacaAwan(JenisGalatAwan.gagal, status: 502),
            ),
    );
    expect(r.kodeDiminta, hasLength(2));
    expect(r.baru, isEmpty);
    expect(find.textContaining('ph_meter'), findsOneWidget);
  });

  testWidgets('foto yang sudah menggeser lembar sekali tidak menggeser lagi '
      'dan tidak memanggil awan lagi (loop tertahan)', (tester) async {
    final bita = foto();
    tandaiSudahPindah(bita);
    tandaiSudahPanggilUlang(bita);
    final r = await jalankan(
      tester,
      isian: lembar(),
      bita: bita,
      awan: (_) => (
        bacaan: _jawab(kode: 'ph_meter', semantikProfil: 'lembar_lama_uji'),
        galat: null,
      ),
    );
    expect(r.kodeDiminta, hasLength(1));
    expect(r.baru, isEmpty);
    expect(find.textContaining('ph_meter'), findsOneWidget);
  });

  testWidgets('respons terlambat: layar sudah dibuang saat panggilan ulang '
      'kembali, tidak ada pindah', (tester) async {
    final lama = lembar();
    final r = await jalankan(
      tester,
      isian: lama,
      bita: foto(),
      awan: (ke) {
        if (ke == 2) lama.dispose(); // teknisi menutup lembar selagi menunggu
        return (
          bacaan: ke == 1
              ? _jawab(kode: 'ph_meter', semantikProfil: 'lembar_lama_uji')
              : _jawab(kode: 'ph_meter', semantikProfil: 'ph_meter'),
          galat: null,
        );
      },
    );
    expect(r.kodeDiminta, hasLength(2));
    expect(r.baru, isEmpty);
    expect(find.textContaining('LEMBAR-BARU'), findsNothing);
  });

  group('cariFormulirPindahan / panggilan ulang', () {
    test('hanya id yang dikenal DAN boleh dipindai', () {
      FormulirDikenal? cari(String? k) => cariFormulirPindahan(
        kesiapan.dikenal,
        k,
        boleh: kesiapan.bolehDipindai,
      );
      expect(cari('ph_meter')?.templateId, 'ph_meter');
      expect(cari(' ph_meter ')?.templateId, 'ph_meter');
      expect(cari('belum_siap'), isNull);
      expect(cari('tidak_ada'), isNull);
      expect(cari(''), isNull);
      expect(cari(null), isNull);
    });

    test('panggilan ulang hanya bila semantik bukan untuk profil itu', () {
      expect(perluPanggilUlangUntukProfil(null, 'ph_meter'), isTrue);
      expect(
        perluPanggilUlangUntukProfil(_jawab(kode: 'ph_meter'), 'ph_meter'),
        isTrue,
      );
      expect(
        perluPanggilUlangUntukProfil(
          _jawab(kode: 'ph_meter', semantikProfil: 'bath'),
          'ph_meter',
        ),
        isTrue,
      );
      expect(
        perluPanggilUlangUntukProfil(
          _jawab(kode: 'ph_meter', semantikProfil: 'ph_meter'),
          'ph_meter',
        ),
        isFalse,
      );
    });
  });

  // Isian yang sudah diketik di lembar lama tidak hilang: layar lembar lama
  // menulis salinan HP (Draf) saat diganti, bukan hanya 800 ms sesudah ketikan.
  testWidgets('isian lama tersimpan sebagai draf di HP saat lembar diganti '
      'seketika', (tester) async {
    MockStore.instance.reset();
    final hp = SimpananDrafLokalMemori();
    tester.view.physicalSize = const Size(1400, 20000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(
            InMemoryTokenStorage('mock-token-1'),
          ),
          authServiceProvider.overrideWithValue(MockAuthService()),
          lembarKerjaServiceProvider.overrideWithValue(
            MockLembarKerjaService(),
          ),
          historyServiceProvider.overrideWithValue(MockHistoryService()),
          autoclaveServiceProvider.overrideWithValue(MockAutoclaveService()),
          standardServiceProvider.overrideWithValue(MockStandardService()),
          roomServiceProvider.overrideWithValue(MockRoomService()),
          equipmentLookupServiceProvider.overrideWithValue(
            MockEquipmentLookupService(),
          ),
          versiServiceProvider.overrideWithValue(MockVersiService()),
          simpananDrafLokalProvider.overrideWithValue(hp),
          pengirimDrafServiceProvider.overrideWithValue(_PengirimMati()),
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) {
              ref.watch(authProvider);

              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const LembarKerjaScreen(profil: 'ph_meter'),
                      ),
                    ),
                    child: const Text('buka'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('buka'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<EquipmentLookup>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('pH Meter Mettler Toledo · B628755900').last);
    await tester.pumpAndSettle();
    final kotak = find
        .descendant(
          of: find
              .ancestor(
                of: find.text('After adjustment Reading'),
                matching: find.byType(Column),
              )
              .first,
          matching: find.byType(TextField),
        )
        .at(0);
    await tester.enterText(kotak, '4.00');
    await tester.pump();

    // Persis yang dikerjakan alur pindai: lembar lama DIGANTI (belum 800 ms).
    final nav = Navigator.of(tester.element(find.byType(LembarKerjaScreen)));
    nav.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('LEMBAR-BARU')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );

    expect(find.text('LEMBAR-BARU'), findsOneWidget);
    final ditulis = await hp.daftar(1);
    expect(ditulis, hasLength(1));
    expect(ditulis.single.status, StatusDrafLokal.lokal);
    expect(ditulis.single.profil, 'ph_meter');
  });
}

class _PengirimMati implements PengirimDrafService {
  @override
  Future<SesiDibuat> buat(
    String token, {
    required bool matriks,
    required Map<String, dynamic> body,
  }) async => throw const KoneksiException('offline');

  @override
  Future<int> perbarui(
    String token, {
    required bool matriks,
    required int id,
    required Map<String, dynamic> body,
  }) async => throw const KoneksiException('offline');
}
