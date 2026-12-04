import 'dart:math' as math;

import '../ocr_angka/aturan_format_sel.dart';
import 'normalisasi_angka.dart';
import 'rapikan_sel.dart' show KotakPx;

/// Satu potongan teks dari pembacaan SEHALAMAN, sudah dipetakan ke kanvas
/// perataan (piksel). [dicoret] = detektor coretan menilai kotak elemen ini
/// tercoret.
typedef ElemenHalaman = ({
  String teks,
  KotakPx kotak,
  double? keyakinan,
  bool dicoret,
});

/// Bacaan potongan SATU sel (ML Kit per sel) untuk cadangan/verifikasi.
typedef BacaanPotongan = ({String? teks, double? keyakinan});

/// Keadaan isi satu kotak di kertas (Part 6-7 pemilik).
enum StatusIsiSel {
  /// Benar-benar kosong: tidak ada tinta, tidak ada teks.
  kosong,

  /// Satu angka terbaca bersih.
  angka,

  /// Satu angka terbaca tetapi RAGU (huruf dinormalkan, keyakinan rendah,
  /// keluar kotak, atau dua pembacaan hanya sepakat sebagian). Tetap diisi,
  /// ditandai di field.
  ragu,

  /// Ada tulisan tetapi tidak bisa dijadikan satu angka tanpa mengarang.
  /// Field dibiarkan; nilai lama tidak ditimpa.
  takTerbaca,

  /// Angka lama dicoret tanpa pengganti yang terbukti: kosong.
  dicoretTanpaPengganti,

  /// Angka lama dicoret, ada SATU pengganti yang tidak dicoret: pengganti
  /// dipakai, ragu.
  dicoretDenganPengganti,
}

/// Keputusan satu sel. [butuhBacaSel] = keputusan belum final: pemanggil
/// membaca potongan sel (ML Kit per sel) lalu memanggil lagi dengan
/// `bacaanSel` — hanya untuk sel yang memerlukannya, bukan semua sel.
typedef IsiSel = ({
  StatusIsiSel status,
  String? teks,
  double? keyakinan,
  bool keluarKotak,
  bool butuhBacaSel,
});

/// Keyakinan maksimal yang dibawa nilai RAGU ke field: di bawah ambang kuning
/// (0,70), jadi field menandainya sebagai bacaan yang wajib dilihat.
const keyakinanRagu = 0.5;

/// Elemen dianggap di dalam sel bila >= bagian ini luasnya di dalam.
const _bagianDalam = 0.7;

