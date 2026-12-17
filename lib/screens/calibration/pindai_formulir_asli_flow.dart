import 'dart:async';
import 'dart:io' show File;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img show Image;
import 'package:path_provider/path_provider.dart';

import '../../l10n/app_localizations.dart';
import '../../models/worksheet_template.dart';
import '../../providers/catatan_identifikasi_provider.dart';
import '../../providers/kesiapan_pindai_lembar_provider.dart';
import '../../providers/pindai_lembar_awan_provider.dart';
import '../../providers/sumber_foto_provider.dart';
import '../../providers/worksheet_scan_provider.dart';
import '../../services/aturan_formulir_asli.dart';
import '../../services/foto_tertinggal.dart';
import '../../services/hapus_berkas_foto.dart';
import '../../services/foto_untuk_ocr.dart';
import '../../services/jalankan_pindai.dart' show GagalPindai;
import '../../services/modul_pembaca_teks.dart';
import '../../services/jalankan_pindai_asli.dart';
import '../../services/jenis_lembar.dart' show FormulirDikenal, namaPendekJudul;
import '../../services/identitas_kertas.dart' show IdentitasKertas;
import '../../core/theme/beku_lembar_kerja.dart';
import '../pindai/dari_foto_lembar.dart';
import 'lembar_kerja_screen.dart';
import '../../services/ocr_angka/aturan_format_sel.dart' show AturanFormatSel;
import '../../services/pembaca_halaman.dart'
    show PembacaHalaman, sapuBerkasPindaiLama;
import '../../services/pembaca_sel.dart' show PembacaSel;
import '../../services/urutan_kertas.dart';
import '../../models/bacaan_lembar_awan.dart';
import '../../services/visual/bacaan_halaman_awal.dart';
import '../pindai/gerbang_mutu_foto_dialog.dart';
import '../pindai/tambahan_foto_isian.dart';
import '../../services/visual/lembar_awan_ke_lembar.dart';
import '../../services/visual/perluas_baris_foto.dart';
import '../../services/visual/tetapkan_isi_sel.dart' show StatusIsiSel;
import '../../services/pesan_galat_pindai.dart';
import '../../services/pindai_lembar_awan_service.dart'
    show JenisGalatAwan, pesanGalatAwan;
import '../../services/peta_tabel_foto.dart' show SelTabelFoto;
import '../../services/potong_sel_foto.dart' show decodeFotoDiIsolate;
import '../../widgets/dialog_foto_ulang.dart';
import '../../widgets/konfirmasi_foto_tertinggal.dart';
import 'grid_sensor_state.dart' show idTabelGridServer;
import 'lembar_kerja_state.dart';

/// Batas sisi foto lembar asli (px) — lihat komentar di [pindaiFormulirAsli].
const batasSisiFotoAsli = 4200;

/// Pemisah `tabelId` dan `fieldId` di kunci baris review (satu layar review
/// untuk semua tabel; pH punya dua tabel dengan titik yang sama).
const _pisah = '@@';

/// Penanda baris review isian Env./header (bukan nama tabel mana pun).
const _kodeIsian = '@isian';

/// "Foto lembar kerja" — SEMUA diproses di HP (K-50-11): foto seluruh lembar →
/// kenali formulir (kode tercetak) → luruskan → ML Kit per sel → angka LANGSUNG
/// masuk lembar (tanpa layar review; keputusan pemilik 28 Nov 2026). Foto,
/// potongan, dan citra lurus hanya di memori; tidak ada yang diunggah. Hasil
/// OCR hanyalah USULAN: tulisan tangan tidak pernah hijau, sel yang tak
/// terbaca/di luar batas tetap kosong, dan tiap sel yang masuk ditandai
/// "perlu dicek" di lembar.
///
/// Mengembalikan jumlah sel yang masuk lembar (0 = dibatalkan/gagal; pesan
/// sudah ditampilkan).
///
/// ## Foto ulang
///
/// Kalau fotonya sendiri yang salah (buram, gelap, terpotong, dst. —
/// [fotoUlangMembantu]), alasannya ditampilkan di dialog dengan tombol
/// "Foto ulang" yang membuka kamera lagi dan mengulang SELURUH alur, di
/// dalam pemanggilan yang sama (nilai kembalian dan penjaga `_sedangMemindai`
/// pemanggil tetap berlaku). Tiap percobaan adalah panggilan [_pindaiSekali]
/// tersendiri yang SUDAH selesai sebelum dialog tampil: citra foto gagal yang
/// puluhan MB tidak ikut tertahan selama percobaan berikutnya.
///
/// ## Foto awal (dari "Pindai lembar kerja" di beranda)
///
/// [bitaAwal] = JPEG kamera yang SUDAH diambil di beranda (apa adanya, bukan
/// citra hasil decode). Dipakai HANYA untuk percobaan PERTAMA, melewati kamera
/// dan pemulihan foto tertinggal; selebihnya identik dengan foto kamera biasa
/// (decode yang sama, `_kenali` tetap memeriksa ulang kode formulir terhadap
/// [template]). Sekali pakai: "Foto ulang" dan pemanggilan berikutnya kembali
/// ke kamera. `null` = perilaku lama persis. Tidak ditulis ke disk dan tidak
/// diunggah — hanya di memori (pemanggil yang memegang byte-nya; fungsi ini
/// tidak menyimpannya).
///
/// [tanpaDialogFotoUlang] = lembar dibuka dari foto beranda: foto yang gagal
/// tidak memunculkan dialog "Tutup / Foto ulang", hanya pesan alasannya;
/// memotret ulang lewat tombol "Foto ulang" di lembar. Bawaan `false` (jalur
/// manual tidak berubah).
Future<int> pindaiFormulirAsli({
  required BuildContext context,
  required WidgetRef ref,
  required LembarKerjaState isian,
  required WorksheetTemplate template,
  JalankanPindaiAsli? mesin,
  Uint8List? bitaAwal,
  bool tanpaDialogFotoUlang = false,
  BangunLembarPindahan? bangunLembar,
}) async {
  var awal = bitaAwal;
  while (true) {
    _UsulFotoUlang? usul;
    final dipakai = awal;
    awal = null; // Sekali pakai: percobaan berikutnya selalu lewat kamera.
    final terisi = await _pindaiSekali(
      context: context,
      ref: ref,
      isian: isian,
      template: template,
      mesin: mesin,
      bitaAwal: dipakai,
      bangunLembar: bangunLembar,
      mintaFotoUlang: (u) => usul = u,
    );

    final u = usul;
    if (u == null) return terisi;
    if (!context.mounted || isian.sudahDibuang) return 0;

    // Lembar dari foto beranda: alasannya cukup satu pesan, dan "Foto ulang"
    // adalah tombol kecil yang sudah ada di lembar; tidak ada dialog dua tombol.
    if (tanpaDialogFotoUlang) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const ValueKey('pesan-foto-gagal'),
          duration: const Duration(seconds: 10),
          content: Text(
            u.halamanTerpotong
                ? '${u.pesan}\n${l10n.lkAsliHalamanTerpotong}'
                : u.pesan,
          ),
        ),
      );

      return 0;
    }

    final ulang = await tawarkanFotoUlang(
      context,
      pesan: u.pesan,
      halamanTerpotong: u.halamanTerpotong,
    );
    if (!ulang || !context.mounted) return 0;
  }
}

