import 'user.dart';

/// Matriks peran dari backend (`GET /api/me/permissions`).
///
/// Gunanya: **nyembunyiin tombol yang bakal ditolak**, bukan nampilin tombol
/// lalu user kena `403`. Sebelum ini aturannya di-hardcode di mobile
/// (`role.isAdmin`, `role.bisaInput`), dan tiap backend ganti aturan, mobile
/// ikut basi diam-diam tanpa ada yang sadar.
///
/// Daftarnya dihitung backend dari middleware rute yang beneran terdaftar,
/// jadi kalau aturannya berubah, jawabannya ikut berubah di request
/// berikutnya.
///
/// ## Kenapa ada [bolehkah] dengan `cadangan`, bukan langsung baca `boleh`
///
/// Bentuk respons endpoint ini **belum ditulis pasti** di `kontrak-api.md`.
/// Dokumen permintaan (fase 2) nyontohin `boleh` sebagai daftar nama izin
/// bertitik (`"alat.tambah"`), sementara handoff 28 Juli bilang daftarnya
/// dihitung dari **rute**, plus ada field `batasan` yang nggak ada di contoh
/// awal. Dua-duanya mungkin.
///
/// Jadi kalau sebuah izin **nggak dikenali** — entah karena namanya beda,
/// endpoint-nya belum nyala, atau requestnya gagal — [bolehkah] jatuh balik ke
/// aturan peran yang lama. Efeknya: paling buruk perilakunya sama kayak
/// sebelum PR ini, bukan tombol yang ilang semua atau muncul semua.
class Izin {
  const Izin({
    required this.role,
    required this.boleh,
    this.batasan = const {},
    this.fiturNonaktif = const {},
    this.konfigurasiVersi,
  });

  /// Belum tau apa-apa — semua pertanyaan dijawab pakai cadangan.
  static const kosong = Izin(role: null, boleh: {});

  /// Role menurut backend. Bisa beda dari yang disimpen mobile kalau admin
  /// baru saja mengubahnya.
  final UserRole? role;

  /// Izin yang dinyatakan backend. Kosong = backend belum ngasih tau apa-apa.
  final Set<String> boleh;

  /// "Isinya sebanyak apa" — beda dari [boleh] yang cuma jawab "kebuka apa
  /// nggak". Contoh: teknisi boleh buka Riwayat, tapi `batasan` bilang dia
  /// cuma lihat sesi miliknya sendiri.
  ///
  /// Tanpa ini, mobile nggak bisa bedain tombol yang disembunyiin dari layar
  /// yang kebuka tapi datanya lebih sedikit — dan itu dua hal beda.
  final Map<String, dynamic> batasan;

  /// Kode fitur yang sedang DIMATIKAN Super Admin (`fitur_nonaktif`). Kosong =
  /// semua fitur nyala; field yang tidak dikirim backend dibaca kosong, dan kode
  /// yang tidak dikenal klien diabaikan.
  ///
  /// Saklar ini hanya bisa mematikan. Menyembunyikan tombol bukan kontrol
  /// akses: server tetap menjawab `503 fitur_dimatikan` bila tombol sampai
  /// tertekan (lihat [KodeFitur]).
  final Set<String> fiturNonaktif;

  /// Stempel versi konfigurasi lab dari server (`konfigurasi_versi`): string
  /// BURAM, hanya dibandingkan sama/beda, tidak pernah ditafsirkan. `null` =
  /// server lama / tidak dikirim = tidak tahu (bukan "tidak berubah").
  final String? konfigurasiVersi;

  /// `true` bila Super Admin mematikan fitur [kode].
  bool fiturMati(String kode) => fiturNonaktif.contains(kode);

  bool get adaJawaban => boleh.isNotEmpty;

  /// [cadangan] = aturan peran lama yang dipakai kalau backend belum
  /// ngejawab soal izin ini. **Wajib diisi**, biar nggak ada pemanggil yang
  /// diam-diam nganggep "nggak dikenal" = "nggak boleh".
  bool bolehkah(String izin, {required bool cadangan}) {
    if (!adaJawaban) return cadangan;
    if (boleh.contains(izin)) return true;

    // Backend udah jawab, tapi nggak nyebut izin ini. Bisa berarti "nggak
    // boleh", bisa juga berarti nama izinnya beda dari tebakan mobile —
    // dan kita belum bisa bedain. Cadangannya dipakai, dan itu disengaja:
    // nyembunyiin tombol yang sebenarnya boleh lebih ngerepotin daripada
    // nampilin tombol yang nanti ditolak 403 dengan pesan jelas.
    return cadangan;
  }

