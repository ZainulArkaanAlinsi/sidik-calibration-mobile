import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import '../support/nominal_uji.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/calibration_detail.dart';
import 'package:sidik_calibration/models/equipment_lookup.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/lembar_kerja_submission.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/services/aturan_formulir_asli.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_analitik.dart';
import 'package:sidik_calibration/services/ocr_angka/aturan_format_sel.dart';
import 'package:sidik_calibration/services/templat_ai_dari_cetak.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

/// Keputusan pemilik 15 Des 2026 (revisi 2): angka berapa pun, diketik atau
/// difoto, TIDAK ditandai karena bentuknya, dan teks aslinya (nol belakang
/// koma, `25,50`) dipertahankan di field, payload, dan tampil ulang. Hanya
/// keraguan sungguhan pembaca yang ditandai.
const _nilai = ['25,50', '0,100', '7', '-0,0300', '1200', '0,50', '49.99992'];

List<File> _berkas() =>
    Directory('test/assets/templat-semua')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

Map<String, Object?> _sel(SelTemplateAsli s, String v, bool ragu) {
  final titik = s.titikUkur;
  return {
    'kolom': s.fieldId,
    if (titik != null && titik != 0) ...{
      'titik_ukur': titik,
      'titik_teks': '$titik',
    } else
      'baris_ke': s.barisKe,
    'pengulangan': s.repeatNo,
    'raw_text': v,
    'nilai': double.parse(v.replaceAll(',', '.')),
    'status': 'terbaca',
    'confidence': ragu ? 0.4 : 0.99,
    'ragu': ragu,
    'alasan': ragu ? ['uji'] : <String>[],
    'peringatan': <String>[],
  };
}

BacaanLembarAwan _jawab(
  WorksheetTemplate t,
  Map<String, String> harap, {
  required bool ragu,
}) {
  final perTabel = <String, List<Map<String, Object?>>>{};
  for (final s in t.selAsli) {
    final v = harap[s.kunci];
    if (v == null) continue;
    (perTabel[s.tabelId] ??= []).add(_sel(s, v, ragu));
  }

  return BacaanLembarAwan.fromJson(
    jsonDecode(
          jsonEncode({
            'data': {
              'nama_alat': 'Alat Uji',
              'tabel': <Object?>[],
              'semantik': {
                'versi': 1,
                'profil': t.templateId,
                'bidang': <String, Object?>{},
                'tabel': [
                  for (final tb in t.tabel)
                    if (perTabel[tb.tabelId] != null)
                      {
                        'key': tb.tabelId,
                        'judul': tb.judul,
                        'kolom_terpetakan': <String>[],
                        'peringatan': <String>[],
                        'sel': perTabel[tb.tabelId],
                      },
                ],
                'tak_terpetakan': <Object?>[],
                'peringatan': <String>[],
              },
            },
          }),
        )
        as Map<String, dynamic>,
  );
}

LembarKerjaState _tekanan() {
  final isian =
      LembarKerjaState(
          bentuk: LembarKerja.fromJson(contohBentukLembarKerjaConductivity()),
          clientRequestId: 'uji-angka-apa-adanya',
        )
        ..alat = const EquipmentLookup(
          id: 1,
          namaAlat: 'Conductivity',
          serialNumber: 'UJI-1',
          kategori: 'analitik',
          status: 'aktif',
          satuan: 'bar',
        );
  ketikNominalDariPetunjuk(isian);

  return isian;
}

const _idTabel = 'sesudah_adjustment';

