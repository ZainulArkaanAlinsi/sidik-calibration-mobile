import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/ocr_angka/aturan_format_sel.dart';
import 'package:sidik_calibration/services/ocr_angka/pemotong_sel.dart';
import 'package:sidik_calibration/services/ocr_angka/status_sel_baca.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/registrasi_jangkar_teks.dart';
import 'package:sidik_calibration/services/status_sel_asli.dart';

/// Alur pindai formulir ASLI dari foto sampai bacaan per sel — seluruhnya
/// lokal (K-50-11): tanpa ML Kit, tanpa kamera, tanpa jaringan.
///
/// Geometri formulirnya NYATA (pH SIDIK-FM-CAL-0509 Rev.4, fixture
/// `test/assets/template-asli-ph_meter-0509.json` dari draf+peta repo API
/// 3222d1b). Fotonya sintetis: kertas berderau, kotak centang tercetak
/// digambar di posisi geometrinya lewat homography yang diketahui, sebagian
/// diberi tanda silang. ML Kit sehalaman ditiru dengan kata-kata cetak di
/// posisi yang sama. Jadi yang diuji sungguhan: pencocokan jangkar, RANSAC,
/// perataan halaman, pemotongan per kotak, rasio gelap centang, dan bentuk
/// kirimannya.
void main() {
  final dataTemplate =
      (jsonDecode(
                File(
                  'test/assets/template-asli-ph_meter-0509.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>)['data']
          as Map<String, dynamic>;

  WorksheetTemplate templateDengan([Map<String, dynamic> ubah = const {}]) =>
      WorksheetTemplate.fromJson({
        'data': {...dataTemplate, ...ubah},
      });

  final template = templateDengan();
  final halaman = template.halamanPt!;

  // Halaman (pt) → foto (px): 2,2 px/pt, miring 2°, sedikit perspektif.
  final benar = () {
    const s = 2.2;
    final c = math.cos(2 * math.pi / 180) * s;
    final n = math.sin(2 * math.pi / 180) * s;

    return Homografi([c, -n, 60, n, c, 80, 1e-5, -5e-6, 1]);
  }();

  Titik proyeksi(double xPt, double yPt) => benar.terapkan((x: xPt, y: yPt))!;

  Rect kotakFoto(KotakSel k) {
    final a = proyeksi(k.x * halaman.w, k.y * halaman.h);
    final b = proyeksi((k.x + k.w) * halaman.w, (k.y + k.h) * halaman.h);

    return Rect.fromPoints(Offset(a.x, a.y), Offset(b.x, b.y));
  }

  /// Kata-kata cetak formulir di posisi fotonya, plus `: 4` di kanan
  /// "Revise" (revisi tercetak).
  List<TeksTerbaca> kataCetak({
    String revisi = '4',
    bool denganKode = true,
    bool denganRevisi = true,
  }) {
    final hasil = <TeksTerbaca>[
      for (final j in template.jangkarTeks)
        if (denganKode || !j.teks.startsWith('SIDIK-FM-CAL'))
          (teks: j.teks, kotak: kotakFoto(j.kotak), keyakinan: null),
    ];

    final rev = template.jangkarTeks
        .firstWhere((j) => j.teks == 'Revise')
        .kotak;
    final y = (rev.y + rev.h / 2) * halaman.h;
    final x = (rev.x + rev.w) * halaman.w;
    for (final (dx, t) in [(4.0, ':'), (12.0, revisi)]) {
      if (!denganRevisi) break;
      final p = proyeksi(x + dx, y);
      hasil.add((
        teks: t,
        kotak: Rect.fromCenter(center: Offset(p.x, p.y), width: 10, height: 18),
        keyakinan: null,
      ));
    }

    return hasil;
  }

  /// Foto sintetis: kertas berderau (175..235 — tidak ada yang lolos ambang
  /// tinta, tidak ada yang silau), kotak centang tercetak, dan tanda silang di
  /// [dicentang].
  img.Image foto({required Set<String> dicentang}) {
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

    final tinta = img.ColorRgb8(25, 25, 30);

    for (final t in template.centang) {
      final k = t.kotak!;
      final x0 = k.x * halaman.w, y0 = k.y * halaman.h;
      final x1 = (k.x + k.w) * halaman.w, y1 = (k.y + k.h) * halaman.h;
      final sudut = [
        proyeksi(x0, y0),
        proyeksi(x1, y0),
        proyeksi(x1, y1),
        proyeksi(x0, y1),
      ];

      for (var i = 0; i < 4; i++) {
        final a = sudut[i], bb = sudut[(i + 1) % 4];
        img.drawLine(
          c,
          x1: a.x.round(),
          y1: a.y.round(),
          x2: bb.x.round(),
          y2: bb.y.round(),
          color: tinta,
          thickness: 2,
        );
      }

      if (dicentang.contains(t.id)) {
        const m = 1.8; // pt masuk dari bingkai
        final p = [
          proyeksi(x0 + m, y0 + m),
          proyeksi(x1 - m, y1 - m),
          proyeksi(x1 - m, y0 + m),
          proyeksi(x0 + m, y1 - m),
        ];
        for (final (a, bb) in [(p[0], p[1]), (p[2], p[3])]) {
          img.drawLine(
            c,
            x1: a.x.round(),
            y1: a.y.round(),
            x2: bb.x.round(),
            y2: bb.y.round(),
            color: img.ColorRgb8(20, 30, 100),
            thickness: 3,
          );
        }
      }
    }

    return c;
  }

  final bacaanSel = [
    for (var i = 0; i < 60; i++) '4,0${i % 10}',
    '25,0',
    '60',
    '25,4',
    '61',
  ];

  group('alur penuh foto → bacaan lokal', () {
    late HasilBacaAsli hasil;
    late MockPembacaSel pembaca;

    setUpAll(() async {
      pembaca = MockPembacaSel(bacaan: bacaanSel);
      hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: pembaca,
      ).baca(foto(dicentang: {}), template: template);
    });

    test('dikenali: kode & revisi tercetak terbaca', () {
      expect(hasil.kodeTerbaca, 'SIDIK-FM-CAL-0509');
      expect(hasil.revisiTerbaca, ': 4');
    });

    test(
      'sel tabel + isian Env. dibaca per potongan; centang TIDAK dibaca',
      () {
        // 60 sel + 4 isian Env.; 9 kotak centang tidak disentuh pembaca.
        expect(template.centang, hasLength(9));
        expect(pembaca.jumlahDibaca, 64);
        expect(hasil.sel, hasLength(60));
        expect(hasil.sel.first.sel.kunci, template.selAsli.first.kunci);
        expect(hasil.sel.first.bacaan.teks, '4,00');
        expect(hasil.sel[9].bacaan.teks, '4,09');
        expect(hasil.isian.map((e) => e.isian.kode), [
          for (final i in template.isian) i.kode,
        ]);
        expect(hasil.isian.map((e) => e.bacaan.teks), [
          '25,0',
          '60',
          '25,4',
          '61',
        ]);
      },
    );

    test('potongan PNG ada di memori: satu per sel dan satu per isian', () {
      expect(hasil.potongan, hasLength(64));
      expect(hasil.potongan[template.selAsli.first.kunci], isNotEmpty);
      expect(
        hasil.potongan[kunciPotonganIsian(template.isian.first.kode)],
        isNotEmpty,
      );
    });
  });

  group('baca sel paralel terbatas (M01)', () {
    late HasilBacaAsli hasil;
    late _PembacaLambat pembaca;

    setUpAll(() async {
      // Panggilan ke-5 melempar; makin belakang dimulai, makin cepat selesai
      // — kalau hasil dipasangkan menurut urutan selesai, angka tertukar.
      pembaca = _PembacaLambat(gagalDi: {5});
      hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: pembaca,
      ).baca(foto(dicentang: {}), template: template);
    });

    test('semua sel & isian dibaca, paling banyak 3 sekaligus', () {
      expect(pembaca.dimulai, 64);
      expect(pembaca.puncak, 3);
    });

    test('bacaan ke-i milik sel ke-i walau selesainya terbalik', () {
      for (var k = 0; k < 60; k++) {
        if (k == 5) continue;
        expect(hasil.sel[k].sel.kunci, template.selAsli[k].kunci);
        expect(hasil.sel[k].bacaan.teks, '$k,5', reason: 'sel $k');
      }
      for (var j = 0; j < 4; j++) {
        expect(hasil.isian[j].isian.kode, template.isian[j].kode);
        expect(hasil.isian[j].bacaan.teks, '${60 + j},5');
      }
    });

    test(
      'sel yang gagal dibaca: kosong (bukan nol), tercatat, sel lain utuh',
      () {
        expect(hasil.sel[5].bacaan.teks, isNull);
        expect(hasil.sel[5].bacaan.keyakinan, isNull);
        expect(hasil.gagalDibaca, {template.selAsli[5].kunci});
        // Potongannya tetap ada untuk ditampilkan di review.
        expect(hasil.potongan[template.selAsli[5].kunci], isNotEmpty);
        expect(hasil.sel.where((s) => s.bacaan.teks != null), hasLength(59));
      },
    );
  });

  group('temuan peninjau M01', () {
    test(
      'bingkai teks terbalik 180° ditolak (bukan dipotong simetris)',
      () async {
        // Kata cetak yang sama, tapi kotaknya diputar 180° terhadap bingkai foto
        // 1900×1500 — persis yang terjadi bila EXIF dibaca beda oleh ML Kit.
        const w = 1900.0, h = 1500.0;
        final terbalik = [
          for (final k in kataCetak())
            (
              teks: k.teks,
              kotak: Rect.fromLTRB(
                w - k.kotak.right,
                h - k.kotak.bottom,
                w - k.kotak.left,
                h - k.kotak.top,
              ),
              keyakinan: k.keyakinan,
            ),
        ];

        final pembaca = MockPembacaSel();
        await expectLater(
          JalankanPindaiAsli(
            halaman: MockPembacaHalaman(terbalik),
            pembaca: pembaca,
          ).baca(img.Image(width: 1900, height: 1500), template: template),
          throwsA(
            isA<PindaiAsliGagal>().having(
              (e) => e.sebab,
              'sebab',
              GagalPindaiAsli.fotoTerbalik,
            ),
          ),
        );
        expect(pembaca.jumlahDibaca, 0, reason: 'tidak satu sel pun dibaca');
      },
    );

    test('sudut mentah: tegak ≈ 0, terbalik ≈ ±180', () {
      expect(sudutMentahSisiAtasDeg(benar, halaman)!.abs(), lessThan(5));
      // R(180°) di bingkai 1900×1500, dikalikan ke kiri `benar`.
      const r = [-1.0, 0.0, 1900.0, 0.0, -1.0, 1500.0, 0.0, 0.0, 1.0];
      final m = benar.m;
      final balik = Homografi([
        for (var i = 0; i < 3; i++)
          for (var j = 0; j < 3; j++)
            r[i * 3] * m[j] + r[i * 3 + 1] * m[3 + j] + r[i * 3 + 2] * m[6 + j],
      ]);
      expect(sudutMentahSisiAtasDeg(balik, halaman)!.abs(), greaterThan(170));
    });

    test(
      'SEMUA sel gagal dibaca → pembacaMati, bukan layar penuh merah',
      () async {
        await expectLater(
          JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak()),
            pembaca: _PembacaLambat(gagalDi: {for (var i = 0; i < 64; i++) i}),
          ).baca(foto(dicentang: {}), template: template),
          throwsA(
            isA<PindaiAsliGagal>().having(
              (e) => e.sebab,
              'sebab',
              GagalPindaiAsli.pembacaMati,
            ),
          ),
        );
      },
    );

    test(
      'pembaca yang memegang ReceivePort tidak ikut terbawa ke isolate',
      () async {
        final pembaca = _PembacaBerPort(MockPembacaSel(bacaan: bacaanSel));
        try {
          final hasil = await JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak()),
            pembaca: pembaca,
          ).baca(foto(dicentang: {}), template: template);
          expect(hasil.potongan, hasLength(64));
        } finally {
          pembaca.port.close();
        }
      },
    );
  });

  group('berhenti sebelum membaca sel', () {
    final kecil = img.Image(width: 40, height: 30);

    Future<void> gagal(
      GagalPindaiAsli sebab, {
      WorksheetTemplate? t,
      List<TeksTerbaca>? kata,
    }) async {
      await expectLater(
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kata ?? kataCetak()),
          pembaca: MockPembacaSel(),
        ).baca(kecil, template: t ?? template),
        throwsA(isA<PindaiAsliGagal>().having((e) => e.sebab, 'sebab', sebab)),
      );
    }

    test('belum siap & mode uji mati', () async {
      await gagal(
        GagalPindaiAsli.belumSiap,
        t: templateDengan({'mode_uji': false, 'siap_pindai': false}),
      );
    });

    test('ada kotak tanpa koordinat → tidak dibaca sama sekali', () async {
      final isian = [...(dataTemplate['isian'] as List)];
      isian[2] = {...isian[2] as Map<String, dynamic>, 'kotak': null};

      await expectLater(
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: MockPembacaSel(),
        ).baca(kecil, template: templateDengan({'isian': isian})),
        throwsA(
          isA<PindaiAsliGagal>()
              .having(
                (e) => e.sebab,
                'sebab',
                GagalPindaiAsli.geometriBelumLengkap,
              )
              .having((e) => e.jumlah, 'jumlah', 1),
        ),
      );
    });

    test('kode formulir tidak terbaca', () async {
      await gagal(
        GagalPindaiAsli.kodeTidakTerbaca,
        kata: kataCetak(denganKode: false),
      );
    });

    test('formulir lain', () async {
      await expectLater(
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman([
            ...kataCetak(denganKode: false),
            (
              teks: 'SIDIK-FM-CAL-0510',
              kotak: const Rect.fromLTWH(0, 0, 5, 5),
              keyakinan: null,
            ),
          ]),
          pembaca: MockPembacaSel(),
        ).baca(kecil, template: template),
        throwsA(
          isA<PindaiAsliGagal>()
              .having((e) => e.sebab, 'sebab', GagalPindaiAsli.formulirLain)
              .having((e) => e.terbaca, 'terbaca', 'SIDIK-FM-CAL-0510'),
        ),
      );
    });

    test(
      'formulir yang menyatakan tanpa revisi tercetak tidak ditahan',
      () async {
        // Lolos syarat revisi → berhenti di tahap sesudahnya (jangkar), bukan di revisi.
        final t = templateDengan({'revisi_tercetak': false});
        expect(t.revisiTercetak, isFalse);
        await expectLater(
          JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak(denganRevisi: false)),
            pembaca: MockPembacaSel(),
          ).baca(kecil, template: t),
          throwsA(
            isA<PindaiAsliGagal>().having(
              (e) => e.sebab,
              'sebab',
              isNot(
                anyOf(
                  GagalPindaiAsli.revisiTidakTerbaca,
                  GagalPindaiAsli.revisiBeda,
                ),
              ),
            ),
          ),
        );
      },
    );

    test('jangkar terlalu sedikit', () async {
      final kode = template.jangkarTeks.firstWhere(
        (j) => j.teks == 'SIDIK-FM-CAL-0509',
      );
      await gagal(
        GagalPindaiAsli.jangkarKurang,
        kata: [
          for (final teks in const ['Thermohygro', 'OWNER', 'Address', 'Usage'])
            (
              teks: teks,
              kotak: kotakFoto(
                template.jangkarTeks.firstWhere((j) => j.teks == teks).kotak,
              ),
              keyakinan: null,
            ),
          (teks: kode.teks, kotak: kotakFoto(kode.kotak), keyakinan: null),
        ],
      );
    });

    test('jangkar cuma di separuh atas lembar', () async {
      await gagal(
        GagalPindaiAsli.jangkarTidakMenyebar,
        kata: [
          for (final k in kataCetak())
            if (benar.invers()!.terapkan((
                      x: k.kotak.center.dx,
                      y: k.kotak.center.dy,
                    ))!.y <
                    halaman.h / 2 ||
                k.teks == 'SIDIK-FM-CAL-0509')
              k,
        ],
      );
    });
  });

  // Keputusan pemilik 27 Nov 2026: formulir dikenali dari judul/kodenya;
  // revisi tercetak hanya CATATAN (`statusRevisi`), bukan gerbang. Tes lama
  // menuntut alur berhenti (revisiBeda / revisiTidakTerbaca); sekarang alur
  // harus jalan sampai selesai pada foto utuh dan statusnya tercatat.
  group('revisi tercetak hanya catatan, bukan gerbang', () {
    Future<HasilBacaAsli> bacaUtuh(List<TeksTerbaca> kata) =>
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kata),
          pembaca: MockPembacaSel(bacaan: bacaanSel),
        ).baca(foto(dicentang: {}), template: template);

    test('revisi tercetak beda → lanjut, dicatat sebagai beda', () async {
      final hasil = await bacaUtuh(kataCetak(revisi: '5'));
      expect(hasil.statusRevisi, StatusRevisiAsli.beda);
      expect(hasil.revisiTerbaca, isNotNull);
      expect(hasil.sel, hasLength(60));
    });

    test('revisi tidak terbaca → lanjut, dicatat tidak terbaca', () async {
      expect(template.revisiTercetak, isTrue);
      final hasil = await bacaUtuh(kataCetak(denganRevisi: false));
      expect(hasil.statusRevisi, StatusRevisiAsli.tidakTerbaca);
      expect(hasil.sel, hasLength(60));
    });

    test('revisi tercetak sama → dicatat sesuai', () async {
      final hasil = await bacaUtuh(kataCetak());
      expect(hasil.statusRevisi, StatusRevisiAsli.sesuai);
    });
  });

  test(
    'foto HP tegak (formulir terbaring) diputar dulu sebelum dibaca',
    () async {
      // Penanda di pojok foto lanskap asli. Diputar -90° jadi foto tegak; yang
      // benar memutarnya +90° — baru tulisan cetaknya terbaca di posisi aslinya.
      final lanskap = img.Image(width: 400, height: 300);
      img.fill(lanskap, color: img.ColorRgb8(200, 200, 200));
      lanskap.setPixelRgb(5, 5, 255, 0, 0);
      final tegak = img.copyRotate(lanskap, angle: -90);
      final jpegPalsu = Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]);

      final pembacaHalaman = _PembacaOrientasi(
        kata: kataCetak(revisi: '5'),
        lebar: 400,
        tinggi: 300,
      );

      // Revisi sengaja beda: bukan lagi gerbang, jadi alurnya TIDAK berhenti
      // dengan revisiBeda dan jalan terus sampai gerbang mutu. Foto 400x300 ini
      // terlalu kecil untuk lolos mutu, jadi yang dinyatakan: berhenti karena
      // mutu (bukan karena revisi). Yang diuji tetap orientasi.
      await expectLater(
        JalankanPindaiAsli(
          halaman: pembacaHalaman,
          pembaca: MockPembacaSel(),
        ).baca(tegak, template: template, jpegAsli: jpegPalsu),
        throwsA(
          isA<PindaiAsliGagal>().having(
            (e) => e.sebab,
            'sebab',
            GagalPindaiAsli.mutu,
          ),
        ),
      );
      expect(pembacaHalaman.dibaca, 1);
      // M01: JPEG asli diteruskan apa adanya ke ML Kit sehalaman, dengan
      // orientasi EXIF yang sama dengan putaran yang dipakai (90° searah
      // jarum jam dari foto tanpa EXIF = orientasi 6).
      expect(pembacaHalaman.asli, hasLength(1));
      expect(identical(pembacaHalaman.asli.single!.jpeg, jpegPalsu), isTrue);
      expect(pembacaHalaman.asli.single!.orientasi, 6);
    },
  );

  group('potongan dicoret tidak dibaca', () {
    const dicoret = 7;

    /// Foto kosong dengan satu bercak tinta padat di tengah sel [dicoret].
    img.Image fotoDicoret() {
      final f = foto(dicentang: {});
      final r = kotakFoto(template.selAsli[dicoret].kotak!);
      img.fillRect(
        f,
        x1: (r.left + r.width * 0.2).round(),
        y1: (r.top + r.height * 0.2).round(),
        x2: (r.right - r.width * 0.2).round(),
        y2: (r.bottom - r.height * 0.2).round(),
        color: img.ColorRgb8(25, 25, 30),
      );

      return f;
    }

    test(
      'sel dicoret: pembaca tidak dipanggil, kosong, masuk gagalDibaca',
      () async {
        final pembaca = MockPembacaSel(bacaan: List.filled(64, '4,00'));
        final hasil = await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: pembaca,
        ).baca(fotoDicoret(), template: template);

        final kunci = template.selAsli[dicoret].kunci;
        expect(pembaca.jumlahDibaca, 63, reason: 'sel dicoret dilewati');
        expect(hasil.sel[dicoret].bacaan.teks, isNull);
        expect(hasil.sel[dicoret].bacaan.keyakinan, isNull);
        expect(hasil.gagalDibaca, {kunci});
        // Potongannya tetap ada untuk ditampilkan di review.
        expect(hasil.potongan[kunci], isNotEmpty);
        expect(
          hasil.sel.where((s) => s.bacaan.teks == '4,00'),
          hasLength(59),
          reason: 'sel lain utuh',
        );
      },
    );

    test('kertas kosong: tidak ada sel yang dilewati', () async {
      final pembaca = MockPembacaSel(bacaan: List.filled(64, '4,00'));
      final hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: pembaca,
      ).baca(foto(dicentang: {}), template: template);

      expect(pembaca.jumlahDibaca, 64);
      expect(hasil.gagalDibaca, isEmpty);
    });

    test('digit "0" tinta bersih di satu sel: tetap dibaca', () async {
      final f = foto(dicentang: {});
      final r = kotakFoto(template.selAsli[dicoret].kotak!);
      final tinggi = r.height * 0.6;
      final cx = r.center.dx, cy = r.center.dy;
      final tebal = (tinggi * 0.14).round();
      const n = 36;
      for (var i = 0; i < n; i++) {
        final a1 = 2 * math.pi * i / n, a2 = 2 * math.pi * (i + 1) / n;
        img.drawLine(
          f,
          x1: (cx + tinggi * 0.3 * math.cos(a1)).round(),
          y1: (cy + tinggi * 0.5 * math.sin(a1)).round(),
          x2: (cx + tinggi * 0.3 * math.cos(a2)).round(),
          y2: (cy + tinggi * 0.5 * math.sin(a2)).round(),
          color: img.ColorRgb8(25, 25, 30),
          thickness: tebal,
        );
      }
      expect(
        f.getPixel((cx - tinggi * 0.3).round(), cy.round()).r,
        lessThan(60),
        reason: 'tinta benar-benar tergambar',
      );
      final pembaca = MockPembacaSel(bacaan: List.filled(64, '4,00'));
      final hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: pembaca,
      ).baca(f, template: template);

      expect(pembaca.jumlahDibaca, 64);
      expect(hasil.gagalDibaca, isEmpty);
    });

    test('pembaca mesin: sel dicoret tidak sampai ke bacaMesin', () async {
      final pembaca = _PembacaMesinPalsu();
      final hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: pembaca,
      ).baca(fotoDicoret(), template: template);

      expect(pembaca.denganPotong + pembaca.tanpaPotong, 63);
      expect(hasil.gagalDibaca, {template.selAsli[dicoret].kunci});
    });

    test(
      'semua sel yang DIBACA gagal + satu sel dicoret: pembacaMati',
      () async {
        await expectLater(
          JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak()),
            pembaca: _PembacaLambat(gagalDi: {for (var i = 0; i < 63; i++) i}),
          ).baca(fotoDicoret(), template: template),
          throwsA(
            isA<PindaiAsliGagal>().having(
              (e) => e.sebab,
              'sebab',
              GagalPindaiAsli.pembacaMati,
            ),
          ),
        );
      },
    );

    test('sebagian sel gagal + satu dicoret: bukan pembacaMati', () async {
      final hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: _PembacaLambat(gagalDi: {for (var i = 0; i < 62; i++) i}),
      ).baca(fotoDicoret(), template: template);

      expect(hasil.gagalDibaca, hasLength(63));
    });

    test(
      'detektor mati di SEMUA sel: pembacaMati, bukan formulir kosong',
      () async {
        await expectLater(
          JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak()),
            pembaca: MockPembacaSel(bacaan: List.filled(64, '4,00')),
            cariCoretanFn: (gambar) async =>
                (coretan: <String>{}, gagal: gambar.keys.toSet()),
          ).baca(foto(dicentang: {}), template: template),
          throwsA(
            isA<PindaiAsliGagal>().having(
              (e) => e.sebab,
              'sebab',
              GagalPindaiAsli.pembacaMati,
            ),
          ),
        );
      },
    );

    test(
      'detektor gagal di satu sel: tidak dibaca, gagalDibaca, BUKAN dicoret',
      () async {
        final kunci = template.selAsli[dicoret].kunci;
        final pembaca = MockPembacaSel(bacaan: List.filled(64, '4,00'));
        final hasil = await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: pembaca,
          cariCoretanFn: (gambar) async =>
              (coretan: <String>{}, gagal: {kunci}),
        ).baca(foto(dicentang: {}), template: template);

        expect(pembaca.jumlahDibaca, 63, reason: 'sel gagal-detektor dilewati');
        expect(hasil.gagalDibaca, {kunci});
        expect(hasil.dicoret, isEmpty, reason: 'galat detektor bukan coretan');
        expect(hasil.sel[dicoret].bacaan.teks, isNull);
        expect(hasil.sel[dicoret].bacaan.keyakinan, isNull);
      },
    );

    test('semua sel dicoret: tidak melempar, semuanya gagalDibaca', () async {
      final f = foto(dicentang: {});

      void coret(KotakSel k, {required double mx, required double my}) {
        final r = kotakFoto(k);
        img.fillRect(
          f,
          x1: (r.left + r.width * mx).round(),
          y1: (r.top + r.height * my).round(),
          x2: (r.right - r.width * mx).round(),
          y2: (r.bottom - r.height * my).round(),
          color: img.ColorRgb8(25, 25, 30),
        );
      }

      for (final s in template.selAsli) {
        coret(s.kotak!, mx: 0.2, my: 0.2);
      }
      // Isian Env. juga masuk antrean baca yang sama. Kotaknya pipih (~12 pt
      // tinggi, ~78 pt lebar) dan foto miring 2 derajat: bercak lebar yang
      // sejajar sumbu foto jadi miring di potongan dan menyentuh tepinya
      // (tepi sengaja tidak dinilai detektor). Bercak dipersempit.
      for (final i in template.isian) {
        coret(i.kotak!, mx: 0.35, my: 0.3);
      }
      final pembaca = MockPembacaSel(bacaan: List.filled(64, '4,00'));
      final hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: pembaca,
      ).baca(f, template: template);

      expect(pembaca.jumlahDibaca, 0);
      expect(
        hasil.gagalDibaca,
        hasLength(template.selAsli.length + template.isian.length),
      );
    });

    test(
      'hasil.dicoret: hanya potongan dicoret, bagian dari gagalDibaca',
      () async {
        final hasil = await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: MockPembacaSel(bacaan: List.filled(64, '4,00')),
        ).baca(fotoDicoret(), template: template);

        final kunci = template.selAsli[dicoret].kunci;
        expect(hasil.dicoret, {kunci});
        expect(hasil.gagalDibaca, containsAll(hasil.dicoret));
      },
    );

    group('cariCoretan: galat detektor BUKAN coretan', () {
      final potongan = {
        'a': img.Image(width: 4, height: 4),
        'b': img.Image(width: 4, height: 4),
        'c': img.Image(width: 4, height: 4),
      };

      test(
        'detektor melempar di satu potongan: masuk gagal, bukan coretan',
        () {
          final hasil = cariCoretan(potongan, (p) {
            if (identical(p, potongan['b'])) throw StateError('detektor rusak');

            return identical(p, potongan['a']);
          });

          expect(hasil.coretan, {'a'});
          expect(hasil.gagal, {'b'});
        },
      );

      test('potongan sehat tetap dinilai walau tetangganya gagal', () {
        final hasil = cariCoretan(potongan, (p) {
          if (identical(p, potongan['a'])) throw StateError('detektor rusak');

          return identical(p, potongan['c']);
        });

        expect(hasil.gagal, {'a'});
        expect(hasil.coretan, {'c'});
      });

      test(
        'detektor mati total: semua gagal, tidak ada yang dianggap coretan',
        () {
          final hasil = cariCoretan(potongan, (_) => throw StateError('mati'));

          expect(hasil.coretan, isEmpty);
          expect(hasil.gagal, {'a', 'b', 'c'});
        },
      );

      test('detektor sehat: tidak ada yang gagal', () {
        final hasil = cariCoretan(potongan, (_) => false);

        expect(hasil.coretan, isEmpty);
        expect(hasil.gagal, isEmpty);
      });
    });

    test('kertas kosong: dicoret kosong', () async {
      final hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: MockPembacaSel(bacaan: List.filled(64, '4,00')),
      ).baca(foto(dicentang: {}), template: template);

      expect(hasil.dicoret, isEmpty);
    });

    test(
      'status per sel (K4): sel dicoret LOW_CONFIDENCE, sel lain tidak ikut',
      () async {
        // Bacaan 4,00 untuk semua sel yang dibaca; sel dicoret dilewati.
        final hasil = await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: MockPembacaSel(bacaan: List.filled(64, '4,00')),
        ).baca(fotoDicoret(), template: template);

        final status = statusSelDariHasilBaca(hasil);

        final kunci = template.selAsli[dicoret].kunci;
        expect(status[kunci]!.status, StatusSelBaca.lowConfidence);
        expect(status[kunci]!.alasan, {AlasanStatusSel.coretan});
        expect(
          status.entries.where(
            (e) => e.value.alasan.contains(AlasanStatusSel.coretan),
          ),
          hasLength(1),
          reason: 'hanya satu sel dicoret',
        );
        // Satu entri per sel tabel dan per isian, tanpa yang hilang.
        expect(
          status,
          hasLength(template.selAsli.length + template.isian.length),
        );
        // Teks sel dicoret tidak pernah diisi, apa pun statusnya.
        expect(hasil.sel[dicoret].bacaan.teks, isNull);
      },
    );

    test(
      'status per sel (K4): kertas kosong tanpa bacaan: NOT_FOUND',
      () async {
        final hasil = await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: MockPembacaSel(),
        ).baca(foto(dicentang: {}), template: template);

        final status = statusSelDariHasilBaca(hasil);

        expect(status.values.map((s) => s.status).toSet(), {
          StatusSelBaca.notFound,
        });
      },
    );
  });

  group('format sel diteruskan ke pembaca berformat (mesin angka)', () {
    final aturanServer = {
      'tipe': 'desimal',
      'desimal': 2,
      'min': 0,
      'maks': 14,
      'izinkan_minus': false,
    };
    final selDenganAturan = {
      for (final e in (dataTemplate['sel'] as Map<String, dynamic>).entries)
        e.key: {...(e.value as Map<String, dynamic>), 'aturan': aturanServer},
    };

    test('sel tabel membawa aturan templat; isian Env. tanpa aturan', () async {
      final pembaca = _PembacaBerformatPalsu();
      await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: pembaca,
      ).baca(
        foto(dicentang: {}),
        template: templateDengan({'sel': selDenganAturan}),
      );

      expect(pembaca.denganFormat, 60);
      expect(pembaca.tanpaFormat, 4, reason: 'empat isian Env.');
      expect(pembaca.formatDiterima.every((a) => a.desimal == 2), isTrue);
      expect(
        pembaca.formatDiterima.every((a) => !a.bolehNegatif),
        isTrue,
        reason: 'izinkan_minus false dan min 0',
      );
      expect(pembaca.biasaDipanggil, 0, reason: 'jalur berformat dipakai');
    });

    test(
      'templat tanpa desimal -> aturan null (mesin angka tidak dipakai)',
      () async {
        final pembaca = _PembacaBerformatPalsu();
        await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: pembaca,
        ).baca(foto(dicentang: {}), template: template);

        expect(pembaca.denganFormat, 0);
        expect(pembaca.tanpaFormat, 64);
      },
    );

    test(
      'pembaca mesin: sel ber-format menerima hasil PemotongSel; isian tidak',
      () async {
        final pembaca = _PembacaMesinPalsu();
        await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: pembaca,
        ).baca(
          foto(dicentang: {}),
          template: templateDengan({'sel': selDenganAturan}),
        );

        expect(pembaca.denganPotong, 60);
        expect(pembaca.tanpaPotong, 4, reason: 'empat isian Env.');
        expect(pembaca.potongDiterima, hasLength(60));
        // Halaman sintetis kertas berderau + kotak centang: tidak ada tulisan
        // milik baris di dalam sel angka, kecuali bila geometri meleset.
        expect(
          pembaca.potongDiterima.where((p) => p.takYakin),
          isEmpty,
          reason: 'pemotong tidak ragu pada sel kosong',
        );
      },
    );

    test(
      'templat tanpa format sel: pemotong tidak dijalankan sama sekali',
      () async {
        final pembaca = _PembacaMesinPalsu();
        await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataCetak()),
          pembaca: pembaca,
        ).baca(foto(dicentang: {}), template: template);

        expect(pembaca.denganPotong, 0);
        expect(pembaca.tanpaPotong, 64);
      },
    );

    test(
      'sel bertinta tanpa bacaan masuk gagalDibaca (review MERAH kosong) dan '
      'TIDAK dihitung sebagai pembaca mati',
      () async {
        // Semua 64 sel ditandai: bila ikut hitungan galat baca, pindai ini
        // melempar `pembacaMati`. Yang benar: lolos, semua kuncinya ada di
        // gagalDibaca supaya review tidak membuangnya diam-diam.
        final hasil =
            await JalankanPindaiAsli(
              halaman: MockPembacaHalaman(kataCetak()),
              pembaca: _PembacaMesinPalsu(tandai: true),
            ).baca(
              foto(dicentang: {}),
              template: templateDengan({'sel': selDenganAturan}),
            );

        expect(hasil.gagalDibaca, hasLength(64));
        expect(
          hasil.gagalDibaca,
          containsAll([for (final b in hasil.sel) b.sel.kunci]),
        );
        expect(
          hasil.sel.every((b) => b.bacaan.teks == null),
          isTrue,
          reason: 'tidak ada teks karangan',
        );
      },
    );

    test(
      'pemotong MELEMPAR: pindai tidak jatuh, jalur lama dipakai, dan tidak senyap',
      () async {
        final pembaca = _PembacaMesinPalsu();
        final hasil =
            await JalankanPindaiAsli(
              halaman: MockPembacaHalaman(kataCetak()),
              pembaca: pembaca,
              potongSemua: _potongMelempar,
            ).baca(
              foto(dicentang: {}),
              template: templateDengan({'sel': selDenganAturan}),
            );

        expect(hasil.pemotongGagal, isTrue, reason: 'penanda diagnostik');
        expect(pembaca.denganPotong, 0, reason: 'tak ada hasil pemotong');
        expect(
          pembaca.tanpaPotong,
          64,
          reason: 'semua sel tetap dibaca, tanpa potongan mesin',
        );
        expect(hasil.sel, hasLength(60));
        expect(hasil.gagalDibaca, isEmpty, reason: 'bukan galat baca sel');
      },
    );

    test('pemotong sehat: pemotongGagal false', () async {
      final hasil =
          await JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak()),
            pembaca: _PembacaMesinPalsu(),
          ).baca(
            foto(dicentang: {}),
            template: templateDengan({'sel': selDenganAturan}),
          );

      expect(hasil.pemotongGagal, isFalse);
    });

    test('pembaca biasa (ML Kit): pemotong tidak dipanggil sama sekali, '
        'pemotongGagal false', () async {
      final hasil =
          await JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak()),
            pembaca: MockPembacaSel(bacaan: bacaanSel),
            potongSemua: _potongMelempar,
          ).baca(
            foto(dicentang: {}),
            template: templateDengan({'sel': selDenganAturan}),
          );

      expect(hasil.pemotongGagal, isFalse);
    });

    test('sel yang tidak ditandai tidak masuk gagalDibaca', () async {
      final hasil =
          await JalankanPindaiAsli(
            halaman: MockPembacaHalaman(kataCetak()),
            pembaca: _PembacaMesinPalsu(),
          ).baca(
            foto(dicentang: {}),
            template: templateDengan({'sel': selDenganAturan}),
          );

      expect(hasil.gagalDibaca, isEmpty);
    });

    test('pembaca biasa tetap dipanggil lewat baca()', () async {
      final biasa = MockPembacaSel(bacaan: bacaanSel);
      await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: biasa,
      ).baca(
        foto(dicentang: {}),
        template: templateDengan({'sel': selDenganAturan}),
      );

      expect(biasa.jumlahDibaca, 64);
    });
  });

  // Cadangan perataan dari garis tabel (DeteksiGridTanpaTemplat +
  // GeometriDariGrid) saat jangkar teks gagal. Foto sintetis: tabel pH
  // tercetak digambar di posisi geometrinya (plus kolom label dan baris judul
  // yang tidak ada di templat), dua sel diberi tinta. Akurasi di foto asli
  // TIDAK diuji di sini (belum terukur).
  group('cadangan grid saat jangkar teks gagal', () {
    const ditandai = {
      'sebelum_adjustment|2|3|suhu',
      'sesudah_adjustment|3|4|pembacaan',
    };

    img.Image fotoTabel({bool garis = true}) {
      final c = foto(dicentang: {});
      final tinta = img.ColorRgb8(25, 25, 30);
      void garisPt(double xa, double ya, double xb, double yb) {
        final a = proyeksi(xa, ya), b = proyeksi(xb, yb);
        img.drawLine(
          c,
          x1: a.x.round(),
          y1: a.y.round(),
          x2: b.x.round(),
          y2: b.y.round(),
          color: tinta,
          thickness: 2,
        );
      }

      final perTabel = <String, List<SelTemplateAsli>>{};
      for (final s in template.selAsli) {
        (perTabel[s.tabelId] ??= []).add(s);
      }

      for (final sel in perTabel.values) {
        final xs = <double>{}, ys = <double>{};
        for (final s in sel) {
          final k = s.kotak!;
          xs
            ..add((k.x * halaman.w * 10).round() / 10)
            ..add(((k.x + k.w) * halaman.w * 10).round() / 10);
          ys
            ..add((k.y * halaman.h * 10).round() / 10)
            ..add(((k.y + k.h) * halaman.h * 10).round() / 10);
        }
        final x0 = xs.reduce(math.min) - 70; // kolom label
        final x1 = xs.reduce(math.max);
        final y0 = ys.reduce(math.min) - 20; // baris judul
        final y1 = ys.reduce(math.max);
        if (garis) {
          for (final x in {...xs, x0}) {
            garisPt(x, y0, x, y1);
          }
          for (final y in {...ys, y0}) {
            garisPt(x0, y, x1, y);
          }
        }
      }

      for (final s in template.selAsli) {
        if (!ditandai.contains(s.kunci)) continue;
        final k = s.kotak!;
        final cx = (k.x + k.w / 2) * halaman.w;
        final cy = (k.y + k.h / 2) * halaman.h;
        final a = proyeksi(cx - 6, cy - 4), b = proyeksi(cx + 6, cy + 4);
        img.fillRect(
          c,
          x1: a.x.round(),
          y1: a.y.round(),
          x2: b.x.round(),
          y2: b.y.round(),
          color: tinta,
        );
      }

      return c;
    }

    // Lima kata cetak saja (sama dengan tes "jangkar terlalu sedikit"):
    // formulir tetap dikenali dari kodenya, jangkar < 8.
    final kode = template.jangkarTeks.firstWhere(
      (j) => j.teks == 'SIDIK-FM-CAL-0509',
    );
    final kataSedikit = <TeksTerbaca>[
      for (final teks in const ['Thermohygro', 'OWNER', 'Address', 'Usage'])
        (
          teks: teks,
          kotak: kotakFoto(
            template.jangkarTeks.firstWhere((j) => j.teks == teks).kotak,
          ),
          keyakinan: null,
        ),
      (teks: kode.teks, kotak: kotakFoto(kode.kotak), keyakinan: null),
    ];

    Future<HasilCariCoretan> tanpaCoretan(Map<String, img.Image> g) async =>
        (coretan: <String>{}, gagal: <String>{});

    Set<String> bertinta(HasilBacaAsli h) => {
      for (final b in h.sel)
        if (b.bacaan.teks != null) b.sel.kunci,
    };

    test(
      'jangkar kurang + garis tabel cocok: sel dibaca dari grid, '
      'tinta jatuh di sel yang benar, hasil ditandai geometriDariGrid',
      () async {
        final hasil = await JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataSedikit),
          pembaca: _PembacaTinta(),
          cariCoretanFn: tanpaCoretan,
        ).baca(fotoTabel(), template: template);

        expect(hasil.geometriDariGrid, isTrue);
        expect(hasil.sel, hasLength(60));
        expect(bertinta(hasil), ditandai);

        // Status per sel: bacaan lewat grid tidak pernah `extracted`.
        final status = statusSelDariHasilBaca(hasil);
        for (final k in ditandai) {
          expect(status[k]!.status, StatusSelBaca.needsValidation);
          expect(status[k]!.alasan, contains(AlasanStatusSel.geometriCadangan));
        }
      },
    );

    test('jalur jangkar pada foto yang sama memberi sel bertinta yang sama, '
        'tanpa memanggil pencari grid', () async {
      var dipanggil = 0;
      final hasil = await JalankanPindaiAsli(
        halaman: MockPembacaHalaman(kataCetak()),
        pembaca: _PembacaTinta(),
        cariCoretanFn: tanpaCoretan,
        cariGridFn: (c) async {
          dipanggil++;
          return null;
        },
      ).baca(fotoTabel(), template: template);

      expect(dipanggil, 0);
      expect(hasil.geometriDariGrid, isFalse);
      expect(bertinta(hasil), ditandai);
      final status = statusSelDariHasilBaca(hasil);
      expect(
        status['sebelum_adjustment|2|3|suhu']!.alasan,
        isNot(contains(AlasanStatusSel.geometriCadangan)),
      );
    });

    test('jangkar kurang tanpa garis tabel: tetap jangkarKurang', () async {
      await expectLater(
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataSedikit),
          pembaca: _PembacaTinta(),
          cariCoretanFn: tanpaCoretan,
        ).baca(fotoTabel(garis: false), template: template),
        throwsA(
          isA<PindaiAsliGagal>()
              .having((e) => e.sebab, 'sebab', GagalPindaiAsli.jangkarKurang)
              .having((e) => e.jumlah, 'jumlah', lessThan(8)),
        ),
      );
    });

    test('pencari grid tidak menemukan apa-apa: sebab jangkar semula '
        '(tidak menyebar) tidak berubah', () async {
      await expectLater(
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman([
            for (final k in kataCetak())
              if (benar.invers()!.terapkan((
                        x: k.kotak.center.dx,
                        y: k.kotak.center.dy,
                      ))!.y <
                      halaman.h / 2 ||
                  k.teks == 'SIDIK-FM-CAL-0509')
                k,
          ]),
          pembaca: _PembacaTinta(),
          cariCoretanFn: tanpaCoretan,
          cariGridFn: (c) async => null,
        ).baca(fotoTabel(), template: template),
        throwsA(
          isA<PindaiAsliGagal>().having(
            (e) => e.sebab,
            'sebab',
            GagalPindaiAsli.jangkarTidakMenyebar,
          ),
        ),
      );
    });

    test('foto TERBALIK lewat jalur grid: ditolak, tidak dibaca', () async {
      final tegak = fotoTabel();
      final terbalik = img.copyRotate(tegak, angle: 180);
      Rect balik(Rect r) => Rect.fromLTRB(
        tegak.width - 1 - r.right,
        tegak.height - 1 - r.bottom,
        tegak.width - 1 - r.left,
        tegak.height - 1 - r.top,
      );

      await expectLater(
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman([
            for (final k in kataSedikit)
              (teks: k.teks, kotak: balik(k.kotak), keyakinan: null),
          ]),
          pembaca: _PembacaTinta(),
          cariCoretanFn: tanpaCoretan,
        ).baca(terbalik, template: template),
        throwsA(
          isA<PindaiAsliGagal>().having(
            (e) => e.sebab,
            'sebab',
            anyOf(GagalPindaiAsli.jangkarKurang, GagalPindaiAsli.fotoTerbalik),
          ),
        ),
      );
    });

    test('detektor grid melempar galat: sebab jangkar semula (foto ulang), '
        'bukan galat umum', () async {
      await expectLater(
        JalankanPindaiAsli(
          halaman: MockPembacaHalaman(kataSedikit),
          pembaca: _PembacaTinta(),
          cariCoretanFn: tanpaCoretan,
          cariGridFn: (c) async => throw StateError('isolate mati'),
        ).baca(fotoTabel(), template: template),
        throwsA(
          isA<PindaiAsliGagal>().having(
            (e) => e.sebab,
            'sebab',
            GagalPindaiAsli.jangkarKurang,
          ),
        ),
      );
    });

    test(
      'jangkar tidak menyebar + garis tabel cocok: juga lewat grid',
      () async {
        final hasil = await JalankanPindaiAsli(
          halaman: MockPembacaHalaman([
            for (final k in kataCetak())
              if (benar.invers()!.terapkan((
                        x: k.kotak.center.dx,
                        y: k.kotak.center.dy,
                      ))!.y <
                      halaman.h / 2 ||
                  k.teks == 'SIDIK-FM-CAL-0509')
                k,
          ]),
          pembaca: _PembacaTinta(),
          cariCoretanFn: tanpaCoretan,
        ).baca(fotoTabel(), template: template);

        expect(hasil.geometriDariGrid, isTrue);
        expect(bertinta(hasil), ditandai);
      },
    );
  });
}

