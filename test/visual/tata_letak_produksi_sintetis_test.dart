import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/providers/catatan_identifikasi_provider.dart';
import 'package:sidik_calibration/providers/pindai_lembar_awan_provider.dart';
import 'package:sidik_calibration/providers/worksheet_scan_provider.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/calibration/pindai_formulir_asli_flow.dart';
import 'package:sidik_calibration/services/catatan_identifikasi_lembar.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_enclosure.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart';
import 'package:sidik_calibration/services/pembaca_halaman.dart';
import 'package:sidik_calibration/services/pembaca_sel.dart';
import 'package:sidik_calibration/services/visual/bacaan_halaman_awal.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';
import 'package:sidik_calibration/services/visual/perluas_baris_foto.dart';

import 'bentuk_foto_uji.dart';

/// Tata letak yang terlihat pada respons server NYATA, ditiru dengan angka
/// karangan (tidak ada data produksi di repo):
///
///  - pH: titik set (4,00 / 7,00 / 10,01) ada di JUDUL KOLOM bukan di sel,
///    sudut kiri tabel berjudul "Solution Standard Repeat" (bukan "No."), sel
///    label baris pertama terbaca salah dan diragukan, lima baris Repeat, dua
///    tabel (sebelum / sesudah) tanpa judul;
///  - bath: grid 5 Repeat x 17 baris (15 baris TC bernomor, 4 terakhir
///    kosong, lalu "Indikator" dan "Suhu ruang"), judul kolom pertama = titik
///    set bukan "No.", plus tabel "Dimensi Alat" yang bukan tabel data.
///
/// Aturan yang dijaga: kotak yang ada tulisannya terisi (dengan atau tanpa
/// lapisan semantik); keraguan server menandai tetapi tidak membuang; sel
/// yang dibaca yakin tidak ikut kuning.
Map<String, Object?> _c(String? t, {bool ragu = false}) =>
    selJson(t, kosong: t == null, ragu: ragu);

Set<String> _kuning(HasilBacaAsli h) => {
  for (final s in h.sel)
    if (s.bacaan.teks != null && !selYakin(s.bacaan.keyakinan)) s.sel.kunci,
  ...h.gagalDibaca,
};

int _terisi(HasilBacaAsli h) =>
    h.sel.where((x) => x.bacaan.teks != null).length;

// --- pH ----------------------------------------------------------------------

const _titikPh = [4.0, 7.0, 10.01];

String _nilaiPh(int titik, int r) =>
    ['4.0${r + 1}', '7.0${r + 2}', '10.0$r'][titik];

Map<String, Object?> _tabelPh({bool labelPertamaRagu = true}) => {
  'judul': null,
  'kolom': ['Solution Standard Repeat', 'pH', '°C', 'pH', '°C', 'pH', '°C'],
  'baris': [
    for (var r = 0; r < 5; r++)
      [
        r == 0 ? _c('4.00', ragu: labelPertamaRagu) : _c('${r + 1}'),
        for (var t = 0; t < 3; t++) ...[_c(_nilaiPh(t, r)), _c('24.$r')],
      ],
  ],
};

List<Map<String, Object?>> _semantikPh({required bool ragu}) => [
  for (final tahap in ['sebelum_adjustment', 'sesudah_adjustment'])
    {
      'key': tahap,
      'judul': tahap == 'sebelum_adjustment'
          ? 'Before adjustment Reading'
          : 'After adjustment Reading',
      'kolom_terpetakan': <String>[],
      'peringatan': <String>[],
      'sel': [
        for (var t = 0; t < 3; t++)
          for (var r = 0; r < 5; r++) ...[
            for (final k in ['pembacaan', 'suhu'])
              {
                'kolom': k,
                'titik_ukur': _titikPh[t],
                'titik_teks': _titikPh[t].toStringAsFixed(2),
                'pengulangan': r + 1,
                'raw_text': k == 'suhu' ? '24.$r' : _nilaiPh(t, r),
                'nilai': double.parse(k == 'suhu' ? '24.$r' : _nilaiPh(t, r)),
                'status': 'terbaca',
                'confidence': 0.99,
                'ragu': ragu,
                'alasan': ragu ? ['uji'] : <String>[],
                'peringatan': <String>[],
              },
          ],
      ],
    },
];