  /// Batasan bernama, mis. `batasan['kalibrasi'] == 'sendiri'`.
  String? batasanUntuk(String kunci) {
    final nilai = batasan[kunci];
    return nilai == null ? null : '$nilai';
  }

  factory Izin.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] ?? json) as Map<String, dynamic>;

    return Izin(
      role: switch (data['role']) {
        // Token Studio: server menjawab role 'studio' (satu pemilik, K-50-12). Dulu
        // jatuh ke viewer sehingga Studio berlabel "Viewer" dan simulasi/alur
        // data acuan tertutup. Pemilik Studio berhak penuh; yang menegakkan
        // batas tetap SERVER (token studio hanya diterima rute studio).
        final String s => s == 'studio' ? UserRole.superAdmin : UserRole.fromApi(s),
        _ => null,
      },
      boleh: _bacaBoleh(data['boleh']),
      batasan: switch (data['batasan']) {
        final Map<String, dynamic> m => m,
        final Map m => Map<String, dynamic>.from(m),
        _ => const {},
      },
      konfigurasiVersi: switch (data['konfigurasi_versi'] ??
          json['konfigurasi_versi']) {
        final String v when v.isNotEmpty => v,
        final num v => '$v',
        _ => null,
      },
      fiturNonaktif: switch (data['fitur_nonaktif']) {
        final List l => {
          for (final e in l)
            if (e is String && e.isNotEmpty) e,
        },
        _ => const {},
      },
    );
  }

  /// Dua bentuk diterima, karena belum pasti backend ngirim yang mana:
  ///
  /// - daftar: `["alat.lihat", "alat.tambah"]`
  /// - peta  : `{"alat.lihat": true, "alat.hapus": false}`
  static Set<String> _bacaBoleh(dynamic nilai) {
    if (nilai is List) {
      return nilai.map((e) => '$e').where((e) => e.isNotEmpty).toSet();
    }
    if (nilai is Map) {
      return nilai.entries
          .where((e) => e.value == true)
          .map((e) => '${e.key}')
          .toSet();
    }
    return const {};
  }
}

/// Kode saklar fitur (`fitur_nonaktif` di `GET /me/permissions`). Hanya yang
/// dibaca kode OCR awan; daftar lengkapnya ada di `GET /admin/fitur`.
abstract final class KodeFitur {
  /// Pindai lembar kerja secara umum.
  static const pindaiLembar = 'pindai_lembar';

  /// OCR awan atas potongan sel (`POST /worksheet-scans/{id}/ocr-awan`).
  static const ocrCloudSel = 'ocr_cloud_sel';
}

/// Nama izin yang dipakai mobile.
///
/// **Ini tebakan sampai bentuk pastinya dikonfirmasi** — diambil dari contoh
/// di `docs/permintaan-endpoint-fase-2.md`. Kalau backend pakai nama lain,
/// [Izin.bolehkah] jatuh ke cadangan dan perilakunya sama kayak sebelum
/// matriks peran dipasang, bukan rusak.
abstract final class NamaIzin {
  static const alatTambah = 'alat.tambah';
  static const alatUbah = 'alat.ubah';
  static const alatHapus = 'alat.hapus';
  static const alatUbahJatuhTempo = 'alat.ubah-jatuh-tempo';

  static const kalibrasiBuat = 'kalibrasi.buat';
  static const kalibrasiSetujui = 'kalibrasi.setujui';

