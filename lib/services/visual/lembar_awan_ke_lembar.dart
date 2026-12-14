import '../../models/bacaan_lembar_awan.dart';
import '../../models/semantik_awan.dart';
import '../../models/worksheet_template.dart';
import '../identifikasi_lembar.dart' show identifikasiLembar;
import '../identitas_kertas.dart';
import '../jalankan_pindai_asli.dart';
import '../jenis_lembar.dart' show FormulirDikenal;
import '../kenali_formulir_teks.dart' show DasarKenali;
import '../keputusan_pindai_lembar.dart';
import '../ocr_angka/aturan_format_sel.dart' show AturanFormatSel;
import '../pembaca_sel.dart' show BacaanSel;
import 'kenali_alat_dari_nama.dart';
import 'rapikan_sel.dart' show KotakPx;
import 'tetapkan_isi_sel.dart';

/// ADAPTER pembaca awan (`POST /v1/pindai-lembar`) -> struktur masukan pipeline
/// lembar yang SUDAH ada. Tidak ada aturan isi sel baru di sini:
///
///  - identitas: kamus label [identitasDariLabel] (sama dengan jalur ML Kit);
///  - jenis alat: [identifikasiLembar] + [putuskanPindaiLembar] atas judul &
///    NAMA ALAT, lalu [pilihDariNamaAlat]; kode formulir bukan patokan;
///  - isi sel: [tetapkanIsiSel] (normalisasi angka, format & batas sel,
///    kosong / ragu / tak terbaca / coretan) dengan bukti dari pembaca awan;
///  - keluaran: [HasilBacaAsli], bentuk yang sama dengan [JalankanPindaiAsli],
///    jadi penerapan ke field (`pindaiFormulirAsli`: tidak menimpa field yang
///    sudah terisi, ragu ditandai di field) tidak berubah sama sekali.
///
/// Tanpa template koordinat: kolom & baris tabel foto dipetakan ke sel templat
/// dari STRUKTUR (urutan tabel, kolom data, baris), bukan dari posisi piksel.
/// Bentuk yang tidak pas dijodohkan lewat label baris (ragu); bila tetap tidak
/// pasti, tabel itu tidak diisi (tidak pernah digeser ke kotak lain).

/// Keyakinan yang dibawa nilai yang TIDAK ditandai ragu oleh pembaca awan.
/// Pembaca awan tidak memberi probabilitas; ini pemetaan kategori (tidak
/// ragu -> di atas ambang kuning 0,70, ragu -> [keyakinanRagu]), bukan angka
/// terukur. Field tetap ditandai "dari foto" seperti semua bacaan foto.
const keyakinanAwanTidakRagu = 0.9;

// ---------------------------------------------------------------------------
// Identitas & jenis alat
// ---------------------------------------------------------------------------

/// Identitas kertas dari pembaca awan. Nama alat: label identitas, atau
/// `nama_alat` dari kepala kertas bila label tidak memuatnya.
IdentitasKertas identitasDariAwan(BacaanLembarAwan b, {DateTime? sekarang}) {
  final id = identitasDariLabel([
    for (final i in b.identitas) (label: i.label, nilai: i.nilai),
  ], sekarang: sekarang);

  return id.namaAlat == null && b.namaAlat != null
      ? id.salin(namaAlat: b.namaAlat)
      : id;
}

/// Bidang [utama] (pembaca awan) menang; yang kosong diisi [cadangan] (bacaan
/// ML Kit dari foto yang sama). Tidak ada nilai yang dikarang.
IdentitasKertas gabungIdentitas(
  IdentitasKertas utama,
  IdentitasKertas cadangan,
) => IdentitasKertas(
  namaAlat: utama.namaAlat ?? cadangan.namaAlat,
  merk: utama.merk ?? cadangan.merk,
  model: utama.model ?? cadangan.model,
  seri: utama.seri ?? cadangan.seri,
  idAlat: utama.idAlat ?? cadangan.idAlat,
  pemilik: utama.pemilik ?? cadangan.pemilik,
  alamat: utama.alamat ?? cadangan.alamat,
  lokasi: utama.lokasi ?? cadangan.lokasi,
  tanggalKalibrasi: utama.tanggalKalibrasi ?? cadangan.tanggalKalibrasi,
  tanggalTerima: utama.tanggalTerima ?? cadangan.tanggalTerima,
);

/// Jenis lembar dari NAMA ALAT dan judul yang dibaca pembaca awan.
///
/// 1. Teks judul + nama alat dinilai [identifikasiLembar] lalu
///    [putuskanPindaiLembar] (aturan buka-otomatis yang sama dengan beranda).
/// 2. Belum terbuka: [pilihDariNamaAlat] atas SEMUA jenis yang boleh dipindai
///    (tepat satu cocok = dibuka; nol atau lebih = tidak ditebak).
///
/// Mengembalikan [BukaOtomatis] atau keputusan lain (pemanggil lalu memakai
/// pengenal ML Kit sebagai cadangan, dengan nama alat ini sebagai petunjuk).
KeputusanPindai putuskanAlatDariAwan(
  BacaanLembarAwan b, {
  required List<FormulirDikenal> dikenal,
  required bool Function(String templateId) boleh,
}) {
  // Kode profil dari resolver server menang bila dikenal (templateId yang
  // sama dengan `kode_profil` yang dikirim klien) dan boleh dipindai.
  // Null / tak dikenal / tidak boleh: jatuh ke jalur nama di bawah.
  final kodeServer = b.kodeProfilTerdeteksi;
  if (kodeServer != null) {
    for (final d in dikenal) {
      if (d.templateId == kodeServer && boleh(d.templateId)) {
        return BukaOtomatis(d, 0);
      }
    }
  }

  final nama = identitasDariAwan(b).namaAlat;
  final teks = [?b.judul, ?nama].join('\n');
  final hasil = teks.trim().isEmpty
      ? null
      : identifikasiLembar(teks, dikenal: dikenal);
  final k = putuskanPindaiLembar(hasil, boleh: boleh, namaAlat: nama);
  if (k is BukaOtomatis) return k;

  final dariNama = pilihDariNamaAlat(nama, [
    for (final d in dikenal)
      if (boleh(d.templateId)) d,
  ]);
  if (dariNama != null) return BukaOtomatis(dariNama, 0);

  return k;
}

// ---------------------------------------------------------------------------
// Satu sel
// ---------------------------------------------------------------------------

const KotakPx _kotakSel = (x: 0, y: 0, w: 100, h: 40);
const KotakPx _kotakTulisan = (x: 10, y: 10, w: 80, h: 20);

/// Putuskan isi SATU sel pembaca awan lewat [tetapkanIsiSel] (aturan yang sama
/// dengan jalur ML Kit). Bukti dari pembaca awan diterjemahkan apa adanya:
///  - `kosong` tanpa teks -> tanpa tinta -> [StatusIsiSel.kosong];
///  - tanpa teks, tidak kosong -> ada tinta tak terbaca ->
///    [StatusIsiSel.takTerbaca] (field dibiarkan);
///  - `dicoret` -> elemen lama dicoret, `teks` (nilai akhir) sebagai satu-
///    satunya pengganti -> [StatusIsiSel.dicoretDenganPengganti] (ragu) atau
///    [StatusIsiSel.dicoretTanpaPengganti] (kosong);
///  - `ragu` -> keyakinan [keyakinanRagu] (ditandai di field).
IsiSel putuskanSelAwan(
  SelAwan s, {
  AturanFormatSel? format,
  bool Function(double nilai)? bolehNilai,
}) {
  final keyakinan = s.ragu ? keyakinanRagu : keyakinanAwanTidakRagu;
  final teks = s.teks;
  final milik = <ElemenHalaman>[
    // Angka lama yang dibatalkan: isinya tidak dikirim server dan tidak
    // pernah dipakai, hanya bukti "ada yang dicoret".
    if (s.dicoret)
      (teks: '', kotak: _kotakTulisan, keyakinan: null, dicoret: true),
    if (teks != null)
      (teks: teks, kotak: _kotakTulisan, keyakinan: keyakinan, dicoret: false),
  ];

  return tetapkanIsiSel(
    sel: _kotakSel,
    milik: milik,
    adaTinta: !(s.kosong && teks == null && !s.dicoret),
    selDicoret: s.dicoret,
    // Tidak ada saksi kedua (potongan sel): keputusan final, tanpa baca ulang.
    bacaanSel: (teks: null, keyakinan: null),
    format: format,
    bolehNilai: bolehNilai,
  );
}

