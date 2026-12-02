import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'pagar_tinta.dart' show PagarTinta;

/// Kenapa [DeteksiCoretan] menandai sebuah potongan.
enum SebabCoretan {
  /// Ada tinta jauh lebih tebal daripada goresan pena di potongan yang sama:
  /// angka ditimpa atau dicoret padat sampai goresannya menjadi gumpalan.
  tintaMenggumpal,

  /// Satu komponen tinta yang rapat dan melebar sampai beberapa kali
  /// tingginya: coretan zigzag yang menyatukan tulisan, atau angka yang saling
  /// menempel sepanjang itu (keduanya tidak layak jadi saran).
  gumpalanMenyambung,
}

/// Hasil [DeteksiCoretan.periksa].
class HasilDeteksiCoretan {
  const HasilDeteksiCoretan({
    required this.coretan,
    this.sebab,
    this.ukuran = 0,
  });

  const HasilDeteksiCoretan.bersih() : this(coretan: false);

  /// `true` = potongan ini TIDAK boleh menjadi saran. Pembaca tidak dipanggil.
  final bool coretan;

  final SebabCoretan? sebab;

  /// Besaran yang memicu, hanya untuk diagnostik dan tes: luas gumpalan
  /// (kelipatan tinggi potongan kuadrat) atau lebar komponen (kelipatan
  /// tingginya sendiri).
  final double ukuran;
}

/// Detektor coretan berbasis piksel pada potongan satu sel.
///
/// Hanya memutuskan satu hal: "potongan ini tampak dicoret, jangan jadikan
/// saran". `true` = potongan tidak dibaca dan selnya merah kosong, teknisi
/// mengetik sendiri. Detektor tidak membaca angka dan tidak menebak apa yang
/// tertulis di bawah coretan. Salah menolak = satu sel diketik teknisi; salah
/// meloloskan = coretan bisa menjadi saran angka.
///
/// Dua sinyal (lihat [SebabCoretan]): tulisan yang ditimpa sampai menggumpal,
/// dan coretan rapat yang menyambung beberapa digit.
///
/// ## Batas yang diketahui
///
/// Tidak ditangkap:
/// - Tinta yang menyentuh tepi potongan tidak dinilai. Di potongan nyata itu
///   hampir selalu sisa garis tabel, bayangan, atau tepi kertas. Akibatnya
///   coretan padat yang mencapai tepi (bercak setinggi potongan, zigzag
///   penuh-tinggi) lolos. Pada potongan nyata berlabel-model (bukan label
///   manusia): menilai tepi menolak 7 dari 95 potongan bersih, tidak menilainya
///   menolak 0 tetapi dua potongan coret/timpa berlabel ikut lolos. n kecil
///   dan potongannya tidak ada di repo, jadi angka ini tidak dapat diulang.
/// - Garis lurus tipis yang memotong tulisan. Aturan garis dibuang: tiga
///   rancangan menolak sekitar separuh potongan nyata yang bersih, karena sisi
///   miring angka "0"/"9" hampir lurus.
/// - Gumpalan selebar satu digit atau kurang (jari-jari di bawah sekitar 0,3
///   tinggi digit), arsir satu digit di potongan besar, dan digit yang ditulis
///   ulang di atasnya sampai goresan menebal merata. Ambang inti gumpalan ikut
///   naik bersama tebal goresan dan dibatasi [jariGumpalanMaks].
/// - Coretan jarang: isi kotak komponennya di bawah [isiMenyambungMin].
///
/// Ditolak walau bersih (arah aman): tiga digit bulat menempel rapat ("888",
/// "000"), garis bawah panjang di bawah angka, dan pena sangat tebal.
///
/// Bacaan yang lolos tetap saran kuning yang dikonfirmasi teknisi.
///
/// ## Ambang SEMENTARA
///
/// Ambang disetel pada potongan sintetis dan dilihat sekilas pada potongan sel
/// nyata. Belum ada foto berlabel manusia: akurasi di kertas asli "belum
/// terukur".
class DeteksiCoretan {
  const DeteksiCoretan._();

