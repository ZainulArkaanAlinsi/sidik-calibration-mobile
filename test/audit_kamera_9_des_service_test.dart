import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sidik_calibration/services/api_client.dart';
import 'package:sidik_calibration/services/photo_source.dart';
import 'package:sidik_calibration/services/pindai_lembar_awan_service.dart';

/// Audit kamera 9 Des 2026: dua cacat pada lapisan layanan, dengan fixture
/// sintetis (tanpa jaringan, tanpa foto nyata).
void main() {
  group('petunjuk_alat <= 120 karakter (kontrak server)', () {
    Future<String?> kirim(String? petunjuk) async {
      String? diterima;
      final klien = MockClient.streaming((req, body) async {
        final isi = utf8.decode(await body.expand((e) => e).toList());
        final m = RegExp(
          r'name="petunjuk_alat"\r\n\r\n(.*?)\r\n--',
          dotAll: true,
        ).firstMatch(isi);
        diterima = m?.group(1);

        return http.StreamedResponse(
          Stream.value(
            utf8.encode(
              jsonEncode({
                'data': {'nama_alat': 'BATH', 'tabel': <Object>[]},
              }),
            ),
          ),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final svc = ApiPindaiLembarAwanService(
        ApiClient(client: klien, baseUrl: 'http://uji'),
      );
      await svc.baca(
        'tok',
        jpeg: Uint8List.fromList([1, 2, 3]),
        petunjukAlat: petunjuk,
      );

      return diterima;
    }

    test('petunjuk panjang dipotong, bukan membuat server 422', () async {
      final terkirim = await kirim('A' * 300);
      expect(terkirim, isNotNull);
      expect(terkirim!.length, lessThanOrEqualTo(batasPetunjukAlat));
      expect(terkirim, 'A' * batasPetunjukAlat);
    });

    test('petunjuk pendek tidak diubah; kosong tidak dikirim', () async {
      expect(await kirim('BATH'), 'BATH');
      expect(await kirim('  '), isNull);
      expect(await kirim(null), isNull);
    });
  });

  group(
    'BerkasSumberFoto (desktop) tidak menyerahkan berkas milik teknisi',
    () {
      late Directory dir;
      late File asli;
      setUp(() {
        dir = Directory.systemTemp.createTempSync('audit-kamera');
        asli = File('${dir.path}${Platform.pathSeparator}foto lembar.jpg')
          ..writeAsBytesSync([9, 8, 7]);
      });
      tearDown(() => dir.deleteSync(recursive: true));

      test(
        'yang dikembalikan salinan; menghapusnya tidak menghapus aslinya',
        () async {
          final tujuan = Directory(
            '${dir.path}${Platform.pathSeparator}sementara',
          )..createSync();
          final sumber = BerkasSumberFoto(
            pilihBerkas: () async => asli.path,
            folderSementara: tujuan,
          );

          final hasil = await sumber.ambil();

          expect(hasil, isNotNull);
          expect(hasil!.path, isNot(asli.path));
          expect(hasil.parent.path, tujuan.path);
          expect(await hasil.readAsBytes(), [9, 8, 7]);

          // Perilaku alur pindai: berkas dihapus begitu byte-nya terbaca.
          await hasil.delete();
          expect(
            asli.existsSync(),
            isTrue,
            reason: 'berkas teknisi harus utuh',
          );
          expect(await asli.readAsBytes(), [9, 8, 7]);
        },
      );

      test('dialog dibatalkan = null, tidak ada salinan', () async {
        final tujuan = Directory('${dir.path}${Platform.pathSeparator}s2')
          ..createSync();
        final sumber = BerkasSumberFoto(
          pilihBerkas: () async => null,
          folderSementara: tujuan,
        );

        expect(await sumber.ambil(), isNull);
        expect(tujuan.listSync(), isEmpty);
      });
    },
  );
}
