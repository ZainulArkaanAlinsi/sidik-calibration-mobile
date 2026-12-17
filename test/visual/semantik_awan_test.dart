import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/providers/catatan_identifikasi_provider.dart';
import 'package:sidik_calibration/providers/pindai_lembar_awan_provider.dart';
import 'package:sidik_calibration/providers/worksheet_scan_provider.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/calibration/pindai_formulir_asli_flow.dart';
import 'package:sidik_calibration/services/api_client.dart';
import 'package:sidik_calibration/services/catatan_identifikasi_lembar.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/pindai_lembar_awan_service.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

/// `data.semantik` (API PR #362): parse, pemetaan kunci skema -> sel templat,
/// dan alur ujung ke ujung. Fixture = jawaban server SINTETIS berbentuk
/// kontrak; bukan bukti akurasi baca foto nyata.
WorksheetTemplate _templat() => WorksheetTemplate.fromJson(
  jsonDecode(
        File('test/assets/template-asli-ph_meter-0509.json').readAsStringSync(),
      )
      as Map<String, dynamic>,
);

Map<String, Object?> _bukti(
  String? raw, {
  String status = 'terbaca',
  bool ragu = false,
  List<String> alasan = const [],
  bool denganNilai = true,
}) => {
  'raw_text': raw,
  'nilai': raw != null && denganNilai
      ? double.parse(raw.replaceAll(',', '.'))
      : null,
  'status': status,
  'confidence': 0.9,
  'bbox': raw == null ? null : {'x0': 0.1, 'y0': 0.1, 'x1': 0.2, 'y1': 0.2},
  'ragu': ragu,
  'alasan': alasan,
};

Map<String, Object?> _sel(
  String kolom,
  double? titik,
  int ulang,
  Map<String, Object?> bukti,
) => {
  'kolom': kolom,
  'titik_ukur': titik,
  'titik_teks': titik?.toString(),
  'pengulangan': ulang,
  ...bukti,
  'peringatan': <String>[],
};

BacaanLembarAwan _jawab(Map<String, Object?> semantik, {Object? tabel}) =>
    BacaanLembarAwan.fromJson(
      jsonDecode(
            jsonEncode({
              'data': {
                'nama_alat': 'pH Meter',
                'tabel': tabel ?? <Object>[],
                'semantik': semantik,
              },
            }),
          )
          as Map<String, dynamic>,
    );

Map<String, Object?> _tabel(
  String key,
  List<Map<String, Object?>> sel, {
  String judul = '',
  List<String> peringatan = const [],
}) => {
  'key': key,
  'judul': judul,
  'kolom_terpetakan': <Object>[],
  'sel': sel,
  'peringatan': peringatan,
};

Map<String, Object?> _sem({
  List<Map<String, Object?>> tabel = const [],
  Map<String, Object?> bidang = const {},
  List<Map<String, Object?>> tak = const [],
  List<String> peringatan = const [],
}) => {
  'versi': 1,
  'profil': 'ph_meter',
  'baca_ulang': 'selesai',
  'bidang': bidang,
  'tabel': tabel,
  'tak_terpetakan': tak,
  'peringatan': peringatan,
};

Map<String, ({String? teks, double? keyakinan})> _perKunci(HasilBacaAsli h) => {
  for (final s in h.sel)
    s.sel.kunci: (teks: s.bacaan.teks, keyakinan: s.bacaan.keyakinan),
};

class _HalamanHitung implements PembacaHalaman {
  int dipanggil = 0;

  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async {
    dipanggil++;
    return const [];
  }

  @override
  Future<void> tutup() async {}
}

class _SelKosong implements PembacaSel {
  @override
  Future<BacaanSel> baca(img.Image potongan) async =>
      (teks: null, keyakinan: null, didalamKotak: true);

  @override
  Future<void> tutup() async {}
}

