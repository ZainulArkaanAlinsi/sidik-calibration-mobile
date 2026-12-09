import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/core/theme/app_theme.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';
import 'package:sidik_calibration/widgets/panel_catatan_pindai.dart';

/// Panel catatan sesudah foto (alasan ragu, kolom tak dikenal, peringatan).
/// Data SINTETIS berbentuk kontrak server, bukan foto pelanggan.
///
/// PNG hanya ditulis bila env `SIDIK_PNG_DIR` disetel (pola
/// `usulan_k4_status_sel_png_test.dart`); bukan golden pembanding.
WorksheetTemplate _templat() => WorksheetTemplate.fromJson(
  jsonDecode(
        File('test/assets/template-asli-ph_meter-0509.json').readAsStringSync(),
      )
      as Map<String, dynamic>,
);

Map<String, Object?> _sel(
  double titik,
  int ulang,
  String raw, {
  bool ragu = false,
  List<String> alasan = const [],
}) => {
  'kolom': 'pembacaan',
  'titik_ukur': titik,
  'titik_teks': titik.toString(),
  'pengulangan': ulang,
  'raw_text': raw,
  'nilai': double.parse(raw.replaceAll(',', '.')),
  'status': 'terbaca',
  'confidence': 0.9,
  'ragu': ragu,
  'alasan': alasan,
  'peringatan': <String>[],
};

BacaanLembarAwan _jawab() => BacaanLembarAwan.fromJson(
  jsonDecode(
        jsonEncode({
          'data': {
            'nama_alat': 'pH Meter',
            'tabel': <Object>[],
            'semantik': {
              'profil': 'ph_meter',
              'bidang': <String, Object>{},
              'tabel': [
                {
                  'key': 'sesudah_adjustment',
                  'judul': 'Sesudah adjustment',
                  'sel': [
                    _sel(4.0, 1, '4,01'),
                    _sel(
                      4.0,
                      2,
                      '4,02',
                      ragu: true,
                      alasan: ['keyakinan_rendah'],
                    ),
                  ],
                  'peringatan': ['Tabel sesudah adjustment: baris 3 kosong'],
                },
              ],
              'tak_terpetakan': [
                {'jenis': 'kolom', 'teks': 'Catatan teknisi'},
                {'jenis': 'field', 'teks': 'No. seri probe'},
              ],
              'peringatan': ['Judul tabel tidak jelas terbaca'],
            },
          },
        }),
      )
      as Map<String, dynamic>,
);

void main() {
  final folder = Platform.environment['SIDIK_PNG_DIR'];
  final kunciRepaint = GlobalKey();

  setUpAll(() async {
    final pemuat = FontLoader('Inter');
    for (final b in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final bytes = File('assets/fonts/Inter-$b.ttf').readAsBytesSync();
      pemuat.addFont(Future.value(bytes.buffer.asByteData()));
    }
    await pemuat.load();
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root != null) {
      final ikon = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      );
      if (ikon.existsSync()) {
        final p = FontLoader('MaterialIcons')
          ..addFont(Future.value(ikon.readAsBytesSync().buffer.asByteData()));
        await p.load();
      }
    }
  });

  Future<void> pasang(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      RepaintBoundary(
        key: kunciRepaint,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('id'),
          theme: AppTheme.light,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> potret(WidgetTester tester, String nama) async {
    expect(tester.takeException(), isNull);
    if (folder == null) return;
    final batas =
        tester.renderObject(find.byKey(kunciRepaint)) as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final gambar = await batas.toImage(pixelRatio: 2.0);
      final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
      Directory(folder).createSync(recursive: true);
      File('$folder/$nama.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  test(
    'hasil semantik membawa alasan ragu, tak terpetakan, dan peringatan',
    () {
      final t = _templat();
      final hasil = bacaanAwanKeHasilAsli(_jawab(), t)!;

      expect(hasil.alasanRagu.values.single, ['keyakinan_rendah']);
      expect(hasil.takTerpetakan.map((e) => e.teks), [
        'Catatan teknisi',
        'No. seri probe',
      ]);
      expect(hasil.peringatan, [
        'Judul tabel tidak jelas terbaca',
        'Tabel sesudah adjustment: baris 3 kosong',
      ]);

      final baris = susunBarisRaguPindai(t, hasil);
      expect(baris, hasLength(1));
      expect(baris.single.teks, '4,02');
      expect(baris.single.alasan, ['keyakinan_rendah']);
    },
  );

  testWidgets('panel menampilkan alasan ragu, tak terpetakan, peringatan', (
    tester,
  ) async {
    final t = _templat();
    final hasil = bacaanAwanKeHasilAsli(_jawab(), t)!;

    await pasang(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: PanelCatatanPindai(
            ragu: susunBarisRaguPindai(t, hasil),
            takTerpetakan: hasil.takTerpetakan,
            peringatan: hasil.peringatan,
          ),
        ),
      ),
    );

    expect(find.text('Bacaan ragu'), findsOneWidget);
    expect(find.textContaining(': 4,02'), findsOneWidget);
    expect(find.text('Keyakinan rendah'), findsOneWidget);
    expect(find.text('Tidak dikenal di lembar ini'), findsOneWidget);
    expect(find.text('Catatan teknisi'), findsOneWidget);
    expect(find.text('Kolom'), findsOneWidget);
    expect(find.text('Isian'), findsOneWidget);
    expect(find.text('Judul tabel tidak jelas terbaca'), findsOneWidget);
    await potret(tester, 'catatan-1-panel-lengkap');
  });

  testWidgets('bagian kosong tidak tampil', (tester) async {
    await pasang(
      tester,
      const Scaffold(
        body: PanelCatatanPindai(peringatan: ['Hanya peringatan']),
      ),
    );

    expect(find.text('Peringatan'), findsOneWidget);
    expect(find.text('Bacaan ragu'), findsNothing);
    expect(find.text('Tidak dikenal di lembar ini'), findsNothing);
  });

  testWidgets('snackbar dengan aksi Lihat membuka panel', (tester) async {
    final t = _templat();
    final hasil = bacaanAwanKeHasilAsli(_jawab(), t)!;

    await pasang(
      tester,
      Builder(
        builder: (c) => Scaffold(
          appBar: AppBar(title: const Text('Lembar kerja')),
          body: Center(
            child: TextButton(
              key: const ValueKey('foto'),
              onPressed: () => ScaffoldMessenger.of(c).showSnackBar(
                SnackBar(
                  content: Text(
                    '18 isian terisi dari foto.\n'
                    '${AppLocalizations.of(c).lkAsliCatatanPemetaan(3)}',
                  ),
                  action: SnackBarAction(
                    label: AppLocalizations.of(c).lkCatatanLihat,
                    onPressed: () => tampilkanPanelCatatanPindai(
                      c,
                      ragu: susunBarisRaguPindai(t, hasil),
                      takTerpetakan: hasil.takTerpetakan,
                      peringatan: hasil.peringatan,
                    ),
                  ),
                ),
              ),
              child: const Text('Foto'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('foto')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));
    await potret(tester, 'catatan-2-snackbar-lihat');

    await tester.tap(find.text('Lihat'));
    await tester.pumpAndSettle();
    expect(find.byType(PanelCatatanPindai), findsOneWidget);
    expect(find.text('Keyakinan rendah'), findsOneWidget);
    await potret(tester, 'catatan-3-lembar-bawah');
  });
}
