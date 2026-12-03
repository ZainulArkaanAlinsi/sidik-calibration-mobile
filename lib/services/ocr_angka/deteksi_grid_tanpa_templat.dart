import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Titik di foto asli, dalam piksel.
typedef TitikGrid = ({double x, double y});

/// Garis tabel yang ditemukan [DeteksiGridTanpaTemplat.cari] di sebuah foto.
///
/// Garis dicari pada kerangka foto yang diputar [sudutDerajat] (kemiringan
/// kertas). [titik] dan [pojokSel] mengembalikan koordinat di foto ASLI,
/// jadi pemanggil tidak perlu tahu soal putaran itu.
class HasilGridTanpaTemplat {
  const HasilGridTanpaTemplat._({
    required this.sudutDerajat,
    required List<double> garisBaris,
    required List<double> garisKolom,
    required double skala,
    required double sudutRad,
  }) : _garisBaris = garisBaris,
       _garisKolom = garisKolom,
       _skala = skala,
       _sudutRad = sudutRad;

  /// Kemiringan kertas yang terdeteksi, derajat. Positif = isi foto berputar
  /// searah jarum jam dari tegak.
  final double sudutDerajat;

  final List<double> _garisBaris;
  final List<double> _garisKolom;
  final double _skala;
  final double _sudutRad;

  /// Jumlah garis mendatar dan tegak yang ditemukan (selalu >= 2).
  int get jumlahGarisMendatar => _garisBaris.length;
  int get jumlahGarisTegak => _garisKolom.length;

  /// Jumlah baris dan kolom sel (jumlah garis dikurangi satu).
  int get baris => _garisBaris.length - 1;
  int get kolom => _garisKolom.length - 1;

  /// Posisi garis mendatar dan tegak (urut naik) pada kerangka KERJA yang
  /// diputar [sudutDerajat] dan diperkecil. Satuannya piksel kerja, bukan
  /// piksel foto; hanya untuk mencocokkan POLA jarak antargaris
  /// (`geometri_dari_grid.dart`). Koordinat foto tetap lewat [titik].
  List<double> get posisiGarisMendatar => List.unmodifiable(_garisBaris);
  List<double> get posisiGarisTegak => List.unmodifiable(_garisKolom);

  /// Titik potong garis mendatar ke-[garisMendatar] dengan garis tegak
  /// ke-[garisTegak] (urutan dari atas dan dari kiri), di foto asli.
  TitikGrid titik(int garisMendatar, int garisTegak) {
    final xr = _garisKolom[garisTegak];
    final yr = _garisBaris[garisMendatar];
    final c = math.cos(_sudutRad), s = math.sin(_sudutRad);

    // Pusat piksel kerja ke indeks piksel foto asli (skala 1 = tanpa geser).
    return (
      x: ((xr * c - yr * s) + 0.5) * _skala - 0.5,
      y: ((yr * c + xr * s) + 0.5) * _skala - 0.5,
    );
  }

  /// Empat pojok sel [baris] x [kolom] di foto asli, urut kiri-atas,
  /// kanan-atas, kanan-bawah, kiri-bawah. Cukup untuk meratakan satu sel
  /// (homografi) tanpa templat geometri.
  List<TitikGrid> pojokSel(int baris, int kolom) => [
    titik(baris, kolom),
    titik(baris, kolom + 1),
    titik(baris + 1, kolom + 1),
    titik(baris + 1, kolom),
  ];
}

