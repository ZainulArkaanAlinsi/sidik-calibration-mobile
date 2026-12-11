import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

import 'bentuk_foto_uji.dart';

/// Tidak ada bentuk tabel foto yang boleh membuat SELURUH formulir kosong diam-
/// diam, dan tidak ada yang boleh mendarat di sel yang salah. Foto sintetis
/// dibangun dari tiap templat asli lalu diubah bentuknya (lihat
/// `bentuk_foto_uji.dart`). Jalur cadangan: tiap sel yang masuk ditandai ragu.
void main() {
  // Dua blok bertumpuk yang sama-sama dicetak "Repeatability 1 2 3" (stopwatch):
  // baris tambahan/kurang/tertukar TIDAK bisa dijodohkan lewat label. Yang
  // dijamin: tidak ada nilai salah tanpa tanda ragu, dan bila tidak bisa
  // dipetakan teknisi dikabari (tabelAwanTakCocok), bukan lembar kosong diam-diam.
  const labelKembar = {'timer_stopwatch-0512'};

  for (final nama in templatAsliUji) {
    group('templat $nama', () {
      final f = fotoSempurna(muatTemplat(nama));
      final total = f.template.selAsli.length;

      void utuh(String ket, FotoUji x) {
        test('$ket: semua sel terisi di tempat yang benar', () {
          final r = ukurFoto(x);
          expect(r.terisi, total, reason: '$r');
          expect(r.salah, 0, reason: '$r');
        });
      }

      void cadangan(String ket, FotoUji x) {
        test('$ket: terisi di tempat yang benar, semuanya ragu', () {
          final r = ukurFoto(x);
          expect(r.terisi, total, reason: '$r');
          expect(r.salah, 0, reason: '$r');
          // Tabel satu baris (tanpa pilihan baris) tidak butuh jalur cadangan.
          expect(r.ragu, greaterThanOrEqualTo(r.terisi - 10), reason: '$r');
          expect(r.ragu, greaterThan(0), reason: '$r');
        });
      }

      void aman(String ket, FotoUji x) {
        test('$ket: tidak ada nilai salah tanpa ragu; bila tak terpetakan '
            'teknisi dikabari', () {
          final r = ukurFoto(x);
          final h = r.hasil;
          if (h == null || r.terisi == 0) {
            expect(tabelAwanTakCocok(x.awan(), x.template), isTrue);
          } else {
            expect(r.salah, lessThanOrEqualTo(r.ragu), reason: '$r');
            expect(r.ragu, r.terisi, reason: '$r');
          }
        });
      }

      utuh('bentuk persis', f);
      if (labelKembar.contains(nama)) {
        aman('baris lebih', f.ubah(barisLebih));
        aman('baris tertukar', f.ubah(barisTertukar));
        aman('baris lebih sedikit', f.ubah(barisKurang));
        utuh('judul gabungan di atas', f.ubah(judulGabungan));
        utuh('judul kolom gabungan', f.ubah(kolomGabungan));
        utuh('tanpa judul kolom', f.ubah(tanpaJudulKolom));
        cadangan('kolom kosong tambahan di kanan', f.ubah(kolomKosongKanan));
        cadangan(
          'kolom kosong tambahan setelah label',
          f.ubah(kolomKosongKiri),
        );
        return;
      }
      utuh('baris lebih (label di luar templat)', f.ubah(barisLebih));
      utuh('judul gabungan di atas', f.ubah(judulGabungan));
      utuh('judul kolom gabungan', f.ubah(kolomGabungan));
      utuh('tanpa judul kolom', f.ubah(tanpaJudulKolom));
      cadangan('kolom kosong tambahan di kanan', f.ubah(kolomKosongKanan));
      cadangan('kolom kosong tambahan setelah label', f.ubah(kolomKosongKiri));
      cadangan('baris tertukar', f.ubah(barisTertukar));

      test('baris lebih sedikit: baris yang cocok diisi, sisanya kosong, '
          'semuanya ragu', () {
        final r = ukurFoto(f.ubah(barisKurang));
        expect(r.terisi, greaterThan(0), reason: '$r');
        expect(r.terisi, lessThan(total), reason: '$r');
        expect(r.salah, 0, reason: '$r');
        expect(r.ragu, r.terisi, reason: '$r');
      });
    });
  }

  group('respons produksi water bath 11 Des (templat oven 0504)', () {
    final t = muatTemplat('oven-0504');
    final data =
        (jsonDecode(
                  File(
                    'test/assets/respons-pindai-waterbath-11des.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>)['data']
            as Map<String, dynamic>;
    final tabelJson = (data['tabel'] as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .firstWhere((x) => x['judul'] == 'Data Kalibrasi');
    // Acuan: bacaan respons apa adanya.
    final dasar = bacaanAwanKeHasilAsli(
      BacaanLembarAwan.fromJson({'data': data}),
      t,
    )!;
    final harap = {
      for (final s in dasar.sel)
        if (s.bacaan.teks != null) s.sel.kunci: s.bacaan.teks!,
    };
    FotoUji foto() => FotoUji(t, [tabelDariJson(tabelJson)], harap);

    test('apa adanya: 55/55, tanpa ragu, tanpa peringatan tabel', () {
      final r = ukurFoto(foto());
      expect(r.terisi, 55);
      expect(r.salah, 0);
      expect(r.ragu, 0);
      expect(dasar.tabelTakCocok, isFalse);
    });

    final varian = <String, void Function(TabelFoto)>{
      'kolom kosong tambahan': kolomKosongKanan,
      'baris tertukar': barisTertukar,
      'judul gabungan': judulGabungan,
      'tanpa judul kolom': tanpaJudulKolom,
    };
    varian.forEach((ket, ubah) {
      test('$ket: tetap terisi penuh dan benar', () {
        final r = ukurFoto(foto().ubah(ubah));
        // Baris Repeat yang kosong di kertas (TC 11-15) memang tanpa isi.
        expect(r.terisi, 55, reason: '$r');
        expect(r.salah, 0, reason: '$r');
      });
    });

    test('tanpa dua baris terakhir (Indikator, Suhu ruang): 45 sel, ragu', () {
      final r = ukurFoto(foto().ubah((x) => x.baris.removeRange(15, 17)));
      expect(r.terisi, 45, reason: '$r');
      expect(r.salah, 0, reason: '$r');
      expect(r.ragu, 45, reason: '$r');
    });
  });

  group('tidak bisa dipetakan dengan pasti: tidak diisi, dan dikabarkan', () {
    final f = fotoSempurna(muatTemplat('oven-0504'));

    // Kolom label dibuang: baris foto tidak punya nama/nomor sama sekali.
    void tanpaLabel(TabelFoto t) {
      t.kolom = t.kolom.sublist(1);
      for (final b in t.baris) {
        b.removeAt(0);
      }
    }

    test('kurang baris tanpa label: null, tabelAwanTakCocok = true', () {
      final x = f.ubah((t) {
        tanpaLabel(t);
        barisKurang(t);
      });
      expect(bacaanAwanKeHasilAsli(x.awan(), x.template), isNull);
      expect(tabelAwanTakCocok(x.awan(), x.template), isTrue);
    });

    test('jumlah kolom data beda: null, tabelAwanTakCocok = true', () {
      final x = f.ubah((t) {
        t.kolom = t.kolom.sublist(0, 3);
        for (final b in t.baris) {
          b.removeRange(3, b.length);
        }
      });
      expect(bacaanAwanKeHasilAsli(x.awan(), x.template), isNull);
      expect(tabelAwanTakCocok(x.awan(), x.template), isTrue);
    });

    test('foto sempurna: tidak ada peringatan', () {
      expect(tabelAwanTakCocok(f.awan(), f.template), isFalse);
    });

    test(
      'tabel foto tanpa angka tulisan (kertas kosong): tanpa peringatan',
      () {
        final x = f.ubah((t) {
          for (final b in t.baris) {
            for (var j = 1; j < b.length; j++) {
              b[j] = selJson(null, kosong: true);
            }
          }
          tanpaJudulKolom(t);
          t.baris.removeRange(0, 3);
        });
        expect(tabelAwanTakCocok(x.awan(), x.template), isFalse);
      },
    );
  });
}