  // ---- Garis tabel di tepi ----------------------------------------------

  /// Lebar pita tepi tempat garis tabel dicari (x sisi terpendek potongan,
  /// minimal 3 piksel). Sisa garis sesudah potongan menyusut 6 % hanya selisih
  /// registrasi beberapa piksel.
  static const pitaTepi = 0.14;

  /// Porsi panjang tepi yang harus bertinta agar dianggap garis tabel, dan
  /// kedua UJUNG garis harus bertinta juga (garis tabel menembus ke sudut
  /// potongan, batang digit "1" tidak).
  static const cakupanGarisTepi = 0.92;

  /// Tebal garis tabel maksimum (x tinggi potongan, minimal 4 piksel).
  static const tebalGarisMaks = 0.16;

  // ---- Dua sinyal -------------------------------------------------------

  /// Inti gumpalan = piksel tinta yang jaraknya ke latar (jari-jari lingkaran
  /// terbesar yang masih muat di tinta, tidak bergantung arah goresan)
  /// sekurang-kurangnya [kaliJariGumpalan] kali jari-jari goresan pena di
  /// potongan itu, dan sekurang-kurangnya 2 piksel. Persimpangan dua goresan
  /// tegak lurus hanya sekitar 1,4 kali, jadi "4", "8", dan "5" tidak lolos
  /// ambang ini. Jari-jari goresan = median jari-jari di punggung tinta.
  static const kaliJariGumpalan = 1.8;

  /// Batas atas ambang itu (x tinggi potongan), untuk potongan yang SELURUH
  /// goresannya sudah gemuk.
  static const jariGumpalanMaks = 0.16;

  /// Luas inti gumpalan minimum (x tinggi potongan kuadrat). Tulisan tangan
  /// bersih pada sel nyata tak berlabel hanya mencapai sekitar 0,03 (angka
  /// bertumpuk seperti "8" dan "33"); angka yang ditimpa sampai menggumpal
  /// sekitar 0,09.
  static const luasGumpalanMin = 0.05;

  /// Komponen menyambung bila selebar minimal ini x tingginya sendiri, setinggi
  /// minimal [tinggiMenyambungMin] x tinggi potongan, dan terisi minimal
  /// [isiMenyambungMin] dari kotaknya. Dua angka yang kebetulan bersentuhan
  /// ("25") terisi sekitar 0,25-0,33; coretan zigzag rapat jauh di atas itu.
  static const lebarMenyambungMin = 1.4;
  static const tinggiMenyambungMin = 0.3;
  static const isiMenyambungMin = 0.42;

  static const _kemiringanTepi = [-0.04, -0.02, 0.0, 0.02, 0.04];