/// Cadangan untuk formulir yang tidak punya pasangan geometri valid dari
/// templat (jangkar teks kurang, formulir belum terdaftar): cari garis tabel
/// langsung dari foto, hanya dengan paket `image`. Tanpa OpenCV, tanpa
/// jaringan.
///
/// Cara kerja: gambar diperkecil, piksel gelap diambil (ambang Otsu), lalu
/// kemiringan kertas dicari lewat sudut yang membuat garis mendatar dan tegak
/// paling tajam menumpuk pada profil proyeksi. Pada sudut itu, garis = puncak
/// profil yang cukup tinggi dan tipis.
///
/// BATAS yang diketahui, jangan dilupakan pemanggil:
/// - Hanya menemukan GARIS. Menentukan sel mana milik field mana tetap butuh
///   pengetahuan formulir; ini tidak menebaknya.
/// - Kemiringan dalam bidang (hingga [sudutMaksDerajat]). Foto dengan
///   perspektif kuat (kertas melengkung, sudut ambil miring) belum
///   ditangani, garisnya tidak lurus.
/// - Kertas dengan beberapa tabel berukuran beda: garis tabel yang jauh
///   lebih pendek dari yang terpanjang dilewati.
/// - Akurasi di foto lab asli BELUM TERUKUR. Tes hanya memakai gambar
///   sintetis. Dipakai alur pindai HANYA sebagai cadangan saat jangkar teks
///   gagal, lewat `geometri_dari_grid.dart` (pola garis wajib cocok dengan
///   kotak sel templat, satu-satunya); hasilnya tetap usulan yang wajib
///   dikonfirmasi teknisi.
class DeteksiGridTanpaTemplat {
  const DeteksiGridTanpaTemplat._();

  /// Sisi terpanjang gambar kerja. Garis tabel kertas tetap tampak (1-3 px)
  /// di ukuran ini.
  static const sisiKerja = 900;

  /// Kemiringan terbesar yang dicari, derajat (ke dua arah).
  static const sudutMaksDerajat = 4.0;

  /// Puncak profil dianggap garis bila tingginya >= bagian ini dari puncak
  /// tertinggi.
  static const _bagianPuncak = 0.6;

  /// Garis terpanjang minimal selebar bagian ini dari sisi tegak lurusnya.
  /// Di bawahnya: tidak ada tabel, hanya teks atau noda.
  static const _bagianSisiMin = 0.25;

  /// Garis lebih tebal dari ini (piksel kerja, sesudah penghalusan tiga
  /// kotak) = blok tinta atau baris tulisan, bukan garis.
  static const _tebalMaks = 8;

  /// Kotak di kiri dan kanan inti puncak (tiga kotak) harus paling banyak
  /// sebesar bagian ini dari intinya. Garis tabel tajam; baris tulisan padat
  /// di kedua sisi.
  static const _bagianTepiMaks = 0.5;

  /// Kontras minimal (selisih terang-gelap, 0..1) supaya ambang Otsu berarti.
  static const _kontrasMin = 0.25;

  /// Terlalu banyak piksel gelap = foto gelap atau blok hitam, bukan kertas.
  static const _gelapMaks = 0.35;

  /// Satu garis mendatar dan tegak paling sedikit, supaya ada satu sel.
  static const _garisMin = 2;

  /// Cari garis tabel. `null` = tidak ada grid yang bisa dipercaya (kertas
  /// kosong, tanpa kontras, kurang dari dua garis pada salah satu arah).
  /// Berat di piksel; jalankan di `Isolate`.
  static HasilGridTanpaTemplat? cari(img.Image foto) {
    if (foto.width < 40 || foto.height < 40) return null;

    final sisi = math.max(foto.width, foto.height);
    final skala = sisi > sisiKerja ? sisi / sisiKerja : 1.0;
    final lebar = math.max(1, (foto.width / skala).round());
    final tinggi = math.max(1, (foto.height / skala).round());

    final titik = _pikselGelap(foto, lebar, tinggi);
    if (titik == null) return null;

    final sudut = _cariSudut(titik, lebar, tinggi);
    final rad = sudut * math.pi / 180;

    final profil = _profil(titik, lebar, tinggi, rad);
    final ruang = _ruang(lebar, tinggi);
    final baris = _garis(profil.baris, lebar, ruang);
    final kolom = _garis(profil.kolom, tinggi, ruang);
    if (baris.length < _garisMin || kolom.length < _garisMin) return null;

    return HasilGridTanpaTemplat._(
      sudutDerajat: sudut,
      garisBaris: baris,
      garisKolom: kolom,
      skala: skala,
      sudutRad: rad,
    );
  }