void main() {
  for (final f in _berkas()) {
    final nama = f.uri.pathSegments.last.replaceAll('.json', '');
    final cetak = WorksheetTemplate.fromJson(
      jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
    );
    final ai = templatAiDariCetak(cetak);
    if (ai == null) continue;
    final harap = {
      for (var i = 0; i < ai.selAsli.length; i++)
        ai.selAsli[i].kunci: _nilai[i % _nilai.length],
    };

    test('$nama pindai: teks persis, tanpa tanda (angka jelas)', () {
      final h = bacaanAwanKeHasilAsli(_jawab(ai, harap, ragu: false), ai);
      expect(h, isNotNull);
      var terisi = 0;
      for (final s in h!.sel) {
        if (s.bacaan.teks == null) continue;
        terisi++;
        expect(s.bacaan.teks, harap[s.sel.kunci], reason: s.sel.kunci);
        expect(
          selYakin(s.bacaan.keyakinan),
          isTrue,
          reason: '${s.sel.kunci} ${harap[s.sel.kunci]} ditandai ragu',
        );
      }
      expect(terisi, ai.selAsli.length);
    });

    test('$nama pindai: ragu sungguhan tetap ditandai', () {
      final h = bacaanAwanKeHasilAsli(_jawab(ai, harap, ragu: true), ai);
      expect(h, isNotNull);
      for (final s in h!.sel) {
        if (s.bacaan.teks == null) continue;
        expect(selYakin(s.bacaan.keyakinan), isFalse, reason: s.sel.kunci);
      }
    });
  }

  test(
    'format sel: bentuk angka apa pun lolos (minus, nol belakang, digit)',
    () {
      for (final d in [0, 1, 2, 4]) {
        for (final neg in [false, true]) {
          final f = AturanFormatSel(desimal: d, bolehNegatif: neg, luas: true);
          for (final t in _nilai) {
            expect(f.lolos(t), isTrue, reason: 'desimal=$d minus=$neg "$t"');
          }
        }
      }
      // Sisa tinta tetap bukan angka.
      final f = AturanFormatSel(desimal: 2, bolehNegatif: false);
      for (final t in ['-', '.', '4.', '.5', '4.0.1', '1e1', 'abc']) {
        expect(f.lolos(t), isFalse, reason: t);
      }
    },
  );

  test(
    'aturan formulir asli: tanpa tanda karena jarak nominal/selisih UUT',
    () {
      final putusan = AturanFormulirAsli.periksa([
        for (final (i, t) in ['at_s1', 'at_t1', 'at_t2', 'at_s2'].indexed)
          (
            kunci: '$t|1|1|pembacaan',
            tabelId: t,
            barisKe: 1,
            repeatNo: 1,
            teks: i == 0 ? '19,50000' : (i == 1 ? '0,0300' : '25,50'),
            gagalDibaca: false,
            resolusi: 0.00001,
            desimal: 5,
            teksNominal: '20',
          ),
      ]);
      expect(putusan, isEmpty);
    },
  );

  test('tulisan bukan angka tetap MERAH (ragu sungguhan)', () {
    final putusan = AturanFormulirAsli.periksa([
      (
        kunci: 'at_s1|1|1|pembacaan',
        tabelId: 'at_s1',
        barisKe: 1,
        repeatNo: 1,
        teks: '2x5',
        gagalDibaca: false,
        resolusi: 0.00001,
        desimal: 5,
        teksNominal: null,
      ),
    ]);
    expect(putusan['at_s1|1|1|pembacaan']?.vonis, VonisAturan.merah);
  });

  // BUTUH buka-kunci berkas beku (test/beku): `lembar_kerja_state.dart`,
  // `cek_bacaan_kamera.dart`, `grid_sensor_state.dart`, `tanda_cek_sel.dart`.
  // Perbaikannya sudah siap sebagai patch; tes ini hidup begitu pemilik
  // menyetujui buka-kunci.
  const String? butuhBukaKunci = null;
  group('state lembar (Conductivity, tabel datar)', skip: butuhBukaKunci, () {
    List<
      ({
        String tabelId,
        String? tahap,
        int barisKe,
        int repeatNo,
        String fieldId,
        String teks,
        double? keyakinan,
      })
    >
    foto(String tabelId, double keyakinan) => [
      for (var r = 0; r < _nilai.length && r < 3; r++)
        (
          tabelId: tabelId,
          tahap: 'sesudah_adjustment',
          barisKe: 1,
          repeatNo: r + 1,
          fieldId: 'pembacaan',
          teks: _nilai[r],
          keyakinan: keyakinan,
        ),
    ];

    test('pindai: kotak, daftar cek, dan payload memakai teks asli', () {
      final s = _tekanan();
      final terisi = s.terapkanHasilFotoAsli(foto(_idTabel, 0.99));
      expect(terisi, greaterThan(0));
      final cek = s.daftarSelCek();
      expect(cek, isNotEmpty);
      for (final c in cek) {
        expect(c.ragu, isFalse, reason: c.teks);
        expect(_nilai, contains(c.teks), reason: 'teks berubah: ${c.teks}');
      }
      final kirim = s
          .toSubmission(draft: true)
          .measurements
          .map((m) => m.toJson())
          .firstWhere((m) => m.containsKey('pembacaan_teks'));
      final teks = (kirim['pembacaan_teks'] as List).whereType<String>();
      expect(teks, containsAll(_nilai.take(3)));
    });

    test('pindai ragu sungguhan (skor 0,4) tetap ragu', () {
      final s = _tekanan();
      s.terapkanHasilFotoAsli(foto(_idTabel, 0.4));
      expect(s.daftarSelCek().where((c) => c.ragu), isNotEmpty);
    });

    test(
      'gerbang: sel jelas tidak menahan, ragu menahan, kirim konfirmasi jelas',
      () {
        final s = _tekanan();
        s.terapkanHasilFotoAsli(foto(_idTabel, 0.99));
        expect(s.jumlahPerluCek, 0);
        expect(s.selCekBerikutnya(), isNull);
        s.toSubmission(draft: false);
        final cek = s.ringkasanCekBacaan()!;
        expect(cek['perlu_cek'], isEmpty);
        expect(cek['sudah_dicek_massal'], isNotEmpty);

        final r = _tekanan();
        r.terapkanHasilFotoAsli(foto(_idTabel, 0.4));
        expect(r.jumlahPerluCek, greaterThan(0));
        r.toSubmission(draft: false);
        expect(r.jumlahPerluCek, greaterThan(0), reason: 'ragu tak disentuh');
      },
    );

    test('lembar dibuang: flag sudahDibuang menyala', () {
      final s = _tekanan();
      expect(s.sudahDibuang, isFalse);
      s.dispose();
      expect(s.sudahDibuang, isTrue);
    });

    test('ketik: teks asli ke payload, tanpa tanda kamera', () {
      final s = _tekanan();
      final t = s.titik.values.first;
      final kunci = s.kunciTabelPembacaan;
      for (var i = 0; i < 3; i++) {
        t.kotak(kunci, 'pembacaan', i).text = _nilai[i];
      }
      expect(s.daftarSelCek(), isEmpty);
      final kirim = s.toSubmission(draft: true).measurements.first.toJson();
      expect(kirim['pembacaan_teks'], [..._nilai.take(3), null, null]);
    });
  });

  test('tampil ulang dari server: teks asli menang bila nilainya sama', () {
    final m = RawMeasurement.fromJson({
      'id': 1,
      'titik_ke': 1,
      'titik_ukur': 1,
      'pembacaan_ke': 1,
      'pembacaan': 25.5,
      'pembacaan_teks': '25,50',
      'input_source': 'manual',
      'is_verified': true,
    });
    expect(m.pembacaanTeks, '25,50');
    final lama = RawMeasurement.fromJson({
      'id': 1,
      'titik_ke': 1,
      'titik_ukur': 1,
      'pembacaan_ke': 1,
      'pembacaan': 25.5,
      'input_source': 'manual',
    });
    expect(lama.pembacaanTeks, isNull);
  });

  test('payload: pembacaan_teks hanya dikirim bila ada teks', () {
    final t = TitikLembarKerja(titikUkur: 1, jumlahPengulangan: 2);
    expect(t.toJson().containsKey('pembacaan_teks'), isFalse);
    t.pembacaanTeks[0] = '25,50';
    expect(t.toJson()['pembacaan_teks'], ['25,50', null]);
  });
}