/// Alasan gagal yang layak ditawari "Foto ulang" + teks yang ditampilkan.
typedef _UsulFotoUlang = ({String pesan, bool halamanTerpotong});

/// Foto ulang membantu bila yang salah FOTONYA. Tidak membantu bila lembarnya
/// yang salah (formulir lain, revisi beda) atau formulirnya belum siap —
/// memotret lagi hanya mengulang penolakan yang sama.
///
/// `switch` penuh tanpa `default`: sebab baru di [GagalPindaiAsli] tidak
/// bisa dikompilasi sebelum diputuskan di sini.
bool fotoUlangMembantu(GagalPindaiAsli sebab) => switch (sebab) {
  GagalPindaiAsli.mutu ||
  GagalPindaiAsli.jangkarKurang ||
  GagalPindaiAsli.jangkarTidakMenyebar ||
  GagalPindaiAsli.fotoTerbalik ||
  GagalPindaiAsli.kodeTidakTerbaca ||
  GagalPindaiAsli.revisiTidakTerbaca ||
  GagalPindaiAsli.pembacaMati => true,
  GagalPindaiAsli.belumSiap ||
  GagalPindaiAsli.geometriBelumLengkap ||
  GagalPindaiAsli.formulirLain ||
  GagalPindaiAsli.revisiBeda => false,
};

/// Halaman terpotong: jangkar (tulisan cetak formulir) terlalu sedikit atau
/// menumpuk di satu sisi — tanda utama bagian kertas tidak masuk foto.
bool sebabHalamanTerpotong(GagalPindaiAsli sebab) =>
    sebab == GagalPindaiAsli.jangkarKurang ||
    sebab == GagalPindaiAsli.jangkarTidakMenyebar;

