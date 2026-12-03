import '../../models/worksheet_template.dart' show AturanSelAsli;
import '../aturan_formulir_asli.dart' show VonisAturan;
import '../vonis_sel_foto.dart';
import 'aturan_format_sel.dart';

/// Status satu sel sesudah pembacaan foto formulir asli. Lapisan DATA saja:
/// tidak ada tampilan di sini, dan tidak ada yang berubah di layar dari berkas
/// ini.
///
/// Empat status ini ringkasan atas hasil yang SUDAH ada (coretan, galat/tinta
/// tanpa bacaan, keyakinan ML Kit, gerbang format dan pita dari server, vonis
/// aturan formulir). Tidak ada ambang baru dan tidak ada angka baru: kalau
/// salah satu masukan berubah, status ikut berubah, tidak ada keputusan
/// tersembunyi di sini.
///
/// Tidak satu pun dari keempatnya berarti "benar". Bacaan tangan tetap USULAN
/// yang wajib dikonfirmasi teknisi (tidak pernah hijau, tidak ada "terima
/// semua"). [extracted] cuma berarti "lolos semua gerbang yang ada, layak jadi
/// usulan kuning".
enum StatusSelBaca {
  /// Ada bacaan angka, lolos gerbang bentuk dan pita, keyakinan tidak rendah.
  /// Keyakinan yang tidak dilaporkan ML Kit (`null`) TIDAK menurunkan status:
  /// jalur lembar sekarang juga meloloskannya sebagai usulan kuning
  /// (`NilaiVonisFoto.dari(null)` = tidakDiketahui, nilainya ditampilkan).
  extracted,

  /// Ada tinta atau bacaan, tetapi tidak bisa dipercaya: potongan dicoret,
  /// sel bertinta tanpa bacaan (atau pembacanya gagal), atau keyakinan di
  /// bawah ambang kuning. Sel kosong dan merah, teknisi yang mengetik.
  lowConfidence,

  /// Ada bacaan dengan keyakinan cukup, tetapi gagal diperiksa terhadap
  /// kertas atau server: bukan angka, di luar kotak, bentuk tidak cocok dengan
  /// jumlah desimal sel, di luar pita, atau menabrak aturan formulir. Nilainya
  /// tidak dipercaya sebelum teknisi memeriksa.
  needsValidation,

  /// Tidak ada tulisan di sel. Tetap kosong dan tidak ikut review.
  notFound,
}

/// Semua alasan yang berlaku untuk satu sel. Satu sel bisa punya beberapa.
enum AlasanStatusSel {
  /// [StatusSelBaca.notFound]
  tidakAdaTulisan,

  /// [StatusSelBaca.lowConfidence]: `DeteksiCoretan` menandai potongannya.
  coretan,

  /// [StatusSelBaca.lowConfidence]: sel bertinta tanpa bacaan, atau pembaca
  /// melempar galat.
  tintaTanpaBacaan,

  /// [StatusSelBaca.lowConfidence]: keyakinan di bawah [AmbangKeyakinan.kuning].
  keyakinanRendah,

  /// [StatusSelBaca.needsValidation]: teks bukan angka.
  bukanAngka,

  /// [StatusSelBaca.needsValidation]: tulisan keluar dari kotak sel.
  diLuarKotak,

  /// [StatusSelBaca.needsValidation]: bentuk tulisan tidak cocok dengan format
  /// sel (jumlah desimal, tanda minus, panjang). Pemisah yang hilang tidak
  /// ditebak.
  formatTidakCocok,

  /// [StatusSelBaca.needsValidation]: angka di luar pita `aturan` sel (min,
  /// maks, rasio ke nominal) atau pita wajar isian.
  diLuarPita,

  /// [StatusSelBaca.needsValidation]: aturan formulir menurunkan sel ini ke
  /// kuning atau merah (`AturanFormulirAsli`).
  aturanFormulir,

  /// [StatusSelBaca.needsValidation]: halaman diratakan dari garis tabel
  /// (cadangan saat jangkar teks gagal, `HasilBacaAsli.geometriDariGrid`),
  /// bukan dari jangkar. Letak potongan belum terbukti di foto asli, jadi
  /// bacaan yang lolos gerbang lain pun tidak dianggap [StatusSelBaca.extracted].
  geometriCadangan,
}

