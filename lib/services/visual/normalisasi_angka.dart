import '../ocr_angka/aturan_format_sel.dart';

/// Hasil menormalkan SATU bacaan sel (tulisan tangan) menjadi teks angka.
///
/// [teks] `null` = tidak bisa dijadikan angka tanpa mengarang (field dibiarkan,
/// nilai lama tidak ditimpa); [alasan] menyebut sebabnya. [diubah] = ada
/// karakter yang diganti/dibuang (O→0, l→1, kurung garis tabel, ...): nilainya
/// tetap boleh masuk tetapi RAGU dan ditandai di field.
typedef HasilNormalisasiAngka = ({String? teks, bool diubah, String? alasan});

/// Huruf yang bentuknya mirip digit di tulisan tangan/ML Kit. HANYA dipakai
/// bila bacaan itu sudah berisi sedikitnya satu digit asli (konteks angka):
/// kata "Bath" tidak pernah menjadi "8ath".
///
/// Hanya pasangan yang lazim (tinjauan PR #270): O/o→0, l/I/|→1, B→8, S→5.
/// Pasangan lain (g→9, b→6, Z→2, ...) terlalu mudah mengarang angka; huruf di
/// luar daftar membuat bacaan ditolak, bukan ditebak. Sengaja TIDAK ada
/// pemetaan ke 7.
const _miripDigit = <String, String>{
  'O': '0',
  'o': '0',
  'l': '1',
  'I': '1',
  '|': '1',
  'B': '8',
  'S': '5',
};

/// Karakter garis tabel / derau yang menempel di TEPI bacaan sel (potongan
/// sel memuat garis tepi kotak). Hanya dibuang di tepi, tidak di tengah.
const _derauTepi = {
  '(',
  ')',
  '[',
  ']',
  '{',
  '}',
  '/',
  r'\',
  "'",
  '"',
  '`',
  '_',
  '~',
  '*',
  ':',
  ';',
  '^',
  '°',
};

/// Karakter tepi yang bisa berupa angka 1 ATAU garis tabel. Keduanya dicoba;
/// hanya tafsiran yang lolos format/batas yang dipakai, dan bila keduanya
/// lolos bacaan ditolak (ambigu), tidak ditebak.
const _satuAtauGaris = {'(', ')', '[', ']', '{', '}', '|', 'l', 'I'};

/// Minus yang jelas: tanda minus biasa dan tanda minus matematika.
const _minusJelas = {'-', '−'};

/// Garis mendatar yang bisa minus ATAU garis tabel/derau (en/em dash, hyphen
/// tipografi): dua tafsiran dicoba, keduanya lolos = ambigu (ditolak).
const _garisMendatar = {'–', '—', '‐', '‒', '―'};

/// Satuan yang boleh menempel di belakang angka sel (DoD 9): dibuang, bacaan
/// jadi ragu. Huruf lain tetap ditolak.
final _akhiranSatuan = RegExp(r'(?<=\d)\s*(?:°\s*C|°|%|C)$');

