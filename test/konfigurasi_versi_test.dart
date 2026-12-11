import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sidik_calibration/models/izin.dart';
import 'package:sidik_calibration/models/standard.dart';
import 'package:sidik_calibration/providers/calibration_input_provider.dart';
import 'package:sidik_calibration/providers/auth_provider.dart';
import 'package:sidik_calibration/providers/draf_lokal_provider.dart';
import 'package:sidik_calibration/providers/izin_provider.dart';
import 'package:sidik_calibration/providers/konfigurasi_provider.dart';
import 'package:sidik_calibration/services/api_client.dart';
import 'package:sidik_calibration/screens/calibration/penjaga_draf_lokal.dart';
import 'package:sidik_calibration/services/auth_service.dart';
import 'package:sidik_calibration/services/draf_lokal.dart';
import 'package:sidik_calibration/services/izin_service.dart';
import 'package:sidik_calibration/services/mock_auth_service.dart';
import 'package:sidik_calibration/services/standard_service.dart';
import 'package:sidik_calibration/services/token_storage.dart';

/// Muat ulang konfigurasi lab di app (versi, 503 fitur_dimatikan, 401 global).
void main() {
  group('PemantauKonfigurasi', () {
    late DateTime sekarang;
    late List<String?> versiDariServer; // antrean jawaban
    late String? tersimpan;
    late int berubah;
    late int tarik;
    late bool masuk;

    PemantauKonfigurasi buat() => PemantauKonfigurasi(
      sudahMasuk: () => masuk,
      ambilIzin: ({required bool segar}) async {
        tarik++;
        final v = versiDariServer.removeAt(0);
        return Izin(role: null, boleh: const {}, konfigurasiVersi: v);
      },
      bacaTersimpan: () async => tersimpan,
      tulisTersimpan: (v) async => tersimpan = v,
      setelahBerubah: () => berubah++,
      jam: () => sekarang,
    );

    setUp(() {
      sekarang = DateTime(2026, 12, 8, 10);
      versiDariServer = [];
      tersimpan = null;
      berubah = 0;
      tarik = 0;
      masuk = true;
    });

    test(
      'pertama kali = garis dasar: disimpan, tidak membuang apa pun',
      () async {
        versiDariServer = ['v1'];
        await buat().periksa();
        expect(berubah, 0);
        expect(tersimpan, 'v1');
      },
    );

    test('versi berubah -> invalidate; sama -> tidak', () async {
      tersimpan = 'v1';
      versiDariServer = ['v1', 'v2', 'v2'];
      final p = buat();

      await p.periksa();
      expect(berubah, 0, reason: 'sama dengan simpanan');

      sekarang = sekarang.add(const Duration(seconds: 31));
      await p.periksa();
      expect(berubah, 1);
      expect(tersimpan, 'v2');

      sekarang = sekarang.add(const Duration(seconds: 31));
      await p.periksa();
      expect(berubah, 1, reason: 'v2 sama v2');
    });

    test(
      'versi null (server lama): tidak crash, tidak invalidate, jeda 60 dtk',
      () async {
        tersimpan = 'v1';
        versiDariServer = [null, null, null];
        final p = buat();

        await p.periksa();
        expect(tarik, 1);
        expect(berubah, 0);

        sekarang = sekarang.add(const Duration(seconds: 40));
        await p.periksa();
        expect(tarik, 1, reason: 'masih dalam 60 detik');

        sekarang = sekarang.add(const Duration(seconds: 21));
        await p.periksa();
        expect(tarik, 2);
        expect(berubah, 0);
        expect(tersimpan, 'v1', reason: 'null tidak menimpa versi tersimpan');
      },
    );

    test('debounce 30 detik bila versi dikenal', () async {
      versiDariServer = ['v1', 'v1'];
      final p = buat();
      await p.periksa();
      sekarang = sekarang.add(const Duration(seconds: 29));
      await p.periksa();
      expect(tarik, 1);
      sekarang = sekarang.add(const Duration(seconds: 2));
      await p.periksa();
      expect(tarik, 2);
    });

    test(
      'paksa melewati jeda (app kembali ke depan), tanpa login tetap tidak',
      () async {
        versiDariServer = ['v1', 'v2', 'v3'];
        final p = buat();
        await p.periksa();
        await p.periksa();
        expect(tarik, 1, reason: 'tanpa paksa: masih dalam 30 detik');

        await p.periksa(paksa: true);
        expect(tarik, 2);
        expect(berubah, 1, reason: 'v1 -> v2 langsung terdeteksi');

        masuk = false;
        await p.periksa(paksa: true);
        expect(tarik, 2);
      },
    );

    test('belum login: tidak memanggil server', () async {
      masuk = false;
      await buat().periksa();
      expect(tarik, 0);
    });

    test('galat tarik izin ditelan', () async {
      final p = PemantauKonfigurasi(
        sudahMasuk: () => true,
        ambilIzin: ({required bool segar}) async => throw Exception('x'),
        bacaTersimpan: () async => null,
        tulisTersimpan: (_) async {},
        setelahBerubah: () => berubah++,
      );
      await p.periksa();
      expect(berubah, 0);
    });
  });

  group('Izin.konfigurasiVersi', () {
    test('dibaca bila ada, null bila tidak', () {
      expect(
        Izin.fromJson({
          'role': 'admin',
          'konfigurasi_versi': 'abc',
        }).konfigurasiVersi,
        'abc',
      );
      expect(Izin.fromJson({'role': 'admin'}).konfigurasiVersi, isNull);
    });
  });

  group('ApiClient.pengamatGagal', () {
    ApiClient klien(int status, String body, List<List<Object?>> catatan) =>
        ApiClient(
          baseUrl: 'http://x/api',
          client: MockClient((_) async => http.Response(body, status)),
          pengamatGagal: (s, j, b, t) => catatan.add([s, j, b['kode'], t]),
        );

    test('503 fitur_dimatikan dilaporkan, exception tetap dilempar', () async {
      final catatan = <List<Object?>>[];
      final c = klien(
        503,
        jsonEncode({'message': 'mati', 'kode': 'fitur_dimatikan'}),
        catatan,
      );
      await expectLater(
        c.post('/worksheet-scans/1/ocr-awan', token: 't1'),
        throwsA(isA<ApiException>()),
      );
      expect(catatan.single, [
        503,
        '/worksheet-scans/1/ocr-awan',
        'fitur_dimatikan',
        't1',
      ]);
    });

    test('401 membawa token yang dipakai; login tanpa token', () async {
      final catatan = <List<Object?>>[];
      final c = klien(401, '{}', catatan);
      await expectLater(
        c.get('/me', token: 'tok'),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        c.post('/login', body: {'a': 1}),
        throwsA(isA<ApiException>()),
      );
      expect(catatan[0][3], 'tok');
      expect(catatan[1][3], isNull);
    });

    test('GET 503 fitur_dimatikan tidak diulang; 503 lain diulang', () async {
      var panggilan = 0;
      final catatan = <List<Object?>>[];
      final mati = ApiClient(
        baseUrl: 'http://x/api',
        client: MockClient((_) async {
          panggilan++;
          return http.Response('{"kode":"fitur_dimatikan"}', 503);
        }),
        pengamatGagal: (s, j, b, t) => catatan.add([s, j, b['kode'], t]),
      );
      await expectLater(
        mati.get('/x', token: 't'),
        throwsA(isA<ApiException>()),
      );
      expect(panggilan, 1);
      expect(catatan, hasLength(1));

      var lain = 0;
      final tidur = ApiClient(
        baseUrl: 'http://x/api',
        client: MockClient((_) async {
          lain++;
          return lain == 1
              ? http.Response('{"message":"tidur"}', 503)
              : http.Response('{}', 200);
        }),
      );
      await tidur.get('/x', token: 't');
      expect(lain, 2);
    });

    test('2xx tidak memicu pengamat; pengamat yang melempar ditelan', () async {
      final catatan = <List<Object?>>[];
      await klien(200, '{}', catatan).get('/x', token: 't');
      expect(catatan, isEmpty);

      final c = ApiClient(
        baseUrl: 'http://x/api',
        client: MockClient((_) async => http.Response('{}', 401)),
        pengamatGagal: (_, _, _, _) => throw StateError('boom'),
      );
      await expectLater(c.get('/x', token: 't'), throwsA(isA<ApiException>()));
    });
  });

  group('Standar dari Studio sampai ke app tanpa update', () {
    late InMemoryTokenStorage storage;
    late _IzinVersi izin;
    late _StandarHitung standar;

    ProviderContainer wadah() {
      final c = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authServiceProvider.overrideWithValue(
            MockAuthService(jeda: Duration.zero),
          ),
          simpananDrafLokalProvider.overrideWithValue(
            SimpananDrafLokalMemori(),
          ),
          izinServiceProvider.overrideWithValue(izin),
          standardServiceProvider.overrideWithValue(standar),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storage = InMemoryTokenStorage();
      izin = _IzinVersi('v1');
      standar = _StandarHitung();
    });

    Future<ProviderContainer> masuk() async {
      final c = wadah();
      await c.read(authProvider.future);
      await c
          .read(authProvider.notifier)
          .login(identifier: 'superadmin@pt-sidik.com', password: 'rahasia123');
      return c;
    }

    test(
      'versi konfigurasi berubah -> daftar standar ditarik ulang dan memuat standar baru',
      () async {
        final c = await masuk();
        final pemantau = c.read(pemantauKonfigurasiProvider);

        expect((await c.read(standardListProvider.future)).map((s) => s.nama), [
          'Standar lama',
        ]);
        await pemantau.periksa(); // garis dasar v1
        expect(standar.tarik, 1, reason: 'garis dasar tidak membuang apa pun');

        // Studio: standar diganti. Server menaikkan konfigurasi_versi.
        standar.data = [_standar(2, 'Standar baru')];
        izin.versi = 'v2';

        // Aplikasi kembali ke depan tepat setelah pemeriksaan sebelumnya:
        // paksa melewati jeda 30 detik.
        await pemantau.periksa(paksa: true);

        expect((await c.read(standardListProvider.future)).map((s) => s.nama), [
          'Standar baru',
        ]);
        expect(standar.tarik, 2);
      },
    );

    test('versi sama -> tidak menarik ulang (hemat server)', () async {
      final c = await masuk();
      final pemantau = c.read(pemantauKonfigurasiProvider);
      await c.read(standardListProvider.future);
      await pemantau.periksa();
      await pemantau.periksa(paksa: true);
      await c.read(standardListProvider.future);
      expect(standar.tarik, 1);
    });
  });

  group('PenangkapGagalApi', () {
    late InMemoryTokenStorage storage;
    late SimpananDrafLokalMemori draf;
    late int tarikIzin;

    ProviderContainer wadah() {
      final c = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authServiceProvider.overrideWithValue(
            MockAuthService(jeda: Duration.zero),
          ),
          simpananDrafLokalProvider.overrideWithValue(draf),
          izinServiceProvider.overrideWithValue(_IzinHitung(() => tarikIzin++)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      storage = InMemoryTokenStorage();
      draf = SimpananDrafLokalMemori();
      tarikIzin = 0;
    });

    Future<ProviderContainer> masuk() async {
      final c = wadah();
      await c.read(authProvider.future);
      await c
          .read(authProvider.notifier)
          .login(identifier: 'superadmin@pt-sidik.com', password: 'rahasia123');
      expect(c.read(authProvider).value, isNotNull);
      return c;
    }

    test(
      '503 fitur_dimatikan -> izin ditarik ulang (disatukan 5 dtk)',
      () async {
        final c = await masuk();
        await c.read(izinProvider.future);
        final awal = tarikIzin;

        final p = c.read(penangkapGagalApiProvider);
        p.tangani(503, '/x', {'kode': 'fitur_dimatikan'}, 't');
        p.tangani(503, '/x', {'kode': 'fitur_dimatikan'}, 't');
        await c.read(izinProvider.future);
        expect(tarikIzin, awal + 1);

        // 503 tanpa kode fitur_dimatikan (server tidur) tidak menyentuh izin.
        p.tangani(503, '/x', {'message': 'tidur'}, 't');
        await c.read(izinProvider.future);
        expect(tarikIzin, awal + 1);
      },
    );

    test(
      '401 bertoken yang berlaku -> sesi bersih, draf tidak dihapus',
      () async {
        final c = await masuk();
        final token = await storage.read();
        expect(token, isNotNull);

        final uid = c.read(authProvider).value!.id;
        await draf.simpan(_drafContoh(uid));

        c
            .read(penangkapGagalApiProvider)
            .tangani(401, '/calibrations', {}, token);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(c.read(authProvider).value, isNull);
        expect(await storage.read(), isNull);
        expect(await draf.daftar(uid), hasLength(1), reason: 'draf tetap ada');
      },
    );

    test(
      '401 dari /login, tanpa token, atau token lama -> diabaikan',
      () async {
        final c = await masuk();
        final token = await storage.read();
        final p = c.read(penangkapGagalApiProvider);

        p.tangani(401, '/login', {}, token);
        p.tangani(401, '/calibrations', {}, null);
        p.tangani(401, '/calibrations', {}, 'token-sesi-lama');
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(c.read(authProvider).value, isNotNull);
        expect(await storage.read(), token);
      },
    );

    test(
      '401: isian kotor tersimpan ke draf, ada lagi setelah login ulang',
      () async {
        final c = await masuk();
        final uid = c.read(authProvider).value!.id;
        final token = await storage.read();

        // Penjaga sungguhan; isian belum tersimpan (autosave belum jalan).
        final penjaga = PenjagaDrafLokal(
          simpanan: draf,
          userId: uid,
          profil: 'autoclave',
          keadaan: () => (
            isian: {'suhu': '121,3'},
            adaIsian: true,
            sesiId: null,
            clientRequestId: 'cr-kotor',
            equipmentId: 7,
            pengulangan: null,
            judul: 'Autoclave',
            matriks: false,
          ),
        )..aktif = true;

        // Meniru layar lembar kerja: saat auth jadi null (AuthGate mengganti
        // layar) ia di-dispose dan memanggil simpanSekarang() tanpa token.
        c.listen(authProvider, (_, baru) {
          if (baru.value == null) unawaited(penjaga.simpanSekarang());
        });
        expect(await draf.daftar(uid), isEmpty);

        c
            .read(penangkapGagalApiProvider)
            .tangani(401, '/calibrations', {}, token);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(c.read(authProvider).value, isNull);
        expect(await draf.daftar(uid), hasLength(1));

        await c
            .read(authProvider.notifier)
            .login(
              identifier: 'superadmin@pt-sidik.com',
              password: 'rahasia123',
            );
        final sesudah = await draf.daftar(c.read(authProvider).value!.id);
        expect(sesudah.single.isian['suhu'], '121,3');
        expect(sesudah.single.clientRequestId, 'cr-kotor');
      },
    );

    test('401 berulang tidak membuat loop', () async {
      final c = await masuk();
      final token = await storage.read();
      final p = c.read(penangkapGagalApiProvider);

      p.tangani(401, '/a', {}, token);
      p.tangani(401, '/b', {}, token);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      p.tangani(401, '/c', {}, token); // sesudah keluar: storage kosong

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(c.read(authProvider).value, isNull);
    });
  });
}

