import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

import 'bentuk_foto_uji.dart';

/// CAKUPAN SEMUA LEMBAR: tiap templat formulir asli yang diketahui sistem
/// (`test/assets/templat-semua/`, dihasilkan dari registri profil server; hanya
/// tata letak dan label cetak, tanpa data pelanggan) dijalankan lewat jalur
/// pemetaan yang sama dengan layar pindai. Jawaban server SINTETIS (angka
/// karangan) dengan SEMUA sel terbaca. Aturannya satu untuk semua lembar:
/// kotak yang ada tulisannya di foto terisi; kotak kosong dilewati; yang
/// diragukan server tetap terisi (ditandai), tidak pernah dibuang.
///
/// Empat bentuk jawaban server per templat:
///  - hanya `tabel` (lapisan semantik gagal / tidak ada);
///  - `tabel` + `semantik` lengkap;
///  - hanya `semantik` (tabel mentah kosong);
///  - `tabel` + `semantik`, SEMUA sel ditandai ragu oleh server.
/// Terukur pada foto sintetis; "belum terukur pada foto asli".

List<File> _berkasTemplat() =>
    Directory('test/assets/templat-semua')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

WorksheetTemplate _muat(File f) => WorksheetTemplate.fromJson(
  jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
);

/// Jawaban semantik sintetis menurut skema kontrak: tabel = `tahap`, kolom =
/// `field_id`, titik ukur bila tercetak sebagai angka, selain itu urutan baris.
List<Map<String, Object?>> _semantik(FotoUji f, {bool ragu = false}) {
  final t = f.template;
  final perTabel = <String, List<Map<String, Object?>>>{};
  for (final tb in t.tabel) {
    perTabel.putIfAbsent(tb.tabelId, () => []);
  }
  for (final s in t.selAsli) {
    final v = f.harap[s.kunci];
    if (v == null) continue;
    final titik = s.titikUkur;
    perTabel[s.tabelId]?.add({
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
      'confidence': 0.99,
      'ragu': ragu,
      'alasan': ragu ? ['uji'] : <String>[],
      'peringatan': <String>[],
    });
  }

  return [
    for (final tb in t.tabel)
      if (perTabel[tb.tabelId]!.isNotEmpty)
        {
          'key': tb.tahap ?? tb.tabelId,
          'judul': tb.judul,
          'kolom_terpetakan': <String>[],
          'peringatan': <String>[],
          'sel': perTabel[tb.tabelId],
        },
  ];
}

BacaanLembarAwan _jawaban(
  FotoUji f, {
  required bool tabel,
  required bool semantik,
  bool ragu = false,
}) => jawabanAwan({
  'nama_alat': 'Alat Uji',
  'judul': 'Calibration Worksheet',
  'identitas': <Object?>[],
  if (tabel)
    'tabel': [
      for (final t
          in ragu
              ? f.ubah((x) {
                  for (final b in x.baris) {
                    for (final c in b.skip(1)) {
                      c['ragu'] = true;
                    }
                  }
                }).tabel
              : f.tabel)
        t.json(),
    ]
  else
    'tabel': <Object?>[],
  if (semantik)
    'semantik': {
      'versi': 1,
      'profil': f.template.templateId,
      'bidang': <String, Object?>{},
      'tabel': _semantik(f, ragu: ragu),
      'tak_terpetakan': <Object?>[],
      'peringatan': <String>[],
    },
});

/// Tabel foto yang kolom pertamanya TIDAK berjudul "No." (kertas asli sering
/// mencetak titik ukur / "Solution Standard Repeat" di sana).
FotoUji _judulBukanNo(FotoUji f) => f.ubah((t) {
  t.kolom = ['( 50.0 ) (°C)', ...t.kolom.skip(1)];
});

class _Hitung {
  _Hitung(this.nama, this.total, this.terisi, this.kuning, this.salah);

  final String nama;
  final int total;
  final int terisi;
  final int kuning;
  final int salah;
}

_Hitung _ukur(String nama, FotoUji f, BacaanLembarAwan b) {
  final h = bacaanAwanKeHasilAsli(b, f.template);
  if (h == null) return _Hitung(nama, f.template.selAsli.length, 0, 0, 0);
  var terisi = 0;
  var kuning = 0;
  var salah = 0;
  for (final s in h.sel) {
    final teks = s.bacaan.teks;
    if (teks == null) continue;
    terisi++;
    if (!selYakin(s.bacaan.keyakinan)) kuning++;
    if (f.harap[s.sel.kunci] != teks) salah++;
  }

  return _Hitung(nama, f.template.selAsli.length, terisi, kuning, salah);
}

void main() {
  final berkas = _berkasTemplat();

  test('ada templat untuk semua lembar yang diketahui', () {
    expect(berkas.length, greaterThanOrEqualTo(49));
  });

  for (final f in berkas) {
    final nama = f.uri.pathSegments.last.replaceAll('.json', '');

    group('templat $nama', () {
      final t = _muat(f);
      if (t.selAsli.isEmpty || t.selAsli.any((s) => s.kotak == null)) {
        test('tanpa geometri lengkap: dilewati', () {}, skip: 'kotak null');

        return;
      }
      final foto = fotoSempurna(t);
      // Kuning karena nilai di luar batas sel (angka sintetis tidak dijaga
      // masuk pita tiap alat): sama di semua bentuk jawaban. Tambahan kuning
      // di bentuk lain = keraguan palsu dari pemetaan.
      final acuan = _ukur(
        nama,
        foto,
        _jawaban(foto, tabel: true, semantik: false),
      ).kuning;

      void harapPenuh(
        String bentuk,
        FotoUji uji,
        BacaanLembarAwan b, {
        bool semuaRagu = false,
        String? kecuali,
      }) {
        test(bentuk, () {
          final r = _ukur(nama, uji, b);
          expect(r.salah, 0, reason: '$bentuk: nilai mendarat di kotak salah');
          expect(
            r.terisi,
            r.total,
            reason: '$bentuk: ${r.terisi}/${r.total} kotak terisi',
          );
          expect(
            r.kuning,
            semuaRagu ? r.total : acuan,
            reason:
                '$bentuk: kuning ${r.kuning}, seharusnya '
                '${semuaRagu ? r.total : acuan}',
          );
        }, skip: kecuali);
      }

      harapPenuh(
        'tanpa semantik',
        foto,
        _jawaban(foto, tabel: true, semantik: false),
      );
      harapPenuh(
        'tanpa semantik, judul kolom pertama bukan "No."',
        _judulBukanNo(foto),
        _jawaban(_judulBukanNo(foto), tabel: true, semantik: false),
      );
      harapPenuh(
        'dengan semantik',
        foto,
        _jawaban(foto, tabel: true, semantik: true),
      );
      harapPenuh(
        'semantik saja',
        foto,
        _jawaban(foto, tabel: false, semantik: true),
        // Dua tabel berjudul sama dan bertahap sama: semantik saja tidak
        // punya pembeda; bentuk tabel foto yang membedakannya (varian lain).
        kecuali: nama == 'sieve-0536'
            ? 'dua tabel berjudul & bertahap sama'
            : null,
      );
      harapPenuh(
        'semantik semua ragu: tetap terisi',
        foto,
        _jawaban(foto, tabel: true, semantik: true, ragu: true),
        semuaRagu: true,
      );
    });
  }
}