  /// `true` bila [potongan] tampak dicoret. Potongan yang terlalu kecil atau
  /// tanpa tinta: `false`.
  static HasilDeteksiCoretan periksa(img.Image potongan) {
    final p = _Peta.dari(potongan);
    if (p == null) return const HasilDeteksiCoretan.bersih();

    // Garis tabel di tepi dibuang DULU: kalau tidak, garis tepi yang
    // menyambung dengan tulisan terbaca sebagai gumpalan lebar.
    final garisTepi = _cariGarisTepi(p);
    for (final g in garisTepi) {
      _hapusGaris(p, p.tinta, g);
    }

    final bintik = math.max(6, (0.004 * p.h * p.h).round());
    final peta = _komponen(p);
    final komp = [
      for (final k in peta.daftar)
        if (k.luas >= bintik) k,
    ];
    if (komp.isEmpty) return const HasilDeteksiCoretan.bersih();

    // Gumpalan dan "menyambung" hanya dinilai pada tinta yang berdiri bebas
    // di dalam potongan. Tinta yang menyentuh tepi hampir selalu garis tabel,
    // bayangan, atau tepi kertas; menilainya menolak potongan bersih (lihat
    // batas yang diketahui di doc kelas).
    final dalam = <int>{
      for (final k in komp)
        if (!k.sentuhTepi) k.id,
    };

    final gumpal = _gumpalan(p, peta.label, dalam);
    if (gumpal != null) {
      return HasilDeteksiCoretan(
        coretan: true,
        sebab: SebabCoretan.tintaMenggumpal,
        ukuran: gumpal,
      );
    }

    for (final k in komp) {
      if (k.sentuhTepi) continue;
      final lebar = k.maxX - k.minX + 1;
      final tinggi = k.maxY - k.minY + 1;
      final isi = k.luas / (lebar * tinggi);
      if (lebar >= lebarMenyambungMin * tinggi &&
          tinggi >= tinggiMenyambungMin * p.h &&
          isi >= isiMenyambungMin) {
        return HasilDeteksiCoretan(
          coretan: true,
          sebab: SebabCoretan.gumpalanMenyambung,
          ukuran: lebar / tinggi,
        );
      }
    }

    return const HasilDeteksiCoretan.bersih();
  }

  // ---- Pencarian dan penghapusan garis tepi -----------------------------

  static int _panjangSumbu(_Peta p, bool mendatar) => mendatar ? p.w : p.h;
  static int _lintangSumbu(_Peta p, bool mendatar) => mendatar ? p.h : p.w;

  static int _indeks(_Peta p, bool mendatar, int sepanjang, int melintang) =>
      mendatar ? melintang * p.w + sepanjang : sepanjang * p.w + melintang;

  static int _tengahGaris(int a0, double miring, int t, int n) =>
      a0 + (miring * (t - n / 2)).round();

  /// Garis tepi pada [p], dicari pada tinta ASLI (tidak ada yang dihapus di
  /// antara pencarian sisi yang berbeda, supaya garis atas yang sudah hilang
  /// tidak menurunkan cakupan garis kiri).
  static List<_Garis> _cariGarisTepi(_Peta p) {
    final hasil = <_Garis>[];
    for (final mendatar in const [true, false]) {
      for (final awal in const [true, false]) {
        final salinan = Uint8List.fromList(p.tinta);
        // Dua lintasan per sisi: garis ganda (dua garis berdekatan).
        for (var lintasan = 0; lintasan < 2; lintasan++) {
          final g = _cariGaris(p, salinan, mendatar: mendatar, awal: awal);
          if (g == null) break;
          hasil.add(g);
          _hapusGaris(p, salinan, g);
        }
      }
    }

    return hasil;
  }

  /// Cakupan tinta di sepanjang garis (a0, miring), toleransi 1 piksel, dan
  /// apakah kedua ujungnya bertinta.
  static ({double cakupan, bool ujungAda}) _cakupan(
    _Peta p,
    Uint8List tinta,
    bool mendatar,
    int a0,
    double miring,
  ) {
    final n = _panjangSumbu(p, mendatar);
    final m = _lintangSumbu(p, mendatar);
    final ujung = math.max(1, (0.04 * n).ceil());
    var kena = 0;
    var ujungAda = true;
    for (var t = 0; t < n; t++) {
      final c = _tengahGaris(a0, miring, t, n);
      var ada = false;
      for (var d = -1; d <= 1; d++) {
        final a = c + d;
        if (a < 0 || a >= m) continue;
        if (tinta[_indeks(p, mendatar, t, a)] == 1) {
          ada = true;
          break;
        }
      }
      if (ada) {
        kena++;
      } else if (t < ujung || t >= n - ujung) {
        ujungAda = false;
      }
    }

    return (cakupan: kena / n, ujungAda: ujungAda);
  }

