import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:sidik_calibration/services/ocr_angka/pagar_tinta.dart';
import 'package:sidik_calibration/services/visual/rapikan_sel.dart';

/// Fixture SINTETIS berlabel (label agen, bukan label lab): tabel 6 baris x 5
/// kolom di kanvas kertas, dengan kertas "melengkung" — garis mendatar turun
/// makin jauh ke bawah tabel (sampai 40% tinggi sel) dan garis tegak bergeser
/// ke kanan. Kotak PERKIRAAN = tabel lurus tanpa lengkung (yang dulu dipotong
/// apa adanya). Harapan: kotak hasil rapikan menempel garis sebenarnya.
void main() {
  const x0 = 60.0, y0 = 80.0, lebar = 90.0, tinggi = 40.0;
  const baris = 6, kolom = 5;

  // Geseran sebenarnya garis ke-i (mendatar) dan ke-j (tegak).
  double geserY(int i) => 16.0 * i / baris; // sampai 16 px (40% sel)
  double geserX(int j) => 3.0 * j / kolom;

  double garisY(int i) => y0 + i * tinggi + geserY(i);
  double garisX(int j) => x0 + j * lebar + geserX(j);

  img.Image kanvas({bool tulisan = true, bool keluarKotak = false}) {
    final c = img.Image(width: 640, height: 460);
    img.fill(c, color: img.ColorRgb8(236, 234, 228));
    final garis = img.ColorRgb8(40, 40, 45);
    for (var i = 0; i <= baris; i++) {
      img.drawLine(
        c,
        x1: garisX(0).round(),
        y1: garisY(i).round(),
        x2: garisX(kolom).round(),
        y2: garisY(i).round(),
        color: garis,
        thickness: 2,
      );
    }
    for (var j = 0; j <= kolom; j++) {
      img.drawLine(
        c,
        x1: garisX(j).round(),
        y1: garisY(0).round(),
        x2: garisX(j).round(),
        y2: garisY(baris).round(),
        color: garis,
        thickness: 2,
      );
    }
    if (tulisan) {
      // "Angka" tulisan tangan: goresan tebal di sel (1..2) dan tangkai angka
      // 1 tegak di sel (3..1) — bukan garis tabel.
      final tinta = img.ColorRgb8(30, 40, 120);
      img.drawLine(
        c,
        x1: (garisX(2) + 20).round(),
        y1: (garisY(1) + 12).round(),
        x2: (garisX(2) + 60).round(),
        y2: (garisY(1) + 28).round(),
        color: tinta,
        thickness: 3,
      );
      img.drawLine(
        c,
        x1: (garisX(1) + 45).round(),
        y1: (garisY(3) + 8).round(),
        x2: (garisX(1) + 45).round(),
        y2: (garisY(3) + 32).round(),
        color: tinta,
        thickness: 3,
      );
      if (keluarKotak) {
        // Tulisan yang melewati garis bawah sel (0..4) sampai ke sel bawahnya.
        img.drawLine(
          c,
          x1: (garisX(4) + 20).round(),
          y1: (garisY(0) + 20).round(),
          x2: (garisX(4) + 70).round(),
          y2: (garisY(1) + 14).round(),
          color: tinta,
          thickness: 3,
        );
      }
    }

    return c;
  }

  final perkiraan = <KotakPx>[
    for (var i = 0; i < baris; i++)
      for (var j = 0; j < kolom; j++)
        (x: x0 + j * lebar, y: y0 + i * tinggi, w: lebar, h: tinggi),
  ];

  test('tepi tiap sel menempel garis sebenarnya (toleransi 2 px)', () {
    final hasil = RapikanSel.rapikan(kanvas(), perkiraan);
    expect(hasil, hasLength(perkiraan.length));

    var maksGalatPerkiraan = 0.0;
    for (var i = 0; i < baris; i++) {
      for (var j = 0; j < kolom; j++) {
        final r = hasil[i * kolom + j];
        expect(r.garis, 4, reason: 'sel $i,$j: empat garis ditemukan');
        expect(r.luar.y, closeTo(garisY(i), 2), reason: 'atas $i,$j');
        expect(
          r.luar.y + r.luar.h,
          closeTo(garisY(i + 1), 2),
          reason: 'bawah $i,$j',
        );
        expect(r.luar.x, closeTo(garisX(j), 2), reason: 'kiri $i,$j');
        expect(
          r.luar.x + r.luar.w,
          closeTo(garisX(j + 1), 2),
          reason: 'kanan $i,$j',
        );
        maksGalatPerkiraan = math.max(
          maksGalatPerkiraan,
          (perkiraan[i * kolom + j].y - garisY(i)).abs(),
        );
      }
    }
    // Bukti fixture: perkiraan memang meleset jauh (>= 13 px di baris bawah).
    expect(maksGalatPerkiraan, greaterThan(13));
  });

  test('bagian dalam tidak memuat garis tepi (sumber "(" dan "l")', () {
    final c = kanvas(tulisan: false);
    final hasil = RapikanSel.rapikan(c, perkiraan);
    for (final r in hasil) {
      final d = r.dalam;
      final potong = img.copyCrop(
        c,
        x: d.x.round(),
        y: d.y.round(),
        width: d.w.round(),
        height: d.h.round(),
      );
      // Sel tanpa tulisan setelah dirapikan = tanpa tinta sama sekali.
      expect(
        PagarTinta.adaTinta(PagarTinta.ukur(potong)),
        isFalse,
        reason: 'sel kosong ${hasil.indexOf(r)} masih memuat garis',
      );
    }
  });

  test('tangkai angka 1 dan tulisan keluar kotak tidak dikira garis tabel', () {
    final hasil = RapikanSel.rapikan(kanvas(keluarKotak: true), perkiraan);
    // Sel (3,1) memuat tangkai tegak; sel (0,4) tulisan menembus garis bawah.
    final s31 = hasil[3 * kolom + 1];
    expect(s31.luar.x, closeTo(garisX(1), 2));
    expect(s31.luar.x + s31.luar.w, closeTo(garisX(2), 2));
    final s04 = hasil[0 * kolom + 4];
    expect(s04.luar.y + s04.luar.h, closeTo(garisY(1), 2));
  });

  test('tanpa garis (kertas polos): kotak perkiraan dipakai, garis = 0', () {
    final polos = img.Image(width: 640, height: 460);
    img.fill(polos, color: img.ColorRgb8(236, 234, 228));
    final hasil = RapikanSel.rapikan(polos, perkiraan);
    for (var k = 0; k < hasil.length; k++) {
      expect(hasil[k].garis, 0);
      expect(hasil[k].luar.y, closeTo(perkiraan[k].y, 0.01));
      expect(hasil[k].luar.x, closeTo(perkiraan[k].x, 0.01));
    }
  });

  test('daftar kosong = hasil kosong', () {
    expect(RapikanSel.rapikan(kanvas(), const []), isEmpty);
  });
}