// ---------------------------------------------------------------------------
// Tabel -> sel templat
// ---------------------------------------------------------------------------

/// Judul kolom yang dicetak sebagai LABEL, bukan isian teknisi.
final _kolomLabel = RegExp(
  r'^\s*(no\.?|nomor|#|setting|set\s*-?point|titik(\s*ukur)?|nominal|'
  r'point|unit|satuan|parameter|keterangan|uraian|label|range|rentang)\b',
  caseSensitive: false,
);

/// Judul ulangan ("Repeat 1", "R2", "Ulangan 3").
final _judulUlangan = RegExp(
  r'^\s*(repeat|rep|r|ulangan|pengulangan|pembacaan|reading|bacaan)\s*\.?\s*\d+\s*$',
  caseSensitive: false,
);

/// Baris ringkasan yang dicetak di bawah tabel (bukan baris data templat).
final _barisRingkasan = RegExp(
  r'(rata|average|mean|koreksi|correction|stdev|std\.?\s*dev|'
  r'ketidakpastian|uncertainty|jumlah|total)',
  caseSensitive: false,
);

/// Susunan sel templat satu tabel seperti di KERTAS: baris atas ke bawah, di
/// dalam baris kiri ke kanan. Dari kotak sel bila SEMUA sel berkotak (aturan
/// sebaris sama dengan `urutanKertas`); tanpa kotak = susunan logis (baris
/// templat, lalu Repeat, lalu urutan kolom).
List<List<SelTemplateAsli>> _gridKertas(
  List<SelTemplateAsli> sel,
  TabelTemplate? tabel,
) {
  if (sel.isEmpty) return const [];
  if (sel.every((s) => s.kotak != null)) {
    double tengah(SelTemplateAsli s) => s.kotak!.y + s.kotak!.h / 2;
    final urut = [...sel]..sort((a, b) => tengah(a).compareTo(tengah(b)));
    final baris = <List<SelTemplateAsli>>[];
    for (final s in urut) {
      if (baris.isNotEmpty) {
        final acuan = baris.last.first.kotak!;
        final k = s.kotak!;
        final tinggi = k.h < acuan.h ? k.h : acuan.h;
        if ((tengah(s) - (acuan.y + acuan.h / 2)).abs() < tinggi / 2) {
          baris.last.add(s);
          continue;
        }
      }
      baris.add([s]);
    }
    for (final b in baris) {
      b.sort((a, c) => a.kotak!.x.compareTo(c.kotak!.x));
    }

    return baris;
  }

  final urutKolom = {
    for (var i = 0; i < (tabel?.kolom.length ?? 0); i++)
      tabel!.kolom[i].fieldId: i,
  };
  final perBaris = <int, List<SelTemplateAsli>>{};
  for (final s in sel) {
    perBaris.putIfAbsent(s.barisKe, () => []).add(s);
  }
  final kunci = perBaris.keys.toList()..sort();

  return [
    for (final k in kunci)
      perBaris[k]!..sort((a, b) {
        final r = a.repeatNo.compareTo(b.repeatNo);
        if (r != 0) return r;
        return (urutKolom[a.fieldId] ?? 999).compareTo(
          urutKolom[b.fieldId] ?? 999,
        );
      }),
  ];
}

bool _adaDigit(String? t) => t != null && RegExp(r'\d').hasMatch(t);

String _norm(String s) =>
    s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), ' ').trim();

/// Judul kolom nomor ulangan/baris TANPA angka ("Repeat", "No").
final _kolomNomor = RegExp(
  r'^\s*(repeat|ulangan|pengulangan|n|no|nomor)\s*\.?\s*$',
  caseSensitive: false,
);

/// Kolom label tercetak dari isinya: semua sel terisi dan masing-masing sama
/// dengan label atau titik ukur baris templat, atau nomor urut 1..n (bukan
/// tulisan teknisi).
bool _kolomBerisiLabelCetak(
  List<List<SelAwan>> baris,
  int j,
  List<TabelTemplate> tabel,
) {
  if (baris.length < 2) return false;
  final label = {
    for (final t in tabel)
      for (final b in t.baris) _norm(b.label),
  }..remove('');
  final titik = {
    for (final t in tabel)
      for (final b in t.baris)
        if (b.titikUkur != 0) b.titikUkur,
  };
  var urut = true;
  var cetak = true;
  // Blok bertumpuk dengan nomor Repeat berulang (stopwatch: 1 2 3, 1 2 3).
  final siklus = <bool>[
    for (var n = 2; n <= baris.length ~/ 2; n++)
      if (baris.length % n == 0) true,
  ];
  final panjangSiklus = [
    for (var n = 2; n <= baris.length ~/ 2; n++)
      if (baris.length % n == 0) n,
  ];
  for (var r = 0; r < baris.length; r++) {
    final t = j < baris[r].length ? baris[r][j].teks : null;
    if (t == null) return false;
    final angka = double.tryParse(t.replaceAll(',', '.').trim());
    final nomor = int.tryParse(t.trim());
    if (nomor != r + 1) urut = false;
    for (var i = 0; i < panjangSiklus.length; i++) {
      if (nomor != r % panjangSiklus[i] + 1) siklus[i] = false;
    }
    if (!(label.contains(_norm(t)) ||
        (angka != null && titik.contains(angka)))) {
      cetak = false;
    }
    if (!urut && !cetak && !siklus.any((x) => x)) return false;
  }

  return true;
}

/// Baris judul bagian di tengah tabel foto ("After adjustment"): tidak ada
/// angka, sedikitnya satu teks, sisanya kosong.
bool _barisJudulBagian(List<SelAwan> b) =>
    b.any((s) => s.teks != null) &&
    b.every((s) => s.teks == null ? s.kosong : !_adaDigit(s.teks));

/// Bentuk data satu tabel foto terhadap [grid]: indeks kolom data, baris foto
/// per baris [grid] (`null` = baris templat itu tidak ada di foto, dibiarkan
/// kosong), dan [ragu] (jalur cadangan dipakai: tiap sel yang masuk ditandai
/// perlu dicek).
typedef _BentukData = ({
  List<int> kolom,
  List<List<SelAwan>?> baris,
  bool ragu,
});

