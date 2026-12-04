import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/providers/catatan_identifikasi_provider.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/calibration/pindai_formulir_asli_flow.dart';
import 'package:sidik_calibration/services/catatan_identifikasi_lembar.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/registrasi_jangkar_teks.dart';
import 'package:sidik_calibration/services/visual/bacaan_halaman_awal.dart';
import 'package:sidik_calibration/services/visual/tetapkan_isi_sel.dart';

/// Integrasi ujung ke ujung (tanpa ML Kit, tanpa kamera, tanpa jaringan):
/// foto sintetis lembar pH 0509 → mesin pindai ASLI (`JalankanPindaiAsli`,
/// perataan, struktur tabel, keputusan per sel) memakai bacaan sehalaman yang
/// SUDAH dikerjakan beranda → `pindaiFormulirAsli` → field `LembarKerjaState`.
///
/// Label (agen, bukan lab): "sesudah" baris 1 = "4,01" bersih, "sebelum"
/// baris 1 = "4,O2" (huruf O), "sesudah" baris 2 = "O8,3" (tak bisa
/// dipastikan; nilai lama di field harus tetap), sisanya kosong.
class _HalamanTerlarang implements PembacaHalaman {
  int dipanggil = 0;

  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async {
    dipanggil++;
    return const [];
  }

  @override
  Future<void> tutup() async {}
}

class _PembacaHitung implements PembacaSel {
  int dipanggil = 0;

  @override
  Future<BacaanSel> baca(img.Image potongan) async {
    dipanggil++;
    return (teks: null, keyakinan: null, didalamKotak: true);
  }

  @override
  Future<void> tutup() async {}
}

class _HttpTercatat extends HttpOverrides {
  int dibuat = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    dibuat++;
    throw StateError('jalur foto tidak boleh membuka koneksi jaringan');
  }
}

