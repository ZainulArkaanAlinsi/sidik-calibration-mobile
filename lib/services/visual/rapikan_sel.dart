import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Kotak piksel (kiri-atas + ukuran) di kanvas hasil perataan.
typedef KotakPx = ({double x, double y, double w, double h});

/// Hasil merapikan satu kotak sel: [luar] = batas sel di garis tabel yang
/// TERDETEKSI (pusat garis), [dalam] = bagian dalam sel tanpa garis tepi (yang
/// dipotong untuk dibaca), [garis] = jumlah tepi (0..4) yang garisnya
/// ditemukan di foto. 0 = tidak ada garis, kotak perkiraan dipakai apa adanya.
typedef SelRapi = ({KotakPx luar, KotakPx dalam, int garis});

/// Struktur tabel DINAMIS: batas tiap sel dicari dari garis tabel di foto
/// yang sudah diratakan, bukan dipercaya dari koordinat perkiraan.
///
/// Kenapa: kotak perkiraan berasal dari SATU homografi (jangkar teks cetak).
/// Kertas di lapangan melengkung/terlipat, jadi baris di tengah tabel bisa
/// bergeser setengah sel atau lebih dari perkiraan — angka dibaca dari sel
/// tetangga, sel terisi terbaca "kosong", dan garis tepi ikut terpotong lalu
/// terbaca "(" atau "l". Di sini tiap tepi sel dicari ulang di sekitar
/// perkiraannya:
///
///  - tepi mendatar = baris piksel yang gelap sepanjang >= [ambangMendatar]
///    lebar sel (tulisan tangan tidak pernah menutup selebar itu);
///  - tepi tegak = kolom piksel gelap sepanjang >= [ambangTegak] TINGGI PENUH
///    sel (garis tabel melintas sampai ke garis atas/bawah; tangkai angka 1
///    tidak);
///  - pencarian hanya +-[jangkauan] ukuran sel, jadi garis sel tetangga tidak
///    terambil;
///  - tepi yang tidak ditemukan mengikuti geseran median sel sebaris/sekolom
///    yang ditemukan (kelengkungan halus), atau perkiraan bila tidak ada.
///
/// Perkiraan koordinat hanya titik awal pencarian; tidak ada koordinat sel
/// yang ditulis tetap per alat. Fungsi murni atas piksel; jalankan di isolate.
class RapikanSel {
  const RapikanSel._();

  static const ambangMendatar = 0.55;
  static const ambangTegak = 0.80;
  static const jangkauan = 0.4;

