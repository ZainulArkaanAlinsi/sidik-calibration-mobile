import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/grid_sensor_state.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';
import 'package:sidik_calibration/services/visual/perluas_baris_foto.dart';

/// Laporan pemilik 11 Des 2026 (APK 1.0.843): kertas oven/bath mencetak 15
/// baris "No. TC", teknisi menulis 10; templat hanya 9 termokopel, jadi TC ke-10
/// dibuang. Respons produksi 05:03 WIB dipakai apa adanya.
void main() {
  late BacaanLembarAwan bacaan;
  late WorksheetTemplate templat;

  setUp(() {
    bacaan = BacaanLembarAwan.fromJson(
      jsonDecode(
            File(
              'test/assets/respons-pindai-waterbath-11des.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>,
    );
    templat = WorksheetTemplate.fromJson(
      jsonDecode(
            File('test/assets/template-asli-oven-0504.json').readAsStringSync(),
          )
          as Map<String, dynamic>,
    );
  });

  test('hanya baris TC yang berisi tulisan dihitung (10 dari 15 tercetak)', () {
    expect(jumlahTermokopelBerisi(bacaan), 10);
  });

  test('templat diperluas ke 10 termokopel, Indikator/Suhu Ruang bergeser', () {
    final luas = perluasGridDariFoto(templat, bacaan)!;
    expect(luas.jumlahTermokopel, 10);
    final baris = luas.template.tabel.single.baris;
    expect(baris.map((b) => b.label).toList().sublist(8), [
      'Termokopel 9',
      'Termokopel 10',
      'Indikator',
      'Suhu Ruang',
    ]);
    expect(baris.last.barisKe, 12);
    // Templat asli tidak berubah.
    expect(templat.tabel.single.baris, hasLength(11));
  });

  test('TC ke-10 mendarat di sel baru, Indikator & Suhu Ruang tetap benar', () {
    final luas = perluasGridDariFoto(templat, bacaan)!;
    final h = bacaanAwanKeHasilAsli(bacaan, luas.template)!;
    String? teks(String kunci) =>
        h.sel.firstWhere((x) => x.sel.kunci == kunci).bacaan.teks;

    expect(teks('grid|10|2|pembacaan'), '53.0'); // TC 10 kolom 2
    expect(teks('grid|10|1|pembacaan'), '50.0');
    expect(teks('grid|11|5|pembacaan'), '50.0'); // Indikator
    expect(teks('grid|12|5|pembacaan'), '24.0'); // Suhu ruang
    expect(h.sel.where((x) => x.bacaan.teks != null), hasLength(60));
  });

  test('tanpa termokopel berlebih templat dibiarkan', () {
    final luas = perluasGridDariFoto(templat, bacaan, batas: 9);
    expect(luas, isNull);
  });

  test(
    'status grid: alamat TC ke-10 ada setelah jumlah sensor disesuaikan',
    () {
      final bentuk = GridSensorBentuk(
        jumlahSensorSaran: 9,
        pengulangan: const [1, 2, 3, 4, 5],
        butuhChannelUntuk: const {},
        barisIndikator: true,
        barisSuhuRuang: true,
        catatanSensorAcuan: '',
      );
      final grid = GridSensorState(bentuk: bentuk);
      expect(
        barisKertasGrid(grid.bentuk, 10)?.jenis,
        JenisBarisKertas.indikator,
      );
      grid.sesuaikanJumlahSensor(10);
      expect(
        barisKertasGrid(grid.bentuk, 10)?.jenis,
        JenisBarisKertas.termokopel,
      );
      expect(
        barisKertasGrid(grid.bentuk, 11)?.jenis,
        JenisBarisKertas.indikator,
      );
      expect(
        barisKertasGrid(grid.bentuk, 12)?.jenis,
        JenisBarisKertas.suhuRuang,
      );
      expect(grid.setPoint.single.bentuk.jumlahSensorSaran, 10);
      // Tidak pernah mengurangi.
      grid.sesuaikanJumlahSensor(5);
      expect(grid.bentuk.jumlahSensorSaran, 10);
    },
  );

  test('tabel lain berlabel angka di ujung tidak menambah termokopel', () {
    const lain = TabelAwan(
      judul: 'Dimensi',
      kolom: ['Ukuran', 'Nilai'],
      baris: [
        [SelAwan(teks: 'Tinggi: 14'), SelAwan(teks: '50')],
        [SelAwan(teks: 'Lebar 39'), SelAwan(teks: '20')],
      ],
    );
    final b = BacaanLembarAwan(
      tabel: [lain, ...bacaan.tabel.where((t) => t.kolom.first == 'No. TC')],
    );
    expect(jumlahTermokopelBerisi(b), 10);
    expect(jumlahTermokopelBerisi(BacaanLembarAwan(tabel: [lain])), 0);
  });

  test('baris yang semua selnya ragu tidak menambah sensor', () {
    const t = TabelAwan(
      kolom: ['No. TC', '1', '2'],
      baris: [
        [SelAwan(teks: '1'), SelAwan(teks: '50.1'), SelAwan(teks: '50.2')],
        [
          SelAwan(teks: '12'),
          SelAwan(teks: '~', ragu: true),
          SelAwan(kosong: true),
        ],
      ],
    );
    expect(jumlahTermokopelBerisi(const BacaanLembarAwan(tabel: [t])), 1);
  });
}