  /// Koordinat (x, y) berurutan piksel gelap pada gambar kerja [w] x [h],
  /// `null` bila gambar tidak layak dianalisis.
  ///
  /// Memperkecil dengan mengambil piksel TERGELAP tiap blok, bukan rata-rata:
  /// garis tipis di foto besar tidak memudar menjadi abu-abu yang lolos atau
  /// tidak lolos ambang tergantung ia jatuh di batas blok atau tidak.
  static Int32List? _pikselGelap(img.Image g, int w, int h) {
    // Terang 0..255 sebagai bilangan bulat: perbandingan dengan ambang Otsu
    // harus tepat, tanpa selisih pembulatan desimal.
    final lum = Uint8List(w * h)..fillRange(0, w * h, 255);
    final gw = g.width, gh = g.height;

    var x = 0, y = 0;
    for (final p in g) {
      final l = (p.luminanceNormalized * 255).round().clamp(0, 255);
      final k = (y * h ~/ gh) * w + (x * w ~/ gw);
      if (l < lum[k]) lum[k] = l;
      if (++x == gw) {
        x = 0;
        y++;
      }
    }

    var terang = 0, gelap = 255;
    final histo = List<int>.filled(256, 0);
    for (final l in lum) {
      if (l > terang) terang = l;
      if (l < gelap) gelap = l;
      histo[l]++;
    }
    if ((terang - gelap) / 255 < _kontrasMin) return null;

    final ambang = _otsu(histo, w * h);

    final hasil = <int>[];
    for (var yy = 0; yy < h; yy++) {
      for (var xx = 0; xx < w; xx++) {
        if (lum[yy * w + xx] <= ambang) {
          hasil
            ..add(xx)
            ..add(yy);
        }
      }
    }
    final n = hasil.length ~/ 2;
    if (n == 0 || n / (w * h) > _gelapMaks) return null;

    return Int32List.fromList(hasil);
  }

  /// Ambang Otsu pada histogram 256 kotak: maksimum varians antar-kelas.
  static int _otsu(List<int> histo, int total) {
    var jumlah = 0.0;
    for (var t = 0; t < 256; t++) {
      jumlah += t * histo[t];
    }

    var jumlahLatar = 0.0, bobotLatar = 0, terbaik = 0.0, ambang = 0;
    for (var t = 0; t < 256; t++) {
      bobotLatar += histo[t];
      if (bobotLatar == 0) continue;
      final bobotDepan = total - bobotLatar;
      if (bobotDepan == 0) break;

      jumlahLatar += t * histo[t];
      final mLatar = jumlahLatar / bobotLatar;
      final mDepan = (jumlah - jumlahLatar) / bobotDepan;
      final v = bobotLatar * bobotDepan * (mLatar - mDepan) * (mLatar - mDepan);
      if (v > terbaik) {
        terbaik = v;
        ambang = t;
      }
    }

    return ambang;
  }

  /// Sudut (derajat) yang membuat profil baris dan kolom paling runcing.
  /// Kasar tiap 0,5 derajat lalu halus tiap 0,1 di sekitar yang terbaik.
  static double _cariSudut(Int32List titik, int lebar, int tinggi) {
    double skor(double derajat) {
      final p = _profil(titik, lebar, tinggi, derajat * math.pi / 180);
      var s = 0.0;
      for (final v in p.baris) {
        s += v.toDouble() * v;
      }
      for (final v in p.kolom) {
        s += v.toDouble() * v;
      }

      return s;
    }

    var terbaik = 0.0, skorTerbaik = skor(0);
    for (var d = -sudutMaksDerajat; d <= sudutMaksDerajat + 1e-9; d += 0.5) {
      final s = skor(d);
      if (s > skorTerbaik * 1.0001) {
        skorTerbaik = s;
        terbaik = d;
      }
    }

    final pusat = terbaik;
    for (var d = pusat - 0.5; d <= pusat + 0.5 + 1e-9; d += 0.1) {
      final s = skor(d);
      if (s > skorTerbaik * 1.0001) {
        skorTerbaik = s;
        terbaik = d;
      }
    }

    return double.parse(terbaik.toStringAsFixed(1));
  }

