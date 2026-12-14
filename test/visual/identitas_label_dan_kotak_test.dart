import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sidik_calibration/models/bacaan_lembar_awan.dart';
import 'package:sidik_calibration/models/lembar_kerja.dart';
import 'package:sidik_calibration/models/worksheet_template.dart';
import 'package:sidik_calibration/screens/calibration/cek_bacaan_kamera.dart';
import 'package:sidik_calibration/screens/calibration/lembar_kerja_state.dart';
import 'package:sidik_calibration/screens/pindai/tambahan_foto_isian.dart';
import 'package:sidik_calibration/services/contoh_lembar_kerja_enclosure.dart';
import 'package:sidik_calibration/services/identitas_kertas.dart';
import 'package:sidik_calibration/services/lembar_kerja_service.dart';
import 'package:sidik_calibration/services/visual/lembar_awan_ke_lembar.dart';

import 'bentuk_foto_uji.dart';

/// Label identitas yang TERCETAK di formulir (variasi antar formulir, termasuk
/// salah ketik di kertas) harus sampai ke bidang yang benar, dan kotak lembar
/// berlabel sama dengan foto terisi untuk lembar apa pun.
Map<String, Object?> _c(String t) => selJson(t);

String? _bidang(IdentitasKertas id) {
  final isi = <String, Object?>{
    'namaAlat': id.namaAlat,
    'merk': id.merk,
    'model': id.model,
    'seri': id.seri,
    'idAlat': id.idAlat,
    'pemilik': id.pemilik,
    'alamat': id.alamat,
    'lokasi': id.lokasi,
    'tglKalibrasi': id.tanggalKalibrasi,
    'tglTerima': id.tanggalTerima,
  };
  final ada = [
    for (final e in isi.entries)
      if (e.value != null) e.key,
  ];

  return ada.length == 1 ? ada.single : (ada.isEmpty ? null : ada.join('+'));
}

LembarKerjaState _lembarBath() => LembarKerjaState(
  bentuk: LembarKerja.fromJson(contohBentukLembarKerjaBath()),
  clientRequestId: 'uuid-uji',
);