  /// Rapikan [kotak] (perkiraan) terhadap garis tabel di [citra].
  static List<SelRapi> rapikan(img.Image citra, List<KotakPx> kotak) {
    if (kotak.isEmpty) return const [];
    final peta = _PetaGelap.dari(citra);
    // Kanvas yang sebagian besar gelap (foto kurang cahaya, blok hitam) tidak
    // punya garis yang bisa dibedakan: perkiraan dipakai apa adanya.
    if (peta.porsiGelap > 0.45) {
      return [
        for (final k in kotak)
          (
            luar: k,
            dalam: (
              x: k.x + k.w * 0.06,
              y: k.y + k.h * 0.06,
              w: k.w * 0.88,
              h: k.h * 0.88,
            ),
            garis: 0,
          ),
      ];
    }

    final mentah = <_Tepi>[for (final k in kotak) _cariTepi(peta, k)];

    // Tepi yang tidak ditemukan: geseran median sel sebaris (tepi mendatar)
    // atau sekolom (tepi tegak) yang ditemukan.
    final hasil = <SelRapi>[];
    for (var i = 0; i < kotak.length; i++) {
      final k = kotak[i];
      final t = mentah[i];

      double geserMedian(
        bool Function(KotakPx a) sejajar,
        double? Function(_Tepi t, KotakPx a) geser,
      ) {
        final g = <double>[];
        for (var j = 0; j < kotak.length; j++) {
          if (j == i || !sejajar(kotak[j])) continue;
          final v = geser(mentah[j], kotak[j]);
          if (v != null) g.add(v);
        }
        if (g.isEmpty) return 0;
        g.sort();

        return g[g.length ~/ 2];
      }

      bool sebaris(KotakPx a) =>
          ((a.y + a.h / 2) - (k.y + k.h / 2)).abs() < k.h * 0.5;
      bool sekolom(KotakPx a) =>
          ((a.x + a.w / 2) - (k.x + k.w / 2)).abs() < k.w * 0.5;

      final atas =
          t.atas ??
          (t.bawah != null
              ? t.bawah! - k.h
              : k.y +
                    geserMedian(
                      sebaris,
                      (tt, a) => tt.atas == null ? null : tt.atas! - a.y,
                    ));
      final bawah =
          t.bawah ??
          (t.atas != null
              ? t.atas! + k.h
              : k.y +
                    k.h +
                    geserMedian(
                      sebaris,
                      (tt, a) =>
                          tt.bawah == null ? null : tt.bawah! - (a.y + a.h),
                    ));
      final kiri =
          t.kiri ??
          (t.kanan != null
              ? t.kanan! - k.w
              : k.x +
                    geserMedian(
                      sekolom,
                      (tt, a) => tt.kiri == null ? null : tt.kiri! - a.x,
                    ));
      final kanan =
          t.kanan ??
          (t.kiri != null
              ? t.kiri! + k.w
              : k.x +
                    k.w +
                    geserMedian(
                      sekolom,
                      (tt, a) =>
                          tt.kanan == null ? null : tt.kanan! - (a.x + a.w),
                    ));

      final luar = (x: kiri, y: atas, w: kanan - kiri, h: bawah - atas);
      final tebal = t.tebal;
      // Bagian dalam: di dalam garis (setengah tebal + 1 px), ditambah 4% untuk
      // serpih tinta garis yang buram.
      final insetX = math.max(tebal / 2 + 1, luar.w * 0.04);
      final insetY = math.max(tebal / 2 + 1, luar.h * 0.04);
      final dalam = (
        x: luar.x + insetX,
        y: luar.y + insetY,
        w: math.max(1.0, luar.w - 2 * insetX),
        h: math.max(1.0, luar.h - 2 * insetY),
      );
      hasil.add((luar: luar, dalam: dalam, garis: t.jumlah));
    }

    return hasil;
  }

  static _Tepi _cariTepi(_PetaGelap p, KotakPx k) {
    final rY = k.h * jangkauan;
    final rX = k.w * jangkauan;

    // Rentang x untuk menilai garis mendatar: tengah 80% lebar.
    final x0 = (k.x + k.w * 0.1).round();
    final x1 = (k.x + k.w * 0.9).round();

    // Garis tabel tipis: paling tebal 20% tinggi sel (minimal 6 px).
    final tebalMaks = math.max(6.0, k.h * 0.2);

    final atas = _garisMendatar(p, k.y - rY, k.y + rY, x0, x1, k.y, tebalMaks);
    final bawah = _garisMendatar(
      p,
      k.y + k.h - rY,
      k.y + k.h + rY,
      x0,
      x1,
      k.y + k.h,
      tebalMaks,
    );
    var a = atas?.pos;
    var b = bawah?.pos;
    // Tepi yang terlalu rapat = garis yang sama atau tulisan; buang yang lebih
    // lemah.
    // Tinggi hasil harus masuk akal (50-150% perkiraan); kalau tidak, tepi
    // yang lebih lemah dibuang.
    if (a != null && b != null && (b - a < k.h * 0.5 || b - a > k.h * 1.5)) {
      if (atas!.skor >= bawah!.skor) {
        b = null;
      } else {
        a = null;
      }
    }

    // Garis tegak dinilai sepanjang TINGGI PENUH sel yang sudah dirapikan.
    final yAtas = a ?? (b != null ? b - k.h : k.y);
    final yBawah = b ?? (a != null ? a + k.h : k.y + k.h);
    final y0 = yAtas.round();
    final y1 = yBawah.round();

    final kiri = _garisTegak(p, k.x - rX, k.x + rX, y0, y1, k.x, tebalMaks);
    final kanan = _garisTegak(
      p,
      k.x + k.w - rX,
      k.x + k.w + rX,
      y0,
      y1,
      k.x + k.w,
      tebalMaks,
    );
    var l = kiri?.pos;
    var r = kanan?.pos;
    if (l != null && r != null && (r - l < k.w * 0.5 || r - l > k.w * 1.5)) {
      if (kiri!.skor >= kanan!.skor) {
        r = null;
      } else {
        l = null;
      }
    }

    final tebal = [
      if (a != null) atas!.tebal,
      if (b != null) bawah!.tebal,
      if (l != null) kiri!.tebal,
      if (r != null) kanan!.tebal,
    ];

    return _Tepi(
      atas: a,
      bawah: b,
      kiri: l,
      kanan: r,
      tebal: tebal.isEmpty ? 2.0 : tebal.reduce(math.max).toDouble(),
    );
  }