/// Bentuk data satu tabel foto terhadap [grid] (satu tabel templat, atau
/// beberapa yang berdampingan/bertumpuk di kertas). `null` = bentuknya tidak
/// bisa dipetakan dengan PASTI (tidak diisi; pemanggil memberi tahu teknisi).
///
/// Bentuk persis (jumlah baris dan kolom sama) = jalur utama, tanpa tanda.
/// Jalur cadangan, SEMUA sel yang masuk ditandai ragu:
///  - baris foto lebih/kurang/tertukar: dijodohkan lewat LABEL baris di kolom
///    label (nama baris, nomor, atau nomor Repeat); baris templat tanpa jodoh
///    dibiarkan kosong, baris foto tanpa jodoh dilepas;
///  - kolom kosong tambahan (sel semua kosong) dilepas bila jumlah kolom
///    berlebih tepat terbayar olehnya;
///  - kolom label tanpa judul dikenali dari isinya (cocok dengan label baris
///    templat).
/// Tabel foto lebih banyak baris yang label-nya cocok LENGKAP dan berurutan
/// (formulir oven/bath: 15 baris "No. TC") tidak ditandai: jodohnya pasti.
_BentukData? _bentukData(
  TabelAwan t,
  List<List<SelTemplateAsli>> grid,
  List<TabelTemplate> tabel,
) {
  if (grid.isEmpty || t.baris.isEmpty) return null;
  final kunci = _kunciBarisGrid(grid, tabel);

  // Baris judul di ATAS tabel (semua sel berisi teks bukan angka, atau judul
  // ulangan), termasuk judul gabungan (satu teks, sisanya kosong) yang bukan
  // nama baris templat. Hanya di atas: baris data di tengah tidak dibuang di
  // sini.
  var baris = [...t.baris];
  while (baris.isNotEmpty &&
      baris.first.isNotEmpty &&
      (baris.first.every(
            (s) =>
                s.teks != null &&
                (!_adaDigit(s.teks) || _judulUlangan.hasMatch(s.teks!)),
          ) ||
          (_barisJudulBagian(baris.first) && !_adaKunci(baris.first, kunci)))) {
    baris = baris.sublist(1);
  }
  if (baris.isEmpty) return null;

  // Jumlah baris berlebih: buang judul bagian di tengah. Hanya dipakai bila
  // hasilnya masih cukup untuk grid; selain itu dibiarkan.
  if (baris.length > grid.length) {
    final tanpaJudul = [
      for (final b in baris)
        if (!_barisJudulBagian(b)) b,
    ];
    if (tanpaJudul.length >= grid.length) baris = tanpaJudul;
  }

  final lebar = baris.map((b) => b.length).reduce((a, b) => a > b ? a : b);
  // Label dari JUDUL kolom: di mana pun. Label dari ISI (nomor urut, nama
  // titik/lokasi tercetak): hanya kolom paling kiri berturut-turut, supaya
  // kolom data yang kebetulan sama dengan titik ukur ("4,00" lima kali) tidak
  // pernah dibuang.
  final kolomLabel = <int>{
    for (var j = 0; j < lebar; j++)
      if (j < t.kolom.length &&
          (_kolomLabel.hasMatch(t.kolom[j]) ||
              _kolomNomor.hasMatch(t.kolom[j])))
        j,
  };
  for (var j = 0; j < lebar; j++) {
    if (kolomLabel.contains(j)) continue;
    if (!_kolomBerisiLabelCetak(baris, j, tabel)) break;
    kolomLabel.add(j);
  }
  var ragu = false;
  final lebarGrid = grid.first.length;
  // Tanpa judul kolom label (kertas asli mencetak titik ukur / "Solution
  // Standard Repeat" di sudut tabel, bukan "No."): foto punya TEPAT SATU kolom
  // lebih banyak daripada grid dan kolom paling kirinya berisi label (nomor,
  // teks, atau titik ukur templat) = itu kolom label. Bentuknya persis, jadi
  // tanpa tanda ragu; isi kolom label tidak dipakai mengisi apa pun.
  if (kolomLabel.isEmpty &&
      lebar == lebarGrid + 1 &&
      grid.every((g) => g.length == lebarGrid) &&
      _kolomSepertiLabel(baris, 0, tabel) &&
      !_kolomKosong(baris, lebar - 1)) {
    kolomLabel.add(0);
  }
  // Tanpa judul kolom dan bukan nomor urut: kolom paling kiri yang isinya
  // cocok dengan label baris templat. Dikenali dari isi = cadangan (ragu).
  if (kolomLabel.isEmpty &&
      kunci != null &&
      lebar > 0 &&
      _kolomMiripKunci(baris, 0, kunci)) {
    kolomLabel.add(0);
    ragu = true;
  }

  var kolom = [
    for (var j = 0; j < lebar; j++)
      if (!kolomLabel.contains(j)) j,
  ];

  // Kolom kosong tambahan (sel semua kosong): dilepas hanya bila jumlah kolom
  // berlebih terbayar tepat, atau kolom kosongnya semua di ujung kanan.
  if (grid.every((g) => g.length == lebarGrid) && kolom.length > lebarGrid) {
    final lebih = kolom.length - lebarGrid;
    final kosong = [
      for (final j in kolom)
        if (_kolomKosong(baris, j)) j,
    ];
    List<int>? buang;
    if (kosong.length == lebih) {
      buang = kosong;
    } else if (kosong.length > lebih) {
      final ekor = kolom.reversed.takeWhile(kosong.contains).toList();
      if (ekor.length >= lebih) buang = ekor.take(lebih).toList();
    }
    if (buang != null) {
      kolom = [
        for (final j in kolom)
          if (!buang.contains(j)) j,
      ];
      ragu = true;
    }
  }

  if (baris.length > grid.length && kolomLabel.isNotEmpty) {
    baris = [
      for (final b in baris)
        if (!kolomLabel.any(
          (j) => j < b.length && _barisRingkasan.hasMatch(b[j].teks ?? ''),
        ))
          b,
    ];
  }

  // Jodohkan baris lewat label bila bentuk posisinya tidak pas ATAU urutannya
  // bertentangan dengan label (baris tertukar tidak boleh mendarat di baris
  // templat yang salah).
  var hasil = <List<SelAwan>?>[...baris];
  if (kolomLabel.isNotEmpty && kunci != null) {
    final jodoh = _jodohkanBaris(baris, kolomLabel.reduce(_min), kunci);
    if (jodoh != null) {
      final cocok = jodoh.whereType<int>().length;
      final lengkap = cocok == grid.length;
      final urutanSama =
          lengkap &&
          baris.length == grid.length &&
          [
            for (var i = 0; i < jodoh.length; i++) jodoh[i] == i,
          ].every((x) => x);
      if (!urutanSama &&
          (lengkap ||
              (baris.length != grid.length &&
                  cocok >= 2 &&
                  cocok * 2 >= baris.length))) {
        hasil = [for (final i in jodoh) i == null ? null : baris[i]];
        final naik = _naik(jodoh.whereType<int>().toList());
        if (!lengkap || !naik) ragu = true;
      }
    }
  }

  if (hasil.length != grid.length) return null;
  for (final g in grid) {
    if (g.length != kolom.length) return null;
  }

  return (kolom: kolom, baris: hasil, ragu: ragu);
}

int _min(int a, int b) => a < b ? a : b;

/// Kolom [j] tampak seperti kolom LABEL cetak, bukan bacaan: sedikitnya satu
/// sel terisi, dan tiap sel terisi berupa bilangan bulat (nomor), tulisan yang
/// memuat huruf (nama baris), atau titik ukur baris templat. Bacaan desimal
/// biasa ("50.1") bukan label, jadi foto tanpa kolom label tidak pernah
/// digeser satu kolom.
bool _kolomSepertiLabel(
  List<List<SelAwan>> baris,
  int j,
  List<TabelTemplate> tabel,
) {
  final titik = {
    for (final t in tabel)
      for (final b in t.baris)
        if (b.titikUkur != 0) b.titikUkur,
  };
  var terisi = 0;
  for (final b in baris) {
    final t = j < b.length ? b[j].teks?.trim() : null;
    if (t == null || t.isEmpty) continue;
    terisi++;
    final angka = double.tryParse(t.replaceAll(',', '.'));
    final bulat = int.tryParse(t) != null;
    final huruf = RegExp(r'[A-Za-z]').hasMatch(t);
    if (bulat || huruf) continue;
    if (angka != null && titik.any((u) => (u - angka).abs() < 1e-6)) continue;

    return false;
  }

  return terisi > 0;
}

