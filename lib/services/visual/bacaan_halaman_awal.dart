import 'dart:typed_data';

import '../../models/bacaan_lembar_awan.dart';
import '../pembaca_halaman.dart' show TeksTerbaca;

/// Hasil pembacaan SEHALAMAN yang sudah dikerjakan saat mengenali jenis lembar
/// (beranda), untuk dipakai ulang saat mengisi lembar dari foto yang SAMA.
///
/// [terbaca] = elemen teks + kotaknya pada citra tegak yang EXIF-nya
/// dipanggang lalu diputar [sudut] derajat searah jarum jam — bingkai yang
/// sama dengan `JalankanPindaiAsli._kenali` untuk sudut itu.
typedef BacaanHalamanAwal = ({List<TeksTerbaca> terbaca, int sudut});

/// Ditempel pada OBJEK byte JPEG (identitas, bukan isi): hanya foto yang
/// persis sama yang menemukan bacaannya, dan bacaan ikut lepas dari memori
/// bersama byte fotonya (Expando = referensi lemah). Tidak ada yang ditulis
/// ke disk dan tidak ada yang dikirim ke mana pun.
final _bacaan = Expando<BacaanHalamanAwal>('bacaanHalamanAwal');

/// Simpan bacaan sehalaman [b] untuk foto [jpeg].
void tempelBacaanHalaman(Uint8List jpeg, BacaanHalamanAwal b) =>
    _bacaan[jpeg] = b;

/// Bacaan sehalaman yang ditempel pada [jpeg], atau `null`. Foto baru dari
/// "Foto ulang" adalah objek byte lain, jadi tidak pernah memakai bacaan lama.
BacaanHalamanAwal? ambilBacaanHalaman(Uint8List? jpeg) =>
    jpeg == null ? null : _bacaan[jpeg];

/// Hasil pembaca AWAN (`POST /v1/pindai-lembar`) untuk foto yang sama, dibaca
/// SEKALI di beranda lalu dipakai ulang saat lembar diisi: foto tidak diunggah
/// dua kali. Ditempel pada objek byte JPEG yang sama (Expando, referensi
/// lemah), tidak ditulis ke disk.
final _bacaanAwan = Expando<BacaanLembarAwan>('bacaanLembarAwan');

void tempelBacaanAwan(Uint8List jpeg, BacaanLembarAwan b) =>
    _bacaanAwan[jpeg] = b;

BacaanLembarAwan? ambilBacaanAwan(Uint8List? jpeg) =>
    jpeg == null ? null : _bacaanAwan[jpeg];
