import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/semantik_awan.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/pindai/tambahan_foto_isian.dart';
import 'package:sidik_calibration/services/identitas_kertas.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart'
    show contohBentukLembarKerja;

LembarKerjaState _isian() => LembarKerjaState(
  bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
  clientRequestId: 'uuid-uji',
  tanggalKalibrasiAwal: DateTime(2026, 11, 15),
);

void main() {
  ujiCentangPilihan();
  group('terapkanCentangAwan', () {
    test('perlu-cek centang foto bertahan lewat salinan lokal (draf)', () {
      final i = _isian();
      i.terapkanCentangAwan(const [
        CentangAwan(label: '1. pH Buffer Solutions 4', dicentang: true),
      ]);
      final kunci = i
          .daftarSelCek()
          .where((c) => c.kunci.startsWith('isian|standar|'))
          .map((c) => c.kunci)
          .toList();
      expect(kunci, isNotEmpty);

      final salinan = i.salinanLokal();
      final b = _isian();
      b.pulihkanSalinanLokal(salinan);

      final sesudah = b
          .daftarSelCek()
          .where((c) => c.kunci.startsWith('isian|standar|'))
          .toList();
      expect(sesudah.map((c) => c.kunci), kunci);
      expect(sesudah.every((c) => c.status == StatusCekSel.perluCek), isTrue);
    });

    test('mencentang hanya kotak jelas (tanpa ragu) yang cocok satu baris', () {
      final i = _isian();

      final n = i.terapkanCentangAwan(const [
        CentangAwan(label: '1. pH Buffer Solutions 4', dicentang: true),
        CentangAwan(label: '2. pH Buffer Solutions 7', dicentang: false),
        CentangAwan(
          label: '3. pH Buffer Solutions 10',
          dicentang: true,
          ragu: true,
        ),
        CentangAwan(label: '4. RTD Sensor/SH1/20', dicentang: true),
      ]);

      expect(n, 2);
      expect(i.usage(2).dipakai, isTrue);
      expect(i.usage(3).dipakai, isFalse, reason: 'kotak kosong');
      expect(i.usage(4).dipakai, isFalse, reason: 'ragu tidak pernah centang');
      expect(i.usage(6).dipakai, isTrue);

      // Centang dari foto WAJIB dicek teknisi (menentukan sertifikat).
      final perlu = i
          .daftarSelCek()
          .where((c) => c.kunci.startsWith('isian|standar|'))
          .toList();
      expect(
        perlu.map((c) => c.kunci),
        unorderedEquals(['isian|standar|2', 'isian|standar|6']),
      );
      expect(perlu.every((c) => c.status == StatusCekSel.perluCek), isTrue);
      expect(i.jumlahPerluCek, greaterThanOrEqualTo(2));

      // Konfirmasi eksplisit satu per satu; melepas centang = tak perlu dicek.
      expect(i.konfirmasiSelCek('isian|standar|2'), isTrue);
      i.usage(6).dipakai = false;
      expect(
        i.daftarSelCek().where((c) => c.kunci.startsWith('isian|standar|')),
        isNotEmpty,
      );
      expect(
        i
            .daftarSelCek()
            .where((c) => c.kunci.startsWith('isian|standar|'))
            .every((c) => c.status == StatusCekSel.sudahDicek),
        isTrue,
      );
    });

    test(
      'baris tanpa standard_id dan label ambigu tidak mencentang apa pun',
      () {
        final i = _isian();

        final n = i.terapkanCentangAwan(const [
          CentangAwan(label: 'Victor 14+/992613877', dicentang: true),
          CentangAwan(label: 'pH Buffer Solutions', dicentang: true),
          CentangAwan(label: 'Barang lain', dicentang: true),
        ]);

        expect(n, 0);
        expect(i.adaIsianDariFoto, isFalse);
      },
    );
  });

  group('terapkanBidangAwan', () {
    test(
      'rentang dari label diisi hanya bila tepat satu kotak, tak menimpa',
      () {
        final i = _isian();
        final kodeRentang = [
          for (final k in i.teks.keys)
            if (k.toLowerCase().contains('rentang') ||
                k.toLowerCase().contains('range'))
              k,
        ];
        final n = i.terapkanBidangAwan(
          const BacaanLembarAwan(
            identitas: [IdentitasAwan(label: 'Range', nilai: '0-14 pH')],
          ),
        );

        if (kodeRentang.length == 1) {
          expect(n, 1);
          expect(i.teks[kodeRentang.single]!.text, '0-14 pH');
          expect(i.isianDariFoto, contains(kodeRentang.single));
        } else {
          expect(
            n,
            0,
            reason: 'nol atau lebih dari satu kotak = tidak ditebak',
          );
        }
      },
    );

    test('bidang semantik mengisi kotak kosong, ketikan teknisi tetap', () {
      final i = _isian();
      i.teks['alat_merk']!.text = 'Ketikan';

      final n = i.terapkanBidangAwan(
        const BacaanLembarAwan(
          semantik: SemantikAwan(
            bidang: {
              'alat_merk': BuktiAwan(
                rawText: 'Timpa',
                nilai: 'Timpa',
                status: 'terbaca',
              ),
              'alat_model': BuktiAwan(
                rawText: 'HI-5221',
                nilai: 'HI-5221',
                status: 'terbaca',
                ragu: true,
              ),
              'alat_serial_number': BuktiAwan(status: 'kosong'),
            },
          ),
        ),
      );

      expect(n, 1);
      expect(i.teks['alat_merk']!.text, 'Ketikan');
      expect(i.teks['alat_model']!.text, 'HI-5221');
      expect(i.teks['alat_serial_number']!.text, isEmpty);
    });
  });

  group('identitasDariLabel', () {
    test('"Name" kedua (pemilik) tidak hilang ke nama alat', () {
      final id = identitasDariLabel(const [
        (label: '1. Name', nilai: 'pH Meter'),
        (label: '2. Merk', nilai: 'Mettler'),
        (label: '1. Name', nilai: 'PT Contoh Tbk'),
        (label: '2. Address', nilai: 'Jl. Contoh 1'),
      ], sekarang: DateTime(2026, 12, 10));

      expect(id.namaAlat, 'pH Meter');
      expect(id.pemilik, 'PT Contoh Tbk');
      expect(id.alamat, 'Jl. Contoh 1');
    });
  });
}