bool _naik(List<int> x) {
  for (var i = 1; i < x.length; i++) {
    if (x[i] <= x[i - 1]) return false;
  }

  return true;
}

bool _kolomKosong(List<List<SelAwan>> baris, int j) =>
    baris.every((b) => j >= b.length || (b[j].teks == null && b[j].kosong));

/// Bentuk pembanding label: tulisan dinormalkan, dan angka yang sama nilainya
/// ("4,00" = "4.0" = "4") jadi satu bentuk.
Set<String> _bentukKunciFoto(String teks) {
  final n = double.tryParse(teks.trim().replaceAll(',', '.'));

  return {
    if (_norm(teks).isNotEmpty) _norm(teks),
    ?(n == null ? null : 'N:$n'),
  };
}

/// Sama, untuk label baris templat; nomor di ujung label ("Termokopel 3")
/// juga dipakai karena kertas biasa hanya mencetak "3".
Set<String> _bentukKunciTemplat(String label) {
  final m = RegExp(r'^\D*\s(\d+)$').firstMatch(label.trim());

  return {
    ..._bentukKunciFoto(label),
    ?(m == null ? null : 'N:${int.parse(m.group(1)!).toDouble()}'),
  };
}

/// Kunci label tiap baris [grid] (urutan = urutan [grid]): label baris templat
/// bila satu baris kertas = satu baris templat, nomor Repeat bila satu baris
/// kertas memuat beberapa baris templat (Repeat menurun). `null` = ada baris
/// tanpa label, atau dua baris berbagi kunci (tabel bertumpuk): tidak bisa
/// dijodohkan dengan pasti.
List<Set<String>>? _kunciBarisGrid(
  List<List<SelTemplateAsli>> grid,
  List<TabelTemplate> tabel,
) {
  final label = {
    for (final t in tabel)
      for (final b in t.baris) '${t.tabelId}|${b.barisKe}': b.label,
  };
  final hasil = <Set<String>>[];
  final semua = <String>{};
  // Beberapa baris kertas untuk SATU baris templat (piston: M0..M10 untuk satu
  // titik; stopwatch: Repeatability 1..3): yang tercetak di kertas adalah
  // pengulangannya, bukan label baris templat (yang akan kembar).
  final perBaris = <String, int>{};
  for (final g in grid) {
    final b = {for (final s in g) '${s.tabelId}|${s.barisKe}'};
    if (b.length == 1) perBaris[b.single] = (perBaris[b.single] ?? 0) + 1;
  }
  final labelUlang = {for (final t in tabel) t.tabelId: t.labelPengulangan};
  for (final g in grid) {
    final baris = {for (final s in g) '${s.tabelId}|${s.barisKe}'};
    final Set<String> k;
    if (baris.length == 1 && (perBaris[baris.single] ?? 0) > 1) {
      final r = {for (final s in g) s.repeatNo};
      if (r.length != 1 || r.single <= 0) return null;
      final l = labelUlang[g.first.tabelId]?[r.single];
      k = l != null && _norm(l).isNotEmpty
          ? {..._bentukKunciFoto(l)}
          : {'N:${r.single.toDouble()}'};
    } else if (baris.length == 1) {
      final l = label[baris.single];
      if (l == null || _norm(l).isEmpty) return null;
      k = _bentukKunciTemplat(l);
    } else {
      final r = {for (final s in g) s.repeatNo};
      if (r.length != 1 || r.single <= 0) return null;
      k = {'N:${r.single.toDouble()}'};
    }
    for (final x in k) {
      if (!semua.add(x)) return null;
    }
    hasil.add(k);
  }

  return hasil;
}

bool _adaKunci(List<SelAwan> b, List<Set<String>>? kunci) =>
    kunci != null &&
    b.any(
      (s) =>
          s.teks != null &&
          kunci.any(
            (k) => k.intersection(_bentukKunciFoto(s.teks!)).isNotEmpty,
          ),
    );

/// Kolom [j] hampir semuanya (>= 60 %, sedikitnya dua sel; satu sel untuk
/// tabel satu baris) berisi label baris templat.
bool _kolomMiripKunci(
  List<List<SelAwan>> baris,
  int j,
  List<Set<String>> kunci,
) {
  var terisi = 0;
  var cocok = 0;
  for (final b in baris) {
    final t = j < b.length ? b[j].teks : null;
    if (t == null) continue;
    terisi++;
    final f = _bentukKunciFoto(t);
    if (kunci.any((k) => k.intersection(f).isNotEmpty)) cocok++;
  }

  return cocok >= (baris.length == 1 ? 1 : 2) && cocok * 5 >= terisi * 3;
}

/// Indeks baris foto yang menjodohi tiap baris templat lewat label di kolom
/// [j] (`null` = tanpa jodoh), atau `null` bila ada yang meragukan: satu baris
/// foto cocok dengan dua baris templat, atau dua baris foto untuk satu baris
/// templat.
List<int?>? _jodohkanBaris(
  List<List<SelAwan>> baris,
  int j,
  List<Set<String>> kunci,
) {
  final hasil = List<int?>.filled(kunci.length, null);
  for (var r = 0; r < baris.length; r++) {
    final teks = j < baris[r].length ? baris[r][j].teks : null;
    if (teks == null) continue;
    final f = _bentukKunciFoto(teks);
    final cocok = [
      for (var i = 0; i < kunci.length; i++)
        if (kunci[i].intersection(f).isNotEmpty) i,
    ];
    if (cocok.isEmpty) continue;
    if (cocok.length > 1 || hasil[cocok.single] != null) return null;
    hasil[cocok.single] = r;
  }

  return hasil;
}

Set<String> _kata(String? s) => {
  for (final w in _norm(s ?? '').split(' '))
    if (w.length >= 3) w,
};

double _tengahY(SelTemplateAsli s) => s.kotak!.y + s.kotak!.h / 2;

/// Beberapa tabel templat yang BERDAMPINGAN di kertas (baris-barisnya segaris:
/// UP | DOWN tekanan) digabung per baris, kiri ke kanan. `null` = tidak
/// segaris / tanpa kotak.
List<List<SelTemplateAsli>>? _gabungDatar(List<List<List<SelTemplateAsli>>> g) {
  final n = g.first.length;
  if (g.any((x) => x.length != n)) return null;
  if (g.any((x) => x.any((b) => b.any((s) => s.kotak == null)))) return null;
  for (var r = 0; r < n; r++) {
    final acuan = g.first[r].first;
    for (final x in g.skip(1)) {
      final s = x[r].first;
      final tinggi = s.kotak!.h < acuan.kotak!.h ? s.kotak!.h : acuan.kotak!.h;
      if ((_tengahY(s) - _tengahY(acuan)).abs() >= tinggi / 2) return null;
    }
  }

  return [
    for (var r = 0; r < n; r++)
      [for (final x in g) ...x[r]]
        ..sort((a, b) => a.kotak!.x.compareTo(b.kotak!.x)),
  ];
}

/// Beberapa tabel templat yang BERTUMPUK di kertas (Before di atas After)
/// digabung atas ke bawah. `null` = tanpa kotak / tidak berurutan ke bawah.
List<List<SelTemplateAsli>>? _gabungTegak(List<List<List<SelTemplateAsli>>> g) {
  if (g.any((x) => x.any((b) => b.any((s) => s.kotak == null)))) return null;
  for (var i = 1; i < g.length; i++) {
    if (_tengahY(g[i].first.first) <= _tengahY(g[i - 1].last.first)) {
      return null;
    }
  }

  return [for (final x in g) ...x];
}