  static _Garis? _cariGaris(
    _Peta p,
    Uint8List tinta, {
    required bool mendatar,
    required bool awal,
  }) {
    final m = _lintangSumbu(p, mendatar);
    final n = _panjangSumbu(p, mendatar);
    final pita = math.max(3, (pitaTepi * math.min(p.w, p.h)).round());
    final dari = awal ? 0 : m - pita;
    final sampai = awal ? pita : m;

    var terbaik = 0.0;
    int? a0Terbaik;
    var miringTerbaik = 0.0;
    for (var a0 = dari; a0 < sampai; a0++) {
      for (final s in _kemiringanTepi) {
        final c = _cakupan(p, tinta, mendatar, a0, s);
        if (!c.ujungAda) continue;
        if (c.cakupan > terbaik) {
          terbaik = c.cakupan;
          a0Terbaik = a0;
          miringTerbaik = s;
        }
      }
    }
    if (a0Terbaik == null || terbaik < cakupanGarisTepi) return null;

    // Tebal garis = median panjang gugus tinta yang dilalui garis.
    final batas = math.max(4, (tebalGarisMaks * p.h).round());
    final tebal = <int>[];
    for (var t = 0; t < n; t++) {
      final c = _tengahGaris(a0Terbaik, miringTerbaik, t, n);
      final gugus = _gugusDekat(p, tinta, mendatar, t, c, batas * 2);
      if (gugus != null) tebal.add(gugus.$2 - gugus.$1 + 1);
    }
    if (tebal.isEmpty) return null;
    tebal.sort();
    final median = tebal[tebal.length ~/ 2];
    if (median > batas) return null;

    return _Garis(
      mendatar: mendatar,
      a0: a0Terbaik,
      miring: miringTerbaik,
      tebal: median,
    );
  }

  /// Gugus tinta berurutan (melintang) yang memuat atau paling dekat dengan
  /// [c] (1 piksel) pada posisi [t]; `null` bila tidak ada. Panjang dibatasi
  /// [maks].
  static (int, int)? _gugusDekat(
    _Peta p,
    Uint8List tinta,
    bool mendatar,
    int t,
    int c,
    int maks,
  ) {
    final m = _lintangSumbu(p, mendatar);
    int? pusat;
    for (final d in const [0, -1, 1]) {
      final a = c + d;
      if (a >= 0 && a < m && tinta[_indeks(p, mendatar, t, a)] == 1) {
        pusat = a;
        break;
      }
    }
    if (pusat == null) return null;
    var lo = pusat;
    var hi = pusat;
    while (lo > 0 &&
        hi - lo < maks &&
        tinta[_indeks(p, mendatar, t, lo - 1)] == 1) {
      lo--;
    }
    while (hi < m - 1 &&
        hi - lo < maks &&
        tinta[_indeks(p, mendatar, t, hi + 1)] == 1) {
      hi++;
    }

    return (lo, hi);
  }

  static void _hapusGaris(_Peta p, Uint8List tinta, _Garis g) {
    final n = _panjangSumbu(p, g.mendatar);
    final m = _lintangSumbu(p, g.mendatar);
    final r = (g.tebal / 2).ceil() + 1;
    for (var t = 0; t < n; t++) {
      final c = _tengahGaris(g.a0, g.miring, t, n);
      final gugus = _gugusDekat(p, tinta, g.mendatar, t, c, g.tebal + 2);
      // Gugus tipis (garis itu sendiri): hapus utuh + 1 piksel pinggiran.
      // Gugus tak ketemu atau menyatu dengan tulisan (lebih panjang dari
      // tebal garis): hapus hanya selebar garis di sekitar pusatnya.
      int lo;
      int hi;
      if (gugus != null && gugus.$2 - gugus.$1 + 1 <= g.tebal + 2) {
        lo = gugus.$1 - 1;
        hi = gugus.$2 + 1;
      } else {
        lo = c - r;
        hi = c + r;
      }
      for (var a = math.max(0, lo); a <= math.min(m - 1, hi); a++) {
        tinta[_indeks(p, g.mendatar, t, a)] = 0;
      }
    }
  }

