import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/ocr_angka/pagar_tinta.dart';
import 'package:sidik_calibration/services/visual/rapikan_sel.dart';

/// Dokumen NYATA (cetakan formulir master SIDIK-FM-CAL-0504 Rev.3, kosong,
/// `test/assets/formulir/`, render dari berkas formulir bernomor lab) +
/// distorsi SINTETIS. Label = posisi garis yang ditemukan di formulir tanpa
/// distorsi (label agen, bukan label lab). Membuktikan struktur tabel dibaca
/// dari garis formulir sungguhan (garis tipis, tabel bersarang, teks cetak),
/// bukan hanya dari tabel gambar tes.
///
/// Batas: formulir KOSONG, tanpa tulisan tangan dan tanpa foto kamera. Tidak
/// membuktikan akurasi baca angka di foto lapangan.
void main() {
  final formulir = img.decodePng(
    File('test/assets/formulir/sidik-fm-cal-0504-rev3.png').readAsBytesSync(),
  )!;
  final template = WorksheetTemplate.fromJson(
    jsonDecode(
          File('test/assets/template-asli-oven-0504.json').readAsStringSync(),
        )
        as Map<String, dynamic>,
  );
  final w = formulir.width.toDouble(), h = formulir.height.toDouble();
  final perkiraan = <KotakPx>[
    for (final s in template.selAsli)
      (
        x: s.kotak!.x * w,
        y: s.kotak!.y * h,
        w: s.kotak!.w * w,
        h: s.kotak!.h * h,
      ),
  ];
  final tinggiSel =
      perkiraan.map((k) => k.h).reduce((a, b) => a + b) / perkiraan.length;

  // Lengkung kertas: makin ke bawah makin turun, sampai 38% tinggi sel di
  // dasar halaman, plus geser datar 2 px.
  double geser(double y) => 0.38 * tinggiSel * (y / h);
  img.Image lengkungkan(img.Image a) {
    final b = img.Image(width: a.width, height: a.height);
    img.fill(b, color: img.ColorRgb8(255, 255, 255));
    for (var y = 0; y < b.height; y++) {
      // Cari y asal: y = ya + geser(ya) (geser kecil & monoton → 3 iterasi).
      var ya = y.toDouble();
      for (var i = 0; i < 3; i++) {
        ya = y - geser(ya);
      }
      final sy = ya.round();
      if (sy < 0 || sy >= a.height) continue;
      for (var x = 0; x < b.width; x++) {
        final sx = x - 2;
        if (sx < 0) continue;
        b.setPixel(x, y, a.getPixel(sx, sy));
      }
    }
    return b;
  }

  late List<SelRapi> lurus;

  setUpAll(() {
    lurus = RapikanSel.rapikan(formulir, perkiraan);
  });

  test('garis formulir nyata ditemukan untuk sebagian besar sel tabel', () {
    final lengkap = lurus.where((r) => r.garis >= 3).length;
    // ignore: avoid_print
    print('0504 nyata: ${lurus.length} sel, $lengkap dengan >= 3 tepi garis');
    expect(lurus.length, template.selAsli.length);
    expect(lengkap / lurus.length, greaterThanOrEqualTo(0.9));
  });

  test(
    'sel formulir kosong: bagian dalam tanpa tinta (tidak terbaca "(" "l")',
    () {
      var bertinta = 0;
      for (final r in lurus) {
        final d = r.dalam;
        final p = img.copyCrop(
          formulir,
          x: d.x.round(),
          y: d.y.round(),
          width: math.max(1, d.w.round()),
          height: math.max(1, d.h.round()),
        );
        if (PagarTinta.adaTinta(PagarTinta.ukur(p))) bertinta++;
      }
      // ignore: avoid_print
      print(
        '0504 nyata: $bertinta dari ${lurus.length} potongan dalam bertinta',
      );
      expect(bertinta / lurus.length, lessThanOrEqualTo(0.05));
    },
  );

  test(
    'kertas melengkung: sel menempel garis yang bergeser, perkiraan tidak',
    () {
      final lengkung = lengkungkan(formulir);
      final hasil = RapikanSel.rapikan(lengkung, perkiraan);

      var tepat = 0, dinilai = 0;
      var galatPerkiraanMaks = 0.0;
      for (var k = 0; k < hasil.length; k++) {
        if (lurus[k].garis < 3) continue;
        dinilai++;
        final harapY = lurus[k].luar.y + geser(lurus[k].luar.y);
        final harapX = lurus[k].luar.x + 2;
        galatPerkiraanMaks = math.max(
          galatPerkiraanMaks,
          (perkiraan[k].y - harapY).abs(),
        );
        if ((hasil[k].luar.y - harapY).abs() <= 2.5 &&
            (hasil[k].luar.x - harapX).abs() <= 2.5) {
          tepat++;
        }
      }
      // ignore: avoid_print
      print(
        '0504 lengkung: $tepat/$dinilai sel tepat (<= 2,5 px); '
        'galat perkiraan maks ${galatPerkiraanMaks.toStringAsFixed(1)} px',
      );
      expect(galatPerkiraanMaks, greaterThan(tinggiSel * 0.25));
      expect(tepat / dinilai, greaterThanOrEqualTo(0.9));
    },
  );

  test('waktu merapikan seluruh sel 0504 di kanvas 3 px/pt (A4) terukur', () {
    // Kanvas perataan produksi: 612 x 792 pt x 3 = 1836 x 2376 px.
    final kanvas = img.copyResize(formulir, width: 1836, height: 2376);
    final kotak = [
      for (final s in template.selAsli)
        (
          x: s.kotak!.x * 1836,
          y: s.kotak!.y * 2376,
          w: s.kotak!.w * 1836,
          h: s.kotak!.h * 2376,
        ),
    ];
    final jam = Stopwatch()..start();
    final r = RapikanSel.rapikan(kanvas, kotak);
    jam.stop();
    // ignore: avoid_print
    print(
      'RapikanSel 0504 @3px/pt: ${jam.elapsedMilliseconds} ms '
      '(${r.length} sel, laptop, isolate tes)',
    );
    expect(r, hasLength(template.selAsli.length));
  });
}