/// Hasil [_petakanTabel]: sel terpetakan dan jumlah tabel foto berisi angka yang
/// tidak cocok dengan tabel templat mana pun.
typedef _PetaTabel = ({Map<String, SelAwan> sel, int fotoTakCocok});

/// Tabel foto yang berisi angka tulisan teknisi (kolom paling kiri = label,
/// tidak dihitung).
bool _tabelBerisiAngka(TabelAwan t) =>
    t.baris.any((b) => b.skip(1).any((s) => _adaDigit(s.teks)));

/// Tabel templat yang punya sel tetapi tidak satu pun selnya terpetakan.
int _tabelTemplatKosong(WorksheetTemplate template, Map<String, SelAwan> sel) {
  final ada = <String>{
    for (final s in template.selAsli)
      if (sel.containsKey(s.kunci)) s.tabelId,
  };

  return {
    for (final s in template.selAsli)
      if (!ada.contains(s.tabelId)) s.tabelId,
  }.length;
}

/// Ada tabel foto berangka yang tidak mendarat, sementara sedikitnya satu
/// tabel templat tetap kosong: teknisi harus diberi tahu (bukan formulir kosong
/// diam-diam). Tabel foto tambahan yang tidak punya tempat ("Dimensi Alat")
/// tidak dihitung bila semua tabel templat sudah terisi.
bool tabelAwanTakCocok(BacaanLembarAwan b, WorksheetTemplate template) {
  final p = _petakanTabel(b, template);

  return p.fotoTakCocok > 0 && _tabelTemplatKosong(template, p.sel) > 0;
}

/// Isi sel templat dari tabel foto. Kunci sel -> sel pembaca awan.
///
/// Tiap tabel foto dicocokkan dengan SATU calon: satu tabel templat, atau 2-3
/// tabel templat berurutan yang berdampingan / bertumpuk di kertas. Judul yang
/// sepakat menang, lalu urutan di kertas. Bentuk persis = jalur utama; jalur
/// cadangan [_bentukData] menandai selnya ragu.
_PetaTabel _petakanTabel(BacaanLembarAwan b, WorksheetTemplate template) {
  final tabelTemplat = {for (final t in template.tabel) t.tabelId: t};
  final urutId = [
    for (final t in template.tabel)
      if (template.selAsli.any((s) => s.tabelId == t.tabelId)) t.tabelId,
    ...{
      for (final s in template.selAsli)
        if (!tabelTemplat.containsKey(s.tabelId)) s.tabelId,
    },
  ];
  final grid = {
    for (final id in urutId)
      id: _gridKertas([
        for (final s in template.selAsli)
          if (s.tabelId == id) s,
      ], tabelTemplat[id]),
  };

  // Calon: satu tabel, atau 2-3 tabel berurutan yang digabung.
  final calonSemua =
      <({int i, List<String> id, List<List<SelTemplateAsli>> grid})>[];
  for (var i = 0; i < urutId.length; i++) {
    calonSemua.add((i: i, id: [urutId[i]], grid: grid[urutId[i]]!));
    for (var n = 2; n <= 3 && i + n <= urutId.length; n++) {
      final ids = urutId.sublist(i, i + n);
      final gs = [for (final id in ids) grid[id]!];
      final datar = _gabungDatar(gs);
      if (datar != null) calonSemua.add((i: i, id: ids, grid: datar));
      final tegak = _gabungTegak(gs);
      if (tegak != null) calonSemua.add((i: i, id: ids, grid: tegak));
    }
  }

  final hasil = <String, SelAwan>{};
  final dipakai = <String>{};
  var indeksTerakhir = -1;
  var fotoTakCocok = 0;

  for (final t in b.tabel) {
    final calon =
        <
          ({
            int i,
            List<String> id,
            List<List<SelTemplateAsli>> grid,
            int skorJudul,
            _BentukData bentuk,
          })
        >[];
    for (final c in calonSemua) {
      if (c.id.any(dipakai.contains)) continue;
      final tabel = [
        for (final id in c.id)
          if (tabelTemplat[id] != null) tabelTemplat[id]!,
      ];
      final bentuk = _bentukData(t, c.grid, tabel);
      if (bentuk == null) continue;
      final skor = _kata(
        t.judul,
      ).intersection({for (final x in tabel) ..._kata(x.judul)}).length;
      calon.add((
        i: c.i,
        id: c.id,
        grid: c.grid,
        skorJudul: skor,
        bentuk: bentuk,
      ));
    }
    if (calon.isEmpty) {
      if (_tabelBerisiAngka(t)) fotoTakCocok++;
      continue;
    }

    calon.sort((a, c) {
      final s = c.skorJudul.compareTo(a.skorJudul);
      if (s != 0) return s;
      final ma = a.i > indeksTerakhir ? 0 : 1;
      final mc = c.i > indeksTerakhir ? 0 : 1;
      if (ma != mc) return ma.compareTo(mc);
      final u = a.i.compareTo(c.i);
      if (u != 0) return u;
      return a.id.length.compareTo(c.id.length);
    });
    final pilih = calon.first;
    dipakai.addAll(pilih.id);
    indeksTerakhir = pilih.i + pilih.id.length - 1;

    final g = pilih.grid;
    for (var r = 0; r < g.length; r++) {
      final barisFoto = pilih.bentuk.baris[r];
      // Baris templat tanpa jodoh di foto: dibiarkan (tidak diisi, tidak
      // ditebak dari baris lain).
      if (barisFoto == null) continue;
      for (var c = 0; c < g[r].length; c++) {
        final j = pilih.bentuk.kolom[c];
        // Sel yang tidak dikirim di baris pendek = tidak terbaca (tidak
        // dianggap kosong, tidak pernah mengambil sel tetangga).
        final sel = j < barisFoto.length ? barisFoto[j] : SelAwan.takTerbaca;
        hasil[g[r][c].kunci] = pilih.bentuk.ragu && sel.teks != null
            ? SelAwan(teks: sel.teks, dicoret: sel.dicoret, ragu: true)
            : sel;
      }
    }
  }

  return (sel: hasil, fotoTakCocok: fotoTakCocok);
}

/// Isian lingkungan (suhu/kelembaban/tekanan awal/akhir) dari label identitas.
/// Hanya bila label menunjuk TEPAT SATU kode isian templat.
Map<String, SelAwan> _petakanIsian(
  BacaanLembarAwan b,
  WorksheetTemplate template,
) {
  final hasil = <String, SelAwan>{};
  for (final i in b.identitas) {
    final l = i.label.toLowerCase();
    final keluarga = RegExp(r'suhu|temp').hasMatch(l)
        ? 'suhu_'
        : RegExp(r'kelemba[bp]|humid|\brh\b').hasMatch(l)
        ? 'kelembaban_'
        : RegExp(r'tekanan|press').hasMatch(l)
        ? 'tekanan_'
        : null;
    if (keluarga == null) continue;
    // Satuan saja ("°C", "%RH") atau kata cetak bukan bacaan lingkungan.
    final nilaiIsi = i.nilai;
    if (nilaiIsi != null && !RegExp(r'\d').hasMatch(nilaiIsi)) continue;
    // "First"/"End" = baris awal/akhir pada kotak Environment Condition.
    final fase = RegExp(r'awal|start|before|mulai|first|pertama').hasMatch(l)
        ? 'awal'
        : RegExp(r'akhir|\bend\b|after|selesai|last|final').hasMatch(l)
        ? 'akhir'
        : null;
    // Satu baris kertas memuat dua nilai ("awal 23.5 akhir 24.1 °C"): tiap
    // kode isian mengambil bagiannya sendiri.
    if (fase == null && i.nilai != null) {
      final bagian = {
        for (final f in const ['awal', 'akhir'])
          f: RegExp(
            '$f\\s*[:=]?\\s*(-?\\d+(?:[.,]\\d+)?)',
            caseSensitive: false,
          ).firstMatch(i.nilai!)?.group(1),
      };
      if (bagian['awal'] != null && bagian['akhir'] != null) {
        for (final c in template.isian) {
          final u = _ujung(c.kode);
          final f = u.startsWith(keluarga)
              ? (u.contains('awal')
                    ? 'awal'
                    : u.contains('akhir')
                    ? 'akhir'
                    : null)
              : null;
          if (f != null && !hasil.containsKey(c.kode)) {
            hasil[c.kode] = SelAwan(teks: bagian[f], ragu: i.ragu);
          }
        }
        continue;
      }
    }
    final cocok = [
      for (final s in template.isian)
        if (_ujung(s.kode).startsWith(keluarga) &&
            (fase == null || _ujung(s.kode).contains(fase)))
          s.kode,
    ];
    if (cocok.length != 1 || hasil.containsKey(cocok.single)) continue;
    hasil[cocok.single] = SelAwan(
      teks: i.nilai,
      kosong: i.nilai == null,
      ragu: i.ragu,
    );
  }

  return hasil;
}

