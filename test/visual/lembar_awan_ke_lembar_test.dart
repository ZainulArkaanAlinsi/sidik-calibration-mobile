import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/auth_service.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/jenis_lembar.dart';
import 'package:sidik_calibration/services/keputusan_pindai_lembar.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/services/pindai_lembar_awan_service.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';
import 'package:sidik_calibration/services/visual/tetapkan_isi_sel.dart';

/// Adapter pembaca awan (`POST /v1/pindai-lembar`) -> masukan pipeline lembar.
///
/// Fixture = jawaban server SINTETIS berbentuk kontrak (label agen, bukan lab):
/// tiga bentuk tabel yang berbeda dari templat asli di `test/assets/`:
///  - pH 0509: Repeat MENURUN, 3 titik x (pH, °C), dua tabel bertumpuk;
///  - Oven 0504: 11 lokasi x 5 Repeat, kolom label berisi nama lokasi;
///  - Pressure 0507: UP | DOWN berdampingan, dikirim SATU tabel 6 kolom data.
/// Bukan bukti akurasi baca foto nyata (itu belum terukur), hanya bukti
/// pemetaan dan aturan kosong / coret / ragu.
WorksheetTemplate _templat(String nama) => WorksheetTemplate.fromJson(
  jsonDecode(File('test/assets/template-asli-$nama.json').readAsStringSync())
      as Map<String, dynamic>,
);

Map<String, Object?> _s(
  String? teks, {
  bool kosong = false,
  bool dicoret = false,
  bool ragu = false,
}) => {'teks': teks, 'kosong': kosong, 'dicoret': dicoret, 'ragu': ragu};

final _kosong = _s(null, kosong: true);

BacaanLembarAwan _jawab(Map<String, Object?> data) => BacaanLembarAwan.fromJson(
  jsonDecode(jsonEncode({'data': data})) as Map<String, dynamic>,
);

/// Bacaan per kunci sel.
Map<String, ({String? teks, double? keyakinan})> _perKunci(HasilBacaAsli h) => {
  for (final s in h.sel)
    s.sel.kunci: (teks: s.bacaan.teks, keyakinan: s.bacaan.keyakinan),
};