/// Pembaca berformat tiruan: mencatat aturan format yang diterima per sel.
class _PembacaBerformatPalsu implements PembacaSelBerformat {
  int denganFormat = 0;
  int tanpaFormat = 0;
  int biasaDipanggil = 0;
  final formatDiterima = <AturanFormatSel>[];

  @override
  Future<BacaanSel> bacaBerformat(
    img.Image potongan,
    AturanFormatSel? aturan,
  ) async {
    if (aturan == null) {
      tanpaFormat++;
    } else {
      denganFormat++;
      formatDiterima.add(aturan);
    }

    return (teks: null, keyakinan: null, didalamKotak: true);
  }

  @override
  Future<BacaanSel> baca(img.Image potongan) async {
    biasaDipanggil++;

    return (teks: null, keyakinan: null, didalamKotak: true);
  }

  @override
  Future<void> tutup() async {}
}

/// Pemotong yang rusak (fungsi puncak: dikirim ke isolate perataan).
List<HasilPotongSel> _potongMelempar(
  img.Image halaman,
  List<KotakPiksel> kotak,
) => throw StateError('pemotong rusak (uji)');

/// Pembaca mesin angka tiruan: mencatat hasil `PemotongSel` yang diterima per
/// sel dan (bila [tandai]) menyatakan semua sel bertinta tanpa bacaan.
class _PembacaMesinPalsu implements PembacaSelMesin {
  _PembacaMesinPalsu({this.tandai = false});