void main() {
  final template = WorksheetTemplate.fromJson(
    jsonDecode(
          File(
            'test/assets/template-asli-ph_meter-0509.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  );
  final halaman = template.halamanPt!;

  // Halaman (pt) → foto (px): 2,2 px/pt, miring 2°, sedikit perspektif.
  final benar = () {
    const s = 2.2;
    final c = math.cos(2 * math.pi / 180) * s;
    final n = math.sin(2 * math.pi / 180) * s;
    return Homografi([c, -n, 60, n, c, 80, 1e-5, -5e-6, 1]);
  }();
  Titik proyeksi(double x, double y) => benar.terapkan((x: x, y: y))!;
  Rect kotakFoto(KotakSel k) {
    final a = proyeksi(k.x * halaman.w, k.y * halaman.h);
    final b = proyeksi((k.x + k.w) * halaman.w, (k.y + k.h) * halaman.h);
    return Rect.fromPoints(Offset(a.x, a.y), Offset(b.x, b.y));
  }

  int indeks(String kunci) =>
      template.selAsli.indexWhere((s) => s.kunci == kunci);
  final k1 = indeks('sesudah_adjustment|1|1|pembacaan');
  final k2 = indeks('sebelum_adjustment|1|1|pembacaan');
  final k3 = indeks('sesudah_adjustment|2|1|pembacaan');

  TeksTerbaca diSel(int k, String teks, double kyakin) {
    final r = kotakFoto(template.selAsli[k].kotak!);
    return (
      teks: teks,
      kotak: Rect.fromCenter(
        center: r.center,
        width: r.width * 0.5,
        height: r.height * 0.5,
      ),
      keyakinan: kyakin,
    );
  }

  final teksHalaman = <TeksTerbaca>[
    for (final j in template.jangkarTeks)
      (teks: j.teks, kotak: kotakFoto(j.kotak), keyakinan: null),
    diSel(k1, '4,01', 0.95),
    diSel(k2, '4,O2', 0.95),
    diSel(k3, 'O8,3', 0.95),
  ];

  img.Image foto() {
    const w = 1900, h = 1500;
    final c = img.Image(width: w, height: h);
    final b = c.toUint8List();
    var s = 12345;
    for (var i = 0; i < w * h; i++) {
      s = (s * 1103515245 + 12345) & 0x7fffffff;
      final v = 175 + s % 61;
      b[i * 3] = v;
      b[i * 3 + 1] = v;
      b[i * 3 + 2] = v;
    }
    return c;
  }

  test('fixture: tiga sel berlabel ada di templat', () {
    expect([k1, k2, k3].every((k) => k >= 0), isTrue);
  });

  group('mesin pindai: satu foto, satu pembacaan halaman', () {
    late HasilBacaAsli hasil;
    late _HalamanTerlarang hal;
    late _PembacaHitung sel;
    late _HttpTercatat http;

    setUpAll(() async {
      hal = _HalamanTerlarang();
      sel = _PembacaHitung();
      http = _HttpTercatat();
      final jpeg = Uint8List.fromList([0xff, 0xd8, 1, 2, 3]);
      tempelBacaanHalaman(jpeg, (terbaca: teksHalaman, sudut: 0));
      hasil = await HttpOverrides.runZoned(
        () => JalankanPindaiAsli(
          halaman: hal,
          pembaca: sel,
        ).baca(foto(), template: template, jpegAsli: jpeg),
        createHttpClient: http.createHttpClient,
      );
    });

    test('halaman TIDAK dibaca ulang (bacaan beranda dipakai)', () {
      expect(hal.dipanggil, 0);
      expect(hasil.ukur.bacaHalaman, 0);
    });

    test('potongan sel yang sudah terputus dari bacaan halaman tidak dibaca '
        'ulang', () {
      final total = template.selAsli.length + template.isian.length;
      expect(sel.dipanggil, total - 1);
      expect(hasil.ukur.bacaSel, total - 1);
      expect(hasil.ukur.dariHalaman, 1);
      expect(hasil.ukur.durasiMs['total'], isNotNull);
    });

    test('nilai per sel menurut letak, bukan urutan OCR', () {
      expect(hasil.sel[k1].bacaan.teks, '4,01');
      expect(hasil.statusIsi[template.selAsli[k1].kunci], StatusIsiSel.angka);
      expect(hasil.sel[k2].bacaan.teks, '4,02');
      expect(hasil.statusIsi[template.selAsli[k2].kunci], StatusIsiSel.ragu);
      expect(hasil.sel[k2].bacaan.keyakinan, lessThanOrEqualTo(keyakinanRagu));
      expect(hasil.sel[k3].bacaan.teks, isNull);
      expect(
        hasil.statusIsi[template.selAsli[k3].kunci],
        StatusIsiSel.takTerbaca,
      );
      expect(hasil.gagalDibaca, contains(template.selAsli[k3].kunci));
    });

    test('sel lain kosong tetap kosong', () {
      for (var k = 0; k < hasil.sel.length; k++) {
        if (k == k1 || k == k2 || k == k3) continue;
        expect(hasil.sel[k].bacaan.teks, isNull, reason: 'sel $k');
      }
    });

    test('tidak ada koneksi jaringan dibuka selama memproses foto', () {
      expect(http.dibuat, 0);
    });
  });

  group(
    'sel dicoret: pengganti hanya dari area sel itu (temuan #4 PR #270)',
    () {
      // Label (agen, bukan lab): sel "sesudah" baris 1 berisi 4,01 yang
      // DICORET. Elemen tak bertuan di sekitarnya menentukan pengganti.
      final kunciK1 = template.selAsli[k1].kunci;
      final k = template.selAsli[k1].kotak!;

      /// Elemen di atas sel k1, pusatnya [naik] x tinggi sel di atas tepi atas.
      Rect diAtas(double naik) {
        final atas = KotakSel(
          x: k.x + k.w * 0.35,
          y: k.y - k.h * naik - k.h * 0.15,
          w: k.w * 0.3,
          h: k.h * 0.3,
        );
        return kotakFoto(atas);
      }

      Future<HasilBacaAsli> jalankan(
        List<TeksTerbaca> tambahan, {
        WorksheetTemplate? templat,
      }) async {
        final t = templat ?? template;
        final teks = <TeksTerbaca>[
          for (final j in t.jangkarTeks)
            (teks: j.teks, kotak: kotakFoto(j.kotak), keyakinan: null),
          diSel(k1, '4,01', 0.95),
          ...tambahan,
        ];
        // Indeks elemen 4,01 di daftar elemen mesin (urutan bacaan halaman).
        final jCoret = t.jangkarTeks.length;
        final jpeg = Uint8List.fromList([0xff, 0xd8, 9, 9]);
        tempelBacaanHalaman(jpeg, (terbaca: teks, sudut: 0));
        var kunciElemen = <String>{};

        return JalankanPindaiAsli(
          halaman: _HalamanTerlarang(),
          pembaca: _PembacaHitung(),
          cariCoretanFn: (gambar) async {
            if (gambar.keys.any((g) => g.startsWith('el|'))) {
              kunciElemen = gambar.keys.toSet();
              expect(kunciElemen, contains('el|$jCoret'));
              return (coretan: {'el|$jCoret'}, gagal: <String>{});
            }
            return (coretan: {kunciK1}, gagal: <String>{});
          },
        ).baca(foto(), template: t, jpegAsli: jpeg);
      }

      test('angka kepala kolom 0,55 sel di atas: BUKAN pengganti', () async {
        final h = await jalankan([
          (teks: '1', kotak: diAtas(0.55), keyakinan: 0.99),
        ]);
        expect(h.statusIsi[kunciK1], StatusIsiSel.dicoretTanpaPengganti);
        expect(h.sel[k1].bacaan.teks, isNull);
      });

      test('teks cetak templat tepat di atas tepi: BUKAN pengganti', () async {
        final json =
            jsonDecode(
                  File(
                    'test/assets/template-asli-ph_meter-0509.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>;
        final cetak = KotakSel(
          x: k.x + k.w * 0.35,
          y: k.y - k.h * 0.2 - k.h * 0.15,
          w: k.w * 0.3,
          h: k.h * 0.3,
        );
        final geo =
            (json['data'] as Map<String, dynamic>)['geometri']
                as Map<String, dynamic>;
        (geo['jangkar_teks'] as List).add({
          'teks': '2',
          'kotak': {'x': cetak.x, 'y': cetak.y, 'w': cetak.w, 'h': cetak.h},
        });
        final t = WorksheetTemplate.fromJson(json);
        // Kata cetak terbaca sekali di halaman (lewat daftar jangkar templat).
        final h = await jalankan(const [], templat: t);
        expect(h.statusIsi[kunciK1], StatusIsiSel.dicoretTanpaPengganti);
        expect(h.sel[k1].bacaan.teks, isNull);
      });

      test('tulisan tangan tepat di atas tepi sel: pengganti (ragu)', () async {
        final h = await jalankan([
          (teks: '4,05', kotak: diAtas(0.1), keyakinan: 0.9),
        ]);
        expect(h.statusIsi[kunciK1], StatusIsiSel.dicoretDenganPengganti);
        expect(h.sel[k1].bacaan.teks, '4,05');
      });
    },
  );

  testWidgets('alur → field state lembar: ragu diisi bertanda, tak terbaca '
      'dibiarkan, nilai lama tidak ditimpa, tanpa lembar status', (
    tester,
  ) async {
    final isian = LembarKerjaState(
      bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
      clientRequestId: 'uuid-test',
    );
    // Nilai lama di baris 2: TIDAK boleh tertimpa/terhapus oleh sel tak terbaca.
    isian.titik[7.00]!.kotak('sesudah_adjustment', 'pembacaan', 0).text =
        '7,00';

    final catatan = CatatanIdentifikasiMemori();
    final png = Uint8List.fromList(img.encodePng(foto()));
    tempelBacaanHalaman(png, (terbaca: teksHalaman, sudut: 0));
    final sel = _PembacaHitung();
    var terisi = -1;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catatanIdentifikasiLembarProvider.overrideWithValue(catatan),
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
                  template: template,
                  mesin: JalankanPindaiAsli(
                    halaman: _HalamanTerlarang(),
                    pembaca: sel,
                  ),
                  bitaAwal: png,
                ),
                child: const Text('foto'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('foto'));
    for (var i = 0; i < 600 && terisi < 0; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(seconds: 1));

    expect(terisi, 2);
    String nilai(double titik, String tabel) =>
        isian.titik[titik]!.kotak(tabel, 'pembacaan', 0).text;
    expect(nilai(4.00, 'sesudah_adjustment'), '4,01');
    expect(nilai(4.00, 'sebelum_adjustment'), '4,02');
    expect(
      nilai(7.00, 'sesudah_adjustment'),
      '7,00',
      reason: 'nilai lama tidak ditimpa oleh sel tak terbaca',
    );
    // Sel kosong di kertas tetap kosong di lembar.
    expect(nilai(7.00, 'sebelum_adjustment'), isEmpty);
    // Ditandai di field: masuk daftar sel kamera, bacaan mesin membawa
    // keyakinan; yang ragu di bawah ambang kuning.
    expect(isian.selKamera, hasLength(2));
    final ragu = isian.bacaanMesinSel.values
        .where((b) => b.teksMentah == '4,02')
        .single;
    expect(ragu.keyakinan, lessThan(0.7));
    // Tidak ada lembar status/review terpisah; hanya snackbar singkat.
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byKey(const ValueKey('lihat-status-sel')), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
    // Ukuran kerja tercatat (angka saja).
    final ukur = catatan.baris.firstWhere((b) => b.containsKey('baca_halaman'));
    expect(ukur['baca_halaman'], 0);
    expect(ukur['terisi'], 2);
  });
}