/// Satu percobaan penuh: ambil foto → baca → layar review → isi lembar.
/// [mintaFotoUlang] dipanggil (lalu fungsi ini mengembalikan 0) bila alasan
/// gagalnya layak ditawari foto ulang; kalau tidak, pesan lewat snackbar.
/// [bitaAwal] non-null = JPEG yang sudah diambil pemanggil: kamera TIDAK
/// dibuka untuk percobaan ini.
Future<int> _pindaiSekali({
  required BuildContext context,
  required WidgetRef ref,
  required LembarKerjaState isian,
  required WorksheetTemplate template,
  required void Function(_UsulFotoUlang usul) mintaFotoUlang,
  JalankanPindaiAsli? mesin,
  Uint8List? bitaAwal,
  BangunLembarPindahan? bangunLembar,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);

  void kabar(String pesan) =>
      messenger.showSnackBar(SnackBar(content: Text(pesan)));

  // Sisa berkas sementara pindai yang tertinggal (proses mati di tengah baca)
  // disapu dulu. Tidak ditunggu dan tidak boleh menggagalkan pindai.
  unawaited(
    getTemporaryDirectory()
        .then(sapuBerkasPindaiLama)
        .then<void>((_) {}, onError: (Object _) {}),
  );

  final Uint8List bita;
  if (bitaAwal != null) {
    // Foto dari beranda: sudah di memori, tanpa berkas. Kamera tidak dibuka.
    // Beranda memotretnya dengan batas dan mutu yang sama dengan di bawah.
    bita = bitaAwal;
  } else {
    // Batas 4200 px per sisi, mutu JPEG 100 — sama dengan jalur foto tabel.
    // Dulu foto PENUH (alasannya: tiap piksel yang dibuang hilang dari angka).
    // Tapi yang dibaca per sel di sini citra HASIL PERATAAN di kanvas tetap
    // 3 px/pt (A4 ≈ 1785×2526 px, `JalankanPindaiAsli.skalaPxPerPt`), jadi
    // piksel di atas ~4200 tidak pernah sampai ke ML Kit sel — yang tersisa
    // cuma decode + salinan citra 50–200 MP yang membuat HP murah kehabisan
    // memori (OOM) lalu aplikasinya ditutup sistem. Mutunya TIDAK diturunkan:
    // artefak JPEG di garis tipis yang bikin `4,04` kebaca `404`.
    final File? berkas;
    try {
      berkas = await ambilFotoAtauPulihkan(
        ref.read(sumberFotoProvider),
        pakaiTertinggal: (f) => konfirmasiFotoTertinggal(context, f),
        maxWidth: batasSisiFotoAsli,
        maxHeight: batasSisiFotoAsli,
        imageQuality: 100,
        // Bingkai panduan kamera sendiri mengikuti bentuk halaman templat.
        rasioKertas: _rasioKertas(template),
      );
    } catch (e, st) {
      // Izin kamera ditolak, kamera tidak ada, dsb. Dulu lolos tanpa pesan.
      catatGalatPindai('asli-kamera', e, st);
      kabar(pesanGalatPindai(l10n, e, umum: l10n.lkAsliGagalUmum));
      return 0;
    }
    if (berkas == null) return 0;

    try {
      bita = await berkas.readAsBytes();
    } catch (e, st) {
      catatGalatPindai('asli-baca-berkas', e, st);
      await hapusBerkasFoto(berkas);
      kabar(pesanGalatPindai(l10n, e, umum: l10n.lkPindaiGagalFoto));
      return 0;
    }
    await hapusBerkasFoto(berkas);

    // Gerbang mutu: foto jelas buram/gelap/silau ditawari jepret ulang SEBELUM
    // panggilan awan (jatah terbatas). Foto baik lewat tanpa dialog.
    if (!context.mounted || isian.sudahDibuang) return 0;
    final gerbang = await gerbangMutuFoto(
      context,
      bita,
      periksa: ref.read(pemeriksaMutuFotoProvider),
    );
    if (!context.mounted || isian.sudahDibuang) return 0;
    if (gerbang.ulangi) {
      return _pindaiSekali(
        context: context,
        ref: ref,
        isian: isian,
        template: template,
        mintaFotoUlang: mintaFotoUlang,
        mesin: mesin,
        bangunLembar: bangunLembar,
      );
    }
  }

  // ---- Jalur UTAMA: pembaca awan (keputusan pemilik 4 Des 2026) -------------
  // Foto dikirim ke server Sidik yang meneruskannya ke Gemini; hasilnya
  // dipetakan ke sel templat lalu masuk field lewat penerapan yang SAMA dengan
  // jalur ML Kit. Gagal apa pun (fitur mati 503, Gemini gagal 502, offline,
  // bentuk tabel tidak cocok) = ML Kit di bawah, tanpa dialog. [mesinUji]
  // (tes) selalu memakai mesin suntikan.
  final mesinUji = mesin ?? ref.read(mesinPindaiAsliProvider);
  // Tabel foto berangka yang tidak mendarat di tabel templat mana pun
  // (pembaca awan sudah membaca, bentuknya tidak cocok): dikabarkan ke teknisi
  // di akhir, bukan formulir kosong diam-diam.
  var tabelTakCocok = false;
  if (mesinUji == null) {
    // Kamera (bila dibuka) baru saja kembali: pastikan layar masih ada.
    if (!context.mounted || isian.sudahDibuang) return 0;
    final dariAwan = await _bacaDariAwan(
      context: context,
      ref: ref,
      bita: bita,
      template: template,
      isian: isian,
    );
    if (!context.mounted || isian.sudahDibuang) return 0;
    // Foto lembar jenis LAIN dari yang terbuka (resolver server). Jenis yang
    // dikenali app: lembar pindah otomatis ke jenis itu dan terisi dari foto
    // yang sama (keputusan pemilik 15 Des 2026: sistem yang sudah paham tidak
    // menyuruh teknisi memilih ulang). Isian yang sudah diketik di lembar ini
    // tidak hilang: salinan HP layar ini ditulis saat layar ditutup (Draf).
    // Kode tak dikenal / tak boleh dipindai / panggilan ulang gagal: pesan
    // singkat seperti dulu, tanpa mengisi apa pun.
    final lain = dariAwan.lembarLain;
    if (lain != null) {
      final pindah = await pindahOtomatisKeJenisLain(
        context: context,
        ref: ref,
        isian: isian,
        bita: bita,
        kode: lain,
        bangunLembar: bangunLembar,
      );
      if (pindah) return 0;
      if (!context.mounted || isian.sudahDibuang) return 0;
      kabar(l10n.lkAsliFormulirLain(lain));

      return 0;
    }
    // Bidang di luar tabel (identitas/spesifikasi) dan centang standar: masuk
    // dari bacaan awan yang SAMA, juga bila tabelnya tidak bisa dipetakan.
    var tambahan = 0;
    final awan = dariAwan.awan;
    if (awan != null) {
      tambahan =
          isian.terapkanBidangAwan(awan) +
          isian.terapkanCentangAwan(awan.centang) +
          isian.terapkanCentangPilihanAwan(awan.centang);
    }
    final hasilAwan = dariAwan.hasil;
    if (hasilAwan != null) {
      return _terapkanHasil(
        context: context,
        ref: ref,
        isian: isian,
        template: dariAwan.template,
        hasil: hasilAwan,
        tambahan: tambahan,
        tabelTakCocok: hasilAwan.tabelTakCocok,
      );
    }
    // Jenis tanpa peta formulir (jalur AI): tidak ada ML Kit sebagai cadangan
    // (butuh jangkar teks), jadi gagal baca = pesan jelas, bukan "peta belum
    // lengkap". Bacaan awan yang berhasil tapi tabelnya tak cocok tetap lewat
    // jalur biasa di bawah.
    if (template.asli.mode == 'ai') {
      kabar(
        tambahan > 0
            ? l10n.lkAsliTerisi(tambahan)
            // Respons ada tetapi tak memuat data lembar (foto acak): bukan
            // "gagal", cukup tidak ada yang terbaca.
            : (awan != null ? l10n.lkAsliTakAdaSel : l10n.pindaiAiGagal),
      );

      return tambahan;
    }
    tabelTakCocok = awan != null && tabelAwanTakCocok(awan, template);
    if (tambahan > 0 && awan != null && awan.tabel.isEmpty) {
      // Tidak ada tabel di foto (halaman identitas saja): tidak perlu ML Kit.
      kabar(l10n.lkAsliTerisi(tambahan));

      return tambahan;
    }
  }

  // Decode 4200 px = puluhan MB RGB. Di HP RAM kecil bisa kehabisan memori
  // (OutOfMemoryError dari isolate): dulu galat ini lolos tanpa pesan dan
  // alurnya berhenti diam-diam. Sekarang teknisi diberi tahu dan diminta
  // foto ulang; galatnya dicatat non-fatal.
  final img.Image? citra;
  try {
    citra = await decodeFotoDiIsolate(bita);
  } catch (e, st) {
    catatGalatPindai('asli-decode', e, st);
    kabar(pesanGalatPindai(l10n, e, umum: l10n.lkPindaiGagalFoto));
    return 0;
  }
  if (citra == null) {
    mintaFotoUlang((pesan: l10n.lkPindaiGagalFoto, halamanTerpotong: false));
    return 0;
  }

  if (!context.mounted || isian.sudahDibuang) return 0;

  // Dialog progres: pekerjaan berat jalan di Isolate, layar tetap hidup.
  _tampilkanProgres(context, l10n);

  // Pembaca ML Kit memegang sumber daya native: dibuat hanya kalau perlu dan
  // SELALU ditutup. [mesin] disuntik hanya oleh test.
  PembacaHalaman? halaman;
  PembacaSel? pembaca;
  HasilBacaAsli? hasil;
  String? galat;
  _UsulFotoUlang? usulUlang;

  try {
    JalankanPindaiAsli pakai;
    // [mesin] = parameter (tes yang memanggil langsung); `mesinPindaiAsliProvider`
    // = tes yang lewat layar lembar kerja. Produksi: keduanya null.
    if (mesinUji != null) {
      pakai = mesinUji;
    } else {
      final pabrik = ref.read(pabrikPembacaPindaiProvider);
      // Daftar jenis lembar HANYA kalau sudah ada di memori (beranda memuatnya):
      // tanpa panggilan jaringan baru dan tanpa menunggu. Dipakai mengenali
      // formulir dari judul tercetak (judul formulir lain yang lebih mirip
      // menolak, varian bernama sama dikenali ambigu). Kosong = hanya judul
      // jenis ini yang dibandingkan.
      final daftarKenal = ref.exists(kesiapanPindaiLembarProvider)
          ? ref.read(kesiapanPindaiLembarProvider).value?.dikenal
          : null;
      pakai = JalankanPindaiAsli(
        halaman: halaman = pabrik.halaman(),
        pembaca: pembaca = pabrik.sel(),
        dikenal: daftarKenal ?? const [],
      );
    }
    // Foto kamera apa adanya (bukan salinan terkompresi): pintu bertipe.
    hasil = await pakai.bacaFoto(
      FotoAsliKamera(citra, jpegAsli: bita),
      template: template,
    );
  } on PindaiAsliGagal catch (e) {
    galat = pesanGagalAsli(l10n, e);
    if (fotoUlangMembantu(e.sebab)) {
      usulUlang = (
        pesan: galat,
        halamanTerpotong: sebabHalamanTerpotong(e.sebab),
      );
    }
  } on ModulPembacaTeksBelumSiap {
    // ML Kit unbundled: modul `ocr` belum terunduh. Lembar tidak berubah,
    // isian manual tetap jalan.
    galat = l10n.lkModulPembacaTeksDiunduh;
  } catch (e, st) {
    // Dulu ditelan tanpa jejak: "Foto gagal diproses" di HP teknisi tidak
    // bisa dilacak sebabnya. Mentahnya ke log, kalimatnya tetap manusiawi.
    catatGalatPindai('asli-baca', e, st);
    galat = pesanGalatPindai(l10n, e, umum: l10n.lkAsliGagalUmum);
  } finally {
    await halaman?.tutup();
    await pembaca?.tutup();
    if (navigator.mounted) navigator.pop(); // tutup dialog progres
  }

  if (galat != null || hasil == null) {
    if (usulUlang != null) {
      // Alasan tabel tidak cocok (dari pembaca awan) didahulukan: lebih
      // spesifik daripada kegagalan ML Kit di belakangnya.
      mintaFotoUlang(
        tabelTakCocok
            ? (
                pesan: '${l10n.lkAsliTabelTakCocok}\n${usulUlang.pesan}',
                halamanTerpotong: usulUlang.halamanTerpotong,
              )
            : usulUlang,
      );
    } else if (tabelTakCocok) {
      // Pembaca awan sudah membaca tabelnya tetapi bentuknya tidak cocok, dan
      // ML Kit pun gagal: alasan yang paling berguna bagi teknisi.
      kabar(l10n.lkAsliTabelTakCocok);
    } else {
      kabar(galat ?? l10n.lkAsliGagalUmum);
    }
    return 0;
  }

  if (!context.mounted || isian.sudahDibuang) return 0;

  return _terapkanHasil(
    context: context,
    ref: ref,
    isian: isian,
    template: template,
    hasil: hasil,
    // Pembaca awan membaca tabel yang tak bisa dipetakan lalu ML Kit mengambil
    // alih: peringatan tabel hanya tampil bila ML Kit juga tidak mengisi apa
    // pun (lihat [_terapkanHasil]).
    tabelTakCocok: tabelTakCocok,
  );
}