void main() {
  final t = _templat();

  group('parse data.semantik', () {
    test('semantik tidak ada / null / bukan objek = null (jalur lama)', () {
      for (final data in [
        {'nama_alat': 'x'},
        {'nama_alat': 'x', 'semantik': null},
        {'nama_alat': 'x', 'semantik': 'rusak'},
        {'nama_alat': 'x', 'semantik': <Object>[]},
      ]) {
        expect(
          BacaanLembarAwan.fromJson({'data': data}).semantik,
          isNull,
          reason: '$data',
        );
      }
    });

    test('bukti: raw_text dipertahankan, status, ragu, alasan', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel(
                'pembacaan',
                4.0,
                1,
                _bukti('4,0', ragu: true, alasan: ['keyakinan_rendah']),
              ),
              _sel('pembacaan', 7.0, 1, _bukti(null, status: 'kosong')),
              _sel(
                'pembacaan',
                10.01,
                1,
                _bukti('10,02', status: 'dicoret_diganti', ragu: true),
              ),
            ]),
          ],
          tak: [
            {'jenis': 'kolom', 'teks': 'Catatan'},
          ],
          peringatan: ['x'],
        ),
      ).semantik!;

      expect(b.profil, 'ph_meter');
      expect(b.takTerpetakan.single.teks, 'Catatan');
      expect(b.peringatan, ['x']);
      final sel = b.tabel.single.sel;
      expect(sel[0].bukti.teks, '4,0'); // bentuk tulisan tidak hilang
      expect(sel[0].bukti.ragu, isTrue);
      expect(sel[0].bukti.alasan, ['keyakinan_rendah']);
      expect(sel[1].bukti.bisaDiisi, isFalse);
      expect(sel[2].bukti.dicoretDiganti, isTrue);
      expect(sel[2].titikUkur, 10.01);
      expect(sel[2].pengulangan, 1);
    });

    test('toleran: tipe salah tidak melempar dan tidak jadi angka', () {
      final s = BacaanLembarAwan.fromJson({
        'data': {
          'semantik': {
            'profil': 5,
            'bidang': {'a': 'x', 'b': null, 'c': 3},
            'tabel': [
              {
                'key': 'sesudah_adjustment',
                'sel': [
                  {
                    'kolom': 'pembacaan',
                    'titik_ukur': 'x',
                    'pengulangan': 'y',
                    'raw_text': 4.01,
                    'nilai': <Object>[],
                    'status': 7,
                  },
                  'bukan objek',
                ],
              },
              'bukan objek',
            ],
            'tak_terpetakan': 'x',
            'peringatan': [1, null, ' ok '],
          },
        },
      }).semantik;
      expect(s, isNotNull);
      expect(s!.peringatan, ['ok']);
      expect(s.tabel.single.sel.single.bukti.bisaDiisi, isFalse);
    });
  });

  group('pemetaan kunci skema -> sel templat', () {
    test('urutan sel diacak + kolom tak dikenal + bentuk tabel foto '
        'diabaikan: sel masuk menurut kunci', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              // sengaja diacak: repeat 2 dulu, suhu dulu
              _sel('pembacaan', 10.01, 2, _bukti('10,05')),
              _sel('suhu', 4.0, 1, _bukti('25,1')),
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              _sel('pembacaan', 7.0, 3, _bukti('7,03')),
            ]),
          ],
        ),
        // Tabel lama sengaja bentuk yang tidak pas: tidak boleh dipakai.
        tabel: [
          {
            'judul': 'x',
            'kolom': ['a'],
            'baris': [
              [
                {
                  'teks': '9,99',
                  'kosong': false,
                  'dicoret': false,
                  'ragu': false,
                },
              ],
            ],
          },
        ],
      );
      final h = bacaanAwanKeHasilAsli(b, t)!;
      final p = _perKunci(h);

      expect(p['sesudah_adjustment|1|1|pembacaan']!.teks, '4,01');
      expect(p['sesudah_adjustment|1|1|suhu']!.teks, '25,1');
      expect(p['sesudah_adjustment|3|2|pembacaan']!.teks, '10,05');
      expect(p['sesudah_adjustment|2|3|pembacaan']!.teks, '7,03');
      // Tabel sebelum_adjustment tak tersentuh: kosong.
      expect(p['sebelum_adjustment|1|1|pembacaan']!.teks, isNull);
      expect(p.values.where((e) => e.teks == '9,99'), isEmpty);
    });

    test('kolom hilang: hanya sel yang dikirim yang terisi', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sebelum_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti('4,02')),
            ]),
          ],
        ),
      );
      final p = _perKunci(bacaanAwanKeHasilAsli(b, t)!);
      final terisi = p.entries.where((e) => e.value.teks != null).toList();
      expect(terisi.map((e) => e.key), ['sebelum_adjustment|1|1|pembacaan']);
    });

    test('kosong / tak_terbaca tanpa nilai: tidak diisi dan tidak masuk '
        'usulan', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sebelum_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti(null, status: 'kosong')),
              _sel(
                'pembacaan',
                4.0,
                2,
                _bukti('4,O2', status: 'tak_terbaca', denganNilai: false),
              ),
              _sel('pembacaan', 4.0, 3, _bukti('4,03')),
            ]),
          ],
        ),
      );
      final h = bacaanAwanKeHasilAsli(b, t)!;
      final p = _perKunci(h);
      expect(p['sebelum_adjustment|1|1|pembacaan']!.teks, isNull);
      expect(p['sebelum_adjustment|1|2|pembacaan']!.teks, isNull);
      expect(p['sebelum_adjustment|1|3|pembacaan']!.teks, '4,03');
      expect(h.statusIsi.keys, ['sebelum_adjustment|1|3|pembacaan']);
    });

    test('ragu dan dicoret_diganti: keyakinan di bawah ambang kuning', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              _sel(
                'pembacaan',
                4.0,
                2,
                _bukti('4,02', ragu: true, alasan: ['keyakinan_rendah']),
              ),
              _sel(
                'pembacaan',
                4.0,
                3,
                _bukti('4,03', status: 'dicoret_diganti', ragu: true),
              ),
            ]),
          ],
        ),
      );
      final p = _perKunci(bacaanAwanKeHasilAsli(b, t)!);
      expect(
        p['sesudah_adjustment|1|1|pembacaan']!.keyakinan,
        greaterThanOrEqualTo(0.7),
      );
      expect(p['sesudah_adjustment|1|2|pembacaan']!.keyakinan, lessThan(0.7));
      expect(p['sesudah_adjustment|1|3|pembacaan']!.teks, '4,03');
      expect(p['sesudah_adjustment|1|3|pembacaan']!.keyakinan, lessThan(0.7));
    });

    test('titik tak dikenal / pengulangan di luar templat: dilewati, '
        'dihitung sebagai catatan', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              _sel('pembacaan', 9.0, 1, _bukti('9,01')),
              _sel('pembacaan', 4.0, 9, _bukti('4,09')),
            ]),
          ],
          tak: [
            {'jenis': 'kolom', 'teks': 'Remark'},
          ],
          peringatan: ['urutan_titik_tidak_monoton'],
        ),
      );
      final h = bacaanAwanKeHasilAsli(b, t)!;
      final p = _perKunci(h);
      expect(p.values.where((e) => e.teks != null).map((e) => e.teks), [
        '4,01',
      ]);
      // 1 tak_terpetakan + 1 peringatan + 2 sel tanpa tempat.
      expect(h.catatanPemetaan, 4);
      // Dua nilai bernilai tak punya tempat: dikabarkan ke teknisi.
      expect(h.nilaiTakDitempatkan, 2);
    });

    test('titik beda tipis dari titik templat: terisi sebagai RAGU, '
        'tidak dihitung hilang', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              // tercetak 10.0, templat 10.01
              _sel('pembacaan', 10.0, 1, _bukti('10,02')),
            ]),
          ],
        ),
      );
      final h = bacaanAwanKeHasilAsli(b, t)!;
      final p = _perKunci(h);
      expect(p['sesudah_adjustment|3|1|pembacaan']!.teks, '10,02');
      expect(p['sesudah_adjustment|3|1|pembacaan']!.keyakinan, lessThan(0.7));
      expect(
        p['sesudah_adjustment|1|1|pembacaan']!.keyakinan,
        greaterThan(0.7),
      );
      expect(h.nilaiTakDitempatkan, 0);
    });

    test('titik beda tipis tidak menimpa jawaban pasti; dua nilai berebut '
        'satu sel: tak satu pun dipilih, keduanya dikabarkan', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              _sel('pembacaan', 4.03, 1, _bukti('4,99')), // kalah dari pasti
              _sel('pembacaan', 7.0, 1, _bukti('7,01')),
              _sel('pembacaan', 7.03, 1, _bukti('7,02')), // kalah dari pasti
              _sel('pembacaan', 10.0, 1, _bukti('10,01')),
              _sel('pembacaan', 10.005, 1, _bukti('10,02')),
            ]),
          ],
        ),
      );
      final h = bacaanAwanKeHasilAsli(b, t)!;
      final p = _perKunci(h);
      expect(p['sesudah_adjustment|1|1|pembacaan']!.teks, '4,01');
      expect(p['sesudah_adjustment|2|1|pembacaan']!.teks, '7,01');
      expect(p['sesudah_adjustment|3|1|pembacaan']!.teks, isNull);
      expect(p.values.where((e) => e.teks == '4,99'), isEmpty);
      // 2 sel kalah dari jawaban pasti + 2 sel berebut satu titik.
      expect(h.nilaiTakDitempatkan, 4);
    });

    test('semua terpetakan: tidak ada kabar nilai hilang', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              _sel('pembacaan', 4.0, 2, _bukti(null, status: 'kosong')),
            ]),
          ],
        ),
      );
      expect(bacaanAwanKeHasilAsli(b, t)!.nilaiTakDitempatkan, 0);
    });

    test('tabel dengan kunci tak dikenal: tidak ada yang diisi, tabel lain '
        'memakai jalur lama (tak berubah)', () {
      final b = _jawab(
        _sem(
          tabel: [
            _tabel('tidak_ada', [_sel('pembacaan', 4.0, 1, _bukti('4,01'))]),
          ],
        ),
      );
      // Tidak ada sel terpetakan dan tabel lama kosong: null (ML Kit).
      expect(bacaanAwanKeHasilAsli(b, t), isNull);
    });

    test('bidang di luar tabel: isian templat menurut kunci', () {
      final b = _jawab(
        _sem(
          bidang: {
            'suhu_awal': _bukti('25,1'),
            'kelembaban_awal': _bukti(null, status: 'kosong'),
            'kolom_asing': _bukti('1,0'),
          },
        ),
      );
      final h = bacaanAwanKeHasilAsli(b, t)!;
      final isi = {for (final i in h.isian) i.isian.kode: i.bacaan.teks};
      expect(isi['suhu_awal'], '25,1');
      expect(isi['kelembaban_awal'], isNull);
      expect(isi.containsKey('kolom_asing'), isFalse);
    });

    test('semantik null: hasil sama dengan jalur lama (tanpa catatan)', () {
      final b = BacaanLembarAwan.fromJson({
        'data': {
          'nama_alat': 'x',
          'identitas': [
            {'label': 'Suhu awal', 'nilai': '25,0', 'ragu': false},
          ],
          'tabel': <Object>[],
        },
      });
      expect(b.semantik, isNull);
      final h = bacaanAwanKeHasilAsli(b, t)!;
      expect(h.catatanPemetaan, 0);
      expect(
        {for (final i in h.isian) i.isian.kode: i.bacaan.teks}['suhu_awal'],
        '25,0',
      );
    });
  });

  group('kode_profil di permintaan', () {
    Future<Map<String, String>> kirim(String? kode) async {
      late Map<String, String> kolom;
      final klien = _KlienRekam((r) => kolom = Map.of(r.fields));
      final svc = ApiPindaiLembarAwanService(
        ApiClient(client: klien, baseUrl: 'http://uji'),
      );
      await svc.baca(
        'tok',
        jpeg: Uint8List.fromList([1, 2, 3]),
        petunjukAlat: 'pH Meter',
        kodeProfil: kode,
      );

      return kolom;
    }

    test('dikirim bila ada, tidak bila kosong/null', () async {
      expect((await kirim('ph_meter'))['kode_profil'], 'ph_meter');
      expect((await kirim('  '))['kode_profil'], isNull);
      expect((await kirim(null))['kode_profil'], isNull);
    });

    test('dipotong 60 karakter', () async {
      expect((await kirim('a' * 90))['kode_profil'], 'a' * 60);
    });
  });

  group('equipment_id di permintaan', () {
    Future<Map<String, String>> kirim(int? id) async {
      late Map<String, String> kolom;
      final klien = _KlienRekam((r) => kolom = Map.of(r.fields));
      final svc = ApiPindaiLembarAwanService(
        ApiClient(client: klien, baseUrl: 'http://uji'),
      );
      await svc.baca(
        'tok',
        jpeg: Uint8List.fromList([1, 2, 3]),
        kodeProfil: 'timbangan',
        equipmentId: id,
      );

      return kolom;
    }

    test('dikirim bila ada', () async {
      final k = await kirim(42);
      expect(k['equipment_id'], '42');
      expect(k['kode_profil'], 'timbangan');
    });

    test('tidak dikirim bila null, 0, atau negatif', () async {
      expect((await kirim(null)).containsKey('equipment_id'), isFalse);
      expect((await kirim(0)).containsKey('equipment_id'), isFalse);
      expect((await kirim(-3)).containsKey('equipment_id'), isFalse);
    });
  });

  group('alur: semantik -> field lembar', () {
    Future<({int terisi, _HalamanHitung halaman, List<String?> kode})> jalankan(
      WidgetTester tester, {
      required LembarKerjaState isian,
      required BacaanLembarAwan awan,
    }) async {
      final halaman = _HalamanHitung();
      final kode = <String?>[];
      var terisi = -1;
      final png = Uint8List.fromList(
        img.encodePng(img.Image(width: 40, height: 30)),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            catatanIdentifikasiLembarProvider.overrideWithValue(
              CatatanIdentifikasiMemori(),
            ),
            pembacaAwanAktifProvider.overrideWithValue(true),
            bacaLembarAwanProvider.overrideWithValue((
              jpeg, {
              petunjukAlat,
              kodeProfil,
              equipmentId,
            }) async {
              kode.add(kodeProfil);
              return (bacaan: awan, galat: null);
            }),
            pabrikPembacaPindaiProvider.overrideWithValue((
              sel: _SelKosong.new,
              qr: () => throw UnimplementedError(),
              halaman: () => halaman,
            )),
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
                    template: t,
                    bitaAwal: png,
                    tanpaDialogFotoUlang: true,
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
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(seconds: 1));

      return (terisi: terisi, halaman: halaman, kode: kode);
    }

    LembarKerjaState lembar() => LembarKerjaState(
      bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
      clientRequestId: 'uuid-test',
    );

    testWidgets('mengisi field menurut kunci, nilai lama tidak ditimpa, '
        'ragu ditandai, tanpa kabar catatan tambahan, ML Kit tidak dipanggil', (
      tester,
    ) async {
      final isian = lembar();
      isian.titik[7.00]!.kotak('sesudah_adjustment', 'pembacaan', 0).text =
          '7,00';

      final awan = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel('pembacaan', 7.0, 1, _bukti('7,05')), // sudah ada: tetap
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              _sel(
                'pembacaan',
                10.01,
                1,
                _bukti('10,02', ragu: true, alasan: ['keyakinan_rendah']),
              ),
              _sel('pembacaan', 4.0, 2, _bukti(null, status: 'kosong')),
            ]),
          ],
          tak: [
            {'jenis': 'kolom', 'teks': 'Catatan'},
          ],
        ),
      );

      final r = await jalankan(tester, isian: isian, awan: awan);

      String nilai(double titik) =>
          isian.titik[titik]!.kotak('sesudah_adjustment', 'pembacaan', 0).text;

      expect(r.kode, ['ph_meter']);
      expect(r.halaman.dipanggil, 0);
      expect(r.terisi, 2);
      expect(nilai(4.00), '4,01');
      expect(nilai(7.00), '7,00', reason: 'nilai lama tidak ditimpa');
      expect(nilai(10.01), '10,02');
      expect(
        isian.titik[4.00]!.kotak('sesudah_adjustment', 'pembacaan', 1).text,
        isEmpty,
        reason: 'status kosong: field tidak disentuh',
      );
      final ragu = isian.bacaanMesinSel.values
          .where((b) => b.teksMentah == '10,02')
          .single;
      expect(ragu.keyakinan, lessThan(0.7));
      final yakin = isian.bacaanMesinSel.values
          .where((b) => b.teksMentah == '4,01')
          .single;
      expect(yakin.keyakinan, greaterThanOrEqualTo(0.7));

      expect(find.byType(SnackBar), findsOneWidget);
      // Pemilik 9 Des 2026: foto langsung masuk lembar, tanpa kabar catatan tambahan.
      expect(find.textContaining('catatan pemetaan'), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('tidak bisa ditempatkan'), findsNothing);
    });

    testWidgets('nilai yang tak bisa ditempatkan: sisanya tetap terisi dan '
        'teknisi dikabari dengan jumlahnya', (tester) async {
      final isian = lembar();
      final awan = _jawab(
        _sem(
          tabel: [
            _tabel('sesudah_adjustment', [
              _sel('pembacaan', 4.0, 1, _bukti('4,01')),
              _sel('pembacaan', 9.0, 1, _bukti('9,01')),
              _sel('pembacaan', 4.0, 9, _bukti('4,09')),
            ]),
          ],
        ),
      );

      final r = await jalankan(tester, isian: isian, awan: awan);

      expect(r.terisi, 1);
      expect(
        isian.titik[4.00]!.kotak('sesudah_adjustment', 'pembacaan', 0).text,
        '4,01',
      );
      expect(
        find.textContaining(
          '2 nilai dari foto tidak bisa ditempatkan — cek manual',
        ),
        findsOneWidget,
      );
    });
  });
}

class _KlienRekam extends http.BaseClient {
  _KlienRekam(this.rekam);

  final void Function(http.MultipartRequest r) rekam;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await request.finalize().toBytes();
    rekam(request as http.MultipartRequest);

    return http.StreamedResponse(
      Stream.value(
        utf8.encode(
          jsonEncode({
            'data': {'nama_alat': 'BATH', 'tabel': <Object>[]},
          }),
        ),
      ),
      200,
      headers: const {'content-type': 'application/json'},
    );
  }
}
