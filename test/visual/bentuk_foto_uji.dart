import 'dart:convert';
import 'dart:io';

import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';
import 'package:sidik_calibration/services/visual/tetapkan_isi_sel.dart';

/// Alat uji: membangun jawaban pembaca awan SINTETIS dari templat asli
/// (`test/assets/template-asli-*.json`) memakai susunan kertas dari kotak sel,
/// lalu mengubah bentuknya (baris lebih/kurang, kolom kosong tambahan, judul
/// gabungan, baris tertukar). Bukan bukti baca foto nyata; hanya bukti bahwa
/// pemetaan bentuk tidak diam-diam mengosongkan seluruh formulir.

/// Nama berkas templat asli yang didukung aplikasi (satu per jenis formulir).
const templatAsliUji = [
  'conductivity_meter-0510',
  'micrometer-0522A',
  'oven-0504',
  'ph_meter-0509',
  'pressure_gauge-0507',
  'piston_pipette-0528',
  'piston_pipette-0529',
  'timer_stopwatch-0512',
  'tids-0506',
];

WorksheetTemplate muatTemplat(String nama) => WorksheetTemplate.fromJson(
  jsonDecode(File('test/assets/template-asli-$nama.json').readAsStringSync())
      as Map<String, dynamic>,
);

Map<String, Object?> selJson(
  String? teks, {
  bool kosong = false,
  bool ragu = false,
}) => {'teks': teks, 'kosong': kosong, 'dicoret': false, 'ragu': ragu};

BacaanLembarAwan jawabanAwan(Map<String, Object?> data) =>
    BacaanLembarAwan.fromJson(
      jsonDecode(jsonEncode({'data': data})) as Map<String, dynamic>,
    );

/// Satu tabel foto yang bisa diubah bentuknya.
class TabelFoto {
  TabelFoto(this.judul, this.kolom, this.baris);

  String judul;
  List<String> kolom;
  List<List<Map<String, Object?>>> baris;

  Map<String, Object?> json() => {
    'judul': judul,
    'kolom': kolom,
    'baris': baris,
  };

  TabelFoto salin() => TabelFoto(
    judul,
    [...kolom],
    [
      for (final b in baris)
        [
          for (final s in b) {...s},
        ],
    ],
  );
}

/// Foto sempurna (susunan kertas) + nilai yang diharapkan per kunci sel.
class FotoUji {
  FotoUji(this.template, this.tabel, this.harap);

  final WorksheetTemplate template;
  final List<TabelFoto> tabel;
  final Map<String, String> harap;

  FotoUji ubah(void Function(TabelFoto) f) {
    final t = [for (final x in tabel) x.salin()];
    t.forEach(f);

    return FotoUji(template, t, harap);
  }

  BacaanLembarAwan awan() => jawabanAwan({
    'nama_alat': 'Alat Uji',
    'judul': 'Calibration Worksheet',
    'identitas': <Object?>[],
    'tabel': [for (final t in tabel) t.json()],
  });
}

double _tengah(SelTemplateAsli s) => s.kotak!.y + s.kotak!.h / 2;

/// Baris kertas: sel sebaris (tinggi tengah berdekatan), kiri ke kanan.
List<List<SelTemplateAsli>> barisKertasUji(List<SelTemplateAsli> sel) {
  final urut = [...sel]..sort((a, b) => _tengah(a).compareTo(_tengah(b)));
  final baris = <List<SelTemplateAsli>>[];
  for (final s in urut) {
    if (baris.isNotEmpty) {
      final a = baris.last.first.kotak!;
      final tinggi = s.kotak!.h < a.h ? s.kotak!.h : a.h;
      if ((_tengah(s) - (a.y + a.h / 2)).abs() < tinggi / 2) {
        baris.last.add(s);
        continue;
      }
    }
    baris.add([s]);
  }
  for (final b in baris) {
    b.sort((a, c) => a.kotak!.x.compareTo(c.kotak!.x));
  }

  return baris;
}