/// Dialog progres yang tidak bisa ditutup sendiri; pemanggil menutupnya.
void _tampilkanProgres(BuildContext context, AppLocalizations l10n) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(l10n.lkAsliMemproses)),
          ],
        ),
      ),
    ),
  );
}

/// Id alat sesi kalibrasi yang sedang diisi, atau `null` bila belum dipilih
/// (tidak pernah ditebak; 0/negatif juga dianggap tidak ada).
int? _idAlatSesi(LembarKerjaState isian) {
  final id = isian.alat?.id;

  return id != null && id > 0 ? id : null;
}

/// Pembaca awan untuk [bita]: hasil yang sudah dibaca di beranda untuk foto
/// yang SAMA dipakai ulang (tanpa unggah kedua); selain itu foto dikirim
/// sekarang. `null` = pakai ML Kit (galat apa pun, atau tidak ada tabel/isian
/// yang bentuknya bisa dipetakan ke templat ini).
Future<
  ({
    HasilBacaAsli? hasil,
    BacaanLembarAwan? awan,
    WorksheetTemplate template,
    String? lembarLain,
  })
>
_bacaDariAwan({
  required BuildContext context,
  required WidgetRef ref,
  required Uint8List bita,
  required WorksheetTemplate template,
  required LembarKerjaState isian,
}) async {
  var awan = ambilBacaanAwan(bita);
  // Jawaban yang baru dipanggil DI SINI sudah dengan `kode_profil` lembar ini;
  // hanya jawaban pinjaman dari beranda yang mungkin belum.
  var panggilanBaru = false;
  // Beranda sudah mencoba dan gagal (502/429/timeout): jangan unggah ulang.
  // Pengecualian: gagal SEMENTARA di beranda (502/504/timeout) boleh dicoba
  // sekali lagi di sini ([awanBolehCobaUlang]); kuota habis/403 tidak.
  if (awan == null &&
      (!awanSudahDicoba(bita) || awanBolehCobaUlang(bita)) &&
      ref.read(pembacaAwanAktifProvider)) {
    panggilanBaru = true;
    tandaiAwanDicoba(bita);
    habiskanCobaUlangAwan(bita);
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    _tampilkanProgres(context, l10n);
    final jam = Stopwatch()..start();
    try {
      final r = await ref.read(bacaLembarAwanProvider)(
        bita,
        petunjukAlat: namaPendekJudul(template.judul),
        kodeProfil: template.templateId,
        equipmentId: _idAlatSesi(isian),
      );
      awan = r.bacaan;
      final pesanGalat = pesanGalatAwan(l10n, r.galat);
      if (pesanGalat != null) {
        messenger.showSnackBar(SnackBar(content: Text(pesanGalat)));
      }
      // Hanya jenis galat dan durasi (tanpa teks/citra) ke catatan lokal HP.
      if (r.galat?.jenis != JenisGalatAwan.dimatikan) {
        unawaited(
          ref
              .read(catatanIdentifikasiLembarProvider)
              .tulis('baca_awan', template.templateId, {
                'galat': r.galat?.jenis.name,
                'status': r.galat?.status,
                'durasi_ms': jam.elapsedMilliseconds,
              })
              .then<void>((_) {}, onError: (Object _) {}),
        );
      }
    } catch (e, st) {
      // Pembaca awan tidak boleh menghentikan pindai: cadangan ML Kit.
      catatGalatPindai('asli-awan', e, st);
      awan = null;
    } finally {
      if (navigator.mounted) navigator.pop(); // tutup dialog progres
    }
    if (awan != null) tempelBacaanAwan(bita, awan);
  }
  if (awan == null) {
    return (hasil: null, awan: null, template: template, lembarLain: null);
  }

  final kodeLain = awan.kodeProfilTerdeteksi;
  if (kodeLain != null &&
      kodeLain.trim().isNotEmpty &&
      kodeLain != template.templateId) {
    return (hasil: null, awan: null, template: template, lembarLain: kodeLain);
  }

  // Jawaban pinjaman dari beranda tanpa `semantik` (atau untuk profil lain
  // dari lembar yang dibuka): panggil ulang SEKALI dengan `kode_profil` lembar
  // ini. Gagal = tetap pakai jawaban lama; tidak ada panggilan kedua per foto.
  if (!panggilanBaru &&
      perluPanggilUlangUntukProfil(awan, template.templateId) &&
      !fotoSudahPanggilUlang(bita) &&
      ref.read(pembacaAwanAktifProvider) &&
      context.mounted) {
    tandaiSudahPanggilUlang(bita);
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    _tampilkanProgres(context, l10n);
    try {
      final r = await ref.read(bacaLembarAwanProvider)(
        bita,
        petunjukAlat: namaPendekJudul(template.judul),
        kodeProfil: template.templateId,
        equipmentId: _idAlatSesi(isian),
      );
      final baru = r.bacaan;
      if (baru != null) {
        tempelBacaanAwan(bita, baru);
        awan = baru;
      }
    } catch (e, st) {
      catatGalatPindai('asli-awan-ulang', e, st);
    } finally {
      if (navigator.mounted) navigator.pop(); // tutup dialog progres
    }
  }

  // Kertas memuat lebih banyak termokopel daripada baris lembar (oven/bath:
  // templat 9, kertas 10+ yang terisi): perluas baris lembar seperti tombol
  // "tambah termokopel" dan baris templat, lalu petakan seperti biasa.
  // Tidak pernah null di sini: dicek di atas, dan hanya diganti jawaban non-null.
  final bacaan = awan!;
  var pakai = template;
  final luas = perluasGridDariFoto(
    template,
    bacaan,
    idTabelGrid: idTabelGridServer,
  );
  if (luas != null && isian.grid != null) {
    isian.grid!.bentuk.perluasSensor(luas.jumlahTermokopel);
    pakai = luas.template;
  }

  return (
    hasil: bacaanAwanKeHasilAsli(bacaan, pakai),
    awan: bacaan,
    template: pakai,
    lembarLain: null,
  );
}

