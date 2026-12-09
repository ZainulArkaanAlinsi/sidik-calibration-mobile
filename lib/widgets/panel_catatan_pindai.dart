import 'package:flutter/material.dart';

import '../core/theme/bentuk_lab.dart';
import '../core/theme/palet_lab.dart';
import '../l10n/app_localizations.dart';
import '../models/semantik_awan.dart' show TakTerpetakan;
import '../models/worksheet_template.dart';
import '../services/jalankan_pindai_asli.dart';

/// Satu bacaan ragu: letaknya di lembar, teks yang diisikan, dan alasan server
/// apa adanya.
typedef BarisRaguPindai = ({String label, String? teks, List<String> alasan});

/// Susun baris ragu dari [HasilBacaAsli.alasanRagu] menurut urutan templat.
List<BarisRaguPindai> susunBarisRaguPindai(
  WorksheetTemplate template,
  HasilBacaAsli hasil,
) {
  final teksPerKunci = {for (final b in hasil.sel) b.sel.kunci: b.bacaan.teks};
  final keluar = <BarisRaguPindai>[];

  for (final s in template.selAsli) {
    final alasan = hasil.alasanRagu[s.kunci];
    if (alasan == null || alasan.isEmpty) continue;
    final tabel = template.tabel.where((t) => t.tabelId == s.tabelId);
    final kolom = [
      for (final t in tabel)
        for (final k in t.kolom)
          if (k.fieldId == s.fieldId) k.label,
    ];
    final judul = tabel.isEmpty ? '' : ' · ${tabel.first.judul}';
    keluar.add((
      label: '${kolom.firstOrNull ?? s.fieldId} ${s.repeatNo}$judul',
      teks: teksPerKunci[s.kunci],
      alasan: alasan,
    ));
  }

  for (final i in template.isian) {
    final alasan = hasil.alasanRagu[kunciPotonganIsian(i.kode)];
    if (alasan == null || alasan.isEmpty) continue;
    keluar.add((
      label: i.kode,
      teks: hasil.isian
          .where((b) => b.isian.kode == i.kode)
          .map((b) => b.bacaan.teks)
          .firstOrNull,
      alasan: alasan,
    ));
  }

  return keluar;
}

/// Kode alasan server (`keyakinan_rendah`) -> teks biasa ("Keyakinan rendah").
String _rapikAlasan(String a) {
  final t = a.replaceAll('_', ' ').trim();

  return t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);
}

/// Catatan sesudah foto: bacaan ragu beserta alasannya, judul/kolom yang tidak
/// dikenal, dan peringatan. Hanya MENAMPILKAN; tidak mengubah lembar.
class PanelCatatanPindai extends StatelessWidget {
  const PanelCatatanPindai({
    super.key,
    this.ragu = const [],
    this.takTerpetakan = const [],
    this.peringatan = const [],
  });

  final List<BarisRaguPindai> ragu;
  final List<TakTerpetakan> takTerpetakan;
  final List<String> peringatan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    const tinta = TextStyle(color: PaletLab.tinta, fontFamily: 'Inter');
    final kecil = (t.bodySmall ?? tinta).merge(
      tinta.copyWith(color: PaletLab.tinta2),
    );
    final isi = (t.bodyMedium ?? tinta).merge(tinta);

    Widget judul(String s) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(s, style: (t.titleMedium ?? tinta).merge(tinta)),
    );

    Widget kartu(List<Widget> anak) => Container(
      decoration: BoxDecoration(
        color: PaletLab.kertas,
        border: Border.all(color: PaletLab.garisTegas),
        borderRadius: BorderRadius.circular(BentukLab.panel),
      ),
      child: Column(
        children: [
          for (var i = 0; i < anak.length; i++)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: i > 0
                    ? const Border(top: BorderSide(color: PaletLab.garisHalus))
                    : null,
              ),
              child: anak[i],
            ),
        ],
      ),
    );

    String jenis(String j) => switch (j) {
      'field' => l10n.lkCatatanJenisField,
      'kolom' => l10n.lkCatatanJenisKolom,
      'tabel' => l10n.lkCatatanJenisTabel,
      _ => j,
    };

    return Container(
      color: PaletLab.latar,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.lkCatatanJudul,
            style: (t.titleLarge ?? tinta).merge(tinta),
          ),
          const SizedBox(height: 4),
          Text(l10n.lkCatatanPetunjuk, style: kecil),
          if (ragu.isNotEmpty) ...[
            judul(l10n.lkCatatanRagu),
            kartu([
              for (final r in ragu)
                Column(
                  key: ValueKey('catatan-ragu-${r.label}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.teks == null ? r.label : '${r.label}: ${r.teks}',
                      style: isi.copyWith(fontWeight: FontWeight.w600),
                    ),
                    for (final a in r.alasan)
                      Text(_rapikAlasan(a), style: kecil),
                  ],
                ),
            ]),
          ],
          if (takTerpetakan.isNotEmpty) ...[
            judul(l10n.lkCatatanTakTerpetakan),
            kartu([
              for (final x in takTerpetakan)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(jenis(x.jenis), style: kecil),
                    ),
                    Expanded(child: Text(x.teks, style: isi)),
                  ],
                ),
            ]),
          ],
          if (peringatan.isNotEmpty) ...[
            judul(l10n.lkCatatanPeringatan),
            kartu([for (final p in peringatan) Text(p, style: isi)]),
          ],
        ],
      ),
    );
  }
}

/// Lembar bawah berisi [PanelCatatanPindai]; ditutup dengan geser/ketuk di luar.
Future<void> tampilkanPanelCatatanPindai(
  BuildContext context, {
  List<BarisRaguPindai> ragu = const [],
  List<TakTerpetakan> takTerpetakan = const [],
  List<String> peringatan = const [],
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: PaletLab.latar,
  builder: (lembar) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(lembar).height * 0.9,
      ),
      child: SingleChildScrollView(
        child: PanelCatatanPindai(
          ragu: ragu,
          takTerpetakan: takTerpetakan,
          peringatan: peringatan,
        ),
      ),
    ),
  ),
);