/// Foto sempurna dari [t]: satu tabel foto per tabel templat, kolom pertama =
/// label tercetak ("No."), sisanya sel data persis di susunan kertas.
FotoUji fotoSempurna(WorksheetTemplate t) {
  final harap = <String, String>{};
  final tabel = <TabelFoto>[];
  var n = 0;
  for (final tb in t.tabel) {
    final sel = [
      for (final s in t.selAsli)
        if (s.tabelId == tb.tabelId) s,
    ];
    if (sel.isEmpty) continue;
    final label = {for (final b in tb.baris) b.barisKe: b.label};
    final kertas = barisKertasUji(sel);
    final baris = <List<Map<String, Object?>>>[];
    // Baris kertas yang sama-sama `barisKe` (piston: M0..M10 untuk satu titik;
    // stopwatch: Repeatability 1..3 per blok): yang tercetak = pengulangannya.
    final perBaris = <int, int>{};
    for (final b in kertas) {
      if (b.map((s) => s.barisKe).toSet().length == 1) {
        perBaris[b.first.barisKe] = (perBaris[b.first.barisKe] ?? 0) + 1;
      }
    }
    final labelUlang = perBaris.values.any((n) => n > 1);
    for (final b in kertas) {
      final satuBaris = b.map((s) => s.barisKe).toSet().length == 1;
      String lab;
      if (satuBaris && labelUlang) {
        lab = tb.labelPengulangan[b.first.repeatNo] ?? '${b.first.repeatNo}';
      } else if (satuBaris) {
        final l = label[b.first.barisKe] ?? '${b.first.barisKe}';
        final m = RegExp(r'^\D*\s(\d+)$').firstMatch(l);
        lab = m != null ? m.group(1)! : l;
      } else {
        lab = '${b.first.repeatNo}';
      }
      baris.add([
        selJson(lab),
        for (final s in b)
          () {
            n++;
            final v = '${100 + n}.${n % 7}';
            harap[s.kunci] = v;

            return selJson(v);
          }(),
      ]);
    }
    final kol = {for (final k in tb.kolom) k.fieldId: k.label};
    tabel.add(
      TabelFoto(tb.judul, [
        'No.',
        for (final s in kertas.first)
          '${kol[s.fieldId] ?? s.fieldId} ${s.repeatNo}',
      ], baris),
    );
  }

  return FotoUji(t, tabel, harap);
}

/// Ringkasan satu pemetaan.
class HasilUji {
  HasilUji(this.total, this.terisi, this.salah, this.ragu, this.hasil);

  final int total;
  final int terisi;

  /// Sel terisi dengan nilai BUKAN yang diharapkan di kunci itu (mendarat di
  /// tempat salah).
  final int salah;

  /// Sel terisi yang ditandai ragu (keyakinan <= [keyakinanRagu]).
  final int ragu;
  final HasilBacaAsli? hasil;

  @override
  String toString() => '$terisi/$total salah=$salah ragu=$ragu';
}

HasilUji ukurFoto(FotoUji f) {
  final h = bacaanAwanKeHasilAsli(f.awan(), f.template);
  var terisi = 0;
  var salah = 0;
  var ragu = 0;
  if (h != null) {
    for (final s in h.sel) {
      final teks = s.bacaan.teks;
      if (teks == null) continue;
      terisi++;
      if (f.harap[s.sel.kunci] != teks) salah++;
      if ((s.bacaan.keyakinan ?? 1) <= keyakinanRagu) ragu++;
    }
  }

  return HasilUji(f.template.selAsli.length, terisi, salah, ragu, h);
}

// --- Variasi bentuk ----------------------------------------------------------

/// Tambah [n] baris di ujung bawah (label lanjutan + nilai).
void barisLebih(TabelFoto t, [int n = 3]) {
  final lebar = t.baris.first.length;
  final awal = t.baris.length;
  for (var i = 0; i < n; i++) {
    t.baris.add([
      selJson('${awal + i + 1}'),
      for (var j = 1; j < lebar; j++) selJson('9${i}9.$j'),
    ]);
  }
}

/// Buang [n] baris dari ujung bawah.
void barisKurang(TabelFoto t, [int n = 2]) {
  final buang = n < t.baris.length - 1 ? n : 1;
  t.baris.removeRange(t.baris.length - buang, t.baris.length);
}

/// Baris judul gabungan di atas: teks di sel pertama, sisanya kosong.
void judulGabungan(TabelFoto t) {
  final lebar = t.baris.first.length;
  t.baris.insert(0, [
    selJson('Data Kalibrasi'),
    for (var j = 1; j < lebar; j++) selJson(null, kosong: true),
  ]);
}

/// Judul kolom gabungan: daftar judul lebih pendek dari jumlah kolom.
void kolomGabungan(TabelFoto t) {
  t.kolom = [t.kolom.first, 'Pembacaan'];
}

/// Tanpa judul kolom sama sekali.
void tanpaJudulKolom(TabelFoto t) {
  t.kolom = [for (final _ in t.kolom) ''];
}

/// Kolom kosong tambahan di ujung kanan.
void kolomKosongKanan(TabelFoto t) {
  t.kolom = [...t.kolom, ''];
  for (final b in t.baris) {
    b.add(selJson(null, kosong: true));
  }
}

/// Kolom kosong tambahan tepat setelah kolom label.
void kolomKosongKiri(TabelFoto t) {
  t.kolom = [t.kolom.first, '', ...t.kolom.skip(1)];
  for (final b in t.baris) {
    b.insert(1, selJson(null, kosong: true));
  }
}

/// Urutan baris dibalik.
void barisTertukar(TabelFoto t) {
  t.baris = t.baris.reversed.toList();
}

/// Tabel foto dari JSON respons server (tabel `indeks`).
TabelFoto tabelDariJson(Map<String, dynamic> j) => TabelFoto(
  j['judul'] as String? ?? '',
  [for (final k in j['kolom'] as List<dynamic>) '$k'],
  [
    for (final b in j['baris'] as List<dynamic>)
      [
        for (final s in b as List<dynamic>) {...(s as Map<String, dynamic>)},
      ],
  ],
);