  // ---- Gumpalan dan komponen ----------------------------------------------

  /// Luas inti gumpalan (kelipatan tinggi potongan kuadrat) pada tinta milik
  /// komponen [dalam], atau `null` bila kurang dari [luasGumpalanMin].
  ///
  /// Jarak ke latar dihitung dengan transformasi jarak chamfer 3-4 (satuan
  /// sepertiga piksel): tidak bergantung arah goresan, jadi goresan miring
  /// tidak terbaca lebih tebal daripada yang tegak.
  static double? _gumpalan(_Peta p, Int32List label, Set<int> dalam) {
    if (dalam.isEmpty) return null;
    final w = p.w;
    final h = p.h;

    final mask = Uint8List(w * h);
    for (var i = 0; i < w * h; i++) {
      if (label[i] != 0 && dalam.contains(label[i])) mask[i] = 1;
    }
    final d = _jarakChamfer(mask, w, h);
    final jari = _jariGoresan(d, w, h);
    if (jari <= 0) return null;

    final ambang = math.max(
      2.0,
      math.min(kaliJariGumpalan * jari, jariGumpalanMaks * h),
    );
    final ambangSepertiga = (ambang * 3).ceil();
    var inti = 0;
    for (var i = 0; i < w * h; i++) {
      if (mask[i] == 1 && d[i] >= ambangSepertiga) inti++;
    }
    final luas = inti / (h * h);

    return luas >= luasGumpalanMin ? luas : null;
  }

  static const _tak = 1 << 28;

  /// Transformasi jarak chamfer 3-4 dari tiap piksel tinta ([mask] = 1) ke
  /// piksel latar terdekat, dalam sepertiga piksel; latar = 0. Di luar citra
  /// dianggap bukan latar (tinta yang terpotong tepi tidak dipipihkan).
  static Int32List _jarakChamfer(Uint8List mask, int w, int h) {
    final d = Int32List(w * h);
    for (var i = 0; i < w * h; i++) {
      d[i] = mask[i] == 1 ? _tak : 0;
    }

    int ambil(int x, int y) =>
        x < 0 || y < 0 || x >= w || y >= h ? _tak : d[y * w + x];

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        if (d[i] == 0) continue;
        var v = d[i];
        v = math.min(v, ambil(x - 1, y) + 3);
        v = math.min(v, ambil(x - 1, y - 1) + 4);
        v = math.min(v, ambil(x, y - 1) + 3);
        v = math.min(v, ambil(x + 1, y - 1) + 4);
        d[i] = v;
      }
    }
    for (var y = h - 1; y >= 0; y--) {
      for (var x = w - 1; x >= 0; x--) {
        final i = y * w + x;
        if (d[i] == 0) continue;
        var v = d[i];
        v = math.min(v, ambil(x + 1, y) + 3);
        v = math.min(v, ambil(x + 1, y + 1) + 4);
        v = math.min(v, ambil(x, y + 1) + 3);
        v = math.min(v, ambil(x - 1, y + 1) + 4);
        d[i] = v;
      }
    }

    return d;
  }

  /// Jari-jari goresan pena (piksel) = median jarak di punggung tinta, yaitu
  /// piksel yang tidak punya tetangga dengan jarak lebih besar. 0 bila tidak
  /// ada tinta.
  static double _jariGoresan(Int32List d, int w, int h) {
    final punggung = <int>[];
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final v = d[y * w + x];
        if (v == 0 || v >= _tak) continue;
        var maks = true;
        for (var dy = -1; dy <= 1 && maks; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;
            final xx = x + dx;
            final yy = y + dy;
            if (xx < 0 || yy < 0 || xx >= w || yy >= h) continue;
            final u = d[yy * w + xx];
            if (u < _tak && u > v) {
              maks = false;
              break;
            }
          }
        }
        if (maks) punggung.add(v);
      }
    }
    if (punggung.isEmpty) return 0;
    punggung.sort();

    return punggung[punggung.length ~/ 2] / 3.0;
  }

  static ({List<_Komponen> daftar, Int32List label}) _komponen(_Peta p) {
    final w = p.w;
    final h = p.h;
    final label = Int32List(w * h);
    final tumpukan = Int32List(w * h);
    final hasil = <_Komponen>[];
    for (var awal = 0; awal < w * h; awal++) {
      if (p.tinta[awal] == 0 || label[awal] != 0) continue;
      final id = hasil.length + 1;
      var atas = 0;
      tumpukan[atas++] = awal;
      label[awal] = id;
      var minX = w, maxX = 0, minY = h, maxY = 0, luas = 0;
      while (atas > 0) {
        final i = tumpukan[--atas];
        final y = i ~/ w;
        final x = i - y * w;
        luas++;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
        for (var dy = -1; dy <= 1; dy++) {
          final yy = y + dy;
          if (yy < 0 || yy >= h) continue;
          for (var dx = -1; dx <= 1; dx++) {
            final xx = x + dx;
            if (xx < 0 || xx >= w) continue;
            final j = yy * w + xx;
            if (p.tinta[j] == 1 && label[j] == 0) {
              label[j] = id;
              tumpukan[atas++] = j;
            }
          }
        }
      }
      hasil.add(
        _Komponen(
          id: id,
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          luas: luas,
          sentuhTepi: minX == 0 || minY == 0 || maxX == w - 1 || maxY == h - 1,
        ),
      );
    }

    return (daftar: hasil, label: label);
  }
}