  // Keempat nama di bawah SEBELUMNYA ditebak (`master-data.ubah`,
  // `akun.kelola`, `folder.tulis`) dan nggak pernah ada di `MatriksIzin::PETA`
  // punya server. Akibatnya nggak keliatan di mana-mana: `bolehkah` jatuh ke
  // cadangan aturan peran hardcode buat nama yang nggak dikenal, jadi
  // tombolnya tetap jalan — cuma pakai aturan yang matriks peran ini ada buat
  // menggantikannya. Lima dari sebelas nama mati begitu.
  //
  // Sekarang disamain sama nama di server, dan dijaga dua arah:
  // `MeIzinTest::test_nama_izin_yang_ditanya_mobile_ada_semua` di repo API, dan
  // `test/nama_izin_test.dart` di sini.
  static const standarKelola = 'standar.kelola';
  static const penggunaKelola = 'pengguna.kelola';
  static const sertifikatKirim = 'sertifikat.kirim';
  static const tandaTanganKelola = 'tanda-tangan.kelola';
  static const arsipFolderKelola = 'arsip.folder.kelola';

  // Satu izin per MENU, bukan satu payung buat empat menu.
  //
  // Nama lama `master-data.ubah` itu payung yang nggak pernah ada di server,
  // jadi dia SELALU jatuh ke cadangan `role.isAdmin` — dan selama jawabannya
  // selalu "admin doang", payung sama izin-per-menu kelihatan sama saja.
  //
  // Begitu namanya disamain jadi `standar.kelola`, payungnya berubah jadi
  // JAWABAN NYATA dari server, dan artinya nggak lagi sama: satu rute pindah
  // blok — `POST /standards` keluar dari `role:admin`, persis jenis perubahan
  // yang MatriksIzin ada buat nyebarinnya otomatis — bikin teknisi kebagian
  // `standar.kelola`, lalu menu Pelanggan, Impor Excel, dan Organisasi ikut
  // nyala di sidebar-nya. Ketiganya tetap admin-only di server, jadi yang dia
  // dapat 403 begitu diketuk. Itu persis kegagalan yang matriks peran ini ada
  // buat mencegahnya, cuma sekarang sumbernya nama yang salah pasang.
  static const pelangganKelola = 'pelanggan.kelola';

  // Ruangan & Metode pakai izin KELOLA, bukan `*.lihat` — walau endpoint
  // bacanya (`GET api/rooms`, `GET api/calibration-methods`) memang terbuka
  // buat ketiga role.
  //
  // Itu keputusan produk yang sudah dikunci test: `desktop_shell_test.dart`
  // menuntut teknisi TIDAK dapat seksi "Master Data" di panel desktop sama
  // sekali. Sempat gw longgarkan ke `*.lihat` karena review menyebut teknisi
  // "kehilangan layar baca yang sah" — dan test itu langsung merah, karena
  // membuka satu menu saja sudah memunculkan judul seksinya.
  //
  // Yang dilanggar bukan izin server, tapi bentuk panelnya: seksi Master Data
  // itu ruang kerja admin. Teknisi tetap bisa membaca ruangan & metode dari
  // tempat yang memang menyediakannya (lembar kerja, layar pilih alat).
  static const ruanganKelola = 'ruangan.kelola';
  static const metodeKelola = 'metode.kelola';
  static const teknisiKelola = 'teknisi.kelola';
  static const imporExcel = 'impor.excel';
  static const organisasiUbah = 'organisasi.ubah';

  // Logo kop sertifikat (`POST /organization/logo`, role:admin). Ada di
  // `MatriksIzin::PETA` server dan di `test/fixtures/nama_izin.json`.
  static const organisasiLogo = 'organisasi.logo';

  // Pelacakan & penugasan (keputusan 26 Sep). Izin tolak/sahkan/kembalikan/
  // tarik-pengajuan/pengesahan.antrean DICABUT 15 Okt 2026 (K-50-01/07);
  // gantinya `bandingkan` (layar Bandingkan) dan `sertifikat.tarik`.
  static const kalibrasiBandingkan = 'kalibrasi.bandingkan';
  static const sertifikatTarik = 'sertifikat.tarik';
  static const pelacakanLihat = 'pelacakan.lihat';
  static const pelacakanSerahTerima = 'pelacakan.serah-terima';
  static const penugasanLihat = 'penugasan.lihat';
  static const penugasanBuat = 'penugasan.buat';
  static const penugasanLaporProgres = 'penugasan.lapor-progres';