/// Memutuskan isi SATU sel dari bukti visual: elemen teks halaman yang
/// pusatnya di sel ini ([milik]), elemen tak bertuan di sekitarnya
/// ([sekitar], calon tulisan pengganti di luar kotak), ada/tidaknya tinta di
/// bagian dalam sel ([adaTinta]), dan vonis coretan sel ([selDicoret]).
///
/// Fungsi murni; tidak ada urutan OCR yang dipakai sebagai alamat. Aturan:
///  - Tanpa elemen, tanpa tinta, dan potongan sel tidak memberi teks =
///    [StatusIsiSel.kosong]: tidak pernah meminjam nilai sel tetangga, baris
///    lain, atau pola. Ada tinta tetapi tak terbaca = [StatusIsiSel.takTerbaca].
///  - Dua nilai aktif berbeda di satu sel tanpa bukti coretan = tidak
///    terbaca (tidak memilih yang lebih mudah dibaca).
///  - Coretan: pengganti hanya dipakai bila ADA elemen yang terbukti dicoret
///    dan TEPAT SATU calon lain yang tidak dicoret membentuk angka.
///  - Bacaan halaman yang ragu diverifikasi dengan bacaan potongan sel bila
///    tersedia: sepakat = tetap, berbeda = tidak terbaca.
IsiSel tetapkanIsiSel({
  required KotakPx sel,
  required List<ElemenHalaman> milik,
  List<ElemenHalaman> sekitar = const [],
  required bool adaTinta,
  bool selDicoret = false,
  BacaanPotongan? bacaanSel,
  AturanFormatSel? format,
  bool Function(double nilai)? bolehNilai,
}) {
  HasilNormalisasiAngka norm(String s) =>
      normalisasiAngka(s, format: format, bolehNilai: bolehNilai);

  IsiSel jadi(
    StatusIsiSel status, {
    String? teks,
    double? keyakinan,
    bool keluar = false,
    bool butuh = false,
  }) => (
    status: status,
    teks: teks,
    keyakinan: keyakinan,
    keluarKotak: keluar,
    butuhBacaSel: butuh,
  );

  final aktif = [
    for (final e in milik)
      if (!e.dicoret) e,
  ];
  final adaElemenDicoret = milik.any((e) => e.dicoret);

  // ---- 1. kosong ------------------------------------------------------------
  // Tanpa elemen halaman, potongan sel tetap dibaca (bagian 4): bacaan halaman
  // bisa melewatkan tulisan tipis. Kosong diputuskan sesudah itu, bukan dari
  // tinta saja.

  // ---- 2. coretan -----------------------------------------------------------
  if (selDicoret || adaElemenDicoret) {
    if (!adaElemenDicoret) {
      // Sel tampak dicoret tetapi tidak jelas elemen mana yang dibatalkan:
      // satu-satunya angka yang terbaca bisa justru angka yang dicoret.
      return jadi(
        aktif.isEmpty && sekitar.isEmpty
            ? StatusIsiSel.dicoretTanpaPengganti
            : StatusIsiSel.takTerbaca,
      );
    }
    final calon = <({String teks, double? keyakinan, bool keluar})>[];
    for (final baris in _barisElemen([
      ...aktif,
      for (final e in sekitar)
        if (!e.dicoret) e,
    ])) {
      final n = norm(baris.teks);
      if (n.teks != null) {
        calon.add((
          teks: n.teks!,
          keyakinan: baris.keyakinan,
          keluar: !_sebagianBesarDalam(baris.kotak, sel),
        ));
      }
    }
    final beda = {for (final c in calon) c.teks};
    if (beda.isEmpty) return jadi(StatusIsiSel.dicoretTanpaPengganti);
    if (beda.length > 1) return jadi(StatusIsiSel.takTerbaca);

    final c = calon.first;

    return jadi(
      StatusIsiSel.dicoretDenganPengganti,
      teks: c.teks,
      keyakinan: _ragu(c.keyakinan),
      keluar: c.keluar,
    );
  }

  // ---- 3. bacaan halaman ----------------------------------------------------
  final baris = _barisElemen(aktif);
  final calon = <({String teks, double? keyakinan, bool keluar, bool ubah})>[];
  var adaTeksTakTerbaca = false;
  for (final b in baris) {
    final n = norm(b.teks);
    if (n.teks == null) {
      adaTeksTakTerbaca = true;
      continue;
    }
    calon.add((
      teks: n.teks!,
      keyakinan: b.keyakinan,
      keluar: !_sebagianBesarDalam(b.kotak, sel),
      ubah: n.diubah,
    ));
  }
  final beda = {for (final c in calon) c.teks};
  if (beda.length > 1) return jadi(StatusIsiSel.takTerbaca);

  final dariPotongan =
      bacaanSel == null || (bacaanSel.teks ?? '').trim().isEmpty
      ? null
      : norm(bacaanSel.teks!);

  if (beda.length == 1 && !adaTeksTakTerbaca) {
    final c = calon.first;
    final ragu =
        c.ubah || c.keluar || c.keyakinan == null || c.keyakinan! < 0.7;
    if (!ragu) {
      return jadi(StatusIsiSel.angka, teks: c.teks, keyakinan: c.keyakinan);
    }
    // Ragu: bacaan potongan sel sebagai saksi kedua.
    if (bacaanSel == null) return jadi(StatusIsiSel.ragu, butuh: true);
    final saksi = dariPotongan?.teks;
    if (saksi != null && _samaNilai(saksi, c.teks)) {
      return jadi(
        StatusIsiSel.ragu,
        teks: c.teks,
        keyakinan: _ragu(math.max(c.keyakinan ?? 0, bacaanSel.keyakinan ?? 0)),
        keluar: c.keluar,
      );
    }
    if (saksi != null) return jadi(StatusIsiSel.takTerbaca);

    return jadi(
      StatusIsiSel.ragu,
      teks: c.teks,
      keyakinan: _ragu(c.keyakinan),
      keluar: c.keluar,
    );
  }

  // ---- 4. halaman tidak memberi angka: bacaan potongan sel ------------------
  if (bacaanSel == null) {
    return jadi(StatusIsiSel.takTerbaca, butuh: true);
  }
  final t = dariPotongan?.teks;
  if (t == null) {
    // Potongan juga tidak memberi teks: tanpa tinta = kosong, selebihnya tak
    // terbaca (tidak dikarang).
    return jadi(
      !adaTinta && aktif.isEmpty && (bacaanSel.teks ?? '').trim().isEmpty
          ? StatusIsiSel.kosong
          : StatusIsiSel.takTerbaca,
    );
  }
  // Halaman memberi SATU angka (plus baris tak terbaca): potongan hanya saksi.
  // Dua saksi berbeda = tidak terbaca (DoD 18), tidak memilih salah satu.
  if (beda.isNotEmpty && !_samaNilai(t, beda.single)) {
    return jadi(StatusIsiSel.takTerbaca);
  }
  final k = bacaanSel.keyakinan;
  final raguPot =
      dariPotongan!.diubah || k == null || k < 0.7 || beda.isNotEmpty;

  return jadi(
    raguPot ? StatusIsiSel.ragu : StatusIsiSel.angka,
    teks: t,
    keyakinan: raguPot ? _ragu(k) : k,
  );
}