  final bool tandai;
  int denganPotong = 0;
  int tanpaPotong = 0;
  final potongDiterima = <HasilPotongSel>[];

  @override
  Future<BacaanSelMesin> bacaMesin(
    img.Image potongan,
    HasilPotongSel? potong,
    AturanFormatSel? aturan,
  ) async {
    if (potong == null) {
      tanpaPotong++;
    } else {
      denganPotong++;
      potongDiterima.add(potong);
    }

    return (
      bacaan: (teks: null, keyakinan: null, didalamKotak: true),
      perluCekTanpaBacaan: tandai,
    );
  }

  @override
  Future<BacaanSel> bacaBerformat(
    img.Image potongan,
    AturanFormatSel? aturan,
  ) => throw StateError('pembaca mesin harus lewat bacaMesin');

  @override
  Future<BacaanSel> baca(img.Image potongan) =>
      throw StateError('pembaca mesin harus lewat bacaMesin');

  @override
  Future<void> tutup() async {}
}

/// ML Kit tiruan yang cuma "bisa membaca" foto di orientasi aslinya —
/// dikenali dari penanda merah di pojok kiri-atas.
class _PembacaOrientasi implements PembacaHalaman {
  _PembacaOrientasi({
    required this.kata,
    required this.lebar,
    required this.tinggi,
  });