Standard _standar(int id, String nama) => Standard(
  id: id,
  nama: nama,
  merk: 'Merk',
  serialNumber: 'SN-$id',
  masihBerlaku: true,
  ketidakpastian: 0.1,
  satuanKetidakpastian: 'mm',
  faktorCakupan: 2,
);

class _IzinVersi implements IzinService {
  _IzinVersi(this.versi);
  String versi;
  @override
  Future<Izin> ambil(String token) async =>
      Izin(role: null, boleh: const {}, konfigurasiVersi: versi);
}

class _StandarHitung implements StandardService {
  int tarik = 0;
  List<Standard> data = [_standar(1, 'Standar lama')];
  @override
  Future<List<Standard>> daftar(String token) async {
    tarik++;
    return List.of(data);
  }

  @override
  Future<Standard> simpan(String token, Standard data) =>
      throw UnimplementedError();
  @override
  Future<Standard> ubah(String token, Standard data) =>
      throw UnimplementedError();
  @override
  Future<void> hapus(String token, int id) => throw UnimplementedError();
}

class _IzinHitung implements IzinService {
  _IzinHitung(this.hitung);
  final void Function() hitung;
  @override
  Future<Izin> ambil(String token) async {
    hitung();
    return Izin.kosong;
  }
}

DrafLokal _drafContoh(int userId) => DrafLokal(
  userId: userId,
  clientRequestId: 'cr-1',
  profil: 'autoclave',
  disimpanPada: DateTime(2026, 12, 8),
  isian: const {'a': 1},
);