  /// Garis mendatar terkuat di y ∈ [ya, yb]: porsi kolom x0..x1 yang gelap
  /// (toleransi miring +-1 px). Seri = yang terdekat ke [harap].
  static _Garis? _garisMendatar(
    _PetaGelap p,
    double ya,
    double yb,
    int x0,
    int x1,
    double harap,
    double tebalMaks,
  ) {
    final a = math.max(1, ya.round());
    final b = math.min(p.h - 2, yb.round());
    final lx0 = math.max(0, x0);
    final lx1 = math.min(p.w - 1, x1);
    if (b < a || lx1 - lx0 < 4) return null;

    final skor = <int, double>{};
    for (var y = a; y <= b; y++) {
      var n = 0;
      for (var x = lx0; x <= lx1; x++) {
        if (p.gelap(x, y) || p.gelap(x, y - 1) || p.gelap(x, y + 1)) n++;
      }
      skor[y] = n / (lx1 - lx0 + 1);
    }

    return _puncak(skor, ambangMendatar, harap, tebalMaks);
  }

  static _Garis? _garisTegak(
    _PetaGelap p,
    double xa,
    double xb,
    int y0,
    int y1,
    double harap,
    double tebalMaks,
  ) {
    final a = math.max(1, xa.round());
    final b = math.min(p.w - 2, xb.round());
    final ly0 = math.max(0, y0);
    final ly1 = math.min(p.h - 1, y1);
    if (b < a || ly1 - ly0 < 4) return null;

    final skor = <int, double>{};
    for (var x = a; x <= b; x++) {
      var n = 0;
      for (var y = ly0; y <= ly1; y++) {
        if (p.gelap(x, y) || p.gelap(x - 1, y) || p.gelap(x + 1, y)) n++;
      }
      skor[x] = n / (ly1 - ly0 + 1);
    }

    return _puncak(skor, ambangTegak, harap, tebalMaks);
  }

  /// Garis = deretan bersambung dengan skor >= [ambang] yang TIPIS (paling
  /// tebal [tebalMaks] px) dan TAJAM (skor dua piksel di luar kedua ujungnya
  /// < 60% puncaknya). Blok tinta, angka yang ditebalkan, dan tulisan padat
  /// tidak tipis/tajam, jadi tidak pernah dikira garis tabel. Dari yang sah:
  /// skor tertinggi; seri (selisih <= 5%) = yang terdekat ke [harap].
  static _Garis? _puncak(
    Map<int, double> skor,
    double ambang,
    double harap,
    double tebalMaks,
  ) {
    if (skor.isEmpty) return null;
    final kunci = skor.keys.toList()..sort();

    final calon = <_Garis>[];
    var i = 0;
    while (i < kunci.length) {
      if (skor[kunci[i]]! < ambang) {
        i++;
        continue;
      }
      var j = i;
      while (j + 1 < kunci.length &&
          kunci[j + 1] == kunci[j] + 1 &&
          skor[kunci[j + 1]]! >= ambang) {
        j++;
      }
      final awal = kunci[i], akhir = kunci[j];
      var maks = 0.0;
      for (var k = awal; k <= akhir; k++) {
        maks = math.max(maks, skor[k]!);
      }
      final lebar = akhir - awal + 1;
      final luarKiri = skor[awal - 2] ?? 0;
      final luarKanan = skor[akhir + 2] ?? 0;
      final tajam = luarKiri < maks * 0.6 && luarKanan < maks * 0.6;
      if (lebar <= tebalMaks && tajam) {
        // Skor memakai toleransi +-1 px: lebar deretan = tebal + 2.
        calon.add(_Garis((awal + akhir) / 2, maks, math.max(1, lebar - 2)));
      }
      i = j + 1;
    }
    if (calon.isEmpty) return null;

    final terbaik = calon.map((g) => g.skor).reduce(math.max);
    _Garis? pilih;
    for (final g in calon) {
      if (g.skor < terbaik * 0.95) continue;
      if (pilih == null || (g.pos - harap).abs() < (pilih.pos - harap).abs()) {
        pilih = g;
      }
    }

    return pilih;
  }
}