  final List<TeksTerbaca> kata;
  final int lebar;
  final int tinggi;
  int dibaca = 0;
  final asli = <FotoAsli?>[];

  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async {
    dibaca++;
    this.asli.add(asli);
    final tegak =
        citra.width == lebar &&
        citra.height == tinggi &&
        citra.getPixel(5, 5).r == 255;

    return tegak ? kata : const [];
  }

  @override
  Future<void> tutup() async {}
}

/// Pembaca sel tiruan yang LAMBAT: panggilan ke-i selesai sesudah
/// (70 - i) ms, jadi yang dimulai belakangan selesai duluan. Mencatat puncak
/// pembacaan yang berjalan bersamaan.
class _PembacaLambat implements PembacaSel {
  _PembacaLambat({this.gagalDi = const {}});

  final Set<int> gagalDi;
  int dimulai = 0;
  int _jalan = 0;
  int puncak = 0;

  @override
  Future<BacaanSel> baca(img.Image potongan) async {
    final i = dimulai++;
    _jalan++;
    if (_jalan > puncak) puncak = _jalan;
    try {
      await Future<void>.delayed(Duration(milliseconds: 70 - i));
      if (gagalDi.contains(i)) throw StateError('ML Kit gagal di $i');
      // Bacaan berbentuk angka (bukan 'v$i'): sejak 4 Des 2026 bacaan bukan
      // angka diputuskan tak terbaca oleh mesin (normalisasi), jadi token
      // pengenal urutan harus angka unik.
      return (teks: '$i,5', keyakinan: null, didalamKotak: true);
    } finally {
      _jalan--;
    }
  }