BacaanLembarAwan _awanPh({
  bool semantik = false,
  bool raguServer = false,
  bool sel1Ragu = false,
}) {
  final tabel = [_tabelPh(), _tabelPh()];
  if (sel1Ragu) {
    (((tabel[0]['baris']! as List)[1] as List)[1] as Map)['ragu'] = true;
  }

  return jawabanAwan({
    'nama_alat': 'pH Meter',
    'judul': 'Calibration Worksheet',
    'identitas': <Object?>[],
    'tabel': tabel,
    if (semantik)
      'semantik': {
        'versi': 2,
        'profil': 'ph_meter',
        'bidang': <String, Object?>{},
        'tabel': _semantikPh(ragu: raguServer),
        'tak_terpetakan': <Object?>[],
        'peringatan': <String>[],
      },
  });
}

// --- bath --------------------------------------------------------------------

Map<String, Object?> _tabelBath() => {
  'judul': 'Data Kalibrasi',
  'kolom': ['( 60.0 ) (°C)', '1', '2', '3', '4', '5'],
  'baris': [
    for (var r = 1; r <= 15; r++)
      [
        _c('$r'),
        for (var c = 0; c < 5; c++)
          r <= 11 ? _c('60.${(r + c) % 4}') : _c(null),
      ],
    [_c('Indikator'), for (var c = 0; c < 5; c++) _c('60.${c % 3}')],
    [_c('Suhu ruang'), for (var c = 0; c < 5; c++) _c('24.${c % 3}')],
  ],
};

Map<String, Object?> _tabelDimensi() => {
  'judul': 'Dimensi Alat',
  'kolom': ['Enclosure Rectangular', 'Enclosure Silindris', 'Volume'],
  'baris': [
    [
      _c('Panjang (P) : 0,31 m'),
      _c('Jari-Jari (r) : m'),
      _c('Rectangular : P x L x T'),
    ],
    [_c('Lebar (L) : 0,27 m'), _c('Tinggi (T) : m'), _c('Volume : 0,0118 m³')],
    [_c('Tinggi (T) : 0,14 m'), _c('π : 3.14'), _c('Silindris : πr² x T')],
  ],
};

BacaanLembarAwan _awanBath({bool semantik = false, bool ragu = false}) =>
    jawabanAwan({
      'nama_alat': 'Water Bath',
      'judul': 'Calibration Worksheet',
      'identitas': <Object?>[],
      'tabel': [_tabelDimensi(), _tabelBath()],
      if (semantik)
        'semantik': {
          'versi': 1,
          'profil': 'bath',
          'bidang': <String, Object?>{},
          'tak_terpetakan': <Object?>[],
          'peringatan': <String>[],
          'tabel': [
            {
              'key': 'grid',
              'judul': 'Data Kalibrasi',
              'kolom_terpetakan': <String>[],
              'peringatan': <String>[],
              // Server memetakan baris TC bernomor saja; baris Indikator dan
              // Suhu ruang tidak ikut (jalur bentuk yang mengisinya).
              'sel': [
                for (var r = 1; r <= 11; r++)
                  for (var c = 0; c < 5; c++)
                    {
                      'kolom': 'pembacaan',
                      'titik_ukur': r,
                      'titik_teks': '$r',
                      'pengulangan': c + 1,
                      'baris_ke': r,
                      'raw_text': '60.${(r + c) % 4}',
                      'nilai': double.parse('60.${(r + c) % 4}'),
                      'status': 'terbaca',
                      'confidence': 0.95,
                      'ragu': ragu,
                      'alasan': ragu ? ['uji'] : <String>[],
                      'peringatan': <String>[],
                    },
              ],
            },
          ],
        },
    });

({HasilBacaAsli h, WorksheetTemplate t}) _petaBath(BacaanLembarAwan b) {
  final dasar = muatTemplat('oven-0504');
  final luas = perluasGridDariFoto(dasar, b);
  final t = luas?.template ?? dasar;

  return (h: bacaanAwanKeHasilAsli(b, t)!, t: t);
}

