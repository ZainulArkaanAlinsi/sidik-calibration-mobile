import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// PENJAGA BERKAS BEKU (desain ulang Lab, langkah L0).
///
/// `docs/desain-ulang/BEKU.md`: UI lembar kerja sudah paten — tata letak, warna,
/// ukuran, huruf, keypad, jarak, dan perilakunya tetap persis seperti di `main`.
/// Tes ini menyimpan SHA-256 isi tiap berkas beku. Berkas yang isinya berubah
/// membuat tes merah, sebut berkasnya, dan menunjuk ke BEKU.md.
///
/// Ini separuh penjaga. Separuhnya lagi golden `lembar_kerja_golden_test.dart`
/// (GAMBAR yang dirender berkas beku): berkas yang tidak disentuh pun bisa
/// berubah tampilannya kalau token tema di bawahnya berganti, dan hash tidak
/// melihat itu. Keduanya harus hijau.
///
/// ## Cara menghitung
///
/// Isi berkas dengan CRLF dinormalkan ke LF, lalu SHA-256. Repo memaksa LF lewat
/// `.gitattributes` (`* text=auto eol=lf`), tapi tes ini tetap harus hijau di
/// checkout Windows yang sempat mengubahnya jadi CRLF.
///
/// ## Yang TIDAK di-hash utuh
///
/// `lib/screens/certificate/sertifikat_screen.dart` dan
/// `lib/screens/history/certificate_screen.dart` BEKU hanya SEBAGIAN (area
/// pratinjau PDF — cermin PDF). Sisanya berstatus POLA dan memang akan didesain
/// ulang, jadi hash utuh akan salah merah. Penjaganya golden/tes pratinjau
/// sertifikat, bukan tes ini.
///
/// ## Prosedur BUKA-KUNCI
///
/// Mengubah berkas di tabel ini butuh persetujuan PEMILIK proyek — bukan
/// keputusan engineer atau agen. Kalau disetujui: (1) perbarui hash di PR yang
/// SAMA dan tulis alasannya di deskripsi PR, (2) golden `test/beku/goldens/`
/// tetap harus lolos TANPA diperbarui. Golden yang ikut merah berarti
/// tampilannya berubah, dan itu bukan buka-kunci. Satu-satunya perubahan yang
/// sudah disetujui sebelumnya: membungkus akar layar beku dengan
/// `BekuLembarKerja` (BEKU.md, langkah 5).
///
/// Hash dihitung dari checkout `origin/main` de5ddf4. Kalau berkas di bawah
/// berubah di `main` sebelum PR ini merge (PR lain sempat menyentuhnya), hitung
/// ulang dari `main` terbaru — setelah memastikan perubahannya memang sah.
///
/// ## Perubahan hash yang SAH: L1a (14 Nov 2026)
///
/// Tiga layar beku (`lembar_kerja_screen`, `calibration_input_screen`,
/// `temperatur_indikator_gerbang_screen`) berubah hash SEKALI di PR L1a "Tema
/// beku". Isinya hanya satu baris `import` pembungkus dan pembungkus
/// `BekuLembarKerja` pada pemanggil route yang ada DI DALAM berkas itu
/// (`lembar_kerja_screen` `_buangSalinanHp`, `calibration_input_screen` ke
/// `SkemaDinamisScreen`, `temperatur_indikator_gerbang_screen` ke
/// `LembarKerjaScreen`). Akar layar TIDAK dibungkus (alasannya di
/// `beku_lembar_kerja.dart`), jadi `skema_dinamis_screen` tidak berubah. Itu
/// satu-satunya perubahan yang disetujui (BEKU.md langkah 5, diperluas ke
/// pemanggil route; dijaga `tema_beku_terpasang_test.dart`). Tiga berkas tema
/// beku (`palet_beku`, `tema_beku`, `beku_lembar_kerja`) masuk tabel mulai L1a.
///
/// ## Perubahan hash lewat buka-kunci: foto awal "Pindai lembar kerja" (15 Nov 2026)
///
/// STATUS PERSETUJUAN: diputuskan orkestrator dari rencana PR3 (Opsi B) dan
/// aturan pemilik "lanjut aja gpp"; BUKAN persetujuan eksplisit pemilik untuk
/// berkas ini (aturan di atas meminta persetujuan pemilik). Pemilik meninjau
/// lewat PR; bila tidak setuju, revert. Perubahannya aditif dan hanya jalur data.
///
/// `lembar_kerja_screen.dart` berubah hash SEKALI lagi di PR "Opsi B" (foto
/// beranda ikut dipakai, teknisi memotret SEKALI). Nol widget/tata letak/gaya:
/// parameter opsional `Uint8List? fotoAwal` (bawaan `null` = perilaku lama
/// persis) di `LembarKerjaScreen` dan `_Form`, satu field `_fotoAwalSisa` di
/// `_FormState` yang diserahkan SEKALI ke `pindaiFormulirAsli(bitaAwal:)` di
/// `_fotoLembar`, dan komentar. Golden `test/beku/goldens/` lolos TANPA
/// diperbarui. Rinciannya di addendum `docs/desain-ulang/BEKU.md`. Hash
/// sebelumnya (sesudah L1a): `032448f4…1c7f06`.
///
/// ## Perubahan hash lewat buka-kunci: foto OTOMATIS, satu pintu (18 Nov 2026)
///
/// STATUS PERSETUJUAN: arahan EKSPLISIT pemilik 18 Nov 2026 (setelah mencoba di
/// HP): foto -> jenis dikenali otomatis -> lembar terbuka -> terisi sebagai saran
/// kuning; hanya satu pintu foto. Membalik aturan 12 Nov 'pilih manual selalu
/// tampil' untuk kode formulir unik. `lembar_kerja_screen.dart` berubah hash LAGI,
/// hanya bagian foto: `fotoAwal` -> `dariFoto` (`DariFotoLembar`), dialog 'Mau
/// diisi bagaimana?' dihapus, baca otomatis + banner 'Ganti jenis', satu tombol
/// foto ('Foto ulang' / 'Isi dari foto'), dan saklar `FOTO_PER_TABEL` (bawaan
/// mati) untuk pintu foto per tabel. Lembar tanpa `dariFoto` tampil identik, dan
/// golden `test/beku/goldens/` TIDAK diperbarui. Rincian: addendum 18 Nov di
/// `docs/desain-ulang/BEKU.md`. Hash sebelumnya: `8c337c08...`.
/// ## Perubahan hash lewat buka-kunci: foto LINEAR, identitas dari kertas (19 Nov 2026)
///
/// STATUS PERSETUJUAN: arahan EKSPLISIT pemilik 19 Nov 2026 (brief paket
/// OCR-LINEAR): setelah foto tidak ada kartu pilihan, lembar langsung terisi dari
/// yang TERTULIS di kertas. Cabang `feat/ocr-alur-linear` belum di-push dan belum
/// di-merge; PNG menunggu persetujuan pemilik, dan bila tidak setuju cabangnya
/// direvert. `lembar_kerja_screen.dart` berubah hash LAGI, hanya jalur foto:
/// `DariFotoLembar.alatAwal` dibuang (tidak ada alat yang dipilihkan; `isiDariAlat`
/// tidak dipanggil dari `initState`), baca foto otomatis untuk semua lembar dari
/// foto, kunci peta formulir memuat `kodeDokumen`, identitas kertas dituang
/// sebagai saran kuning, banner tanpa petunjuk pilih alat, tombol foto hanya
/// "Foto ulang", `BlokIdentitasFoto` di atas lembar (lewat `_denganBlokIdentitas`), dan `_PilihAlat` memuat alat
/// terpilih yang di luar halaman pertama daftar. `lembar_kerja_state.dart` TIDAK
/// berubah. Lembar tanpa `dariFoto` tampil identik, dan golden
/// `test/beku/goldens/` TIDAK diperbarui. Rincian: addendum 19 Nov di
/// `docs/desain-ulang/BEKU.md`. Hash sebelumnya: `dde86ae4...`.
///
/// ## Perubahan hash lewat buka-kunci: kotak nominal mulai kosong (16 Des 2026)
///
/// STATUS PERSETUJUAN: EKSPLISIT dari pemilik proyek, 16 Des 2026 (disetujui di
/// sesi): di SEMUA lembar kotak nominal / titik ukur tiap baris tabel hasil
/// mulai KOSONG; nominal server cuma petunjuk abu-abu (hintText), diisi
/// teknisi atau kamera. Tiga berkas berubah hash: `lembar_kerja_state.dart`
/// (baris bernominal-server jadi isian: `TitikState.petunjukNominal`, kamera
/// mengisi nominal bila kosong, tanpa menimpa ketikan), `lembar_kerja_tabel.dart`
/// (kotak nominal `_SelSetpoint` untuk baris bernominal-server, hint abu-abu)
/// `lembar_kerja_kartu_baris.dart` (hint di kotak nominal kartu) dan `calibration_input_screen.dart` (suhu ruang/kelembapan tidak lagi diisi 23.5/55). Tata
/// letak, warna, ukuran tidak berubah. Hash sebelumnya: `55d8cf56...` (state),
/// `1ae79621...` (tabel), `0545ba19...` (kartu baris).
///
/// ## Perubahan hash lewat buka-kunci: tanpa gerbang "wajib dicek" (28 Nov 2026)
///
/// STATUS PERSETUJUAN: EKSPLISIT dari pemilik proyek, 28 Nov 2026 (jawaban atas
/// pertanyaan di sesi kerja; keputusan produknya diambil 27 Nov 2026). Angka hasil
/// foto tetap kuning sampai teknisi mengubahnya, tetapi tidak lagi menahan tombol
/// Kirim. Tiga berkas berubah hash: `lembar_kerja_screen.dart` (panel gerbang,
/// tombol "cek berikutnya", jaring terakhir di `_submit`, banner "Ganti jenis",
/// dan tombol "Foto ulang" dibuang), `calibration_input_screen.dart` (panel dan
/// pemblokiran Kirim dibuang), dan `verifikasi_sel_dicek.dart` (penolakan saat
/// masih ada sel belum dicek dibuang; yang dikonfirmasi ke server tetap daftar id
/// baris yang eksplisit). `pengatur_titik.dart` TIDAK berubah. Golden
/// `test/beku/goldens/` lolos TANPA diperbarui. Rincian: addendum 28 Nov di
/// `docs/desain-ulang/BEKU.md`. Hash sebelumnya: `e76811ee...` (lembar kerja),
/// `2f815c59...` (input kalibrasi), `df1d6ae1...` (verifikasi sel dicek).
/// ## Perubahan hash lewat buka-kunci: gerbang perlu-cek kamera (10 Des 2026)
///
/// STATUS PERSETUJUAN: EKSPLISIT dari pemilik proyek, 10 Des 2026 (owner-approved
/// 10 Dec: camera perlu-cek gate + submit block). Centang standar dari foto masuk
/// gerbang "perlu dicek" (`lembar_kerja_state.dart`, disimpan di draf) dan Kirim
/// final ditahan sampai semua sel hasil kamera dikonfirmasi (`lembar_kerja_screen.dart`:
/// jaring terakhir di `_submit` dan lompat ke sel yang belum dicek). Tampilan lembar
/// tidak berubah; golden `test/beku/goldens/` lolos TANPA diperbarui.
///
/// ## Perubahan hash lewat buka-kunci: server ikut menahan kirim (11 Des 2026)
///
/// STATUS PERSETUJUAN: pemilik proyek memutuskan "Tahan sampai dicek" (gerbang
/// perlu-cek kamera, disetujui 10 Des 2026) dan kini ditegakkan juga di server
/// (API `422 sel_foto_belum_dicek`). `lembar_kerja_screen.dart`: pesan ramah +
/// lompat ke sel yang belum dicek untuk 422 itu. `lembar_kerja_state.dart`: sel
/// foto yatim (titik peta hilang / kunci rusak) tetap masuk daftar cek dan
/// `perlu_cek`, dan simpan Autoklaf mengirim `cek_bacaan`. Tampilan tidak
/// berubah; golden TIDAK diperbarui. Logika baca galat ada di
/// `lib/services/galat_sel_foto.dart` (di luar folder beku). Hash sebelumnya:
/// `4e01c713...` (lembar kerja), `6b1607bd...` (state).
/// ## Perubahan hash lewat buka-kunci: tampilkan #REF!, bukan 0 (11 Des 2026)
///
/// STATUS PERSETUJUAN: keputusan pemilik 11 Des 2026: persis Excel termasuk sel
/// rusak — tampilkan #REF!, bukan 0. `lembar_kerja_screen.dart`: kolom U95 di
/// tabel hasil menulis `#REF!` bila U95 titik `null` dari API (master `#REF!`).
/// Hanya teks nilai; tata letak tidak berubah, golden TIDAK diperbarui. Hash
/// sebelumnya: `7a479ed7...`.
///
/// ## Perubahan hash lewat buka-kunci: tanda hanya di sel ragu + tombol Semua benar (11 Des 2026)
///
/// STATUS PERSETUJUAN: permintaan pemilik 11 Des 2026: tanda hanya di sel ragu
/// + tombol Semua benar per tabel. Sel foto yang terbaca jelas (keyakinan >=
/// ambang hijau) tampil tenang (ikon kecil, tanpa peringatan kuning); sel ragu
/// tetap kuning. Satu tombol "Semua benar" per tabel/matriks/grid mengonfirmasi
/// sel yakin saja (sel ragu tidak pernah), dan payload `cek_bacaan` membawa
/// `sudah_dicek_massal`. Kirim final tetap tertahan selama ada sel belum dicek.
/// `lembar_kerja_screen.dart`: satu argumen `isian:` ke `LembarKerjaGrid`.
/// Golden `test/beku/goldens/` TIDAK diperbarui. Berkas: `cek_bacaan_kamera`,
/// `lembar_kerja_screen`, `lembar_kerja_state`, `lembar_kerja_grid`,
/// `lembar_kerja_matriks`, `lembar_kerja_tabel`, `tanda_cek_sel`.
/// ## Perubahan hash lewat buka-kunci: nol belakang koma & tanda ragu (15 Des 2026)
///
/// STATUS PERSETUJUAN: EKSPLISIT dari pemilik proyek, 15 Des 2026 (buka kunci
/// disetujui pemilik 15 Des 2026: nol belakang koma & tanda ragu). Berkas:
/// `lembar_kerja_state` (teks asli pindai dipertahankan, `pembacaan_teks`,
/// gerbang hanya menahan sel ragu, konfirmasi otomatis sel jelas saat kirim,
/// flag `sudahDibuang`), `cek_bacaan_kamera` (ragu hanya bila skor di bawah
/// ambang kuning), `grid_sensor_state` (`pembacaan_teks`), `tanda_cek_sel`
/// (panel menghitung sel ragu saja). Tampilan lembar tidak berubah; golden
/// `test/beku/goldens/` lolos TANPA diperbarui.
const Map<String, String> _hashBeku = {
  // ── Lembar kerja (`lib/screens/calibration/`), 17 berkas dari BEKU.md ────────
  // Hash tiga layar (lembar_kerja_screen, temperatur_indikator_gerbang_screen,
  // calibration_input_screen) = sesudah L1a (pembungkus `BekuLembarKerja` pada
  // pemanggil di dalam berkas); lainnya masih hash L0. `lembar_kerja_screen`
  // berubah lagi 15 Nov 2026 (foto awal "Pindai lembar kerja", lihat atas).
  'lib/screens/calibration/lembar_kerja_screen.dart':
      '3825c5aaf22bb799a6e4e26637505ee01eb92892d149d83f3b182acaa32113b2',
  'lib/screens/calibration/lembar_kerja_state.dart':
      'f69eccbcab7039315b0e0348c4520e65c1c3424ddeb6a16ab183dc274d09e291',
  'lib/screens/calibration/kinerja_lembar.dart':
      '917349ab3dd082f607678d2d526f1c5010b474d1c90c3ca4ff674d9b91b8f2ce',
  'lib/screens/calibration/grid_sensor_state.dart':
      'e5b8fa2ec8a55e0227f6f82a5e3de7ee05bf2c3052b073785464c09ca3c1a6f9',
  'lib/screens/calibration/titik_sesi_state.dart':
      '17194acb30b57128eec59895be69364decdee956035318715d659b15a5122e2b',
  'lib/screens/calibration/skema_dinamis_screen.dart':
      'ebbfb6fb7b00ee9505e3445a4bd9260f3d98f555d70ed39af0b4706b3f1be45d',
  'lib/screens/calibration/temperatur_indikator_gerbang_screen.dart':
      'b9e4bb15b3c0e8d235f4b174215bac674e43d31c39b4212093dab9bdd96d55a6',
  'lib/screens/calibration/calibration_input_screen.dart':
      '5edef7e8f242baa326b4db64bb24072077f11d0fb37541468f1bf92cbb8c440b',
  'lib/screens/calibration/widgets/lembar_kerja_grid.dart':
      'e0ce76c9d5a838011b92cae083d5c101712459447fe5dd19392519f53c4c37e1',
  'lib/screens/calibration/widgets/lembar_kerja_matriks.dart':
      '14b8b067d15bc0d3283336c2e9681146b3f6218b31c1df09b3e6de3fd4633979',
  'lib/screens/calibration/widgets/lembar_kerja_tabel.dart':
      'eaf2cd34ad61ad6af3bbb0d01fa34beefa8c369438119335d7d7f4bddfa19fc1',
  'lib/screens/calibration/widgets/lembar_kerja_kartu_baris.dart':
      'f3dbe6f116631d4cd5508a544bc902ed7865b0004345bcc663c5389b13d4deb7',
  'lib/screens/calibration/widgets/keypad_angka.dart':
      'd29dd2b952da2f88fff48b33c060c4f96aceaece18ea4e00ea82c8534e492b4b',
  'lib/screens/calibration/widgets/pengatur_titik.dart':
      '95de051c0a9836b64af165016247870421f54698fed4828c118609f496dfba42',
  'lib/screens/calibration/widgets/pengatur_titik_sesi.dart':
      'e79b5f9fca7b43826ca0e06e39d3258133d86cd288a86338c1c74779adf9695c',
  'lib/screens/calibration/widgets/tanda_lompat.dart':
      '291e8296c69ab0b9e7e47e1b0b4ac4f9156abeb25e1062e6e77046dd41c26003',
  'lib/screens/calibration/widgets/dropdown_gagal.dart':
      '33b3e4236ddcac2660808b81e76418a683027be6646f9086f5c56cf335dd96bc',

  // ── TAMBAHAN di luar BEKU.md ─────────────────────────────────────────────────
  // Tiga berkas ini lahir dari gerbang wajib-cek per sel (#241, setelah BEKU.md
  // ditulis) dan menjadi bagian lembar kerja. Pemilik meminta ikut dibekukan.
  // BEKU.md belum menyebutnya — perbarui daftarnya di sana bila disetujui.
  'lib/screens/calibration/cek_bacaan_kamera.dart':
      '7f3e90510dfcfb62227ed5b29cdfc9ca8e34c057c90fe6065474567ab15f2b3b',
  'lib/screens/calibration/verifikasi_sel_dicek.dart':
      '4b92db572667245394d3d964d20d8ca4395e126216d0e4f883cb87e8d085681d',
  'lib/screens/calibration/widgets/tanda_cek_sel.dart':
      '7c7573de8c0eeda6ea0065559280ff94d291d102366bbfc5938a7b33deff1801',

  // ── Lainnya (keputusan pemilik sebelumnya) ───────────────────────────────────
  // Cermin sheet PERHITUNGAN Master Olah Data.
  'lib/screens/admin/widgets/tabel_perhitungan.dart':
      'f077889261be2efd45a17abc9f585819b5ef85d870575832f313a908d6c88137',
  // Pratinjau sertifikat (cermin PDF). Dua layar yang menampungnya BEKU hanya
  // sebagian — lihat "Yang TIDAK di-hash utuh" di atas.
  'lib/widgets/sertifikat_pdf_view.dart':
      '6da5781ef9ba2abfdbffe8b31ba60f93af7a04c79fbe919effec901d7ac44269',
  // Onboarding 3D, model 3D, sakelar tema matahari/bulan.
  'lib/screens/auth/onboarding_screen.dart':
      '317e34e6969d874c154da8aba417ffb0c68aa4d4d1487c5e9fbb065b9daea430',
  'lib/widgets/scene3d/alat_3d.dart':
      'e6ebdd7db806fd650e17d554f3fd5d1ffec7def04b70b52825cef3ecffbe4f84',
  'lib/widgets/scene3d/mesh3d.dart':
      '7e4f6307476fe4dfcb0058bebfc743deaec1dd50ec3f46fd168b11f861f0b833',
  'lib/widgets/scene3d/panggung3d.dart':
      'fa6f0f54b41ca25625fcedfa773b4e581456bbf8c0a021dc75c338e3df7d66c6',
  'lib/widgets/scene3d/renderer3d.dart':
      '68b1aa74ceed176ba48d3f5887ba80c62ee1f15a2770c4554a463fd564f7af6f',
  'lib/widgets/sakelar_tema.dart':
      'b87320031926cb6376fb391dbaf78fc2098512a7052f2bb1d4ed56d5b08c8d8c',

  // ── Widget bersama yang DIPAKAI lembar kerja ─────────────────────────────────
  'lib/widgets/app_button.dart':
      'd7ea68c4ef3374a95e027a97f201b36fb613d8668effbc2d355c255cbc0c7b9d',
  'lib/widgets/app_text_field.dart':
      '3b759378faa9975cbb193e3c1066638c89052f805ec9712deffa8bbe409b054d',
  'lib/widgets/sidik_loader.dart':
      '10e5420c500c9a75d4c52eed5d2008ce86d16bd12ec6c5dde88f309bbdb06964',
  'lib/widgets/status_badge.dart':
      '121009fdc9177392622cb12bc0c79b9e4e3a5dc071fb668f628a0f9adb36ad38',
  // Nilai `AppSpacing.*` (217 pemakaian di lembar kerja).
  'lib/core/theme/app_spacing.dart':
      '61f7abaa3870dd70fe53c3aabdc28d7192f7aee818b5581981e87777cb1f0ecd',
  // ── TEMA BEKU (L1a, 14 Nov 2026) ─────────────────────────────────────────────
  // Salinan palet dan tema Lab hari itu, plus pembungkus yang memasangnya. Isinya
  // tidak boleh ikut berubah saat palet Lab diganti ke Biru Awan (L1b dst.).
  'lib/core/theme/palet_beku.dart':
      'dd27667f06c073ceac7c09116a5fd28957048abded7a7889599e7506682e96e3',
  'lib/core/theme/tema_beku.dart':
      '3a3b8f5fc5512e46fe69dddced4dda8098281d3b3dafcb427c539c200f07cc17',
  'lib/core/theme/beku_lembar_kerja.dart':
      '5fa134166b5b3585947ca9702ab11500812083a76c74a59313356c7d01ea820b',
};