  @override
  Future<void> tutup() async {}
}

/// Pembaca yang memegang objek TIDAK bisa dikirim antar-isolate. Kalau ada
/// closure `Isolate.run` yang ikut membawa konteks berisi pembaca, pindai
/// gagal "unsendable".
class _PembacaBerPort implements PembacaSel {
  _PembacaBerPort(this.dalam);

  final PembacaSel dalam;
  final port = ReceivePort();

  @override
  Future<BacaanSel> baca(img.Image potongan) => dalam.baca(potongan);

  @override
  Future<void> tutup() async {}
}

/// Pembaca tiruan yang "membaca" tinta: `'1'` bila bagian tengah potongan
/// (sepertiga lebar dan tinggi) sebagian besar gelap, selain itu kosong.
/// Membuktikan LETAK potongan, bukan pengenalan angka.
class _PembacaTinta implements PembacaSel {
  @override
  Future<BacaanSel> baca(img.Image potongan) async {
    final x0 = potongan.width ~/ 3, x1 = potongan.width * 2 ~/ 3;
    final y0 = potongan.height ~/ 3, y1 = potongan.height * 2 ~/ 3;
    var gelap = 0, total = 0;
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        total++;
        if (potongan.getPixel(x, y).luminance < 100) gelap++;
      }
    }

    return (
      teks: total > 0 && gelap / total > 0.5 ? '1' : null,
      keyakinan: null,
      didalamKotak: true,
    );
  }

  @override
  Future<void> tutup() async {}
}
