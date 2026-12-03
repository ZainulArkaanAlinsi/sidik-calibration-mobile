import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/core/theme/app_theme.dart';
import 'package:sidik_calibration/core/theme/palet_lab.dart';
import 'package:sidik_calibration/services/ocr_angka/status_sel_baca.dart';

/// PNG USULAN tampilan status per sel (K4) untuk persetujuan pemilik.
///
/// Widget di berkas ini HANYA ada di tes: tidak ada layar aplikasi yang
/// berubah. Statusnya dihitung lewat [putuskanStatusSelBaca] yang sungguhan,
/// dari data contoh (bukan foto pelanggan, bukan bukti akurasi OCR).
///
/// Menulis berkas hanya bila env `SIDIK_PNG_DIR` disetel:
///
///   SIDIK_PNG_DIR=C:/Users/USER/sidik-dokumentasi/2026-12-03/kamera/png \
///     flutter test test/usulan_k4_status_sel_png_test.dart
///
/// BUKAN golden pembanding. Yang menilai manusia.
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

  Future<void> potret(WidgetTester tester, Widget isi, String nama) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 760);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      RepaintBoundary(
        key: kunciRepaint,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: Scaffold(body: SafeArea(child: isi)),
        ),
      ),
    );
    await tester.pumpAndSettle();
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
    await potret(
      tester,
      const _UsulanStatusSel(geometriCadangan: false),
      'k4-1-status-per-sel-terang',
    );
  });

  testWidgets('PNG K4-2: halaman diratakan dari garis tabel (cadangan)', (
    tester,
  ) async {
    await potret(
      tester,
      const _UsulanStatusSel(geometriCadangan: true),
      'k4-2-status-per-sel-cadangan-grid-terang',
    );
  });
}

/// Contoh satu baris titik ukur pH 4,00 (lima pengulangan) + suhu.
List<({String label, String? teks, HasilStatusSel status})> _contoh(
  bool cadangan,
) {
  HasilStatusSel s(
    String? teks, {
    double? yakin = 0.95,
    bool coret = false,
    bool gagal = false,
  }) => putuskanStatusSelBaca(
    teks: teks,
    keyakinan: yakin,
    didalamKotak: true,
    dicoret: coret,
    gagalDibaca: gagal,
    geometriCadangan: cadangan,
  );

  return [
    (label: 'Ulang 1', teks: '4,01', status: s('4,01')),
    (label: 'Ulang 2', teks: '4,02', status: s('4,02')),
    (label: 'Ulang 3', teks: null, status: s(null, coret: true)),
    (label: 'Ulang 4', teks: '4,O1', status: s('4,O1')),
    (label: 'Ulang 5', teks: null, status: s(null, gagal: true)),
    (label: 'Suhu', teks: null, status: s(null)),
  ];
}

String _namaStatus(StatusSelBaca s) => switch (s) {
  StatusSelBaca.extracted => 'Terbaca',
  StatusSelBaca.needsValidation => 'Perlu dicek',
  StatusSelBaca.lowConfidence => 'Tak terbaca',
  StatusSelBaca.notFound => 'Kosong',
};

String _namaAlasan(AlasanStatusSel a) => switch (a) {
  AlasanStatusSel.tidakAdaTulisan => 'tidak ada tulisan',
  AlasanStatusSel.coretan => 'dicoret',
  AlasanStatusSel.tintaTanpaBacaan => 'ada tinta, tidak terbaca',
  AlasanStatusSel.keyakinanRendah => 'keyakinan rendah',
  AlasanStatusSel.bukanAngka => 'bukan angka',
  AlasanStatusSel.diLuarKotak => 'keluar kotak',
  AlasanStatusSel.formatTidakCocok => 'desimal tidak sesuai',
  AlasanStatusSel.diLuarPita => 'di luar rentang',
  AlasanStatusSel.aturanFormulir => 'aturan formulir',
  AlasanStatusSel.geometriCadangan => 'letak dari garis tabel',
};

({Color latar, Color tepi}) _warna(StatusSelBaca s) => switch (s) {
  // Bacaan tangan tidak pernah hijau: "terbaca" tetap usulan kuning.
  StatusSelBaca.extracted => (latar: PaletLab.kuning, tepi: PaletLab.kuning),
  StatusSelBaca.needsValidation => (
    latar: PaletLab.kuningTipis,
    tepi: PaletLab.kuningTinta,
  ),
  StatusSelBaca.lowConfidence => (
    latar: PaletLab.kabutGagal,
    tepi: PaletLab.koralBatang,
  ),
  StatusSelBaca.notFound => (latar: PaletLab.kertas, tepi: PaletLab.garisTegas),
};

class _UsulanStatusSel extends StatelessWidget {
  const _UsulanStatusSel({required this.geometriCadangan});

  final bool geometriCadangan;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final baris = _contoh(geometriCadangan);
    const tinta = TextStyle(color: PaletLab.tinta, fontFamily: 'Inter');

    return Container(
      color: PaletLab.latar,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hasil foto: Before adjustment, titik 4,00',
            style: (teks.titleMedium ?? tinta).merge(tinta),
          ),
          const SizedBox(height: 4),
          Text(
            'Semua angka dari foto adalah usulan. Ketuk sel untuk '
            'mengonfirmasi atau mengetik.',
            style: (teks.bodySmall ?? tinta).merge(
              tinta.copyWith(color: PaletLab.tinta2),
            ),
          ),
          if (geometriCadangan) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PaletLab.kuningTipis,
                border: Border.all(color: PaletLab.kuningTinta),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: PaletLab.kuningTinta,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tulisan cetak formulir kurang terbaca. Letak sel '
                      'diambil dari garis tabel, jadi semua angka perlu '
                      'dicek satu per satu.',
                      style: (teks.bodySmall ?? tinta).merge(tinta),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: PaletLab.kertas,
              border: Border.all(color: PaletLab.garisTegas),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                for (var i = 0; i < baris.length; i++)
                  _BarisSel(
                    label: baris[i].label,
                    teks: baris[i].teks,
                    status: baris[i].status,
                    garisAtas: i > 0,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final s in StatusSelBaca.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _warna(s).latar,
                        border: Border.all(color: _warna(s).tepi, width: 1.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _namaStatus(s),
                      style: (teks.bodySmall ?? tinta).merge(tinta),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarisSel extends StatelessWidget {
  const _BarisSel({
    required this.label,
    required this.teks,
    required this.status,
    required this.garisAtas,
  });

  final String label;
  final String? teks;
  final HasilStatusSel status;
  final bool garisAtas;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const tinta = TextStyle(color: PaletLab.tinta, fontFamily: 'Inter');
    final w = _warna(status.status);
    final alasan = status.alasan.map(_namaAlasan).join(', ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: garisAtas
            ? const Border(top: BorderSide(color: PaletLab.garisHalus))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(label, style: (t.bodyMedium ?? tinta).merge(tinta)),
          ),
          Container(
            width: 84,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: w.latar,
              border: Border.all(color: w.tepi, width: 1.5),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              teks ?? '',
              style: (t.titleMedium ?? tinta).merge(
                tinta.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _namaStatus(status.status),
                  style: (t.bodyMedium ?? tinta).merge(
                    tinta.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (alasan.isNotEmpty)
                  Text(
                    alasan,
                    style: (t.bodySmall ?? tinta).merge(
                      tinta.copyWith(color: PaletLab.tinta2),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
