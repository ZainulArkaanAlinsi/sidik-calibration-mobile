import 'dart:math' as math;

import '../../models/worksheet_template.dart' show SelTemplateAsli;
import '../registrasi_jangkar_teks.dart' show Homografi, Titik;
import 'deteksi_grid_tanpa_templat.dart';

/// Pemetaan halaman templat (point) ke foto (piksel) yang diturunkan dari
/// garis tabel, bukan dari jangkar teks.
typedef PetaGrid = ({
  Homografi templateKeFoto,
  Homografi fotoKeTemplate,

  /// Jumlah titik potong garis yang dipakai menghitung [templateKeFoto].
  int jumlahTitik,

  /// Jarak terjauh (piksel foto) antara titik potong garis di foto dan
  /// proyeksi titik templatnya.
  double residualMaksPx,
});

/// Cadangan perataan saat jangkar teks gagal (terlalu sedikit atau tidak
/// menyebar): cocokkan garis tabel yang ditemukan [DeteksiGridTanpaTemplat]
/// dengan batas kotak sel tabel di templat server.
///
/// Pengetahuan "sel mana milik field mana" datang dari TEMPLAT, bukan
/// tebakan: tiap batas kotak sel templat (kiri/kanan, atas/bawah) wajib jatuh
/// di garis yang ditemukan, dengan satu skala dan geseran per sumbu. Garis
/// lain di foto (kolom label, baris judul tabel) boleh ada dan dilewati.
///
/// MENOLAK (`null`) bila ragu, tidak pernah memilih:
/// - garis kurang dari batas templat, atau ada batas yang tidak bertemu garis;
/// - penempatan yang cocok dengan garis (skala mendatar dan tegak disyaratkan
///   sama, selisih paling banyak [selisihSkalaMaks]) tidak didukung paling
///   sedikit [dukunganMin] tulisan cetak yang terbaca, atau dukungan terbanyak
///   seri. Berlaku JUGA bila hanya satu penempatan cocok: garis tepi yang
///   hilang ditambah baris judul setinggi baris isi bisa membuat penempatan
///   tergeser satu baris jadi "satu-satunya" (temuan peninjau PR #268), dan
///   foto terbalik tetap menghasilkan garis yang urut naik. Hanya tulisan
///   cetak di tempatnya yang membedakan;
/// - homografi dari semua titik potong meleset lebih dari [bagianToleransi]
///   jarak sel terkecil di foto.
///
/// Batas yang diketahui: akurasi di foto lab asli BELUM TERUKUR (uji hanya
/// gambar sintetis). Hasil baca lewat jalur ini tetap usulan yang wajib
/// dikonfirmasi teknisi, dan ditandai `HasilBacaAsli.geometriDariGrid`.
class GeometriDariGrid {
  const GeometriDariGrid._();

  /// Toleransi cocok satu batas ke garis, sebagai bagian dari jarak batas
  /// terdekat di sumbu itu. Di bawah 0,5 supaya satu batas tidak bisa
  /// bertemu dua garis tetangga.
  static const bagianToleransi = 0.25;

  /// Selisih relatif terbesar antara skala sumbu mendatar dan tegak. Kertas
  /// tidak berubah rasio sisinya; kemiringan dalam bidang sudah diluruskan
  /// detektor.
  static const selisihSkalaMaks = 0.1;

  /// Dua batas templat yang lebih dekat dari ini (point) dianggap satu garis
  /// (sel bertetangga berbagi tepi, selisih pembulatan server).
  static const gabungPt = 1.0;

  /// Jarak terjauh (point halaman) antara jangkar teks templat dan kata yang
  /// sama di foto supaya kata itu dihitung MENDUKUNG satu penempatan. Satu
  /// baris tabel (sekitar 20 pt) jauh di atasnya, jadi geser satu baris tidak
  /// ikut didukung.
  static const jangkarDekatPt = 6.0;

  /// Dukungan jangkar minimal supaya satu penempatan garis diterima, termasuk
  /// bila hanya satu penempatan yang cocok.
  static const dukunganMin = 2;

  /// [jangkar] = pasangan tulisan cetak templat (point) dan kata yang sama di
  /// foto (piksel), biasanya calon jangkar yang terlalu sedikit untuk
  /// perataan penuh. Wajib mendukung penempatan yang diterima (paling sedikit
  /// [dukunganMin], tanpa seri), juga saat hanya satu penempatan cocok.
  static PetaGrid? petakan({
    required HasilGridTanpaTemplat grid,
    required List<SelTemplateAsli> sel,
    required ({double w, double h}) halamanPt,
    List<({Titik template, Titik foto})> jangkar = const [],
  }) {
    final xs = <double>[], ys = <double>[];
    for (final s in sel) {
      final k = s.kotak;
      if (k == null) return null;
      xs
        ..add(k.x * halamanPt.w)
        ..add((k.x + k.w) * halamanPt.w);
      ys
        ..add(k.y * halamanPt.h)
        ..add((k.y + k.h) * halamanPt.h);
    }

    final batasX = _gabung(xs), batasY = _gabung(ys);
    if (batasX.length < 2 || batasY.length < 2) return null;

    final cocokX = _cocokSumbu(batasX, grid.posisiGarisTegak);
    final cocokY = _cocokSumbu(batasY, grid.posisiGarisMendatar);

    final calon = <PetaGrid>[
      for (final cx in cocokX)
        for (final cy in cocokY)
          if ((cx.skala / cy.skala - 1).abs() <= selisihSkalaMaks)
            ?_peta(grid, batasX, batasY, cx.indeks, cy.indeks),
    ];
    if (calon.isEmpty) return null;

    // Pilih HANYA bila tulisan cetak jelas mendukung satu penempatan, juga saat
    // calonnya cuma satu. Seri atau dukungan kurang = menolak.
    int dukungan(PetaGrid p) {
      var n = 0;
      for (final j in jangkar) {
        final t = p.fotoKeTemplate.terapkan(j.foto);
        if (t != null && _jarak(t, j.template) <= jangkarDekatPt) n++;
      }
      return n;
    }

    final skor = [for (final p in calon) dukungan(p)];
    final terbaik = skor.reduce(math.max);
    if (terbaik < dukunganMin) return null;
    if (skor.where((s) => s == terbaik).length != 1) return null;

    return calon[skor.indexOf(terbaik)];
  }