/// Normalisasi SADAR KONTEKS satu bacaan sel menjadi teks angka.
///
/// Yang dijaga (Part 3B pemilik):
///  - Desimal tidak pernah ditambah, dihapus, atau dipindah: `25,5` tetap
///    `25,5` (bukan `255`), `0,05` tetap `0,05` (bukan `0,5`).
///  - Tanda minus di depan dipertahankan; minus di tengah = tolak.
///  - Dua kelompok digit dipisah spasi tanpa pemisah (`25 5`) = dua nilai,
///    ditolak (bukan digabung jadi 255). Dua nilai dalam satu sel
///    (`99.8/99.7`) juga ditolak.
///  - Huruf mirip digit hanya diganti di bacaan yang sudah memuat digit.
///  - Karakter tepi yang bisa angka 1 atau garis tabel (`(`, `|`, `l`):
///    dua tafsiran dicoba. `(00.0` → `00.0` gugur (nol di depan) sehingga
///    `100.0`; `|23.7` dengan batas 20–30 → `23.7`. Dua-duanya lolos = tolak.
///  - Integer berawalan nol (`08,3`) = tolak, bukan ditebak 98 atau 8.
///
/// [format] (templat server) hanya bentuk angka (jumlah digit bebas) dan
/// pemilih antar-tafsiran; [bolehNilai] (batas `aturan` sel) MENOLAK tafsiran.
/// Keduanya tidak pernah menambah digit/desimal.
HasilNormalisasiAngka normalisasiAngka(
  String mentah, {
  AturanFormatSel? format,
  bool Function(double nilai)? bolehNilai,
}) {
  var t = mentah.trim();
  if (t.isEmpty) return (teks: null, diubah: false, alasan: 'kosong');

  var diubah = false;

  final satuan = _akhiranSatuan.firstMatch(t);
  if (satuan != null) {
    t = t.substring(0, satuan.start);
    diubah = true;
  }

  // Tanda di kiri. Minus jelas yang MENEMPEL pada angka = minus. Dash panjang
  // atau minus yang berjarak = bisa minus, bisa garis tabel: dua tafsiran.
  var tafsirMinus = const [false];
  if (_minusJelas.contains(t[0]) || _garisMendatar.contains(t[0])) {
    final menempel = t.length > 1 && !RegExp(r'\s').hasMatch(t[1]);
    tafsirMinus = _minusJelas.contains(t[0]) && menempel
        ? const [true]
        : const [false, true];
    if (t[0] != '-') diubah = true;
    t = t.substring(1).trimLeft();
    if (t.isEmpty) return (teks: null, diubah: diubah, alasan: 'derau');
  }

  // Spasi di antara dua kelompok digit tanpa pemisah = dua nilai.
  if (RegExp(r'\d\s+\d').hasMatch(t)) {
    return (teks: null, diubah: false, alasan: 'dua_nilai');
  }
  if (RegExp(r'\s').hasMatch(t)) {
    t = t.replaceAll(RegExp(r'\s+'), '');
    diubah = true;
  }

  // "99.8/99.7": garis miring di antara dua kelompok digit.
  if (RegExp(r'\d[/\\][^\d]*\d').hasMatch(t)) {
    return (teks: null, diubah: false, alasan: 'dua_nilai');
  }

  // Derau murni (bukan kandidat angka 1) di kedua tepi.
  while (t.isNotEmpty &&
      _derauTepi.contains(t[t.length - 1]) &&
      !_satuAtauGaris.contains(t[t.length - 1])) {
    t = t.substring(0, t.length - 1);
    diubah = true;
  }
  while (t.isNotEmpty &&
      _derauTepi.contains(t[0]) &&
      !_satuAtauGaris.contains(t[0])) {
    t = t.substring(1);
    diubah = true;
  }
  if (t.isEmpty) return (teks: null, diubah: diubah, alasan: 'derau');

  // Harus ada sedikitnya satu digit asli supaya huruf boleh dipetakan.
  if (!RegExp(r'\d').hasMatch(t)) {
    return (teks: null, diubah: diubah, alasan: 'bukan_angka');
  }

  // Tafsiran tepi: karakter yang bisa 1 atau garis tabel.
  final kiri = <String>[''];
  if (t.length > 1 && _satuAtauGaris.contains(t[0])) {
    kiri.add(t[0]);
    t = t.substring(1);
  }
  final kanan = <String>[''];
  if (t.length > 1 && _satuAtauGaris.contains(t[t.length - 1])) {
    kanan.add(t[t.length - 1]);
    t = t.substring(0, t.length - 1);
  }

  final lolos = <String>{};
  String? alasanTerakhir;
  for (final minus in tafsirMinus) {
    for (final ki in kiri) {
      for (final ka in kanan) {
        // Tepi yang dipakai sebagai digit hanya boleh 1 (atau huruf mirip 1).
        final calon = '${ki.isEmpty ? '' : '1'}$t${ka.isEmpty ? '' : '1'}';
        final r = _periksa(calon, minus, format, bolehNilai);
        if (r.teks != null) {
          lolos.add(r.teks!);
        } else {
          alasanTerakhir = r.alasan;
        }
      }
    }
  }

  // Beberapa tafsiran lolos bentuk: jumlah desimal templat hanya boleh MEMILIH
  // di antaranya (garis tabel vs angka 1). Satu tafsiran tunggal diterima
  // apa adanya, berapa pun jumlah digitnya.
  if (lolos.length > 1 && format != null) {
    final cocok = lolos.where(format.jumlahDesimalSama).toSet();
    if (cocok.length == 1) {
      lolos
        ..clear()
        ..addAll(cocok);
    }
  }

  if (lolos.length != 1) {
    return (
      teks: null,
      diubah: diubah,
      alasan: lolos.isEmpty ? (alasanTerakhir ?? 'bentuk') : 'ambigu',
    );
  }

  final hasil = lolos.single;
  final asliBersih = mentah.trim().replaceAll(RegExp(r'\s+'), '');

  return (teks: hasil, diubah: diubah || hasil != asliBersih, alasan: null);
}

({String? teks, String? alasan}) _periksa(
  String calon,
  bool awalMinus,
  AturanFormatSel? format,
  bool Function(double nilai)? bolehNilai,
) {
  final dipetakan = _petakanDigit(calon);
  if (dipetakan == null) return (teks: null, alasan: 'huruf_asing');

  final t = awalMinus ? '-$dipetakan' : dipetakan;
  final m = RegExp(r'^-?(\d+)(?:[.,]\d+)?$').firstMatch(t);
  if (m == null) return (teks: null, alasan: 'bentuk');
  final bulat = m.group(1)!;
  if (bulat.length > 1 && bulat.startsWith('0')) {
    return (teks: null, alasan: 'nol_di_depan');
  }

  if (format != null ? !format.lolos(t) : !AturanFormatSel.bentukUmumLolos(t)) {
    return (teks: null, alasan: 'format');
  }

  final nilai = double.tryParse(t.replaceAll(',', '.'));
  if (nilai == null) return (teks: null, alasan: 'bentuk');
  if (bolehNilai != null && !bolehNilai(nilai)) {
    return (teks: null, alasan: 'di_luar_batas');
  }

  return (teks: t, alasan: null);
}

/// Petakan huruf mirip digit; `null` bila ada karakter yang bukan digit,
/// pemisah, atau huruf di [_miripDigit].
String? _petakanDigit(String s) {
  final b = StringBuffer();
  for (final c in s.split('')) {
    if (RegExp(r'[0-9.,]').hasMatch(c)) {
      b.write(c);
    } else if (_miripDigit.containsKey(c)) {
      b.write(_miripDigit[c]);
    } else {
      return null;
    }
  }

  return b.toString();
}