// --- layar (field) -----------------------------------------------------------

class _Hal implements PembacaHalaman {
  @override
  Future<List<TeksTerbaca>> baca(img.Image citra, {FotoAsli? asli}) async =>
      const [];

  @override
  Future<void> tutup() async {}
}

class _Sel implements PembacaSel {
  @override
  Future<BacaanSel> baca(img.Image potongan) async =>
      (teks: null, keyakinan: null, didalamKotak: true);

  @override
  Future<void> tutup() async {}
}

Future<void> _jalankanLayar(
  WidgetTester tester,
  LembarKerjaState isian,
  WorksheetTemplate template,
  BacaanLembarAwan awan,
) async {
  var terisi = -1;
  final png = Uint8List.fromList(
    img.encodePng(img.Image(width: 40, height: 30)),
  );
  tempelBacaanAwan(png, awan);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        catatanIdentifikasiLembarProvider.overrideWithValue(
          CatatanIdentifikasiMemori(),
        ),
        pembacaAwanAktifProvider.overrideWithValue(true),
        bacaLembarAwanProvider.overrideWithValue(
          (jpeg, {petunjukAlat, kodeProfil, equipmentId}) async =>
              (bacaan: awan, galat: null),
        ),
        pabrikPembacaPindaiProvider.overrideWithValue((
          sel: _Sel.new,
          qr: () => throw UnimplementedError(),
          halaman: _Hal.new,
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
                template: template,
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
}

List<SelCek> _selTabel(LembarKerjaState s) =>
    s.daftarSelCek().where((c) => c.jenis != JenisSelCek.isian).toList();

void main() {
  final templatPh = muatTemplat('ph_meter-0509');

  group('pH: titik set di judul kolom, label sudut bukan "No."', () {
    test('tanpa semantik: 60/60 terisi, tidak ada kuning palsu', () {
      final h = bacaanAwanKeHasilAsli(_awanPh(), templatPh)!;
      expect(_terisi(h), 60);
      expect(_kuning(h), isEmpty);
      // Nilai mendarat di kotaknya: Repeat 2, titik 7,00, sesudah.
      String? teks(String k) =>
          h.sel.firstWhere((x) => x.sel.kunci == k).bacaan.teks;
      expect(teks('sebelum_adjustment|2|2|pembacaan'), _nilaiPh(1, 1));
      expect(teks('sesudah_adjustment|3|5|pembacaan'), _nilaiPh(2, 4));
      expect(teks('sebelum_adjustment|1|1|suhu'), '24.0');
    });

    test('tanpa semantik: sel yang diragukan server tetap terisi, kuning '
        'hanya sel itu', () {
      final h = bacaanAwanKeHasilAsli(_awanPh(sel1Ragu: true), templatPh)!;
      expect(_terisi(h), 60);
      expect(_kuning(h), hasLength(1));
    });

    test('dengan semantik, server menandai SEMUA ragu: semua tetap terisi', () {
      final h = bacaanAwanKeHasilAsli(
        _awanPh(semantik: true, raguServer: true),
        templatPh,
      )!;
      expect(_terisi(h), 60);
      expect(_kuning(h), hasLength(60));
    });

    test('dengan semantik yakin: 60/60 terisi, 0 kuning', () {
      final h = bacaanAwanKeHasilAsli(_awanPh(semantik: true), templatPh)!;
      expect(_terisi(h), 60);
      expect(_kuning(h), isEmpty);
    });

    testWidgets('layar: semua kotak pH terisi tanpa semantik', (tester) async {
      final isian = LembarKerjaState(
        bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
        clientRequestId: 'uuid-uji',
      );
      await _jalankanLayar(tester, isian, templatPh, _awanPh());
      final sel = _selTabel(isian);
      expect(sel, hasLength(60));
      expect(sel.where((c) => c.ragu), isEmpty);
      expect(
        isian.titik[7.00]!.kotak('sesudah_adjustment', 'pembacaan', 1).text,
        isNotEmpty,
      );
    });
  });

  group('bath: grid dengan judul kolom pertama = titik set', () {
    test(
      'tanpa semantik: semua kotak yang ada tulisannya terisi, 0 kuning',
      () {
        final p = _petaBath(_awanBath());
        // 11 baris TC + Indikator + Suhu ruang, 5 Repeat. Empat baris TC
        // terakhir kosong di kertas: tidak ada kotaknya, tidak diisi.
        expect(p.t.selAsli, hasLength(65));
        expect(_terisi(p.h), 65);
        expect(_kuning(p.h), isEmpty);
        String? teks(String k) =>
            p.h.sel.firstWhere((x) => x.sel.kunci == k).bacaan.teks;
        expect(teks('grid|1|1|pembacaan'), '60.1');
        expect(teks('grid|12|1|pembacaan'), '60.0'); // Indikator
        expect(teks('grid|13|5|pembacaan'), '24.1'); // Suhu ruang
      },
    );

    test('dengan semantik yang hanya memetakan baris TC: Indikator dan Suhu '
        'ruang tetap terisi dari bentuk', () {
      final p = _petaBath(_awanBath(semantik: true));
      expect(_terisi(p.h), 65);
      expect(_kuning(p.h), isEmpty);
    });

    test('semantik menandai ragu: terisi dan kuning hanya sel semantik', () {
      final p = _petaBath(_awanBath(semantik: true, ragu: true));
      expect(_terisi(p.h), 65);
      expect(_kuning(p.h), hasLength(55));
    });

    testWidgets('layar: grid Enclosure terisi tanpa semantik', (tester) async {
      final isian = LembarKerjaState(
        bentuk: LembarKerja.fromJson(contohBentukLembarKerjaBath()),
        clientRequestId: 'uuid-uji',
      );
      await _jalankanLayar(
        tester,
        isian,
        muatTemplat('oven-0504'),
        _awanBath(),
      );
      final sel = _selTabel(isian);
      expect(sel, hasLength(65));
      expect(sel.where((c) => c.ragu), isEmpty);
    });
  });

  test('pita rentang alat: nilai di luar pita pada baris Termokopel TETAP '
      'kuning, Suhu ruang 24 C tidak', () {
    final b = jawabanAwan({
      'nama_alat': 'Water Bath',
      'identitas': <Object?>[],
      'tabel': [
        {
          ..._tabelBath(),
          'baris': [
            for (var r = 0; r < 17; r++)
              [
                for (var c = 0; c < 6; c++)
                  // TC 3, Repeat 2 terbaca di luar pita kerja (120,5).
                  (r == 2 && c == 2)
                      ? _c('120.5')
                      : (_tabelBath()['baris']! as List)[r][c]
                            as Map<String, Object?>,
              ],
          ],
        },
      ],
    });
    final dasar = muatTemplat('oven-0504');
    final luas = perluasGridDariFoto(dasar, b)!;
    final dgnPita = luas.template.dengan(
      selAsli: [
        for (final s in luas.template.selAsli)
          SelTemplateAsli(
            kunci: s.kunci,
            tabelId: s.tabelId,
            barisKe: s.barisKe,
            repeatNo: s.repeatNo,
            fieldId: s.fieldId,
            tahap: s.tahap,
            aturan: const AturanSelAsli(min: 30, maks: 100),
            titikUkur: s.titikUkur,
            standardId: s.standardId,
            kotak: s.kotak,
          ),
      ],
    );
    final h = bacaanAwanKeHasilAsli(b, dgnPita)!;
    expect(_terisi(h), 65);
    expect(_kuning(h), {'grid|3|2|pembacaan'});
    final teks = h.sel
        .firstWhere((x) => x.sel.kunci == 'grid|3|2|pembacaan')
        .bacaan
        .teks;
    expect(teks, '120.5', reason: 'nilai tidak diubah, hanya ditandai');
  });

  test('isi lembar tidak bergantung pada kunci jawaban yang dipakai', () {
    // Pengaman bentuk JSON tabel: kunci `semantik` hilang sama sekali.
    final j =
        jsonDecode(
              jsonEncode({
                'data': {
                  'tabel': [_tabelPh()],
                },
              }),
            )
            as Map<String, dynamic>;
    expect(BacaanLembarAwan.fromJson(j).semantik, isNull);
  });
}
