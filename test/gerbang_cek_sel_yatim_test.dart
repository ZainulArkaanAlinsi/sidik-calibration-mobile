import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart'
    show contohBentukLembarKerja;

/// Sel foto yatim (titik petanya sudah tidak ada) tidak boleh hilang diam-diam
/// dari gerbang: tetap "perlu dicek" sampai dikonfirmasi, dan ikut `perlu_cek`.
void main() {
  LembarKerjaState isianBaru() => LembarKerjaState(
    bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
    clientRequestId: 'uji-sel-yatim',
  );

  test('sel foto tanpa titik peta: terdaftar, menahan, bisa dikonfirmasi', () {
    final s = isianBaru();
    const kunci = '99.0|sesudah_adjustment|pembacaan|0';
    s.selKamera.add(kunci);

    final daftar = s.daftarSelCek();
    expect(daftar, hasLength(1));
    expect(daftar.single.kunci, 'tabel|$kunci');
    expect(daftar.single.status, StatusCekSel.perluCek);
    expect(s.jumlahPerluCek, 1);
    expect(s.ringkasanCekBacaan()!['perlu_cek'], ['tabel|$kunci']);

    expect(s.konfirmasiSelCek('tabel|$kunci'), isTrue);
    expect(s.jumlahPerluCek, 0);
    expect(s.ringkasanCekBacaan()!['sudah_dicek'], ['tabel|$kunci']);
  });

  test('kunci rusak tidak dibuang diam-diam dan tidak membuat layar jatuh', () {
    final s = isianBaru();
    s.selKamera.add('rusak');

    expect(s.daftarSelCek(), hasLength(1));
    expect(s.jumlahPerluCek, 1);
    expect(s.konfirmasiSelCek('tabel|rusak'), isTrue);
    expect(s.jumlahPerluCek, 0);
  });
}