  // Studio Data Acuan (CR-48) — BACA saja di P1; izin tulis belum lahir di
  // server. Semua role lab memilikinya, tapi isi yang dilihat teknisi lebih
  // sempit (versi `aktif` saja) dan itu ditegakkan server, bukan layar.
  static const dataAcuanLihat = 'data-acuan.lihat';

  // Alur versi data acuan lapis 1 (T2.3, §54 repo API): ajukan & simulasi =
  // Master Data (admin) + super admin; aktifkan = super admin saja. Tolak
  // tidak punya nama izin sendiri — rutenya satu grup dengan ajukan. Token
  // Sidik Studio TIDAK pernah membawanya (`MatriksIzin::PETA_STUDIO`).
  static const dataAcuanAjukan = 'data-acuan.ajukan';
  static const dataAcuanSimulasi = 'data-acuan.simulasi';
  static const dataAcuanAktifkan = 'data-acuan.aktifkan';

  // Sidik Studio, Workbook Alat (S1b baca; Tahap C simulasi hitung ulang
  // yang TIDAK menulis data lab). Server: admin, teknisi, super admin untuk
  // `hitung`; viewer cuma `lihat`.
  static const workbookLihat = 'workbook.lihat';
  static const workbookHitung = 'workbook.hitung';

  // Pengelolaan pengguna & pelanggan di aplikasi lab (kontrak
  // `docs/perintah-frontend-super-admin.md` §6, API 18 Nov 2026).
  //
  // `pengguna.setujui`, `anggota-pelanggan.undang`, dan `.pic-admin` sudah
  // lama ada di server; tiga kunci lain BARU:
  // - `pengguna.buat-admin` / `pengguna.ubah-status`: hanya super admin.
  // - `anggota-pelanggan.lihat` / `.cabut`: admin dan super admin.
  //
  // Kunci BARU dipertanyakan dengan `cadangan: false` — izinnya hanya hidup
  // bila server menyebutnya; aturan peran lama tidak boleh menyalakannya.
  static const penggunaSetujui = 'pengguna.setujui';
  static const penggunaBuatAdmin = 'pengguna.buat-admin';
  static const penggunaUbahStatus = 'pengguna.ubah-status';
  static const anggotaPelangganLihat = 'anggota-pelanggan.lihat';
  static const anggotaPelangganCabut = 'anggota-pelanggan.cabut';
  static const anggotaPelangganUndang = 'anggota-pelanggan.undang';
  static const anggotaPelangganPicAdmin = 'anggota-pelanggan.pic-admin';

  // Pelacakan pelanggan → alat → sertifikat (kontrak §3.4, §3.5). BARU:
  // `pelanggan.alat-lihat` untuk admin & super admin; `alat.riwayat-sertifikat`
  // juga dipegang teknisi & viewer (teknisi: hanya sertifikat sesinya sendiri,
  // ditegakkan server).
  static const pelangganAlatLihat = 'pelanggan.alat-lihat';
  static const alatRiwayatSertifikat = 'alat.riwayat-sertifikat';

  // Pindahkan alat (beserta sertifikatnya) ke PT lain (kontrak §3.7).
  static const pelangganPindahAlat = 'pelanggan.pindah-alat';

  // CRUD lengkap (`docs/perintah-frontend-crud-lengkap.md` §1, API 18 Nov
  // 2026). Kelimanya BARU di server: dipertanyakan dengan `cadangan: false`,
  // jadi aturan peran lama tidak boleh menyalakan tombolnya.
  static const kategoriKelola = 'kategori.kelola';
  static const kalibrasiArsipkan = 'kalibrasi.arsipkan';
  static const kalibrasiPulihkan = 'kalibrasi.pulihkan';
  static const penugasanUbah = 'penugasan.ubah';
  static const penugasanBatalkan = 'penugasan.batalkan';

  /// Selesaikan / buka lagi penugasan (PR #284, 19 Nov 2026): `selesaikan`
  /// admin dan super admin, `buka-lagi` HANYA super admin. Baru di server:
  /// ditanya dengan `cadangan: false`.
  static const penugasanSelesaikan = 'penugasan.selesaikan';
  static const penugasanBukaLagi = 'penugasan.buka-lagi';
}
