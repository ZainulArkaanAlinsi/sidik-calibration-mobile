import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sidik_calibration/services/pindai_lembar_awan_service.dart';

void main() {
  for (final o in [1, 6]) {
    test('unggahan awan tanpa EXIF GPS/Make (orientasi $o)', () {
      final a = img.Image(width: 300, height: 200);
      a.exif.imageIfd.orientation = o;
      a.exif.imageIfd.make = 'MerkHP';
      a.exif.gpsIfd[0x0002] = img.IfdValueAscii('N');
      final jpeg = img.encodeJpg(a);
      final masuk = img.decodeJpg(jpeg)!;
      expect(masuk.exif.gpsIfd.containsKey(0x0002), isTrue);
      expect(masuk.exif.imageIfd.hasMake, isTrue);

      final keluar = img.decodeJpg(kecilkanFotoAwan(jpeg))!;
      expect(keluar.exif.gpsIfd.containsKey(0x0002), isFalse);
      expect(keluar.exif.imageIfd.hasMake, isFalse);
      expect(keluar.exif.imageIfd.hasOrientation, isFalse);
      // Orientasi sudah dipanggang: 6 = putar 90 derajat, ukuran tertukar.
      expect((keluar.width, keluar.height), o == 6 ? (200, 300) : (300, 200));
    });
  }
}