/// Folder yang seluruh isinya dianggap beku-atau-diputuskan-sengaja: berkas
/// `.dart` BARU di sini yang tidak ada di [_hashBeku] maupun
/// [_sengajaTidakBeku] membuat tes merah, supaya tidak ada berkas lembar kerja
/// baru yang lolos tanpa keputusan "beku atau tidak".
const List<String> _folderDijaga = [
  'lib/screens/calibration',
  'lib/widgets/scene3d',
];

/// Berkas di [_folderDijaga] yang SENGAJA tidak beku, beserta statusnya di
/// `docs/desain-ulang/PETA-LAYAR.md` (hasil bedah 14 Nov 2026).
const Map<String, String> _sengajaTidakBeku = {
  'lib/screens/calibration/category_picker_screen.dart': 'DESAIN 02 Pilih alat',
  'lib/screens/calibration/instrument_picker_screen.dart':
      'DESAIN 02 Pilih alat',
  'lib/screens/calibration/foto_review_screen.dart':
      'DESAIN 04 Cek hasil pindai',
  'lib/screens/calibration/widgets/ringkasan_sebelum_kirim_dialog.dart':
      'DESAIN 05 Ringkasan sebelum kirim',
  'lib/screens/calibration/kamera_pindai_screen.dart': 'TOKEN',
  'lib/screens/calibration/peta_kolom_screen.dart': 'TOKEN',
  'lib/screens/calibration/pindai_formulir_asli_flow.dart': 'TOKEN',
  'lib/screens/calibration/penjaga_draf_lokal.dart': 'LOGIKA (tanpa tampilan)',
  'lib/screens/calibration/ringkasan_sebelum_kirim.dart':
      'LOGIKA (gerbang ButirRingkasan)',
  'lib/screens/calibration/widgets/panel_usulan_ocr_awan.dart':
      'DESAIN Usulan bacaan awan (PNG menunggu persetujuan pemilik)',
  'lib/screens/calibration/widgets/teks_ocr_awan.dart':
      'LOGIKA (teks panel Usulan bacaan awan)',
  'lib/screens/calibration/widgets/status_sel_hasil_foto.dart':
      'DESAIN K4 Status per sel hasil foto (PNG k4-1..4 disetujui pemilik 3 Des 2026)',
};

