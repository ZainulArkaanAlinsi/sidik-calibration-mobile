import 'aturan_formulir_asli.dart' show PutusanAturan, VonisAturan;
import 'jalankan_pindai_asli.dart';
import 'ocr_angka/status_sel_baca.dart';
import 'vonis_sel_foto.dart' show AmbangKeyakinan;

/// Status per sel untuk satu hasil baca foto formulir asli. Kunci = kunci
/// potongan yang sama dengan [HasilBacaAsli.potongan] dan
/// [HasilBacaAsli.gagalDibaca]: `SelTemplateAsli.kunci` untuk sel tabel,
/// `kunciPotonganIsian(kode)` untuk isian Env./header.
///
/// Lapisan data. Tidak menyentuh tampilan dan tidak mengubah apa pun di
/// [hasil]; pemanggil memutuskan sendiri apa yang dilakukan dengan statusnya.
///
/// [putusanAturan] = keluaran `AturanFormulirAsli.periksa` (kosong bila formulir
/// ini tidak dikenai aturan itu). [wajarIsian] = pita wajar isian per kode
/// (mis. suhu 5 sampai 45); `null` = tanpa pita isian, hanya bentuk umum angka.
Map<String, HasilStatusSel> statusSelDariHasilBaca(
  HasilBacaAsli hasil, {
  Map<String, PutusanAturan> putusanAturan = const {},
  bool Function(String kode, double nilai)? wajarIsian,
  AmbangKeyakinan ambang = AmbangKeyakinan.bawaan,
}) {
  final keluar = <String, HasilStatusSel>{};

  for (final b in hasil.sel) {
    final kunci = b.sel.kunci;
    keluar[kunci] = putuskanStatusSelBaca(
      teks: b.bacaan.teks,
      keyakinan: b.bacaan.keyakinan,
      didalamKotak: b.bacaan.didalamKotak,
      dicoret: hasil.dicoret.contains(kunci),
      gagalDibaca: hasil.gagalDibaca.contains(kunci),
      aturan: b.sel.aturan,
      vonisAturan: putusanAturan[kunci]?.vonis ?? VonisAturan.tetap,
      ambang: ambang,
      geometriCadangan: hasil.geometriDariGrid,
    );
  }

  for (final b in hasil.isian) {
    final kode = b.isian.kode;
    final kunci = kunciPotonganIsian(kode);
    keluar[kunci] = putuskanStatusSelBaca(
      teks: b.bacaan.teks,
      keyakinan: b.bacaan.keyakinan,
      didalamKotak: b.bacaan.didalamKotak,
      dicoret: hasil.dicoret.contains(kunci),
      gagalDibaca: hasil.gagalDibaca.contains(kunci),
      wajar: wajarIsian == null ? null : (nilai) => wajarIsian(kode, nilai),
      ambang: ambang,
      geometriCadangan: hasil.geometriDariGrid,
    );
  }

  return keluar;
}
