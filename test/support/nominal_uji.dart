import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';

/// Meniru teknisi yang mengetik nominal tiap baris. Sejak keputusan pemilik
/// 16 Des 2026 kotak nominal semua lembar mulai KOSONG (nominal server cuma
/// petunjuk), jadi test yang menguji payload/hitungan harus mengisinya dulu.
/// Hanya baris yang masih kosong yang diisi; yang sudah diketik tidak disentuh.
void ketikNominalDariPetunjuk(LembarKerjaState isian) {
  for (final t in isian.titik.values) {
    final petunjuk = t.petunjukNominal;
    if (petunjuk == null || t.titikCtl.text.trim().isNotEmpty) continue;
    t.titikCtl.text = formatAngka(petunjuk);
  }
}

/// Kotak NOMINAL baris di kolom kiri tabel (`_SelSetpoint`).
bool kotakNominal(Widget w) =>
    w is TextField &&
    w.key is ValueKey &&
    '${(w.key! as ValueKey).value}'.startsWith('nominal-baris-');

/// Kotak isian tabel di [dalam] TANPA kotak nominal: indeks `.at(n)` ke
/// pembacaan/suhu tetap seperti sebelum nominal jadi isian.
Finder kotakTanpaNominal(Finder dalam) => find.descendant(
  of: dalam,
  matching: find.byWidgetPredicate((w) => w is TextField && !kotakNominal(w)),
);

/// Ketik nominal tiap baris di [dalam] (urut dari atas) seperti teknisi.
Future<void> ketikNominalTabel(
  WidgetTester tester,
  Finder dalam,
  List<String> nilai,
) async {
  final kotak = find.descendant(
    of: dalam,
    matching: find.byWidgetPredicate(kotakNominal),
  );
  for (var i = 0; i < nilai.length; i++) {
    await tester.enterText(kotak.at(i), nilai[i]);
  }
  await tester.pump();
}

/// TextField selain kotak nominal baris.
bool isianBukanNominal(Widget w) => w is TextField && !kotakNominal(w);

/// Teknisi mengetik SEMUA nominal baris yang tampil (angka petunjuk abu-abu
/// dipakai sebagai nominalnya). Dipanggil sesudah tabel hasil tampil.
Future<void> ketikSemuaNominal(WidgetTester tester) async {
  final f = find.byWidgetPredicate(kotakNominal);
  final n = f.evaluate().length;
  for (var i = 0; i < n; i++) {
    final w = tester.widget<TextField>(f.at(i));
    final petunjuk = w.decoration?.hintText;
    if (petunjuk == null || (w.controller?.text.trim().isNotEmpty ?? false)) {
      continue;
    }
    // Petunjuk = label baris ("1,74 mg/L"). Yang diketik nominal ASLI baris
    // (dari kunci kotaknya), bukan angka label yang bisa berformat lain
    // ("59.003"). Baris tanpa nominal server (TIDS) petunjuknya satuan: lewati.
    if (!RegExp(r'^\s*[-+]?\d').hasMatch(petunjuk)) continue;
    final nilai = '${(w.key! as ValueKey).value}'.replaceFirst(
      'nominal-baris-',
      '',
    );
    await tester.enterText(f.at(i), nilai);
  }
  await tester.pump();
}