/// Hasil baca (awan atau ML Kit) -> usulan sel -> field lembar. Satu jalur
/// penerapan untuk keduanya.
int _terapkanHasil({
  required BuildContext context,
  required WidgetRef ref,
  required LembarKerjaState isian,
  required WorksheetTemplate template,
  required HasilBacaAsli hasil,
  int tambahan = 0,
  bool tabelTakCocok = false,
}) {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  void kabar(String pesan) =>
      messenger.showSnackBar(SnackBar(content: Text(pesan)));

  // ---- Susun usulan sel -----------------------------------------------------
  //
  // Alamat sel = (tabel_id, baris_ke, repeat_no, field_id) dari server, dibawa
  // di `fieldId` usulan sebagai `tabel@@baris@@field`. Titik ukur TIDAK
  // dipakai sebagai alamat: di lembar bertitik ketik-sendiri semua barisnya
  // bertitik 0. `titikUkur` baris review diisi peringkat letak di kertas
  // (`urutanKertas`) — cuma untuk mengurut dan sebagai kunci unik potongan.
  final sel = <SelTabelFoto>[];
  final urutTabel = [for (final t in template.tabel) t.tabelId];
  // Peringkat letak di kertas (tabel, baris demi baris, kiri ke kanan): urutan
  // sel di layar review. Bukan nomor baris/Repeat templat: geometrinya yang jujur.
  final peringkatKertas = urutanKertas(template.selAsli, urutTabel);

  // Aturan nalar formulir asli (Anak Timbangan 0541): hanya MENURUNKAN warna.
  // Cuma sel yang punya tempat mendarat di lembar yang ikut dinilai.
  final putusan = AturanFormulirAsli.berlakuUntuk(template.templateId)
      ? AturanFormulirAsli.periksa([
          for (final b in hasil.sel)
            if (isian.alamatFotoAsliAda(
              b.sel.tabelId,
              b.sel.barisKe,
              b.sel.repeatNo,
              tahap: b.sel.tahap,
            ))
              (
                kunci: b.sel.kunci,
                tabelId: b.sel.tabelId,
                barisKe: b.sel.barisKe,
                repeatNo: b.sel.repeatNo,
                teks: b.bacaan.teks?.trim() ?? '',
                gagalDibaca: hasil.gagalDibaca.contains(b.sel.kunci),
                resolusi: b.sel.aturan?.resolusi,
                desimal: b.sel.aturan?.desimal,
                // Nominal blok diketik SEKALI per keping, di tabel Standard
                // pertama — tabel lain punya baris sendiri yang kosong.
                teksNominal: isian.teksNominalFotoAsli(
                  AturanFormulirAsli.tabelNominal,
                  b.sel.barisKe,
                ),
              ),
        ])
      : const <String, PutusanAturan>{};

  for (final b in hasil.sel) {
    final s = b.sel;
    final teks = b.bacaan.teks?.trim() ?? '';
    final gagalDibaca = hasil.gagalDibaca.contains(s.kunci);
    final vonisAturan = putusan[s.kunci]?.vonis ?? VonisAturan.tetap;

    // Sel kosong di kertas = tetap kosong di lembar. Sel yang GAGAL dibaca
    // (galat ML Kit) bukan sel kosong: dia ikut review sebagai MERAH kosong.
    // Begitu juga sel kosong di blok yang terisi sebagian (blok tidak lengkap).
    if (teks.isEmpty && !gagalDibaca && vonisAturan != VonisAturan.merah) {
      continue;
    }

    // Baris kertas yang tidak punya padanan di lembar (kertas mencetak lebih
    // banyak baris/Repeat daripada yang diatur untuk alat ini) tidak ikut
    // review: tidak ada kotak tempat mendaratnya.
    if (!isian.alamatFotoAsliAda(
      s.tabelId,
      s.barisKe,
      s.repeatNo,
      tahap: s.tahap,
    )) {
      continue;
    }

    // Teks bukan angka, atau tulisan keluar kotak → MERAH (nilainya tidak
    // ditampilkan, teknisi mengetik sendiri).
    final nilaiTabel = parseAngka(teks);
    // Bentuk tulisan dicek terhadap format sel dari server (jumlah desimal,
    // boleh negatif): "401" di sel 2 desimal TIDAK ditebak jadi 4,01 (pemisah
    // yang hilang tidak bisa dipastikan titik atau koma), dan "4,0" atau
    // "4,011" juga ditolak. Tanpa jumlah desimal di templat, bentuk umum
    // (satu pemisah, digit ASCII saja) tetap dijaga; "701" belum tertangkap.
    final formatSel = AturanFormatSel.dariLuas(s.aturan);
    // Bacaan awan memberi tulisan apa adanya: jumlah desimal yang beda tidak
    // membuang nilai (sudah ditandai ragu di pemetaan), hanya bentuk umumnya
    // yang dijaga.
    final dariAwan = hasil.ukur.durasiMs.containsKey('awan');
    final bentukSesuai = (formatSel != null && !dariAwan)
        ? formatSel.lolos(teks)
        : AturanFormatSel.bentukUmumLolos(teks);
    // Batas `aturan` sel dari server dicek DI HP juga: angka di luar pita
    // (atau rasio ke nominal meleset) = MERAH dan dikosongkan, bukan usulan.
    final bisaDibaca =
        b.bacaan.didalamKotak &&
        nilaiTabel != null &&
        bentukSesuai &&
        (dariAwan || (s.aturan?.lolos(nilaiTabel) ?? true));
    final urut = 1000.0 + (peringkatKertas[s.kunci] ?? 0);
    final fieldId = '${s.tabelId}$_pisah${s.barisKe}$_pisah${s.fieldId}';

    final usulan = AturanFormulirAsli.terapkan(
      vonisAturan,
      teks: bisaDibaca ? teks : '',
      keyakinan: bisaDibaca ? b.bacaan.keyakinan : 0.0,
    );
    sel.add((
      titikUkur: urut,
      repeatNo: s.repeatNo,
      fieldId: fieldId,
      teks: usulan.teks,
      keyakinan: usulan.keyakinan,
    ));
  }

  // Isian Env./header: baris review juga, ditaruh paling atas daftar (urut
  // negatif, sebelum semua sel tabel). Di luar rentang wajar = MERAH.
  var noIsian = 0;
  for (final b in hasil.isian) {
    final kode = b.isian.kode;
    final teks = b.bacaan.teks?.trim() ?? '';
    noIsian++;
    if (teks.isEmpty && !hasil.gagalDibaca.contains(kunciPotonganIsian(kode))) {
      continue;
    }

    final nilai = parseAngka(teks);
    final bisaDibaca =
        b.bacaan.didalamKotak &&
        nilai != null &&
        AturanFormatSel.bentukUmumLolos(teks) &&
        wajarIsianLingkungan(kode, nilai);
    final urut = -1000.0 + noIsian;
    final fieldId = '$_kodeIsian$_pisah$noIsian$_pisah$kode';

    sel.add((
      titikUkur: urut,
      repeatNo: 1,
      fieldId: fieldId,
      teks: bisaDibaca ? teks : '',
      keyakinan: bisaDibaca ? b.bacaan.keyakinan : 0.0,
    ));
  }

  if (sel.isEmpty) {
    final dasar = tabelTakCocok
        ? l10n.lkAsliTabelTakCocok
        : l10n.lkAsliTakAdaSel;
    kabar(
      hasil.nilaiTakDitempatkan > 0
          ? '$dasar\n${l10n.lkAsliNilaiTakDitempatkan(hasil.nilaiTakDitempatkan)}'
          : dasar,
    );
    return 0;
  }

  // Foto lembar asli langsung masuk lembar (keputusan pemilik 28 Nov 2026: tanpa
  // layar "Isi cepat, satu per satu"). Hasil baca tetap USULAN: sel yang kosong,
  // bukan angka, di luar kotak, atau di luar batas `aturan` sudah dikosongkan di
  // atas dan TIDAK ikut masuk; yang masuk ditandai "perlu dicek" di lembar dan
  // tidak pernah hijau (`terapkanHasilFotoAsli` / `terapkanIsianFotoAsli`).
  //
  // Nilai RAGU (keyakinan rendah, huruf mirip digit dinormalkan, tulisan
  // keluar kotak, pengganti coretan) TETAP masuk bila bukti visualnya
  // membentuk satu angka yang lolos format dan batas sel (Part 7/11 pemilik,
  // 4 Des 2026): field itu sendiri yang menandainya (keyakinan dibawa ke
  // `BacaanMesin`, di bawah ambang kuning). Yang tidak bisa dijadikan satu
  // angka sudah kosong di atas: field dibiarkan dan nilai lama TIDAK ditimpa
  // (`terapkanHasilFotoAsli` tidak pernah menimpa kotak yang sudah terisi).
  final disetujui = [
    for (final s in sel)
      if (s.teks.trim().isNotEmpty) s,
  ];

  final tabelDisetujui =
      <
        ({
          String tabelId,
          String? tahap,
          int barisKe,
          int repeatNo,
          String fieldId,
          String teks,
          double? keyakinan,
        })
      >[];
  final isianDisetujui = <String, String>{};

  for (final s in disetujui) {
    final bagian = s.fieldId.split(_pisah);

    if (bagian.first == _kodeIsian) {
      isianDisetujui[bagian.last] = s.teks;
      continue;
    }

    tabelDisetujui.add((
      tabelId: bagian.first,
      tahap: template.tabel
          .where((t) => t.tabelId == bagian.first)
          .map((t) => t.tahap)
          .firstOrNull,
      barisKe: int.tryParse(bagian[1]) ?? 0,
      repeatNo: s.repeatNo,
      fieldId: bagian.last,
      teks: s.teks,
      keyakinan: s.keyakinan,
    ));
  }

  final terisi =
      isian.terapkanHasilFotoAsli(tabelDisetujui) +
      isian.terapkanIsianFotoAsli(isianDisetujui) +
      tambahan;

  // Hasil langsung di field lembar; tidak ada lembar status/review terpisah
  // (Part 12 pemilik, 4 Des 2026). Hanya satu kabar singkat jumlah isian.
  final kabarIsi = terisi == 0
      ? l10n.lkAsliTakAdaSel
      : template.centang.isEmpty
      ? l10n.lkAsliTerisi(terisi)
      : l10n.lkAsliTerisiCentangManual(terisi);
  // Ada tabel foto yang tidak cocok dengan formulir: alasannya selalu tampil
  // (di atas "tidak ada angka" bila tidak ada yang terisi sama sekali).
  final tampilTabel =
      tabelTakCocok && (terisi == 0 || hasil.ukur.durasiMs.containsKey('awan'));
  final kabarTabel = !tampilTabel
      ? kabarIsi
      : terisi == 0
      ? l10n.lkAsliTabelTakCocok
      : '$kabarIsi\n${l10n.lkAsliTabelTakCocok}';
  // Nilai foto yang tidak mendarat di sel mana pun (jalur semantik): tidak
  // pernah dibuang diam-diam.
  final kabarUtama = hasil.nilaiTakDitempatkan > 0
      ? '$kabarTabel\n${l10n.lkAsliNilaiTakDitempatkan(hasil.nilaiTakDitempatkan)}'
      : kabarTabel;
  // `catatanPemetaan` (catatan teknis) tetap tidak ditampilkan; yang tampil hanya
  // nilai bernilai yang tak bisa ditempatkan. Sel ragu ditandai di field.
  messenger.showSnackBar(SnackBar(content: Text(kabarUtama)));

  // Ukuran kerja (angka saja, tanpa teks/citra) ke catatan lokal HP.
  unawaited(
    ref
        .read(catatanIdentifikasiLembarProvider)
        .tulis('baca_otomatis', template.templateId, {
          ...hasil.ukur.keJson(),
          'terisi': terisi,
          'status': {
            for (final st in StatusIsiSel.values)
              st.name: hasil.statusIsi.values.where((v) => v == st).length,
          },
        })
        .then<void>((_) {}, onError: (Object _) {}),
  );

  return terisi;
}

