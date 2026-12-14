import '../models/worksheet_template.dart';

/// Templat jalur AI (tanpa peta formulir kertas) dari templat BAWAAN profil.
///
/// Dipakai untuk jenis lembar yang tidak punya (atau belum boleh memakai) peta
/// formulir asli: pembaca AI membaca foto, lalu hasilnya dipetakan ke kunci sel
/// profil (`tabel|baris|repeat|field`), bukan ke koordinat kertas. Kunci sel
/// dibangun dari tabel profil dengan format yang SAMA dengan server
/// (`TemplateLembarKerja::kunci`). Kotaknya SINTETIS (kisi seragam), hanya
/// supaya pemetaan tabel mentah punya urutan baris/kolom; tidak pernah dipakai
/// untuk memotong foto, dan jalur ML Kit (butuh jangkar teks) tidak berlaku.
///
/// `null` bila profil tidak punya satu pun sel.
WorksheetTemplate? templatAiDariCetak(WorksheetTemplate cetak) {
  final sel = <SelTemplateAsli>[];
  final jumlahBaris = cetak.tabel.fold<int>(0, (a, t) => a + t.baris.length);
  if (jumlahBaris == 0) return null;

  var offset = 0;
  for (final t in cetak.tabel) {
    final kolom = [
      for (final k in t.kolom)
        if (k.fieldId.isNotEmpty) k.fieldId,
    ];
    final urutKolom = [
      for (final k in kolom)
        for (final r in t.pengulangan) (field: k, repeat: r),
    ];
    for (var i = 0; i < t.baris.length; i++) {
      final b = t.baris[i];
      for (var c = 0; c < urutKolom.length; c++) {
        final u = urutKolom[c];
        sel.add(
          SelTemplateAsli(
            kunci: '${t.tabelId}|${b.barisKe}|${u.repeat}|${u.field}',
            tabelId: t.tabelId,
            tahap: t.tahap,
            barisKe: b.barisKe,
            repeatNo: u.repeat,
            fieldId: u.field,
            titikUkur: b.titikUkur,
            standardId: b.standardId,
            kotak: KotakSel(
              x: c / urutKolom.length,
              y: (offset + i) / jumlahBaris,
              w: 1 / urutKolom.length,
              h: 0.8 / jumlahBaris,
            ),
          ),
        );
      }
    }
    offset += t.baris.length;
  }
  if (sel.isEmpty) return null;

  return WorksheetTemplate(
    templateId: cetak.templateId,
    versi: cetak.versi,
    kodeDokumen: cetak.kodeDokumen,
    judul: cetak.judul,
    tabel: cetak.tabel,
    sel: const {},
    siapPindai: true,
    kertas: 'asli',
    revisiTercetak: false,
    halamanPt: (w: 595.28, h: 841.89),
    selAsli: sel,
    asli: const AsliDiDaftar(bolehAi: true, mode: 'ai'),
  );
}
