import 'dart:math' as math;

import '../jenis_lembar.dart' show FormulirDikenal, namaPendekJudul;

/// Memilih SATU jenis lembar dari [kandidat] berdasarkan NAMA ALAT yang
/// tertulis di kepala kertas ("Nama Alat : BATH"), bukan kode formulir.
///
/// Kode formulir dipakai bersama beberapa alat (0504: Bath, Furnace,
/// Inkubator, Oven, Refrigerator) dan judul cetaknya pun bersama
/// ("Oven/Furnace/Chiller/Water Bath"), jadi yang membedakan adalah nama alat
/// di blok identitas. Aturan:
///  - kata nama jenis (dari judul server, bagian sesudah strip) dibandingkan
///    per kata dengan nama terbaca, toleran salah baca kecil (jarak edit 0 untuk
///    kata <= 4 huruf, 1 untuk 5-8, 2 untuk lebih panjang) atau sebagai bagian
///    kata gabungan ("WATERBATH" memuat "BATH");
///  - kata yang dimiliki SEMUA kandidat ("Enclosure") tidak membedakan dan
///    diabaikan;
///  - hanya bila TEPAT SATU kandidat cocok, kandidat itu dikembalikan. Nol atau
///    lebih dari satu = `null` (tetap ditanyakan; tidak pernah ditebak).
///
/// Kandidat hanya dari bukti kertas (kode/judul), jadi nama tidak pernah
/// membuka jenis yang bertentangan dengan kode tercetak.
FormulirDikenal? pilihDariNamaAlat(
  String? namaAlat,
  List<FormulirDikenal> kandidat,
) {
  final nama = (namaAlat ?? '').trim();
  if (nama.isEmpty || kandidat.length < 2) return null;

  final kataBaca = _kata(nama);
  if (kataBaca.isEmpty) return null;
  final padatBaca = kataBaca.join();

  final kataKandidat = {
    for (final k in kandidat) k.templateId: _kata(namaPendekJudul(k.judul)),
  };
  // Kata yang dipunyai semua kandidat tidak membedakan.
  final bersama = kataKandidat.values.isEmpty
      ? <String>{}
      : kataKandidat.values
            .map((e) => e.toSet())
            .reduce((a, b) => a.intersection(b));

  final cocok = <FormulirDikenal>[];
  for (final k in kandidat) {
    final kata = [
      for (final w in kataKandidat[k.templateId]!)
        if (!bersama.contains(w) && w.length >= 3) w,
    ];
    if (kata.isEmpty) continue;

    final kena = kata.any(
      (w) =>
          padatBaca.contains(w) ||
          kataBaca.any((b) => _jarak(w, b) <= _toleransi(w.length)),
    );
    if (kena) cocok.add(k);
  }

  return cocok.length == 1 ? cocok.single : null;
}

int _toleransi(int panjang) => panjang <= 4
    ? 0
    : panjang <= 8
    ? 1
    : 2;

/// Kata huruf/angka huruf besar; 'C' dan 'K' disamakan ("Incubator" =
/// "Inkubator", "Calibrator" = "Kalibrator").
List<String> _kata(String s) => [
  for (final w in s.toUpperCase().split(RegExp(r'[^A-Z0-9]+')))
    if (w.isNotEmpty) w.replaceAll('C', 'K'),
];

int _jarak(String a, String b) {
  if (a == b) return 0;
  if ((a.length - b.length).abs() > 2) return 99;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      cur[j] = math.min(
        math.min(cur[j - 1] + 1, prev[j] + 1),
        prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
      );
    }
    prev = cur;
  }

  return prev[b.length];
}