/// Centang PILIHAN (Location Inlab/Insitu): laporan pemilik 11 Des 2026,
/// kotak centang kertas tidak mengisi kolom pilihan lembar.
void ujiCentangPilihan() {
  LembarKerjaState dengan() {
    final json = contohBentukLembarKerja();
    final bagian = (json['bagian'] as List).first as Map<String, dynamic>;
    (bagian['field'] as List).add({
      'kode': 'lokasi_uji',
      'label': 'Lokasi',
      'tipe': 'pilihan',
      'pilihan': [
        {'nilai': 'inlab', 'label': 'Inlab'},
        {'nilai': 'insitu', 'label': 'Insitu'},
      ],
    });
    return LembarKerjaState(
      bentuk: LembarKerja.fromJson(json),
      clientRequestId: 'uuid-uji',
      tanggalKalibrasiAwal: DateTime(2026, 11, 15),
    );
  }

  group('terapkanCentangPilihanAwan', () {
    test('kotak Insitu tercentang jelas mengisi kolom pilihan kosong', () {
      final i = dengan();
      final n = i.terapkanCentangPilihanAwan(const [
        CentangAwan(label: 'Inlab', dicentang: false),
        CentangAwan(label: 'Insitu', dicentang: true),
      ]);
      expect(n, greaterThanOrEqualTo(1));
      expect(i.teks['lokasi_uji']!.text, 'insitu');
      expect(i.isianDariFoto, contains('lokasi_uji'));
    });

    test('kata lain di label tidak cocok: "Buffer 1" tidak mengisi "TH-1"', () {
      final json = contohBentukLembarKerja();
      final bagian = (json['bagian'] as List).first as Map<String, dynamic>;
      (bagian['field'] as List).add({
        'kode': 'th_uji',
        'label': 'Thermohygro',
        'tipe': 'pilihan',
        'pilihan': [
          {'nilai': 'th1', 'label': 'TH-1', 'grup': 'Inlab'},
          {'nilai': 'th2', 'label': 'TH-2', 'grup': 'Inlab'},
        ],
      });
      LembarKerjaState baru() => LembarKerjaState(
        bentuk: LembarKerja.fromJson(json),
        clientRequestId: 'uuid-uji',
        tanggalKalibrasiAwal: DateTime(2026, 11, 15),
      );

      final a = baru()
        ..terapkanCentangPilihanAwan(const [
          CentangAwan(label: 'Buffer 1', dicentang: true),
        ]);
      expect(a.teks['th_uji']!.text, isEmpty);

      // Tanda tidak jelas ("~" = ragu) tidak mengisi apa pun.
      final b = baru()
        ..terapkanCentangPilihanAwan(const [
          CentangAwan(label: 'TH-1', dicentang: null, ragu: true),
        ]);
      expect(b.teks['th_uji']!.text, isEmpty);

      // Label persis (atau grup + label) mengisi.
      final c = baru()
        ..terapkanCentangPilihanAwan(const [
          CentangAwan(label: 'Inlab TH-2', dicentang: true),
        ]);
      expect(c.teks['th_uji']!.text, 'th2');
    });

    test(
      'ragu, dua pilihan tercentang, atau kolom terisi = tidak disentuh',
      () {
        final a = dengan();
        a.terapkanCentangPilihanAwan(const [
          CentangAwan(label: 'Insitu', dicentang: true, ragu: true),
        ]);
        expect(a.teks['lokasi_uji']!.text, isEmpty);
        final b = dengan();
        b.terapkanCentangPilihanAwan(const [
          CentangAwan(label: 'Inlab', dicentang: true),
          CentangAwan(label: 'Insitu', dicentang: true),
        ]);
        expect(b.teks['lokasi_uji']!.text, isEmpty);
        final c = dengan()..teks['lokasi_uji']!.text = 'inlab';
        c.terapkanCentangPilihanAwan(const [
          CentangAwan(label: 'Insitu', dicentang: true),
        ]);
        expect(c.teks['lokasi_uji']!.text, 'inlab');
      },
    );
  });
}