void main() {
  group('pH 0509: Repeat menurun, dua tabel bertumpuk', () {
    final t = _templat('ph_meter-0509');

    // Baris foto = Repeat; kolom = No | 4,00 pH | °C | 7,00 pH | °C | 10,01 pH | °C
    List<List<Map<String, Object?>>> baris(List<String> pH4) => [
      for (var r = 0; r < 5; r++)
        [
          _s('${r + 1}'),
          _s(pH4[r]),
          _s('25,1'),
          _s('7,0${r + 1}'),
          _s('25,2'),
          _s('10,0${r + 1}'),
          _s('25,3'),
        ],
    ];

    final sebelum = baris(['4,01', '4,02', '4,03', '4,04', '4,05']);
    // Coretan dengan pengganti, coretan tanpa pengganti, kosong, ragu,
    // tak terbaca, huruf O di angka.
    sebelum[0][1] = _s('4,06', dicoret: true);
    sebelum[1][1] = _s(null, dicoret: true);
    sebelum[2][1] = _kosong;
    sebelum[3][1] = _s('4,O4', ragu: true);
    sebelum[4][1] = _s(null, ragu: true);
    sebelum[4][3] = _s('7,05 7,06');

    final jawaban = _jawab({
      'nama_alat': 'pH Meter',
      'judul': 'Calibration Worksheet - pH Meter',
      'identitas': [
        {'label': 'Nama Alat', 'nilai': 'pH Meter', 'ragu': false},
        {'label': 'Merk', 'nilai': 'Hanna', 'ragu': false},
        {'label': 'Type/Model', 'nilai': 'HI 2211', 'ragu': false},
        {'label': 'Serial Number', 'nilai': '08571234', 'ragu': false},
        {'label': 'Owner', 'nilai': 'PT Contoh Uji', 'ragu': false},
        {'label': 'Suhu Awal', 'nilai': '23,4', 'ragu': false},
        {'label': 'Kelembaban Awal', 'nilai': null, 'ragu': false},
        {'label': 'Suhu Akhir', 'nilai': '23,9', 'ragu': true},
      ],
      'tabel': [
        {
          'judul': 'Before adjustment Reading',
          'kolom': ['No', '4,00', '°C', '7,00', '°C', '10,01', '°C'],
          'baris': sebelum,
        },
        {
          'judul': 'After adjustment Reading',
          'kolom': ['No', '4,00', '°C', '7,00', '°C', '10,01', '°C'],
          'baris': baris(['4,00', '4,00', '3,99', '4,01', '4,00']),
        },
      ],
      'model': 'gemini-uji',
      'durasi_ms': 9100,
    });

    final h = bacaanAwanKeHasilAsli(jawaban, t)!;
    final k = _perKunci(h);

    test('kolom & baris foto mendarat di sel templat yang benar', () {
      expect(k['sebelum_adjustment|1|1|suhu']!.teks, '25,1');
      expect(k['sebelum_adjustment|2|3|pembacaan']!.teks, '7,03');
      expect(k['sebelum_adjustment|3|5|suhu']!.teks, '25,3');
      expect(k['sesudah_adjustment|1|3|pembacaan']!.teks, '3,99');
      expect(k['sesudah_adjustment|3|2|pembacaan']!.teks, '10,02');
      expect(
        h.statusIsi['sesudah_adjustment|1|1|pembacaan'],
        StatusIsiSel.angka,
      );
      expect(
        k['sesudah_adjustment|1|1|pembacaan']!.keyakinan,
        greaterThanOrEqualTo(0.7),
      );
    });

    test('coretan: pengganti dipakai dan ragu; tanpa pengganti kosong', () {
      expect(k['sebelum_adjustment|1|1|pembacaan']!.teks, '4,06');
      expect(
        h.statusIsi['sebelum_adjustment|1|1|pembacaan'],
        StatusIsiSel.dicoretDenganPengganti,
      );
      expect(
        k['sebelum_adjustment|1|1|pembacaan']!.keyakinan,
        lessThanOrEqualTo(keyakinanRagu),
      );
      expect(k['sebelum_adjustment|1|2|pembacaan']!.teks, isNull);
      expect(
        h.statusIsi['sebelum_adjustment|1|2|pembacaan'],
        StatusIsiSel.dicoretTanpaPengganti,
      );
      expect(h.dicoret, contains('sebelum_adjustment|1|2|pembacaan'));
    });

    test('kosong tetap kosong, tidak meminjam tetangga', () {
      expect(k['sebelum_adjustment|1|3|pembacaan']!.teks, isNull);
      expect(
        h.statusIsi['sebelum_adjustment|1|3|pembacaan'],
        StatusIsiSel.kosong,
      );
      expect(
        h.gagalDibaca,
        isNot(contains('sebelum_adjustment|1|3|pembacaan')),
      );
    });

    test('ragu: dinormalkan tetapi ditandai (keyakinan di bawah kuning)', () {
      expect(k['sebelum_adjustment|1|4|pembacaan']!.teks, '4,04');
      expect(
        h.statusIsi['sebelum_adjustment|1|4|pembacaan'],
        StatusIsiSel.ragu,
      );
      expect(
        k['sebelum_adjustment|1|4|pembacaan']!.keyakinan,
        lessThanOrEqualTo(keyakinanRagu),
      );
    });

    test('tak terbaca / dua angka dalam satu sel: tidak dikarang', () {
      for (final kunci in [
        'sebelum_adjustment|1|5|pembacaan',
        'sebelum_adjustment|2|5|pembacaan',
      ]) {
        expect(k[kunci]!.teks, isNull, reason: kunci);
        expect(h.statusIsi[kunci], StatusIsiSel.takTerbaca, reason: kunci);
        expect(h.gagalDibaca, contains(kunci));
      }
    });

    test('isian lingkungan dari label identitas; kosong tetap kosong', () {
      final isian = {for (final i in h.isian) i.isian.kode: i.bacaan};
      expect(isian['suhu_awal']!.teks, '23,4');
      expect(isian['kelembaban_awal']!.teks, isNull);
      expect(isian['suhu_akhir']!.teks, '23,9');
      expect(isian['suhu_akhir']!.keyakinan, lessThanOrEqualTo(keyakinanRagu));
      expect(isian['kelembaban_akhir']!.teks, isNull);
    });

    test('identitas lewat kamus label yang sama', () {
      final id = identitasDariAwan(jawaban);
      expect(id.namaAlat, 'pH Meter');
      expect(id.merk, 'Hanna');
      expect(id.model, 'HI 2211');
      expect(id.seri, '08571234');
      expect(id.pemilik, 'PT Contoh Uji');
    });
  });

  group('Oven 0504: 11 lokasi x 5 Repeat, kolom label = nama lokasi', () {
    final t = _templat('oven-0504');
    const lokasi = [
      'Termokopel 1',
      'Termokopel 2',
      'Termokopel 3',
      'Termokopel 4',
      'Termokopel 5',
      'Termokopel 6',
      'Termokopel 7',
      'Termokopel 8',
      'Termokopel 9',
      'Indikator',
      'Suhu Ruang',
    ];
    final baris = [
      for (var r = 0; r < lokasi.length; r++)
        [_s(lokasi[r]), for (var c = 0; c < 5; c++) _s('10${r % 10},${c + 1}')],
    ];
    baris[10] = [_s('Suhu Ruang'), _kosong, _kosong, _kosong, _kosong, _kosong];
    baris[4][2] = _s('104,9', dicoret: true);

    final h = bacaanAwanKeHasilAsli(
      _jawab({
        'nama_alat': 'OVEN',
        'judul': 'Calibration Worksheet - Enclosure',
        'identitas': <Object>[],
        'tabel': [
          {
            'judul': 'Data Kalibrasi',
            'kolom': ['Lokasi', '1', '2', '3', '4', '5'],
            'baris': baris,
          },
        ],
        'model': 'gemini-uji',
        'durasi_ms': 1,
      }),
      t,
    )!;
    final k = _perKunci(h);

    test('lokasi x Repeat ke baris x Repeat templat', () {
      expect(k['grid|1|1|pembacaan']!.teks, '100,1');
      expect(k['grid|3|5|pembacaan']!.teks, '102,5');
      expect(k['grid|10|4|pembacaan']!.teks, '109,4');
      expect(k['grid|5|2|pembacaan']!.teks, '104,9');
      expect(
        h.statusIsi['grid|5|2|pembacaan'],
        StatusIsiSel.dicoretDenganPengganti,
      );
    });

    test('baris kosong tetap kosong semua', () {
      for (var r = 1; r <= 5; r++) {
        expect(k['grid|11|$r|pembacaan']!.teks, isNull);
        expect(h.statusIsi['grid|11|$r|pembacaan'], StatusIsiSel.kosong);
      }
    });

    test('nama alat memilih jenis di antara kode bersama 0504', () {
      final dikenal = <FormulirDikenal>[
        (
          templateId: 'bath',
          kodeDokumen: 'SIDIK-FM-CAL-0504',
          judul: 'Calibration Worksheet - Bath',
        ),
        (
          templateId: 'oven',
          kodeDokumen: 'SIDIK-FM-CAL-0504',
          judul: 'Calibration Worksheet - Oven',
        ),
        (
          templateId: 'furnace',
          kodeDokumen: 'SIDIK-FM-CAL-0504',
          judul: 'Calibration Worksheet - Furnace',
        ),
        (
          templateId: 'ph_meter',
          kodeDokumen: 'SIDIK-FM-CAL-0509',
          judul: 'Calibration Worksheet - pH Meter',
        ),
      ];
      final k = putuskanAlatDariAwan(
        _jawab({'nama_alat': 'OVEN', 'judul': 'Calibration Worksheet'}),
        dikenal: dikenal,
        boleh: (_) => true,
      );
      expect(k, isA<BukaOtomatis>());
      expect((k as BukaOtomatis).formulir.templateId, 'oven');

      // Nama yang tidak menunjuk tepat satu jenis: tidak ditebak.
      final ragu = putuskanAlatDariAwan(
        _jawab({'nama_alat': 'Alat Tak Dikenal'}),
        dikenal: dikenal,
        boleh: (_) => true,
      );
      expect(ragu, isNot(isA<BukaOtomatis>()));
    });
  });

  group('Pressure 0507: UP | DOWN berdampingan dalam satu tabel foto', () {
    final t = _templat('pressure_gauge-0507');
    final baris = [
      for (var r = 0; r < 11; r++)
        [
          _s('${r + 1}'),
          for (var c = 0; c < 3; c++) _s('${r + 1},${c}0'),
          for (var c = 0; c < 3; c++) _s('${r + 1},${c}5'),
        ],
    ];
    baris[6][5] = _s(null, ragu: true);

    final h = bacaanAwanKeHasilAsli(
      _jawab({
        'nama_alat': 'Pressure Gauge',
        'tabel': [
          {
            'judul': null,
            'kolom': [
              'Titik',
              'UP 1',
              'UP 2',
              'UP 3',
              'DOWN 1',
              'DOWN 2',
              'DOWN 3',
            ],
            'baris': baris,
          },
        ],
        'model': 'gemini-uji',
        'durasi_ms': 1,
      }),
      t,
    )!;
    final k = _perKunci(h);

    test('tiga kolom kiri = UP, tiga kanan = DOWN', () {
      expect(k['tekanan_up|1|1|pembacaan']!.teks, '1,00');
      expect(k['tekanan_up|4|3|pembacaan']!.teks, '4,20');
      expect(k['tekanan_down|1|1|pembacaan']!.teks, '1,05');
      expect(k['tekanan_down|11|3|pembacaan']!.teks, '11,25');
    });

    test('sel ragu tanpa teks: tak terbaca, tidak dikarang', () {
      expect(k['tekanan_down|7|2|pembacaan']!.teks, isNull);
      expect(
        h.statusIsi['tekanan_down|7|2|pembacaan'],
        StatusIsiSel.takTerbaca,
      );
    });
  });

  group('bentuk tidak cocok: tidak pernah digeser', () {
    final t = _templat('ph_meter-0509');

    test(
      'baris foto lebih sedikit: baris yang cocok lewat nomor diisi, ragu',
      () {
        // Dulu seluruh tabel dibuang (null -> ML Kit). Sekarang 4 dari 5 Repeat
        // dijodohkan lewat nomornya; Repeat 5 dibiarkan kosong, semua sel ragu.
        final h = bacaanAwanKeHasilAsli(
          _jawab({
            'tabel': [
              {
                'judul': 'Before adjustment Reading',
                'kolom': ['No', 'a', 'b', 'c', 'd', 'e', 'f'],
                'baris': [
                  for (var r = 0; r < 4; r++)
                    [_s('${r + 1}'), for (var c = 0; c < 6; c++) _s('4,01')],
                ],
              },
            ],
          }),
          t,
        )!;
        final terisi = h.sel.where((x) => x.bacaan.teks != null).toList();
        expect(terisi, hasLength(24));
        expect(terisi.every((x) => x.sel.repeatNo != 5), isTrue);
        expect(
          terisi.every((x) => x.bacaan.keyakinan! <= keyakinanRagu),
          isTrue,
        );
      },
    );

    test('jumlah kolom data beda = tidak dipetakan', () {
      final h = bacaanAwanKeHasilAsli(
        _jawab({
          'tabel': [
            {
              'kolom': ['No', 'a', 'b', 'c'],
              'baris': [
                for (var r = 0; r < 5; r++)
                  [_s('${r + 1}'), _s('4,01'), _s('25'), _s('7,01')],
              ],
            },
          ],
        }),
        t,
      );
      expect(h, isNull);
    });
  });

  group('parsing kontrak toleran', () {
    test('angka JSON (bukan string) tidak diterima sebagai teks', () {
      final s = SelAwan.fromJson({'teks': 4.01, 'kosong': false});
      expect(s.teks, isNull);
    });

    test('teks + kosong bertentangan = ragu, teks dipertahankan', () {
      final s = SelAwan.fromJson({'teks': '4,01', 'kosong': true});
      expect(s.teks, '4,01');
      expect(s.kosong, isFalse);
      expect(s.ragu, isTrue);
    });
  });

  group('kode profil dari server', () {
    test('parsing: terisi, tanpa field, string kosong', () {
      final a = _jawab({
        'kode_profil_terdeteksi': ' oven ',
        'sumber_deteksi': 'judul',
      });
      expect(a.kodeProfilTerdeteksi, 'oven');
      expect(a.sumberDeteksi, 'judul');

      final b = _jawab({'nama_alat': 'OVEN'});
      expect(b.kodeProfilTerdeteksi, isNull);
      expect(b.sumberDeteksi, isNull);

      final c = _jawab({'kode_profil_terdeteksi': '  ', 'sumber_deteksi': ''});
      expect(c.kodeProfilTerdeteksi, isNull);
      expect(c.sumberDeteksi, isNull);
    });

    final dikenal = <FormulirDikenal>[
      (
        templateId: 'bath',
        kodeDokumen: 'SIDIK-FM-CAL-0504',
        judul: 'Calibration Worksheet - Bath',
      ),
      (
        templateId: 'oven',
        kodeDokumen: 'SIDIK-FM-CAL-0504',
        judul: 'Calibration Worksheet - Oven',
      ),
    ];

    test('kode dikenal -> profil itu dipilih, mengalahkan nama', () {
      final k = putuskanAlatDariAwan(
        _jawab({'nama_alat': 'OVEN', 'kode_profil_terdeteksi': 'bath'}),
        dikenal: dikenal,
        boleh: (_) => true,
      );
      expect((k as BukaOtomatis).formulir.templateId, 'bath');
    });

    test('kode null -> hasil sama dengan jalur nama lama', () {
      final k = putuskanAlatDariAwan(
        _jawab({'nama_alat': 'OVEN', 'judul': 'Calibration Worksheet'}),
        dikenal: dikenal,
        boleh: (_) => true,
      );
      expect((k as BukaOtomatis).formulir.templateId, 'oven');
    });

    test('kode tak dikenal atau tidak boleh -> fallback nama', () {
      bool bukanBath(String id) => id != 'bath';
      final data = {'nama_alat': 'OVEN', 'judul': 'Calibration Worksheet'};
      final dasar = putuskanAlatDariAwan(
        _jawab(data),
        dikenal: dikenal,
        boleh: bukanBath,
      );
      expect((dasar as BukaOtomatis).formulir.templateId, 'oven');

      final takDikenal = putuskanAlatDariAwan(
        _jawab({...data, 'kode_profil_terdeteksi': 'xyz'}),
        dikenal: dikenal,
        boleh: bukanBath,
      );
      expect((takDikenal as BukaOtomatis).formulir.templateId, 'oven');

      final dilarang = putuskanAlatDariAwan(
        _jawab({...data, 'kode_profil_terdeteksi': 'bath'}),
        dikenal: dikenal,
        boleh: bukanBath,
      );
      expect((dilarang as BukaOtomatis).formulir.templateId, 'oven');
    });
  });

  group('fallback: pembaca awan gagal -> ML Kit, tanpa melempar', () {
    final jpeg = Uint8List.fromList([1, 2, 3]);
    Future<Uint8List> lewat(Uint8List b) async => b;

    Future<HasilBacaAwan> baca(PindaiLembarAwanService s, {String? token}) =>
        bacaLembarAwanAman(
          service: s,
          bacaToken: () async => token,
          jpeg: jpeg,
          kecilkan: lewat,
        );

    test('503 pembaca_awan_tidak_aktif', () async {
      final r = await baca(MockPindaiLembarAwanService(), token: 't');
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.tidakAktif);
    });

    test('502 pembaca_awan_gagal', () async {
      final r = await baca(
        MockPindaiLembarAwanService(
          galat: const ApiException(
            'gagal',
            status: 502,
            body: {'kode': 'pembaca_awan_gagal'},
          ),
        ),
        token: 't',
      );
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.gagal);
    });

    test('429 terlalu sering', () async {
      final r = await baca(
        MockPindaiLembarAwanService(
          galat: const ApiException('sering', status: 429),
        ),
        token: 't',
      );
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.terlaluSering);
    });

    test('offline / timeout', () async {
      final r = await baca(
        MockPindaiLembarAwanService(
          galat: const KoneksiException('Server nggak nyaut.'),
        ),
        token: 't',
      );
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.offline);
    });

    test('TLS gagal (jam HP salah) bukan offline', () async {
      final r = await baca(
        MockPindaiLembarAwanService(
          galat: const KoneksiAmanException('Koneksi aman ke server gagal.'),
        ),
        token: 't',
      );
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.koneksiAman);
      final l10n = await AppLocalizations.delegate.load(const Locale('id'));
      expect(pesanGalatAwan(l10n, r.galat), l10n.pindaiAwanKoneksiAman);
      expect(l10n.pindaiAwanKoneksiAman, contains('jam & tanggal'));
      expect(
        pesanGalatAwan(l10n, const GalatPembacaAwan(JenisGalatAwan.gagal)),
        isNull,
      );
    });

    test('AuthException umum tidak dilabeli offline', () async {
      final g = GalatPembacaAwan.dari(const AuthException('x'));
      expect(g.jenis, JenisGalatAwan.lain);
    });

    test('tanpa token: tidak mengirim apa pun', () async {
      final s = MockPindaiLembarAwanService(hasil: _jawab({'judul': 'x'}));
      final r = await baca(s);
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.tanpaToken);
      expect(s.petunjukDiterima, isEmpty);
    });

    test('jawaban 200 kosong = cadangan', () async {
      final r = await baca(
        MockPindaiLembarAwanService(hasil: const BacaanLembarAwan()),
        token: 't',
      );
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.jawabanKosong);
    });

    test('foto rusak saat dikecilkan = cadangan, bukan crash', () async {
      final r = await bacaLembarAwanAman(
        service: MockPindaiLembarAwanService(hasil: _jawab({'judul': 'x'})),
        bacaToken: () async => 't',
        jpeg: jpeg,
        kecilkan: (b) async => kecilkanFotoAwan(b),
      );
      expect(r.bacaan, isNull);
      expect(r.galat!.jenis, JenisGalatAwan.lain);
    });
  });

  test('foto dikecilkan: sisi panjang 3000 px, JPEG, tegak', () {
    final asli = img.Image(width: 4500, height: 1500);
    final kecil = kecilkanFotoAwan(
      Uint8List.fromList(img.encodeJpg(asli, quality: 95)),
    );
    final d = img.decodeJpg(kecil)!;
    expect(sisiPanjangAwan, 3000);
    expect(d.width, sisiPanjangAwan);
    expect(d.height, 1000);

    final potret = kecilkanFotoAwan(
      Uint8List.fromList(img.encodeJpg(img.Image(width: 800, height: 1200))),
    );
    final p = img.decodeJpg(potret)!;
    expect((p.width, p.height), (800, 1200), reason: 'tidak dibesarkan');
  });

  test('3000 px / mutu 85 tetap jauh di bawah batas unggah server 8 MB', () {
    // Derau semu (jauh lebih berat dari foto lembar asli) 4000x3000.
    var x = 12345;
    final derau = img.Image(width: 3100, height: 2300);
    for (final p in derau) {
      x = (x * 1103515245 + 12345) & 0x7fffffff;
      p
        ..r = (x >> 8) & 255
        ..g = (x >> 16) & 255
        ..b = (x >> 4) & 255;
    }
    final kecil = kecilkanFotoAwan(
      Uint8List.fromList(img.encodeJpg(derau, quality: 90)),
    );
    expect(kecil.length, lessThan(8 * 1024 * 1024));
  });
}