class _Garis {
  _Garis(this.pos, this.skor, this.tebal);

  final double pos;
  final double skor;
  final int tebal;
}

class _Tepi {
  _Tepi({
    required this.atas,
    required this.bawah,
    required this.kiri,
    required this.kanan,
    required this.tebal,
  });

  final double? atas;
  final double? bawah;
  final double? kiri;
  final double? kanan;
  final double tebal;

  int get jumlah =>
      (atas != null ? 1 : 0) +
      (bawah != null ? 1 : 0) +
      (kiri != null ? 1 : 0) +
      (kanan != null ? 1 : 0);
}

/// Peta piksel gelap satu kanvas (ambang Otsu atas luminans), dibuat sekali.
class _PetaGelap {
  _PetaGelap(this.w, this.h, this.bit, this.porsiGelap);

  final int w;
  final int h;
  final Uint8List bit;
  final double porsiGelap;

  bool gelap(int x, int y) =>
      x >= 0 && y >= 0 && x < w && y < h && bit[y * w + x] == 1;

  static _PetaGelap dari(img.Image c) {
    final w = c.width, h = c.height;
    final lum = Uint8List(w * h);
    final histo = List<int>.filled(256, 0);
    if (c.format == img.Format.uint8 && !c.hasPalette && c.numChannels >= 3) {
      // Jalur cepat (kanvas perataan: uint8 RGB): baca bita langsung.
      final b = c.toUint8List();
      final n = c.numChannels;
      final stride = c.rowStride;
      var i = 0;
      for (var y = 0; y < h; y++) {
        var o = y * stride;
        for (var x = 0; x < w; x++, o += n) {
          final l = (77 * b[o] + 150 * b[o + 1] + 29 * b[o + 2]) >> 8;
          lum[i++] = l;
          histo[l]++;
        }
      }
    } else {
      var i = 0;
      for (final p in c) {
        final l = (p.luminanceNormalized * 255).round().clamp(0, 255);
        lum[i++] = l;
        histo[l]++;
      }
    }
    final ambang = math.min(_otsu(histo, w * h), 170);
    final bit = Uint8List(w * h);
    var gelap = 0;
    for (var k = 0; k < lum.length; k++) {
      if (lum[k] <= ambang) {
        bit[k] = 1;
        gelap++;
      }
    }

    return _PetaGelap(w, h, bit, lum.isEmpty ? 0 : gelap / lum.length);
  }

  static int _otsu(List<int> histo, int total) {
    var sum = 0.0;
    for (var t = 0; t < 256; t++) {
      sum += t * histo[t];
    }
    var sumB = 0.0, wB = 0, maks = 0.0, ambang = 128;
    for (var t = 0; t < 256; t++) {
      wB += histo[t];
      if (wB == 0) continue;
      final wF = total - wB;
      if (wF == 0) break;
      sumB += t * histo[t];
      final mB = sumB / wB;
      final mF = (sum - sumB) / wF;
      final antar = wB * wF * (mB - mF) * (mB - mF);
      if (antar > maks) {
        maks = antar;
        ambang = t;
      }
    }

    return ambang;
  }
}