void main() {
  group('label identitas cetak -> bidang', () {
    const dikenal = {
      '4. Serial Number/LPI': 'seri',
      '4. Serial Number/LP': 'seri', // terbaca tanpa "I" di ujung
      '7. Serial Number/LPI': 'seri',
      'No. Seri': 'seri',
      'SN': 'seri',
      '4 Type/Model': 'model', // nomor urut tanpa titik
      '5 Serial Number': 'seri',
      '6 Manufacture': 'merk',
      '3. Type/Model': 'model',
      '5. Merk/Manufacture': 'merk',
      '7. Merk/Manufacturing': 'merk',
      'Merk': 'merk',
      'Type': 'model',
      'Nama Customer': 'pemilik',
      'Nama Custromer': 'pemilik', // salah ketik tercetak di formulir
      'Nama Cust.': 'pemilik',
      'Alamat Customer': 'alamat',
      'Address': 'alamat',
      'Addresss': 'alamat', // salah ketik tercetak di formulir
      'Location of Calibration': 'lokasi',
      'Calibration Location': 'lokasi',
      'Lokasi Kalibrasi': 'lokasi',
      'Received Date': 'tglTerima',
      'Reeived Date': 'tglTerima', // salah ketik tercetak di formulir
      'Receive Date': 'tglTerima',
      'Tgl. Diterima': 'tglTerima',
      'Calibration Date': 'tglKalibrasi',
      'Tgl. Kalibrasi': 'tglKalibrasi',
    };
    for (final e in dikenal.entries) {
      test('"${e.key}" -> ${e.value}', () {
        final nilai = e.value.startsWith('tgl') ? '05-11-2026' : 'AB-1234 X';
        final id = identitasDariLabel([
          (label: e.key, nilai: nilai),
        ], sekarang: DateTime(2026, 12, 14));
        expect(_bidang(id), e.value);
      });
    }

    test('label yang bukan identitas tidak mengisi bidang mana pun', () {
      for (final l in [
        'Calibrated by',
        'Checked by',
        'Catatan',
        'Sign',
        'Standard Used',
        'Technician ID',
        'Order Number',
      ]) {
        final id = identitasDariLabel([(label: l, nilai: 'AB-1234 X')]);
        expect(_bidang(id), isNull, reason: l);
      }
    });
  });

  group('kotak lembar berlabel sama dengan foto (tanpa semantik)', () {
    BacaanLembarAwan awan({List<Map<String, Object?>> identitas = const []}) =>
        BacaanLembarAwan.fromJson(
          jsonDecode(
                jsonEncode({
                  'data': {
                    'identitas': identitas,
                    'tabel': [
                      {
                        'judul': 'Dimensi Alat',
                        'kolom': ['Rect', 'Silinder', 'Volume'],
                        'baris': [
                          [
                            _c('Panjang (P) : 0,31 m'),
                            _c('Jari-Jari (r) : m'),
                            _c('Rectangular : P x L x T'),
                          ],
                          [
                            _c('Lebar (L) : 0,27 m'),
                            _c('Tinggi (T) : m'),
                            _c('Volume : 0,0118 m³'),
                          ],
                          [
                            _c('Tinggi (T) : 0,14 m'),
                            _c('π : 3.14'),
                            _c('Silindris : πr² x T'),
                          ],
                        ],
                      },
                    ],
                  },
                }),
              )
              as Map<String, dynamic>,
        );

    test('rentang/kapasitas/resolusi dan dimensi terisi dari label cetak', () {
      final s = _lembarBath();
      final n = s.terapkanBidangAwan(
        awan(
          identitas: [
            {'label': 'Rentang Ukur', 'nilai': '0 - 100', 'ragu': false},
            {'label': 'Kapasitas Alat', 'nilai': '14', 'ragu': false},
            {'label': 'Resolusi Alat', 'nilai': '0,1', 'ragu': false},
          ],
        ),
      );
      expect(n, greaterThanOrEqualTo(4));
      expect(s.teks['spesifikasi_alat.kapasitas']!.text, '14');
      expect(s.teks['spesifikasi_alat.resolusi']!.text, '0,1');
      expect(s.teks['dimensi_panjang']!.text, '0,31');
      expect(s.teks['dimensi_lebar']!.text, '0,27');
      expect(s.teks['dimensi_tinggi']!.text, '0,14');
      // Nilai kosong ("Jari-Jari (r) : m") tidak dikarang.
      expect(s.teks['dimensi_jari_jari']!.text, isEmpty);
      // Ditandai "dari foto": ikut gerbang cek, bukan nilai yakin.
      expect(s.isianDariFoto, contains('dimensi_panjang'));
    });

    test('kotak yang sudah terisi tidak ditimpa', () {
      final s = _lembarBath();
      s.teks['dimensi_panjang']!.text = '0,50';
      s.terapkanBidangAwan(awan());
      expect(s.teks['dimensi_panjang']!.text, '0,50');
      expect(s.teks['dimensi_lebar']!.text, '0,27');
    });

    test('label ganda ("1. Name" alat dan pemilik) tidak mengisi kotak mana '
        'pun', () {
      final s = LembarKerjaState(
        bentuk: LembarKerja.fromJson(contohBentukLembarKerja()),
        clientRequestId: 'uuid-uji',
      );
      s.terapkanBidangAwan(
        awan(
          identitas: [
            {'label': '1. Name', 'nilai': 'Nama Alat Uji', 'ragu': false},
            {'label': '1. Name', 'nilai': 'PT Uji Lab', 'ragu': false},
          ],
        ),
      );
      expect(s.teks['pemilik_nama']!.text, isEmpty);
    });
  });

  group('baris lingkungan: pita alat tidak berlaku, baris bacaan tetap', () {
    final berkas =
        Directory('test/assets/templat-semua')
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    final ruang = RegExp(r'ruang|room|ambient|lingkung', caseSensitive: false);
    var adaYangDiuji = 0;

    for (final f in berkas) {
      final t = WorksheetTemplate.fromJson(
        jsonDecode(f.readAsStringSync()) as Map<String, dynamic>,
      );
      if (t.selAsli.isEmpty || t.selAsli.any((s) => s.kotak == null)) continue;
      final labelBaris = {
        for (final tb in t.tabel)
          for (final b in tb.baris) '${tb.tabelId}|${b.barisKe}': b.label,
      };
      final kunciRuang = {
        for (final s in t.selAsli)
          if (ruang.hasMatch(labelBaris['${s.tabelId}|${s.barisKe}'] ?? ''))
            s.kunci,
      };
      if (kunciRuang.isEmpty) continue;
      adaYangDiuji++;
      final nama = f.uri.pathSegments.last;

      test('$nama: hanya baris lingkungan bebas dari pita alat', () {
        // Pita 30-100 di tiap sel; foto sintetis bernilai 101+ (di luar pita).
        final dgnPita = t.dengan(
          selAsli: [
            for (final s in t.selAsli)
              SelTemplateAsli(
                kunci: s.kunci,
                tabelId: s.tabelId,
                barisKe: s.barisKe,
                repeatNo: s.repeatNo,
                fieldId: s.fieldId,
                tahap: s.tahap,
                aturan: const AturanSelAsli(min: 30, maks: 100),
                titikUkur: s.titikUkur,
                standardId: s.standardId,
                kotak: s.kotak,
              ),
          ],
        );
        final foto = fotoSempurna(dgnPita);
        final h = bacaanAwanKeHasilAsli(foto.awan(), dgnPita)!;
        final kuning = {
          for (final x in h.sel)
            if (x.bacaan.teks != null && !selYakin(x.bacaan.keyakinan))
              x.sel.kunci,
        };
        final bukanRuang = {
          for (final s in t.selAsli)
            if (!kunciRuang.contains(s.kunci)) s.kunci,
        };
        // Baris Suhu Ruang: bebas. Semua baris lain di luar pita: kuning.
        expect(kuning.intersection(kunciRuang), isEmpty);
        expect(kuning, bukanRuang);
      });
    }

    test('ada templat berbaris lingkungan yang diuji', () {
      expect(adaYangDiuji, greaterThanOrEqualTo(5));
    });
  });
}