class _Garis {
  const _Garis({
    required this.mendatar,
    required this.a0,
    required this.miring,
    required this.tebal,
  });

  final bool mendatar;
  final int a0;
  final double miring;
  final int tebal;
}

class _Komponen {
  const _Komponen({
    required this.id,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    required this.luas,
    required this.sentuhTepi,
  });

  final int id, minX, maxX, minY, maxY, luas;

  /// Menyentuh salah satu tepi potongan.
  final bool sentuhTepi;
}

/// Peta tinta satu potongan: kertas = persentil 90 abu-abu, tinta = lebih gelap
/// dari `(1 - PagarTinta.batasGelap)` x kertas (ukuran yang sama dengan
/// [PagarTinta]).
class _Peta {
  _Peta(this.w, this.h, this.tinta);

  final int w;
  final int h;

  /// 1 = tinta. Boleh diubah (garis tepi dihapus).
  final Uint8List tinta;

  static _Peta? dari(img.Image c) {
    final w = c.width;
    final h = c.height;
    if (w < 8 || h < 8) return null;

    var a = c;
    if (a.hasPalette || a.format != img.Format.uint8 || a.numChannels != 3) {
      a = a.convert(format: img.Format.uint8, numChannels: 3);
    }
    final b = a.getBytes(order: img.ChannelOrder.rgb);
    final n = w * h;
    final abu = Uint8List(n);
    final hist = List<int>.filled(256, 0);
    for (var i = 0; i < n; i++) {
      final v =
          (b[i * 3] * 299 + b[i * 3 + 1] * 587 + b[i * 3 + 2] * 114 + 500) ~/
          1000;
      abu[i] = v;
      hist[v]++;
    }
    final target = (0.9 * n).ceil();
    var kumulatif = 0;
    var kertas = 255;
    for (var v = 0; v < 256; v++) {
      kumulatif += hist[v];
      if (kumulatif >= target) {
        kertas = v;
        break;
      }
    }
    if (kertas < 1) kertas = 1;

    final batas = (1.0 - PagarTinta.batasGelap) * kertas;
    final tinta = Uint8List(n);
    for (var i = 0; i < n; i++) {
      if (abu[i] < batas) tinta[i] = 1;
    }

    return _Peta(w, h, tinta);
  }
}
