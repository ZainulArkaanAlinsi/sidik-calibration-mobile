// Akun mandiri lab (kontrak 5 Des 2026): daftar akun baru, login 403
// `akun_menunggu_persetujuan`, lupa sandi dua langkah (forgot + reset dengan
// token), dan layar admin "Akun menunggu". Semua lewat HTTP tiruan
// (`MockClient`) dengan bentuk persis kontrak — tanpa server, tanpa emulator.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sidik_calibration/app.dart';
import 'package:sidik_calibration/core/navigasi_global.dart';
import 'package:sidik_calibration/l10n/app_localizations.dart';
import 'package:sidik_calibration/providers/akun_menunggu_provider.dart';
import 'package:sidik_calibration/providers/auth_provider.dart';
import 'package:sidik_calibration/providers/master_data_provider.dart';
import 'package:sidik_calibration/screens/auth/atur_sandi_baru_screen.dart';
import 'package:sidik_calibration/screens/auth/daftar_akun_screen.dart';
import 'package:sidik_calibration/screens/settings/akun_menunggu_screen.dart';
import 'package:sidik_calibration/services/akun_menunggu_service.dart';
import 'package:sidik_calibration/services/api_auth_service.dart';
import 'package:sidik_calibration/services/api_client.dart';
import 'package:sidik_calibration/services/auth_service.dart';
import 'package:sidik_calibration/services/customer_service.dart';
import 'package:sidik_calibration/services/token_storage.dart';
import 'package:sidik_calibration/widgets/biru_awan/isian_sidik.dart';

import 'support/lewati_onboarding.dart';

const _base = 'http://10.0.2.2:8000/api';

http.Response _json(int status, Object isi) => http.Response(
  jsonEncode(isi),
  status,
  headers: {'content-type': 'application/json'},
);

/// Server tiruan: mencatat permintaan, jawaban per `METHOD path`.
class _Server {
  _Server(this.jawab);

  final http.Response Function(http.Request r) jawab;
  final permintaan = <http.Request>[];

  late final klien = MockClient((r) async {
    permintaan.add(r);
    return jawab(r);
  });

  ApiClient get api => ApiClient(client: klien, baseUrl: _base);

  http.Request satu(String method, String path) => permintaan.singleWhere(
    (r) => r.method == method && r.url.path == '/api$path',
  );
}

final _admin = {
  'id': 1,
  'nama': 'Budi Santoso',
  'email': 'admin@pt-sidik.com',
  'employee_id': 'SDK-0001',
  'role': 'admin',
  'status': 'aktif',
  'organization_id': 1,
};

Widget _aplikasi(_Server s, {String? token}) => ProviderScope(
  overrides: [
    lewatiOnboarding,
    tokenStorageProvider.overrideWithValue(InMemoryTokenStorage(token)),
    authServiceProvider.overrideWithValue(ApiAuthService(s.api)),
  ],
  child: const SidikApp(),
);

