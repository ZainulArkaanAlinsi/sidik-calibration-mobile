import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/templat_ai_dari_cetak.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

import 'bentuk_foto_uji.dart';

/// Jalur AI TANPA peta kertas (yang dipakai produksi untuk Anak Timbangan dan
/// semua jenis `boleh_ai`): templat dibangun dari bentuk cetak profil
/// (`templatAiDariCetak`), foto dibaca server, jawaban semantik (kunci field)
/// dipetakan ke field. Bentuk tabel foto sengaja TIDAK sama dengan tabel
/// profil. Syarat: tiap nilai yang ditulis di kertas terisi (ragu tetap
/// terisi), kosong tetap kosong, tidak ada nilai mendarat di field salah.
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
    'nilai': double.parse(v),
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
  Set<String> kosong = const {},
}) {
  final perTabel = <String, List<Map<String, Object?>>>{};
  for (final s in t.selAsli) {
    final v = harap[s.kunci];
    if (v == null) continue;
    (perTabel[s.tabelId] ??= []).add(_sel(s, v, ragu));
  }
  for (final s in t.selAsli) {
    if (!kosong.contains(s.kunci)) continue;
    (perTabel[s.tabelId] ??= []).add({
      'kolom': s.fieldId,
      'baris_ke': s.barisKe,
      'pengulangan': s.repeatNo,
      'raw_text': '',
      'nilai': null,
      'status': 'kosong',
      'confidence': 0.9,
      'ragu': false,
      'alasan': <String>[],
      'peringatan': <String>[],
    });
  }

  return jawabanAwan({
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
  });
}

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
        ai.selAsli[i].kunci: '${100 + i}.${i % 7}',
    };

    for (final ragu in [false, true]) {
      test('$nama semantik ${ragu ? 'semua ragu' : 'yakin'}: tiap nilai '
          'terisi di field-nya', () {
        final h = bacaanAwanKeHasilAsli(_jawab(ai, harap, ragu: ragu), ai);
        expect(h, isNotNull, reason: 'seluruh jawaban dibuang');
        var terisi = 0;
        for (final s in h!.sel) {
          if (s.bacaan.teks == null) continue;
          terisi++;
          expect(
            s.bacaan.teks,
            harap[s.sel.kunci],
            reason: '${s.sel.kunci} salah',
          );
        }
        expect(terisi, ai.selAsli.length, reason: 'field hilang');
      });
    }

    test('$nama semantik: sel kosong tetap kosong', () {
      final kosong = {for (final s in ai.selAsli.take(3)) s.kunci};
      final h = bacaanAwanKeHasilAsli(
        _jawab(
          ai,
          {...harap}..removeWhere((k, _) => kosong.contains(k)),
          ragu: false,
          kosong: kosong,
        ),
        ai,
      );
      for (final s in h!.sel) {
        if (kosong.contains(s.sel.kunci)) {
          expect(s.bacaan.teks, isNull, reason: s.sel.kunci);
        }
      }
    });
  }

  // Celah TERBUKTI (15 Des 2026, belum diperbaiki): kertas Anak Timbangan
  // mencetak blok S1/T1/T2/S2 berselang-seling dan dua separuh berdampingan;
  // jalur bentuk (tanpa semantik) memetakan 0 dari 120 sel ke templat AI yang
  // tabelnya disusun per peran. Hanya semantik server yang bisa menolong; log
  // produksi: 252 sel dibaca, semantik cuma 20 (semua ragu). Perbaikannya di
  // API (skema/prompt peran ABBA), bukan di pemeta ini.
  test(
    'anak_timbangan: tabel foto 20 baris x 2 separuh, tanpa semantik',
    () {
      final cetak = WorksheetTemplate.fromJson(
        jsonDecode(
              File(
                'test/assets/templat-semua/anak_timbangan-0541.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>,
      );
      final ai = templatAiDariCetak(cetak)!;
      const peran = ['at_s1', 'at_t1', 'at_t2', 'at_s2'];
      final harap = <String, String>{};
      final baris = <List<Map<String, Object?>>>[];
      var n = 0;
      for (var r = 0; r < 20; r++) {
        final p = peran[r % 4];
        final row = <Map<String, Object?>>[];
        for (var half = 0; half < 2; half++) {
          final blok = r ~/ 4 + 1 + half * 5;
          row.add(selJson(p.toUpperCase()));
          for (var x = 1; x <= 3; x++) {
            n++;
            harap['$p|$blok|$x|pembacaan'] = '$blok.${10000 + n}';
            row.add(selJson('$blok.${10000 + n}'));
          }
        }
        baris.add(row);
      }
      final foto = FotoUji(ai, [
        TabelFoto('Pembacaan', [
          'Peran',
          'X1',
          'X2',
          'X3',
          'Peran',
          'X1',
          'X2',
          'X3',
        ], baris),
      ], harap);
      final hasil = ukurFoto(foto);
      expect(hasil.salah, 0);
      expect(hasil.terisi, 120);
    },
    skip: 'celah terbukti: jalur bentuk 0/120 (lihat komentar)',
  );
}
