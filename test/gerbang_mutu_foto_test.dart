import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/screens/pindai/gerbang_mutu_foto_dialog.dart';
import 'package:sidik_calibration/services/gerbang_mutu_foto.dart';
import 'package:sidik_calibration/services/petunjuk_kamera.dart';

/// Fixture: lembar PALSU yang digambar di sini (kertas abu terang di atas
/// meja gelap, garis tabel, angka dengan huruf bitmap). Tidak ada foto
/// pelanggan di repo. Ambang dikalibrasi pada foto lembar nyata LOKAL
/// (`sidik-ocr-poc`, tidak di-commit); test ini hanya menjaga perilakunya.
/// Bermasalah = turunan sintetis (blur gaussian, gelap, silau). Belum
/// terukur pada foto HP mentah.
const _lembar = ['a', 'b'];

img.Image _muat(String nama) {
  final c = img.Image(width: 1000, height: 700);
  img.fill(c, color: img.ColorRgb8(70, 55, 45)); // meja
  final kertas = nama == 'a'
      ? img.ColorRgb8(205, 205, 200)
      : img.ColorRgb8(190, 192, 198);
  final tinta = img.ColorRgb8(25, 25, 40);
  img.fillRect(c, x1: 60, y1: 40, x2: 940, y2: 660, color: kertas);
  const kiri = 380;
  const atas = 120;
  for (var r = 0; r <= 12; r++) {
    img.drawLine(
      c,
      x1: kiri,
      y1: atas + r * 36,
      x2: 920,
      y2: atas + r * 36,
      color: tinta,
      thickness: 2,
    );
  }
  for (var k = 0; k <= 4; k++) {
    img.drawLine(
      c,
      x1: kiri + k * 135,
      y1: atas,
      x2: kiri + k * 135,
      y2: atas + 12 * 36,
      color: tinta,
      thickness: 2,
    );
  }
  img.drawString(
    c,
    'CALIBRATION WORKSHEET $nama',
    font: img.arial24,
    x: 90,
    y: 60,
    color: tinta,
  );
  for (var r = 0; r < 12; r++) {
    for (var k = 0; k < 4; k++) {
      final v = (100 + (r * 37 + k * 19 + nama.codeUnitAt(0)) % 900) / 10;
      img.drawString(
        c,
        v.toStringAsFixed(1),
        font: img.arial14,
        x: kiri + 20 + k * 135,
        y: atas + 8 + r * 36,
        color: tinta,
      );
    }
  }
  for (var r = 0; r < 14; r++) {
    img.drawString(
      c,
      'Nama ${r + 1} ........',
      font: img.arial14,
      x: 90,
      y: 130 + r * 30,
      color: tinta,
    );
  }

  return c;
}

Uint8List _jpeg(img.Image c) =>
    Uint8List.fromList(img.encodeJpg(c, quality: 90));

MasalahFoto? _nilai(img.Image c) {
  final u = ukurFotoBita(_jpeg(c));

  return u == null ? null : masalahFotoDari(u);
}

/// Blur gerak horizontal ±[r] px (HP bergerak).
img.Image _gerak(img.Image c, int r) {
  final o = c.clone();
  for (var y = 0; y < c.height; y++) {
    for (var x = 0; x < c.width; x++) {
      var s = 0.0;
      for (var d = -r; d <= r; d++) {
        s += c.getPixel((x + d).clamp(0, c.width - 1), y).r;
      }
      final v = (s / (2 * r + 1)).round();
      o.setPixelRgb(x, y, v, v, v);
    }
  }

  return o;
}

