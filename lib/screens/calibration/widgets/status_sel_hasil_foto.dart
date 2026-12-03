import 'package:flutter/material.dart';

import '../../../core/theme/bentuk_lab.dart';
import '../../../core/theme/palet_lab.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/worksheet_template.dart';
import '../../../services/jalankan_pindai_asli.dart';
import '../../../services/ocr_angka/status_sel_baca.dart';

/// Satu baris status: label sel (mis. "Ulang 1"), teks bacaan yang
/// ditampilkan (hanya untuk Terbaca/Perlu dicek), dan statusnya.
typedef BarisStatusSel = ({String label, String? teks, HasilStatusSel status});

/// Satu kelompok baris (satu titik ukur satu tabel, atau kondisi lingkungan).
typedef KelompokStatusSel = ({String judul, List<BarisStatusSel> baris});

/// Status per sel hasil foto formulir asli (K4), sesuai PNG yang disetujui
/// pemilik 3 Des 2026 (`sidik-dokumentasi/2026-12-03/kamera/png/k4-1`, `k4-2`).
///
/// Hanya MENAMPILKAN status dari `statusSelDariHasilBaca`; tidak mengubah
/// lembar dan tidak memutuskan apa pun. Bacaan tangan tidak pernah hijau:
/// "Terbaca" tetap kuning (usulan).
class StatusSelHasilFoto extends StatelessWidget {
  const StatusSelHasilFoto({
    super.key,
    required this.kelompok,
    required this.geometriCadangan,
  });

  final List<KelompokStatusSel> kelompok;

  /// Halaman diratakan dari garis tabel (`HasilBacaAsli.geometriDariGrid`):
  /// tampilkan banner peringatan.
  final bool geometriCadangan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teks = Theme.of(context).textTheme;
    const tinta = TextStyle(color: PaletLab.tinta, fontFamily: 'Inter');

    Widget judul(String s) =>
        Text(s, style: (teks.titleMedium ?? tinta).merge(tinta));

    Widget kartu(List<BarisStatusSel> baris) => Container(
      decoration: BoxDecoration(
        color: PaletLab.kertas,
        border: Border.all(color: PaletLab.garisTegas),
        borderRadius: BorderRadius.circular(BentukLab.panel),
      ),
      child: Column(
        children: [
          for (var i = 0; i < baris.length; i++)
            _BarisSel(baris: baris[i], garisAtas: i > 0),
        ],
      ),
    );