String _ujung(String kode) => kode.contains('.') ? kode.split('.').last : kode;

/// Hasil pembaca awan -> [HasilBacaAsli] untuk [template], atau `null` bila
/// tidak ada satu pun tabel/isian yang bentuknya bisa dipetakan (pemanggil
/// memakai ML Kit). Sel templat yang tidak terpetakan dibiarkan tanpa bacaan:
/// field-nya tidak disentuh.
HasilBacaAsli? bacaanAwanKeHasilAsli(
  BacaanLembarAwan b,
  WorksheetTemplate template,
) {
  final petaTabel = _petakanTabel(b, template);
  final selAwan = petaTabel.sel;
  final isianAwan = _petakanIsian(b, template);
  var catatanPemetaan = 0;
  var nilaiTakDitempatkan = 0;

  // Jalur SEMANTIK (`data.semantik`): sel diisi menurut kunci skema, bukan
  // bentuk tabel. Tabel templat yang kena semantik menggantikan hasil jalur
  // bentuk; tabel/isian yang tidak tersentuh tetap memakai jalur lama.
  final sem = b.semantik;
  if (sem != null && sem.adaIsi) {
    final p = petakanSemantik(sem, template);
    final lamaKosong = selAwan.isEmpty; // sebelum disentuh semantik
    // Semantik menggantikan bacaan lama per TABEL, tetapi hanya bila ia
    // memetakan sel paling sedikit sebanyak bacaan lama (bentuk persis):
    // semantik yang separuh jatuh (mis. nomor baris kembar di dua blok kertas)
    // tidak boleh menimpa bacaan lama yang lebih lengkap.
    final tabelDiganti = <String>{
      for (final id in p.tabelDisentuh)
        if ((() {
          final baru = [
            for (final s in template.selAsli)
              if (s.tabelId == id && p.sel.containsKey(s.kunci)) s,
          ].length;
          final lama = [
            for (final s in template.selAsli)
              if (s.tabelId == id && selAwan.containsKey(s.kunci)) s,
          ].length;

          return baru >= lama;
        })())
          id,
    };
    final kunciTabel = {
      for (final s in template.selAsli)
        if (tabelDiganti.contains(s.tabelId)) s.kunci,
    };
    // Tabel yang diganti semantik: bacaan jalur bentuk hanya dibuang untuk sel
    // yang semantik punya putusannya (isi, kosong, atau berebut). Sel yang
    // semantik diam tentangnya tetap diisi dari bentuk: kotak yang ada
    // tulisannya di foto tidak boleh kosong hanya karena lapisan semantik
    // tidak memetakannya.
    selAwan
      ..removeWhere(
        (k, _) =>
            kunciTabel.contains(k) &&
            (p.sel.containsKey(k) || p.kunciDinilai.contains(k)),
      )
      ..addEntries([
        for (final e in p.sel.entries)
          if (_tabelDariKunci(template, e.key, tabelDiganti)) e,
      ]);
    // Tabel yang disentuh semantik tetapi TIDAK diganti (semantik memetakan
    // lebih sedikit sel daripada jalur bentuk): bacaan jalur bentuk dipertahankan,
    // tetapi keraguan semantik tidak boleh hilang. Teks sama = bendera ragu
    // digabung; teks beda = bacaan bentuk dipakai dan ditandai ragu (dua
    // pembaca tidak sepakat); sel yang hanya diketahui semantik ditambahkan.
    for (final e in p.sel.entries) {
      final sudah = selAwan[e.key];
      if (_tabelDariKunci(template, e.key, tabelDiganti)) continue;
      if (sudah == null) {
        selAwan[e.key] = e.value;
        continue;
      }
      final sama = (sudah.teks ?? '').trim() == (e.value.teks ?? '').trim();
      if (!sama || e.value.ragu) {
        selAwan[e.key] = SelAwan(
          teks: sudah.teks,
          dicoret: sudah.dicoret,
          ragu: true,
        );
      }
    }
    isianAwan.addAll(p.isian);
    catatanPemetaan = p.catatan;
    // Hanya yang benar-benar hilang: tabel yang semantiknya dipakai, dan tabel
    // foto tanpa pasangan hanya bila jalur lama pun tidak mengisi satu sel pun
    // (kalau jalur lama sudah mengisi, nilainya tidak hilang).
    nilaiTakDitempatkan = p.takDitempatkan.entries
        .where((e) => e.key.isEmpty ? lamaKosong : tabelDiganti.contains(e.key))
        .fold<int>(0, (n, e) => n + e.value);
  }
  if (selAwan.isEmpty && isianAwan.isEmpty) return null;
  final tabelTakCocok =
      petaTabel.fotoTakCocok > 0 && _tabelTemplatKosong(template, selAwan) > 0;

  final statusIsi = <String, StatusIsiSel>{};
  final perluCek = <String>{};
  final dicoret = <String>{};

  BacaanSel bacaan(
    String kunci,
    SelAwan? s, {
    AturanSelAsli? aturan,
    bool lingkungan = false,
  }) {
    if (s == null) return (teks: null, keyakinan: null, didalamKotak: true);
    // Pembaca awan memberi tulisan APA ADANYA ("287.5" walau sel 2 desimal).
    // Gerbang jumlah desimal hanya cocok untuk OCR di perangkat; di sini
    // jumlah desimal yang beda tidak membuang nilai, hanya menandainya ragu.
    final format = AturanFormatSel.dariLuas(aturan);
    final angka = s.teks == null
        ? null
        : double.tryParse(s.teks!.trim().replaceAll(',', '.'));
    final bentukBeda =
        format != null && s.teks != null && !format.lolos(s.teks!);
    // Di luar batas/rasio sel (nominal templat bisa cuma penanda baris): nilai
    // tetap masuk, ditandai ragu supaya teknisi yang memutuskan.
    final luarBatas =
        !lingkungan && angka != null && !(aturan?.lolos(angka) ?? true);
    final r = putuskanSelAwan(
      (bentukBeda || luarBatas)
          ? SelAwan(teks: s.teks, dicoret: s.dicoret, ragu: true)
          : s,
      format: null,
    );
    statusIsi[kunci] = r.status;
    switch (r.status) {
      case StatusIsiSel.takTerbaca:
        perluCek.add(kunci);
      case StatusIsiSel.dicoretTanpaPengganti:
        dicoret.add(kunci);
        perluCek.add(kunci);
      case StatusIsiSel.dicoretDenganPengganti:
        // Pengganti tulisan di atas coretan paling sering salah baca: selalu
        // minta cek teknisi, jangan tampil sebagai nilai yakin.
        perluCek.add(kunci);
      case StatusIsiSel.kosong || StatusIsiSel.angka || StatusIsiSel.ragu:
        break;
    }

    return (
      teks: r.teks,
      keyakinan: r.teks == null ? null : r.keyakinan,
      didalamKotak: !r.keluarKotak,
    );
  }

  return HasilBacaAsli(
    sel: [
      for (final s in template.selAsli)
        (
          sel: s,
          bacaan: bacaan(
            s.kunci,
            selAwan[s.kunci],
            aturan: s.aturan,
            lingkungan: _barisLingkungan(template, s),
          ),
        ),
    ],
    isian: [
      for (final i in template.isian)
        (
          isian: i,
          bacaan: bacaan(kunciPotonganIsian(i.kode), isianAwan[i.kode]),
        ),
    ],
    kodeTerbaca: null,
    dasarKenali: DasarKenali.judul,
    statusRevisi: StatusRevisiAsli.tidakTerbaca,
    gagalDibaca: perluCek,
    dicoret: dicoret,
    statusIsi: statusIsi,
    ukur: UkurPindaiAsli(durasiMs: {'awan': b.durasiMs}),
    catatanPemetaan: catatanPemetaan,
    tabelTakCocok: tabelTakCocok,
    nilaiTakDitempatkan: nilaiTakDitempatkan,
  );
}

