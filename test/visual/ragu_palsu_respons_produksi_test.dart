import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_enclosure.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/ocr_angka/aturan_format_sel.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';
import 'package:sidik_calibration/services/visual/perluas_baris_foto.dart';

import 'bentuk_foto_uji.dart';

/// Penjaga "ragu palsu": sel yang DIBACA YAKIN server tidak boleh tampil kuning.
/// Himpunan sel kuning (keyakinan < 0,90 / null, atau perlu cek) HARUS sama
/// dengan sel `ragu` dari server + kegagalan pasti (dicoret, tak terbaca).
Set<String> _kuning(HasilBacaAsli h) => {
  for (final s in h.sel)
    if (s.bacaan.teks != null && !selYakin(s.bacaan.keyakinan)) s.sel.kunci,
  ...h.gagalDibaca,
};

final _angka = RegExp(r'^\d+([.,]\d+)?$');

/// Sel data (bukan label kolom pertama) berisi angka, urut kertas.
List<Map<String, dynamic>> _selData(Object? tabel) => [
  for (final t in tabel! as List<dynamic>)
    for (final b in (t as Map<String, dynamic>)['baris'] as List<dynamic>)
      for (var k = 1; k < (b as List<dynamic>).length; k++)
        if (_angka.hasMatch(
          (((b[k]) as Map<String, dynamic>)['teks'] as String?)?.trim() ?? '',
        ))
          b[k] as Map<String, dynamic>,
];

Map<String, dynamic> _fixtureProduksi() =>
    jsonDecode(
          File(
            'test/assets/respons-pindai-waterbath-11des.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;

Map<String, dynamic> _data(Map<String, dynamic> j) =>
    (j['data'] ?? j) as Map<String, dynamic>;

/// Tandai [n] sel data `ragu` seperti produksi (jumlah_sel_ragu=4), tersebar.
void _tandaiRagu(Map<String, dynamic> j, int n) {
  final sel = _selData(_data(j)['tabel']);
  for (var i = 0; i < n; i++) {
    sel[(i * 13 + 5) % sel.length]['ragu'] = true;
  }
}

int _raguServer(BacaanLembarAwan b) => [
  for (final t in b.tabel)
    for (final r in t.baris)
      for (var k = 1; k < r.length; k++)
        if (r[k].ragu && (r[k].teks ?? '').isNotEmpty) r[k],
].length;

void main() {
  final templatOven = muatTemplat('oven-0504');

  test('respons produksi + 4 sel ragu server: kuning di app == ragu server', () {
    final j = _fixtureProduksi();
    _tandaiRagu(j, 4);
    final b = BacaanLembarAwan.fromJson(j);
    final luas = perluasGridDariFoto(templatOven, b)!;
    final h = bacaanAwanKeHasilAsli(b, luas.template)!;
    // ignore: avoid_print
    print(
      'waterbath: server ragu=${_raguServer(b)} app kuning=${_kuning(h).length}',
    );
    expect(_raguServer(b), 4);
    expect(_kuning(h), hasLength(4));
  });

  test('state lembar (grid Enclosure): ragu di daftar cek == ragu server', () {
    final j = _fixtureProduksi();
    _tandaiRagu(j, 4);
    final b = BacaanLembarAwan.fromJson(j);
    final s = LembarKerjaState(
      bentuk: LembarKerja.fromJson(contohBentukLembarKerjaOven()),
      clientRequestId: '0b7c6a52-3f7e-4d55-9a3b-2c1d0e9f8a99',
    );
    final luas = perluasGridDariFoto(templatOven, b)!;
    s.grid!.bentuk.perluasSensor(luas.jumlahTermokopel);
    final h = bacaanAwanKeHasilAsli(b, luas.template)!;
    s.terapkanHasilFotoAsli([
      for (final x in h.sel)
        if ((x.bacaan.teks ?? '').isNotEmpty)
          (
            tabelId: x.sel.tabelId,
            tahap: x.sel.tahap,
            barisKe: x.sel.barisKe,
            repeatNo: x.sel.repeatNo,
            fieldId: x.sel.fieldId,
            teks: x.bacaan.teks!,
            keyakinan: x.bacaan.keyakinan,
          ),
    ]);
    final cek = s.daftarSelCek();
    expect(cek, hasLength(60));
    expect(cek.where((c) => c.ragu), hasLength(4));
  });

  test('pita rentang ALAT tidak menandai baris Suhu Ruang', () {
    // Templat hidup memberi tiap sel pita rentang kerja alat (mis. bath
    // 30-100 C). Suhu ruang 24 C di luar pita itu wajar, bukan keraguan.
    final b = BacaanLembarAwan.fromJson(_fixtureProduksi());
    final luas = perluasGridDariFoto(templatOven, b)!;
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
    final kuning = _kuning(h);
    // ignore: avoid_print
    print('pita alat: server ragu=${_raguServer(b)} kuning=${kuning.length}');
    expect(_raguServer(b), 0);
    expect(kuning, isEmpty, reason: '$kuning');
  });

  test('sel dicoret / bukan angka dari server tetap kuning', () {
    final j = _fixtureProduksi();
    final sel = _selData(_data(j)['tabel']);
    sel[2]['dicoret'] = true;
    sel[5]['teks'] = 'x?';
    final b = BacaanLembarAwan.fromJson(j);
    final luas = perluasGridDariFoto(templatOven, b)!;
    final h = bacaanAwanKeHasilAsli(b, luas.template)!;
    expect(_kuning(h).length, greaterThanOrEqualTo(2));
  });

  for (final nama in templatAsliUji) {
    test('semua alat $nama: kuning == ragu server + gagal pasti '
        '(di luar batas/format), tanpa kuning tambahan', () {
      final f = fotoSempurna(muatTemplat(nama));
      final h0 = bacaanAwanKeHasilAsli(f.awan(), f.template)!;

      // Gagal pasti tanpa ragu server: angka di luar batas/rasio sel atau
      // bentuk desimal tak sesuai (foto sintetis memakai angka sembarang).
      final pasti = {
        for (final s in h0.sel)
          if (s.bacaan.teks != null)
            if (s.sel.aturan case final a?
                when a.lolos(
                          double.parse(s.bacaan.teks!.replaceAll(',', '.')),
                        ) ==
                        false ||
                    !(AturanFormatSel.dariLuas(a)?.lolos(s.bacaan.teks!) ??
                        true))
              s.sel.kunci,
      };
      expect(_kuning(h0), pasti, reason: nama);

      // Tiap sel ragu dari server menambah PALING BANYAK satu sel kuning.
      final dasar = {
        'nama_alat': 'Alat Uji',
        'judul': 'Calibration Worksheet',
        'identitas': <Object?>[],
        'tabel': [for (final t in f.tabel) t.json()],
      };
      final jumlah = _selData(dasar['tabel']).length;
      var bertambah = 0;
      for (var n = 0; n < 3; n++) {
        final j =
            jsonDecode(jsonEncode({'data': dasar})) as Map<String, dynamic>;
        _selData(_data(j)['tabel'])[(n * 13 + 5) % jumlah]['ragu'] = true;
        final h = bacaanAwanKeHasilAsli(
          BacaanLembarAwan.fromJson(j),
          f.template,
        )!;
        final tambah = _kuning(h).difference(_kuning(h0));
        expect(tambah.length, lessThanOrEqualTo(1), reason: '$nama: $tambah');
        expect(_kuning(h).containsAll(_kuning(h0)), isTrue);
        bertambah += tambah.length;
      }
      if (pasti.length < jumlah ~/ 2) {
        expect(bertambah, greaterThan(0), reason: nama);
      }
    });
  }
}