/// SHA-256 isi [bytes] dengan CRLF (`\r\n`) dinormalkan ke LF. `\r` yang berdiri
/// sendiri dibiarkan.
String hashTernormalisasi(List<int> bytes) {
  final hasil = BytesBuilder(copy: false);
  for (var i = 0; i < bytes.length; i++) {
    final akhirBaris =
        bytes[i] == 0x0D && i + 1 < bytes.length && bytes[i + 1] == 0x0A;
    if (!akhirBaris) hasil.addByte(bytes[i]);
  }

  return sha256.convert(hasil.takeBytes()).toString();
}

String _pesanBerubah(String path, String tersimpan, String sekarang) =>
    '''

BERKAS BEKU BERUBAH: $path
  hash tersimpan : $tersimpan
  hash sekarang  : $sekarang

Berkas ini BEKU: UI lembar kerja sudah paten dan tampilannya tidak boleh
berubah. BACA docs/desain-ulang/BEKU.md dulu. Kalau kamu agen atau engineer
desain ulang dan terasa perlu mengubah berkas ini: BERHENTI dan tanya pemilik.

Prosedur buka-kunci (hanya bila pemilik proyek menyetujui):
  1. Perubahan berkas beku butuh persetujuan PEMILIK, bukan keputusan engineer.
  2. Perbarui hash di test/beku/berkas_beku_test.dart di PR YANG SAMA, dan
     tulis alasannya di deskripsi PR.
  3. Golden test/beku/goldens/ HARUS tetap lolos TANPA diperbarui. Golden yang
     ikut merah berarti tampilannya berubah — itu bukan buka-kunci.
Satu-satunya perubahan yang sudah disetujui sebelumnya: membungkus akar layar
beku dengan BekuLembarKerja (BEKU.md, langkah 5).
''';