/// Lebar ÷ tinggi halaman formulir (point), atau `null` bila templat tidak
/// memuatnya — kamera lalu memakai bingkai netral.
double? _rasioKertas(WorksheetTemplate template) {
  final h = template.halamanPt;
  if (h == null || h.w <= 0 || h.h <= 0) return null;

  return h.w / h.h;
}

/// Pita wajar isian kondisi lingkungan — angka di luarnya MERAH, bukan usulan.
///
/// Angkanya salinan yang sudah dipegang server (jangan diubah di sini saja):
/// suhu = `ocr.suhu.min/maks` 5–45 °C, kelembaban =
/// `CalibrationValidator::KELEMBABAN_MIN/MAKS` 20–90 %RH, tekanan udara =
/// `CalibrationRequest::TEKANAN_MIN_HPA/MAKS_HPA` 300–1100 hPa (penangkap salah
/// satuan kPa/Pa). Kode di luar ketiga keluarga itu tidak punya pita → tidak
/// pernah dibuka server untuk pindai, jadi di sini juga ditolak.
bool wajarIsianLingkungan(String kode, double nilai) {
  final ujung = kode.contains('.') ? kode.split('.').last : kode;
  final (min, maks) = switch (ujung) {
    final k when k.startsWith('suhu_') => (5.0, 45.0),
    final k when k.startsWith('kelembaban_') => (20.0, 90.0),
    final k when k.startsWith('tekanan_') => (300.0, 1100.0),
    _ => (double.nan, double.nan),
  };

  return nilai >= min && nilai <= maks;
}

