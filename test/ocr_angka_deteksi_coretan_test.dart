import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/services/ocr_angka/deteksi_coretan.dart';

/// Detektor coretan pada potongan SINTETIS. Tidak ada foto atau potongan sel
/// nyata di sini; digit digambar dari goresan (bukan fon), tebal 3-5 px, tinggi
/// digit 56-68 % tinggi potongan.
///
/// Angka di berkas ini hanya membuktikan perilaku pada set sintetis ini. Akurasi
/// di kertas asli "belum terukur" (tidak ada foto berlabel manusia).
void main() {
  // ---- Penggambar sintetis ---------------------------------------------

  void garis(
    img.Image i,
    double x0,
    double y0,
    double x1,
    double y1, {
    int tebal = 3,
    int abu = 40,
  }) {
    final n = math.max((x1 - x0).abs(), (y1 - y0).abs()).ceil() * 2 + 1;
    final a = tebal ~/ 2;
    for (var k = 0; k <= n; k++) {
      final cx = (x0 + (x1 - x0) * k / n).round();
      final cy = (y0 + (y1 - y0) * k / n).round();
      for (var dy = -a; dy < tebal - a; dy++) {
        for (var dx = -a; dx < tebal - a; dx++) {
          final px = cx + dx, py = cy + dy;
          if (px >= 0 && py >= 0 && px < i.width && py < i.height) {
            i.setPixelRgb(px, py, abu, abu, abu);
          }
        }
      }
    }
  }

  void elips(
    img.Image i,
    double cx,
    double cy,
    double rx,
    double ry,
    int tebal,
  ) {
    const n = 40;
    for (var k = 0; k < n; k++) {
      final a0 = 2 * math.pi * k / n, a1 = 2 * math.pi * (k + 1) / n;
      garis(
        i,
        cx + rx * math.cos(a0),
        cy + ry * math.sin(a0),
        cx + rx * math.cos(a1),
        cy + ry * math.sin(a1),
        tebal: tebal,
      );
    }
  }

  // Goresan digit di kotak satuan (x 0..0,5; y 0..1).
  const glif = <String, List<List<(double, double)>>>{
    '1': [
      [(0.12, 0.2), (0.25, 0.0), (0.25, 1.0)],
    ],
    '2': [
      [
        (0.0, 0.2),
        (0.1, 0.05),
        (0.25, 0.0),
        (0.4, 0.05),
        (0.5, 0.25),
        (0.35, 0.5),
        (0.0, 1.0),
        (0.5, 1.0),
      ],
    ],
    '3': [
      [
        (0.0, 0.1),
        (0.25, 0.0),
        (0.5, 0.15),
        (0.3, 0.45),
        (0.5, 0.7),
        (0.25, 1.0),
        (0.0, 0.9),
      ],
    ],
    '4': [
      [(0.4, 1.0), (0.4, 0.0), (0.0, 0.65), (0.55, 0.65)],
    ],
    '5': [
      [
        (0.45, 0.0),
        (0.05, 0.0),
        (0.0, 0.45),
        (0.3, 0.4),
        (0.5, 0.65),
        (0.3, 1.0),
        (0.0, 0.9),
      ],
    ],
    '6': [
      [
        (0.45, 0.05),
        (0.1, 0.4),
        (0.0, 0.7),
        (0.2, 1.0),
        (0.45, 0.8),
        (0.3, 0.5),
        (0.05, 0.65),
      ],
    ],
    '7': [
      [(0.0, 0.0), (0.5, 0.0), (0.2, 1.0)],
    ],
    '9': [
      [
        (0.05, 0.95),
        (0.4, 0.6),
        (0.5, 0.3),
        (0.3, 0.0),
        (0.05, 0.2),
        (0.2, 0.5),
        (0.45, 0.35),
      ],
    ],
    '-': [
      [(0.05, 0.5), (0.4, 0.5)],
    ],
  };

  /// Tulis [teks] mulai x0, atas y0, tinggi digit [tt]. Mengembalikan x akhir
  /// (tepi kanan glif terakhir).
  int tulis(
    img.Image i,
    String teks,
    double x0,
    double y0,
    double tt, {
    int tebal = 3,
    double langkah = 0.72,
  }) {
    var x = x0;
    var akhir = x0.round();
    for (final c in teks.split('')) {
      if (c == '.') {
        garis(
          i,
          x + 0.08 * tt,
          y0 + tt - 1,
          x + 0.08 * tt,
          y0 + tt - 1,
          tebal: tebal + 1,
        );
        akhir = (x + 0.08 * tt + (tebal + 1) / 2).round();
        x += 0.3 * tt;
        continue;
      }
      if (c == '0') {
        elips(i, x + 0.25 * tt, y0 + 0.5 * tt, 0.25 * tt, 0.5 * tt, tebal);
        akhir = (x + 0.5 * tt + tebal / 2).round();
      } else if (c == '8') {
        elips(i, x + 0.25 * tt, y0 + 0.25 * tt, 0.2 * tt, 0.25 * tt, tebal);
        elips(i, x + 0.25 * tt, y0 + 0.75 * tt, 0.25 * tt, 0.25 * tt, tebal);
        akhir = (x + 0.5 * tt + tebal / 2).round();
      } else {
        for (final p in glif[c]!) {
          for (var k = 0; k + 1 < p.length; k++) {
            garis(
              i,
              x + p[k].$1 * tt,
              y0 + p[k].$2 * tt,
              x + p[k + 1].$1 * tt,
              y0 + p[k + 1].$2 * tt,
              tebal: tebal,
            );
          }
        }
        akhir = (x + 0.5 * tt + tebal / 2).round();
      }
      x += langkah * tt;
    }

    return akhir;
  }

  img.Image kertas(
    int w,
    int h, {
    int abu = 232,
    int derau = 6,
    int benih = 3,
  }) {
    final rnd = math.Random(benih);
    final i = img.Image(width: w, height: h, numChannels: 3);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final v = abu + (derau > 0 ? rnd.nextInt(2 * derau + 1) - derau : 0);
        i.setPixelRgb(x, y, v, v, v);
      }
    }

    return i;
  }

  /// Garis tabel di tepi potongan, tebal [t] (tepi luar dipotong, jadi hanya
  /// [t] piksel di tepi).
  void garisTepi(
    img.Image i, {
    bool atas = false,
    bool bawah = false,
    bool kiri = false,
    bool kanan = false,
    int t = 3,
    double miring = 0,
  }) {
    final w = i.width, h = i.height;
    if (atas) {
      garis(
        i,
        0,
        t / 2 - 0.5,
        w - 1,
        t / 2 - 0.5 + miring * w,
        tebal: t,
        abu: 50,
      );
    }
    if (bawah) {
      garis(
        i,
        0,
        h - t / 2 - 0.5 + miring * w,
        w - 1,
        h - t / 2 - 0.5,
        tebal: t,
        abu: 50,
      );
    }
    if (kiri) garis(i, t / 2 - 0.5, 0, t / 2 - 0.5, h - 1, tebal: t, abu: 50);
    if (kanan) {
      garis(i, w - t / 2 - 0.5, 0, w - t / 2 - 0.5, h - 1, tebal: t, abu: 50);
    }
  }

  // Satu sel: potongan [tinggi] × [lebar] dengan [teks] di tengah.
  ({img.Image gambar, int xAwal, int xAkhir, double yAtas, double tt}) sel(
    String teks, {
    int tinggi = 38,
    int lebar = 190,
    double rasio = 0.6,
    int tebal = 3,
    int benih = 3,
    bool rataKanan = false,
  }) {
    final i = kertas(lebar, tinggi, benih: benih);
    final tt = tinggi * rasio;
    final yAtas = (tinggi - tt) / 2;
    final xAwal = rataKanan ? 0.0 : 24.0;
    // Lebar teks perkiraan: dihitung dengan menulis ke kanvas sementara.
    final akhir = tulis(i, teks, xAwal, yAtas, tt, tebal: tebal);

    return (
      gambar: i,
      xAwal: xAwal.round(),
      xAkhir: akhir,
      yAtas: yAtas,
      tt: tt,
    );
  }

  const bersih = [
    '1',
    '5',
    '7',
    '4',
    '0',
    '12.34',
    '0.5',
    '19.00',
    '7.02',
    '88.8',
    '4.4',
    '27.15',
    '-3.2',
    '5.8756',
    '100.5',
    '31.77',
    '89.70',
    '0.0',
    '2.25',
    '66.6',
  ];

  // ---- Penyusun coretan ------------------------------------------------

  /// Bercak tinta padat (elips terisi), mis. pena yang ditekan di satu tempat.
  void bercak(img.Image i, double cx, double cy, double rx, double ry) {
    for (var y = (cy - ry).floor(); y <= (cy + ry).ceil(); y++) {
      for (var x = (cx - rx).floor(); x <= (cx + rx).ceil(); x++) {
        final u = (x - cx) / rx, v = (y - cy) / ry;
        final dalam = x >= 0 && y >= 0 && x < i.width && y < i.height;
        if (dalam && u * u + v * v <= 1) i.setPixelRgb(x, y, 35, 35, 35);
      }
    }
  }

  /// Zigzag melintasi seluruh tulisan, puncak ke puncak [lambda] px.
  void zigzag(
    img.Image i,
    double x0,
    double x1,
    double yAtas,
    double yBawah, {
    required double lambda,
    required int tebal,
  }) {
    var x = x0;
    var naik = true;
    while (x < x1) {
      final xn = math.min(x + lambda / 2, x1);
      garis(
        i,
        x,
        naik ? yBawah : yAtas,
        xn,
        naik ? yAtas : yBawah,
        tebal: tebal,
        abu: 45,
      );
      x = xn;
      naik = !naik;
    }
  }

  group('bersih tidak ditolak (set sintetis)', () {
    test('digit bersih, goresan 10-18 % tinggi digit, 3 skala: 0 ditolak', () {
      final ditolak = <String>[];
      var diuji = 0;
      for (final teks in bersih) {
        for (final tinggi in [38, 56, 80]) {
          for (final rel in [0.10, 0.14, 0.18]) {
            for (final rasio in [0.56, 0.68]) {
              final s = sel(
                teks,
                tinggi: tinggi,
                lebar: tinggi * 5,
                rasio: rasio,
                tebal: (rel * rasio * tinggi).round().clamp(2, 12),
              );
              diuji++;
              final r = DeteksiCoretan.periksa(s.gambar);
              if (r.coretan) {
                ditolak.add('$teks h=$tinggi rel=$rel r=$rasio ${r.sebab}');
              }
            }
          }
        }
      }
      expect(diuji, 360);
      expect(ditolak, isEmpty);
    });

    test('digit bersih + garis tabel di keempat tepi: 0 ditolak', () {
      final ditolak = <String>[];
      for (final teks in bersih) {
        for (final t in [2, 3, 4]) {
          final s = sel(teks);
          garisTepi(
            s.gambar,
            atas: true,
            bawah: true,
            kiri: true,
            kanan: true,
            t: t,
          );
          if (DeteksiCoretan.periksa(s.gambar).coretan) {
            ditolak.add('$teks t=$t');
          }
        }
      }
      expect(ditolak, isEmpty);
    });

    test('garis tabel miring tipis di tepi atas/bawah: tidak ditolak', () {
      for (final m in [-0.03, -0.015, 0.015, 0.03]) {
        final s = sel('12.34');
        garisTepi(s.gambar, atas: true, bawah: true, t: 3, miring: m);
        expect(
          DeteksiCoretan.periksa(s.gambar).coretan,
          isFalse,
          reason: 'miring=$m',
        );
      }
    });

    test(
      'sel kosong, kosong + garis tepi, kertas bernoda, potongan mungil',
      () {
        expect(DeteksiCoretan.periksa(kertas(190, 38)).coretan, isFalse);
        final k = kertas(190, 38);
        garisTepi(k, atas: true, bawah: true, kiri: true, kanan: true);
        expect(DeteksiCoretan.periksa(k).coretan, isFalse);
        final n = kertas(190, 38, derau: 14, benih: 11);
        expect(DeteksiCoretan.periksa(n).coretan, isFalse);
        expect(DeteksiCoretan.periksa(kertas(5, 5)).coretan, isFalse);
      },
    );

    test('strip tanpa angka: tidak ditolak', () {
      final b = kertas(190, 38);
      garis(b, 20, 19, 170, 19, tebal: 3);
      expect(DeteksiCoretan.periksa(b).coretan, isFalse);
    });

    test('digit menempel (tiga digit, "2.5") tidak ditolak', () {
      for (final teks in ['1', '7', '4', '123', '707', '2.5']) {
        final s = sel(teks, rasio: 0.66);
        expect(DeteksiCoretan.periksa(s.gambar).coretan, isFalse, reason: teks);
      }
      final i = kertas(190, 38);
      tulis(i, '123', 24, 7, 24, langkah: 0.52);
      expect(DeteksiCoretan.periksa(i).coretan, isFalse);
    });
  });

  group('bersih tidak ditolak: bentuk yang mirip coretan', () {
    test('digit bulat menempel (88, 00, 69, 8.88): 0 ditolak', () {
      final ditolak = <String>[];
      for (final teks in ['0', '88', '00', '69', '89', '60', '8.88', '6.06']) {
        for (final tinggi in [38, 56, 80]) {
          for (final langkah in [0.72, 0.6, 0.5]) {
            final k = tinggi / 38;
            final i = kertas(tinggi * 5, tinggi);
            final tt = tinggi * 0.6;
            tulis(
              i,
              teks,
              24 * k,
              (tinggi - tt) / 2,
              tt,
              tebal: (3 * k).round(),
              langkah: langkah,
            );
            if (DeteksiCoretan.periksa(i).coretan) {
              ditolak.add('$teks h=$tinggi langkah=$langkah');
            }
          }
        }
      }
      expect(ditolak, isEmpty);
    });

    test('bayangan di tepi atas + digit bersih: tidak ditolak', () {
      for (final tinggi in [38, 56, 80]) {
        final s = sel('19.00', tinggi: tinggi, lebar: tinggi * 5);
        for (var y = 0; y < 0.35 * tinggi; y++) {
          for (var x = 0; x < s.gambar.width; x++) {
            s.gambar.setPixelRgb(x, y, 120, 120, 120);
          }
        }
        expect(
          DeteksiCoretan.periksa(s.gambar).coretan,
          isFalse,
          reason: '$tinggi',
        );
      }
    });

    test('garis renggang lebar (isi kotak di bawah ambang): tidak ditolak', () {
      for (final tinggi in [38, 56, 80]) {
        final k = tinggi / 38;
        final i = kertas(tinggi * 5, tinggi);
        zigzag(
          i,
          24 * k,
          24 * k + 91 * k,
          tinggi * 0.18,
          tinggi * 0.82,
          lambda: 24 * k,
          tebal: (3 * k).round(),
        );
        expect(DeteksiCoretan.periksa(i).coretan, isFalse, reason: '$tinggi');
      }
    });
  });

  group('coretan ditolak (set sintetis)', () {
    test('bercak tinta padat lebih lebar dari satu digit: terdeteksi', () {
      final lolos = <String>[];
      for (final teks in ['12.34', '19.00', '7.02', '5.8756']) {
        for (final tinggi in [38, 56, 80]) {
          final s = sel(teks, tinggi: tinggi, lebar: tinggi * 5);
          bercak(
            s.gambar,
            s.xAwal + 0.25 * s.tt,
            tinggi / 2,
            0.4 * s.tt,
            0.45 * s.tt,
          );
          if (!DeteksiCoretan.periksa(s.gambar).coretan) {
            lolos.add('$teks h=$tinggi');
          }
        }
      }
      expect(lolos, isEmpty);
    });

    test('zigzag rapat melintasi beberapa digit: terdeteksi', () {
      final lolos = <String>[];
      var diuji = 0;
      for (final teks in ['12.34', '19.00', '5.8756', '100.5']) {
        for (final tinggi in [38, 56, 80]) {
          final k = tinggi / 38;
          final tebal = (3 * k).round();
          final s = sel(teks, tinggi: tinggi, lebar: tinggi * 5, tebal: tebal);
          zigzag(
            s.gambar,
            s.xAwal - 4.0,
            s.xAkhir + 4.0,
            tinggi * 0.18,
            tinggi * 0.82,
            lambda: 5 * k,
            tebal: tebal,
          );
          diuji++;
          final r = DeteksiCoretan.periksa(s.gambar);
          if (r.sebab != SebabCoretan.tintaMenggumpal) {
            lolos.add('$teks h=$tinggi ${r.sebab}');
          }
        }
      }
      expect(diuji, 12);
      expect(lolos, isEmpty);
    });

    test('zigzag renggang (puncak 7-10 x tebal): hanya sinyal menyambung', () {
      final salah = <String>[];
      for (final teks in ['12.34', '19.00']) {
        for (final tinggi in [38, 56, 80]) {
          for (final lam in [7, 8, 10]) {
            final k = tinggi / 38;
            final tebal = (3 * k).round();
            final s = sel(
              teks,
              tinggi: tinggi,
              lebar: tinggi * 5,
              tebal: tebal,
            );
            zigzag(
              s.gambar,
              s.xAwal - 4.0,
              s.xAkhir + 4.0,
              tinggi * 0.18,
              tinggi * 0.82,
              lambda: lam * k,
              tebal: tebal,
            );
            final r = DeteksiCoretan.periksa(s.gambar);
            if (r.sebab != SebabCoretan.gumpalanMenyambung) {
              salah.add('$teks h=$tinggi lambda=${lam}k ${r.sebab}');
            }
          }
        }
      }
      expect(salah, isEmpty);
    });

    test('coretan + garis tabel di tepi: tetap terdeteksi', () {
      final s = sel('19.00');
      garisTepi(s.gambar, atas: true, bawah: true, kiri: true, kanan: true);
      bercak(s.gambar, s.xAwal + 0.25 * s.tt, 19, 0.4 * s.tt, 0.45 * s.tt);
      expect(DeteksiCoretan.periksa(s.gambar).coretan, isTrue);
    });

    test('sebab dan ukuran dilaporkan', () {
      final s = sel('7.02');
      bercak(s.gambar, s.xAwal + 0.25 * s.tt, 19, 0.4 * s.tt, 0.45 * s.tt);
      final r = DeteksiCoretan.periksa(s.gambar);
      expect(r.coretan, isTrue);
      expect(r.sebab, SebabCoretan.tintaMenggumpal);
      expect(r.ukuran, greaterThanOrEqualTo(DeteksiCoretan.luasGumpalanMin));
    });
  });

  group('batas yang diketahui (dikunci agar perubahannya disengaja)', () {
    test('tinta yang menyentuh tepi tidak dinilai', () {
      final dinilai = <String>[];
      for (final tinggi in [38, 56, 80]) {
        final k = tinggi / 38;
        final kasus =
            <String, void Function(img.Image, double, double, double)>{
              'bercak setinggi potongan': (i, x, tt, h) =>
                  bercak(i, x + 0.25 * tt, h / 2, 0.4 * tt, h / 2 + 1),
              'bercak menyentuh atas': (i, x, tt, h) =>
                  bercak(i, x + 0.25 * tt, 0.3 * tt, 0.4 * tt, 0.45 * tt),
              'zigzag penuh tinggi': (i, x, tt, h) => zigzag(
                i,
                x - 4,
                x + 4 * 0.72 * tt,
                0,
                h - 1,
                lambda: 5 * k,
                tebal: (3 * k).round(),
              ),
            };
        for (final e in kasus.entries) {
          final s = sel('19.00', tinggi: tinggi, lebar: tinggi * 5);
          e.value(s.gambar, s.xAwal.toDouble(), s.tt, tinggi.toDouble());
          if (DeteksiCoretan.periksa(s.gambar).coretan) {
            dinilai.add('${e.key} h=$tinggi');
          }
        }
      }
      expect(dinilai, isEmpty);
    });

    test('tiga digit bulat menempel rapat ditolak (arah aman)', () {
      for (final teks in ['888', '000', '666', '999']) {
        for (final tinggi in [38, 56, 80]) {
          final k = tinggi / 38;
          final i = kertas(tinggi * 5, tinggi);
          final tt = tinggi * 0.6;
          tulis(
            i,
            teks,
            24 * k,
            (tinggi - tt) / 2,
            tt,
            tebal: (3 * k).round(),
            langkah: 0.5,
          );
          expect(
            DeteksiCoretan.periksa(i).sebab,
            SebabCoretan.gumpalanMenyambung,
            reason: '$teks h=$tinggi',
          );
        }
      }
    });
  });
}