  /// Ruang di tepi profil untuk koordinat yang tergeser oleh putaran.
  static int _ruang(int lebar, int tinggi) =>
      (math.max(lebar, tinggi) * math.sin(sudutMaksDerajat * math.pi / 180))
          .ceil() +
      4;

  /// Profil proyeksi pada kerangka yang diputar [rad]: `baris[b]` = jumlah
  /// piksel gelap dengan y' = y cos - x sin jatuh di kotak b; `kolom` untuk
  /// x' = x cos + y sin. Indeks sudah digeser [_ruang] supaya tak negatif.
  static ({Int32List baris, Int32List kolom}) _profil(
    Int32List titik,
    int lebar,
    int tinggi,
    double rad,
  ) {
    final ruang = _ruang(lebar, tinggi);
    final baris = Int32List(tinggi + 2 * ruang);
    final kolom = Int32List(lebar + 2 * ruang);
    final c = math.cos(rad), s = math.sin(rad);

    for (var i = 0; i < titik.length; i += 2) {
      final x = titik[i], y = titik[i + 1];
      baris[(y * c - x * s).round() + ruang]++;
      kolom[(x * c + y * s).round() + ruang]++;
    }

    return (baris: baris, kolom: kolom);
  }

  /// Posisi garis (pada kerangka berputar, tanpa geseran ruang) dari satu
  /// profil. [sisiTegakLurus] = panjang sisi yang garisnya membentang;
  /// [ruang] = geseran indeks yang dipakai [_profil].
  static List<double> _garis(Int32List profil, int sisiTegakLurus, int ruang) {
    final n = profil.length;

    // Terbesar dari tiga kotak bertetangga (bukan jumlahnya): garis 1 px
    // dan garis 2 px yang terbelah di dua kotak sama-sama dinilai sebesar
    // panjangnya, jadi satu garis tidak lolos sedangkan garis sejenis
    // gugur hanya karena jatuh di batas kotak.
    final halus = List<int>.filled(n, 0);
    var puncak = 0;
    for (var i = 0; i < n; i++) {
      final v = math.max(
        profil[i],
        math.max(i > 0 ? profil[i - 1] : 0, i < n - 1 ? profil[i + 1] : 0),
      );
      halus[i] = v;
      if (v > puncak) puncak = v;
    }
    if (puncak < sisiTegakLurus * _bagianSisiMin) return const [];

    final ambang = puncak * _bagianPuncak;
    final hasil = <double>[];
    var i = 0;
    while (i < n) {
      if (halus[i] < ambang) {
        i++;
        continue;
      }
      var j = i;
      while (j + 1 < n && halus[j + 1] >= ambang) {
        j++;
      }

      if (j - i + 1 <= _tebalMaks && _tajam(profil, i, j)) {
        var bobot = 0.0, momen = 0.0;
        for (var k = math.max(0, i - 1); k <= math.min(n - 1, j + 1); k++) {
          bobot += profil[k];
          momen += profil[k] * k;
        }
        if (bobot > 0) {
          final pusat = momen / bobot - ruang;
          if (hasil.isEmpty || pusat - hasil.last > 2) hasil.add(pusat);
        }
      }
      i = j + 1;
    }

    return hasil;
  }

  /// Puncak [awal]..[akhir] (dari `halus`) tajam: jumlah profil mentah di
  /// tiga kotak tepat di luar tiap sisi, dilompati satu kotak, paling banyak
  /// [_bagianTepiMaks] dari inti puncak.
  static bool _tajam(Int32List profil, int awal, int akhir) {
    int jumlah(int dari, int sampai) {
      var t = 0;
      for (var k = dari; k <= sampai; k++) {
        if (k >= 0 && k < profil.length) t += profil[k];
      }

      return t;
    }

    final inti = jumlah(awal, akhir);
    final kiri = jumlah(awal - 4, awal - 2);
    final kanan = jumlah(akhir + 2, akhir + 4);

    return math.max(kiri, kanan) <= inti * _bagianTepiMaks;
  }
}