// ---------------------------------------------------------------------------
// Jalur semantik: kunci skema -> sel templat
// ---------------------------------------------------------------------------

/// Hasil [petakanSemantik].
typedef PetaSemantik = ({
  Map<String, SelAwan> sel,
  Map<String, SelAwan> isian,
  Set<String> tabelDisentuh,
  int catatan,
  Map<String, int> takDitempatkan,

  /// Kunci sel templat yang PUNYA putusan semantik selain mengisi: server
  /// menyatakannya kosong, atau dua jawaban berebut satu sel. Bacaan jalur
  /// bentuk tidak boleh menimpa putusan ini; sel yang semantik diam tentangnya
  /// tetap boleh diisi jalur bentuk.
  Set<String> kunciDinilai,
});

/// Bukti server -> sel pembaca awan. HANYA bukti bernilai yang sampai sini
/// (`status=kosong` / tanpa `nilai` = field dibiarkan). Teks yang dituang =
/// tulisan asli (`raw_text`), bukan double, supaya "4,0" tidak berubah bentuk;
/// normalisasi, format, dan batas sel tetap lewat [putuskanSelAwan].
SelAwan _selDariBukti(BuktiAwan v) =>
    SelAwan(teks: v.teks, dicoret: v.dicoretDiganti, ragu: v.ragu);

bool _tabelDariKunci(
  WorksheetTemplate template,
  String kunci,
  Set<String> id,
) => template.selAsli.any((s) => s.kunci == kunci && id.contains(s.tabelId));

/// Titik ukur tercetak di kertas hampir selalu sedikit BEDA dari titik bawaan
/// templat (287.4 vs 287.7). Tabel dipilih hanya bila SATU calon cocok untuk
/// hampir semua titik (toleransi 1 % atau 1,0) dan calon lain jauh di bawah.
TabelTemplate? _tabelTitikTerdekat(
  TabelSemantik t,
  List<TabelTemplate> calon,
  WorksheetTemplate template,
) {
  final label = <double>[];
  for (final c in t.sel) {
    final v = c.titikUkur;
    if (v != null && !label.contains(v)) label.add(v);
  }
  if (label.length < 2) return null;
  final skor = <TabelTemplate, int>{};
  for (final x in calon) {
    final titik = {
      for (final s in template.selAsli)
        if (s.tabelId == x.tabelId && s.titikUkur != null) s.titikUkur!,
    };
    var n = 0;
    for (final v in label) {
      final tol = (v.abs() * 0.01) > 1.0 ? v.abs() * 0.01 : 1.0;
      if (titik.any((u) => (u - v).abs() <= tol)) n++;
    }
    skor[x] = n;
  }
  final terbaik = skor.values.fold<int>(0, (a, b) => a > b ? a : b);
  final menang = [
    for (final e in skor.entries)
      if (e.value == terbaik) e.key,
  ];
  if (menang.length != 1 || terbaik < (label.length * 0.8).ceil()) return null;

  return menang.single;
}

/// Label baris di kertas (urutan kemunculan) -> `barisKe` templat, atau `null`
/// bila titik ukur sudah cocok lewat nilai atau jumlah barisnya tidak sama
/// persis (tidak pernah ditebak).
Map<String, int>? _urutanBaris(
  TabelSemantik t,
  TabelTemplate tabel,
  WorksheetTemplate template,
) {
  final selTabel = [
    for (final s in template.selAsli)
      if (s.tabelId == tabel.tabelId) s,
  ];
  if (selTabel.isEmpty) return null;
  // Ada sel yang cocok lewat titik ukur? Jalur nilai yang berlaku.
  final titikTemplat = {
    for (final s in selTabel)
      if (s.titikUkur != null) s.titikUkur!,
  };
  for (final c in t.sel) {
    if (c.titikUkur != null &&
        titikTemplat.any((x) => (x - c.titikUkur!).abs() < 1e-6)) {
      return null;
    }
  }
  final label = <String>[];
  for (final c in t.sel) {
    final l = (c.titikTeks ?? '').trim();
    if (l.isEmpty) return null; // sel tanpa label baris: tidak bisa diurutkan
    if (!label.contains(l)) label.add(l);
  }
  final baris = ({for (final s in selTabel) s.barisKe}.toList()..sort());
  if (label.length != baris.length) return null;

  return {for (var i = 0; i < label.length; i++) label[i]: baris[i]};
}

