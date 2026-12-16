import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/models/equipment_lookup.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/calibration/widgets/lembar_kerja_tabel.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart'
    show contohBentukLembarKerja;

/// Keputusan pemilik 16 Des 2026: kotak NOMINAL / titik ukur tiap baris tabel
/// hasil mulai KOSONG di semua lembar; nominal server cuma petunjuk abu-abu.
/// Yang dikirim/dihitung = yang diketik teknisi atau dibaca kamera.
void main() {
  LembarKerjaState baru() {
    final i = LembarKerjaState(
      bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
      clientRequestId: 'uji-nominal-kosong',
    );
    i.alat = const EquipmentLookup(
      id: 1,
      namaAlat: 'pH Meter Uji',
      serialNumber: 'UJI-1',
      kategori: 'kimia',
      status: 'aktif',
      satuan: 'pH',
    );

    return i;
  }

  // Tabel pH (4 / 7 / 10,01): tabel pertama bagian hasil.
  TabelHasil tabelHasil(LembarKerjaState i) => i.bentuk.bagian
      .expand((b) => b.tabel)
      .firstWhere(
        (t) => t.baris.length == 3 && t.kunciTabel == i.kunciTabelPembacaan,
      );

  List<TitikState> barisPh(LembarKerjaState i) {
    final t = tabelHasil(i);
    final baris = i.barisTabel(t);
    return [
      for (var k = 0; k < baris.length; k++) i.titikUntukBaris(baris, k, t)!,
    ];
  }

  test('kotak nominal mulai kosong; nominal server jadi petunjuk', () {
    final isian = baru();
    final rows = barisPh(isian);

    expect(rows, hasLength(3));
    for (final r in rows) {
      expect(r.titikCtl.text, isEmpty);
      expect(r.titikDitentukan, isFalse);
      expect(r.titikUkurEfektif, isNull);
      expect(r.siapKirim, isFalse);
    }
    expect([for (final r in rows) r.petunjukNominal], [4.0, 7.0, 10.01]);
  });

  test('payload memakai nominal yang diketik, bukan nominal server', () {
    final isian = baru();
    final rows = barisPh(isian);
    final kunci = isian.kunciTabelPembacaan;

    rows[0].titikCtl.text = '4,5';
    rows[0].kotak(kunci, 'pembacaan', 0).text = '4,48';
    // Baris 2 tanpa nominal: tidak ikut dikirim, dan TIDAK dianggap 0 / 7.
    rows[1].kotak(kunci, 'pembacaan', 0).text = '7,01';

    final kirim = isian
        .toSubmission(draft: true)
        .measurements
        .map((m) => m.toJson())
        .toList();
    final titik = [for (final m in kirim) m['titik_ukur']];

    expect(titik, contains(4.5));
    expect(titik, isNot(contains(4.0)));
    expect(titik, isNot(contains(7.0)));
    expect(titik, isNot(contains(0.0)));
  });

  test('baris berpembacaan tanpa nominal: belum siap, alasan terbaca', () {
    final isian = baru();
    final rows = barisPh(isian);
    final kunci = isian.kunciTabelPembacaan;

    rows[1].kotak(kunci, 'pembacaan', 0).text = '7,01';

    final tahan = isian.titikTanpaSetPoint;
    expect(tahan, hasLength(1));
    expect(tahan.single.label, isNotEmpty);
    expect(tahan.single.siapKirim, isFalse);

    rows[1].titikCtl.text = '7';
    expect(isian.titikTanpaSetPoint, isEmpty);
    expect(rows[1].titikUkurEfektif, 7.0);
  });

  test('kamera mengisi bacaan -> nominal baris itu ikut terisi', () {
    final isian = baru();
    final t = tabelHasil(isian);
    final kunci = isian.kunciTabelPembacaan;

    final n = isian.terapkanHasilFotoTabel([
      (
        titikUkur: 7.0,
        repeatNo: t.pengulangan.first,
        fieldId: 'pembacaan',
        teks: '7,02',
        keyakinan: 0.99,
      ),
    ], tabel: t);

    final rows = barisPh(isian);
    expect(n, 1);
    expect(rows[1].kotak(kunci, 'pembacaan', 0).text, '7,02');
    expect(rows[1].titikCtl.text, '7');
    expect(rows[1].titikUkurEfektif, 7.0);
    // Baris yang tidak disentuh kamera tetap kosong.
    expect(rows[0].titikCtl.text, isEmpty);
    expect(rows[2].titikCtl.text, isEmpty);
  });

  test('nominal yang sudah diketik tidak pernah ditimpa kamera', () {
    final isian = baru();
    final t = tabelHasil(isian);
    barisPh(isian)[1].titikCtl.text = '7,5';

    isian.terapkanHasilFotoTabel([
      (
        titikUkur: 7.0,
        repeatNo: t.pengulangan.first,
        fieldId: 'pembacaan',
        teks: '7,02',
        keyakinan: 0.99,
      ),
    ], tabel: t);

    expect(barisPh(isian)[1].titikCtl.text, '7,5');
  });

  testWidgets('kotak nominal tampil kosong dengan petunjuk abu-abu', (
    tester,
  ) async {
    final isian = baru();
    addTearDown(isian.dispose);
    final t = tabelHasil(isian);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: LembarKerjaTabel(
                tabel: t,
                isian: isian,
                onBerubah: () {},
                pindaiAktif: false,
              ),
            ),
          ),
        ),
      ),
    );

    final ctl = barisPh(isian)[1].titikCtl;
    final kotak = tester.widget<TextField>(
      find.byWidgetPredicate(
        (w) => w is TextField && identical(w.controller, ctl),
      ),
    );
    expect(kotak.controller!.text, isEmpty);
    expect(kotak.decoration!.hintText, contains('7,00'));

    await tester.enterText(find.byWidget(kotak), '7,1');
    expect(
      isian.titikUntukBaris(isian.barisTabel(t), 1, t)!.titikUkurEfektif,
      7.1,
    );
  });
}