    return Container(
      color: PaletLab.latar,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (kelompok.isNotEmpty) judul(kelompok.first.judul),
          const SizedBox(height: 4),
          Text(
            l10n.lkAsliStatusPetunjuk,
            style: (teks.bodySmall ?? tinta).merge(
              tinta.copyWith(color: PaletLab.tinta2),
            ),
          ),
          if (geometriCadangan) ...[
            const SizedBox(height: 12),
            Container(
              key: const ValueKey('status-sel-cadangan-grid'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PaletLab.kuningTipis,
                border: Border.all(color: PaletLab.kuningTinta),
                borderRadius: BorderRadius.circular(BentukLab.panel),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: PaletLab.kuningTinta,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.lkAsliStatusCadanganGrid,
                      style: (teks.bodySmall ?? tinta).merge(tinta),
                    ),
                  ),
                ],
              ),
            ),
          ],
          for (var k = 0; k < kelompok.length; k++) ...[
            if (k > 0) ...[
              const SizedBox(height: 24),
              judul(kelompok[k].judul),
            ],
            const SizedBox(height: 16),
            kartu(kelompok[k].baris),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final s in StatusSelBaca.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: warnaStatusSel(s).latar,
                        border: Border.all(
                          color: warnaStatusSel(s).tepi,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(BentukLab.sel),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      namaStatusSel(l10n, s),
                      style: (teks.bodySmall ?? tinta).merge(tinta),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarisSel extends StatelessWidget {
  const _BarisSel({required this.baris, required this.garisAtas});

  final BarisStatusSel baris;
  final bool garisAtas;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    const tinta = TextStyle(color: PaletLab.tinta, fontFamily: 'Inter');
    final status = baris.status;
    final w = warnaStatusSel(status.status);
    final alasan = [
      for (final a in AlasanStatusSel.values)
        if (status.alasan.contains(a)) namaAlasanStatusSel(l10n, a),
    ].join(', ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: garisAtas
            ? const Border(top: BorderSide(color: PaletLab.garisHalus))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              baris.label,
              style: (t.bodyMedium ?? tinta).merge(tinta),
            ),
          ),
          Container(
            width: 84,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: w.latar,
              border: Border.all(color: w.tepi, width: 1.5),
              borderRadius: BorderRadius.circular(BentukLab.sel),
            ),
            child: Text(
              baris.teks ?? '',
              style: (t.titleMedium ?? tinta).merge(
                tinta.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  namaStatusSel(l10n, status.status),
                  style: (t.bodyMedium ?? tinta).merge(
                    tinta.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (alasan.isNotEmpty)
                  Text(
                    alasan,
                    style: (t.bodySmall ?? tinta).merge(
                      tinta.copyWith(color: PaletLab.tinta2),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String namaStatusSel(AppLocalizations l10n, StatusSelBaca s) => switch (s) {
  StatusSelBaca.extracted => l10n.lkAsliStatusTerbaca,
  StatusSelBaca.needsValidation => l10n.lkAsliStatusPerluDicek,
  StatusSelBaca.lowConfidence => l10n.lkAsliStatusTakTerbaca,
  StatusSelBaca.notFound => l10n.lkAsliStatusKosong,
};

String namaAlasanStatusSel(AppLocalizations l10n, AlasanStatusSel a) =>
    switch (a) {
      AlasanStatusSel.tidakAdaTulisan => l10n.lkAsliAlasanTidakAdaTulisan,
      AlasanStatusSel.coretan => l10n.lkAsliAlasanCoretan,
      AlasanStatusSel.tintaTanpaBacaan => l10n.lkAsliAlasanTintaTanpaBacaan,
      AlasanStatusSel.keyakinanRendah => l10n.lkAsliAlasanKeyakinanRendah,
      AlasanStatusSel.bukanAngka => l10n.lkAsliAlasanBukanAngka,
      AlasanStatusSel.diLuarKotak => l10n.lkAsliAlasanDiLuarKotak,
      AlasanStatusSel.formatTidakCocok => l10n.lkAsliAlasanFormatTidakCocok,
      AlasanStatusSel.diLuarPita => l10n.lkAsliAlasanDiLuarPita,
      AlasanStatusSel.aturanFormulir => l10n.lkAsliAlasanAturanFormulir,
      AlasanStatusSel.geometriCadangan => l10n.lkAsliAlasanGeometriCadangan,
    };

/// Warna kotak per status. Tidak ada hijau: bacaan tangan selalu usulan.
({Color latar, Color tepi}) warnaStatusSel(StatusSelBaca s) => switch (s) {
  StatusSelBaca.extracted => (latar: PaletLab.kuning, tepi: PaletLab.kuning),
  StatusSelBaca.needsValidation => (
    latar: PaletLab.kuningTipis,
    tepi: PaletLab.kuningTinta,
  ),
  StatusSelBaca.lowConfidence => (
    latar: PaletLab.kabutGagal,
    tepi: PaletLab.koralBatang,
  ),
  StatusSelBaca.notFound => (latar: PaletLab.kertas, tepi: PaletLab.garisTegas),
};

/// Susun kelompok status dari hasil baca: satu kelompok per (tabel, titik)
/// menurut urutan templat, lalu kondisi lingkungan. Dalam kelompok: per
/// kolom templat, lalu per pengulangan. Kolom pertama berlabel "Ulang n";
/// kolom lain "{label kolom} n". [boleh] menyaring sel yang punya tempat
/// mendarat di lembar (kunci sel); `null` = semua.
List<KelompokStatusSel> susunKelompokStatusSel({
  required AppLocalizations l10n,
  required WorksheetTemplate template,
  required HasilBacaAsli hasil,
  required Map<String, HasilStatusSel> status,
  bool Function(SelTemplateAsli sel)? boleh,
}) {
  String? teksTampil(String? teks, HasilStatusSel s) =>
      s.status == StatusSelBaca.extracted ||
          s.status == StatusSelBaca.needsValidation
      ? teks?.trim()
      : null;

  final hasilPerKunci = {for (final b in hasil.sel) b.sel.kunci: b};
  final keluar = <KelompokStatusSel>[];

  for (final tabel in template.tabel) {
    final urutKolom = [for (final k in tabel.kolom) k.fieldId];
    for (final baris in tabel.baris) {
      final sel = [
        for (final s in template.selAsli)
          if (s.tabelId == tabel.tabelId &&
              s.barisKe == baris.barisKe &&
              hasilPerKunci.containsKey(s.kunci) &&
              status.containsKey(s.kunci) &&
              (boleh?.call(s) ?? true))
            s,
      ];
      if (sel.isEmpty) continue;

      int posisi(String f) {
        final i = urutKolom.indexOf(f);
        return i < 0 ? urutKolom.length : i;
      }

      sel.sort((a, b) {
        final k = posisi(a.fieldId).compareTo(posisi(b.fieldId));
        return k != 0 ? k : a.repeatNo.compareTo(b.repeatNo);
      });

      keluar.add((
        judul: l10n.lkAsliStatusJudul(tabel.judul, baris.label),
        baris: [
          for (final s in sel)
            (
              label: posisi(s.fieldId) == 0
                  ? l10n.lkAsliStatusUlang(s.repeatNo)
                  : '${tabel.kolom.where((k) => k.fieldId == s.fieldId).map((k) => k.label).firstOrNull ?? s.fieldId} ${s.repeatNo}',
              teks: teksTampil(
                hasilPerKunci[s.kunci]!.bacaan.teks,
                status[s.kunci]!,
              ),
              status: status[s.kunci]!,
            ),
        ],
      ));
    }
  }

  final isian = [
    for (final b in hasil.isian)
      if (status[kunciPotonganIsian(b.isian.kode)] case final s?)
        (
          label: _labelIsian(l10n, b.isian.kode),
          teks: teksTampil(b.bacaan.teks, s),
          status: s,
        ),
  ];
  // Isian lingkungan masuk kartu yang SAMA dengan titik pertama, di bawah
  // sel tabel (susunan PNG k4-1/k4-2 yang disetujui). Tanpa sel tabel sama
  // sekali: satu kartu sendiri berjudul kondisi lingkungan.
  if (isian.isNotEmpty) {
    if (keluar.isEmpty) {
      keluar.add((judul: l10n.lkAsliKondisiLingkungan, baris: isian));
    } else {
      final pertama = keluar.first;
      keluar[0] = (judul: pertama.judul, baris: [...pertama.baris, ...isian]);
    }
  }

  return keluar;
}

/// Label isian lingkungan dari l10n; kode yang belum dikenal tampil apa adanya.
String _labelIsian(AppLocalizations l10n, String kode) => switch (kode) {
  'suhu_awal' => l10n.lkAsliIsianSuhuAwal,
  'kelembaban_awal' => l10n.lkAsliIsianKelembabanAwal,
  'suhu_akhir' => l10n.lkAsliIsianSuhuAkhir,
  'kelembaban_akhir' => l10n.lkAsliIsianKelembabanAkhir,
  _ => kode,
};

/// Lembar bawah berisi [StatusSelHasilFoto]. Hanya tampilan; ditutup dengan
/// geser/ketuk di luar.
Future<void> tampilkanStatusSelHasilFoto(
  BuildContext context, {
  required List<KelompokStatusSel> kelompok,
  required bool geometriCadangan,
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
        child: StatusSelHasilFoto(
          kelompok: kelompok,
          geometriCadangan: geometriCadangan,
        ),
      ),
    ),
  ),
);
