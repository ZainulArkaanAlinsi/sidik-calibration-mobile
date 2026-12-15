import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/screens/calibration/widgets/tanda_cek_sel.dart';

import 'package:sidik_calibration/models/equipment_lookup.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart'
    show contohBentukLembarKerja;
import 'package:sidik_calibration/services/peta_tabel_foto.dart';

/// "Semua benar" (permintaan pemilik 11 Des 2026): peringatan hanya di sel
/// ragu, sel yakin tenang, satu tombol per tabel mengonfirmasi sel yakin saja,
/// dan kirim final tetap tertahan selama ada sel ragu / sel yakin belum
/// dikonfirmasi.
void main() {
  const alat = EquipmentLookup(
    id: 14,
    namaAlat: 'pH Meter Mettler Toledo',
    serialNumber: 'B628755900',
    kategori: 'instrumen-analitik',
    status: 'aktif',
    merk: 'Mettler Toledo',
    model: 'Five Easy',
    satuan: 'pH',
    rangeMin: 0,
    rangeMax: 14,
    resolusi: 0.01,
    pelangganNama: 'PT TIRTA CONTOH MANDIRI',
    pelangganAlamat: 'Jl. Contoh Primer A-10, Kab. Bandung',
  );

  LembarKerjaState isianBaru() =>
      LembarKerjaState(
          bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
          clientRequestId: 'uji-semua-benar',
        )
        ..alat = alat
        ..isiDariAlat();

  TabelHasil tabelSesudah(LembarKerjaState s) => s.bentuk.bagian
      .expand((b) => b.tabel)
      .firstWhere((t) => t.tahap == 'sesudah_adjustment');

  SelTabelFoto sel(double titik, int repeat, String teks, double? keyakinan) =>
      (
        titikUkur: titik,
        repeatNo: repeat,
        fieldId: 'pembacaan',
        teks: teks,
        keyakinan: keyakinan,
      );

  String kunciUnik(double titik) =>
      'tabel|${LembarKerjaState.kunciSel(titik, 'sesudah_adjustment', 'pembacaan', 0)}';

  /// 4.00 dan 7.00 yakin (0,99); 10.01 ragu (0,55).
  LembarKerjaState campuran() {
    final s = isianBaru();
    s.terapkanHasilFotoTabel([
      sel(4.0, 1, '4,01', 0.99),
      sel(7.0, 1, '7,02', 0.97),
      sel(10.01, 1, '10,00', 0.55),
    ], tabel: tabelSesudah(s));

    return s;
  }

  SelCek cari(LembarKerjaState s, double titik) =>
      s.daftarSelCek().firstWhere((c) => c.kunci == kunciUnik(titik));

  test('yakin = tidak ragu; keyakinan rendah atau tak diketahui = ragu', () {
    final s = campuran();

    expect(cari(s, 4.0).ragu, isFalse);
    expect(cari(s, 7.0).ragu, isFalse);
    expect(cari(s, 10.01).ragu, isTrue);

    final tanpaSkor = isianBaru()
      ..terapkanHasilFotoTabel([
        sel(4.0, 1, '4,01', null),
      ], tabel: tabelSesudah(isianBaru()));
    expect(
      tanpaSkor.daftarSelCek().every((c) => !c.ragu),
      isTrue,
      reason: 'skor tidak dilaporkan bukan keraguan pembaca (15 Des 2026)',
    );
  });

  test('pemantau: ragu ikut keyakinan, penanda eksplisit memaksa ragu', () {
    final s = campuran();
    final p4 = s.pemantauCekTabel(4.0, 'sesudah_adjustment', 'pembacaan', 0)!;
    final p10 = s.pemantauCekTabel(
      10.01,
      'sesudah_adjustment',
      'pembacaan',
      0,
    )!;

    expect(p4.ragu, isFalse);
    expect(p10.ragu, isTrue);

    s.cekTabel.tandaiRagu(p4.kunci);
    expect(p4.ragu, isTrue);
    expect(cari(s, 4.0).ragu, isTrue);
  });

  test('Semua benar mengonfirmasi sel yakin, TIDAK sel ragu', () {
    final s = campuran();
    // Gerbang hanya menahan sel ragu (15 Des 2026).
    expect(s.jumlahPerluCek, 1);
    expect(s.jumlahYakinPerluCek((_) => true), 2);

    final n = s.konfirmasiSemuaBenar((c) => c.jenis == JenisSelCek.tabel);

    expect(n, 2);
    expect(cari(s, 4.0).status, StatusCekSel.sudahDicek);
    expect(cari(s, 7.0).status, StatusCekSel.sudahDicek);
    expect(
      cari(s, 10.01).status,
      StatusCekSel.perluCek,
      reason: 'sel ragu tetap butuh ketukan/ubahan sendiri',
    );
    expect(s.jumlahPerluCek, 1);
    expect(s.jumlahYakinPerluCek((_) => true), 0);
  });

  test('kirim final tertahan sampai sel ragu dicek dan yakin dikonfirmasi', () {
    final s = campuran();

    // Sebelum apa pun: hanya sel ragu yang menahan; yang jelas belum dicatat.
    expect(s.jumlahPerluCek, 1);
    expect(s.ringkasanCekBacaan()!['perlu_cek'], hasLength(3));

    s.konfirmasiSemuaBenar((_) => true);
    expect(s.jumlahPerluCek, 1, reason: 'sel ragu masih menahan');
    expect(s.ringkasanCekBacaan()!['perlu_cek'], [kunciUnik(10.01)]);

    expect(s.konfirmasiSelCek(kunciUnik(10.01)), isTrue);
    expect(s.jumlahPerluCek, 0);
    expect(s.ringkasanCekBacaan()!['perlu_cek'], isEmpty);
  });

  test('jejak audit: massal hanya untuk sel lewat Semua benar', () {
    final s = campuran();
    s.konfirmasiSemuaBenar((_) => true);
    s.konfirmasiSelCek(kunciUnik(10.01));

    final r = s.ringkasanCekBacaan()!;
    expect(r['sudah_dicek'], hasLength(3));
    expect(
      r['sudah_dicek_massal'],
      unorderedEquals([kunciUnik(4.0), kunciUnik(7.0)]),
      reason: 'sel ragu dikonfirmasi satu per satu, bukan massal',
    );
    expect(cari(s, 10.01).massal, isFalse);
    expect(cari(s, 4.0).massal, isTrue);
  });

  test('lingkup: Semua benar hanya menyentuh sel di tabel yang diminta', () {
    final s = campuran();
    final tabel = tabelSesudah(s);

    expect(s.konfirmasiSemuaBenar((c) => !s.selDiTabel(c, tabel)), 0);
    expect(s.konfirmasiSemuaBenar((c) => s.selDiTabel(c, tabel)), 2);
  });

  test(
    'CatatanCek: ragu dan massal tahan pulih, dilepas saat ditandai ulang',
    () {
      final c = CatatanCek()
        ..tandai('a', '1')
        ..tandai('b', '2')
        ..tandaiRagu('b')
        ..konfirmasi('a', massal: true);

      final salinan = CatatanCek()..pulihkan(c.toJson());
      expect(salinan.dikonfirmasiMassal('a'), isTrue);
      expect(salinan.adaRagu('b'), isTrue);

      c.tandai('a', '1');
      expect(c.dikonfirmasiMassal('a'), isFalse);
      c.tandai('b', '2');
      expect(c.adaRagu('b'), isFalse);
    },
  );

  Widget bungkus(Widget anak) => MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: anak),
  );

  testWidgets('tombol Semua benar: satu ketukan, sel ragu tetap menahan', (
    tester,
  ) async {
    final s = campuran();
    await tester.pumpWidget(
      bungkus(
        TombolSemuaBenar(isian: s, saring: (c) => c.jenis == JenisSelCek.tabel),
      ),
    );

    expect(find.text('Semua benar (2)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('cek-semua-benar')));
    await tester.pump();

    expect(find.byKey(const ValueKey('cek-semua-benar')), findsNothing);
    expect(s.jumlahPerluCek, 1, reason: 'sel ragu masih menahan kirim');
  });

  testWidgets('sel yakin: ikon tenang; sel ragu: peringatan', (tester) async {
    final s = campuran();
    final p4 = s.pemantauCekTabel(4.0, 'sesudah_adjustment', 'pembacaan', 0)!;
    final p10 = s.pemantauCekTabel(
      10.01,
      'sesudah_adjustment',
      'pembacaan',
      0,
    )!;
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      bungkus(
        Column(
          children: [
            LapisCekSel(cek: p4, bangun: (_, _) => const SizedBox(width: 40)),
            LapisCekSel(cek: p10, bangun: (_, _) => const SizedBox(width: 40)),
          ],
        ),
      ),
    );

    expect(find.bySemanticsLabel('Terbaca jelas'), findsOneWidget);
    expect(find.bySemanticsLabel('Perlu dicek'), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

    handle.dispose();
  });
}