Future<void> _ketukTeks(WidgetTester tester, String teks) async {
  final f = find.text(teks);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _isi(WidgetTester tester, String label, String nilai) async {
  final f = find.descendant(
    of: find.byWidgetPredicate((w) => w is IsianSidik && w.label == label),
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(f);
  await tester.enterText(f, nilai);
}

void main() {
  group('TautanReset', () {
    test('link utuh dari email: token + email', () {
      final t = TautanReset.baca(
        '  sidik://reset-password?token=ab12cd&email=budi%40pt-sidik.com ',
      )!;
      expect(t.token, 'ab12cd');
      expect(t.email, 'budi@pt-sidik.com');
    });

    test('https dan token saja juga diterima; kosong/ngawur ditolak', () {
      expect(
        TautanReset.baca('https://x.test/r?email=a%40b.c&token=zz')!.token,
        'zz',
      );
      expect(TautanReset.baca('f00ba4')!.token, 'f00ba4');
      expect(TautanReset.baca('f00ba4')!.email, isNull);
      expect(TautanReset.baca(''), isNull);
      expect(TautanReset.baca('sidik://reset-password?email=a%40b.c'), isNull);
      expect(TautanReset.baca('dua kata'), isNull);
    });
  });

  group('daftar akun baru', () {
    testWidgets('Login → Daftar → 201 → panel menunggu persetujuan admin', (
      tester,
    ) async {
      final s = _Server(
        (r) => r.url.path == '/api/daftar'
            ? _json(201, {'status': 'menunggu_persetujuan'})
            : _json(404, {}),
      );
      await tester.pumpWidget(_aplikasi(s));
      await tester.pumpAndSettle();

      await _ketukTeks(tester, DaftarAkunScreen.labelTautan);
      expect(find.byType(DaftarAkunScreen), findsOneWidget);

      await _isi(tester, 'Nama lengkap', 'Fajar Nugroho');
      await _isi(tester, 'Email', 'fajar@pt-sidik.com');
      await _isi(tester, 'Sandi', 'rahasia-baru-1');
      await _isi(tester, 'Ulangi sandi', 'rahasia-baru-1');
      await _isi(tester, 'Departemen (opsional)', 'Kalibrasi');
      await _ketukTeks(tester, 'DAFTAR');

      final r = s.satu('POST', '/daftar');
      expect(r.headers['authorization'], isNull);
      expect(jsonDecode(r.body), {
        'name': 'Fajar Nugroho',
        'email': 'fajar@pt-sidik.com',
        'password': 'rahasia-baru-1',
        'password_confirmation': 'rahasia-baru-1',
        'departemen': 'Kalibrasi',
      });
      expect(find.text(DaftarAkunScreen.judulSukses), findsOneWidget);
      expect(find.textContaining('menunggu persetujuan admin'), findsOneWidget);

      await _ketukTeks(tester, 'KEMBALI KE LOGIN');
      expect(find.byType(DaftarAkunScreen), findsNothing);
      expect(find.text('MASUK'), findsOneWidget);
    });

    testWidgets('validasi lokal: tanpa panggilan server', (tester) async {
      final s = _Server((r) => _json(500, {}));
      await tester.pumpWidget(_aplikasi(s));
      await tester.pumpAndSettle();
      await _ketukTeks(tester, DaftarAkunScreen.labelTautan);

      await _isi(tester, 'Email', 'bukan-email');
      await _isi(tester, 'Sandi', 'pendek');
      await _isi(tester, 'Ulangi sandi', 'lain');
      await _ketukTeks(tester, 'DAFTAR');

      expect(find.text('Nama wajib diisi.'), findsOneWidget);
      expect(find.text('Format email nggak valid.'), findsOneWidget);
      expect(find.text('Sandi minimal 8 karakter.'), findsOneWidget);
      expect(find.text('Konfirmasi sandi nggak sama.'), findsOneWidget);
      expect(s.permintaan.where((r) => r.url.path == '/api/daftar'), isEmpty);
    });

    testWidgets('422 server: galat tampil di kolomnya', (tester) async {
      final s = _Server(
        (r) => r.url.path == '/api/daftar'
            ? _json(422, {
                'message': 'Email sudah dipakai.',
                'errors': {
                  'email': ['Email sudah dipakai.'],
                },
              })
            : _json(404, {}),
      );
      await tester.pumpWidget(_aplikasi(s));
      await tester.pumpAndSettle();
      await _ketukTeks(tester, DaftarAkunScreen.labelTautan);
      await _isi(tester, 'Nama lengkap', 'Fajar');
      await _isi(tester, 'Email', 'fajar@pt-sidik.com');
      await _isi(tester, 'Sandi', 'rahasia-baru-1');
      await _isi(tester, 'Ulangi sandi', 'rahasia-baru-1');
      await _ketukTeks(tester, 'DAFTAR');

      expect(find.text('Email sudah dipakai.'), findsOneWidget);
      expect(find.text(DaftarAkunScreen.judulSukses), findsNothing);
    });
  });

  testWidgets('login 403 akun_menunggu_persetujuan: pesan jelas, tanpa token', (
    tester,
  ) async {
    final storage = InMemoryTokenStorage();
    final s = _Server(
      (r) => r.url.path == '/api/login'
          ? _json(403, {
              'kode': 'akun_menunggu_persetujuan',
              'message': 'pending',
            })
          : _json(404, {}),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          lewatiOnboarding,
          tokenStorageProvider.overrideWithValue(storage),
          authServiceProvider.overrideWithValue(ApiAuthService(s.api)),
        ],
        child: const SidikApp(),
      ),
    );
    await tester.pumpAndSettle();
    final kolom = find.byType(TextField);
    await tester.enterText(kolom.at(0), 'fajar@pt-sidik.com');
    await tester.enterText(kolom.at(1), 'rahasia-baru-1');
    await _ketukTeks(tester, 'MASUK');

    expect(find.text(pesanAkunMenungguPersetujuan), findsOneWidget);
    expect(await storage.read(), isNull);
  });

  group('lupa sandi end to end', () {
    testWidgets(
      'forgot → link terkirim → ATUR SANDI BARU → tempel link → reset dengan token',
      (tester) async {
        final s = _Server(
          (r) => switch (r.url.path) {
            '/api/forgot-password' => _json(200, {'message': 'ok'}),
            '/api/reset-password' => _json(200, {'message': 'ok'}),
            _ => _json(404, {}),
          },
        );
        await tester.pumpWidget(_aplikasi(s));
        await tester.pumpAndSettle();

        await _ketukTeks(tester, 'Lupa Password?');
        await tester.enterText(
          find.byType(TextField).first,
          'budi@pt-sidik.com',
        );
        await _ketukTeks(tester, 'KIRIM LINK RESET');
        expect(jsonDecode(s.satu('POST', '/forgot-password').body), {
          'email': 'budi@pt-sidik.com',
        });
        expect(find.text('Link reset terkirim'), findsOneWidget);

        await _ketukTeks(tester, 'ATUR SANDI BARU');
        expect(find.byType(AturSandiBaruScreen), findsOneWidget);

        await _isi(
          tester,
          'Link reset dari email',
          'sidik://reset-password?token=tok64abc&email=budi%40pt-sidik.com',
        );
        await tester.pump();
        await _isi(tester, 'Sandi baru', 'sandi-baru-99');
        await _isi(tester, 'Ulangi sandi baru', 'sandi-baru-99');
        await _ketukTeks(tester, 'SIMPAN SANDI BARU');

        expect(jsonDecode(s.satu('POST', '/reset-password').body), {
          'token': 'tok64abc',
          'email': 'budi@pt-sidik.com',
          'password': 'sandi-baru-99',
          'password_confirmation': 'sandi-baru-99',
        });
        expect(find.text(AturSandiBaruScreen.judulSukses), findsOneWidget);

        await _ketukTeks(tester, 'KE LOGIN');
        expect(find.byType(AturSandiBaruScreen), findsNothing);
        expect(find.text('MASUK'), findsOneWidget);
      },
    );

    testWidgets('token kedaluwarsa (422): pesan server tampil', (tester) async {
      final s = _Server(
        (r) => r.url.path == '/api/reset-password'
            ? _json(422, {
                'message':
                    'Token reset nggak valid atau udah kadaluarsa. Minta link baru ya.',
              })
            : _json(404, {}),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(InMemoryTokenStorage()),
            authServiceProvider.overrideWithValue(ApiAuthService(s.api)),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AturSandiBaruScreen(emailAwal: 'budi@pt-sidik.com'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _isi(tester, 'Link reset dari email', 'tokenlama');
      await _isi(tester, 'Sandi baru', 'sandi-baru-99');
      await _isi(tester, 'Ulangi sandi baru', 'sandi-baru-99');
      await _ketukTeks(tester, 'SIMPAN SANDI BARU');
      expect(find.textContaining('kadaluarsa'), findsOneWidget);
      expect(find.text(AturSandiBaruScreen.judulSukses), findsNothing);
    });
  });

  group('Akun menunggu (admin)', () {
    final akun = [
      {
        'id': 31,
        'name': 'Rina Kartika',
        'email': 'rina@gmail.com',
        'jenis': 'pelanggan',
        'role': 'pelanggan',
        'created_at': '2026-12-05T02:12:00Z',
      },
      {
        'id': 30,
        'name': 'Fajar Nugroho',
        'email': 'fajar@pt-sidik.com',
        'jenis': 'lab',
        'role': 'teknisi',
        'employee_id': 'SDK-0031',
        'departemen': 'Kalibrasi',
        'created_at': '2026-12-05T01:40:00Z',
      },
    ];

    _Server server() => _Server((r) {
      final p = r.url.path;
      if (p == '/api/me') return _json(200, {'data': _admin});
      if (p == '/api/akun-menunggu') {
        final j = r.url.queryParameters['jenis'];
        final isi = akun.where((a) => j == null || a['jenis'] == j).toList();
        return _json(200, {
          'data': isi,
          'meta': {'current_page': 1, 'last_page': 1, 'total': isi.length},
        });
      }
      if (p == '/api/customers') {
        return _json(200, {
          'data': [
            {'id': 3, 'nama': 'PT Contoh Pelanggan'},
            {'id': 4, 'nama': 'CV Lain'},
          ],
        });
      }
      if (p.endsWith('/setujui') || p.endsWith('/tolak')) {
        return _json(200, {'status': 'ok'});
      }
      return _json(404, {});
    });

    Future<void> pasang(WidgetTester tester, _Server s) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tokenStorageProvider.overrideWithValue(
              InMemoryTokenStorage('tok-admin'),
            ),
            authServiceProvider.overrideWithValue(ApiAuthService(s.api)),
            akunMenungguServiceProvider.overrideWithValue(
              ApiAkunMenungguService(s.api),
            ),
            customerServiceProvider.overrideWithValue(
              ApiCustomerService(s.api),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AkunMenungguScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('daftar, saring jenis, cari: query ke server', (tester) async {
      final s = server();
      await pasang(tester, s);
      expect(find.text('Rina Kartika'), findsOneWidget);
      expect(find.text('Fajar Nugroho'), findsOneWidget);
      final awal = s.permintaan.firstWhere(
        (r) => r.url.path == '/api/akun-menunggu',
      );
      expect(awal.headers['authorization'], 'Bearer tok-admin');

      await tester.tap(find.widgetWithText(ChoiceChip, 'Lab'));
      await tester.pumpAndSettle();
      expect(s.permintaan.last.url.queryParameters['jenis'], 'lab');
      expect(find.text('Rina Kartika'), findsNothing);
      expect(find.text('Fajar Nugroho'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'fajar');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(s.permintaan.last.url.queryParameters, {
        'q': 'fajar',
        'jenis': 'lab',
      });
    });

    testWidgets('setujui lab: pilih peran → POST setujui {role}', (
      tester,
    ) async {
      final s = server();
      await pasang(tester, s);
      await tester.tap(find.text('Setujui & pilih peran'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Teknisi'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Setujui'));
      await tester.pumpAndSettle();
      final r = s.satu('POST', '/akun-menunggu/30/setujui');
      expect(jsonDecode(r.body), {'role': 'teknisi'});
      expect(r.headers['authorization'], 'Bearer tok-admin');
    });

    testWidgets('setujui pelanggan: pilih perusahaan → {customer_id}', (
      tester,
    ) async {
      final s = server();
      await pasang(tester, s);
      await tester.tap(find.text('Setujui & pilih perusahaan'));
      await tester.pumpAndSettle();
      // Tombol mati sebelum perusahaan dipilih.
      final setujui = find.widgetWithText(FilledButton, 'Setujui');
      expect(tester.widget<FilledButton>(setujui).onPressed, isNull);
      await tester.tap(find.text('PT Contoh Pelanggan'));
      await tester.pumpAndSettle();
      await tester.tap(setujui);
      await tester.pumpAndSettle();
      expect(jsonDecode(s.satu('POST', '/akun-menunggu/31/setujui').body), {
        'customer_id': 3,
      });
    });

    testWidgets('tolak dengan alasan → POST tolak {alasan}', (tester) async {
      final s = server();
      await pasang(tester, s);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Tolak').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Bukan karyawan',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Tolak'));
      await tester.pumpAndSettle();
      expect(jsonDecode(s.satu('POST', '/akun-menunggu/31/tolak').body), {
        'alasan': 'Bukan karyawan',
      });
    });
  });

  group('tautan push akun baru', () {
    test('tautan_tipe / tujuan dikenali, dengan atau tanpa id', () {
      for (final (tujuan, tipe) in <(String?, Object?)>[
        (null, 'akun_menunggu'),
        (null, 'akun-menunggu'),
        ('akun-menunggu', null),
        ('/akun-menunggu/12', null),
        ('akun_menunggu:12', null),
      ]) {
        expect(
          tautanAkunMenunggu(tujuan, tipe)?.tipe,
          tipeTautanAkunMenunggu,
          reason: '$tujuan $tipe',
        );
      }
      expect(tautanAkunMenunggu('calibration/5', 'calibration'), isNull);
      expect(tautanAkunMenunggu(null, null), isNull);
    });
  });

  test('MockAkunMenungguService menyaring jenis dan kata', () async {
    final m = MockAkunMenungguService();
    final lab = await m.daftar('t', jenis: JenisAkun.lab);
    expect(lab.isi.map((a) => a.jenis).toSet(), {JenisAkun.lab});
    final cari = await m.daftar('t', cari: 'rina');
    expect(cari.isi.single.nama, 'Rina Kartika');
  });
}
