import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/screens/calibration/galat_sel_foto.dart';
import 'package:sidik_calibration/services/auth_service.dart';

void main() {
  ApiException galat(int status, Map<String, dynamic> body) =>
      ApiException('x', status: status, body: body);

  test('422 sel_foto_belum_dicek memakai jumlah dari server', () {
    final e = galat(422, {
      'kode': kodeSelFotoBelumDicek,
      'jumlah': 3,
      'sel': [
        {'kunci': 'a'},
      ],
    });
    expect(jumlahSelFotoDitahanServer(e), 3);
  });

  test('jumlah tak terbaca jatuh ke panjang daftar sel, minimal 1', () {
    expect(
      jumlahSelFotoDitahanServer(
        galat(422, {
          'kode': kodeSelFotoBelumDicek,
          'sel': [
            {'kunci': 'a'},
            {'kunci': 'b'},
          ],
        }),
      ),
      2,
    );
    expect(
      jumlahSelFotoDitahanServer(galat(422, {'kode': kodeSelFotoBelumDicek})),
      1,
    );
  });

  test('galat lain tidak dikenali', () {
    expect(jumlahSelFotoDitahanServer(null), isNull);
    expect(jumlahSelFotoDitahanServer(Exception('x')), isNull);
    expect(
      jumlahSelFotoDitahanServer(galat(500, {'kode': kodeSelFotoBelumDicek})),
      isNull,
    );
    expect(jumlahSelFotoDitahanServer(galat(422, {'kode': 'lain'})), isNull);
    expect(jumlahSelFotoDitahanServer(galat(422, {'errors': {}})), isNull);
  });
}