/// Keyakinan nilai ragu: dibatasi di bawah ambang kuning. `null` (pengenal
/// tidak melapor) TETAP `null` — mengisinya dengan angka berarti mengarang
/// keyakinan; field tetap menandai bacaan foto yang keyakinannya tak diketahui.
double? _ragu(double? k) => k == null ? null : math.min(k, keyakinanRagu);

/// Elemen tak bertuan [e] boleh menjadi calon pengganti sel dicoret [sel]
/// hanya bila pusatnya di area sel itu sendiri plus tepi terdekatnya
/// (kolom sel +-15% lebar, baris sel +-35% tinggi) DAN tidak menumpang teks
/// cetak templat ([teksCetak], mis. angka kepala kolom "1"/"Ulang 1").
bool calonPenggantiDekat(
  KotakPx e,
  KotakPx sel, {
  List<KotakPx> teksCetak = const [],
}) {
  final area = (
    x: sel.x - sel.w * 0.15,
    y: sel.y - sel.h * 0.35,
    w: sel.w * 1.3,
    h: sel.h * 1.7,
  );
  if (!pusatDiDalam(e, area)) return false;
  for (final c in teksCetak) {
    final longgar = (
      x: c.x - c.w * 0.25,
      y: c.y - c.h * 0.25,
      w: c.w * 1.5,
      h: c.h * 1.5,
    );
    if (pusatDiDalam(e, longgar) || pusatDiDalam(c, e)) return false;
  }

  return true;
}

bool _samaNilai(String a, String b) =>
    a.replaceAll(',', '.') == b.replaceAll(',', '.');

bool _sebagianBesarDalam(KotakPx e, KotakPx s) {
  final l = math.max(e.x, s.x);
  final t = math.max(e.y, s.y);
  final r = math.min(e.x + e.w, s.x + s.w);
  final b = math.min(e.y + e.h, s.y + s.h);
  if (r <= l || b <= t) return false;
  final luas = e.w * e.h;

  return luas <= 0 || (r - l) * (b - t) / luas >= _bagianDalam;
}

/// Elemen dikelompokkan per baris tulisan (pusat vertikal berdekatan), urut
/// kiri ke kanan, digabung dengan SPASI: "25" + "5" menjadi "25 5" yang
/// ditolak normalisasi (dua nilai), bukan "255".
List<({String teks, double? keyakinan, KotakPx kotak})> _barisElemen(
  List<ElemenHalaman> el,
) {
  if (el.isEmpty) return const [];
  final urut = [...el]
    ..sort(
      (a, b) =>
          (a.kotak.y + a.kotak.h / 2).compareTo(b.kotak.y + b.kotak.h / 2),
    );
  final kelompok = <List<ElemenHalaman>>[];
  for (final e in urut) {
    final cy = e.kotak.y + e.kotak.h / 2;
    if (kelompok.isNotEmpty) {
      final akhir = kelompok.last.last;
      final cyAkhir = akhir.kotak.y + akhir.kotak.h / 2;
      final h = math.max(e.kotak.h, akhir.kotak.h);
      if ((cy - cyAkhir).abs() <= h * 0.5) {
        kelompok.last.add(e);
        continue;
      }
    }
    kelompok.add([e]);
  }

  return [
    for (final g in kelompok)
      () {
        g.sort((a, b) => a.kotak.x.compareTo(b.kotak.x));
        final ks = [for (final e in g) e.keyakinan].nonNulls.toList();
        final x0 = g.map((e) => e.kotak.x).reduce(math.min);
        final y0 = g.map((e) => e.kotak.y).reduce(math.min);
        final x1 = g.map((e) => e.kotak.x + e.kotak.w).reduce(math.max);
        final y1 = g.map((e) => e.kotak.y + e.kotak.h).reduce(math.max);

        return (
          teks: g.map((e) => e.teks).join(' '),
          // Keyakinan baris = yang terlemah; tidak diketahui bila ada yang null.
          keyakinan: ks.length == g.length && ks.isNotEmpty
              ? ks.reduce(math.min)
              : null,
          kotak: (x: x0, y: y0, w: x1 - x0, h: y1 - y0),
        );
      }(),
  ];
}

/// Pusat [e] di dalam [s]?
bool pusatDiDalam(KotakPx e, KotakPx s) {
  final cx = e.x + e.w / 2;
  final cy = e.y + e.h / 2;

  return cx >= s.x && cx < s.x + s.w && cy >= s.y && cy < s.y + s.h;
}