/// Putusan status satu sel beserta semua alasannya.
class HasilStatusSel {
  const HasilStatusSel({required this.status, required this.alasan});

  final StatusSelBaca status;
  final Set<AlasanStatusSel> alasan;

  @override
  String toString() => 'HasilStatusSel($status, $alasan)';
}

/// Tentukan [StatusSelBaca] satu sel dari hasil baca. Murni: tidak membaca
/// citra, tidak melempar, tidak mengubah teks.
///
/// Urutan (yang lebih atas menang, alasannya tetap dikumpulkan semua):
/// 1. [dicoret] -> lowConfidence. Potongan tidak pernah dibaca.
/// 2. [gagalDibaca] -> lowConfidence. Tinta ada, bacaan tidak.
/// 3. teks kosong -> notFound. Sel kosong tetap kosong.
/// 4. keyakinan di bawah ambang kuning -> lowConfidence.
/// 5. bukan angka, di luar kotak, format tidak cocok, di luar pita, vonis
///    aturan formulir bukan tetap, atau [geometriCadangan] -> needsValidation.
/// 6. selain itu -> extracted.
///
/// [aturan] = `aturan` sel dari server; format dan pita diperiksa dari situ
/// (sama dengan alur pindai). Tanpa [aturan] hanya bentuk umum yang dijaga.
/// [wajar] = pita tambahan untuk sel tanpa [aturan] (mis. isian suhu).
HasilStatusSel putuskanStatusSelBaca({
  required String? teks,
  required double? keyakinan,
  required bool didalamKotak,
  bool dicoret = false,
  bool gagalDibaca = false,
  AturanSelAsli? aturan,
  bool Function(double nilai)? wajar,
  VonisAturan vonisAturan = VonisAturan.tetap,
  AmbangKeyakinan ambang = AmbangKeyakinan.bawaan,
  bool geometriCadangan = false,
}) {
  if (dicoret) {
    return const HasilStatusSel(
      status: StatusSelBaca.lowConfidence,
      alasan: {AlasanStatusSel.coretan},
    );
  }

  if (gagalDibaca) {
    return const HasilStatusSel(
      status: StatusSelBaca.lowConfidence,
      alasan: {AlasanStatusSel.tintaTanpaBacaan},
    );
  }

  final t = teks?.trim() ?? '';
  if (t.isEmpty) {
    return const HasilStatusSel(
      status: StatusSelBaca.notFound,
      alasan: {AlasanStatusSel.tidakAdaTulisan},
    );
  }

  final alasan = <AlasanStatusSel>{};

  final yakin = NilaiVonisFoto.dari(keyakinan, ambang: ambang);
  final rendah = !yakin.nilainyaDitampilkan;
  if (rendah) alasan.add(AlasanStatusSel.keyakinanRendah);

  final nilai = double.tryParse(t.replaceAll(',', '.'));
  if (nilai == null || !nilai.isFinite) {
    alasan.add(AlasanStatusSel.bukanAngka);
  } else {
    final format = AturanFormatSel.dari(aturan);
    final bentukSesuai = format != null
        ? format.lolos(t)
        : AturanFormatSel.bentukUmumLolos(t);
    if (!bentukSesuai) alasan.add(AlasanStatusSel.formatTidakCocok);

    if ((aturan != null && !aturan.lolos(nilai)) ||
        (wajar != null && !wajar(nilai))) {
      alasan.add(AlasanStatusSel.diLuarPita);
    }
  }

  if (!didalamKotak) alasan.add(AlasanStatusSel.diLuarKotak);
  if (vonisAturan != VonisAturan.tetap) {
    alasan.add(AlasanStatusSel.aturanFormulir);
  }
  if (geometriCadangan) alasan.add(AlasanStatusSel.geometriCadangan);

  final status = rendah
      ? StatusSelBaca.lowConfidence
      : alasan.isEmpty
      ? StatusSelBaca.extracted
      : StatusSelBaca.needsValidation;

  return HasilStatusSel(status: status, alasan: alasan);
}