/// Alasan berhenti → kalimat untuk teknisi. Formulir salah = berhenti dengan
/// pesan jelas, tidak pernah menebak.
/// Teks singkat satu alasan aturan nalar formulir asli, untuk layar review.
String teksAlasanAturan(AppLocalizations l10n, AlasanAturan a) => switch (a) {
  AlasanAturan.standarJauhDariNominal => l10n.aturanAsliStandarNominal,
  AlasanAturan.mpeBelumTersedia => l10n.aturanAsliMpeBelumAda,
  AlasanAturan.duaUutBerselisih => l10n.aturanAsliDuaUut,
  AlasanAturan.blokTidakLengkap => l10n.aturanAsliBlokTidakLengkap,
  AlasanAturan.bukanAngka => l10n.aturanAsliBukanAngka,
};

String pesanGagalAsli(AppLocalizations l10n, PindaiAsliGagal e) =>
    switch (e.sebab) {
      GagalPindaiAsli.belumSiap => l10n.lkAsliBelumSiap,
      GagalPindaiAsli.geometriBelumLengkap => l10n.lkAsliGeometriBelumLengkap,
      GagalPindaiAsli.kodeTidakTerbaca => l10n.lkAsliKodeTidakTerbaca,
      GagalPindaiAsli.formulirLain => l10n.lkAsliFormulirLain(e.terbaca ?? '?'),
      GagalPindaiAsli.revisiBeda => l10n.lkAsliRevisiBeda(e.terbaca ?? '?'),
      GagalPindaiAsli.revisiTidakTerbaca => l10n.lkAsliRevisiTidakTerbaca,
      GagalPindaiAsli.jangkarKurang => l10n.lkAsliJangkarKurang(e.jumlah ?? 0),
      GagalPindaiAsli.jangkarTidakMenyebar => l10n.lkAsliJangkarTidakMenyebar,
      GagalPindaiAsli.fotoTerbalik => l10n.lkAsliFotoTerbalik,
      GagalPindaiAsli.pembacaMati => l10n.lkAsliPembacaMati,
      GagalPindaiAsli.mutu => switch (e.mutu) {
        GagalPindai.mutuBuram => l10n.lkPindaiBuram,
        GagalPindai.mutuGelap => l10n.lkPindaiGelap,
        GagalPindai.mutuSilau => l10n.lkPindaiSilau,
        GagalPindai.mutuPantulan => l10n.lkPindaiPantulan,
        GagalPindai.mutuMiring => l10n.lkPindaiTerlaluMiring,
        GagalPindai.mutuKejauhan => l10n.lkPindaiKejauhan,
        _ => l10n.lkAsliGagalUmum,
      },
    };