void main() {
  group('gerbang mutu foto: foto baik TIDAK pernah ditahan', () {
    for (final nama in _lembar) {
      test('$nama asli lolos', () {
        expect(_nilai(_muat(nama)), isNull);
      });
      test('$nama gelap tapi tajam (0,5x dan 0,7x) lolos', () {
        for (final k in [0.7, 0.5]) {
          expect(
            _nilai(img.adjustColor(_muat(nama).clone(), brightness: k)),
            isNull,
            reason: 'kecerahan $k',
          );
        }
      });
    }
  });

  group('gerbang mutu foto: bermasalah jelas', () {
    for (final nama in _lembar) {
      test('$nama blur gaussian radius 2 dan 3 = buram', () {
        for (final r in [2, 3]) {
          expect(
            _nilai(img.gaussianBlur(_muat(nama).clone(), radius: r)),
            MasalahFoto.buram,
            reason: 'radius $r',
          );
        }
      });
      test('$nama resolusi rendah (35 persen lalu dibesarkan) = buram', () {
        final c = _muat(nama);
        final kecil = img.copyResize(
          c,
          width: (c.width * 0.35).round(),
          interpolation: img.Interpolation.average,
        );
        final naik = img.copyResize(
          kecil,
          width: c.width,
          interpolation: img.Interpolation.linear,
        );
        expect(_nilai(naik), MasalahFoto.buram);
      });
      test('$nama blur gerak 15 px = buram', () {
        expect(_nilai(_gerak(_muat(nama), 7)), MasalahFoto.buram);
      });
      test('$nama sangat gelap (0,25x) = gelap', () {
        expect(
          _nilai(img.adjustColor(_muat(nama).clone(), brightness: 0.25)),
          MasalahFoto.gelap,
        );
      });
      test('$nama terlalu terang dan jenuh = silau', () {
        expect(
          _nilai(
            img.adjustColor(
              _muat(nama).clone(),
              brightness: 1.6,
              contrast: 1.3,
            ),
          ),
          MasalahFoto.silau,
        );
      });
    }
  });

  group('masalahFotoDari: batas', () {
    UkuranFrame ukuran({
      double kecerahan = 170,
      double glare = 0,
      double? tajam = 2000,
      double? aniso = 0.6,
      bool kertas = true,
    }) => UkuranFrame(
      kecerahanKertas: kecerahan,
      glare: glare,
      ketajaman: tajam,
      anisotropi: aniso,
      bayanganRasio: 0.8,
      bayanganTergelap: 140,
      kertasTerlihat: kertas,
      sisiMenyentuhTepi:
          4, // tidak pernah jadi alasan (tak ada gerbang terpotong)
    );

    test('baik, dan halaman pas bingkai (4 sisi) tidak dianggap terpotong', () {
      expect(masalahFotoDari(ukuran()), isNull);
    });
    test('urutan: gelap mengalahkan silau dan buram', () {
      expect(
        masalahFotoDari(ukuran(kecerahan: 50, glare: 0.5, tajam: 1)),
        MasalahFoto.gelap,
      );
      expect(masalahFotoDari(ukuran(glare: 0.5, tajam: 1)), MasalahFoto.silau);
    });
    test('tepat di batas lolos, sedikit di bawah ditahan', () {
      const k = 170.0;
      final batas = AmbangGerbangFoto.ketajamanRelMin * k * k;
      expect(masalahFotoDari(ukuran(tajam: batas)), isNull);
      expect(masalahFotoDari(ukuran(tajam: batas * 0.99)), MasalahFoto.buram);
      expect(masalahFotoDari(ukuran(aniso: 0.15)), isNull);
      expect(masalahFotoDari(ukuran(aniso: 0.14)), MasalahFoto.buram);
      expect(masalahFotoDari(ukuran(glare: 0.15)), isNull);
      expect(masalahFotoDari(ukuran(glare: 0.16)), MasalahFoto.silau);
      expect(masalahFotoDari(ukuran(kecerahan: 60)), isNull);
      expect(masalahFotoDari(ukuran(kecerahan: 59.9)), MasalahFoto.gelap);
    });
    test('tanpa kertas terlihat, ketajaman tidak dinilai', () {
      expect(
        masalahFotoDari(ukuran(kertas: false, tajam: null, aniso: null)),
        isNull,
      );
    });
    test('gerbang lebih longgar dari saran langsung', () {
      expect(
        AmbangGerbangFoto.glareMaks,
        greaterThanOrEqualTo(AmbangFotoLembar.jenuhPorsiMaks),
      );
      expect(
        AmbangGerbangFoto.gerakRasioMin,
        lessThanOrEqualTo(AmbangFotoLembar.gerakRasioMin),
      );
    });
  });

  group('periksaMutuFoto', () {
    test(
      'berkas rusak = lolos (gerbang tidak pernah menggagalkan alur)',
      () async {
        expect(await periksaMutuFoto(Uint8List.fromList([1, 2, 3])), isNull);
      },
    );
    test('di isolate: foto baik lolos, foto buram ditahan', () async {
      final c = _muat('lembar-a.jpg');
      expect(await periksaMutuFoto(_jpeg(c)), isNull);
      expect(
        await periksaMutuFoto(_jpeg(img.gaussianBlur(c.clone(), radius: 3))),
        MasalahFoto.buram,
      );
    });
  });

  group('dialog gerbang', () {
    Future<HasilGerbangFoto?> buka(
      WidgetTester tester,
      MasalahFoto? masalah,
      Future<void> Function() aksi,
    ) async {
      HasilGerbangFoto? hasil;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('id'),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  hasil = await gerbangMutuFoto(
                    context,
                    Uint8List(0),
                    periksa: (_) async => masalah,
                  );
                },
                child: const Text('jepret'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('jepret'));
      await tester.pumpAndSettle();
      await aksi();
      await tester.pumpAndSettle();

      return hasil;
    }

    testWidgets('foto baik: tanpa dialog, lanjut', (tester) async {
      final hasil = await buka(tester, null, () async {
        expect(find.byType(AlertDialog), findsNothing);
      });
      expect(hasil, (masalah: null, ulangi: false));
    });

    for (final (m, teks) in [
      (MasalahFoto.buram, 'Foto buram — ulangi?'),
      (MasalahFoto.gelap, 'Foto gelap — ulangi?'),
      (MasalahFoto.silau, 'Foto silau — ulangi?'),
    ]) {
      testWidgets('${m.name}: satu pertanyaan, Ulangi', (tester) async {
        final hasil = await buka(tester, m, () async {
          expect(find.text(teks), findsOneWidget);
          expect(find.text('Ulangi'), findsOneWidget);
          expect(find.text('Tetap kirim'), findsOneWidget);
          await tester.tap(find.text('Ulangi'));
        });
        expect(hasil, (masalah: m, ulangi: true));
      });
    }

    testWidgets('Tetap kirim = tidak mengulang', (tester) async {
      final hasil = await buka(tester, MasalahFoto.buram, () async {
        await tester.tap(find.text('Tetap kirim'));
      });
      expect(hasil, (masalah: MasalahFoto.buram, ulangi: false));
    });

    testWidgets('tutup dialog (back) = tetap kirim', (tester) async {
      final hasil = await buka(tester, MasalahFoto.buram, () async {
        await tester.tapAt(const Offset(2, 2)); // area di luar dialog
      });
      expect(hasil, (masalah: MasalahFoto.buram, ulangi: false));
    });
  });
}
