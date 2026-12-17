// Kegagalan sesaat penyimpanan draf tidak boleh mematikan simpan selamanya,
// dan kegagalan nyata harus terlihat (bukan diam-diam tak tersimpan).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:sidik_calibration/screens/calibration/penjaga_draf_lokal.dart';
import 'package:sidik_calibration/services/draf_lokal.dart';

DrafLokal _draf() => DrafLokal(
  userId: 7,
  clientRequestId: '0b7c6a52-3f7e-4d55-9a3b-2c1d0e9f8a71',
  profil: 'ph_meter',
  disimpanPada: DateTime.utc(2026, 12, 1),
  status: StatusDrafLokal.lokal,
  isian: const {'a': 1},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('akar gagal sekali lalu pulih: simpan berikutnya berhasil', () async {
    final folder = await Directory.systemTemp.createTemp('draf_gagal_');
    addTearDown(() => folder.delete(recursive: true));
    var panggilan = 0;
    final simpanan = SimpananDrafLokalBerkas(() async {
      if (panggilan++ == 0) throw StateError('belum siap');
      return folder;
    });

    expect(await simpanan.simpan(_draf()), isFalse);
    expect(await simpanan.simpan(_draf()), isTrue);
    expect(await simpanan.baca(7, _draf().kunci), isNotNull);
  });

  test('penjaga memberi sinyal saat tak bisa menulis, lalu pulih', () async {
    final folder = await Directory.systemTemp.createTemp('draf_gagal_');
    addTearDown(() => folder.delete(recursive: true));
    var rusak = true;
    final simpanan = SimpananDrafLokalBerkas(() async {
      if (rusak) throw StateError('disk');
      return folder;
    });
    final penjaga = PenjagaDrafLokal(
      simpanan: simpanan,
      userId: 7,
      profil: 'ph_meter',
      keadaan: () => (
        isian: <String, dynamic>{'a': 1},
        adaIsian: true,
        sesiId: null,
        clientRequestId: '0b7c6a52-3f7e-4d55-9a3b-2c1d0e9f8a71',
        equipmentId: null,
        pengulangan: null,
        judul: null,
        matriks: false,
      ),
    )..aktif = true;
    addTearDown(penjaga.dispose);

    await penjaga.simpanSekarang();
    expect(penjaga.tidakTersimpan.value, isTrue);

    rusak = false;
    await penjaga.simpanSekarang(paksa: true);
    expect(penjaga.tidakTersimpan.value, isFalse);
  });

  test(
    'gagal tulis: periksa() mencoba lagi isian yang sama (ditunda)',
    () async {
      final folder = await Directory.systemTemp.createTemp('draf_gagal_');
      addTearDown(() => folder.delete(recursive: true));
      var rusak = true;
      final simpanan = SimpananDrafLokalBerkas(() async {
        if (rusak) throw StateError('disk');
        return folder;
      });
      final penjaga = PenjagaDrafLokal(
        simpanan: simpanan,
        userId: 7,
        profil: 'ph_meter',
        jeda: const Duration(milliseconds: 20),
        keadaan: () => (
          isian: <String, dynamic>{'a': 1},
          adaIsian: true,
          sesiId: null,
          clientRequestId: '0b7c6a52-3f7e-4d55-9a3b-2c1d0e9f8a71',
          equipmentId: null,
          pengulangan: null,
          judul: null,
          matriks: false,
        ),
      )..aktif = true;
      addTearDown(penjaga.dispose);

      await penjaga.simpanSekarang();
      expect(penjaga.tidakTersimpan.value, isTrue);

      rusak = false;
      penjaga.periksa();
      expect(penjaga.adaTertunda, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      expect(penjaga.tidakTersimpan.value, isFalse);
      expect(await simpanan.daftar(7), hasLength(1));
    },
  );

  test('isian yang tak bisa di-jsonEncode dilaporkan, bukan diam', () async {
    final penjaga = PenjagaDrafLokal(
      simpanan: SimpananDrafLokalMemori(),
      userId: 7,
      profil: 'ph_meter',
      keadaan: () => (
        isian: <String, dynamic>{'a': Object()},
        adaIsian: true,
        sesiId: null,
        clientRequestId: '0b7c6a52-3f7e-4d55-9a3b-2c1d0e9f8a71',
        equipmentId: null,
        pengulangan: null,
        judul: null,
        matriks: false,
      ),
    )..aktif = true;
    addTearDown(penjaga.dispose);

    await penjaga.simpanSekarang();
    expect(penjaga.tidakTersimpan.value, isTrue);
  });
}
