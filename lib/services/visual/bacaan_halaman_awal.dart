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

/// Semua bacaan sehalaman per sudut yang SUDAH dikerjakan untuk satu foto
/// dalam satu pemindaian (termasuk sudut yang tidak dipilih). Sudut yang sudah
/// dibaca tidak pernah dibaca ML Kit lagi untuk foto yang sama.
final _bacaanSudut = Expando<Map<int, List<TeksTerbaca>>>('bacaanSudut');

void tempelBacaanSudut(Uint8List jpeg, int sudut, List<TeksTerbaca> terbaca) =>
    (_bacaanSudut[jpeg] ??= {})[sudut] = terbaca;

List<TeksTerbaca>? ambilBacaanSudut(Uint8List? jpeg, int sudut) =>
    jpeg == null ? null : _bacaanSudut[jpeg]?[sudut];

/// Hasil pembaca AWAN (`POST /v1/pindai-lembar`) untuk foto yang sama, dibaca
/// SEKALI di beranda lalu dipakai ulang saat lembar diisi: foto tidak diunggah
/// dua kali. Ditempel pada objek byte JPEG yang sama (Expando, referensi
/// lemah), tidak ditulis ke disk.
final _bacaanAwan = Expando<BacaanLembarAwan>('bacaanLembarAwan');

void tempelBacaanAwan(Uint8List jpeg, BacaanLembarAwan b) =>
    _bacaanAwan[jpeg] = b;

BacaanLembarAwan? ambilBacaanAwan(Uint8List? jpeg) =>
    jpeg == null ? null : _bacaanAwan[jpeg];

/// Penanda "pembaca awan SUDAH dicoba untuk foto ini" (berhasil atau gagal).
/// Beranda yang gagal (502/429/timeout) menandainya, jadi lembar kerja tidak
/// mengunggah foto yang sama lagi dan langsung memakai ML Kit.
final _awanDicoba = Expando<bool>('awanDicoba');

void tandaiAwanDicoba(Uint8List jpeg) => _awanDicoba[jpeg] = true;

bool awanSudahDicoba(Uint8List? jpeg) =>
    jpeg != null && (_awanDicoba[jpeg] ?? false);

/// Percobaan awan di beranda gagal SEMENTARA (502/504 atau timeout/offline),
/// bukan kuota habis (429) atau ditolak (403/503): lembar kerja boleh mencoba
/// awan SEKALI lagi untuk foto ini sebelum jatuh ke ML Kit. Sekali per foto:
/// dihabiskan oleh [habiskanCobaUlangAwan].
final _awanGagalSementara = Expando<bool>('awanGagalSementara');

void tandaiAwanGagalSementara(Uint8List jpeg) =>
    _awanGagalSementara[jpeg] = true;

bool awanBolehCobaUlang(Uint8List? jpeg) =>
    jpeg != null && (_awanGagalSementara[jpeg] ?? false);

void habiskanCobaUlangAwan(Uint8List jpeg) => _awanGagalSementara[jpeg] = false;

/// Penanda "foto ini SUDAH menggeser lembar ke jenis lain" dan "foto ini SUDAH
/// memakai satu-satunya panggilan ulang pembaca awan": pindah lembar otomatis
/// paling banyak sekali dan memanggil awan ulang paling banyak sekali per foto
/// (kuota Gemini terbatas, dan tanpa ini jawaban yang plin-plan bisa
/// memindahkan lembar bolak-balik). Foto ulang = byte baru = penanda baru.
final _sudahPindah = Expando<bool>('sudahPindahLembar');
final _sudahPanggilUlang = Expando<bool>('sudahPanggilUlangAwan');

void tandaiSudahPindah(Uint8List jpeg) => _sudahPindah[jpeg] = true;

bool fotoSudahPindah(Uint8List? jpeg) =>
    jpeg != null && (_sudahPindah[jpeg] ?? false);

void tandaiSudahPanggilUlang(Uint8List jpeg) => _sudahPanggilUlang[jpeg] = true;

bool fotoSudahPanggilUlang(Uint8List? jpeg) =>
    jpeg != null && (_sudahPanggilUlang[jpeg] ?? false);
