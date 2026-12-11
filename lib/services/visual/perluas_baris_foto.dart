import '../../models/bacaan_lembar_awan.dart';
import '../../models/worksheet_template.dart';

/// Batas termokopel per set point (sama dengan batas backend: 40 per set point).
const batasTermokopelFoto = 40;

/// Hasil [perluasGridDariFoto]: templat dengan baris termokopel tambahan dan
/// jumlah termokopel di kertas.
typedef PerluasanGrid = ({WorksheetTemplate template, int jumlahTermokopel});

final _labelNomor = RegExp(r'^\D*?\s*(\d{1,2})$');

/// Jumlah termokopel yang BERISI tulisan di foto: nomor terbesar di kolom
/// "No. TC" pada baris yang punya sedikitnya satu sel terbaca. Baris tercetak
/// yang dibiarkan kosong (kertas mencetak 15, teknisi memakai 10) tidak ikut
/// dihitung, jadi lembar tidak diberi baris kosong yang tidak ada di kertas.
int jumlahTermokopelBerisi(BacaanLembarAwan b) {
  var maks = 0;
  for (final t in b.tabel) {
    if (!_tabelTermokopel(t)) continue;
    for (final baris in t.baris) {
      if (baris.length < 2) continue;
      final m = _labelNomor.firstMatch((baris.first.teks ?? '').trim());
      if (m == null) continue;
      final nomor = int.parse(m.group(1)!);
      // Baris yang semua selnya ragu / kosong tidak menambah sensor.
      final berisi = baris
          .skip(1)
          .any((s) => s.teks != null && !s.dicoret && !s.ragu);
      if (berisi && nomor > maks) maks = nomor;
    }
  }

  return maks;
}

final _judulTc = RegExp(
  r'\b(tc|termokopel|thermocouple|no\.?\s*tc)\b',
  caseSensitive: false,
);

/// Tabel foto yang memuat deretan termokopel: judul kolom pertama menyebut TC /
/// termokopel, atau ada baris berlabel "Indikator". Tabel lain (dimensi, dst.)
/// yang kolom pertamanya kebetulan berakhir angka tidak dihitung.
bool _tabelTermokopel(TabelAwan t) {
  if (t.kolom.isNotEmpty && _judulTc.hasMatch(t.kolom.first)) return true;

  return t.baris.any(
    (b) =>
        b.isNotEmpty &&
        (b.first.teks ?? '').trim().toLowerCase() == 'indikator',
  );
}

/// Kertas grid (Enclosure: oven/bath/furnace) memuat LEBIH banyak termokopel
/// daripada baris templat: perluas templat (baris `Termokopel n` baru, baris
/// Indikator dan Suhu Ruang bergeser ke bawahnya) supaya pemetaan foto-ke-sel
/// yang sudah ada mendaratkan semuanya. `null` = tidak perlu (termokopel di
/// foto <= templat, atau templat bukan grid).
///
/// Sel baru tidak punya kotak (`kotak: null`): mereka tidak dibaca ulang dari
/// potongan foto, nilainya hanya dari bacaan awan, dan tetap mengikuti aturan
/// keyakinan biasa (ragu ditandai).
PerluasanGrid? perluasGridDariFoto(
  WorksheetTemplate template,
  BacaanLembarAwan b, {
  String idTabelGrid = 'grid',
  int batas = batasTermokopelFoto,
}) {
  final i = template.tabel.indexWhere((t) => t.tabelId == idTabelGrid);
  if (i < 0) return null;
  final tabel = template.tabel[i];

  final tc = [
    for (final r in tabel.baris)
      if (RegExp(r'^\D*\s\d+$').hasMatch(r.label.trim())) r,
  ];
  if (tc.isEmpty) return null;
  final n = tc.length;
  final perlu = jumlahTermokopelBerisi(b).clamp(0, batas);
  if (perlu <= n) return null;

  final geser = perlu - n;
  final terakhir = tc.last;
  final awalan = terakhir.label.trim().replaceFirst(RegExp(r'\d+$'), '');

  BarisTemplate salin(BarisTemplate r, int barisKe, String label) =>
      BarisTemplate(
        barisKe: barisKe,
        titikUkur: r.titikUkur,
        label: label,
        tipe: r.tipe,
        standardId: r.standardId,
        satuan: r.satuan,
        resolusi: r.resolusi,
        desimal: r.desimal,
      );

  final barisBaru = <BarisTemplate>[
    for (final r in tabel.baris)
      if (r.barisKe <= terakhir.barisKe) r,
    for (var k = n + 1; k <= perlu; k++)
      salin(terakhir, terakhir.barisKe + (k - n), '$awalan$k'),
    for (final r in tabel.baris)
      if (r.barisKe > terakhir.barisKe) salin(r, r.barisKe + geser, r.label),
  ];

  String kunci(String tabelId, int baris, int ulang, String field) =>
      '$tabelId|$baris|$ulang|$field';

  final selBaru = <SelTemplateAsli>[];
  for (final s in template.selAsli) {
    if (s.tabelId != idTabelGrid || s.barisKe <= terakhir.barisKe) {
      selBaru.add(s);
      continue;
    }
    final baris = s.barisKe + geser;
    selBaru.add(
      _salinSel(s, kunci(s.tabelId, baris, s.repeatNo, s.fieldId), baris),
    );
  }
  for (final s in template.selAsli) {
    if (s.tabelId != idTabelGrid || s.barisKe != terakhir.barisKe) continue;
    for (var k = n + 1; k <= perlu; k++) {
      final baris = terakhir.barisKe + (k - n);
      selBaru.add(
        _salinSel(
          s,
          kunci(s.tabelId, baris, s.repeatNo, s.fieldId),
          baris,
          tanpaKotak: true,
        ),
      );
    }
  }

  final tabelBaru = [
    for (var j = 0; j < template.tabel.length; j++)
      if (j == i)
        TabelTemplate(
          tabelId: tabel.tabelId,
          tahap: tabel.tahap,
          judul: tabel.judul,
          baris: barisBaru,
          kolom: tabel.kolom,
          pengulangan: tabel.pengulangan,
        )
      else
        template.tabel[j],
  ];

  return (
    template: template.dengan(tabel: tabelBaru, selAsli: selBaru),
    jumlahTermokopel: perlu,
  );
}

SelTemplateAsli _salinSel(
  SelTemplateAsli s,
  String kunci,
  int barisKe, {
  bool tanpaKotak = false,
}) => SelTemplateAsli(
  kunci: kunci,
  tabelId: s.tabelId,
  barisKe: barisKe,
  repeatNo: s.repeatNo,
  fieldId: s.fieldId,
  tahap: s.tahap,
  aturan: s.aturan,
  titikUkur: s.titikUkur,
  standardId: s.standardId,
  kotak: tanpaKotak ? null : s.kotak,
);