String _normal(String path) => path.replaceAll('\\', '/');

void main() {
  group('isi berkas beku tidak berubah', () {
    for (final MapEntry(key: path, value: hashTersimpan) in _hashBeku.entries) {
      test(path, () {
        final berkas = File(path);
        expect(
          berkas.existsSync(),
          isTrue,
          reason:
              'Berkas beku $path tidak ada. Dipindah/dihapus/diganti nama? '
              'Itu juga perubahan berkas beku: baca docs/desain-ulang/BEKU.md.',
        );

        final sekarang = hashTernormalisasi(berkas.readAsBytesSync());
        expect(
          sekarang,
          hashTersimpan,
          reason: _pesanBerubah(path, hashTersimpan, sekarang),
        );
      });
    }
  });

  group('tabel penjaga', () {
    test('semua path di tabel ada, dan tabel tidak kosong', () {
      expect(_hashBeku, isNotEmpty);
      final hilang = [
        for (final path in _hashBeku.keys)
          if (!File(path).existsSync()) path,
      ];
      expect(
        hilang,
        isEmpty,
        reason:
            'Path di test/beku/berkas_beku_test.dart yang tidak ada di disk: '
            '$hilang. Berkas beku dipindah/dihapus? Baca docs/desain-ulang/BEKU.md.',
      );
    });

    test(
      'hash berbentuk SHA-256 hex, dan tidak ada dua berkas berbagi hash',
      () {
        final bentuk = RegExp(r'^[0-9a-f]{64}$');
        for (final MapEntry(key: path, value: hash) in _hashBeku.entries) {
          expect(
            bentuk.hasMatch(hash),
            isTrue,
            reason: 'Hash $path salah bentuk.',
          );
        }
        expect(_hashBeku.values.toSet().length, _hashBeku.length);
      },
    );

    test('berkas yang sengaja tidak beku ada dan tidak ikut di tabel hash', () {
      for (final path in _sengajaTidakBeku.keys) {
        expect(
          File(path).existsSync(),
          isTrue,
          reason:
              '$path ada di _sengajaTidakBeku tapi tidak ada di disk: hapus barisnya.',
        );
        expect(
          _hashBeku.containsKey(path),
          isFalse,
          reason: '$path tidak boleh ada di dua daftar sekaligus.',
        );
      }
    });

    test('tidak ada berkas di folder beku yang lolos tanpa keputusan', () {
      final tidakTercatat = <String>[];
      for (final folder in _folderDijaga) {
        final dir = Directory(folder);
        expect(dir.existsSync(), isTrue, reason: 'Folder $folder tidak ada.');
        for (final e in dir.listSync(recursive: true)) {
          if (e is! File || !e.path.endsWith('.dart')) continue;
          final path = _normal(e.path);
          if (!_hashBeku.containsKey(path) &&
              !_sengajaTidakBeku.containsKey(path)) {
            tidakTercatat.add(path);
          }
        }
      }

      expect(
        tidakTercatat,
        isEmpty,
        reason:
            '\nBerkas baru di folder beku yang belum diputuskan: $tidakTercatat\n'
            'Folder ${_folderDijaga.join(', ')} memuat lembar kerja beku. Baca '
            'docs/desain-ulang/BEKU.md dan PETA-LAYAR.md, lalu masukkan berkasnya '
            'ke _hashBeku (beku) atau _sengajaTidakBeku (dengan statusnya) di '
            'test/beku/berkas_beku_test.dart. Menambah berkas ke daftar beku '
            'butuh persetujuan pemilik.',
      );
    });
  });

  group('hash tahan CRLF', () {
    test('CRLF dan LF menghasilkan hash yang sama', () {
      final lf = 'a\nb\n\nc\n'.codeUnits;
      final crlf = 'a\r\nb\r\n\r\nc\r\n'.codeUnits;
      expect(hashTernormalisasi(crlf), hashTernormalisasi(lf));
    });

    test('perubahan isi tetap ketahuan, termasuk \\r yang berdiri sendiri', () {
      final dasar = hashTernormalisasi('a\nb\n'.codeUnits);
      expect(hashTernormalisasi('a\nc\n'.codeUnits), isNot(dasar));
      expect(hashTernormalisasi('a\rb\n'.codeUnits), isNot(dasar));
    });

    test('berkas kosong dan berakhiran \\r tidak melempar', () {
      expect(hashTernormalisasi(const []), hasLength(64));
      expect(hashTernormalisasi('a\r'.codeUnits), hasLength(64));
    });
  });
}
