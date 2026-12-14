import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/aturan_formulir_asli.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/ocr_angka/status_sel_baca.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/status_sel_asli.dart';
import 'package:sidik_calibration/services/vonis_sel_foto.dart';

/// Status per sel (K4): lapisan data di atas hasil baca. Tidak ada tampilan,
/// tidak ada foto, tidak ada ML Kit. Yang diuji: pemetaan dari hasil K3
/// (coretan, tinta tanpa bacaan, keyakinan, gerbang format dan pita, vonis
/// aturan formulir) ke empat status. Akurasi di kertas asli BELUM TERUKUR
/// (belum ada foto berlabel manusia); tes ini membuktikan logika pemetaan,
/// bukan mutu bacaan.
void main() {
  const dua = AturanSelAsli(min: 0, maks: 14, desimal: 2);

  HasilStatusSel putus({
    String? teks = '4,00',
    double? keyakinan = 0.95,
    bool didalamKotak = true,
    bool dicoret = false,
    bool gagalDibaca = false,
    AturanSelAsli? aturan = dua,
    bool Function(double)? wajar,
    VonisAturan vonisAturan = VonisAturan.tetap,
    AmbangKeyakinan ambang = AmbangKeyakinan.bawaan,
  }) => putuskanStatusSelBaca(
    teks: teks,
    keyakinan: keyakinan,
    didalamKotak: didalamKotak,
    dicoret: dicoret,
    gagalDibaca: gagalDibaca,
    aturan: aturan,
    wajar: wajar,
    vonisAturan: vonisAturan,
    ambang: ambang,
  );

  group('putuskanStatusSelBaca', () {
    test('bacaan bersih lolos semua gerbang: EXTRACTED tanpa alasan', () {
      final h = putus();

      expect(h.status, StatusSelBaca.extracted);
      expect(h.alasan, isEmpty);
    });

    test(
      'keyakinan tidak dilaporkan (null): tetap EXTRACTED, selaras alur',
      () {
        expect(putus(keyakinan: null).status, StatusSelBaca.extracted);
      },
    );

    test('potongan dicoret: LOW_CONFIDENCE (coretan), walau teks dan '
        'keyakinan tampak bagus', () {
      final h = putus(dicoret: true);

      expect(h.status, StatusSelBaca.lowConfidence);
      expect(h.alasan, {AlasanStatusSel.coretan});
    });

    test('tinta tanpa bacaan atau pembaca gagal: LOW_CONFIDENCE', () {
      final h = putus(teks: null, keyakinan: null, gagalDibaca: true);

      expect(h.status, StatusSelBaca.lowConfidence);
      expect(h.alasan, {AlasanStatusSel.tintaTanpaBacaan});
    });

    test('dicoret mengalahkan gagalDibaca (satu alasan, yang spesifik)', () {
      final h = putus(teks: null, dicoret: true, gagalDibaca: true);

      expect(h.alasan, {AlasanStatusSel.coretan});
    });

    test('teks null, kosong, atau spasi: NOT_FOUND', () {
      for (final t in <String?>[null, '', '   ']) {
        final h = putus(teks: t, keyakinan: null);

        expect(h.status, StatusSelBaca.notFound, reason: 'teks: "$t"');
        expect(h.alasan, {AlasanStatusSel.tidakAdaTulisan});
      }
    });

    test('keyakinan di bawah ambang kuning: LOW_CONFIDENCE', () {
      final h = putus(keyakinan: 0.69);

      expect(h.status, StatusSelBaca.lowConfidence);
      expect(h.alasan, {AlasanStatusSel.keyakinanRendah});
    });

    test('tepat di ambang kuning (0,70): tidak rendah', () {
      expect(putus(keyakinan: 0.70).status, StatusSelBaca.extracted);
    });

    test('ambang dibawa dari luar, bukan dipatok', () {
      const ketat = AmbangKeyakinan(hijau: 0.99, kuning: 0.97);

      expect(
        putus(keyakinan: 0.95, ambang: ketat).status,
        StatusSelBaca.lowConfidence,
      );
    });

    test('bukan angka: NEEDS_VALIDATION (bukanAngka)', () {
      for (final t in ['abc', '4,0O', 'NaN', 'Infinity']) {
        final h = putus(teks: t);

        expect(h.status, StatusSelBaca.needsValidation, reason: t);
        expect(h.alasan, contains(AlasanStatusSel.bukanAngka), reason: t);
      }
    });

    test(
      'jumlah desimal/digit beda dari sel: TIDAK ditandai (15 Des 2026)',
      () {
        // Sel 2 desimal, pita 0..14: kurang, lebih, banyak desimal, bulat tanpa
        // pemisah. Tidak dipotong, tidak dibulatkan, tanpa alasan apa pun.
        for (final t in ['4,0', '4,011', '9,123456', '4', '12,5']) {
          final h = putus(teks: t);

          expect(h.status, StatusSelBaca.extracted, reason: t);
          expect(h.alasan, isEmpty, reason: t);
        }
      },
    );

    test('bukan bentuk angka tetap formatTidakCocok', () {
      for (final t in ['1e1', '4,', '.5']) {
        final h = putus(teks: t);

        expect(h.status, StatusSelBaca.needsValidation, reason: t);
        expect(h.alasan, contains(AlasanStatusSel.formatTidakCocok), reason: t);
      }
    });

    test('koma dan titik desimal sama-sama diterima', () {
      expect(putus(teks: '4,00').status, StatusSelBaca.extracted);
      expect(putus(teks: '4.00').status, StatusSelBaca.extracted);
    });

    test('sel tanpa desimal di templat: hanya bentuk umum yang dijaga', () {
      const tanpaDesimal = AturanSelAsli(min: 0, maks: 14);

      expect(
        putus(teks: '7,2', aturan: tanpaDesimal).status,
        StatusSelBaca.extracted,
      );
      expect(
        putus(teks: '7.', aturan: tanpaDesimal).alasan,
        contains(AlasanStatusSel.formatTidakCocok),
      );
      expect(putus(teks: '7,2', aturan: null).status, StatusSelBaca.extracted);
    });

    test('di luar pita min/maks dari server: diLuarPita', () {
      final h = putus(teks: '15,00');

      expect(h.status, StatusSelBaca.needsValidation);
      expect(h.alasan, {AlasanStatusSel.diLuarPita});
    });

    test('rasio ke nominal meleset (koma geser): diLuarPita', () {
      const aturan = AturanSelAsli(
        nominal: 10,
        rasioMin: 0.5,
        rasioMaks: 1.5,
        desimal: 2,
      );

      expect(
        putus(teks: '10,10', aturan: aturan).status,
        StatusSelBaca.extracted,
      );
      expect(putus(teks: '1,01', aturan: aturan).alasan, {
        AlasanStatusSel.diLuarPita,
      });
    });

    test('pita tambahan (isian lingkungan) ikut diperiksa', () {
      bool wajarSuhu(double v) => v >= 5 && v <= 45;

      expect(
        putus(teks: '27', aturan: null, wajar: wajarSuhu).status,
        StatusSelBaca.extracted,
      );
      expect(putus(teks: '270', aturan: null, wajar: wajarSuhu).alasan, {
        AlasanStatusSel.diLuarPita,
      });
    });

    test('tulisan keluar kotak: diLuarKotak', () {
      final h = putus(didalamKotak: false);

      expect(h.status, StatusSelBaca.needsValidation);
      expect(h.alasan, {AlasanStatusSel.diLuarKotak});
    });

    test('aturan formulir kuning atau merah: NEEDS_VALIDATION', () {
      for (final v in [VonisAturan.kuning, VonisAturan.merah]) {
        final h = putus(vonisAturan: v);

        expect(h.status, StatusSelBaca.needsValidation, reason: '$v');
        expect(h.alasan, {AlasanStatusSel.aturanFormulir}, reason: '$v');
      }
    });

    test('keyakinan rendah menang atas validasi, tetapi semua alasan '
        'tetap tercatat', () {
      final h = putus(teks: '4,', keyakinan: 0.4);

      expect(h.status, StatusSelBaca.lowConfidence);
      expect(h.alasan, {
        AlasanStatusSel.keyakinanRendah,
        AlasanStatusSel.formatTidakCocok,
      });
    });

    test('invarian: EXTRACTED hanya bila tanpa alasan; coretan dan gagal '
        'baca tidak pernah EXTRACTED; teks kosong selalu NOT_FOUND', () {
      const teksUji = <String?>[null, '', '4,00', '4,', 'abc', '15,00'];
      const yakinUji = <double?>[null, 0.2, 0.7, 0.99];

      for (final t in teksUji) {
        for (final y in yakinUji) {
          for (final kotak in [true, false]) {
            for (final coret in [true, false]) {
              for (final gagal in [true, false]) {
                for (final v in VonisAturan.values) {
                  final h = putus(
                    teks: t,
                    keyakinan: y,
                    didalamKotak: kotak,
                    dicoret: coret,
                    gagalDibaca: gagal,
                    vonisAturan: v,
                  );
                  final ket = '$t $y $kotak $coret $gagal $v -> $h';

                  expect(
                    h.status == StatusSelBaca.extracted,
                    h.alasan.isEmpty,
                    reason: ket,
                  );
                  if (coret || gagal) {
                    expect(h.status, StatusSelBaca.lowConfidence, reason: ket);
                  } else if ((t ?? '').trim().isEmpty) {
                    expect(h.status, StatusSelBaca.notFound, reason: ket);
                  } else {
                    expect(
                      h.status,
                      isNot(StatusSelBaca.notFound),
                      reason: ket,
                    );
                  }
                }
              }
            }
          }
        }
      }
    });
  });

  group('statusSelDariHasilBaca', () {
    SelTemplateAsli sel(String kunci, {AturanSelAsli? aturan = dua}) =>
        SelTemplateAsli(
          kunci: kunci,
          tabelId: 't',
          barisKe: 1,
          repeatNo: 1,
          fieldId: 'f',
          aturan: aturan,
        );

    BacaanSel bacaan(String? teks, {double? yakin = 0.95}) =>
        (teks: teks, keyakinan: yakin, didalamKotak: true);

    test('memetakan sel tabel dan isian dengan kunci potongan yang sama', () {
      final hasil = HasilBacaAsli(
        sel: [
          (sel: sel('a'), bacaan: bacaan('4,00')),
          (sel: sel('b'), bacaan: bacaan(null, yakin: null)),
          (sel: sel('c'), bacaan: bacaan(null, yakin: null)),
          (sel: sel('d'), bacaan: bacaan(null, yakin: null)),
          (sel: sel('e'), bacaan: bacaan('4,')),
        ],
        isian: [
          (isian: const IsianTemplate(kode: 'suhu_awal'), bacaan: bacaan('27')),
          (
            isian: const IsianTemplate(kode: 'suhu_akhir'),
            bacaan: bacaan('270'),
          ),
        ],
        kodeTerbaca: 'SIDIK-FM-CAL-0509',
        // b: dicoret (juga ada di gagalDibaca, seperti hasil baca asli),
        // c: tinta tanpa bacaan, d: sel kosong di kertas.
        gagalDibaca: {'b', 'c'},
        dicoret: {'b'},
      );

      final s = statusSelDariHasilBaca(
        hasil,
        wajarIsian: (kode, v) => v >= 5 && v <= 45,
      );

      expect(s['a']!.status, StatusSelBaca.extracted);
      expect(s['b']!.status, StatusSelBaca.lowConfidence);
      expect(s['b']!.alasan, {AlasanStatusSel.coretan});
      expect(s['c']!.alasan, {AlasanStatusSel.tintaTanpaBacaan});
      expect(s['d']!.status, StatusSelBaca.notFound);
      expect(s['e']!.alasan, {AlasanStatusSel.formatTidakCocok});
      expect(
        s[kunciPotonganIsian('suhu_awal')]!.status,
        StatusSelBaca.extracted,
      );
      expect(s[kunciPotonganIsian('suhu_akhir')]!.alasan, {
        AlasanStatusSel.diLuarPita,
      });
      expect(s, hasLength(7));
    });

    test('vonis aturan formulir diteruskan per kunci', () {
      final hasil = HasilBacaAsli(
        sel: [
          (sel: sel('x'), bacaan: bacaan('4,00')),
          (sel: sel('y'), bacaan: bacaan('4,00')),
        ],
        kodeTerbaca: 'SIDIK-FM-CAL-0541',
      );

      final s = statusSelDariHasilBaca(
        hasil,
        putusanAturan: {
          'y': (
            vonis: VonisAturan.kuning,
            alasan: {AlasanAturan.duaUutBerselisih},
          ),
        },
      );

      expect(s['x']!.status, StatusSelBaca.extracted);
      expect(s['y']!.status, StatusSelBaca.needsValidation);
      expect(s['y']!.alasan, {AlasanStatusSel.aturanFormulir});
    });

    test('tanpa aturan sel: tidak melempar, hanya bentuk umum', () {
      final hasil = HasilBacaAsli(
        sel: [(sel: sel('x', aturan: null), bacaan: bacaan('7,2'))],
        kodeTerbaca: 'X',
      );

      expect(
        statusSelDariHasilBaca(hasil)['x']!.status,
        StatusSelBaca.extracted,
      );
    });
  });
}
