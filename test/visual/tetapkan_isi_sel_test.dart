import 'package:flutter_test/flutter_test.dart';

import 'package:sidik_calibration/services/ocr_angka/aturan_format_sel.dart';
import 'package:sidik_calibration/services/visual/rapikan_sel.dart';
import 'package:sidik_calibration/services/visual/tetapkan_isi_sel.dart';

/// Pemetaan spasial dengan fixture SINTETIS berlabel (label agen, bukan label
/// lab). Satu baris tabel "Temperature" 4 kotak, kotak 90 x 40 px:
///
/// | Kotak | Di kertas                         | Harapan                 |
/// |-------|-----------------------------------|-------------------------|
/// | 1     | 25,4                              | 25,4                    |
/// | 2     | kosong                            | kosong                  |
/// | 3     | 25,6 dicoret, 25,8 di atasnya      | 25,8 (pengganti, ragu)  |
/// | 4     | 25,8 menembus garis kanan         | 25,8 (keluar kotak)     |
/// | 5     | -0,5 (minus)                      | -0,5                    |
/// | 6     | 0,05 (dua desimal)                | 0,05                    |
void main() {
  final f1 = AturanFormatSel(desimal: 1, bolehNegatif: true);
  final f2 = AturanFormatSel(desimal: 2, bolehNegatif: false);

  KotakPx kotak(int i) => (x: 100.0 * i, y: 0.0, w: 90.0, h: 40.0);

  ElemenHalaman el(
    String t,
    double x,
    double y, {
    double w = 40,
    double h = 22,
    double? k = 0.92,
    bool coret = false,
  }) =>
      (teks: t, kotak: (x: x, y: y, w: w, h: h), keyakinan: k, dicoret: coret);

  /// Elemen satu halaman (sudah di kanvas), pemilik = pusat di kotak mana.
  final halaman = <ElemenHalaman>[
    el('25,4', 20, 9), // kotak 0
    // kotak 1 kosong
    el('25,6', 220, 12, coret: true), // kotak 2: dicoret
    el('25,8', 222, -14), // pengganti, di atas garis kotak 2 (di luar kotak)
    el('25,8', 335, 9, w: 100), // kotak 3: menembus garis kanan (335..435)
    el('-0,5', 420, 9), // kotak 4
    el('0,05', 520, 9), // kotak 5
  ];

  IsiSel putuskan(
    int i, {
    AturanFormatSel? f,
    BacaanPotongan? sel,
    bool tinta = true,
  }) {
    final s = kotak(i);
    final milik = [
      for (final e in halaman)
        if (pusatDiDalam(e.kotak, s)) e,
    ];
    bool dimiliki(ElemenHalaman e) =>
        List.generate(6, kotak).any((k) => pusatDiDalam(e.kotak, k));

    return tetapkanIsiSel(
      sel: s,
      milik: milik,
      sekitar: [
        for (final e in halaman)
          if (!dimiliki(e)) e,
      ],
      adaTinta: tinta,
      selDicoret: milik.any((e) => e.dicoret),
      bacaanSel: sel,
      format: f ?? f1,
    );
  }

  test('kotak 1: 25,4 masuk sebagai angka, tanpa bacaan potongan', () {
    final r = putuskan(0);
    expect(r.status, StatusIsiSel.angka);
    expect(r.teks, '25,4');
    expect(r.butuhBacaSel, isFalse);
  });

  test('kotak 2 kosong tetap kosong (tidak meminjam tetangga)', () {
    final pertama = putuskan(1, tinta: false);
    // Tanpa elemen: potongan tetap dibaca dulu (tulisan tipis), bukan ditebak.
    expect(pertama.butuhBacaSel, isTrue);
    final r = putuskan(1, tinta: false, sel: (teks: '', keyakinan: null));
    expect(r.status, StatusIsiSel.kosong);
    expect(r.teks, isNull);
  });

  test(
    'kotak 3: angka dicoret + pengganti di luar kotak → pengganti, ragu',
    () {
      final r = putuskan(2);
      expect(r.status, StatusIsiSel.dicoretDenganPengganti);
      expect(r.teks, '25,8');
      expect(r.keyakinan, lessThanOrEqualTo(keyakinanRagu));
    },
  );

  test('dicoret tanpa pengganti → kosong, tidak memasukkan angka lama', () {
    final r = tetapkanIsiSel(
      sel: kotak(2),
      milik: [el('25,6', 220, 12, coret: true)],
      adaTinta: true,
      selDicoret: true,
      format: f1,
    );
    expect(r.status, StatusIsiSel.dicoretTanpaPengganti);
    expect(r.teks, isNull);
  });

  test('sel tampak dicoret tetapi elemen mana yang batal tidak terbukti → '
      'tak terbaca (angka yang terbaca bisa justru yang dicoret)', () {
    final r = tetapkanIsiSel(
      sel: kotak(2),
      milik: [el('25,6', 220, 12)],
      adaTinta: true,
      selDicoret: true,
      format: f1,
    );
    expect(r.status, StatusIsiSel.takTerbaca);
    expect(r.teks, isNull);
  });

  test('dua pengganti berbeda → tak terbaca, tidak memilih', () {
    final r = tetapkanIsiSel(
      sel: kotak(2),
      milik: [el('25,6', 220, 12, coret: true), el('25,7', 262, 12)],
      sekitar: [el('25,8', 222, -14)],
      adaTinta: true,
      selDicoret: true,
      format: f1,
    );
    expect(r.status, StatusIsiSel.takTerbaca);
  });

  test('kotak 4: tulisan keluar kotak tetap milik kotaknya, ditandai ragu', () {
    final pertama = putuskan(3);
    expect(pertama.butuhBacaSel, isTrue, reason: 'ragu → saksi kedua');
    final r = putuskan(3, sel: (teks: '25,8', keyakinan: 0.8));
    expect(r.status, StatusIsiSel.ragu);
    expect(r.teks, '25,8');
    expect(r.keluarKotak, isTrue);
  });

  test('saksi potongan tidak sepakat → tak terbaca (tidak dikarang)', () {
    final r = putuskan(3, sel: (teks: '26,8', keyakinan: 0.8));
    expect(r.status, StatusIsiSel.takTerbaca);
    expect(r.teks, isNull);
  });

  test('kotak 5: minus dipertahankan', () {
    expect(putuskan(4).teks, '-0,5');
  });

  test('kotak 6: dua desimal 0,05 tidak berubah jadi 0,5', () {
    expect(putuskan(5, f: f2).teks, '0,05');
  });

  test('dua nilai aktif berbeda di satu kotak tanpa coretan → tak terbaca', () {
    final r = tetapkanIsiSel(
      sel: kotak(0),
      milik: [el('99.8', 10, 2, h: 16), el('99.7', 10, 22, h: 16)],
      adaTinta: true,
      format: f1,
    );
    expect(r.status, StatusIsiSel.takTerbaca);
  });

  test('"25" dan "5" terpisah tidak digabung jadi 255', () {
    final r = tetapkanIsiSel(
      sel: kotak(0),
      milik: [el('25', 10, 9, w: 20), el('5', 40, 9, w: 10)],
      adaTinta: true,
      bacaanSel: (teks: null, keyakinan: null),
    );
    expect(r.teks, isNull);
    expect(r.status, StatusIsiSel.takTerbaca);
  });

  test('bacaan halaman rusak "(00.0" → bacaan potongan "100.0" sepakat', () {
    final pertama = tetapkanIsiSel(
      sel: kotak(0),
      milik: [el('(00.0', 10, 9, k: 0.6)],
      adaTinta: true,
      format: f1,
    );
    expect(pertama.butuhBacaSel, isTrue);
    final r = tetapkanIsiSel(
      sel: kotak(0),
      milik: [el('(00.0', 10, 9, k: 0.6)],
      adaTinta: true,
      format: f1,
      bacaanSel: (teks: '100.0', keyakinan: 0.7),
    );
    expect(r.status, StatusIsiSel.ragu);
    expect(r.teks, '100.0');
  });

  test('ada tinta, tidak ada yang terbaca → tak terbaca (field dibiarkan)', () {
    final r = tetapkanIsiSel(
      sel: kotak(0),
      milik: const [],
      adaTinta: true,
      bacaanSel: (teks: 'O) )', keyakinan: 0.3),
      format: f1,
    );
    expect(r.status, StatusIsiSel.takTerbaca);
    expect(r.teks, isNull);
  });

  group('temuan peninjau PR #270', () {
    final s = kotak(0);

    test('#1 halaman 25,5 + baris tak terbaca, potongan 26,5: tak terbaca '
        '(dua saksi beda tidak pernah mengisi field)', () {
      final r = tetapkanIsiSel(
        sel: s,
        milik: [el('25,5', 10, 4, h: 14), el('xx', 10, 22, h: 14)],
        adaTinta: true,
        bacaanSel: (teks: '26,5', keyakinan: 0.95),
        format: f1,
      );
      expect(r.status, StatusIsiSel.takTerbaca);
      expect(r.teks, isNull);
    });

    test('#1 halaman 25,5 + baris tak terbaca, potongan sepakat 25,5: ragu '
        'terisi', () {
      final r = tetapkanIsiSel(
        sel: s,
        milik: [el('25,5', 10, 4, h: 14), el('xx', 10, 22, h: 14)],
        adaTinta: true,
        bacaanSel: (teks: '25,5', keyakinan: 0.95),
        format: f1,
      );
      expect(r.status, StatusIsiSel.ragu);
      expect(r.teks, '25,5');
    });

    for (final (mentah, saksi) in [
      ('5g', 'Bath'),
      ('5g', ''),
      ('b5', null),
      ('g9', 'xx'),
    ]) {
      test('#2 "$mentah" (huruf di luar O/l/B/S) dengan saksi "$saksi": '
          'tak terbaca, tidak diisi', () {
        final r = tetapkanIsiSel(
          sel: s,
          milik: [el(mentah, 20, 9)],
          adaTinta: true,
          bacaanSel: saksi == null ? null : (teks: saksi, keyakinan: 0.9),
        );
        expect(r.teks, isNull, reason: r.status.name);
        expect(r.status, isNot(StatusIsiSel.ragu));
        expect(r.status, isNot(StatusIsiSel.angka));
      });
    }
  });
}
