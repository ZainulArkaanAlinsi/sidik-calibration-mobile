import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/ocr_angka/deteksi_grid_tanpa_templat.dart';
import 'package:sidik_calibration/services/ocr_angka/geometri_dari_grid.dart';

/// Gambar SINTETIS saja: membuktikan logika pencocokan pola garis ke kotak sel
/// templat, BUKAN mutu di foto lab asli (belum terukur).
void main() {
  const halaman = (w: 500.0, h: 300.0);

  // Halaman (pt) → foto (px): skala 2, miring 1,5 derajat, geser.
  ({double x, double y}) proyeksi(double x, double y) {
    const r = 1.5 * math.pi / 180;
    final c = math.cos(r) * 2, s = math.sin(r) * 2;

    return (x: x * c - y * s + 60, y: x * s + y * c + 50);
  }

  /// Sel templat dari batas kolom [xs] dan baris [ys] (point).
  List<SelTemplateAsli> selDari(List<double> xs, List<double> ys) => [
    for (var a = 0; a + 1 < ys.length; a++)
      for (var b = 0; b + 1 < xs.length; b++)
        SelTemplateAsli(
          kunci: 't|${a + 1}|${b + 1}|v',
          tabelId: 't',
          barisKe: a + 1,
          repeatNo: b + 1,
          fieldId: 'v',
          kotak: KotakSel(
            x: xs[b] / halaman.w,
            y: ys[a] / halaman.h,
            w: (xs[b + 1] - xs[b]) / halaman.w,
            h: (ys[a + 1] - ys[a]) / halaman.h,
          ),
        ),
  ];

  /// Foto: garis tegak di [xs] dan mendatar di [ys] (point), membentang dari
  /// batas terkecil sampai terbesar.
  img.Image foto(List<double> xs, List<double> ys) {
    final im = img.Image(width: 1100, height: 720);
    img.fill(im, color: img.ColorRgb8(250, 250, 250));
    final hitam = img.ColorRgb8(20, 20, 20);
    void garis(double xa, double ya, double xb, double yb) {
      final a = proyeksi(xa, ya), b = proyeksi(xb, yb);
      img.drawLine(
        im,
        x1: a.x.round(),
        y1: a.y.round(),
        x2: b.x.round(),
        y2: b.y.round(),
        color: hitam,
        thickness: 2,
      );
    }

    final x0 = xs.reduce(math.min), x1 = xs.reduce(math.max);
    final y0 = ys.reduce(math.min), y1 = ys.reduce(math.max);
    for (final x in xs) {
      garis(x, y0, x, y1);
    }
    for (final y in ys) {
      garis(x0, y, x1, y);
    }

    return im;
  }

  /// Tulisan cetak di tempatnya: titik templat (point) dan posisinya di foto.
  ({({double x, double y}) template, ({double x, double y}) foto}) kata(
    double x,
    double y,
  ) => (template: (x: x, y: y), foto: proyeksi(x, y));

  /// Dua tulisan cetak di luar tabel (pojok kiri-atas dan kanan-bawah).
  final duaKata = [kata(40, 20), kata(470, 285)];

  const kolomTemplat = [200.0, 262.0, 330.0, 388.0, 460.0];
  const barisTemplat = [100.0, 128.0, 158.0, 186.0, 216.0, 260.0];

  test('kotak sel templat ditemukan di antara garis lain (kolom label, '
      'baris judul); homografi memetakan pusat sel ke tempatnya', () {
    final grid = DeteksiGridTanpaTemplat.cari(
      foto([80, ...kolomTemplat], [60, ...barisTemplat]),
    );
    expect(grid, isNotNull);

    final peta = GeometriDariGrid.petakan(
      grid: grid!,
      sel: selDari(kolomTemplat, barisTemplat),
      halamanPt: halaman,
      jangkar: duaKata,
    );
    expect(peta, isNotNull);
    expect(peta!.jumlahTitik, kolomTemplat.length * barisTemplat.length);

    for (final (x, y) in [(231.0, 114.0), (424.0, 238.0), (296.0, 172.0)]) {
      final p = peta.templateKeFoto.terapkan((x: x, y: y))!;
      final benar = proyeksi(x, y);
      expect((p.x - benar.x).abs(), lessThan(3));
      expect((p.y - benar.y).abs(), lessThan(3));
    }
  });

  test('satu batas templat tanpa garis di foto: menolak, tidak menebak', () {
    final grid = DeteksiGridTanpaTemplat.cari(
      foto([80, 200, 262, 388, 460], [60, ...barisTemplat]),
    );
    expect(grid, isNotNull);

    expect(
      GeometriDariGrid.petakan(
        grid: grid!,
        sel: selDari(kolomTemplat, barisTemplat),
        halamanPt: halaman,
        jangkar: duaKata,
      ),
      isNull,
    );
  });

  test('kolom berjarak seragam yang bisa digeser: lebih dari satu '
      'penempatan cocok, jadi menolak', () {
    const kolom = [150.0, 250.0, 350.0];
    final grid = DeteksiGridTanpaTemplat.cari(
      foto([50, ...kolom, 450], [60, ...barisTemplat]),
    );
    expect(grid, isNotNull);

    expect(
      GeometriDariGrid.petakan(
        grid: grid!,
        sel: selDari(kolom, barisTemplat),
        halamanPt: halaman,
      ),
      isNull,
    );
  });

  test('kontrol: kolom seragam yang sama TANPA garis pengapit diterima', () {
    const kolom = [150.0, 250.0, 350.0];
    final grid = DeteksiGridTanpaTemplat.cari(
      foto(kolom, [60, ...barisTemplat]),
    );

    expect(
      GeometriDariGrid.petakan(
        grid: grid!,
        sel: selDari(kolom, barisTemplat),
        halamanPt: halaman,
        jangkar: duaKata,
      ),
      isNotNull,
    );
  });

  test('satu-satunya penempatan yang cocok TANPA tulisan cetak pendukung: '
      'menolak', () {
    final grid = DeteksiGridTanpaTemplat.cari(
      foto([80, ...kolomTemplat], [60, ...barisTemplat]),
    )!;

    for (final jangkar in [
      const <
        ({({double x, double y}) template, ({double x, double y}) foto})
      >[],
      [kata(40, 20)],
    ]) {
      expect(
        GeometriDariGrid.petakan(
          grid: grid,
          sel: selDari(kolomTemplat, barisTemplat),
          halamanPt: halaman,
          jangkar: jangkar,
        ),
        isNull,
      );
    }
  });

  // Temuan peninjau PR #268 #1: garis bawah tabel hilang + baris judul
  // setinggi baris isi. Satu-satunya penempatan yang cocok tergeser SATU
  // BARIS (baris judul dianggap baris pertama). Dulu diterima diam-diam.
  test('garis bawah hilang + baris judul setinggi baris isi: penempatan '
      'tergeser satu baris DITOLAK walau tulisan cetak ada di tempatnya', () {
    const barisSeragam = [100.0, 130.0, 160.0, 190.0, 220.0];
    final grid = DeteksiGridTanpaTemplat.cari(
      foto([80, ...kolomTemplat], [70, 100, 130, 160, 190]),
    )!;

    expect(
      GeometriDariGrid.petakan(
        grid: grid,
        sel: selDari(kolomTemplat, barisSeragam),
        halamanPt: halaman,
        jangkar: duaKata,
      ),
      isNull,
    );
  });

  test('foto terbalik 180 derajat: garis tetap urut naik, tulisan cetak '
      'tidak mendukung, menolak', () {
    final tegak = foto([80, ...kolomTemplat], [60, ...barisTemplat]);
    final terbalik = img.copyRotate(tegak, angle: 180);
    final grid = DeteksiGridTanpaTemplat.cari(terbalik);
    expect(grid, isNotNull);

    // Tulisan cetak di posisinya pada foto TERBALIK.
    ({({double x, double y}) template, ({double x, double y}) foto}) kataBalik(
      double x,
      double y,
    ) {
      final p = proyeksi(x, y);
      return (
        template: (x: x, y: y),
        foto: (x: tegak.width - 1 - p.x, y: tegak.height - 1 - p.y),
      );
    }

    expect(
      GeometriDariGrid.petakan(
        grid: grid!,
        sel: selDari(kolomTemplat, barisTemplat),
        halamanPt: halaman,
        jangkar: [kataBalik(40, 20), kataBalik(470, 285), kataBalik(250, 30)],
      ),
      isNull,
    );
  });

  group('penempatan ganda dipilih HANYA dengan dukungan tulisan cetak', () {
    const kolom = [150.0, 250.0, 350.0];
    late final grid = DeteksiGridTanpaTemplat.cari(
      foto([50, ...kolom, 450], [60, ...barisTemplat]),
    )!;

    test('dua kata di tempatnya: penempatan yang benar dipilih', () {
      final peta = GeometriDariGrid.petakan(
        grid: grid,
        sel: selDari(kolom, barisTemplat),
        halamanPt: halaman,
        jangkar: [kata(40, 20), kata(470, 285)],
      );
      expect(peta, isNotNull);

      final p = peta!.templateKeFoto.terapkan((x: 200, y: 172))!;
      final benar = proyeksi(200, 172);
      expect((p.x - benar.x).abs(), lessThan(3));
      expect((p.y - benar.y).abs(), lessThan(3));
    });

    test('satu kata saja: dukungan kurang, menolak', () {
      expect(
        GeometriDariGrid.petakan(
          grid: grid,
          sel: selDari(kolom, barisTemplat),
          halamanPt: halaman,
          jangkar: [kata(40, 20)],
        ),
        isNull,
      );
    });

    test('kata yang tidak cocok dengan penempatan mana pun: menolak', () {
      expect(
        GeometriDariGrid.petakan(
          grid: grid,
          sel: selDari(kolom, barisTemplat),
          halamanPt: halaman,
          jangkar: [
            (template: (x: 40.0, y: 20.0), foto: proyeksi(40, 140)),
            (template: (x: 470.0, y: 285.0), foto: proyeksi(300, 285)),
          ],
        ),
        isNull,
      );
    });
  });

  test('sel tanpa kotak: menolak', () {
    final grid = DeteksiGridTanpaTemplat.cari(
      foto(kolomTemplat, barisTemplat),
    )!;

    expect(
      GeometriDariGrid.petakan(
        grid: grid,
        sel: [
          ...selDari(kolomTemplat, barisTemplat),
          const SelTemplateAsli(
            kunci: 'x',
            tabelId: 't',
            barisKe: 9,
            repeatNo: 1,
            fieldId: 'v',
          ),
        ],
        halamanPt: halaman,
      ),
      isNull,
    );
  });
}
