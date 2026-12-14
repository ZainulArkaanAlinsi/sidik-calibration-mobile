import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/visual/bacaan_halaman_awal.dart';

/// Pembaca halaman penghitung: tidak pernah menemukan teks, jadi pindai gagal
/// "tidak terbaca" setelah mencoba semua sudut. Yang diukur: berapa kali ML Kit
/// sehalaman dipanggil ([JalankanPindaiAsli._kenali] lewat `baca`).
class _Penghitung implements PembacaHalaman {
  var dibaca = 0;

  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async {
    dibaca++;

    return const [];
  }

  @override
  Future<void> tutup() async {}
}

void main() {
  final data =
      (jsonDecode(
                File(
                  'test/assets/template-asli-ph_meter-0509.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
  final template = WorksheetTemplate.fromJson({'data': data});

  Future<int> pindai(void Function(Uint8List jpeg) siapkan) async {
    final jpeg = Uint8List.fromList([1, 2, 3, DateTime.now().microsecond]);
    siapkan(jpeg);
    final pembaca = _Penghitung();
    await JalankanPindaiAsli(halaman: pembaca, pembaca: MockPembacaSel())
        .baca(
          img.Image(width: 1900, height: 1500),
          template: template,
          jpegAsli: jpeg,
        )
        .then<void>((_) {}, onError: (Object _) {});

    return pembaca.dibaca;
  }

  test('tanpa bacaan terlampir: tiap sudut dibaca normal (2 sudut)', () async {
    expect(await pindai((_) {}), 2);
  });

  test('semua sudut sudah terlampir: 0 bacaan tambahan', () async {
    expect(
      await pindai((j) {
        for (final s in [0, 90, 180, 270]) {
          tempelBacaanSudut(j, s, const []);
        }
      }),
      0,
    );
  });

  test('satu dari dua sudut terlampir: tepat 1 bacaan tambahan', () async {
    // Sudut yang dicoba {0,180} atau {90,270}: 0 dan 90 terlampir menutup
    // tepat satu dari keduanya.
    expect(
      await pindai((j) {
        tempelBacaanSudut(j, 0, const []);
        tempelBacaanSudut(j, 90, const []);
      }),
      1,
    );
  });
}
