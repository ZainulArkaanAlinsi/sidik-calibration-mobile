import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/services/jenis_lembar.dart';
import 'package:sidik_calibration/services/kenali_jenis_lembar.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/visual/bacaan_halaman_awal.dart';

/// Pembaca palsu yang menghitung bacaan sehalaman: putaran ke-i memberi
/// [teksPerPutaran] ke-i ('' = tidak terbaca).
class _Penghitung implements PembacaHalaman {
  _Penghitung(this.teksPerPutaran);

  final List<String> teksPerPutaran;
  var dibaca = 0;

  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async {
    final t = dibaca < teksPerPutaran.length ? teksPerPutaran[dibaca] : '';
    dibaca++;

    return t.isEmpty
        ? const []
        : [
            (
              teks: t,
              kotak: const Rect.fromLTWH(0, 0, 100, 10),
              keyakinan: null,
            ),
          ];
  }

  @override
  Future<void> tutup() async {}
}

const _dikenal = <FormulirDikenal>[
  (
    templateId: 'ph_meter',
    kodeDokumen: 'SIDIK-FM-CAL-0509_Rev.4',
    judul: 'Calibration Worksheet - pH Meter',
  ),
];
const _kodePh = 'Revise : 4 SIDIK-FM-CAL-0509';

Future<img.Image> _tanpaPutar(img.Image foto, int sudut) async => foto;

void main() {
  final foto = img.Image(width: 40, height: 30);

  Future<({int baca, List<int> sudut})> pindai(List<String> teks) async {
    final pembaca = _Penghitung(teks);
    final sudutDibaca = <int>[];
    await kenaliJenisLembar(
      foto: foto,
      halaman: pembaca,
      dikenal: _dikenal,
      putar: _tanpaPutar,
      padaBacaanSudut: (s, _) => sudutDibaca.add(s),
    );

    return (baca: pembaca.dibaca, sudut: sudutDibaca);
  }

  test('foto tegak: satu bacaan sehalaman', () async {
    final r = await pindai([_kodePh]);
    expect(r.baca, 1);
    expect(r.sudut, [0]);
  });

  test('foto terputar: berhenti di putaran pertama yang terbaca', () async {
    final r = await pindai(['', '', _kodePh]);
    expect(r.baca, 3);
    expect(r.sudut, [0, 90, 180]);
  });

  test('foto tak terbaca: tiap putaran paling banyak sekali', () async {
    final r = await pindai([]);
    expect(r.baca, 4);
    expect(r.sudut, unorderedEquals([0, 90, 180, 270]));
    expect(r.sudut.toSet(), hasLength(r.sudut.length));
  });

  test('bacaan per sudut ditempel dan diambil ulang per foto', () {
    final jpeg = Uint8List.fromList([1, 2, 3]);
    final lain = Uint8List.fromList([1, 2, 3]);
    final t = <TeksTerbaca>[
      (teks: 'x', kotak: const Rect.fromLTWH(0, 0, 1, 1), keyakinan: null),
    ];
    tempelBacaanSudut(jpeg, 90, t);
    expect(ambilBacaanSudut(jpeg, 90), same(t));
    expect(ambilBacaanSudut(jpeg, 0), isNull);
    expect(ambilBacaanSudut(lain, 90), isNull);
  });
}