/// Pembangun layar lembar untuk jenis hasil pindah otomatis. Bawaan
/// [_lembarPindahan] (`LembarKerjaScreen` dibungkus `BekuLembarKerja`); tes
/// menyuntikkan widget ringan.
typedef BangunLembarPindahan =
    Widget Function(
      BuildContext context,
      FormulirDikenal formulir,
      DariFotoLembar dariFoto,
    );

Widget _lembarPindahan(
  BuildContext context,
  FormulirDikenal formulir,
  DariFotoLembar dariFoto,
) => BekuLembarKerja(
  child: LembarKerjaScreen(
    profil: formulir.templateId,
    judulTambahan: namaPendekJudul(formulir.judul),
    dariFoto: dariFoto,
  ),
);

/// Jenis [kode] (`data.kode_profil_terdeteksi`) di antara [dikenal], atau
/// `null` bila kodenya kosong, tidak dikenal app, atau jenisnya belum boleh
/// dipindai ([boleh]). Id harus sama persis dengan `templateId` (yang sama
/// dengan `kode_profil` yang dikirim ke server).
FormulirDikenal? cariFormulirPindahan(
  Iterable<FormulirDikenal> dikenal,
  String? kode, {
  required bool Function(String templateId) boleh,
}) {
  final k = kode?.trim();
  if (k == null || k.isEmpty) return null;
  for (final d in dikenal) {
    if (d.templateId == k && boleh(k)) return d;
  }

  return null;
}

/// Jawaban pembaca awan [b] sudah membawa peta semantik untuk profil [kode]?
/// Bila belum (server memetakan ke profil yang DIMINTA, bukan yang terdeteksi),
/// isi lembar jenis [kode] butuh satu panggilan ulang dengan `kode_profil`
/// itu.
bool perluPanggilUlangUntukProfil(BacaanLembarAwan? b, String kode) =>
    b?.semantik?.profil != kode;

/// Pindah otomatis ke lembar jenis [kode] membawa foto [bita] yang sama.
/// `true` = route lembar baru sudah menggantikan layar ini (pemanggil tidak
/// boleh menyentuh [isian]/layar lagi). `false` = tidak pindah, tidak ada yang
/// diubah (pemanggil menampilkan pesan).
///
/// Batas: sekali pindah dan sekali panggilan ulang awan per foto
/// ([fotoSudahPindah], [fotoSudahPanggilUlang]). Panggilan ulang hanya bila
/// jawaban pertama belum memetakan ke profil [kode]; gagal = tidak pindah.
Future<bool> pindahOtomatisKeJenisLain({
  required BuildContext context,
  required WidgetRef ref,
  required LembarKerjaState isian,
  required Uint8List bita,
  required String kode,
  BangunLembarPindahan? bangunLembar,
}) async {
  if (fotoSudahPindah(bita)) return false;

  final KesiapanPindaiLembar kesiapan;
  try {
    kesiapan = await ref.read(kesiapanPindaiLembarProvider.future);
  } catch (e, st) {
    catatGalatPindai('asli-pindah-daftar', e, st);

    return false;
  }
  if (!context.mounted || isian.sudahDibuang) return false;
  final formulir = cariFormulirPindahan(
    kesiapan.dikenal,
    kode,
    boleh: kesiapan.bolehDipindai,
  );
  if (formulir == null) return false;

  var awan = ambilBacaanAwan(bita);
  if (perluPanggilUlangUntukProfil(awan, kode)) {
    if (fotoSudahPanggilUlang(bita) || !ref.read(pembacaAwanAktifProvider)) {
      return false;
    }
    tandaiSudahPanggilUlang(bita);
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    _tampilkanProgres(context, l10n);
    BacaanLembarAwan? baru;
    try {
      final r = await ref.read(bacaLembarAwanProvider)(
        bita,
        petunjukAlat: namaPendekJudul(formulir.judul),
        kodeProfil: kode,
        // No equipment_id here: the photo belongs to another instrument
        // type, so the session's equipment would shape the wrong profile.
      );
      baru = r.bacaan;
    } catch (e, st) {
      catatGalatPindai('asli-pindah-awan', e, st);
    } finally {
      if (navigator.mounted) navigator.pop(); // tutup dialog progres
    }
    if (baru == null) return false;
    tempelBacaanAwan(bita, baru);
    awan = baru;
  }

  // Respons terlambat: layar sudah ditutup/dibuang selama menunggu.
  if (!context.mounted || isian.sudahDibuang) return false;

  tandaiSudahPindah(bita);
  final dariFoto = DariFotoLembar(
    jpeg: bita,
    jenis: namaPendekJudul(formulir.judul),
    otomatis: true,
    identitas: awan == null ? IdentitasKertas.kosong : identitasDariAwan(awan),
    // Pindah lagi dari lembar baru tidak ditawarkan: batasnya sekali per foto.
    gantiJenis: (_) async => null,
  );
  final route = MaterialPageRoute<void>(
    builder: (ctx) =>
        (bangunLembar ?? _lembarPindahan)(ctx, formulir, dariFoto),
  );
  unawaited(Navigator.of(context).pushReplacement<void, void>(route));

  return true;
}
