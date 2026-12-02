import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/services/ocr_angka/deteksi_grid_tanpa_templat.dart';

/// Gambar SINTETIS saja: garis tabel hitam di kertas putih, kadang miring.
/// Tes ini membuktikan logika pencarian garis dan pemetaan koordinat, BUKAN
/// mutu di foto lab asli (belum terukur; belum ada foto berlabel).
void main() {
  // Grid: garis mendatar di v = 100 + 100*i (i = 0..baris), tegak di
  // u = 100 + 200*j (j = 0..kolom), pada kerangka yang diputar [derajat].
  const v0 = 100.0, dv = 100.0, u0 = 100.0, du = 200.0;

  ({double x, double y}) kePixel(
    double u,
    double v,
    double derajat, {
    double skala = 1,
  }) {
    final r = derajat * math.pi / 180;
    final c = math.cos(r), s = math.sin(r);

    return (x: (u * c - v * s + 40) * skala, y: (v * c + u * s + 40) * skala);
  }

  img.Image gambar({
    int baris = 4,
    int kolom = 3,
    double derajat = 0,
    int lebar = 1000,
    int tinggi = 800,
    double skala = 1,
    int tinta = 0,
    int kertas = 255,
    bool teks = false,
    bool garisMendatar = true,
    bool garisTegak = true,
  }) {
    final im = img.Image(
      width: (lebar * skala).round(),
      height: (tinggi * skala).round(),
    );
    img.fill(im, color: img.ColorRgb8(kertas, kertas, kertas));
    final warna = img.ColorRgb8(tinta, tinta, tinta);
    final tebal = math.max(2, (2 * skala).round());

    void garis(double ua, double va, double ub, double vb) {
      final a = kePixel(ua, va, derajat, skala: skala);
      final b = kePixel(ub, vb, derajat, skala: skala);
      img.drawLine(
        im,
        x1: a.x.round(),
        y1: a.y.round(),
        x2: b.x.round(),
        y2: b.y.round(),
        color: warna,
        thickness: tebal,
      );
    }

    final uAkhir = u0 + du * kolom, vAkhir = v0 + dv * baris;
    if (garisMendatar) {
      for (var i = 0; i <= baris; i++) {
        garis(u0, v0 + dv * i, uAkhir, v0 + dv * i);
      }
    }
    if (garisTegak) {
      for (var j = 0; j <= kolom; j++) {
        garis(u0 + du * j, v0, u0 + du * j, vAkhir);
      }
    }
    if (teks) {
      // Blok kecil seukuran angka tulisan tangan di dalam sel.
      for (var i = 0; i < baris; i++) {
        for (var j = 0; j < kolom; j++) {
          final p = kePixel(
            u0 + du * j + 60,
            v0 + dv * i + 30,
            derajat,
            skala: skala,
          );
          img.fillRect(
            im,
            x1: p.x.round(),
            y1: p.y.round(),
            x2: p.x.round() + (50 * skala).round(),
            y2: p.y.round() + (34 * skala).round(),
            color: warna,
          );
        }
      }
    }

    return im;
  }

  void titikCocok(
    HasilGridTanpaTemplat h,
    int gMendatar,
    int gTegak,
    double derajat, {
    double skala = 1,
    double toleransi = 3,
  }) {
    final ada = h.titik(gMendatar, gTegak);
    final harus = kePixel(
      u0 + du * gTegak,
      v0 + dv * gMendatar,
      derajat,
      skala: skala,
    );

    expect(
      (ada.x - harus.x).abs(),
      lessThanOrEqualTo(toleransi * skala),
      reason: 'x titik($gMendatar,$gTegak): ${ada.x} vs ${harus.x}',
    );
    expect(
      (ada.y - harus.y).abs(),
      lessThanOrEqualTo(toleransi * skala),
      reason: 'y titik($gMendatar,$gTegak): ${ada.y} vs ${harus.y}',
    );
  }

  group('grid tegak', () {
    test('menemukan jumlah baris dan kolom, sudut nol', () {
      final h = DeteksiGridTanpaTemplat.cari(gambar());

      expect(h, isNotNull);
      expect(h!.baris, 4);
      expect(h.kolom, 3);
      expect(h.jumlahGarisMendatar, 5);
      expect(h.jumlahGarisTegak, 4);
      expect(h.sudutDerajat.abs(), lessThanOrEqualTo(0.2));
    });

    test('semua titik potong jatuh di tempatnya (toleransi 3 px)', () {
      final h = DeteksiGridTanpaTemplat.cari(gambar())!;

      for (var i = 0; i <= 4; i++) {
        for (var j = 0; j <= 3; j++) {
          titikCocok(h, i, j, 0);
        }
      }
    });

    test('pojokSel: empat pojok searah jarum jam dari kiri-atas', () {
      final h = DeteksiGridTanpaTemplat.cari(gambar())!;
      final p = h.pojokSel(1, 2);

      expect(p, hasLength(4));
      expect(p[0].x, closeTo(u0 + du * 2 + 40, 3));
      expect(p[0].y, closeTo(v0 + dv + 40, 3));
      expect(p[1].x - p[0].x, closeTo(du, 4), reason: 'lebar sel');
      expect(p[2].y - p[1].y, closeTo(dv, 4), reason: 'tinggi sel');
      expect(p[3].x, closeTo(p[0].x, 4));
      expect(p[3].y, closeTo(p[2].y, 4));
    });

    test('tulisan tangan di dalam sel tidak menambah garis', () {
      final h = DeteksiGridTanpaTemplat.cari(gambar(teks: true))!;

      expect(h.baris, 4);
      expect(h.kolom, 3);
      titikCocok(h, 0, 0, 0);
      titikCocok(h, 4, 3, 0);
    });

    test('baris tulisan padat di luar tabel bukan garis', () {
      final foto = gambar();
      // Dua baris judul: pita gelap tebal (10 dan 14 px) selebar 600 px.
      img.fillRect(
        foto,
        x1: 150,
        y1: 20,
        x2: 750,
        y2: 30,
        color: img.ColorRgb8(0, 0, 0),
      );
      img.fillRect(
        foto,
        x1: 150,
        y1: 650,
        x2: 750,
        y2: 664,
        color: img.ColorRgb8(0, 0, 0),
      );

      final h = DeteksiGridTanpaTemplat.cari(foto)!;

      expect(h.baris, 4);
      expect(h.kolom, 3);
    });

    test('ukuran grid lain: 2 baris, 5 kolom', () {
      final h = DeteksiGridTanpaTemplat.cari(
        gambar(baris: 2, kolom: 5, lebar: 1300),
      )!;

      expect(h.baris, 2);
      expect(h.kolom, 5);
    });
  });

  group('kertas miring', () {
    for (final d in [-3.0, -1.5, 1.0, 2.0, 3.5]) {
      test('$d derajat: sudut ditemukan dan titik dipetakan ke foto asli', () {
        final h = DeteksiGridTanpaTemplat.cari(gambar(derajat: d, teks: true));

        expect(h, isNotNull);
        expect(h!.sudutDerajat, closeTo(d, 0.4));
        expect(h.baris, 4);
        expect(h.kolom, 3);
        for (var i = 0; i <= 4; i += 2) {
          for (var j = 0; j <= 3; j += 3) {
            titikCocok(h, i, j, d, toleransi: 4);
          }
        }
      });
    }
  });

  group('foto besar dan kontras rendah', () {
    test('foto 2x ukuran kerja: koordinat dikembalikan ke piksel asli', () {
      final foto = gambar(skala: 2.4, derajat: 1.5, teks: true);
      expect(foto.width, greaterThan(DeteksiGridTanpaTemplat.sisiKerja));

      final h = DeteksiGridTanpaTemplat.cari(foto)!;

      expect(h.baris, 4);
      expect(h.kolom, 3);
      titikCocok(h, 0, 0, 1.5, skala: 2.4, toleransi: 5);
      titikCocok(h, 4, 3, 1.5, skala: 2.4, toleransi: 5);
    });

    test('garis abu-abu di kertas keabuan (mirip foto): tetap ditemukan', () {
      final h = DeteksiGridTanpaTemplat.cari(gambar(tinta: 70, kertas: 225));

      expect(h, isNotNull);
      expect(h!.baris, 4);
      expect(h.kolom, 3);
    });
  });

  group('tidak ada grid: null, tidak mengarang garis', () {
    test('kertas kosong', () {
      expect(
        DeteksiGridTanpaTemplat.cari(
          gambar(garisMendatar: false, garisTegak: false),
        ),
        isNull,
      );
    });

    test('hanya tulisan tersebar, tanpa garis', () {
      final im = img.Image(width: 1000, height: 800);
      img.fill(im, color: img.ColorRgb8(255, 255, 255));
      final rnd = math.Random(7);
      for (var i = 0; i < 60; i++) {
        final x = 40 + rnd.nextInt(880), y = 40 + rnd.nextInt(700);
        img.fillRect(
          im,
          x1: x,
          y1: y,
          x2: x + 12 + rnd.nextInt(30),
          y2: y + 8 + rnd.nextInt(16),
          color: img.ColorRgb8(0, 0, 0),
        );
      }

      expect(DeteksiGridTanpaTemplat.cari(im), isNull);
    });

    test('satu garis mendatar dan satu tegak: belum jadi sel', () {
      expect(DeteksiGridTanpaTemplat.cari(gambar(baris: 0, kolom: 0)), isNull);
    });

    test('hanya garis mendatar (tanpa garis tegak)', () {
      expect(DeteksiGridTanpaTemplat.cari(gambar(garisTegak: false)), isNull);
    });

    test('gambar seragam gelap (tanpa kontras)', () {
      final im = img.Image(width: 800, height: 600);
      img.fill(im, color: img.ColorRgb8(60, 60, 60));

      expect(DeteksiGridTanpaTemplat.cari(im), isNull);
    });

    test('gambar terlalu kecil', () {
      expect(
        DeteksiGridTanpaTemplat.cari(img.Image(width: 20, height: 20)),
        isNull,
      );
    });
  });
}
