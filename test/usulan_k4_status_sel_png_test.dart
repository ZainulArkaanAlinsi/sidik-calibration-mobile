import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/core/theme/app_theme.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/widgets/status_sel_hasil_foto.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/ocr_angka/status_sel_baca.dart';
import 'package:sidik_calibration/services/status_sel_asli.dart';

/// PNG tampilan status per sel (K4) dari widget ASLI di `lib/`
/// ([StatusSelHasilFoto]).
///
/// - k4-1, k4-2: tampilan yang DISETUJUI pemilik 3 Des 2026 (dibuat ulang dari
///   widget asli untuk pembanding).
/// - k4-3, k4-4: USULAN penempatan, menunggu persetujuan: lembar bawah yang
///   terbuka sendiri saat cadangan grid, dan snackbar "Lihat status".
///
/// Menulis berkas hanya bila env `SIDIK_PNG_DIR` disetel:
///
///   SIDIK_PNG_DIR=C:/Users/USER/sidik-dokumentasi/2026-12-03/kamera/png \
///     flutter test test/usulan_k4_status_sel_png_test.dart
///
/// BUKAN golden pembanding. Data contoh, bukan foto pelanggan, bukan bukti
/// akurasi OCR.
void main() {
  final folder = Platform.environment['SIDIK_PNG_DIR'];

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

  final kunciRepaint = GlobalKey();

  Future<void> pasang(
    WidgetTester tester,
    Widget home, {
    Size ukuran = const Size(390, 760),
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = ukuran;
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

  testWidgets('PNG K4-1: status per sel di tabel hasil foto', (tester) async {
    await pasang(
      tester,
      Scaffold(
        body: SafeArea(
          child: Builder(
            builder: (c) => StatusSelHasilFoto(
              kelompok: [_kelompokContoh(AppLocalizations.of(c), false)],
              geometriCadangan: false,
            ),
          ),
        ),
      ),
    );
    await potret(tester, 'k4-1-status-per-sel-terang');
  });

  testWidgets('PNG K4-2: halaman diratakan dari garis tabel (cadangan)', (
    tester,
  ) async {
    await pasang(
      tester,
      Scaffold(
        body: SafeArea(
          child: Builder(
            builder: (c) => StatusSelHasilFoto(
              kelompok: [_kelompokContoh(AppLocalizations.of(c), true)],
              geometriCadangan: true,
            ),
          ),
        ),
      ),
    );
    await potret(tester, 'k4-2-status-per-sel-cadangan-grid-terang');
  });

  testWidgets('PNG K4-3 (usulan): lembar bawah terbuka sendiri saat '
      'cadangan grid, data templat pH 0509', (tester) async {
    final template = WorksheetTemplate.fromJson(
      jsonDecode(
            File(
              'test/assets/template-asli-ph_meter-0509.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>,
    );
    final hasil = _hasilContoh(template);

    await pasang(
      tester,
      Builder(
        builder: (c) => Scaffold(
          appBar: AppBar(title: const Text('Lembar kerja')),
          body: Center(
            child: TextButton(
              onPressed: () => tampilkanStatusSelHasilFoto(
                c,
                kelompok: susunKelompokStatusSel(
                  l10n: AppLocalizations.of(c),
                  template: template,
                  hasil: hasil,
                  status: statusSelDariHasilBaca(hasil),
                ),
                geometriCadangan: hasil.geometriDariGrid,
              ),
              key: const ValueKey('buka'),
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      ukuran: const Size(390, 844),
    );
    await tester.tap(find.byKey(const ValueKey('buka')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('status-sel-cadangan-grid')),
      findsOneWidget,
    );

    await potret(tester, 'k4-3-lembar-bawah-cadangan');
  });

  testWidgets('PNG K4-4 (usulan): snackbar sesudah foto dengan tombol '
      '"Lihat status"', (tester) async {
    await pasang(
      tester,
      Builder(
        builder: (c) => Scaffold(
          appBar: AppBar(title: const Text('Lembar kerja')),
          body: Center(
            child: TextButton(
              onPressed: () {
                final l10n = AppLocalizations.of(c);
                ScaffoldMessenger.of(c).showSnackBar(
                  SnackBar(
                    content: Text(l10n.lkAsliTerisi(18)),
                    action: SnackBarAction(
                      label: l10n.lkAsliStatusLihat,
                      onPressed: () {},
                    ),
                  ),
                );
              },
              key: const ValueKey('buka'),
              child: const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      ukuran: const Size(390, 844),
    );
    await tester.tap(find.byKey(const ValueKey('buka')));
    await tester.pumpAndSettle();
    expect(find.text('Lihat status'), findsOneWidget);

    await potret(tester, 'k4-4-snackbar-lihat-status');
  });
}

/// Satu titik contoh seperti PNG yang disetujui (Before adjustment, 4,00).
KelompokStatusSel _kelompokContoh(AppLocalizations l10n, bool cadangan) {
  HasilStatusSel s(String? teks, {bool coret = false, bool gagal = false}) =>
      putuskanStatusSelBaca(
        teks: teks,
        keyakinan: 0.95,
        didalamKotak: true,
        dicoret: coret,
        gagalDibaca: gagal,
        geometriCadangan: cadangan,
      );
  BarisStatusSel b(String label, String? teks, HasilStatusSel st) => (
    label: label,
    teks:
        st.status == StatusSelBaca.extracted ||
            st.status == StatusSelBaca.needsValidation
        ? teks
        : null,
    status: st,
  );

  return (
    judul: l10n.lkAsliStatusJudul('Before adjustment', '4,00'),
    baris: [
      b(l10n.lkAsliStatusUlang(1), '4,01', s('4,01')),
      b(l10n.lkAsliStatusUlang(2), '4,02', s('4,02')),
      b(l10n.lkAsliStatusUlang(3), null, s(null, coret: true)),
      b(l10n.lkAsliStatusUlang(4), '4,O1', s('4,O1')),
      b(l10n.lkAsliStatusUlang(5), null, s(null, gagal: true)),
      b('Suhu', null, s(null)),
    ],
  );
}

/// Hasil baca contoh lewat cadangan grid untuk titik pertama templat pH.
HasilBacaAsli _hasilContoh(WorksheetTemplate template) {
  const teks = {
    'sebelum_adjustment|1|1|pembacaan': '4,01',
    'sebelum_adjustment|1|2|pembacaan': '4,02',
    'sebelum_adjustment|1|4|pembacaan': '4,O1',
    'sebelum_adjustment|1|5|pembacaan': '4,00',
    'sebelum_adjustment|1|1|suhu': '25,1',
    'sebelum_adjustment|1|2|suhu': '25,1',
  };
  const coret = {'sebelum_adjustment|1|3|pembacaan'};
  const gagal = {'sebelum_adjustment|1|3|suhu'};

  return HasilBacaAsli(
    kodeTerbaca: 'SIDIK-FM-CAL-0509',
    sel: [
      for (final s in template.selAsli)
        if (s.tabelId == 'sebelum_adjustment' && s.barisKe == 1)
          (
            sel: s,
            bacaan: (teks: teks[s.kunci], keyakinan: 0.95, didalamKotak: true),
          ),
    ],
    gagalDibaca: {...coret, ...gagal},
    dicoret: coret,
    geometriDariGrid: true,
  );
}
