import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/semantik_awan.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/pindai/tambahan_foto_isian.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart'
    show contohBentukLembarKerja;

/// Audit kamera 16 Des 2026, butir 2-4: tanggal dari bacaan, hasil kamera
/// boleh memperbaiki hasil kamera sebelumnya (bukan ketikan teknisi), dan
/// satuan yang cocok di belakang angka.
LembarKerjaState _isian() => LembarKerjaState(
  bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
  clientRequestId: 'uuid-uji',
  tanggalKalibrasiAwal: DateTime(2026, 12, 16),
);

BacaanLembarAwan _bidang(Map<String, BuktiAwan> b) =>
    BacaanLembarAwan(semantik: SemantikAwan(bidang: b));

BuktiAwan _teks(String t, {bool ragu = false}) =>
    BuktiAwan(rawText: t, nilai: t, status: 'terbaca', ragu: ragu);

void main() {
  group('butir 2: tanggal dari bacaan', () {
    test('tanggal valid dan tak ragu mengisi tanggal_terima & kalibrasi', () {
      final i = _isian();
      expect(i.tanggal['tanggal_terima'], isNull);

      final n = i.terapkanBidangAwan(
        _bidang({
          'tanggal_terima': _teks('12/11/2026'),
          'tanggal_kalibrasi': _teks('13-11-2026'),
        }),
      );

      expect(n, 2);
      expect(i.tanggal['tanggal_terima'], DateTime(2026, 11, 12));
      // Bawaan (hari ini) bukan pilihan teknisi: boleh diganti tanggal kertas.
      expect(i.tanggal['tanggal_kalibrasi'], DateTime(2026, 11, 13));
    });

    test('ragu, tidak sah, atau masa depan: dibiarkan (tanpa mengarang)', () {
      final i = _isian();
      final n = i.terapkanBidangAwan(
        _bidang({
          'tanggal_terima': _teks('12/11/2026', ragu: true),
          'tanggal_kalibrasi': _teks('31/02/2026'),
        }),
      );

      expect(n, 0);
      expect(i.tanggal['tanggal_terima'], isNull);
      expect(i.tanggal['tanggal_kalibrasi'], DateTime(2026, 12, 16));
    });

    test('tanggal pilihan teknisi tidak pernah ditimpa', () {
      final i = _isian();
      i.tanggal['tanggal_terima'] = DateTime(2026, 10, 1);
      i.tanggal['tanggal_kalibrasi'] = DateTime(2026, 12, 1);

      final n = i.terapkanBidangAwan(
        _bidang({
          'tanggal_terima': _teks('12/11/2026'),
          'tanggal_kalibrasi': _teks('13/11/2026'),
        }),
      );

      expect(n, 0);
      expect(i.tanggal['tanggal_terima'], DateTime(2026, 10, 1));
      expect(i.tanggal['tanggal_kalibrasi'], DateTime(2026, 12, 1));
    });

    test('tanggal kalibrasi dipilih teknisi (sama dengan bawaan) tidak ditimpa', () {
      final i = _isian();
      i.tanggal['tanggal_kalibrasi'] = DateTime(2026, 12, 16); // = bawaan

      final n = i.terapkanBidangAwan(
        _bidang({'tanggal_kalibrasi': _teks('13/11/2026')}),
      );

      expect(n, 0);
      expect(i.tanggal['tanggal_kalibrasi'], DateTime(2026, 12, 16));
    });

    test('pindai ulang memperbaiki tanggal kamera yang belum diubah', () {
      final i = _isian();
      i.terapkanBidangAwan(_bidang({'tanggal_terima': _teks('12/11/2026')}));
      i.terapkanBidangAwan(_bidang({'tanggal_terima': _teks('14/11/2026')}));
      expect(i.tanggal['tanggal_terima'], DateTime(2026, 11, 14));

      i.tanggal['tanggal_terima'] = DateTime(2026, 11, 20); // teknisi
      i.terapkanBidangAwan(_bidang({'tanggal_terima': _teks('15/11/2026')}));
      expect(i.tanggal['tanggal_terima'], DateTime(2026, 11, 20));
    });
  });

  group('butir 3: hasil kamera boleh menimpa hasil kamera, bukan ketikan', () {
    test('isian teks: kamera -> kamera diperbaiki; ketikan tetap', () {
      final i = _isian();
      i.terapkanBidangAwan(_bidang({'alat_merk': _teks('Mettlr')}));
      expect(i.teks['alat_merk']!.text, 'Mettlr');

      i.terapkanBidangAwan(_bidang({'alat_merk': _teks('Mettler')}));
      expect(i.teks['alat_merk']!.text, 'Mettler');

      // Bacaan kosong tidak menimpa apa pun.
      i.terapkanBidangAwan(
        _bidang({'alat_merk': const BuktiAwan(status: 'kosong')}),
      );
      expect(i.teks['alat_merk']!.text, 'Mettler');

      i.teks['alat_merk']!.text = 'Ketikan';
      i.terapkanBidangAwan(_bidang({'alat_merk': _teks('Lain')}));
      expect(i.teks['alat_merk']!.text, 'Ketikan');
    });

    test('sel tabel: kamera -> kamera diperbaiki; ketikan & kosong aman', () {
      final i = _isian();
      final t = i.bentuk.bagian
          .expand((b) => b.tabel)
          .firstWhere(
            (t) => t.baris.length == 3 && t.kunciTabel == i.kunciTabelPembacaan,
          );
      final baris = i.barisTabel(t);
      final sel = i
          .titikUntukBaris(baris, 1, t)!
          .kotak(t.kunciTabel, 'pembacaan', 0);

      int foto(String teks) => i.terapkanHasilFotoTabel([
        (
          titikUkur: 7.0,
          repeatNo: t.pengulangan.first,
          fieldId: 'pembacaan',
          teks: teks,
          keyakinan: 0.99,
        ),
      ], tabel: t);

      expect(foto('7,02'), 1);
      expect(sel.text, '7,02');
      expect(foto('7,05'), 1);
      expect(sel.text, '7,05', reason: 'pindai ulang memperbaiki bacaan lama');

      expect(foto(''), 0);
      expect(sel.text, '7,05', reason: 'kosong tidak menimpa');

      sel.text = '7,10'; // teknisi mengetik
      expect(foto('7,99'), 0);
      expect(sel.text, '7,10');
    });

    test('sel yang diisi teknisi sejak awal tidak pernah ditimpa kamera', () {
      final i = _isian();
      final t = i.bentuk.bagian
          .expand((b) => b.tabel)
          .firstWhere(
            (t) => t.baris.length == 3 && t.kunciTabel == i.kunciTabelPembacaan,
          );
      final sel = i
          .titikUntukBaris(i.barisTabel(t), 1, t)!
          .kotak(t.kunciTabel, 'pembacaan', 0);
      sel.text = '7,00';

      final n = i.terapkanHasilFotoTabel([
        (
          titikUkur: 7.0,
          repeatNo: t.pengulangan.first,
          fieldId: 'pembacaan',
          teks: '7,05',
          keyakinan: 0.99,
        ),
      ], tabel: t);

      expect(n, 0);
      expect(sel.text, '7,00');
    });
  });

  group('butir 4: satuan di belakang angka', () {
    test('satuan yang sama dengan field diterima, angka tidak diubah', () {
      final i = _isian();
      final n = i.terapkanBidangAwan(
        _bidang({
          'suhu_awal': _teks('23,5 °C'),
          'suhu_akhir': _teks('24 oC'),
          'kelembaban_awal': _teks('55 %RH'),
          'kelembaban_akhir': _teks('56%'),
        }),
      );

      expect(n, 4);
      expect(i.teks['suhu_awal']!.text, '23,5');
      expect(i.teks['suhu_akhir']!.text, '24');
      expect(i.teks['kelembaban_awal']!.text, '55');
      expect(i.teks['kelembaban_akhir']!.text, '56');
    });

    test('satuan lain atau tidak cocok field tetap ditolak', () {
      final i = _isian();
      final n = i.terapkanBidangAwan(
        _bidang({
          'suhu_awal': _teks('23,5 %RH'), // satuan field °C
          'suhu_akhir': _teks('24 kg'),
          'kelembaban_awal': _teks('55 °C'),
          'kelembaban_akhir': _teks('abc'),
        }),
      );

      expect(n, 0);
      for (final k in [
        'suhu_awal',
        'suhu_akhir',
        'kelembaban_awal',
        'kelembaban_akhir',
      ]) {
        expect(i.teks[k]!.text, isEmpty, reason: k);
      }
    });
  });

  group('butir 7: pilihan & teks_panjang dari semantik.bidang', () {
    LembarKerjaState dengan() {
      final json = contohBentukLembarKerja();
      final bagian = (json['bagian'] as List).first as Map<String, dynamic>;
      (bagian['field'] as List)
        ..add({
          'kode': 'lokasi_uji',
          'label': 'Lokasi',
          'tipe': 'pilihan',
          'pilihan': [
            {'nilai': 'lab', 'label': 'Inlab'},
            {'nilai': 'site', 'label': 'Insitu'},
          ],
        })
        ..add({'kode': 'alamat_uji', 'label': 'Alamat', 'tipe': 'teks_panjang'});

      return LembarKerjaState(
        bentuk: LembarKerja.fromJson(json),
        clientRequestId: 'uuid-uji',
        tanggalKalibrasiAwal: DateTime(2026, 12, 16),
      );
    }

    test('label ATAU kode cocok persis (tanpa beda huruf besar/kecil)', () {
      final a = dengan()
        ..terapkanBidangAwan(_bidang({'lokasi_uji': _teks('Inlab')}));
      expect(a.teks['lokasi_uji']!.text, 'lab');

      final b = dengan()
        ..terapkanBidangAwan(_bidang({'lokasi_uji': _teks('LAB')}));
      expect(b.teks['lokasi_uji']!.text, 'lab');

      final c = dengan()
        ..terapkanBidangAwan(_bidang({'lokasi_uji': _teks('inSITU')}));
      expect(c.teks['lokasi_uji']!.text, 'site');
    });

    test('tidak cocok persis atau ragu: dibiarkan kosong', () {
      for (final t in ['In lab', 'Inlab/Insitu', 'laboratorium', '']) {
        final i = dengan()
          ..terapkanBidangAwan(_bidang({'lokasi_uji': _teks(t)}));
        expect(i.teks['lokasi_uji']!.text, isEmpty, reason: t);
      }
      final r = dengan()
        ..terapkanBidangAwan(
          _bidang({'lokasi_uji': _teks('Inlab', ragu: true)}),
        );
      expect(r.teks['lokasi_uji']!.text, isEmpty);
    });

    test('pilihan yang sudah diketik teknisi tidak ditimpa', () {
      final i = dengan();
      i.teks['lokasi_uji']!.text = 'site';
      i.terapkanBidangAwan(_bidang({'lokasi_uji': _teks('Inlab')}));
      expect(i.teks['lokasi_uji']!.text, 'site');
    });

    test('teks_panjang diisi bila kosong, ketikan tidak ditimpa', () {
      final i = dengan()
        ..terapkanBidangAwan(
          _bidang({'alamat_uji': _teks('Jl. Contoh No. 1, Bandung')}),
        );
      expect(i.teks['alamat_uji']!.text, 'Jl. Contoh No. 1, Bandung');

      final j = dengan();
      j.teks['alamat_uji']!.text = 'Ketikan';
      j.terapkanBidangAwan(_bidang({'alamat_uji': _teks('Lain')}));
      expect(j.teks['alamat_uji']!.text, 'Ketikan');
    });
  });
}