  /// Homografi dari semua titik potong satu penempatan, atau `null` bila
  /// melesetnya lebih dari [bagianToleransi] jarak sel terkecil di foto.
  static PetaGrid? _peta(
    HasilGridTanpaTemplat grid,
    List<double> batasX,
    List<double> batasY,
    List<int> indeksX,
    List<int> indeksY,
  ) {
    final sumber = <Titik>[], tujuan = <Titik>[];
    for (var a = 0; a < batasY.length; a++) {
      for (var b = 0; b < batasX.length; b++) {
        sumber.add((x: batasX[b], y: batasY[a]));
        tujuan.add(grid.titik(indeksY[a], indeksX[b]));
      }
    }

    final h = Homografi.kuadratTerkecil(sumber, tujuan);
    final balik = h?.invers();
    if (h == null || balik == null) return null;

    // Jarak sel terkecil di FOTO, diukur di titik potong yang dipakai.
    var selMin = double.infinity;
    Titik t(int a, int b) => tujuan[a * batasX.length + b];
    for (var a = 0; a < batasY.length; a++) {
      for (var b = 0; b < batasX.length; b++) {
        if (b + 1 < batasX.length) {
          selMin = math.min(selMin, _jarak(t(a, b), t(a, b + 1)));
        }
        if (a + 1 < batasY.length) {
          selMin = math.min(selMin, _jarak(t(a, b), t(a + 1, b)));
        }
      }
    }

    var residualMaks = 0.0;
    for (var i = 0; i < sumber.length; i++) {
      final p = h.terapkan(sumber[i]);
      if (p == null) return null;
      residualMaks = math.max(residualMaks, _jarak(p, tujuan[i]));
    }
    if (residualMaks > selMin * bagianToleransi) return null;

    return (
      templateKeFoto: h,
      fotoKeTemplate: balik,
      jumlahTitik: sumber.length,
      residualMaksPx: residualMaks,
    );
  }

  static double _jarak(Titik a, Titik b) =>
      math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2));

  /// Urutkan dan gabungkan batas yang berjarak <= [gabungPt] (rata-rata).
  static List<double> _gabung(List<double> nilai) {
    final urut = [...nilai]..sort();
    final hasil = <double>[];
    final kelompok = <double>[];
    for (final v in urut) {
      if (kelompok.isNotEmpty && v - kelompok.last > gabungPt) {
        hasil.add(kelompok.reduce((a, b) => a + b) / kelompok.length);
        kelompok.clear();
      }
      kelompok.add(v);
    }
    if (kelompok.isNotEmpty) {
      hasil.add(kelompok.reduce((a, b) => a + b) / kelompok.length);
    }

    return hasil;
  }

  /// Semua penempatan batas templat [t] (point, urut naik) ke garis [g]
  /// (piksel kerja, urut naik): batas pertama dan terakhir ditaruh di
  /// sepasang garis, sisanya wajib jatuh di garis berbeda dalam toleransi.
  static List<({double skala, List<int> indeks})> _cocokSumbu(
    List<double> t,
    List<double> g,
  ) {
    if (g.length < t.length) return const [];

    var jarakMin = double.infinity;
    for (var k = 1; k < t.length; k++) {
      jarakMin = math.min(jarakMin, t[k] - t[k - 1]);
    }
    final rentang = t.last - t.first;

    final hasil = <({double skala, List<int> indeks})>[];
    for (var i = 0; i < g.length; i++) {
      for (var j = i + 1; j < g.length; j++) {
        final skala = (g[j] - g[i]) / rentang;
        final geser = g[i] - skala * t.first;
        final tol = math.max(1.5, bagianToleransi * jarakMin * skala);

        final indeks = <int>[];
        var lolos = true;
        for (final v in t) {
          final p = skala * v + geser;
          var n = -1;
          var dMin = double.infinity;
          for (var m = 0; m < g.length; m++) {
            final d = (g[m] - p).abs();
            if (d < dMin) {
              dMin = d;
              n = m;
            }
          }
          if (dMin > tol || (indeks.isNotEmpty && n <= indeks.last)) {
            lolos = false;
            break;
          }
          indeks.add(n);
        }
        if (lolos) hasil.add((skala: skala, indeks: indeks));
      }
    }

    return hasil;
  }
}
