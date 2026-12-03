import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/core/theme/palet_lab.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/l10n/app_localizations_id.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/widgets/status_sel_hasil_foto.dart';
import 'package:sidik_calibration/services/jalankan_pindai_asli.dart';
import 'package:sidik_calibration/services/ocr_angka/status_sel_baca.dart';
import 'package:sidik_calibration/services/status_sel_asli.dart';

void main() {
  final template = WorksheetTemplate.fromJson(
    jsonDecode(
          File(
            'test/assets/template-asli-ph_meter-0509.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  );
  final l10n = AppLocalizationsId();

  HasilBacaAsli hasil({bool grid = false}) {
    const teks = {
      'sebelum_adjustment|1|1|pembacaan': '4,01',
      'sebelum_adjustment|1|2|pembacaan': '4,O1',
      'sebelum_adjustment|1|1|suhu': '25,1',
      'sesudah_adjustment|2|1|pembacaan': '7,00',
    };
    return HasilBacaAsli(
      kodeTerbaca: 'SIDIK-FM-CAL-0509',
      sel: [
        for (final s in template.selAsli)
          (
            sel: s,
            bacaan: (teks: teks[s.kunci], keyakinan: 0.95, didalamKotak: true),
          ),
      ],
      isian: [
        for (final i in template.isian)
          (
            isian: i,
            bacaan: (
              teks: i.kode == 'suhu_awal' ? '24,0' : null,
              keyakinan: 0.95,
              didalamKotak: true,
            ),
          ),
      ],
      gagalDibaca: const {'sebelum_adjustment|1|3|pembacaan'},
      dicoret: const {'sebelum_adjustment|1|3|pembacaan'},
      geometriDariGrid: grid,
    );
  }

  group('susunKelompokStatusSel', () {
    test('satu kelompok per (tabel, titik) urut templat, lalu lingkungan', () {
      final h = hasil();
      final k = susunKelompokStatusSel(
        l10n: l10n,
        template: template,
        hasil: h,
        status: statusSelDariHasilBaca(h),
      );

      final titik = [
        for (final t in template.tabel)
          for (final b in t.baris) l10n.lkAsliStatusJudul(t.judul, b.label),
      ];
      expect(k.map((e) => e.judul), titik);

      // Isian lingkungan di kartu yang sama dengan titik pertama (PNG k4-1),
      // berlabel dari l10n.
      final akhir = k.first.baris.skip(k.first.baris.length - 4).toList();
      expect(akhir.map((b) => b.label), [
        'Suhu awal',
        'RH awal',
        'Suhu akhir',
        'RH akhir',
      ]);
      expect(akhir.first.teks, '24,0');
    });

    test('baris: kolom pertama "Ulang n", kolom lain "{label} n"; teks hanya '
        'untuk Terbaca/Perlu dicek', () {
      final h = hasil();
      final pertama = susunKelompokStatusSel(
        l10n: l10n,
        template: template,
        hasil: h,
        status: statusSelDariHasilBaca(h),
      ).first;

      expect(pertama.baris.map((b) => b.label).take(6), [
        'Ulang 1',
        'Ulang 2',
        'Ulang 3',
        'Ulang 4',
        'Ulang 5',
        '°C 1',
      ]);
      expect(pertama.baris[0].teks, '4,01');
      expect(pertama.baris[0].status.status, StatusSelBaca.extracted);
      expect(pertama.baris[1].teks, '4,O1');
      expect(pertama.baris[1].status.status, StatusSelBaca.needsValidation);
      // Dicoret: tak terbaca, tanpa teks.
      expect(pertama.baris[2].teks, isNull);
      expect(pertama.baris[2].status.status, StatusSelBaca.lowConfidence);
      expect(pertama.baris[3].status.status, StatusSelBaca.notFound);
    });

    test('cadangan grid: bacaan yang lolos gerbang jadi Perlu dicek', () {
      final h = hasil(grid: true);
      final pertama = susunKelompokStatusSel(
        l10n: l10n,
        template: template,
        hasil: h,
        status: statusSelDariHasilBaca(h),
      ).first;

      expect(pertama.baris[0].status.status, StatusSelBaca.needsValidation);
      expect(
        pertama.baris[0].status.alasan,
        contains(AlasanStatusSel.geometriCadangan),
      );
    });

    test('boleh menyaring sel tanpa tempat mendarat', () {
      final h = hasil();
      final k = susunKelompokStatusSel(
        l10n: l10n,
        template: template,
        hasil: h,
        status: statusSelDariHasilBaca(h),
        boleh: (s) => s.tabelId == 'sesudah_adjustment',
      );

      expect(k.first.judul, startsWith('Hasil foto: After'));
    });
  });

  test('tidak ada status yang berwarna hijau', () {
    for (final s in StatusSelBaca.values) {
      expect(warnaStatusSel(s).latar, isNot(PaletLab.hijau));
      expect(warnaStatusSel(s).tepi, isNot(PaletLab.hijau));
    }
  });

  Future<void> pasang(WidgetTester tester, {required bool grid}) async {
    final h = hasil(grid: grid);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('id'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (c) => StatusSelHasilFoto(
                kelompok: susunKelompokStatusSel(
                  l10n: AppLocalizations.of(c),
                  template: template,
                  hasil: h,
                  status: statusSelDariHasilBaca(h),
                ),
                geometriCadangan: h.geometriDariGrid,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('tanpa cadangan grid: tidak ada banner, ada legenda dan alasan', (
    tester,
  ) async {
    await pasang(tester, grid: false);

    expect(
      find.byKey(const ValueKey('status-sel-cadangan-grid')),
      findsNothing,
    );
    expect(find.text('Terbaca'), findsWidgets);
    expect(find.text('Perlu dicek'), findsWidgets);
    expect(find.text('Tak terbaca'), findsWidgets);
    expect(find.text('Kosong'), findsWidgets);
    expect(find.text('dicoret'), findsOneWidget);
    expect(find.text('bukan angka'), findsOneWidget);
    expect(find.text('4,01'), findsOneWidget);
  });

  testWidgets('cadangan grid: banner peringatan + alasan per sel', (
    tester,
  ) async {
    await pasang(tester, grid: true);

    expect(
      find.byKey(const ValueKey('status-sel-cadangan-grid')),
      findsOneWidget,
    );
    expect(
      find.textContaining('Letak sel diambil dari garis tabel'),
      findsOneWidget,
    );
    expect(find.text('letak dari garis tabel'), findsWidgets);
  });
}