/// Peta isi lembar dari `data.semantik`.
///
/// Alamat sel = tabel (`key` = `tahap`) + kolom (`field_id`) + titik ukur +
/// pengulangan. Satu sel server harus jatuh ke TEPAT SATU sel templat; kalau
/// kosong atau lebih dari satu (tahap kembar tanpa pembeda judul, titik ukur
/// ketik-sendiri semua 0, dua jawaban untuk satu sel) sel itu dilewati dan
/// dihitung sebagai catatan, tidak pernah ditebak.
PetaSemantik petakanSemantik(SemantikAwan sem, WorksheetTemplate template) {
  final sel = <String, SelAwan>{};
  final isian = <String, SelAwan>{};
  final tabelDisentuh = <String>{};
  var catatan =
      sem.takTerpetakan.length +
      sem.peringatan.length +
      sem.tabel.fold<int>(0, (n, t) => n + t.peringatan.length);

  final kunciDinilai = <String>{};
  final tujuan = <String, List<SelAwan>>{};
  // Nilai bernilai dari foto yang TIDAK mendarat di sel mana pun, per tabel
  // (kunci '' = tabel foto yang tak terpetakan ke tabel templat). Dilaporkan ke
  // teknisi; tidak pernah hilang diam-diam.
  final takDitempatkan = <String, int>{};
  void tak(String tabelId, [int n = 1]) =>
      takDitempatkan[tabelId] = (takDitempatkan[tabelId] ?? 0) + n;
  // Cadangan (mirip tapi tidak pasti): titik tercetak sedikit beda dari titik
  // templat. Dipakai hanya bila sel itu belum dapat jawaban pasti dan calonnya
  // tunggal; selalu ragu.
  final cadangan = <String, List<({SelAwan sel, String tabelId})>>{};
  for (final t in sem.tabel) {
    // Kunci yang sama persis dengan id tabel templat menunjuk tabel itu saja
    // (tabel sejenis berbagi `tahap`: UP/DOWN, 0°/90°/180°/270°).
    final persis = [
      for (final x in template.tabel)
        if (x.tabelId == t.key) x,
    ];
    final calon = persis.length == 1
        ? persis
        : [
            for (final x in template.tabel)
              if (x.tahap == t.key) x,
            if (!template.tabel.any((x) => x.tahap == t.key))
              for (final x in template.tabel)
                if (x.tabelId == t.key) x,
          ];
    TabelTemplate? tabel;
    if (calon.length == 1) {
      tabel = calon.single;
    } else if (calon.length > 1) {
      // Tahap kembar: hanya judul yang boleh membedakan, dan harus menang
      // sendirian.
      final skor = {
        for (final x in calon)
          x: _kata(t.judul).intersection(_kata(x.judul)).length,
      };
      final terbaik = skor.values.fold<int>(0, (a, b) => a > b ? a : b);
      final menang = [
        for (final e in skor.entries)
          if (e.value == terbaik) e.key,
      ];
      // Judul pendek yang sama persis ("UP", "0°") tidak lolos saringan kata
      // tiga huruf di atas; kesamaan seluruh judul tetap bukti yang sah bila
      // hanya satu tabel yang cocok.
      final judulSama = [
        for (final x in calon)
          if (_norm(t.judul ?? '').isNotEmpty &&
              _norm(t.judul ?? '') == _norm(x.judul))
            x,
      ];
      if (terbaik > 0 && menang.length == 1) {
        tabel = menang.single;
      } else if (judulSama.length == 1) {
        tabel = judulSama.single;
      } else {
        // Judul tidak membedakan (mis. Wave Length / Didynium / Absorbans
        // semua tahap sama): titik tercetak yang DEKAT dengan titik templat.
        tabel = _tabelTitikTerdekat(t, terbaik > 0 ? menang : calon, template);
      }
    }

    // Cadangan URUTAN baris: titik yang tercetak di kertas sering BUKAN titik
    // bawaan profil ("15 °C", "M0", nominal lain). Dipakai hanya bila TIDAK ADA
    // sel tabel ini yang cocok lewat titik ukur dan jumlah label baris di
    // kertas sama persis dengan jumlah baris templat.
    final urutan = tabel == null ? null : _urutanBaris(t, tabel, template);

    for (final c in t.sel) {
      if (!c.bukti.bisaDiisi) {
        // Server menyatakan sel ini kosong / tak terbaca: itu putusan atas SEL
        // itu (bukan "tidak tahu"), jadi jalur bentuk tidak mengisinya.
        if (tabel != null && c.bukti.kosong) {
          final dinilai = [
            for (final s in template.selAsli)
              if (s.tabelId == tabel.tabelId &&
                  s.fieldId == c.kolom &&
                  (c.pengulangan == 0 || s.repeatNo == c.pengulangan) &&
                  (c.barisKe != null
                      ? s.barisKe == c.barisKe
                      : urutan != null
                      ? s.barisKe == urutan[(c.titikTeks ?? '').trim()]
                      : c.titikUkur != null &&
                            s.titikUkur != null &&
                            (s.titikUkur! - c.titikUkur!).abs() < 1e-6))
                s,
          ];
          if (dinilai.length == 1) {
            tabelDisentuh.add(tabel.tabelId);
            kunciDinilai.add(dinilai.single.kunci);
          }
        }
        continue;
      }
      if (tabel == null) {
        catatan++;
        tak('');
        continue;
      }
      final barisKe = urutan?[(c.titikTeks ?? '').trim()];
      final cocok = [
        for (final s in template.selAsli)
          if (s.tabelId == tabel.tabelId &&
              s.fieldId == c.kolom &&
              (c.pengulangan == 0 || s.repeatNo == c.pengulangan) &&
              (c.barisKe != null
                  ? s.barisKe == c.barisKe
                  : urutan != null
                  ? s.barisKe == barisKe
                  : c.titikUkur == null ||
                        (s.titikUkur != null &&
                            (s.titikUkur! - c.titikUkur!).abs() < 1e-6)))
            s,
      ];
      if (cocok.isEmpty &&
          c.barisKe == null &&
          urutan == null &&
          c.titikUkur != null) {
        // Titik beda tipis (287.4 di kertas vs 287.7 di templat): hanya bila
        // tepat satu sel kolom/pengulangan itu dalam toleransi 1 %.
        final v = c.titikUkur!;
        final dekat = [
          for (final s in template.selAsli)
            if (s.tabelId == tabel.tabelId &&
                s.fieldId == c.kolom &&
                (c.pengulangan == 0 || s.repeatNo == c.pengulangan) &&
                s.titikUkur != null &&
                (s.titikUkur! - v).abs() <= v.abs() * 0.01)
              s,
        ];
        if (dekat.length == 1) {
          tabelDisentuh.add(tabel.tabelId);
          cadangan.putIfAbsent(dekat.single.kunci, () => []).add((
            sel: SelAwan(
              teks: c.bukti.teks,
              dicoret: c.bukti.dicoretDiganti,
              ragu: true,
            ),
            tabelId: tabel.tabelId,
          ));
          continue;
        }
      }
      if (cocok.length != 1) {
        catatan++;
        tak(tabel.tabelId);
        continue;
      }
      tabelDisentuh.add(tabel.tabelId);
      tujuan
          .putIfAbsent(cocok.single.kunci, () => [])
          .add(_selDariBukti(c.bukti));
    }
  }
  for (final e in tujuan.entries) {
    if (e.value.length == 1) {
      sel[e.key] = e.value.single;
    } else {
      // Dua jawaban untuk satu sel: tidak ada yang dipilih diam-diam.
      kunciDinilai.add(e.key);
      catatan++;
      final id = template.selAsli.firstWhere((s) => s.kunci == e.key).tabelId;
      tak(id, e.value.length);
    }
  }
  for (final e in cadangan.entries) {
    if (tujuan.containsKey(e.key) || e.value.length != 1) {
      // Sel sudah punya jawaban pasti, atau dua nilai berebut satu sel.
      kunciDinilai.add(e.key);
      catatan++;
      for (final v in e.value) {
        tak(v.tabelId);
      }
    } else {
      sel[e.key] = e.value.single.sel;
    }
  }

  for (final e in sem.bidang.entries) {
    if (!e.value.bisaDiisi) continue;
    final cocok = [
      for (final i in template.isian)
        if (i.kode == e.key || _ujung(i.kode) == e.key) i.kode,
    ];
    if (cocok.length != 1) continue; // bukan isian yang dibuka untuk pindai
    isian[cocok.single] = _selDariBukti(e.value);
  }

  return (
    sel: sel,
    isian: isian,
    tabelDisentuh: tabelDisentuh,
    catatan: catatan,
    takDitempatkan: takDitempatkan,
    kunciDinilai: kunciDinilai,
  );
}

/// Label baris kondisi lingkungan: "Suhu Ruang", "Suhu Ruangan", "Ruangan",
/// "Room Temp", "Ambient", "Lingkungan". Tidak pernah cocok dengan baris
/// bacaan alat ("Termokopel 3", "Indikator").
final _labelLingkungan = RegExp(
  r'\b(ruang(an)?|room|ambient|lingkungan)\b',
  caseSensitive: false,
);

/// Baris kondisi LINGKUNGAN di tabel templat ("Suhu Ruang" pada grid
/// Enclosure): bukan pembacaan alat, jadi pita rentang kerja ALAT tidak berlaku
/// (suhu ruang 23,6 °C di lembar bath 50 °C bukan keraguan bacaan).
bool _barisLingkungan(WorksheetTemplate template, SelTemplateAsli s) {
  for (final t in template.tabel) {
    if (t.tabelId != s.tabelId) continue;
    for (final b in t.baris) {
      if (b.barisKe == s.barisKe) {
        return _labelLingkungan.hasMatch(b.label);
      }
    }
  }

  return false;
}
