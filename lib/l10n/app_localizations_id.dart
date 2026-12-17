// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTagline => 'Manajemen Kalibrasi Presisi';

  @override
  String get loginIdentifierLabel => 'ID Pegawai / Email';

  @override
  String get loginIdentifierHint => 'SDK-0001 atau nama@pt-sidik.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get forgotPasswordLink => 'Lupa Password?';

  @override
  String get loginSubmit => 'Masuk';

  @override
  String get loginNoAccount => 'Belum punya akun?';

  @override
  String get loginRegisterLink => 'Daftar';

  @override
  String get loginIdentifierRequired => 'ID pegawai atau email wajib diisi.';

  @override
  String get passwordRequired => 'Password wajib diisi.';

  @override
  String get errorNoConnection => 'Nggak bisa nyambung ke server. Coba lagi.';

  @override
  String get registerTitle => 'Daftar Akun';

  @override
  String get registerSubtitle => 'Buat profil teknisi kamu';

  @override
  String get nameLabel => 'Nama Lengkap';

  @override
  String get nameHint => 'mis. Andi Pratama';

  @override
  String get employeeIdLabel => 'ID Pegawai';

  @override
  String get departmentLabel => 'Departemen';

  @override
  String get departmentHint => 'Pilih departemen';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'nama@pt-sidik.com';

  @override
  String get passwordHelper => 'Minimal 8 karakter';

  @override
  String get registerSubmit => 'Daftar';

  @override
  String get registerHaveAccount => 'Sudah punya akun?';

  @override
  String get registerLoginLink => 'Masuk';

  @override
  String get nameRequired => 'Nama wajib diisi.';

  @override
  String get employeeIdRequired => 'ID pegawai wajib diisi.';

  @override
  String get departmentRequired => 'Pilih departemen dulu.';

  @override
  String get emailRequired => 'Email wajib diisi.';

  @override
  String get emailInvalid => 'Format email nggak valid.';

  @override
  String get passwordTooShort => 'Password minimal 8 karakter.';

  @override
  String get registerSuccessTitle => 'Pendaftaran terkirim';

  @override
  String get registerSuccessBody =>
      'Akun kamu masih menunggu persetujuan admin. Kamu belum bisa masuk sampai admin nyetujuin dan nentuin role kamu.\n\nHubungi admin kalau kelamaan nggak ada kabar.';

  @override
  String get registerSuccessDismiss => 'Mengerti';

  @override
  String get forgotTitle => 'Lupa Password';

  @override
  String get forgotSubtitle =>
      'Verifikasi email dulu, terus atur password baru';

  @override
  String get forgotBody =>
      'Masukin email yang kamu pakai waktu daftar. Kalau cocok, kamu langsung bisa bikin password baru di sini.';

  @override
  String get forgotSubmit => 'Lanjut';

  @override
  String get backToLogin => 'Balik ke Login';

  @override
  String get resetNewPassTitle => 'Atur Password Baru';

  @override
  String resetNewPassSubtitle(String email) {
    return 'Bikin password baru buat $email';
  }

  @override
  String get newPasswordLabel => 'Password Baru';

  @override
  String get confirmPasswordLabel => 'Ulangi Password Baru';

  @override
  String get passwordMismatch => 'Password nggak sama.';

  @override
  String get resetSubmit => 'Simpan password baru';

  @override
  String get resetDoneTitle => 'Password berhasil diubah';

  @override
  String get resetDoneBody =>
      'Password kamu udah diperbarui. Sekarang masuk pakai password baru ya.';

  @override
  String get backToLoginCaps => 'Balik ke login';

  @override
  String get languageLabel => 'Bahasa';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navEquipment => 'Alat';

  @override
  String get navHistory => 'Riwayat';

  @override
  String get navNotifications => 'Notifikasi';

  @override
  String get navProfile => 'Profil';

  @override
  String get dashGreeting => 'Halo,';

  @override
  String get dashTotalDevices => 'Total alat';

  @override
  String get dashOverdue => 'Jatuh tempo';

  @override
  String get dashPendingApproval => 'Menunggu approval';

  @override
  String get dashCalibrationDraft => 'Draft kalibrasi';

  @override
  String get dashCertsThisMonth => 'Sertifikat bulan ini';

  @override
  String get dashLabScope => 'Se-lab';

  @override
  String get dashTotalCerts => 'Sertifikat';

  @override
  String dashCertsThisMonthSub(int count) {
    return '$count bulan ini';
  }

  @override
  String get dashCalibrationMine => 'Kalibrasi saya';

  @override
  String get dashCalibrationLab => 'Kalibrasi lab';

  @override
  String dashTrendUp(int count) {
    return '$count lebih banyak dari periode lalu';
  }

  @override
  String dashTrendDown(int count) {
    return '$count lebih sedikit dari periode lalu';
  }

  @override
  String get dashTrendFlat => 'Sama kayak periode lalu';

  @override
  String get dashQuickActions => 'Aksi cepat';

  @override
  String get dashStartCalibration => 'Mulai kalibrasi';

  @override
  String get dashAddDevice => 'Tambah alat';

  @override
  String get dashRetry => 'Coba lagi';

  @override
  String get dashSessionExpired => 'Sesi kamu habis. Login ulang ya.';

  @override
  String get dashLoadFailed => 'Gagal memuat dashboard.';

  @override
  String dashOverdueWarning(int count) {
    return '$count alat lewat jatuh tempo kalibrasi. Alat yang telat kalibrasi hasil ukurnya nggak bisa dipertanggungjawabkan.';
  }

  @override
  String get dashEmptyTitle => 'Belum ada data';

  @override
  String get dashEmptyBodyInput =>
      'Belum ada alat yang terdaftar. Mulai dengan nambahin alat ukur pertama.';

  @override
  String get dashEmptyBodyReadonly => 'Belum ada data yang bisa ditampilkan.';

  @override
  String get snackCalibInputSoon => 'Input kalibrasi digarap minggu 4.';

  @override
  String get profAccountInfo => 'Info Akun';

  @override
  String get profRoleLabel => 'Role';

  @override
  String get profChangePhotoSheet => 'Foto Profil';

  @override
  String get profChooseGallery => 'Pilih dari galeri';

  @override
  String get profTakePhoto => 'Ambil dari kamera';

  @override
  String get profRemovePhoto => 'Hapus foto';

  @override
  String get profPhotoUpdated => 'Foto profil diperbarui.';

  @override
  String get profPhotoRemoved => 'Foto profil dihapus.';

  @override
  String get profPhotoFailed => 'Gagal ambil foto. Coba lagi.';

  @override
  String get profAdminMenu => 'Menu Admin';

  @override
  String get profUserManagement => 'Manajemen Pengguna';

  @override
  String get profUserManagementSub => 'Digarap fase 3';

  @override
  String get profOrgData => 'Data Organisasi';

  @override
  String get profOrgDataSub =>
      'Nama, alamat & no. akreditasi buat kop sertifikat';

  @override
  String get profTandaTangan => 'Tanda Tangan Sertifikat';

  @override
  String get profTandaTanganSub =>
      'Tanda tangan yang dicetak di sertifikat terbit';

  @override
  String get profCustomers => 'Pelanggan';

  @override
  String get profCustomersSub => 'Kelola daftar pelanggan lab';

  @override
  String get profStandards => 'Standar Acuan';

  @override
  String get profStandardsSub => 'Kelola alat standar/acuan lab';

  @override
  String get profPreferensi => 'Preferensi';

  @override
  String get profTema => 'Tema';

  @override
  String get profTemaTerang => 'Terang';

  @override
  String get profTemaGelap => 'Gelap';

  @override
  String get profTemaSistem => 'Ikut sistem';

  @override
  String get profBahasa => 'Bahasa';

  @override
  String get rumusTitle => 'Rumus Kalibrasi';

  @override
  String get rumusKetBatasan =>
      'Yang bisa diubah di sini parameter dan versinya — cara menghitungnya sendiri ada di program dan tidak diubah dari aplikasi. Setiap perubahan jadi versi baru supaya hasil hitung lama tetap bisa dijelaskan.';

  @override
  String get rumusKosong => 'Belum ada rumus yang tercatat.';

  @override
  String get rumusCobaLagi => 'Coba lagi';

  @override
  String rumusVersiBerlaku(int nomor) {
    return 'Versi $nomor berlaku';
  }

  @override
  String get rumusTanpaVersiBerlaku => 'Belum ada versi berlaku';

  @override
  String rumusJumlahVersi(int jumlah) {
    return '$jumlah versi';
  }

  @override
  String rumusVersiKe(int nomor) {
    return 'Versi $nomor';
  }

  @override
  String get rumusStatusAktif => 'Aktif';

  @override
  String get rumusStatusDraft => 'Draft';

  @override
  String get rumusStatusArsip => 'Arsip';

  @override
  String rumusBerlakuSejak(String mulai) {
    return 'Berlaku sejak $mulai sampai sekarang';
  }

  @override
  String rumusBerlakuRentang(String mulai, String selesai) {
    return 'Berlaku $mulai – $selesai';
  }

  @override
  String get rumusDibuatSistem => 'Dibuat sistem';

  @override
  String rumusDibuatOleh(String nama) {
    return 'Diterbitkan oleh $nama';
  }

  @override
  String get rumusTerbitkanVersi => 'Terbitkan versi baru';

  @override
  String get rumusTerbitkan => 'Terbitkan';

  @override
  String get rumusBatal => 'Batal';

  @override
  String get rumusAktifkan => 'Aktifkan';

  @override
  String get rumusAktifkanJudul => 'Aktifkan versi ini?';

  @override
  String get rumusAktifkanKet =>
      'Versi ini akan dipakai menghitung mulai tanggal berlakunya, dan versi sebelumnya ditutup rentangnya.';

  @override
  String get rumusFormKet =>
      'Versi baru diterbitkan, bukan menimpa yang lama. Hasil hitung yang sudah terbit tetap menunjuk ke versi yang dipakai waktu itu.';

  @override
  String get rumusBerlakuDari => 'Berlaku dari';

  @override
  String get rumusParameter => 'Parameter';

  @override
  String get rumusCatatan => 'Catatan perubahan';

  @override
  String get rumusCatatanHint =>
      'Kenapa aturannya berubah — ini yang dibaca waktu diaudit.';

  @override
  String get rumusLangsungAktif => 'Langsung aktifkan';

  @override
  String get rumusLangsungAktifKet =>
      'Kalau dimatikan, versinya disimpan sebagai draft dulu — belum dipakai menghitung, jadi aman untuk dicoba.';

  @override
  String rumusVersiTerbit(int nomor) {
    return 'Versi $nomor diterbitkan.';
  }

  @override
  String get profRumus => 'Rumus Kalibrasi';

  @override
  String get profRumusSub => 'Parameter & riwayat versi perhitungan';

  @override
  String get ruanganTitle => 'Ruangan Lab';

  @override
  String get ruanganTambah => 'Tambah ruangan';

  @override
  String get ruanganUbah => 'Ubah ruangan';

  @override
  String get ruanganKosong =>
      'Belum ada ruangan yang tercatat. Selama kosong, sesi lab jalan tanpa ruangan — jadi tidak bisa dijawab dikerjakan di mana dan apakah kondisinya masuk syarat.';

  @override
  String get ruanganKode => 'Kode';

  @override
  String get ruanganNama => 'Nama ruangan';

  @override
  String get ruanganLokasi => 'Lokasi';

  @override
  String get ruanganSyarat => 'Syarat kondisi lingkungan';

  @override
  String get ruanganSuhuMin => 'Suhu min (°C)';

  @override
  String get ruanganSuhuMaks => 'Suhu maks (°C)';

  @override
  String get ruanganRhMin => 'RH min (%)';

  @override
  String get ruanganRhMaks => 'RH maks (%)';

  @override
  String get ruanganAktif => 'Aktif';

  @override
  String get ruanganAktifKet =>
      'Yang nonaktif tetap tersimpan, bukan dihapus — sesi lama menunjuk ke sini.';

  @override
  String get ruanganNonaktif => 'Nonaktif';

  @override
  String get ruanganWajib => 'Kode dan nama wajib diisi.';

  @override
  String get ruanganRentangKebalik =>
      'Nilai minimum tidak boleh lebih besar dari maksimum.';

  @override
  String get ruanganBatal => 'Batal';

  @override
  String get ruanganSimpan => 'Simpan';

  @override
  String get metodeTitle => 'Metode Kalibrasi';

  @override
  String get metodeTambah => 'Tambah metode';

  @override
  String get metodeUbah => 'Ubah metode';

  @override
  String get metodeKosong => 'Belum ada metode kalibrasi (IK) yang tercatat.';

  @override
  String get metodeKode => 'Kode IK';

  @override
  String get metodeRevisi => 'Revisi';

  @override
  String get metodeRevisiKet =>
      'Yang tercetak di sertifikat adalah revisi yang berlaku saat kalibrasi dikerjakan.';

  @override
  String get metodeNama => 'Nama metode';

  @override
  String get metodeBerlaku => 'Berlaku mulai';

  @override
  String get metodeBerlakuKosong => 'Belum diisi';

  @override
  String metodeBerlakuMulai(String tanggal) {
    return 'Berlaku mulai $tanggal';
  }

  @override
  String get metodeAktifKet =>
      'Yang nonaktif tetap tersimpan — sertifikat lama menyebut metode ini.';

  @override
  String get profRuangan => 'Ruangan Lab';

  @override
  String get profRuanganSub => 'Daftar ruangan & syarat kondisi lingkungan';

  @override
  String get profMetode => 'Metode Kalibrasi';

  @override
  String get profMetodeSub => 'Instruksi Kerja (IK) & revisinya';

  @override
  String get profArsip => 'Arsip';

  @override
  String get profArsipSub => 'Folder perusahaan, alat & berkas sertifikat';

  @override
  String get profDesignSystem => 'Design System';

  @override
  String get profDesignSystemSub => 'Katalog warna, tipografi & komponen';

  @override
  String get profAppInfo => 'Info Aplikasi';

  @override
  String get profEnvironment => 'Environment';

  @override
  String get profApiBaseUrl => 'API base URL';

  @override
  String get profSecurity => 'Keamanan';

  @override
  String get profLogoutAll => 'Keluar dari semua perangkat';

  @override
  String get profLogoutAllSub =>
      'Buat kalau HP kamu ilang. Semua sesi dicabut — HP lain, tablet, termasuk yang ini.';

  @override
  String get profLogout => 'Keluar';

  @override
  String get profLogoutAllConfirmTitle => 'Keluar dari semua perangkat?';

  @override
  String get profLogoutAllConfirmBody =>
      'Semua sesi kamu bakal dicabut, termasuk di HP ini — kamu bakal diminta login lagi.\n\nPakai ini kalau HP kamu ilang atau dicuri.';

  @override
  String get profCancel => 'Batal';

  @override
  String get profRevokeAll => 'Cabut semua sesi';

  @override
  String profSessionsRevoked(int count) {
    return '$count sesi dicabut. Login lagi ya.';
  }

  @override
  String get profAllSessionsRevoked => 'Semua sesi dicabut. Login lagi ya.';

  @override
  String profRevokeFailed(String message) {
    return 'Gagal nyabut sesi: $message';
  }

  @override
  String get equipLoadFailed => 'Gagal memuat daftar alat.';

  @override
  String get equipSearchHint => 'Cari nama alat';

  @override
  String get equipFilterKategoriHint => 'Kategori';

  @override
  String get equipFilterStatusHint => 'Status';

  @override
  String get equipFilterSemua => 'Semua';

  @override
  String get equipStatusAktif => 'Aktif';

  @override
  String get equipStatusOverdue => 'Jatuh tempo';

  @override
  String get equipStatusNonaktif => 'Nonaktif';

  @override
  String get equipEmptyTitle => 'Belum ada alat';

  @override
  String get equipEmptyBody => 'Tambah alat pertama lewat tombol di bawah.';

  @override
  String get equipRetry => 'Coba lagi';

  @override
  String get equipAdd => 'Tambah alat';

  @override
  String get equipEdit => 'Edit alat';

  @override
  String get equipMuatLebihBanyak => 'Muat lebih banyak';

  @override
  String get equipDeleteConfirmTitle => 'Hapus alat?';

  @override
  String equipDeleteConfirmBody(String nama) {
    return '\"$nama\" bakal dihapus permanen.';
  }

  @override
  String equipDeleteFailed(String pesan) {
    return 'Gagal menghapus: $pesan';
  }

  @override
  String get equipNamaAlat => 'Nama alat';

  @override
  String get equipSerialNumber => 'Nomor seri';

  @override
  String get equipKategori => 'Kategori';

  @override
  String get equipKategoriHint => 'Pilih kategori alat';

  @override
  String get equipPelanggan => 'Pelanggan';

  @override
  String get equipPelangganHint => 'Pilih pelanggan';

  @override
  String get equipPelangganCariHint => 'Cari nama perusahaan';

  @override
  String get equipPelangganGagal => 'Gagal memuat daftar pelanggan.';

  @override
  String get equipPelangganKosong => 'Pelanggan nggak ketemu.';

  @override
  String get equipNamaAlatKemampuan => 'Jenis Alat (Kemampuan Kalibrasi)';

  @override
  String get equipNamaAlatKemampuanHint =>
      'Pilih jenis alat (opsional, buat CMC akurat)';

  @override
  String get equipNamaAlatKemampuanKosong =>
      'Kategori ini belum ada kemampuan kalibrasinya';

  @override
  String get equipNamaAlatKemampuanGagal =>
      'Gagal memuat daftar kemampuan kalibrasi.';

  @override
  String get equipCatatan => 'Catatan';

  @override
  String get equipMerk => 'Merk';

  @override
  String get equipModel => 'Model/Type';

  @override
  String get equipNoIdentifikasi => 'No. identifikasi';

  @override
  String get equipRangeMin => 'Rentang min.';

  @override
  String get equipRangeMax => 'Rentang maks.';

  @override
  String get equipSatuan => 'Satuan';

  @override
  String get equipRentangOtomatis =>
      'Terisi otomatis dari data PT Sidik. Ganti manual kalau alat pelanggannya beda.';

  @override
  String get equipRentangPilihan =>
      'Rentang dari data PT Sidik — pencet yang sesuai alat pelanggannya:';

  @override
  String equipRentangChip(String min, String maks, String satuan) {
    return '$min–$maks $satuan';
  }

  @override
  String equipRentangChipBerparameter(
    String parameter,
    String min,
    String maks,
    String satuan,
  ) {
    return '$parameter · $min–$maks $satuan';
  }

  @override
  String get equipResolusi => 'Resolusi';

  @override
  String get equipResolusiRentang => 'Resolusi per titik';

  @override
  String get equipResolusiRentangHint =>
      'Isi kalau alat ini TIDAK seragam — resolusi atau satuannya berubah antar titik. Kosongkan kalau resolusi tunggal di atas sudah mewakili. Isian ini yang nentuin satuan tiap baris lembar kerja dan jumlah desimal yang kecetak di sertifikat.';

  @override
  String get equipResolusiBentukTitik => 'Titik standar';

  @override
  String get equipResolusiBentukMaks => 'Batas atas';

  @override
  String get equipResolusiTitik => 'Titik standar';

  @override
  String get equipResolusiMaks => 'Batas atas';

  @override
  String get equipResolusiMaksKosong => 'kosong = golongan terakhir';

  @override
  String get equipResolusiTambahBaris => 'Tambah baris resolusi';

  @override
  String get equipResolusiHapusBaris => 'Hapus baris';

  @override
  String get equipResolusiBarisWajib => 'Wajib diisi, lebih besar dari 0.';

  @override
  String get equipResolusiTitikWajib => 'Wajib diisi.';

  @override
  String get equipResolusiBarisAdaYangSalah =>
      'Ada baris resolusi yang belum bener di bawah.';

  @override
  String get equipToleransi => 'Toleransi';

  @override
  String get equipToleransiWajib => 'Toleransi wajib diisi.';

  @override
  String get equipToleransiWajibHint =>
      'Alat tanpa toleransi nggak bisa dikalibrasi — PASS/FAIL-nya nggak bisa diputusin.';

  @override
  String get equipToleransiTidakDivonisHint =>
      'Jenis alat ini nggak divonis PASS/FAIL — masternya berhenti di U95%. Boleh dikosongin.';

  @override
  String get equipLokasi => 'Lokasi';

  @override
  String get equipStatus => 'Status';

  @override
  String get equipSave => 'Simpan';

  @override
  String equipSaveFailed(String pesan) {
    return 'Gagal menyimpan: $pesan';
  }

  @override
  String get historyEmptyTitle => 'Belum ada riwayat';

  @override
  String get historyEmptyBody =>
      'Sesi kalibrasi yang udah kelar bakal muncul di sini.';

  @override
  String get authServerTakTerjangkau => 'Nggak bisa menghubungi server.';

  @override
  String get authServerTakTerjangkauPesan =>
      'Sesi kamu masih tersimpan — nggak perlu masuk ulang. Cek koneksi, lalu coba lagi.';

  @override
  String get historyLoadFailed => 'Gagal memuat riwayat.';

  @override
  String get historySessionExpired => 'Sesi kamu habis. Login ulang ya.';

  @override
  String get historyRetry => 'Coba lagi';

  @override
  String get historySegarkan => 'Segarkan daftar';

  @override
  String get historyPeringatanJudul => 'Periksa dulu sebelum disetujui';

  @override
  String get historyPeringatanBody =>
      'Sistem ngitung ulang sesi ini dan nemu hal yang perlu dilihat lagi. Kamu tetap boleh menyetujui — tapi sertifikatnya bakal terbit di atas data ini.';

  @override
  String get historyPeringatanBatal => 'Periksa lagi';

  @override
  String get historyPeringatanLanjut => 'Setujui tetap';

  @override
  String historyCertNumber(String nomor) {
    return 'No. sertifikat $nomor';
  }

  @override
  String get historyStatusPass => 'PASS';

  @override
  String get historyStatusFail => 'FAIL';

  @override
  String get historyStatusDraft => 'Draft';

  @override
  String get historyStatusMenungguApproval => 'Menunggu approval';

  @override
  String get historyStatusPerluRevisi => 'Perlu revisi';

  @override
  String get statusAktif => 'Aktif';

  @override
  String get statusOverdue => 'Jatuh tempo';

  @override
  String get statusNonaktif => 'Nonaktif';

  @override
  String get statusDisetujui => 'Disetujui';

  @override
  String get statusBaru => 'Baru';

  @override
  String get statusDiproses => 'Diproses';

  @override
  String get statusSelesai => 'Selesai';

  @override
  String get statusDibatalkan => 'Dibatalkan';

  @override
  String get historyApprove => 'Setujui';

  @override
  String get historyReject => 'Tolak';

  @override
  String historyApproveFailed(String pesan) {
    return 'Gagal nyetujui: $pesan';
  }

  @override
  String get historyRejectDialogTitle => 'Tolak sesi kalibrasi?';

  @override
  String get historyRejectDialogHint =>
      'Alasan penolakan (wajib diisi, teknisi bakal lihat ini)';

  @override
  String get historyRejectDialogSubmit => 'Tolak sesi';

  @override
  String get historyRejectDialogCancel => 'Batal';

  @override
  String get historyRejectDialogEmpty => 'Alasan penolakan wajib diisi.';

  @override
  String historyRejectFailed(String pesan) {
    return 'Gagal nolak: $pesan';
  }

  @override
  String historyCatatanRevisi(String catatan) {
    return 'Catatan revisi: $catatan';
  }

  @override
  String get historyViewCertificate => 'Lihat sertifikat';

  @override
  String get certTitle => 'Sertifikat';

  @override
  String get certLoadFailed => 'Gagal memuat sertifikat.';

  @override
  String get certStatusMenungguGenerate => 'Lagi digenerate, tunggu sebentar';

  @override
  String get certStatusGagal => 'Gagal digenerate';

  @override
  String get certRetry => 'Coba generate lagi';

  @override
  String get certOpenPdf => 'Lihat PDF';

  @override
  String get certQrJudul => 'QR Verifikasi';

  @override
  String get certQrIsi =>
      'Scan buat ngecek sertifikat ini ke catatan kami. Bisa tanpa login.';

  @override
  String get certQrBelumAda =>
      'QR-nya belum ada — server belum nerbitin token verifikasi buat sertifikat ini.';

  @override
  String certOpenFailed(String message) {
    return 'Nggak nemu aplikasi buat buka PDF: $message';
  }

  @override
  String get certBelumTerbit => 'Sertifikat belum terbit';

  @override
  String certQrToken(String token) {
    return 'Token QR: $token';
  }

  @override
  String get certRingkasanTitle => 'Ringkasan Hasil';

  @override
  String get certIdentitasTitle => 'Identitas Sesi';

  @override
  String get certTanggalKalibrasi => 'Tanggal kalibrasi';

  @override
  String get certTeknisi => 'Teknisi';

  @override
  String get certLokasi => 'Lokasi kalibrasi';

  @override
  String get certMetode => 'Metode kalibrasi';

  @override
  String get certReportTitle => 'Laporan Kalibrasi';

  @override
  String get certColStandard => 'Nilai Standar';

  @override
  String get certColUut => 'Pembacaan Alat';

  @override
  String get certColKoreksi => 'Koreksi';

  @override
  String get certColU95 => 'U95% (±)';

  @override
  String get certStandarDipakai => 'Standar yang Dipakai';

  @override
  String get certBelumDihitung =>
      'Titik ukurnya belum dihitung backend, jadi tabel laporannya belum bisa ditampilkan.';

  @override
  String get certDisclaimer =>
      '— Hasil kalibrasi tidak untuk diumumkan dan hanya berlaku untuk alat terkait —';

  @override
  String get certLihatDetail => 'Lihat detail perhitungan';

  @override
  String get detailTitle => 'Detail Hasil Kalibrasi';

  @override
  String get detailLoadFailed => 'Gagal memuat detail kalibrasi.';

  @override
  String get detailPaneEmptyTitle => 'Belum ada sesi yang dipilih';

  @override
  String get detailPaneEmptyBody =>
      'Pilih satu sesi di sebelah kiri buat lihat titik ukurnya di sini.';

  @override
  String detailNomorSesi(String nomor) {
    return 'No. sesi $nomor';
  }

  @override
  String get detailKondisiLingkungan => 'Kondisi Lingkungan & Standar';

  @override
  String get detailStandarAcuan => 'Standar acuan';

  @override
  String get detailSuhuRuang => 'Suhu ruang';

  @override
  String get detailKelembaban => 'Kelembaban';

  @override
  String get detailLokasi => 'Lokasi kalibrasi';

  @override
  String get detailLokasiLab => 'Di laboratorium';

  @override
  String get detailLokasiOnsite => 'Di lokasi pelanggan (onsite)';

  @override
  String get detailTitikUkurTitle => 'Titik Ukur';

  @override
  String get detailBelumDihitung =>
      'Sesi ini belum dihitung server — hasil bakal muncul begitu sesi diproses.';

  @override
  String get detailLihatSertifikat => 'Lihat sertifikat';

  @override
  String detailTitikLabel(int index, String nilai) {
    return 'Titik $index · $nilai';
  }

  @override
  String get detailProsesHitung => 'Proses hitung';

  @override
  String get detailProsesCatatan =>
      'Rumusnya disalin dari master Excel lab; angkanya dihitung server, bukan di HP.';

  @override
  String get detailRumusTypeA => '= STDEV / pembagi keterulangan';

  @override
  String get detailRumusTypeB => '= AKAR(jumlah kuadrat komponen di bawah)';

  @override
  String get detailVeff => 'Derajat kebebasan efektif';

  @override
  String get detailJumlahPengulangan => 'Jumlah pembacaan';

  @override
  String get detailKolStandard => 'Standar';

  @override
  String get detailKolU95 => 'U95%';

  @override
  String get detailRataRata => 'Rata-rata';

  @override
  String get detailError => 'Error';

  @override
  String get detailKoreksi => 'Koreksi';

  @override
  String get detailStandarDeviasi => 'Standar deviasi';

  @override
  String get detailMaxStdev => 'Max STDEV';

  @override
  String get detailMaxStdevSebelum => 'Sebelum adjustment';

  @override
  String get detailTypeA => 'Type A';

  @override
  String get detailTypeB => 'Type B';

  @override
  String get detailKomponenTypeB => 'Rincian komponen Type B';

  @override
  String get detailToleransi => 'Toleransi';

  @override
  String get detailKetidakpastianGabungan => 'Ketidakpastian gabungan (uc)';

  @override
  String get detailFaktorCakupan => 'Faktor cakupan (k)';

  @override
  String get detailU95 => 'Ketidakpastian diperluas (U95%)';

  @override
  String get detailAwal => 'Awal';

  @override
  String get detailAkhir => 'Akhir';

  @override
  String get detailNilaiTerkoreksi => 'Nilai terkoreksi';

  @override
  String get detailU95Lingkungan => 'U95%';

  @override
  String get detailThermohygro => 'Thermohygro';

  @override
  String get detailMetode => 'Metode';

  @override
  String get detailSuhuLarutan => 'Suhu larutan';

  @override
  String get detailSebelumAdjustment => 'Sebelum adjustment (as found)';

  @override
  String get detailSesudahAdjustment => 'Sesudah adjustment (disertifikasi)';

  @override
  String get detailAlatBantu => 'Alat bantu';

  @override
  String get detailTipePencelupan => 'Tipe pencelupan';

  @override
  String get detailTipeSensor => 'Tipe sensor standar';

  @override
  String get bannerStandarTanpaNama => 'Standar tanpa nama';

  @override
  String bannerStandarLewat(String nama, int hari) {
    return '$nama — sertifikatnya lewat $hari hari';
  }

  @override
  String bannerStandarSegera(String nama, int hari) {
    return '$nama — sertifikatnya habis $hari hari lagi';
  }

  @override
  String get detailUjiTitikEs => 'Uji titik es (30 menit)';

  @override
  String detailTitikEsKe(Object ke) {
    return 'X$ke';
  }

  @override
  String get detailRentangTitikEs => 'Rentang (Tmaks − Tmin)';

  @override
  String get detailPembacaanStandar => 'Pembacaan standard (probe lab)';

  @override
  String get detailPembacaanUut => 'Pembacaan UUT (alat pelanggan)';

  @override
  String get detailAsFoundCatatan =>
      'Dokumentasi kondisi alat waktu diterima — nggak ikut hasil yang disertifikasi.';

  @override
  String get detailPerluVerifikasi =>
      'Masih ada pembacaan OCR yang belum dikonfirmasi — sesi ini belum bisa di-approve.';

  @override
  String get detailVerifikasiTombol => 'Saya sudah cek angkanya';

  @override
  String get detailVerifikasiSukses =>
      'Pembacaan dikonfirmasi. Sesi ini sekarang bisa diperiksa admin.';

  @override
  String detailVerifikasiGagal(String pesan) {
    return 'Gagal mengonfirmasi: $pesan';
  }

  @override
  String get arsipTitle => 'Arsip';

  @override
  String get arsipCariPerusahaan => 'Cari perusahaan...';

  @override
  String get arsipPerusahaanKosong => 'Belum ada perusahaan.';

  @override
  String get arsipFolderKosong => 'Folder ini masih kosong.';

  @override
  String get arsipLoadGagal => 'Gagal memuat arsip.';

  @override
  String get arsipRetry => 'Coba lagi';

  @override
  String arsipRingkasPerusahaan(int alat, int sertifikat) {
    return '$alat alat · $sertifikat sertifikat';
  }

  @override
  String arsipRingkasFolder(int subfolder, int berkas) {
    return '$subfolder folder · $berkas berkas';
  }

  @override
  String get arsipFolderBaru => 'Folder baru';

  @override
  String get arsipNamaFolder => 'Nama folder';

  @override
  String get arsipNamaFolderHint => 'mis. 2026';

  @override
  String get arsipBuat => 'Buat';

  @override
  String get arsipBatal => 'Batal';

  @override
  String get arsipSimpan => 'Simpan';

  @override
  String get arsipGantiNama => 'Ganti nama';

  @override
  String get arsipHapus => 'Hapus';

  @override
  String get arsipHapusJudul => 'Hapus folder ini?';

  @override
  String arsipHapusIsi(String nama) {
    return 'Folder \"$nama\" bakal dihapus. Cuma folder kosong yang bisa dihapus.';
  }

  @override
  String get arsipTakBisaHapus => 'Pindahin atau hapus isinya dulu.';

  @override
  String get arsipFolderSistem => 'Folder perusahaan — diatur sistem.';

  @override
  String get arsipBerkasTanpaSertifikat => 'Sertifikat belum terbit';

  @override
  String get arsipDibuat => 'Folder dibuat.';

  @override
  String get arsipDiubah => 'Nama folder diubah.';

  @override
  String get arsipDihapus => 'Folder dihapus.';

  @override
  String get certSuksesJudul => 'Sertifikat berhasil dibuat';

  @override
  String get certSuksesNomor => 'Nomor sertifikat';

  @override
  String get certAksiPdf => 'Unduh PDF';

  @override
  String get certAksiExcel => 'Ekspor Excel';

  @override
  String get certAksiQr => 'Kode QR';

  @override
  String get certAksiSalinTautan => 'Salin tautan verifikasi';

  @override
  String get certAksiEmail => 'Kirim email';

  @override
  String get certAksiWhatsapp => 'Bagikan lewat WhatsApp';

  @override
  String get certAksiTutup => 'Selesai';

  @override
  String get certQrModalJudul => 'QR Sertifikat';

  @override
  String get certQrScanUntukVerifikasi => 'Scan buat verifikasi';

  @override
  String get certQrSimpanPng => 'Simpan PNG';

  @override
  String get certTautanDisalin => 'Tautan verifikasi disalin.';

  @override
  String certPngDisimpan(String lokasi) {
    return 'QR disimpan di $lokasi';
  }

  @override
  String certGagalBuka(String tujuan) {
    return 'Nggak bisa buka $tujuan di perangkat ini.';
  }

  @override
  String get certBelumAdaTautan =>
      'Backend belum nerbitin token verifikasi, jadi belum ada tautan yang bisa dibagiin.';

  @override
  String certPesanBagikan(String nomor, String tautan) {
    return 'Halo,\n\nSertifikat kalibrasi Anda sudah terbit.\n\nNomor Sertifikat:\n$nomor\n\nTautan Verifikasi:\n$tautan\n\nSilakan scan kode QR atau buka tautan di atas.\n\nTerima kasih.';
  }

  @override
  String certSubjekEmail(String nomor) {
    return 'Sertifikat Kalibrasi $nomor';
  }

  @override
  String get alurTitle => 'Alur Kerja';

  @override
  String get alurSub =>
      'Dari isian teknisi sampai sertifikatnya nyampe ke pelanggan.';

  @override
  String get alurPilihSesi =>
      'Pilih sesi di kiri buat lihat posisinya sekarang.';

  @override
  String get alurCari => 'Cari alat atau teknisi...';

  @override
  String get alurKosong => 'Belum ada sesi kalibrasi.';

  @override
  String get alurSesiBaru => 'Kalibrasi baru';

  @override
  String get alurTahapLembarKerja => 'Lembar kerja';

  @override
  String get alurTahapPerhitungan => 'Perhitungan & approval';

  @override
  String get alurTahapSertifikat => 'Sertifikat terbit';

  @override
  String get alurTahapKirim => 'Kekirim ke pelanggan';

  @override
  String get alurBukaLembarKerja => 'Buka lembar kerja';

  @override
  String get alurBukaPerhitungan => 'Buka lembar perhitungan';

  @override
  String get alurLihatSertifikat => 'Lihat sertifikat';

  @override
  String get alurKirimPelanggan => 'Kirim ke pelanggan';

  @override
  String get alurDetailSesi => 'Detail sesi';

  @override
  String get alurStatusDisetujui => 'Disetujui';

  @override
  String get alurSertifikatDigenerate =>
      'Sertifikatnya masih dibikin di server. Muat ulang sebentar lagi.';

  @override
  String alurCatatanRevisi(String catatan) {
    return 'Dibalikin admin: $catatan';
  }

  @override
  String get alurLangkahSekarang => 'Lagi di sini';

  @override
  String get alurLangkahSelesai => 'Beres';

  @override
  String get panelSeksiOperasional => 'Operasional';

  @override
  String get panelSeksiDokumen => 'Dokumen';

  @override
  String get panelSeksiSistem => 'Sistem';

  @override
  String get panelCariMenu => 'Cari menu...';

  @override
  String get panelMenuKosong => 'Nggak ada menu yang cocok.';

  @override
  String get panelSinkronAktif => 'Sinkron langsung aktif';

  @override
  String get panelSinkronMati => 'Sinkron langsung mati';

  @override
  String get panelTema => 'Ganti tema';

  @override
  String panelSubjudul(String akreditasi) {
    return 'Desktop · $akreditasi';
  }

  @override
  String get panelRingkasan => 'Ringkasan';

  @override
  String get panelRingkasanSub => 'Posisi lab saat ini.';

  @override
  String get panelBukaAntrean => 'Buka antrean approval';

  @override
  String get panelSebaranStatus => 'Sebaran status sesi';

  @override
  String get panelPerluTindakLanjut => 'TINDAK LANJUT';

  @override
  String panelSesiSelesai(int count) {
    return '$count sesi selesai';
  }

  @override
  String panelMasihDraft(int count) {
    return 'Plus $count masih draft';
  }

  @override
  String panelTotalSepanjangMasa(int count) {
    return 'Total sepanjang masa $count';
  }

  @override
  String get panelStatusBelumLengkap =>
      '\"Perlu revisi\" belum ada di respons dashboard — masih nunggu backend.';

  @override
  String get arsipPetunjukPindah => 'Tahan item-nya buat mindahin.';

  @override
  String get arsipTakBisaDipindah =>
      'Folder otomatis — tempatnya ngikut PT/tahun.';

  @override
  String arsipFolderDipindah(String tujuan) {
    return 'Folder dipindah ke \"$tujuan\".';
  }

  @override
  String arsipBerkasDipindah(String tujuan) {
    return 'Berkas dipindah ke \"$tujuan\".';
  }

  @override
  String get orgTitle => 'Data Organisasi';

  @override
  String get orgNama => 'Nama PT';

  @override
  String get orgAlamat => 'Alamat';

  @override
  String get orgTelepon => 'Telepon';

  @override
  String get orgEmail => 'Email';

  @override
  String get orgNoAkreditasi => 'No. akreditasi';

  @override
  String get orgAkreditasi => 'Status Akreditasi';

  @override
  String get orgAkreditasiBerlaku => 'Berlaku';

  @override
  String get orgAkreditasiKadaluarsa => 'Kadaluarsa';

  @override
  String get orgStandarAkreditasi => 'Standar akreditasi';

  @override
  String get orgStandarAkreditasiHint => 'mis. ISO/IEC 17025:2017';

  @override
  String get orgAkreditasiMulai => 'Berlaku mulai';

  @override
  String get orgAkreditasiBerakhir => 'Berlaku sampai';

  @override
  String get orgPilihTanggal => 'Pilih tanggal';

  @override
  String get orgSave => 'Simpan';

  @override
  String get orgSaved => 'Data organisasi disimpan.';

  @override
  String orgSaveFailed(String pesan) {
    return 'Gagal menyimpan: $pesan';
  }

  @override
  String get orgLoadFailed => 'Gagal memuat data organisasi.';

  @override
  String get orgRetry => 'Coba lagi';

  @override
  String get standarTitle => 'Standar Acuan';

  @override
  String get standarLoadFailed => 'Gagal memuat standar acuan.';

  @override
  String get standarAdd => 'Tambah standar';

  @override
  String get standarEdit => 'Edit standar';

  @override
  String get standarEmptyTitle => 'Belum ada standar acuan';

  @override
  String get standarEmptyBody =>
      'Tambah standar pertama lewat tombol di bawah.';

  @override
  String get standarRetry => 'Coba lagi';

  @override
  String get standarBerlaku => 'Berlaku';

  @override
  String get standarKadaluarsa => 'Kadaluarsa';

  @override
  String get standarDeleteConfirmTitle => 'Hapus standar acuan?';

  @override
  String standarDeleteConfirmBody(String nama) {
    return '\"$nama\" bakal dihapus permanen.';
  }

  @override
  String standarDeleteFailed(String pesan) {
    return 'Gagal menghapus: $pesan';
  }

  @override
  String standarSaveFailed(String pesan) {
    return 'Gagal menyimpan: $pesan';
  }

  @override
  String get standarFaktorCakupanInvalid =>
      'Faktor cakupan (k) minimal 1 — biasanya 2.';

  @override
  String get standarNama => 'Nama standar';

  @override
  String get standarMerk => 'Merk';

  @override
  String get standarModel => 'Model/Type';

  @override
  String get standarSerialNumber => 'Nomor seri';

  @override
  String get standarNoSertifikat => 'No. sertifikat';

  @override
  String get standarTertelusurKe => 'Tertelusur ke';

  @override
  String get standarTertelusurKeHint => 'mis. SNSU-BSN';

  @override
  String get standarBerlakuSampai => 'Berlaku sampai';

  @override
  String get standarKetidakpastianTitle =>
      'Ketidakpastian (dari sertifikat standar)';

  @override
  String get standarKetidakpastian => 'Ketidakpastian (diperluas)';

  @override
  String get standarSatuanKetidakpastian => 'Satuan';

  @override
  String get standarFaktorCakupan => 'Faktor cakupan (k)';

  @override
  String get standarDrift => 'Drift per tahun';

  @override
  String get standarSave => 'Simpan';

  @override
  String get custTitle => 'Pelanggan';

  @override
  String get custSearchHint => 'Cari nama pelanggan';

  @override
  String get custEmptyTitle => 'Belum ada pelanggan';

  @override
  String get custEmptyBody => 'Tambah pelanggan pertama lewat tombol di bawah.';

  @override
  String get custLoadFailed => 'Gagal memuat pelanggan.';

  @override
  String get custRetry => 'Coba lagi';

  @override
  String get custAdd => 'Tambah pelanggan';

  @override
  String get custEdit => 'Edit pelanggan';

  @override
  String get custNama => 'Nama pelanggan';

  @override
  String get custAlamat => 'Alamat';

  @override
  String get custContactPerson => 'Contact person';

  @override
  String get custTelepon => 'Telepon';

  @override
  String get custEmail => 'Email';

  @override
  String get custSave => 'Simpan';

  @override
  String get custCancel => 'Batal';

  @override
  String get custDelete => 'Hapus';

  @override
  String get custDeleteConfirmTitle => 'Hapus pelanggan?';

  @override
  String custDeleteConfirmBody(String nama) {
    return '\"$nama\" bakal dihapus permanen.';
  }

  @override
  String custDeleteFailed(String pesan) {
    return 'Gagal menghapus: $pesan';
  }

  @override
  String custSaveFailed(String pesan) {
    return 'Gagal menyimpan: $pesan';
  }

  @override
  String custEquipmentCount(int jumlah) {
    return '$jumlah alat';
  }

  @override
  String get custFieldRequired => 'Wajib diisi.';

  @override
  String get calibTitle => 'Input Kalibrasi';

  @override
  String get calibKategori => 'Kategori';

  @override
  String get calibKategoriHint => 'Pilih kategori alat';

  @override
  String get calibAlat => 'Alat';

  @override
  String get calibAlatHint => 'Pilih alat';

  @override
  String get calibAlatKosong => 'Nggak ada alat di kategori ini.';

  @override
  String get calibStandar => 'Standar Acuan';

  @override
  String get calibStandarHint => 'Pilih standar acuan';

  @override
  String get calibStandarKadaluarsa => 'kadaluarsa';

  @override
  String get calibTanggal => 'Tanggal kalibrasi';

  @override
  String get calibNomorOrder => 'Nomor order';

  @override
  String get calibNomorOrderHint => 'mis. 2405.13.A (opsional)';

  @override
  String get calibTanggalTerima => 'Tanggal terima alat';

  @override
  String get calibLokasi => 'Lokasi kalibrasi';

  @override
  String get calibLokasiLab => 'Di laboratorium';

  @override
  String get calibLokasiOnsite => 'Di lokasi pelanggan (onsite)';

  @override
  String get calibSuhuRuang => 'Suhu ruang (°C)';

  @override
  String get calibKelembaban => 'Kelembaban (%)';

  @override
  String calibTitikUkur(int index) {
    return 'Titik ukur $index';
  }

  @override
  String get calibNilaiTarget => 'Nilai target';

  @override
  String get calibSatuan => 'Satuan';

  @override
  String calibPembacaan(int index) {
    return 'Pembacaan $index';
  }

  @override
  String get calibTambahTitik => 'Tambah titik ukur';

  @override
  String get calibHapusTitik => 'Hapus titik ukur';

  @override
  String get calibTambahPembacaan => '+ Tambah pembacaan';

  @override
  String get calibValidasiKategori => 'Pilih kategori dulu.';

  @override
  String get calibValidasiAlat => 'Pilih alat dulu.';

  @override
  String get calibValidasiStandar => 'Pilih standar acuan dulu.';

  @override
  String get calibValidasiAngka => 'Isi angka yang valid.';

  @override
  String get calibValidasiPembacaan =>
      'Tiap titik ukur minimal 2 pembacaan angka.';

  @override
  String get calibSimpanDraft => 'Simpan draft';

  @override
  String get calibKirimApproval => 'Kirim untuk approval';

  @override
  String calibDraftTitikDilewat(int jumlah) {
    return 'Draft disimpan, tapi $jumlah baris nggak ikut kesimpen karena nilai acuannya belum diisi. Isi dulu kolom nilai acuannya kalau angka di baris itu mau ikut kebawa.';
  }

  @override
  String get calibBerhasilDraft => 'Draft kalibrasi disimpan.';

  @override
  String get calibBerhasilApproval => 'Sesi kalibrasi dikirim untuk approval.';

  @override
  String get kirimTertahanRilisWajib =>
      'Versi baru WAJIB dipasang sebelum sesi bisa dikirim. Simpan Draft dulu — isianmu tidak hilang.';

  @override
  String calibGagal(String pesan) {
    return 'Gagal menyimpan: $pesan';
  }

  @override
  String get calibLoadPilihanGagal => 'Gagal memuat pilihan kategori/standar.';

  @override
  String get calibRetry => 'Coba lagi';

  @override
  String get calibPilihKategoriTitle => 'Pilih Kategori Alat';

  @override
  String get calibPilihKategoriSubtitle =>
      'Pilih kelompok pengukuran dulu, baru jenis alat spesifiknya.';

  @override
  String get calibKategoriKosong => 'Belum ada kategori.';

  @override
  String calibJumlahAlat(int jumlah) {
    return '$jumlah jenis alat';
  }

  @override
  String get calibPilihInstrumenTitle => 'Pilih Jenis Alat';

  @override
  String get calibInstrumenKosong =>
      'Kategori ini belum punya data kemampuan kalibrasi.';

  @override
  String get calibInstrumenMetodeLabel => 'Metode';

  @override
  String get calibCariInstrumenHint => 'Cari jenis alat...';

  @override
  String get calibInstrumenTidakDitemukan =>
      'Nggak ketemu jenis alat yang cocok.';

  @override
  String get calibTambahAlatCta =>
      'Alatnya nggak ada di daftar? Tambah sendiri.';

  @override
  String calibTambahAlatDariCari(String nama) {
    return 'Tambah \"$nama\" sebagai alat baru';
  }

  @override
  String get calibTambahAlatJudul => 'Tambah Jenis Alat';

  @override
  String get calibTambahAlatLabel => 'NAMA ALAT';

  @override
  String get calibTambahAlatHint =>
      'Tulis persis kayak yang tertulis di alatnya';

  @override
  String get calibTambahAlatKosong => 'Nama alatnya diisi dulu.';

  @override
  String get calibTambahAlatPeringatanJudul => 'Baca dulu sebelum disimpan';

  @override
  String get calibTambahAlatPeringatanIsi =>
      'Alat yang kamu tambah sendiri belum punya angka batas dari lampiran akreditasi lab. Sesinya tetap bisa jalan dan sertifikatnya tetap terbit — tapi angka ± yang keluar dihitung pakai jalur umum, dan bisa lebih KECIL daripada angka yang biasa kita cetak buat alat yang udah terdaftar. Nggak ada error yang bunyi; angkanya cuma kelihatan terlalu bagus. Tetap boleh lanjut, tapi kabarin admin biar alat ini didaftarin resmi.';

  @override
  String get calibTambahAlatSimpan => 'Simpan & pakai';

  @override
  String get calibTambahAlatBatal => 'Batal';

  @override
  String calibTambahAlatBerhasil(String nama) {
    return '\"$nama\" udah masuk daftar — langsung bisa dipilih.';
  }

  @override
  String calibTambahAlatKembar(String nama) {
    return '\"$nama\" udah ada di kategori ini. Tutup kotak ini terus cari di daftarnya.';
  }

  @override
  String calibTambahAlatGagal(String pesan) {
    return 'Gagal nambah alat: $pesan';
  }

  @override
  String get calibInstrumenTanpaCmc => 'Belum ada rentang CMC';

  @override
  String get calibTiNama => 'Temperatur Indikator';

  @override
  String get calibTiKartuRingkas =>
      'Dua jenis — pilih dulu sensornya ikut dikalibrasi atau nggak';

  @override
  String get calibTiGerbangPengantar =>
      'Pilih dulu sensornya ikut dikalibrasi atau nggak. Seluruh isi lembar berikutnya ngikut pilihan ini — titik ukurnya, standar acuannya, sampai rumus ketidakpastiannya. Salah pilih nggak bikin error apa pun, jadi pastiin di sini.';

  @override
  String get calibTiTanpaSensorJudul => 'Tanpa Sensor';

  @override
  String get calibTiTanpaSensorKeterangan =>
      'Sensornya NGGAK ikut dikalibrasi. Kalibrator disambung ke terminal indikator dan berperan jadi sensor tiruan, jadi yang diperiksa cuma bacaan indikatornya.';

  @override
  String get calibTiDenganSensorJudul => 'Dengan Sensor';

  @override
  String get calibTiDenganSensorKeterangan =>
      'Sensornya IKUT dikalibrasi. Sensor & indikator diperiksa sebagai satu rangkaian — sensornya dicelup bareng termometer acuan, jadi yang keluar bacaan rangkaian utuhnya.';

  @override
  String calibTiRentang(String rentang) {
    return 'Rentang ukur $rentang';
  }

  @override
  String calibTiCmc(String cmc, int jumlah) {
    return 'CMC $cmc · $jumlah baris kemampuan';
  }

  @override
  String get calibTiBelumSiap => 'Belum ada di server ini';

  @override
  String calibTiBelumSiapPesan(String varian) {
    return 'Lembar kerja \"$varian\" belum ada di server yang lagi dipakai. Kabarin admin dulu — kalau dipaksa buka sekarang, yang kebuka lembar alat lain dan nggak ada satu pun error yang bunyi.';
  }

  @override
  String get phCalibTitle => 'Kalibrasi pH Meter';

  @override
  String get phCalibThermohygro => 'Thermohygro dipakai';

  @override
  String get phCalibThermohygroHint => 'mis. TH-3';

  @override
  String get phCalibThermohygroCustom => 'Lainnya (isi manual)';

  @override
  String get phCalibStandarSesi => 'Standar Acuan (Termometer & Sensor)';

  @override
  String get phCalibStandarSesiHint =>
      'Dipakai buat kondisi lingkungan (suhu/kelembaban)';

  @override
  String get phCalibStandarBuffer => 'Standar buffer titik ini';

  @override
  String get phCalibStandarBufferHint => 'Pilih larutan buffer';

  @override
  String get phCalibValidasiStandarBuffer =>
      'Pilih standar buffer buat tiap titik (4, 7, 10) dulu.';

  @override
  String get phCalibKondisiLingkungan => 'Kondisi Lingkungan';

  @override
  String get phCalibSuhuAwal => 'Suhu awal (°C)';

  @override
  String get phCalibSuhuAkhir => 'Suhu akhir (°C)';

  @override
  String get phCalibKelembabanAwal => 'Kelembaban awal (%)';

  @override
  String get phCalibKelembabanAkhir => 'Kelembaban akhir (%)';

  @override
  String phCalibTitikBuffer(String label) {
    return 'Buffer pH $label';
  }

  @override
  String get phCalibNilaiStandar => 'Nilai acuan (terkoreksi suhu)';

  @override
  String get phCalibNilaiStandarHelper =>
      'Salin dari worksheet — nilai buffer yang udah dikoreksi suhu, bukan angka bulatnya.';

  @override
  String get phCalibNilaiStandarSebelum => 'Nilai acuan as-found';

  @override
  String get phCalibSebelumAdjustment => 'Sebelum adjustment (as found)';

  @override
  String get phCalibSesudahAdjustment => 'Sesudah adjustment (as left)';

  @override
  String get phCalibIdMerk => 'Merk';

  @override
  String get phCalibIdType => 'Type';

  @override
  String get phCalibIdNoSeri => 'No. Seri';

  @override
  String get phCalibIdRentang => 'Rentang ukur';

  @override
  String get phCalibIdResolusi => 'Resolusi alat';

  @override
  String get phCalibIdCustomer => 'Nama customer';

  @override
  String get phCalibFotoMembaca => 'Lagi membaca angka dari foto…';

  @override
  String get phCalibIdentitasCustomer => 'Identitas Customer';

  @override
  String get phCalibIdNamaAlat => 'Nama alat';

  @override
  String get phCalibIdKapasitasMax => 'Kapasitas maks.';

  @override
  String get phCalibIdAlamatCustomer => 'Alamat customer';

  @override
  String get phCalibIdCertificateNumber => 'No. sertifikat';

  @override
  String get phCalibIdOrderNumber => 'No. order';

  @override
  String get phCalibIdTechnicianId => 'Technician ID';

  @override
  String get phCalibIdCalibrationMethod => 'Calibration method';

  @override
  String get phCalibIssuanceDate => 'Issuance date';

  @override
  String get phCalibCalculatedBy => 'Calculated by (inisial)';

  @override
  String get phCalibCalculatedByHint => 'mis. NR';

  @override
  String get phCalibSignedBy => 'Signed by (nama lengkap)';

  @override
  String get phCalibSignedByHint => 'mis. Alex Misramto';

  @override
  String get phCalibLiveJudul => 'Arahkan ke tabel';

  @override
  String get phCalibLivePetunjuk =>
      'Arahkan kamera ke tabel worksheet. Angka yang kebaca bakal muncul mengambang di layar.';

  @override
  String get phCalibLivePakai => 'Pakai angka ini';

  @override
  String get phCalibLiveTanpaKamera =>
      'Kamera nggak ketemu di HP ini. Kolomnya tetap bisa diketik manual.';

  @override
  String get phCalibCaraJudul => 'Mau diisi bagaimana?';

  @override
  String get phCalibCaraSub =>
      'Pilih sekali di awal. Bisa diganti nanti lewat tombol kamera di halaman data.';

  @override
  String get phCalibCaraFoto => 'Foto worksheet';

  @override
  String get phCalibCaraFotoKeterangan =>
      'Potret tabel yang sudah diisi — kolomnya terisi otomatis';

  @override
  String get phCalibCaraManual => 'Ketik manual';

  @override
  String get phCalibCaraManualKeterangan => 'Isi sendiri tiap kolom';

  @override
  String get phCalibCaraCatatan =>
      'Angka hasil foto tetap wajib dicek sebelum dikirim. Sertifikat yang sudah terbit tidak bisa diubah.';

  @override
  String phCalibFotoHeaderHasil(int jumlah) {
    return 'Plus $jumlah kolom di luar tabel (kondisi, catatan, standar dipakai) — tolong dicek.';
  }

  @override
  String get phCalibOcrBelumDikonfirmasi => 'Dari kamera — cek dulu';

  @override
  String get phCalibOcrKonfirmasi => 'Sudah benar';

  @override
  String phCalibPembacaanKe(int index) {
    return 'Bacaan $index';
  }

  @override
  String get phCalibSuhu => 'Suhu';

  @override
  String get phCalibValidasiLingkungan =>
      'Isi kondisi lingkungan (suhu & kelembaban) dulu.';

  @override
  String phCalibValidasiPembacaan(int minimum) {
    return 'Tiap titik buffer wajib minimal $minimum pembacaan sesudah adjustment.';
  }

  @override
  String get phCalibValidasiNilaiAcuan =>
      'Isi nilai acuan (terkoreksi suhu) buat tiap titik buffer.';

  @override
  String get phCalibLangkahIdentitas => 'Identitas & kondisi';

  @override
  String get phCalibLangkahHasil => 'Data hasil kalibrasi';

  @override
  String phCalibLangkahKe(int nomor, int total) {
    return 'Langkah $nomor dari $total';
  }

  @override
  String get phCalibIdentitasAlat => 'Identitas Alat';

  @override
  String get phCalibPengerjaan => 'Pengerjaan';

  @override
  String get phCalibPelangganOtomatis =>
      'Data pelanggan ikut alat yang dipilih — sertifikatnya otomatis masuk folder perusahaan yang benar.';

  @override
  String get phCalibKoreksiSuhu => 'Koreksi suhu (°C)';

  @override
  String get phCalibKoreksiKelembaban => 'Koreksi kelembaban (%)';

  @override
  String get phCalibU95Suhu => 'U95% suhu';

  @override
  String get phCalibU95Kelembaban => 'U95% kelembaban';

  @override
  String get phCalibDariSertifikatTh =>
      'Dari sertifikat thermohygro — server nurunin U95% lingkungan dari angka ini.';

  @override
  String get phCalibLanjutkan => 'Lanjutkan';

  @override
  String get phCalibKembali => 'Kembali';

  @override
  String get phCalibDisertifikasi => 'Disertifikasi';

  @override
  String get phCalibDokumentasi => 'Dokumentasi';

  @override
  String get phCalibDihitungServer =>
      'Rata-rata, budget ketidakpastian, U95% lingkungan & keputusan PASS/FAIL semuanya dihitung server.';

  @override
  String get phCalibOpsional => 'Opsional';

  @override
  String get notifEmptyTitle => 'Belum ada notifikasi';

  @override
  String get notifEmptyBody =>
      'Pengingat jatuh tempo & update approval bakal muncul di sini.';

  @override
  String get notifLoadFailed => 'Gagal memuat notifikasi.';

  @override
  String get notifSessionExpired => 'Sesi kamu habis. Login ulang ya.';

  @override
  String get notifRetry => 'Coba lagi';

  @override
  String get notifMarkedRead => 'Ditandai udah dibaca.';

  @override
  String get notifTypeDueDate => 'Jatuh tempo';

  @override
  String get notifTypeApproval => 'Approval';

  @override
  String get notifTypeRevision => 'Revisi';

  @override
  String get teknisiTitle => 'Data Teknisi';

  @override
  String get teknisiFilterSemua => 'Semua';

  @override
  String get teknisiFilterPending => 'Pending';

  @override
  String get teknisiFilterAktif => 'Aktif';

  @override
  String get teknisiFilterNonaktif => 'Nonaktif';

  @override
  String get teknisiKosong => 'Belum ada akun di filter ini.';

  @override
  String get teknisiLoadGagal => 'Gagal memuat daftar akun.';

  @override
  String get teknisiRetry => 'Coba lagi';

  @override
  String get teknisiSetujui => 'Setujui';

  @override
  String get teknisiTolak => 'Nonaktifkan';

  @override
  String get certKirimEmail => 'Kirim ke pelanggan';

  @override
  String get emailTitle => 'Kirim Sertifikat';

  @override
  String get emailHanyaAdmin => 'Cuma admin yang bisa ngirim sertifikat.';

  @override
  String get emailKeLabel => 'Ke';

  @override
  String get emailKeHint => 'pelanggan@perusahaan.com';

  @override
  String get emailCcLabel => 'Cc (opsional)';

  @override
  String emailPisahKoma(int maks) {
    return 'Pisahin pakai koma kalau lebih dari satu. Maks $maks masing-masing.';
  }

  @override
  String get emailKirim => 'Kirim sekarang';

  @override
  String get emailMengirim =>
      'Lagi ngirim — ini nunggu sampai server email beneran nerima.';

  @override
  String get emailTerkirim => 'Sertifikat terkirim.';

  @override
  String get emailKeKosong => 'Isi minimal satu penerima.';

  @override
  String emailAlamatSalah(String alamat) {
    return 'Bukan alamat email yang sah: $alamat';
  }

  @override
  String emailKebanyakan(int maks) {
    return 'Maks $maks alamat.';
  }

  @override
  String get emailRiwayatJudul => 'Riwayat kirim';

  @override
  String get emailRiwayatKosong => 'Belum pernah dikirim.';

  @override
  String get emailRiwayatBerhasil => 'Terkirim';

  @override
  String get emailRiwayatGagal => 'Gagal';

  @override
  String emailRiwayatOleh(String nama) {
    return 'oleh $nama';
  }

  @override
  String get emailGagalMuat => 'Gagal memuat riwayat kirim.';

  @override
  String get emailRetry => 'Coba lagi';

  @override
  String get emailFormatJudul => 'Yang dikirim';

  @override
  String get emailFormatPdf => 'PDF';

  @override
  String get emailFormatExcel => 'Excel';

  @override
  String get emailFormatTautan => 'Tautan';

  @override
  String get emailFormatPdfKet => 'Dokumen resminya, dilampirkan di email.';

  @override
  String get emailFormatExcelKet =>
      'Versi lembar kerja, dilampirkan — buat pelanggan yang ngolah datanya lagi.';

  @override
  String get emailFormatTautanKet =>
      'Cuma tautan verifikasi, tanpa lampiran. Pelanggan yang unduh sendiri dari halaman itu.';

  @override
  String get ttdTitle => 'Tanda Tangan Sertifikat';

  @override
  String get ttdHanyaAdmin =>
      'Cuma admin yang bisa ngatur tanda tangan sertifikat.';

  @override
  String get ttdBelumAda => 'Belum ada tanda tangan';

  @override
  String get ttdBelumAdaIsi =>
      'Sertifikat bakal kecetak tanpa tanda tangan sampai ada yang diunggah.';

  @override
  String get ttdUnggah => 'Unggah tanda tangan';

  @override
  String get ttdGanti => 'Ganti';

  @override
  String get ttdHapus => 'Hapus';

  @override
  String get ttdHapusKonfirmJudul => 'Hapus tanda tangannya?';

  @override
  String get ttdHapusKonfirmIsi =>
      'Sertifikat baru bakal kecetak tanpa tanda tangan sampai kamu unggah lagi. Sertifikat yang udah terbit tetap bawa punyanya sendiri.';

  @override
  String get ttdHanyaPng =>
      'PNG doang — JPG nggak punya latar transparan, jadi kecetak sebagai kotak putih yang nutupin garis tanda tangan.';

  @override
  String get ttdPosisiJudul => 'Posisi cetak';

  @override
  String get ttdPosisiIsi =>
      'Berlaku buat SEMUA sertifikat, bukan satu-satu. Sertifikat yang udah terbit tetap pakai posisi waktu dia dicetak.';

  @override
  String ttdGeserX(String nilai) {
    return 'Mendatar ($nilai mm)';
  }

  @override
  String ttdGeserY(String nilai) {
    return 'Tegak ($nilai mm)';
  }

  @override
  String ttdLebar(String nilai) {
    return 'Lebar ($nilai mm)';
  }

  @override
  String get ttdArahX => 'negatif = ke kiri';

  @override
  String get ttdArahY => 'positif = NAIK';

  @override
  String get ttdSimpanPosisi => 'Simpan posisi';

  @override
  String get ttdPosisiTersimpan => 'Posisi cetak tersimpan.';

  @override
  String get ttdTerunggah => 'Tanda tangan terunggah.';

  @override
  String get ttdTerhapus => 'Tanda tangan dihapus.';

  @override
  String get ttdGagalMuat => 'Gagal memuat pengaturan tanda tangan.';

  @override
  String get ttdRetry => 'Coba lagi';

  @override
  String get teknisiResetPassword => 'Reset password';

  @override
  String get teknisiEdit => 'Edit akun';

  @override
  String teknisiEditJudul(String nama) {
    return 'Edit $nama';
  }

  @override
  String get teknisiEditNama => 'Nama lengkap';

  @override
  String get teknisiEditEmail => 'Email';

  @override
  String get teknisiEditEmployeeId => 'ID pegawai';

  @override
  String get teknisiEditDepartment => 'Departemen (opsional)';

  @override
  String get teknisiEditRole => 'Role';

  @override
  String get teknisiEditSimpan => 'Simpan';

  @override
  String get teknisiEditNamaKosong => 'Nama nggak boleh kosong.';

  @override
  String get teknisiEditEmailKosong => 'Email nggak boleh kosong.';

  @override
  String get teknisiEditEmailSalah => 'Ini kelihatannya bukan alamat email.';

  @override
  String get teknisiEditEmployeeIdKosong =>
      'ID pegawai nggak boleh kosong — itu yang dipakai buat login.';

  @override
  String get teknisiDiubah => 'Data akun diperbarui.';

  @override
  String get teknisiPilihRole => 'Pilih role buat akun ini';

  @override
  String get teknisiPilihRoleBatal => 'Batal';

  @override
  String get teknisiDisetujui => 'Akun disetujui.';

  @override
  String get teknisiDitolak => 'Akun dinonaktifkan.';

  @override
  String get teknisiPasswordDireset =>
      'Password direset. Kasih tahu password barunya ke orangnya langsung.';

  @override
  String get teknisiResetPasswordJudul => 'Reset password akun';

  @override
  String teknisiResetPasswordIsi(String nama) {
    return 'Tentukan password baru buat $nama. Sesi dia di semua perangkat bakal dicabut.';
  }

  @override
  String get teknisiResetPasswordLabel => 'Password baru';

  @override
  String get teknisiResetPasswordHelper =>
      'Minimal 8 karakter. Backend nggak ngirim email — kasih tahu orangnya langsung.';

  @override
  String get teknisiResetPasswordTerlaluPendek =>
      'Password minimal 8 karakter.';

  @override
  String get teknisiGagal => 'Aksi gagal. Coba lagi.';

  @override
  String get teknisiKonfirmTolakJudul => 'Nonaktifkan akun ini?';

  @override
  String get teknisiKonfirmTolakIsi =>
      'Dia bakal dikeluarkan dari semua perangkat dan nggak bisa login lagi. Riwayat kalibrasi yang lama tetap utuh.';

  @override
  String get teknisiTanpaEmployeeId => 'Tanpa ID pegawai';

  @override
  String get teknisiHanyaAdmin => 'Cuma admin yang bisa kelola akun.';

  @override
  String get menuUtama => 'Menu utama';

  @override
  String get menuMasterData => 'Master Data';

  @override
  String get menuPengaturan => 'Pengaturan';

  @override
  String get sheetTutup => 'Tutup';

  @override
  String get sheetCobaLagi => 'Coba lagi';

  @override
  String get sheetKirimBerhasil => 'Kekirim!';

  @override
  String get sheetKirimBerhasilPesan =>
      'Sesi kalibrasi udah masuk antrean approval admin.';

  @override
  String get sheetKirimGagal => 'Ada masalah';

  @override
  String get sheetDraftBerhasil => 'Draft tersimpan';

  @override
  String get sheetDraftBerhasilPesan =>
      'Bisa dilanjut kapan aja dari daftar riwayat.';

  @override
  String get phCalibTitikLengkap => 'Titik ini udah lengkap';

  @override
  String get dashCalibrationDone => 'Kalibrasi selesai';

  @override
  String get dashWorkChart => 'Grafik pekerjaan';

  @override
  String get tugasTitle => 'Tugas Saya';

  @override
  String get tugasKosong => 'Belum ada alat yang ditugaskan ke kamu.';

  @override
  String get tugasLoadGagal => 'Gagal memuat antrean tugas.';

  @override
  String get tugasRetry => 'Coba lagi';

  @override
  String tugasJumlahAlat(int jumlah) {
    return '$jumlah alat';
  }

  @override
  String get tugasTelat => 'Lewat janji selesai';

  @override
  String get tugasMasuk => 'Masuk';

  @override
  String get tugasJanji => 'Janji selesai';

  @override
  String get tugasBelumDitugaskan => 'Belum dibagi';

  @override
  String get dashSummaryOrg => 'Ringkasan organisasi';

  @override
  String get dashSummaryYours => 'Ringkasan kamu';

  @override
  String get snackAddDeviceSoon => 'Tambah alat digarap minggu 3.';

  @override
  String get dashStartPhCalibration => 'KALIBRASI pH METER';

  @override
  String get lkTitle => 'Lembar Kerja';

  @override
  String get lkSubtitleDraft => 'Lanjut draft';

  @override
  String get lkSubtitleRevisi => 'Perbaiki — dikembalikan admin';

  @override
  String get lkLoadGagal => 'Gagal memuat bentuk lembar kerja.';

  @override
  String get lkRetry => 'Coba lagi';

  @override
  String get lkPilihAlat => 'Pilih alat';

  @override
  String get lkAlatKosong => 'Belum ada alat.';

  @override
  String get lkRuanganGagal => 'Gagal memuat daftar ruangan.';

  @override
  String get lkContohNamaTempat => 'Contoh: PT. Niaga Contoh';

  @override
  String get lkDrafTidakTersimpan => 'Draf tidak tersimpan di HP.';

  @override
  String get pindaiAwanKoneksiAman =>
      'Koneksi aman gagal. Cek jam & tanggal HP.';

  @override
  String get lkBelumPilihAlat =>
      'Pilih alatnya dulu — kolom identitas & pemilik keisi otomatis.';

  @override
  String get lkOtomatis => 'Keisi otomatis';

  @override
  String get lkLegendaJudul => 'Arti warna isian';

  @override
  String get lkLegendaRingkasWajib => 'Wajib';

  @override
  String get lkLegendaRingkasTerisi => 'Terisi';

  @override
  String get lkLegendaRingkasOpsional => 'Opsional';

  @override
  String get lkLegendaRingkasOtomatis => 'Otomatis';

  @override
  String get lkLegendaWajibKosongJudul =>
      'Wajib, masih kosong (merah, tanda *)';

  @override
  String get lkLegendaWajibKosongIsi =>
      'Isi sebelum dikirim. Kolom penentu angka yang kosong di baris yang kamu pakai akan menahan pengiriman. Identitas alat yang kosong (nomor seri, merek, tipe, …) tidak menahan pengiriman, tetapi tercetak di sertifikat — lengkapi.';

  @override
  String get lkLegendaWajibTerisiJudul => 'Wajib, sudah terisi (hijau lembut)';

  @override
  String get lkLegendaWajibTerisiIsi =>
      'Sudah terisi. Tidak ada yang perlu dilakukan lagi.';

  @override
  String get lkLegendaOpsionalJudul => 'Opsional (tanpa warna)';

  @override
  String get lkLegendaOpsionalIsi =>
      'Boleh kosong. Draf selalu bisa disimpan setengah jadi.';

  @override
  String get lkLegendaOtomatisJudul => 'Otomatis (abu kebiruan)';

  @override
  String get lkLegendaOtomatisIsi =>
      'Dihitung server atau baca-saja (mis. Order Number). Tidak bisa diubah di sini.';

  @override
  String get lkLegendaIdentitas =>
      'Identitas alat yang tercetak di sertifikat (nomor seri, merek, tipe, kapasitas, resolusi, lokasi, tanggal kalibrasi, pelanggan) diwarnai menurut isinya: hijau kalau sudah terisi, merah kalau masih kosong. Ikon kunci = diisi otomatis dari data alat; kalau kosong, lengkapi di data alat.';

  @override
  String get lkLengkapiDiDataAlat => 'Lengkapi di data alat';

  @override
  String get lkLegendaTanda =>
      'Tanda * di belakang label juga menandai isian wajib atau identitas alat, jadi artinya tidak bergantung pada warna saja. Yang ditandai hanya isian yang diperiksa aplikasi sebelum kirim dan identitas alat yang tercetak di sertifikat.';

  @override
  String get lkKosong => '—';

  @override
  String get lkPilihTanggal => 'Pilih tanggal';

  @override
  String get lkHapusTanggal => 'Kosongkan tanggal';

  @override
  String get lkKondisiLingkungan => 'Environment Condition';

  @override
  String get lkWaktu => 'Time';

  @override
  String get lkSuhu => 'Temperature';

  @override
  String get lkKelembaban => 'Humidity';

  @override
  String get lkTekanan => 'Pressure';

  @override
  String get lkAwal => 'First';

  @override
  String get lkAkhir => 'End';

  @override
  String get lkGalatFotoTerlaluBesar =>
      'Foto terlalu besar untuk HP ini, coba foto ulang.';

  @override
  String get lkPindaiGagalFoto => 'Foto tidak bisa dibaca. Coba jepret ulang.';

  @override
  String get lkPindaiTanpaGeometri =>
      'Koordinat sel lembar ini belum ada di server.';

  @override
  String get lkPindaiMarkerHilang =>
      'Empat penanda sudut tidak ketemu. Pastikan seluruh lembar masuk frame dan cukup terang.';

  @override
  String get lkPindaiTerlaluMiring =>
      'Fotonya terlalu miring. Jepret lebih tegak lurus di atas lembar.';

  @override
  String get lkFotoTabel => 'Foto tabel ini';

  @override
  String get lkFotoTabelGagal => 'Foto tidak bisa dibaca. Coba jepret ulang.';

  @override
  String get lkFotoTabelTanpaJangkar =>
      'Nggak ada angka yang bisa dipastikan tempatnya. Pastikan kolom nilai standar (kiri) dan kepala kolom Repeat (nomor 1..5, atau X1 / Repeat 1) ikut kefoto — semuanya, jangan ada yang kepotong. Kolomnya tetap bisa diketik manual.';

  @override
  String get lkTabelBelumDisimpan =>
      'Angka di tabel ini tercatat di lembar, tapi BELUM dikirim ke server — belum ada kolom yang menampungnya. Kertasnya jangan dibuang.';

  @override
  String get lkMatriksFotoTanpaJangkar =>
      'Nggak ada angka yang bisa dipastikan tempatnya. Pastikan kolom nama besaran di kiri (Temp. Disk 1, Indikator Pressure, …) dan kepala kolom titik waktu di atas ikut kefoto — semuanya, jangan ada yang kepotong. Baris yang namanya nggak kebaca nggak pernah keisi.';

  @override
  String get lkGridFotoTanpaJangkar =>
      'Nggak ada angka yang bisa dipastikan tempatnya. Pastikan kolom No. (nomor termokopel, di kiri) dan kepala kolom pengulangan di atas ikut kefoto — semuanya, jangan ada yang kepotong. Baris yang nomornya belum diketik nggak pernah keisi dari foto.';

  @override
  String lkGridFotoNomorKembar(String nomor) {
    return 'Set point ini nggak bisa difoto: nomor termokopel $nomor kepakai di lebih dari satu baris, jadi angkanya nggak bisa dipastikan masuk baris yang mana. Betulin dulu nomor kembarnya.';
  }

  @override
  String lkFotoTabelKolomHilang(String kolom) {
    return 'Label kolom $kolom nggak kebaca di foto, jadi nggak ada yang diisi — kalau dipaksa, angkanya bisa mendarat di kolom sebelah tanpa ketahuan. Jepret ulang dengan baris satuan di kepala tabel ikut masuk frame.';
  }

  @override
  String lkFotoTabelBarisKembar(String baris) {
    return 'Tabel lembar ini nggak bisa difoto: baris $baris kepakai lebih dari sekali sebagai penanda baris, jadi angkanya nggak bisa dipastikan masuk baris yang mana. Ini bentuk lembarnya, bukan fotonya — jepret ulang nggak nolong. Isi manual aja.';
  }

  @override
  String get lkFotoTabelKosong =>
      'Tabelnya kebaca, tapi kotak isiannya masih kosong — nggak ada angka tulisan tangan yang ketemu di dalamnya. Isi dulu kertasnya, baru difoto.';

  @override
  String get lkFotoTabelTanpaJangkarKeBawah =>
      'Nggak ada angka yang bisa dipastikan tempatnya. Pastikan kolom Repeat (kiri) dan kepala kolom larutan (baris paling atas) ikut kefoto — tanpa itu angkanya nggak bisa ditaruh dengan aman. Kolomnya tetap bisa diketik manual.';

  @override
  String lkFotoTabelTerisi(int terisi) {
    return '$terisi sel keisi dari foto. Semuanya ditandai perlu dicek — cocokin sama kertasnya.';
  }

  @override
  String lkFotoTabelSebagian(int terisi, int terbuang) {
    return '$terisi sel keisi, $terbuang angka dilewat karena tempatnya nggak bisa dipastikan. Yang kosong ketik manual.';
  }

  @override
  String lkFotoTabelError(String pesan) {
    return 'Foto tabel gagal: $pesan';
  }

  @override
  String lkPindaiTemplateGagal(String pesan) {
    return 'Bentuk lembar buat pindai gagal diambil: $pesan';
  }

  @override
  String get lkPindaiTemplateMemuat => 'Menyiapkan pindai…';

  @override
  String get lkPindaiQrHilang =>
      'Kode QR versi lembar nggak kebaca. Formulir lama tanpa QR nggak bisa dipindai — cetak ulang lembarnya, atau ketik manual.';

  @override
  String get lkPindaiQrLembarLain =>
      'QR yang kebaca punya lembar/versi lain. Foto ulang nggak nolong — pastikan lembarnya yang bener.';

  @override
  String get lkPindaiBuram =>
      'Fotonya buram. Tahan HP lebih diam, lalu foto ulang.';

  @override
  String get lkPindaiGelap =>
      'Terlalu gelap. Cari cahaya yang lebih terang, lalu foto ulang.';

  @override
  String get lkPindaiSilau =>
      'Terlalu terang sampai angkanya pudar. Kurangi cahaya langsung, lalu foto ulang.';

  @override
  String get lkPindaiPantulan =>
      'Ada pantulan cahaya di lembar. Geser sedikit posisinya, lalu foto ulang.';

  @override
  String get lkPindaiKejauhan =>
      'Fotonya kejauhan — angkanya kekecilan buat dibaca. Dekatkan HP, lalu foto ulang.';

  @override
  String lkPindaiTerpakai(int terisi) {
    return '$terisi sel keisi dari hasil pindai. Sel yang udah ada isinya nggak ditimpa.';
  }

  @override
  String lkPindaiBugAplikasi(String pesan) {
    return 'Pindai ditolak server: $pesan Ini kesalahan aplikasi, bukan fotonya — laporkan ke tim, dan ketik manual dulu.';
  }

  @override
  String get lkRepeat => 'Repeat';

  @override
  String get lkUsageCheckKosong => 'Belum ada standar acuan di master data.';

  @override
  String get lkUsageCheckKeterangan => 'Keterangan';

  @override
  String get lkStandarPerTitik => 'Standar titik';

  @override
  String get lkStandarKadaluarsa => 'sertifikat kadaluarsa';

  @override
  String lkStandarTitikDipakai(String label, String standar) {
    return 'Titik $label — $standar';
  }

  @override
  String get lkStandarTitikGanti => 'Ganti';

  @override
  String lkStandarSemuaTitikDipakai(String standar) {
    return 'Semua titik — $standar';
  }

  @override
  String get lkStandarTitikTercetak => 'Sesuai lembar kerja';

  @override
  String antreanSemuaPt(int jumlah) {
    return 'Semua PT ($jumlah)';
  }

  @override
  String get kirimLewatJudul => 'Kirim lewat';

  @override
  String get kirimLewatEmail => 'Email';

  @override
  String get kirimLewatWa => 'WhatsApp';

  @override
  String get waKeLabel => 'Nomor WhatsApp';

  @override
  String get waKeHint => '08123456789';

  @override
  String get waKeKosong => 'Isi minimal satu nomor WhatsApp.';

  @override
  String get waNomorSalah => 'Ada nomor yang formatnya nggak kebaca.';

  @override
  String get waKirim => 'Buka WhatsApp';

  @override
  String get waTercatat => 'Pengiriman tercatat di riwayat.';

  @override
  String get waTakBisaDibuka => 'WhatsApp nggak bisa dibuka di perangkat ini.';

  @override
  String get waKetPdf =>
      'WhatsApp nggak bisa dititipin lampiran, jadi yang dikirim tautan unduh PDF-nya langsung.';

  @override
  String get waKetExcel =>
      'Yang dikirim tautan unduh berkas Excel-nya langsung.';

  @override
  String get waKetTautan =>
      'Yang dikirim tautan halaman verifikasi — pelanggan lihat sertifikatnya di situ dan bisa unduh sendiri.';

  @override
  String get tolakJudul => 'Kembalikan ke teknisi';

  @override
  String get tolakPetunjuk =>
      'Pilih apa yang perlu dibetulin. Kolom yang kamu tandai bakal kesorot di lembar kerja teknisi, jadi dia nggak perlu nyari sendiri.';

  @override
  String get tolakDariPemeriksaan => 'Dari hasil pemeriksaan';

  @override
  String get tolakAlasanUmum => 'Alasan lain';

  @override
  String get tolakAlasanSerial => 'Serial number nggak cocok';

  @override
  String get tolakAlasanIdentitas => 'Identitas alat nggak lengkap';

  @override
  String get tolakAlasanPemilik => 'Data pemilik salah';

  @override
  String get tolakAlasanEnv => 'Env. Condition belum lengkap';

  @override
  String get tolakAlasanThermohygro => 'Thermohygro belum dipilih';

  @override
  String get tolakAlasanPembacaan => 'Pembacaan meragukan, ulangi';

  @override
  String get tolakAlasanUsageCheck => 'Usage Check belum dicentang';

  @override
  String get tolakCatatanTambahan => 'Catatan tambahan (opsional)';

  @override
  String get tolakCatatanHint => 'Jelasin kenapa, biar nggak keulang lagi.';

  @override
  String get tolakPratinjau => 'Yang bakal diterima teknisi';

  @override
  String get tolakKirim => 'Kembalikan ke teknisi';

  @override
  String get lkPerluDibetulin => 'Diminta admin dibetulin';

  @override
  String get lkBannerRevisiTanpaKolom =>
      'Admin ngembaliin lembar kerja ini. Baca catatannya di bawah.';

  @override
  String get lkCatatanAdmin => 'CATATAN ADMIN';

  @override
  String lkRevisiJumlahKolom(int jumlah) {
    return '$jumlah kolom ditandai perlu dibetulin.';
  }

  @override
  String get lkBannerRevisi =>
      'Admin ngembaliin lembar kerja ini. Kolom yang ditandai di bawah yang perlu dibetulin.';

  @override
  String get lkStandarBelumTerdaftar => 'belum terdaftar di master standar';

  @override
  String antreanMasukBaru(int jumlah) {
    String _temp0 = intl.Intl.pluralLogic(
      jumlah,
      locale: localeName,
      other: '$jumlah lembar kerja baru masuk antrean approval',
      one: '1 lembar kerja baru masuk antrean approval',
    );
    return '$_temp0';
  }

  @override
  String get lkThermohygroKosong => 'Belum ada unit thermohygro terdaftar.';

  @override
  String lkHalamanKe(int nomor, int dari) {
    return 'Halaman $nomor dari $dari';
  }

  @override
  String get lkHalamanLanjut => 'Lanjut ke halaman berikutnya';

  @override
  String get lkHalamanKembali => 'Kembali';

  @override
  String get lkPilih => 'Pilih';

  @override
  String get lkKirim => 'Kirim ke admin';

  @override
  String get lkSimpanDraft => 'Simpan sebagai draft';

  @override
  String get lkBerhasilKirim => 'Lembar kerja terkirim ke admin.';

  @override
  String get lkBerhasilDraft => 'Tersimpan sebagai draft.';

  @override
  String lkGagalKirim(String pesan) {
    return 'Gagal menyimpan: $pesan';
  }

  @override
  String get sesiBerakhirMasukLagi => 'Sesi berakhir, silakan masuk lagi.';

  @override
  String get lkSemuaOpsional =>
      'Kolom yang belum bisa diisi di lapangan boleh dikosongin — lembar kerjanya tetap bisa dikirim.';

  @override
  String get lkBagianBelumBisaDiisi => 'BELUM BISA DIISI';

  @override
  String get pindaiReviewJudul => 'Cek Hasil Pindai';

  @override
  String pindaiRingkasan(int total, int kuning, int merah, int kosong) {
    return '$total sel dibaca · $kuning perlu dicek · $merah nggak kebaca · $kosong kosong';
  }

  @override
  String get pindaiCatatanKuning =>
      'Tulisan tangan nggak pernah ditandai aman otomatis — jadi wajar kalau hampir semuanya perlu dicek. Cocokin angkanya sama potongan foto di sebelahnya.';

  @override
  String get pindaiPakaiAngka => 'Pakai angka ini';

  @override
  String get pindaiDitahanServer =>
      'Masih ada sel yang nggak kebaca. Betulin dulu, atau ketik manual di lembar kerjanya.';

  @override
  String pindaiRepeat(int nomor) {
    return 'Repeat $nomor';
  }

  @override
  String pindaiTerbaca(String teks) {
    return 'Terbaca: $teks';
  }

  @override
  String pindaiNormalisasi(String catatan) {
    return 'Dibetulkan server: $catatan';
  }

  @override
  String pindaiKoreksiGagal(String pesan) {
    return 'Angkanya kepakai, tapi catatan koreksinya gagal dikirim: $pesan';
  }

  @override
  String get pindaiAlasanMeluber =>
      'tulisannya keluar dari kotak, bisa jadi kebaca dari kolom sebelah';

  @override
  String get pindaiAlasanLuarRentang =>
      'angkanya di luar rentang wajar titik ini';

  @override
  String get pindaiAlasanMagnitudo =>
      'angkanya jauh dari nilai standar titik ini';

  @override
  String get pindaiAlasanKoreksiKarakter => 'ada huruf yang ditebak jadi angka';

  @override
  String get pindaiAlasanDesimalBanyak =>
      'desimalnya lebih banyak dari resolusi alat';

  @override
  String get pindaiAlasanBukanKelipatan =>
      'angkanya nggak mungkin keluar dari alat dengan resolusi ini';

  @override
  String get pindaiAlasanJauhDariRepeat =>
      'angkanya jauh beda dari Repeat lain di baris ini';

  @override
  String get pindaiAlasanSebarTakDiuji =>
      'Repeat yang kebaca terlalu sedikit buat dibandingin';

  @override
  String get pindaiAlasanBanyakSubstitusi =>
      'terlalu banyak huruf yang harus ditebak';

  @override
  String get pindaiAlasanKarakterAsing => 'ada karakter yang bukan angka';

  @override
  String get pindaiAlasanBentukTakWajar => 'bentuk angkanya nggak masuk akal';

  @override
  String get pindaiAlasanDigitBanyak => 'digitnya kebanyakan buat kolom ini';

  @override
  String get pindaiAlasanPemisahTakWajar => 'letak koma/titiknya nggak wajar';

  @override
  String get pindaiAlasanDesimalAmbigu =>
      'nggak jelas titik itu koma desimal atau pemisah ribuan';

  @override
  String get pindaiAlasanMinusTengah => 'ada tanda minus di tengah angka';

  @override
  String get pindaiAlasanMinusTakBoleh =>
      'kolom ini nggak boleh bernilai negatif';

  @override
  String lkRepeatMenyimpang(String titik) {
    return 'Di titik $titik ada satu pembacaan yang jauh beda dari Repeat lainnya — cek lagi, kemungkinan ada digit yang ketuker waktu ngetik. Satu angka begini bisa bikin ketidakpastian di sertifikat meleset ratusan kali lipat.';
  }

  @override
  String lkPenentuAngkaKosong(String field) {
    return '$field belum dipilih. Tanpa itu server nggak bisa ngitung satu titik pun — semua baris pulang belum dihitung. Tetap kirim?';
  }

  @override
  String get lkPindaiBelumDiukur =>
      'Lembar ini belum punya berkas ukuran kotaknya, jadi pindainya belum bisa dipakai. Isi manual seperti biasa.';

  @override
  String get lkPindaiBelumDiverifikasi =>
      'Lembar cetaknya belum pernah diadu ke foto nyata, jadi pindainya masih ditahan. Isi manual seperti biasa.';

  @override
  String lkPindaiKurangKotak(int jumlah) {
    return 'Ada $jumlah kotak yang belum punya koordinat, jadi pindainya ditahan supaya nggak ada angka yang mendarat di kotak sebelah.';
  }

  @override
  String get lkPindaiLembar => 'Pindai lembar kerja';

  @override
  String lkPindaiBelumSiap(String alasan) {
    return 'Belum bisa dipindai: $alasan';
  }

  @override
  String get lkPratinjauJudul => 'HASIL HITUNG SEMENTARA';

  @override
  String get lkPratinjauCatatan =>
      'Dihitung server dari isian yang sekarang, bukan di HP. Angkanya bisa berubah kalau baris lain ikut diisi.';

  @override
  String get lkPratinjauGagalBasi =>
      'Pratinjau terakhir gagal — angka di bawah belum menyertakan perubahan terbaru.';

  @override
  String get lkPratinjauKolomTitik => 'Titik';

  @override
  String get lkPratinjauKolomRata => 'Rata-rata';

  @override
  String get lkPratinjauKolomKoreksi => 'Koreksi';

  @override
  String get lkPratinjauKolomU95 => 'U95';

  @override
  String get lkPratinjauBelumDihitung => 'BELUM BISA DIHITUNG';

  @override
  String lkPratinjauTitikKe(int nomor) {
    return 'Titik ke-$nomor';
  }

  @override
  String get lkKeluarTanpaSimpan => 'Keluar tanpa menyimpan?';

  @override
  String get lkKeluarTanpaSimpanBody => 'Yang udah kamu ketik bakal ilang.';

  @override
  String get lkKeluarBatal => 'Lanjut isi';

  @override
  String get lkKeluarLanjut => 'Keluar';

  @override
  String lkSuhuDiLuarRentang(String min, String max) {
    return 'Di luar rentang ruangan ini ($min–$max).';
  }

  @override
  String get navFolderManager => 'Folder';

  @override
  String get folderTitle => 'Folder Manager';

  @override
  String get folderEmptyTitle => 'Belum ada folder';

  @override
  String get folderEmptyBody =>
      'Folder kebentuk otomatis per PT seiring sertifikat terbit.';

  @override
  String get folderLoadFailed => 'Gagal memuat folder.';

  @override
  String get folderRetry => 'Coba lagi';

  @override
  String get folderIsiKosong => 'Folder ini masih kosong.';

  @override
  String folderJumlahFolder(int jumlah) {
    return '$jumlah folder';
  }

  @override
  String folderJumlahFile(int jumlah) {
    return '$jumlah file';
  }

  @override
  String get folderOtomatis => 'Kebentuk otomatis';

  @override
  String get folderUnduh => 'Unduh';

  @override
  String get folderSertifikatBelumSiap => 'PDF sertifikatnya masih dibikin.';

  @override
  String get folderBukaBerkas => 'Buka berkas';

  @override
  String get folderBagikanBerkas => 'Bagikan sertifikat';

  @override
  String folderUnduhGagal(String pesan) {
    return 'Gagal mengunduh: $pesan';
  }

  @override
  String get notifTandaiSemua => 'Tandai semua dibaca';

  @override
  String get notifSemuaDibaca => 'Semua notifikasi ditandai udah dibaca.';

  @override
  String get notifKategoriJatuhTempo => 'Jatuh tempo';

  @override
  String get notifKategoriMenungguApproval => 'Nunggu approval';

  @override
  String get notifKategoriDisetujui => 'Disetujui';

  @override
  String get notifKategoriPerluRevisi => 'Perlu revisi';

  @override
  String get notifKategoriSertifikat => 'Sertifikat terbit';

  @override
  String get notifKategoriUmum => 'Info';

  @override
  String get phCalibCaraScan => 'Pindai langsung';

  @override
  String get phCalibCaraScanKeterangan =>
      'Arahkan kamera — angkanya muncul mengambang di layar';

  @override
  String get folderBuat => 'Folder baru';

  @override
  String get folderBuatJudul => 'Folder baru';

  @override
  String get folderNamaLabel => 'Nama folder';

  @override
  String get folderGantiNama => 'Ganti nama';

  @override
  String get folderGantiNamaJudul => 'Ganti nama folder';

  @override
  String get folderHapus => 'Hapus';

  @override
  String get folderHapusJudul => 'Hapus folder ini?';

  @override
  String folderHapusBody(String nama) {
    return '\"$nama\" bakal dibuang. Nggak bisa dibalikin.';
  }

  @override
  String get folderBatal => 'Batal';

  @override
  String get folderSimpan => 'Simpan';

  @override
  String get folderHapusLanjut => 'Hapus';

  @override
  String get folderSistemDikunci =>
      'Kebentuk otomatis — namanya ngikut PT/tahun, nggak bisa diubah.';

  @override
  String get folderNamaKosong => 'Isi nama foldernya dulu.';

  @override
  String get antreanTitle => 'Antrean Approval';

  @override
  String get antreanKosong => 'Nggak ada yang nunggu disetujui';

  @override
  String get antreanKosongBody =>
      'Lembar kerja yang dikirim teknisi bakal muncul di sini.';

  @override
  String get antreanGagal => 'Gagal memuat antrean.';

  @override
  String antreanOleh(String nama) {
    return 'oleh $nama';
  }

  @override
  String get waktuHariIni => 'Hari ini';

  @override
  String get waktuKemarin => 'Kemarin';

  @override
  String get tanggalKosong => '—';

  @override
  String get waktuBaruSaja => 'Baru saja';

  @override
  String waktuMenitLalu(int menit) {
    return '$menit menit lalu';
  }

  @override
  String waktuJamLalu(int jam) {
    return '$jam jam lalu';
  }

  @override
  String waktuHariLalu(int hari) {
    return '$hari hari lalu';
  }

  @override
  String get drafTitle => 'Draf';

  @override
  String get drafSubjudul => 'Lembar kerja yang disimpen, belum dikirim';

  @override
  String get drafCariHint => 'Cari nama alat atau pelanggan';

  @override
  String drafGrupJumlah(int jumlah) {
    return '$jumlah draf';
  }

  @override
  String drafDisimpan(String waktu) {
    return 'Disimpan $waktu';
  }

  @override
  String get drafKosongJudul => 'Belum ada draf';

  @override
  String get drafKosongBody =>
      'Lembar kerja yang kamu simpen lewat SIMPAN DRAF nunggu di sini.';

  @override
  String get drafCariKosong => 'Nggak ada draf yang cocok.';

  @override
  String get drafGagal => 'Gagal memuat daftar draf.';

  @override
  String get perhitTitle => 'Lembar perhitungan';

  @override
  String get perhitIdentitasAlat => 'IDENTITAS ALAT';

  @override
  String get perhitIdentitasCustomer => 'IDENTITAS CUSTOMER';

  @override
  String get perhitKondisi => 'PERHITUNGAN KONDISI LINGKUNGAN';

  @override
  String get perhitHasil => 'DATA HASIL KALIBRASI';

  @override
  String get perhitNamaAlat => 'Nama Alat';

  @override
  String get perhitMerk => 'Merk';

  @override
  String get perhitType => 'Type';

  @override
  String get perhitNoSeri => 'No. Seri';

  @override
  String get perhitRentang => 'Rentang Ukur';

  @override
  String get perhitKapasitas => 'Kapasitas Max.';

  @override
  String get perhitResolusi => 'Resolusi Alat';

  @override
  String get perhitCustNama => 'Nama Customer';

  @override
  String get perhitCustAlamat => 'Alamat Customer';

  @override
  String get perhitTglTerima => 'Tanggal Terima';

  @override
  String get perhitTglKalibrasi => 'Tanggal Kalibrasi';

  @override
  String get perhitSuhuRuangan => 'Suhu Ruangan';

  @override
  String get perhitKelembaban => 'Kelembaban';

  @override
  String get perhitAwal => 'Awal';

  @override
  String get perhitAkhir => 'Akhir';

  @override
  String get perhitAverage => 'Average';

  @override
  String get perhitObserved => 'dibaca (sebelum koreksi suhu)';

  @override
  String get perhitIndexed => 'Indexed Value';

  @override
  String get perhitCorrection => 'Correction';

  @override
  String get perhitDelta => 'Δ';

  @override
  String get perhitU95Std => 'U95% Std TH';

  @override
  String get perhitU95Sertifikat => 'U95% Sertifikat';

  @override
  String get perhitThermohygro => 'Thermohygro Used';

  @override
  String get perhitThermohygroKosong =>
      'Belum dipilih — koreksi & U95% bakal tetap kosong sampai diisi.';

  @override
  String get perhitStandard => 'Standard';

  @override
  String get perhitRepeat => 'Repeat';

  @override
  String get perhitStdev => 'STDEV';

  @override
  String get perhitMaxStdev => 'MAX STDEV';

  @override
  String get perhitCorrectionCatatan =>
      'Di lembar ini Correction = Average − Standard. Di sertifikat tandanya kebalikan.';

  @override
  String get perhitStandardCatatan =>
      'Standard itu nilai buffer pada suhu larutan, bukan nilai nominal.';

  @override
  String get perhitGagal => 'Gagal memuat lembar perhitungan.';

  @override
  String get perhitPeriksa => 'Periksa';

  @override
  String get perhitSetujui => 'Setujui';

  @override
  String get perhitTolak => 'Tolak';

  @override
  String get perhitMemeriksa => 'Lagi ngitung ulang dari pembacaan mentah…';

  @override
  String get perhitTemuanJudul => 'Hasil pemeriksaan';

  @override
  String get perhitTemuanBersih => 'Nggak ada temuan. Aman disetujui.';

  @override
  String get perhitTingkatError => 'Nahan penerbitan';

  @override
  String get perhitTingkatPeringatan => 'Butuh konfirmasi';

  @override
  String get perhitTingkatInfo => 'Info';

  @override
  String get perhitApproveDiblokir =>
      'Ada temuan yang nahan penerbitan. Tombol setujui dimatiin.';

  @override
  String get perhitKonfirmasiJudul => 'Ada peringatan. Lanjut?';

  @override
  String get perhitKonfirmasiBody =>
      'Kalau tetap disetujui, sertifikatnya terbit pakai angka yang tersimpan.';

  @override
  String get perhitKonfirmasiBatal => 'Periksa lagi';

  @override
  String get perhitKonfirmasiLanjut => 'Tetap setujui';

  @override
  String get perhitTolakJudul => 'Kembalikan buat direvisi';

  @override
  String get perhitTolakLabel => 'Apa yang harus dibenerin?';

  @override
  String get perhitTolakKosong =>
      'Tulis dulu apa yang harus dibenerin teknisi.';

  @override
  String get perhitTolakKirim => 'Kembalikan';

  @override
  String get perhitDisetujui => 'Disetujui. Sertifikatnya lagi dibikin.';

  @override
  String get perhitDitolak => 'Dikembalikan ke teknisi.';

  @override
  String get perhitKolomAdmin => 'KOLOM ADMINISTRATIF';

  @override
  String get perhitNomorOrder => 'Order Number';

  @override
  String get perhitPilihThermohygro => 'Thermohygro used';

  @override
  String get perhitSimpanAdmin => 'Simpan';

  @override
  String get perhitAdminTersimpan => 'Kolom administratif tersimpan.';

  @override
  String get sertPratinjau => 'Pratinjau sertifikat';

  @override
  String get sertHasilJudul => 'Tabel Hasil Kalibrasi';

  @override
  String get sertKolStandard => 'Standard Value';

  @override
  String get sertKolUut => 'Unit Under Test';

  @override
  String get sertKolCorrection => 'Correction';

  @override
  String get sertKolU95 => 'U95%, k=2';

  @override
  String get sertU95Baris => 'Uncertainty U95% = ±';

  @override
  String sertFaktorCakupan(String k) {
    return 'Faktor cakupan (k) = $k, tingkat kepercayaan 95 %';
  }

  @override
  String get sertKolRemark => 'Remark';

  @override
  String get sertStandarJudul => 'Standar yang Digunakan';

  @override
  String get sertKolName => 'Name';

  @override
  String get sertKolMerk => 'Merk/Type';

  @override
  String get sertKolSerial => 'Serial Number';

  @override
  String get sertKolTraceable => 'Traceable to SI through';

  @override
  String get sertFooterTerbit => 'Tanggal terbit';

  @override
  String get sertFooterTtd => 'Penandatangan';

  @override
  String get sertFooterJabatan => 'Jabatan';

  @override
  String get sertFooterKode => 'Kode dokumen';

  @override
  String get sertUnduhPdf => 'PDF';

  @override
  String get sertUnduhExcel => 'EXCEL';

  @override
  String get sertLihatQr => 'QR CODE';

  @override
  String get sertBelumTerbit => 'File sertifikatnya belum siap.';

  @override
  String get sertGagalMuat => 'Gagal memuat sertifikat.';

  @override
  String sertUnduhGagal(String pesan) {
    return 'Gagal mengunduh: $pesan';
  }

  @override
  String get sertQrJudul => 'QR Sertifikat';

  @override
  String get sertQrBody => 'Scan buat buka halaman verifikasi sertifikat ini.';

  @override
  String get sertCorrectionCatatan =>
      'Di sertifikat Correction = Standard − Average — kebalikan dari lembar perhitungan.';

  @override
  String get importTitle => 'Import Excel';

  @override
  String get importPilihTipe => 'Mau import apa?';

  @override
  String get importTipeCustomers => 'Pelanggan / PT';

  @override
  String get importTipeStandards => 'Standar acuan';

  @override
  String get importTipeEquipments => 'Alat';

  @override
  String get importUrutanCatatan =>
      'Urutan import: pelanggan → standar → alat. Alat butuh PT-nya sudah ada duluan.';

  @override
  String get importPilihFile => 'Pilih file';

  @override
  String importFileTerpilih(String nama) {
    return 'File: $nama';
  }

  @override
  String get importUjiCoba => 'Uji coba';

  @override
  String get importTerapkan => 'Terapkan sekarang';

  @override
  String get importUlangi => 'Pilih file lain';

  @override
  String get importBelumAdaFile => 'Pilih file .xlsx dulu.';

  @override
  String get importSedangJalan => 'Lagi baca filenya…';

  @override
  String get importRingkasan => 'Ringkasan';

  @override
  String get importDibaca => 'dibaca';

  @override
  String get importDibuat => 'dibuat';

  @override
  String get importDiperbarui => 'diperbarui';

  @override
  String get importDilewati => 'dilewati';

  @override
  String get importUjiCobaCatatan =>
      'Uji coba — belum ada yang disimpan. Periksa barisnya di bawah, baru terapkan.';

  @override
  String get importSelesai => 'Import diterapkan.';

  @override
  String get importTanpaPerubahan =>
      'Nggak ada yang berubah — nggak perlu diterapkan.';

  @override
  String get importKolomDikenal => 'Kolom yang dikenali';

  @override
  String get importKolomDiabaikan => 'Kolom yang diabaikan';

  @override
  String importBarisKe(int nomor) {
    return 'Baris $nomor';
  }

  @override
  String importGagal(String pesan) {
    return 'Import gagal: $pesan';
  }

  @override
  String get lkKirimAdmin => 'Kirim';

  @override
  String get lkScanMemproses => 'AI lagi baca tabel…';

  @override
  String lkPengulanganRingkas(int n) {
    return '${n}x';
  }

  @override
  String get lkPengulanganTooltip => 'Jumlah kolom pengulangan';

  @override
  String lkPengulanganPilihan(int n) {
    return '$n kali pengulangan';
  }

  @override
  String get lkUbahPengulanganJudul => 'Ubah jumlah pengulangan?';

  @override
  String lkUbahPengulanganPesan(int n) {
    return 'Tabel hasil jadi $n kolom. Angka yang sudah diketik TETAP ADA. Kalau jumlahnya dikurangi, kolom ulangan yang disembunyikan tidak ikut dikirim (angkanya muncul lagi kalau ditambah kembali).';
  }

  @override
  String get lkUbahPengulanganLanjut => 'Ubah';

  @override
  String get lkPengulanganBatal => 'Batal';

  @override
  String lkSuhuWajib(String titik) {
    return 'Ada pembacaan tanpa suhu larutan di titik $titik. Suhunya wajib diisi — nilai acuannya digeser ikut suhu.';
  }

  @override
  String lkJamTidakTerbaca(String kolom) {
    return 'Kolom Time ke-$kolom bentuknya belum kebaca. Ketik angkanya aja — titik duanya muncul sendiri (mis. 0830 jadi 08:30). Kosongkan kalau titik waktu itu emang nggak diambil.';
  }

  @override
  String lkStandarBelumDicentang(String titik) {
    return 'Titik $titik udah diisi angkanya tapi standar acuannya belum dicentang — angkanya nggak bisa dihitung. Centang standarnya, atau kosongkan barisnya kalau alat ini emang nggak pakai titik itu.';
  }

  @override
  String lkSetPointKosong(String titik) {
    return 'Titik $titik udah diisi angkanya tapi kotak Setpoint-nya masih kosong atau nggak kebaca sebagai angka — SELURUH barisnya, termasuk kotak pembacaan yang udah diisi, nggak bakal ikut terkirim. Isi Setpoint-nya dulu, atau kosongkan barisnya kalau titik itu emang nggak dipakai.';
  }

  @override
  String lkPembacaanTakTerpulih(int jumlah) {
    return '$jumlah pembacaan tersimpan nggak ketemu barisnya di lembar ini dan nggak ikut dipulihkan. Cek tabelnya sebelum dikirim.';
  }

  @override
  String get lkSesiLamaGagalDimuat =>
      'Isian lembar ini yang sudah tersimpan belum berhasil dimuat. Yang tampil sekarang BELUM termasuk angka & catatan lama.';

  @override
  String get lkMuatUlangSesiLama => 'Muat ulang';

  @override
  String get lkTimpaSesiLamaJudul => 'Isian lama belum termuat';

  @override
  String get lkTimpaSesiLamaIsi =>
      'Menyimpan sekarang menimpa isian yang sudah tersimpan di server dengan isi layar ini — angka & catatan lama yang belum termuat bakal hilang. Muat ulang dulu.';

  @override
  String get lkSimpanTetap => 'Simpan tetap';

  @override
  String lkPembacaanJauhDariTitik(String titik) {
    return 'Pembacaan di titik $titik melesetnya lebih dari 10× dari nilai titiknya — cek satuannya, atau posisi komanya. Kalau angkanya emang segitu, pindah ke baris satuan yang benar dulu.';
  }

  @override
  String get detailTanpaVonis => 'TANPA VONIS';

  @override
  String get statusTanpaKeputusan => 'Tanpa PASS/FAIL';

  @override
  String get detailEditAdmin => 'Edit lembar';

  @override
  String get detailPerbaikiRevisi => 'Perbaiki lembar kerja';

  @override
  String get detailLanjutkanDraft => 'Lanjutkan draft';

  @override
  String get lkTitikAlternatifSatuan => 'Terkunci: alternatif satuan';

  @override
  String get lkTitikAlternatifSatuanBantuan =>
      'Baris ini alternatif satuan dari botol yang sama, jadi cuma salah satu yang diisi. Mau pakai satuan ini? Kosongkan dulu semua isian di baris satunya — baris ini kebuka sendiri.';

  @override
  String get lkResolusiKosong => 'Resolusi: ( )';

  @override
  String lkResolusiNilai(String nilai, String satuan) {
    return 'Resolusi: $nilai $satuan';
  }

  @override
  String get lkSlotTanpaLarutan => 'belum ada larutannya';

  @override
  String lkIsianTitikKebuang(int jumlah) {
    String _temp0 = intl.Intl.pluralLogic(
      jumlah,
      locale: localeName,
      other: '$jumlah titik tidak ada di lembar alat ini — isiannya dibuang',
    );
    return '$_temp0';
  }

  @override
  String get lkKonfirmasiJudul => 'Cek dulu angkanya sebelum dikirim';

  @override
  String get lkKonfirmasiCatatan =>
      'Rata-rata pembacaan After adjustment. Koreksi & ketidakpastian dihitung server sesudah ini dikirim.';

  @override
  String get lkKonfirmasiDariFoto =>
      'Sebagian angka di tabel ini terbaca dari foto; yang masih kuning belum kamu ubah. Dengan mengirim, kamu menyatakan sudah melihat semua angka dan cocok dengan yang tertera di alat.';

  @override
  String lkKonfirmasiGagalTandai(String pesan) {
    return 'Terkirim, tapi penandaan \"sudah dicek\" gagal: $pesan. Buka sesinya di Riwayat dan tekan \"Saya sudah cek angkanya\".';
  }

  @override
  String lkKonfirmasiBaris(int terisi, int total, String rata) {
    return '$terisi dari $total kotak · rata-rata $rata';
  }

  @override
  String get lkKonfirmasiBarisKosong => 'Belum diisi';

  @override
  String get lkKonfirmasiPeriksaLagi => 'Periksa lagi';

  @override
  String get lkKonfirmasiKirim => 'Kirim sekarang';

  @override
  String get lkPeringatanAngkaJudul => 'Angkanya kelihatan nggak wajar';

  @override
  String get lkPeringatanAngkaLanjut => 'Angkanya emang segitu — kirim';

  @override
  String get lkGantiSatuanJudul => 'Ganti satuan bakal ngosongin tabel';

  @override
  String lkGantiSatuanPesan(String dari, String ke) {
    return '$dari pakai larutan standar yang beda dari $ke, jadi baris tabelnya ikut ganti dan pembacaan yang udah diisi kehapus. Angka $dari nggak bisa dipakai sebagai $ke.';
  }

  @override
  String get lkGantiSatuanBatal => 'Batal';

  @override
  String get lkGantiSatuanLanjut => 'Ganti & kosongin';

  @override
  String get emailRiwayatBelumKeluar => 'Belum keluar';

  @override
  String emailKontakKosong(String pt) {
    return 'Email $pt belum diisi di data pelanggan. Isi lewat panel admin → Pelanggan, biar nanti tinggal pilih.';
  }

  @override
  String emailKontakKosongWa(String pt) {
    return 'Nomor WhatsApp $pt belum diisi di data pelanggan. Isi lewat panel admin → Pelanggan, biar nanti tinggal pilih.';
  }

  @override
  String get dashLiveWorkspace => 'Ruang kerja aktif';

  @override
  String dashGreetingName(String name) {
    return 'Halo, $name';
  }

  @override
  String dashActiveTasks(int count) {
    return '$count tugas aktif';
  }

  @override
  String get dashSpin3d => 'Geser bendanya buat muter';

  @override
  String get onbSkip => 'Lewati';

  @override
  String get onbNext => 'Lanjut';

  @override
  String get onbEnter => 'Masuk workspace';

  @override
  String get onbStep1Title => 'Semua alat, satu tempat.';

  @override
  String get onbStep1Body =>
      'Pilih alat, mulai kalibrasi, dan lihat statusnya tanpa nunggu laporan orang lain.';

  @override
  String get onbStep2Title => 'Lembar kerja tinggal difoto.';

  @override
  String get onbStep2Body =>
      'Angka di kertas kebaca langsung dari kamera. Nggak ada ketik ulang, dan fotonya nggak keluar dari HP kamu.';

  @override
  String get onbStep3Title => 'Sertifikat terbit lebih cepat.';

  @override
  String get onbStep3Body =>
      'Kirim ke admin begitu datanya lengkap. Approval dan penerbitan jalan di app yang sama.';

  @override
  String get profSwipeHint => 'Geser buat bagian berikutnya';

  @override
  String get profSectionWorkspace => 'RUANG KERJA';

  @override
  String get profSectionSystem => 'SISTEM';

  @override
  String get profSectionAccount => 'AKUN';

  @override
  String get profPreferensiSub => 'Atur cara perangkat ini kerja buat kamu.';

  @override
  String get profAdminMenuSub => 'Kelola data inti lab.';

  @override
  String get profLabSettings => 'Pengaturan lab';

  @override
  String get profLabSettingsSub => 'Metode, ruangan, dan rumus kerja.';

  @override
  String get profSecuritySub => 'Status perangkat dan akses akun.';

  @override
  String profSectionOf(int current, int total) {
    return 'Bagian $current dari $total';
  }

  @override
  String get profChangePhoto => 'Ganti foto profil';

  @override
  String get profChangePhotoSub => 'Diambil dari galeri atau kamera kamu';

  @override
  String get profTechnicianCode => 'Kode teknisi';

  @override
  String get profTechnicianCodeSub =>
      'Kecetak di sertifikat yang kamu tanda tangani';

  @override
  String get acHitung => 'Hitung';

  @override
  String get acSimpanKirim => 'Simpan & Kirim';

  @override
  String get acHasilOlahData => 'Hasil Olah Data';

  @override
  String get acCatatan => 'Catatan:';

  @override
  String get acSetPointWajib => 'Set Point wajib diisi.';

  @override
  String get acPilihAlatDulu =>
      'Pilih Alat (Equipment) dulu sebelum menyimpan.';

  @override
  String get acIsiMinimalSatuBlok =>
      'Isi minimal satu blok: data Suhu (disk/indikator) atau Tekanan.';

  @override
  String get acSesiLoginHabis => 'Sesi login habis, masuk lagi.';

  @override
  String get acTerkirimKeAdmin => 'Sesi Autoklaf terkirim ke admin.';

  @override
  String acGagalMenyimpan(String pesan) {
    return 'Gagal menyimpan: $pesan';
  }

  @override
  String acGagalMenghitung(String pesan) {
    return 'Gagal menghitung: $pesan';
  }

  @override
  String acGagalMuatAlat(String pesan) {
    return 'Gagal muat daftar alat: $pesan';
  }

  @override
  String get acDiLuarKertas => 'Di luar kertas — unduhan Pressure Disk Logger';

  @override
  String get acPetunjukDiskLogger =>
      'Angkanya diunduh dari disk logger, bukan ditulis di lapangan. Boleh dikosongin: lembarnya tetap kekirim, olah data tekanannya nunggu angka ini lengkap.';

  @override
  String get acNamaOtomatis => 'Name: (otomatis dari akun teknisi)';

  @override
  String get acPetunjukPilihAlat => 'pilih alat';

  @override
  String get lkAlatBaru => 'Alat baru';

  @override
  String get lkAlatKosongAjakan =>
      'Belum ada alat untuk lembar ini. Daftarkan alatnya dulu — jenis & kategorinya sudah terisi.';

  @override
  String lkAlatBaruTersimpan(String nama) {
    return 'Alat \"$nama\" tersimpan dan langsung dipakai di lembar ini.';
  }

  @override
  String get dinamisPerluDiperiksa => 'Perlu diperiksa';

  @override
  String dinamisPerluDiperiksaKeyakinan(int persen) {
    return 'Perlu diperiksa — keyakinan $persen%';
  }

  @override
  String dinamisPerluDiperiksaJumlah(int count) {
    return '$count nilai perlu diperiksa sebelum disimpan';
  }

  @override
  String get dinamisTercetak => 'Tercetak';

  @override
  String get dinamisBelumTerbaca => 'Belum terbaca';

  @override
  String get dinamisTanpaLabel => 'Tanpa label';

  @override
  String get dinamisTanpaJudulKolom => 'Kolom';

  @override
  String get dinamisLihatAsal => 'Lihat asalnya di foto';

  @override
  String get dokBacaJudul => 'Baca lembar kerja';

  @override
  String get dokBacaAjakan =>
      'Foto lembar kerjanya. Bentuk formnya ngikutin isi lembar — nggak perlu template.';

  @override
  String get dokBacaTombolFoto => 'Foto lembar';

  @override
  String get dokBacaSedang => 'Lagi membaca lembarnya…';

  @override
  String get dokBacaUlangFoto => 'Foto ulang';

  @override
  String get dokBacaMulaiLagi => 'Mulai lagi';

  @override
  String get dokBacaNamaAlatLabel => 'Nama alat (opsional)';

  @override
  String get dokBacaNamaAlatBantuan =>
      'Cuma petunjuk buat AI. Kalau isi lembarnya beda, yang dipakai lembarnya.';

  @override
  String get dokSimpanTombol => 'Simpan koreksi';

  @override
  String get dokSimpanSedang => 'Menyimpan…';

  @override
  String dokSimpanBerhasil(int jumlah) {
    return '$jumlah koreksi tersimpan';
  }

  @override
  String get dokSimpanBelumAda => 'Belum ada yang dikoreksi';

  @override
  String get dokReviewTakBisaDitunjuk =>
      'Asal nilai ini nggak bisa ditunjuk di foto';

  @override
  String get dokReviewKetukUntukSorot =>
      'Ketuk nilainya buat lihat asalnya di foto';

  @override
  String fotoReviewJudul(int jumlah) {
    return 'Periksa $jumlah angka';
  }

  @override
  String get fotoReviewPengantar =>
      'Angka di bawah dibaca dari foto, belum masuk lembar. Adu tiap angka ke potongan gambarnya, betulkan yang meleset, baru tekan Masukkan. Tulisan tangan tidak pernah dianggap pasti — sekalipun persentasenya tinggi.';

  @override
  String get fotoReviewMasukkan => 'Masukkan ke lembar';

  @override
  String get fotoReviewKetikSendiri =>
      'Ketik sendiri — bacaannya tidak bisa dipercaya';

  @override
  String fotoReviewKeyakinan(int persen) {
    return 'Keyakinan $persen%';
  }

  @override
  String get fotoReviewKeyakinanTakAda => 'Keyakinan tidak dilaporkan';

  @override
  String fotoReviewMasihKosong(int jumlah) {
    return '$jumlah sel masih kosong dan wajib diisi.';
  }

  @override
  String get skemaDinamisJudul => 'Lembar tidak dikenal';

  @override
  String get skemaDinamisPengantar =>
      'Lembar ini belum punya bentuk baku di aplikasi, jadi isinya dibaca langsung dari foto. Periksa tiap isian sebelum disimpan — tidak ada satu pun yang dianggap pasti.';

  @override
  String get skemaDinamisTanpaSatuan => 'tanpa satuan';

  @override
  String skemaDinamisTabel(int nomor) {
    return 'Tabel $nomor';
  }

  @override
  String get skemaDinamisSimpan => 'Simpan hasil bacaan';

  @override
  String skemaDinamisMasihKosong(int jumlah) {
    return '$jumlah isian bervonis merah masih kosong dan wajib diisi.';
  }

  @override
  String get skemaDinamisKosong =>
      'Tidak ada isian maupun tabel yang terbaca dari foto ini. Coba jepret ulang dengan seluruh lembar masuk frame.';

  @override
  String get petaKolomJudul => 'Kolom mana artinya apa';

  @override
  String get petaKolomPengantar =>
      'Aplikasi bisa lihat kertasnya punya berapa kolom, tapi tidak bisa tahu kolom mana nilai acuan dan mana pembacaan alat. Kamu yang menentukan. Salah tunjuk bikin koreksi di sertifikat kebalik tandanya, dengan angka yang tetap kelihatan wajar.';

  @override
  String get petaKolomAbaikan => 'Abaikan';

  @override
  String get petaKolomNilaiAcuan => 'Nilai acuan';

  @override
  String get petaKolomPembacaan => 'Pembacaan';

  @override
  String get petaKolomSatuan => 'Satuan';

  @override
  String get petaKolomSatuanBantu =>
      'Diketik, bukan dibaca dari kertas — satuan yang salah mengubah arti seluruh angkanya.';

  @override
  String get petaKolomSatuanWajib => 'Satuannya belum diisi.';

  @override
  String petaKolomKolomKe(int nomor) {
    return 'Kolom $nomor';
  }

  @override
  String petaKolomContoh(String nilai) {
    return 'contoh isi: $nilai';
  }

  @override
  String get petaKolomTanpaAcuan =>
      'Belum ada kolom yang ditunjuk sebagai nilai acuan.';

  @override
  String get petaKolomAcuanDobel =>
      'Dua kolom ditunjuk jadi nilai acuan. Satu titik ukur cuma punya satu.';

  @override
  String petaKolomPembacaanKurang(int jumlah) {
    return 'Butuh minimal $jumlah kolom pembacaan — sebaran tidak bisa dihitung dari satu angka.';
  }

  @override
  String petaKolomRingkas(int jumlah) {
    return '$jumlah titik ukur akan diisi ke form.';
  }

  @override
  String petaKolomDilewat(int jumlah) {
    return '$jumlah baris dilewat karena nilai acuannya kosong.';
  }

  @override
  String get petaKolomTerapkan => 'Isi titik ukur';

  @override
  String get calibBacaFoto => 'Baca dari foto lembar';

  @override
  String get calibBacaFotoGagal =>
      'Fotonya tidak bisa dibaca. Coba jepret ulang dengan seluruh lembar masuk frame.';

  @override
  String get calibBacaFotoTanpaTabel =>
      'Tidak ada tabel yang terbaca dari foto ini. Titik ukur diambil dari tabel di kertasnya, jadi pastikan tabelnya ikut kefoto.';

  @override
  String calibBacaFotoSelesai(int jumlah) {
    return '$jumlah titik ukur diisi dari foto. Periksa angkanya sebelum kirim.';
  }

  @override
  String get pilihTabelJudul => 'Pakai tabel yang mana?';

  @override
  String get pilihTabelPengantar =>
      'Foto ini punya lebih dari satu tabel. Pilih yang berisi titik ukur — bukan tabel identitas alat.';

  @override
  String get equipPelangganTidakKetemu => 'Nggak ada di daftar pelanggan lab?';

  @override
  String get equipPelangganDaftarBaru => 'Daftarkan PT baru';

  @override
  String get pelangganBaruJudul => 'PT baru';

  @override
  String get pelangganBaruPengantar =>
      'Cari di direktori perusahaan, atau ketik nama & alamatnya sendiri. Yang tersimpan di sini langsung kepakai — nggak nunggu admin.';

  @override
  String get pelangganBaruNama => 'Nama PT';

  @override
  String get pelangganBaruAlamat => 'Alamat';

  @override
  String get pelangganBaruAlamatBantu => 'Tercetak di blok OWNER sertifikat.';

  @override
  String get pelangganBaruCariDirektori => 'Cari di direktori';

  @override
  String get pelangganBaruDirektoriJudul => 'Hasil direktori';

  @override
  String get pelangganBaruDirektoriKosong =>
      'Nggak ada perusahaan yang cocok di direktori. Ketik nama & alamatnya manual.';

  @override
  String get pelangganBaruDirektoriCatatan =>
      'Direktori memuat perusahaan sebagaimana dia muncul di peta, bukan sebagaimana tertulis di akta. Adu dulu ke surat pesanan pelanggan sebelum disimpan.';

  @override
  String get pelangganBaruDaftarkan => 'Daftarkan';

  @override
  String get pelangganBaruNamaWajib => 'Nama PT wajib diisi.';

  @override
  String get pelangganBaruMiripJudul =>
      'Sudah ada di daftar — maksudmu yang ini?';

  @override
  String get pelangganBaruMiripPilih => 'Ketuk salah satu buat memakainya.';

  @override
  String get pelangganBaruTetapBuat => 'Perusahaan lain — tetap daftarkan';

  @override
  String get pelangganBaruGagal => 'Gagal mendaftarkan pelanggan.';

  @override
  String get pelangganBaruDirektoriTiadaLab =>
      'Direktori perusahaan nggak tersedia di lab ini. Ketik nama & alamatnya di bawah.';

  @override
  String get pelangganBaruDirektoriMati =>
      'Direktori lagi nggak bisa diakses. Ketik nama & alamatnya di bawah, atau coba lagi nanti.';

  @override
  String get equipPelangganDariSimpanan =>
      'Lagi offline — ini salinan yang tersimpan di HP. Pelanggan yang baru didaftarkan bisa saja belum ada.';

  @override
  String get statusMenungguPengesahan => 'Menunggu pengesahan';

  @override
  String get aksiLainnya => 'Aksi lainnya';

  @override
  String standarSampai(String tanggal) {
    return 's.d. $tanggal';
  }

  @override
  String standarHabisHari(int hari) {
    return 'habis $hari hari lagi';
  }

  @override
  String get ttdPratinjauCetak => 'Pratinjau di sertifikat';

  @override
  String get ttdPratinjauGaris =>
      'Nama & jabatan penandatangan tercetak di sini';

  @override
  String get pelacakanJudul => 'Pelacakan paket';

  @override
  String get pelacakanCari => 'Cari nomor order atau pelanggan';

  @override
  String get pelacakanCumaTerlambat => 'Hanya yang terlambat';

  @override
  String get pelacakanKosong => 'Belum ada paket untuk dilacak.';

  @override
  String get pelacakanGagalMuat => 'Data paket gagal dimuat.';

  @override
  String pelacakanSelesaiDari(int selesai, int total) {
    return '$selesai dari $total selesai';
  }

  @override
  String pelacakanTerlambat(int hari) {
    return 'Terlambat $hari hari';
  }

  @override
  String pelacakanJanji(String tanggal) {
    return 'Janji selesai $tanggal';
  }

  @override
  String pelacakanAlatDalamPaket(int jumlah) {
    return 'Alat dalam paket ($jumlah)';
  }

  @override
  String pelacakanDiserahkanKepada(String nama) {
    return 'Diserahkan kepada $nama';
  }

  @override
  String get pelacakanTandaiSiapDiambil => 'Tandai siap diambil';

  @override
  String get pelacakanTandaiDiserahkan => 'Tandai sudah diserahkan';

  @override
  String get pelacakanNamaPenerima => 'Nama penerima';

  @override
  String get pelacakanNamaPenerimaContoh => 'mis. Budi (QC, PT Maju)';

  @override
  String get pelacakanSimpanSerahTerima => 'Simpan serah terima';

  @override
  String get penugasanJudul => 'Penugasan';

  @override
  String get penugasanTugasSaya => 'Tugas saya';

  @override
  String get penugasanTugaskan => 'Tugaskan';

  @override
  String get penugasanKosongPembagi =>
      'Belum ada penugasan. Ketuk Tugaskan untuk membagi pekerjaan ke teknisi.';

  @override
  String get penugasanKosongTeknisi => 'Belum ada tugas untuk Anda.';

  @override
  String get penugasanGagalMuat => 'Penugasan gagal dimuat.';

  @override
  String penugasanTarget(String tanggal) {
    return 'Target $tanggal';
  }

  @override
  String get penugasanTim => 'Tim';

  @override
  String get penugasanBelumDilihat => 'Belum dibuka';

  @override
  String penugasanSudahDilihat(String tanggal) {
    return 'Dibuka $tanggal';
  }

  @override
  String get penugasanKetua => 'Ketua';

  @override
  String get penugasanRincian => 'Rincian pekerjaan';

  @override
  String penugasanSelesaiDari(int selesai, int jumlah) {
    return '$selesai dari $jumlah selesai';
  }

  @override
  String get penugasanKurangi => 'Kurangi';

  @override
  String get penugasanTambah => 'Tambah';

  @override
  String get penugasanJudulIsian => 'Judul';

  @override
  String get penugasanJudulContoh => 'mis. Order PT Maju, 12 jangka sorong';

  @override
  String get penugasanPilihTarget => 'Pilih target selesai (opsional)';

  @override
  String get penugasanPilihTeknisi => 'Teknisi';

  @override
  String get penugasanKetuaPertama => 'Yang dipilih pertama jadi ketua.';

  @override
  String get penugasanTeknisiKosong => 'Belum ada teknisi aktif.';

  @override
  String get penugasanJenisAlat => 'Jenis alat';

  @override
  String get penugasanJumlah => 'Jumlah';

  @override
  String get penugasanHapusBaris => 'Hapus baris';

  @override
  String get penugasanTambahBaris => 'Tambah jenis alat';

  @override
  String get penugasanCatatan => 'Catatan (opsional)';

  @override
  String get penugasanKirim => 'Kirim penugasan';

  @override
  String get penugasanGalatJudul => 'Isi judul penugasan.';

  @override
  String get penugasanGalatTeknisi => 'Pilih minimal satu teknisi.';

  @override
  String get penugasanGalatBaris =>
      'Isi minimal satu jenis alat beserta jumlahnya.';

  @override
  String get kelolaJudul => 'Kelola lab';

  @override
  String get kelolaGrupDataMaster => 'Data master';

  @override
  String get kelolaGrupMetode => 'Metode & ruangan';

  @override
  String get kelolaGrupDokumen => 'Dokumen & sistem';

  @override
  String get kelolaPenggunaSub => 'Akun teknisi, peran, dan kode';

  @override
  String get kelolaImportSub => 'Masukkan data lama dari workbook Excel';

  @override
  String get menuKerjaHarian => 'Kerja harian';

  @override
  String get menuPantau => 'Pantau (baca saja)';

  @override
  String get menuArsip => 'Arsip & data';

  @override
  String get kelolaSemua => 'Semua pengaturan lab';

  @override
  String get kelolaSemuaSub =>
      'Pelanggan, standar, teknisi, metode, rumus, ruangan, tanda tangan, organisasi, impor Excel';

  @override
  String get menuCatatanSuperAdmin =>
      'Semua aksi Master Data & teknisi. Menyetujui sesi langsung menerbitkan sertifikat. Sesi yang Anda isi sendiri (atau hasil pindainya Anda konfirmasi) tetap harus disetujui orang lain.';

  @override
  String get menuCatatanViewer =>
      'Akun ini cuma bisa melihat. Perlu mengisi atau memeriksa? Minta admin mengganti peranmu.';

  @override
  String get jatuhTempoJudul => 'Jatuh tempo';

  @override
  String jatuhTempoRingkas(int lewat, int dekat) {
    return '$lewat alat lewat · $dekat dalam 30 hari';
  }

  @override
  String get jatuhTempoPeringatan =>
      'Alat yang lewat jatuh tempo hasil ukurnya tidak bisa dipertanggungjawabkan.';

  @override
  String get jatuhTempoTabLewat => 'Sudah lewat';

  @override
  String get jatuhTempoTab30 => '30 hari ke depan';

  @override
  String get jatuhTempoUrutLama => 'Paling lama duluan';

  @override
  String get jatuhTempoUrutDekat => 'Paling dekat duluan';

  @override
  String jatuhTempoPer(String tanggal) {
    return 'Per $tanggal';
  }

  @override
  String jatuhTempoLewatHari(int hari) {
    return 'Lewat $hari hari';
  }

  @override
  String get jatuhTempoLewatJadwal => 'Lewat jadwal';

  @override
  String get jatuhTempoHariIni => 'Jatuh tempo hari ini';

  @override
  String jatuhTempoHariLagi(int hari) {
    return '$hari hari lagi';
  }

  @override
  String get jatuhTempoTanggalKosong => 'Tanggal belum diisi';

  @override
  String get jatuhTempoKosongLewat => 'Tidak ada alat yang lewat jatuh tempo.';

  @override
  String jatuhTempoKosongDekat(int hari) {
    return 'Tidak ada alat yang jatuh tempo dalam $hari hari ke depan.';
  }

  @override
  String get jatuhTempoGagal => 'Daftar jatuh tempo gagal dimuat.';

  @override
  String get jatuhTempoKetuk =>
      'Ketuk alat untuk melihat detail dan menjadwalkan kalibrasi ulang.';

  @override
  String jatuhTempoSn(String sn) {
    return 'SN $sn';
  }

  @override
  String get jadwalJudul => 'Jadwal kalibrasi ulang';

  @override
  String get jadwalSub => 'Alat pelanggan yang harus dikalibrasi lagi';

  @override
  String get jadwalTabLewat => 'Lewat jadwal';

  @override
  String get jadwalTab30 => '30 hari';

  @override
  String get jadwalTab90 => '90 hari';

  @override
  String get jadwalInfo =>
      'Tanggal jatuh tempo diubah lewat tombol di baris. Ketuk barisnya.';

  @override
  String get pusatJudul => 'Pusat pelanggan';

  @override
  String get pusatSub => 'Semua yang lab tahu tentang satu pelanggan';

  @override
  String get pusatCari => 'Cari pelanggan';

  @override
  String get pusatHasil => 'Hasil';

  @override
  String pusatCocok(int jumlah) {
    return '$jumlah pelanggan cocok';
  }

  @override
  String get pusatKosong => 'Belum ada pelanggan.';

  @override
  String get pusatKosongCari => 'Tidak ada pelanggan yang cocok.';

  @override
  String get pusatGagal => 'Daftar pelanggan gagal dimuat.';

  @override
  String pusatAlat(int jumlah) {
    return '$jumlah alat';
  }

  @override
  String pusatLewatJadwal(int jumlah) {
    return '$jumlah lewat jadwal';
  }

  @override
  String pusatPic(String nama) {
    return 'PIC $nama';
  }

  @override
  String get pusatTanpaPic => 'PIC belum diisi';

  @override
  String get pelangganDetailJudul => 'Pelanggan';

  @override
  String get pelangganAlamat => 'Alamat';

  @override
  String get pelangganPic => 'PIC pelanggan';

  @override
  String get pelangganTelepon => 'Telepon';

  @override
  String get pelangganEmail => 'Email';

  @override
  String get pelangganAlatPerlu => 'Alat yang perlu kalibrasi ulang';

  @override
  String get pelangganAlatBersih =>
      'Tidak ada alat yang lewat atau mendekati jatuh tempo.';

  @override
  String get pelangganPaket => 'Paket berjalan';

  @override
  String get pelangganPaketKosong => 'Tidak ada paket yang sedang berjalan.';

  @override
  String get pelangganGagal => 'Data pelanggan gagal dimuat.';

  @override
  String pelangganPaketJalan(int jumlah) {
    return '$jumlah paket jalan';
  }

  @override
  String berandaSaSapaan(String nama) {
    return 'Halo, $nama';
  }

  @override
  String get berandaSaPeran => 'Super admin · pengawas & penyetuju';

  @override
  String berandaSaTertua(String alat) {
    return 'Tertua: $alat';
  }

  @override
  String berandaSaHariLalu(int hari) {
    return '$hari hari lalu';
  }

  @override
  String get berandaSaBukaGerbang => 'Buka gerbang sertifikat';

  @override
  String get berandaSaPaket => 'Paket pelanggan berjalan';

  @override
  String get berandaSaSemuaPaket => 'Semua paket';

  @override
  String get berandaSaPaketKosong => 'Belum ada paket yang berjalan.';

  @override
  String get berandaSaPerhatian => 'Perlu diperhatikan';

  @override
  String berandaSaAlatLewat(int jumlah) {
    return '$jumlah alat pelanggan lewat jadwal kalibrasi';
  }

  @override
  String berandaSaAlatLewatTerlama(int hari) {
    return 'Paling lama $hari hari.';
  }

  @override
  String berandaSaAlatDekat(int jumlah) {
    return '$jumlah alat jatuh tempo dalam 30 hari';
  }

  @override
  String berandaSaPaketTerlambat(int jumlah) {
    return '$jumlah paket melewati janji selesai';
  }

  @override
  String get berandaSaAman => 'Tidak ada yang perlu diperhatikan sekarang.';

  @override
  String get berandaSaAksi => 'Aksi cepat';

  @override
  String get berandaSaTugaskan => 'Tugaskan teknisi';

  @override
  String get berandaSaGagalBagian => 'Bagian ini gagal dimuat.';

  @override
  String get permintaanJudul => 'Permintaan pelanggan';

  @override
  String get permintaanCari => 'Cari nomor atau nama perusahaan';

  @override
  String get permintaanStatusBaru => 'Baru';

  @override
  String get permintaanStatusDiterima => 'Diterima';

  @override
  String get permintaanStatusDitolak => 'Ditolak';

  @override
  String get permintaanStatusDibatalkan => 'Dibatalkan';

  @override
  String get permintaanTabSemua => 'Semua';

  @override
  String get permintaanKosongBaru =>
      'Tidak ada permintaan baru. Permintaan dari aplikasi pelanggan akan muncul di sini.';

  @override
  String get permintaanKosong => 'Belum ada permintaan di tab ini.';

  @override
  String get permintaanKosongCari =>
      'Tidak ada permintaan yang cocok dengan pencarian.';

  @override
  String get permintaanGagalMuat => 'Permintaan pelanggan gagal dimuat.';

  @override
  String permintaanRingkas(int jumlah) {
    return '$jumlah permintaan';
  }

  @override
  String permintaanJumlahAlat(int jumlah) {
    return '$jumlah alat';
  }

  @override
  String permintaanMenungguHari(int hari) {
    return 'Menunggu $hari hari';
  }

  @override
  String get permintaanMasukHariIni => 'Masuk hari ini';

  @override
  String permintaanBadge(int jumlah) {
    return '$jumlah permintaan baru';
  }

  @override
  String get permintaanBacaSaja =>
      'Super admin hanya dapat melihat. Yang menerima, menolak, dan membalas adalah admin.';

  @override
  String get permintaanTabRincian => 'Rincian';

  @override
  String get permintaanTabPesan => 'Pesan';

  @override
  String permintaanTabPesanJumlah(int jumlah) {
    return 'Pesan ($jumlah)';
  }

  @override
  String get permintaanGagalDetail =>
      'Permintaan ini tidak ditemukan atau gagal dimuat.';

  @override
  String get permintaanPemohon => 'Pemohon';

  @override
  String get permintaanPengantaran => 'Pengantaran alat';

  @override
  String get permintaanDiantarSendiri => 'Diantar sendiri oleh pelanggan';

  @override
  String get permintaanDiambilLab => 'Diambil oleh lab';

  @override
  String get permintaanTanggalDiinginkan => 'Tanggal diinginkan';

  @override
  String get permintaanTanggalHanyaKeinginan =>
      'Keinginan pelanggan, bukan janji. Lab yang memutuskan tanggal pastinya.';

  @override
  String permintaanTanggalRentang(String dari, String sampai) {
    return '$dari – $sampai';
  }

  @override
  String permintaanTanggalSejak(String dari) {
    return 'Mulai $dari';
  }

  @override
  String permintaanTanggalSampaiSaja(String sampai) {
    return 'Paling lambat $sampai';
  }

  @override
  String get permintaanCatatanPelanggan => 'Catatan pelanggan';

  @override
  String get permintaanAlasanPenolakan => 'Alasan penolakan';

  @override
  String get permintaanOrderLahir => 'Order';

  @override
  String permintaanDiputuskanOleh(String nama) {
    return 'Diputuskan oleh $nama';
  }

  @override
  String permintaanAlatDaftar(int jumlah) {
    return 'Alat ($jumlah)';
  }

  @override
  String get permintaanAlatTerdaftar => 'Terdaftar';

  @override
  String get permintaanAlatBaru => 'Alat baru';

  @override
  String get permintaanSerial => 'Nomor seri';

  @override
  String get permintaanSerialKosong => 'Nomor seri belum diisi pelanggan';

  @override
  String get permintaanNoIdentifikasi => 'No. identifikasi';

  @override
  String get permintaanRentang => 'Rentang ukur';

  @override
  String get permintaanResolusi => 'Resolusi';

  @override
  String get permintaanLokasi => 'Lokasi';

  @override
  String get permintaanCatatan => 'Catatan';

  @override
  String get permintaanPerluDilengkapi => 'Lengkapi saat menerima';

  @override
  String get permintaanTerima => 'Terima';

  @override
  String get permintaanTolak => 'Tolak';

  @override
  String get permintaanTerimaJudul => 'Terima permintaan';

  @override
  String get permintaanTerimaInfo =>
      'Order dibuat dari permintaan ini, dan alat baru didaftarkan atas perusahaan pelanggan.';

  @override
  String get permintaanLengkapiAlatBaru => 'Lengkapi alat baru';

  @override
  String get permintaanKategori => 'Kategori';

  @override
  String get permintaanKategoriWajib => 'Pilih kategori';

  @override
  String get permintaanKategoriGagal => 'Daftar kategori gagal dimuat.';

  @override
  String get permintaanKategoriIdKosong =>
      'Kategori belum bisa dipilih: server belum mengirim id kategori.';

  @override
  String get permintaanSerialWajib => 'Isi nomor seri';

  @override
  String get permintaanSerialBentrokSaran =>
      'Ubah nomor serinya, atau tolak permintaan ini dan minta pelanggan memilih alat dari daftarnya.';

  @override
  String get permintaanTanggalMasuk => 'Tanggal masuk';

  @override
  String get permintaanJanjiSelesai => 'Janji selesai (opsional)';

  @override
  String get permintaanCatatanOrder => 'Catatan untuk order (opsional)';

  @override
  String get permintaanTerimaKirim => 'Terima dan buat order';

  @override
  String get permintaanGalatLain =>
      'Permintaan belum bisa diterima. Periksa isiannya.';

  @override
  String permintaanDiterimaToast(String nomor) {
    return 'Permintaan diterima. Order $nomor dibuat.';
  }

  @override
  String get permintaanDitolakToast =>
      'Permintaan ditolak. Alasannya dikirim ke pelanggan.';

  @override
  String get permintaanTolakJudul => 'Tolak permintaan';

  @override
  String get permintaanTolakPetunjuk =>
      'Tulis untuk pelanggan, bukan catatan internal';

  @override
  String permintaanTolakHelper(int minimal) {
    return 'Dibaca pelanggan apa adanya. Minimal $minimal karakter.';
  }

  @override
  String get permintaanTolakKirim => 'Tolak permintaan';

  @override
  String get permintaanPesanKosong => 'Belum ada pesan.';

  @override
  String get permintaanPesanTulis => 'Tulis pesan ke pelanggan';

  @override
  String get permintaanPesanKirim => 'Kirim';

  @override
  String get permintaanPesanDitutup =>
      'Percakapan ditutup karena permintaan ini sudah ditolak atau dibatalkan.';

  @override
  String get permintaanPesanGagal => 'Pesan gagal dimuat.';

  @override
  String get permintaanPesanKamu => 'Anda';

  @override
  String get sertDokStatus => 'Status dokumen';

  @override
  String get sertDokBerlaku => 'Berlaku';

  @override
  String get sertDokDigantikan => 'Digantikan';

  @override
  String get sertDokDibatalkan => 'Dibatalkan';

  @override
  String get sertDokBelumTerbit => 'Belum terbit';

  @override
  String sertDokRevisiKe(int n) {
    return 'Revisi ke-$n';
  }

  @override
  String get sertDokMenggantikan => 'menggantikan';

  @override
  String get sertDokAlasanRevisi => 'Alasan revisi (internal)';

  @override
  String get sertDokDigantikanOleh => 'Digantikan oleh';

  @override
  String get sertDokDibatalkanPada => 'Dibatalkan pada';

  @override
  String get sertDokDibatalkanOleh => 'Dibatalkan oleh';

  @override
  String get sertDokAlasanInternal => 'Alasan (internal)';

  @override
  String get sertDokCatatanPelanggan => 'Catatan untuk pelanggan';

  @override
  String get sertRevisi => 'Revisi sertifikat';

  @override
  String get sertBatalkan => 'Batalkan sertifikat';

  @override
  String get sertRevisiTanpaData =>
      'Sertifikat ini terbit sebelum data cetaknya disimpan, jadi belum bisa direvisi dari aplikasi.';

  @override
  String get revisiJudul => 'Revisi sertifikat';

  @override
  String get revisiPetunjuk =>
      'Isian awal adalah nilai yang tercetak di sertifikat ini. Ubah yang salah saja; sertifikat lama tidak diubah, sebuah revisi baru diterbitkan.';

  @override
  String get revisiFieldPemilik => 'Pemilik';

  @override
  String get revisiFieldAlamat => 'Alamat';

  @override
  String get revisiFieldMerk => 'Merek';

  @override
  String get revisiFieldTipe => 'Tipe';

  @override
  String get revisiFieldNomorSeri => 'Nomor seri';

  @override
  String get revisiFieldLokasi => 'Lokasi kalibrasi';

  @override
  String get revisiFieldTanggalKalibrasi => 'Tanggal kalibrasi';

  @override
  String get revisiFieldBerlakuSampai => 'Berlaku sampai';

  @override
  String get revisiAlasan => 'Alasan revisi';

  @override
  String get revisiAlasanHelper => 'Internal, tidak dilihat pelanggan.';

  @override
  String get revisiCatatan => 'Catatan untuk pelanggan (opsional)';

  @override
  String get revisiCatatanHelper =>
      'Dibaca pelanggan apa adanya di sertifikat revisi.';

  @override
  String get revisiKirim => 'Terbitkan revisi';

  @override
  String get revisiAlasanWajib => 'Alasan revisi wajib diisi.';

  @override
  String get revisiIsianWajib => 'Isian ini tidak boleh dikosongkan.';

  @override
  String get revisiTidakAdaPerubahan =>
      'Tidak ada yang berubah. Ubah minimal satu isian.';

  @override
  String get revisiBerlakuSesudah => 'Harus sesudah tanggal kalibrasi.';

  @override
  String get revisiPeriksaIsian => 'Periksa isian yang ditandai.';

  @override
  String revisiTerkirim(String nomor) {
    return 'Revisi $nomor sedang diterbitkan.';
  }

  @override
  String batalJudul(String nomor) {
    return 'Batalkan $nomor?';
  }

  @override
  String get batalPenjelasan =>
      'Pembatalan bersifat final dan tidak bisa dibatalkan lagi. Sertifikat sebelumnya yang sudah digantikan tidak ikut berlaku kembali.';

  @override
  String get batalJadwalDikosongkan =>
      'Ini satu-satunya sertifikat sah alat ini. Jadwal kalibrasi ulangnya akan dikosongkan.';

  @override
  String batalJatuhKe(String nomor, String tanggal) {
    return 'Jadwal kalibrasi ulang alat akan kembali mengikuti $nomor (berlaku sampai $tanggal).';
  }

  @override
  String get batalAlasan => 'Alasan pembatalan';

  @override
  String get batalAlasanHelper => 'Internal, tidak dilihat pelanggan.';

  @override
  String get batalCatatan => 'Catatan untuk pelanggan (opsional)';

  @override
  String get batalCatatanHelper =>
      'Dibaca pelanggan apa adanya di aplikasinya.';

  @override
  String get batalKirim => 'Batalkan sertifikat';

  @override
  String get batalAlasanWajib => 'Alasan pembatalan wajib diisi.';

  @override
  String get batalBerhasil => 'Sertifikat dibatalkan.';

  @override
  String get fotoPelangganBuka => 'Buka foto';

  @override
  String get koreksiJudul => 'Koreksi pelanggan';

  @override
  String koreksiBadge(int jumlah) {
    return '$jumlah koreksi menunggu';
  }

  @override
  String get koreksiTabMenunggu => 'Menunggu';

  @override
  String get koreksiTabDiterima => 'Diterima';

  @override
  String get koreksiTabDitolak => 'Ditolak';

  @override
  String get koreksiTabSemua => 'Semua';

  @override
  String get koreksiStatusMenunggu => 'Menunggu';

  @override
  String get koreksiStatusDiterima => 'Diterima';

  @override
  String get koreksiStatusDitolak => 'Ditolak';

  @override
  String get koreksiKosongMenunggu => 'Tidak ada koreksi yang menunggu.';

  @override
  String get koreksiKosong => 'Belum ada koreksi di sini.';

  @override
  String get koreksiGagalMuat => 'Koreksi gagal dimuat.';

  @override
  String get koreksiGagalDetail =>
      'Koreksi ini tidak ditemukan atau gagal dimuat.';

  @override
  String get koreksiJenisAlat => 'Koreksi alat';

  @override
  String get koreksiJenisSertifikat => 'Koreksi sertifikat';

  @override
  String koreksiJumlahPerubahan(int n) {
    return '$n perubahan';
  }

  @override
  String koreksiJumlahFoto(int n) {
    return '$n foto';
  }

  @override
  String koreksiDetailJudul(int id) {
    return 'Koreksi #$id';
  }

  @override
  String get koreksiDiajukan => 'Diajukan';

  @override
  String get koreksiTargetAlat => 'Alat';

  @override
  String get koreksiTargetSertifikat => 'Sertifikat';

  @override
  String koreksiPerubahanJudul(int n) {
    return 'Perubahan diminta ($n)';
  }

  @override
  String get koreksiNilaiLama => 'Nilai lama';

  @override
  String get koreksiNilaiBaru => 'Nilai baru';

  @override
  String get koreksiCatatanPelanggan => 'Catatan pelanggan';

  @override
  String koreksiFoto(int n) {
    return 'Foto ($n)';
  }

  @override
  String get koreksiTanggapan => 'Tanggapan';

  @override
  String get koreksiDitinjau => 'Ditinjau';

  @override
  String get koreksiRevisiLahir => 'Sertifikat pengganti';

  @override
  String get koreksiTerima => 'Terima';

  @override
  String get koreksiTolak => 'Tolak';

  @override
  String get koreksiBacaSaja =>
      'Super admin hanya dapat melihat. Yang menerima dan menolak koreksi adalah admin.';

  @override
  String get koreksiDiterimaToast => 'Koreksi diterima dan diterapkan.';

  @override
  String koreksiDiterimaRevisiToast(String nomor) {
    return 'Koreksi diterima. Revisi $nomor sedang diterbitkan.';
  }

  @override
  String get koreksiDitolakToast => 'Koreksi ditolak.';

  @override
  String get koreksiTerimaJudul => 'Terima koreksi';

  @override
  String get koreksiTerimaPenjelasanAlat =>
      'Data alat akan langsung diubah dan tercatat di riwayat alat. Betulkan nilainya di bawah bila perlu.';

  @override
  String get koreksiTerimaPenjelasanSertifikat =>
      'Sebuah revisi sertifikat akan diterbitkan dengan nilai di bawah. Betulkan nilainya bila perlu.';

  @override
  String koreksiNilaiDiminta(String nilai) {
    return 'Diminta pelanggan: $nilai';
  }

  @override
  String get koreksiNilaiWajib => 'Nilai tidak boleh kosong.';

  @override
  String get koreksiAlasanRevisi => 'Alasan revisi (opsional)';

  @override
  String koreksiAlasanRevisiHelper(int id) {
    return 'Kosong = \"Koreksi dari pelanggan #$id\".';
  }

  @override
  String get koreksiTanggapanOpsional => 'Tanggapan untuk pelanggan (opsional)';

  @override
  String get koreksiTanggapanHelper => 'Dibaca pelanggan apa adanya.';

  @override
  String get koreksiTerimaKirim => 'Terima koreksi';

  @override
  String get koreksiTanggapanWajib => 'Tanggapan wajib diisi.';

  @override
  String get koreksiTolakJudul => 'Tolak koreksi';

  @override
  String get koreksiTolakPetunjuk => 'Tulis alasan penolakan untuk pelanggan';

  @override
  String get koreksiTolakHelper => 'Wajib diisi. Dibaca pelanggan apa adanya.';

  @override
  String get koreksiTolakKirim => 'Tolak';

  @override
  String get permintaanPerjalanan => 'Perjalanan alat';

  @override
  String permintaanProgres(int selesai, int total) {
    return '$selesai dari $total alat selesai';
  }

  @override
  String get permintaanResi => 'Resi pengiriman';

  @override
  String permintaanResiDiisi(String waktu) {
    return 'Diisi $waktu';
  }

  @override
  String get permintaanJadwal => 'Jadwal teknisi';

  @override
  String get permintaanAlatTiba => 'Alat tiba di lab';

  @override
  String permintaanFotoAlat(int n) {
    return 'Foto pelat nama ($n)';
  }

  @override
  String get permintaanJadwalkan => 'Jadwalkan teknisi';

  @override
  String get permintaanAlatTibaTombol => 'Tandai alat tiba';

  @override
  String get alatTibaToast => 'Alat ditandai sudah tiba.';

  @override
  String get jadwalToast => 'Jadwal teknisi tersimpan.';

  @override
  String get jadwalJudul2 => 'Jadwalkan teknisi';

  @override
  String get jadwalPenjelasan =>
      'Teknisi akan mengambil alat di lokasi pelanggan. Pelanggan diberi tahu lewat aplikasinya.';

  @override
  String get jadwalTanggal => 'Tanggal';

  @override
  String get jadwalJam => 'Jam';

  @override
  String get jadwalLokasi => 'Lokasi (opsional)';

  @override
  String get jadwalCatatan => 'Catatan (opsional)';

  @override
  String get jadwalSimpan => 'Simpan jadwal';

  @override
  String get jadwalWaktuWajib => 'Pilih tanggal dan jam dulu.';

  @override
  String get riwayatPersetujuanJudul => 'Riwayat persetujuan';

  @override
  String riwayatPersetujuanRingkas(int jumlah) {
    return 'Ditolak $jumlah kali';
  }

  @override
  String get riwayatPersetujuanKosong => 'Belum ada riwayat persetujuan.';

  @override
  String get riwayatPersetujuanGagal =>
      'Riwayat persetujuan tidak bisa dimuat.';

  @override
  String get riwayatPersetujuanCobaLagi => 'Coba lagi';

  @override
  String get riwayatJenisDitolak => 'Ditolak — perlu revisi';

  @override
  String get riwayatJenisDiajukan => 'Diajukan';

  @override
  String get riwayatJenisDiajukanUlang => 'Diajukan ulang sesudah revisi';

  @override
  String get riwayatJenisDisetujui => 'Disetujui';

  @override
  String get riwayatJenisMenungguPengesahan => 'Menunggu pengesahan';

  @override
  String get riwayatJenisKembaliDraft => 'Kembali ke draft';

  @override
  String get riwayatOlehSistem => 'sistem';

  @override
  String riwayatKolomDitandai(String daftar) {
    return 'Kolom/sel ditandai: $daftar';
  }

  @override
  String get riwayatPersetujuanKetuk =>
      'Ketuk untuk melihat semua penolakan beserta alasannya';

  @override
  String get riwayatCariHint =>
      'Cari no. sesi, alat, pelanggan, no. sertifikat/seri';

  @override
  String get riwayatCariHapus => 'Hapus pencarian';

  @override
  String riwayatCariKosong(String kata) {
    return 'Tidak ada riwayat yang cocok dengan \"$kata\".';
  }

  @override
  String get riwayatCariKosongSaran =>
      'Periksa ejaannya, atau cari pakai nomor sesi / nomor sertifikat.';

  @override
  String get riwayatSemuaTersembunyi =>
      'Semua riwayat kamu sedang disembunyikan. Datanya tetap tersimpan.';

  @override
  String riwayatAdaCocokTersembunyi(int jumlah) {
    return '$jumlah yang cocok ada di riwayat yang disembunyikan.';
  }

  @override
  String riwayatTampilkanTersembunyi(int jumlah) {
    return 'Tampilkan yang disembunyikan ($jumlah)';
  }

  @override
  String get riwayatMenuOpsi => 'Opsi lain';

  @override
  String get riwayatSembunyikan => 'Sembunyikan dari Riwayat saya';

  @override
  String get riwayatSembunyikanKeterangan =>
      'Data & sertifikat tetap tersimpan';

  @override
  String get riwayatTampilkanLagi => 'Tampilkan lagi di Riwayat';

  @override
  String get riwayatDisembunyikanSnack =>
      'Disembunyikan dari Riwayat kamu. Data & sertifikat tetap tersimpan.';

  @override
  String get riwayatDitampilkanLagiSnack => 'Ditampilkan lagi di Riwayat.';

  @override
  String get riwayatUrungkan => 'Urungkan';

  @override
  String riwayatSembunyikanGagal(String pesan) {
    return 'Gagal menyembunyikan: $pesan';
  }

  @override
  String riwayatTampilkanLagiGagal(String pesan) {
    return 'Gagal menampilkan lagi: $pesan';
  }

  @override
  String get riwayatSembunyikanDitolak =>
      'Akun ini tidak bisa menyembunyikan riwayat.';

  @override
  String get riwayatLencanaTersembunyi => 'Disembunyikan';

  @override
  String get riwayatSertifikatTerbit => 'Terbit';

  @override
  String get riwayatSertifikatDibatalkan => 'Dibatalkan';

  @override
  String get riwayatSertifikatDiproses => 'Diproses';

  @override
  String get riwayatSertifikatGagal => 'Gagal dibuat';

  @override
  String get lkDisimpanDiHp => 'Disimpan di HP, dikirim otomatis saat online';

  @override
  String lkDipulihkanDariHp(String waktu) {
    return 'Dipulihkan dari HP ini — terakhir $waktu';
  }

  @override
  String get lkBuangSalinanHp => 'Buang';

  @override
  String get lkBuangSalinanHpJudul => 'Buang isian di HP ini?';

  @override
  String get lkBuangSalinanHpIsi =>
      'Isian yang belum sampai ke server akan hilang, dan lembar dimuat ulang dari versi server.';

  @override
  String get lkBuangSalinanHpBatal => 'Batal';

  @override
  String get lkSalinanHpLebihLama =>
      'Salinan di HP ini lebih lama dari versi server, jadi yang dipakai versi server.';

  @override
  String get drafLokalJudul => 'Belum tersinkron di HP ini';

  @override
  String get drafServerJudul => 'Draf di server';

  @override
  String get drafLokalMenunggu => 'Menunggu sinyal — dikirim otomatis';

  @override
  String drafLokalPerluDiperbaiki(String pesan) {
    return 'Perlu diperbaiki: $pesan';
  }

  @override
  String get drafLokalHanyaDiHp => 'Hanya di HP ini — belum disimpan ke server';

  @override
  String get drafLokalTanpaAlat => 'Lembar kerja tanpa alat';

  @override
  String get lkVersiBentrokJudul => 'Versi di server lebih baru';

  @override
  String get lkVersiBentrokIsi =>
      'Lembar ini diubah di server sesudah draf yang belum terkirim di HP ini disimpan. Pilih versi yang dipakai — versi satunya dibuang.';

  @override
  String get lkPakaiVersiHp => 'Pakai versi HP';

  @override
  String get lkPakaiVersiServer => 'Pakai versi server';

  @override
  String get drafTertundaMengirim => 'Mengirim draf yang belum sampai server…';

  @override
  String get drafTertundaLogoutJudul => 'Draf belum terkirim';

  @override
  String drafTertundaLogoutIsi(int jumlah) {
    return '$jumlah draf belum terkirim. Draf tetap disimpan di tablet ini dan dikirim saat kamu login lagi.';
  }

  @override
  String get drafTertundaLogoutBatal => 'Batal';

  @override
  String get drafTertundaLogoutLanjut => 'Keluar';

  @override
  String lkKakiVersiAcuan(String paket, int nomor) {
    return 'data acuan $paket v$nomor';
  }

  @override
  String get acuanJudul => 'Data acuan';

  @override
  String get acuanPaketJudul => 'Paket data acuan';

  @override
  String get acuanPaketKeterangan =>
      'Nilai standar, koreksi, pita CMC, dan konstanta metode tiap alat, berversi di server. Layar ini baca saja.';

  @override
  String get acuanPaketKosong => 'Belum ada paket data acuan.';

  @override
  String get acuanPaketKosongPetunjuk =>
      'Versi 1 lahir dari impor awal di server: php artisan acuan:impor-awal';

  @override
  String get acuanBelumDiimpor => 'Belum diimpor';

  @override
  String get acuanBelumDiimporKet =>
      'Server sudah punya skemanya, tapi lab ini belum mengimpor versi 1.';

  @override
  String acuanVersiNomor(int nomor) {
    return 'v$nomor';
  }

  @override
  String acuanVersiBerlakuSejak(int nomor, String tanggal) {
    return 'v$nomor · berlaku sejak $tanggal';
  }

  @override
  String get acuanTanpaVersiAktif => 'Belum ada versi aktif';

  @override
  String get acuanTanpaVersiAktifKet =>
      'Belum ada versi paket ini yang berlaku hari ini.';

  @override
  String acuanJumlahLembar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lembar',
    );
    return '$_temp0';
  }

  @override
  String acuanJumlahDraf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n draf',
    );
    return '$_temp0';
  }

  @override
  String acuanTerjadwal(int nomor, String tanggal) {
    return 'Terjadwal: v$nomor mulai $tanggal';
  }

  @override
  String get acuanGagalMuat => 'Data acuan gagal dimuat.';

  @override
  String get acuanCobaLagi => 'Coba lagi';

  @override
  String get acuanButuhIzinJudul => 'Butuh izin data-acuan.lihat';

  @override
  String get acuanButuhIzinKet =>
      'Akun ini tidak punya akses ke data acuan. Minta admin lab menambahkan izinnya. Server tetap menolak bila dipanggil langsung.';

  @override
  String get acuanStatusDraf => 'Draf';

  @override
  String get acuanStatusDiajukan => 'Diajukan';

  @override
  String get acuanStatusTerjadwal => 'Terjadwal';

  @override
  String get acuanStatusAktif => 'Aktif';

  @override
  String get acuanStatusPensiun => 'Pensiun';

  @override
  String get acuanStatusDitolak => 'Ditolak';

  @override
  String get acuanStatusDitarik => 'Ditarik';

  @override
  String get acuanStatusDibuang => 'Dibuang';

  @override
  String acuanBukanVersiAktif(String status) {
    return 'Versi ini berstatus $status: bukan versi yang dipakai menghitung sesi hari ini.';
  }

  @override
  String get acuanInfoVersi => 'Info versi';

  @override
  String get acuanGarisWaktu => 'Garis waktu versi';

  @override
  String get acuanGarisWaktuKosong => 'Belum ada versi untuk paket ini.';

  @override
  String get acuanSkemaKosong =>
      'Paket ini belum punya skema lembar di server.';

  @override
  String get acuanLembarKosong => 'Lembar ini belum berisi data.';

  @override
  String acuanKakiLembar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n baris',
    );
    return '$_temp0 · nilai tampil persis seperti tersimpan, tidak dibulatkan';
  }

  @override
  String get acuanPerluKonfirmasi => 'Perlu konfirmasi lab';

  @override
  String get acuanKolomKunci => 'Kunci';

  @override
  String get acuanNilaiKosong => 'kosong';

  @override
  String get acuanJenisData => 'Data';

  @override
  String get acuanJenisBentuk => 'Bentuk lembar';

  @override
  String get acuanInfoStatus => 'Status';

  @override
  String get acuanInfoJenis => 'Jenis';

  @override
  String get acuanInfoBerlaku => 'Berlaku';

  @override
  String acuanBerlakuRentang(String mulai, String sampai) {
    return '$mulai s.d. $sampai';
  }

  @override
  String acuanBerlakuTerbuka(String mulai) {
    return 'sejak $mulai, tanpa batas akhir';
  }

  @override
  String get acuanBerlakuBelum => 'Belum ditetapkan';

  @override
  String get acuanInfoSha => 'SHA-256 isi';

  @override
  String get acuanInfoShaBelum => 'Belum dikunci (draf)';

  @override
  String get acuanInfoSkema => 'Skema';

  @override
  String get acuanInfoDibuat => 'Dibuat';

  @override
  String get acuanInfoDisahkan => 'Disahkan';

  @override
  String get acuanInfoBelumDisahkan => 'Belum ada pengesahan tercatat';

  @override
  String acuanInfoOlehPada(int id, String waktu) {
    return 'pengguna #$id · $waktu';
  }

  @override
  String get acuanInfoAlasan => 'Alasan';

  @override
  String get acuanInfoRujukan => 'Rujukan';

  @override
  String get acuanSelJudul => 'Rincian sel';

  @override
  String get acuanSelLembar => 'Lembar';

  @override
  String get acuanSelKunci => 'Kunci baris';

  @override
  String get acuanSelNilai => 'Nilai tersimpan';

  @override
  String get acuanSelTidakAda => 'Tidak ada di versi ini';

  @override
  String get acuanSelTipe => 'Tipe';

  @override
  String get acuanSelAsal => 'Asal sel master';

  @override
  String get acuanSelAsalKosong => 'Tidak dipetakan ke sel master';

  @override
  String get acuanSelPerluKonfirmasiKet =>
      'Asal-usul nilai ini belum dikonfirmasi lab.';

  @override
  String get acuanSelRiwayat => 'Riwayat sel';

  @override
  String get acuanRiwayatPerVersi => 'Nilai di tiap versi';

  @override
  String get acuanRiwayatSuntingan => 'Suntingan';

  @override
  String get acuanRiwayatSuntinganKosong =>
      'Belum ada suntingan tercatat untuk sel ini.';

  @override
  String get acuanSumberKetik => 'diketik';

  @override
  String get acuanSumberTempel => 'ditempel';

  @override
  String get acuanSumberImpor => 'diimpor';

  @override
  String get acuanSumberAmbilAlih => 'diambil alih';

  @override
  String get acuanPenggunaTerhapus => 'akun sudah tidak ada';

  @override
  String get acuanBandingkan => 'Bandingkan versi';

  @override
  String get acuanBandingLama => 'Versi lama';

  @override
  String get acuanBandingBaru => 'Versi baru';

  @override
  String get acuanBandingTidakAdaBeda => 'Tidak ada perbedaan';

  @override
  String acuanBandingTidakAdaBedaKet(int lama, int baru) {
    return 'Isi v$lama dan v$baru sama persis di semua lembar.';
  }

  @override
  String acuanBandingRingkasan(int lembar, int sel, int tambah, int hapus) {
    return '$lembar lembar berubah · $sel sel · $tambah baris ditambah · $hapus baris dihapus';
  }

  @override
  String get acuanBandingTanpaVersiData =>
      'Belum ada versi data untuk dibandingkan.';

  @override
  String get acuanBandingBarisTambah => 'Baris ditambah';

  @override
  String get acuanBandingBarisHapus => 'Baris dihapus';

  @override
  String get acuanLama => 'lama';

  @override
  String get acuanBaru => 'baru';

  @override
  String get acuanSelisih => 'selisih';

  @override
  String get acuanSelisihRelatif => 'relatif';

  @override
  String get acuanBandingTidakTersedia =>
      'Banding versi tidak tersedia untuk peran teknisi.';

  @override
  String get acuanRiwayatTidakTersedia =>
      'Riwayat sel tidak tersedia untuk peran teknisi.';

  @override
  String get galatPemisahanWewenang =>
      'Anda ikut mengisi sesi ini atau mengonfirmasi hasil pindainya, jadi tidak boleh menyetujuinya sendiri. Minta admin lain yang menyetujui.';

  @override
  String get galatNomorOrderWajib =>
      'Order Number belum diisi. Isi dulu sebelum menyetujui.';

  @override
  String get adminDataJudul => 'Data administrasi';

  @override
  String get adminBelumDiisi => 'Belum diisi';

  @override
  String get adminUbah => 'Ubah';

  @override
  String get adminMetode => 'Metode kalibrasi';

  @override
  String get adminRuangan => 'Ruangan';

  @override
  String get adminTanggalTerima => 'Tanggal terima';

  @override
  String get adminNomorOrderJudul => 'Isi Order Number';

  @override
  String get adminNomorOrderPetunjuk =>
      'Tercetak di sertifikat. Diisi Master Data atau super admin, bukan teknisi.';

  @override
  String get adminNomorOrderKosong => 'Order Number wajib diisi.';

  @override
  String get adminNomorOrderWajibSetujui =>
      'Order Number belum diisi — Setujui akan memintanya dulu.';

  @override
  String get adminBukaLembar => 'Buka lembar kerja teknisi';

  @override
  String get adminGagalMuat => 'Data administrasi gagal dimuat.';

  @override
  String get adminPilihKosong => 'Belum ada pilihan.';

  @override
  String get lkNomorOrderBacaSaja =>
      'Diisi Master Data waktu memeriksa sesi — bukan oleh teknisi.';

  @override
  String get lkAlasanKoreksiJudul => 'Alasan koreksi';

  @override
  String get lkAlasanKoreksiPetunjuk =>
      'Sesi ini sudah dikirim teknisi. Angka yang diubah disimpan bersama nilai lamanya — tulis apa yang salah dan dari mana angka benarnya (min. 10 karakter).';

  @override
  String get lkAlasanKoreksiLabel => 'Alasan';

  @override
  String get lkAlasanKoreksiPendek => 'Minimal 10 karakter.';

  @override
  String get lkAlasanKoreksiSimpan => 'Simpan koreksi';

  @override
  String get sertEncJudulA => 'A) SEBARAN SUHU';

  @override
  String get sertEncJudulB => 'B) KINERJA ENKLOSUR';

  @override
  String sertEncIndikator(String satuan) {
    return 'Pembacaan Indikator Enklosur ($satuan)';
  }

  @override
  String sertEncStandarKoreksi(String satuan) {
    return 'Standar dan Koreksi Indikator ($satuan)';
  }

  @override
  String sertEncSensorNo(String acuan) {
    return 'Sensor No. ($acuan)';
  }

  @override
  String sertEncAcuanSatu(String no) {
    return 'No. $no Sensor Acuan';
  }

  @override
  String sertEncAcuanPerSetPoint(String daftar) {
    return 'Sensor Acuan per set point: No. $daftar';
  }

  @override
  String sertEncTerukur(String satuan) {
    return 'Terukur ($satuan)';
  }

  @override
  String sertEncKoreksi(String satuan) {
    return 'Koreksi ($satuan)';
  }

  @override
  String sertEncU95(String satuan) {
    return 'U95% ± ($satuan)';
  }

  @override
  String sertEncSuhuSetting(String satuan) {
    return 'Suhu Setting ($satuan)';
  }

  @override
  String sertEncSuhuIndikator(String satuan) {
    return 'Suhu yang diukur Indikator Enklosur ($satuan)';
  }

  @override
  String sertEncKeseragaman(String satuan) {
    return 'Keseragaman ($satuan)';
  }

  @override
  String sertEncKestabilan(String satuan) {
    return 'Kestabilan ($satuan)';
  }

  @override
  String sertEncVariasi(String satuan) {
    return 'Variasi Keseluruhan ($satuan)';
  }

  @override
  String sertEncKalimatK(String tanda, String k) {
    return 'The uncertainty is taken at a confidence level 95 % and coverage factor ( k ) $tanda $k';
  }

  @override
  String get adminThermohygroDiBlokKondisi =>
      'Dipilih di blok Kondisi Lingkungan di atas.';

  @override
  String get adminThermohygro => 'Thermohygro';

  @override
  String get navKalibrasi => 'Kalibrasi';

  @override
  String get tekKalibrasiJudul => 'Kalibrasi';

  @override
  String get tekPerluRevisi => 'Perlu revisi';

  @override
  String get tekPerluRevisiKosong => 'Tidak ada lembar yang perlu diperbaiki.';

  @override
  String get tekDrafKosong => 'Belum ada draf.';

  @override
  String get tekTerkirim => 'Terkirim terakhir';

  @override
  String get tekTerkirimKosong => 'Belum ada lembar yang dikirim.';

  @override
  String get tekGagalMuat => 'Daftar ini gagal dimuat.';

  @override
  String get tekProfilTakDikenal =>
      'Jenis alat ini belum didukung di lembar kerja.';

  @override
  String get setujuiJudul => 'Setujui & terbitkan';

  @override
  String get setujuiPetunjuk =>
      'Order Number dan No. Sertifikat diketik Master Data dan tercetak di sertifikat.';

  @override
  String get setujuiNomorSertifikatLabel => 'No. Sertifikat';

  @override
  String get setujuiNomorSertifikatPetunjuk =>
      'Unik di lab ini. Hanya huruf, angka, dan . _ / - ; tidak boleh berakhiran -R1, -R2 (nomor revisi dibuat sistem).';

  @override
  String get setujuiNomorSertifikatKosong => 'No. Sertifikat wajib diisi.';

  @override
  String get setujuiNomorSertifikatFormat =>
      'No. Sertifikat tidak valid: hanya huruf, angka, dan . _ / - , maksimal 100 karakter, tanpa akhiran -R<angka>.';

  @override
  String get setujuiNomorRevisiOtomatis =>
      'Sertifikat sebelumnya ditarik: nomor revisinya (…-R1) dibuat sistem, tidak perlu diketik.';

  @override
  String get setujuiAksi => 'Setujui';

  @override
  String get galatNomorSertifikatWajib =>
      'No. Sertifikat belum diisi. Ketik nomornya sebelum menyetujui.';

  @override
  String get galatNomorSertifikatTidakValid =>
      'No. Sertifikat tidak valid: hanya huruf, angka, dan . _ / - , maksimal 100 karakter, dan tidak boleh berakhiran -R<angka>.';

  @override
  String galatNomorSertifikatDipakai(String nomor) {
    return 'No. Sertifikat ini sudah dipakai sertifikat $nomor. Pakai nomor lain.';
  }

  @override
  String get galatNomorSertifikatDipakaiLain =>
      'No. Sertifikat ini sudah dipakai sertifikat lain di lab ini. Pakai nomor lain.';

  @override
  String get tarikAksi => 'Tarik ke lembar kerja';

  @override
  String get tarikJudul => 'Tarik sertifikat ke lembar kerja?';

  @override
  String get tarikPetunjuk =>
      'Sertifikat ini ditandai ditarik dan sesinya kembali ke menunggu approval untuk dikoreksi. Setelah disetujui ulang terbit sertifikat baru berakhiran -R1. Isian asli teknisi tidak dihapus.';

  @override
  String get tarikAlasanLabel => 'Alasan (minimal 10 karakter)';

  @override
  String get tarikAlasanPendek => 'Alasan minimal 10 karakter.';

  @override
  String get tarikSandiLabel => 'Sandi akun Anda';

  @override
  String get tarikSandiKosong => 'Sandi wajib diisi.';

  @override
  String get tarikKirim => 'Tarik';

  @override
  String get tarikBerhasil =>
      'Sertifikat ditarik. Sesi kembali ke menunggu approval.';

  @override
  String get galatKonfirmasiSandiSalah => 'Sandi salah. Coba lagi.';

  @override
  String get statusDitarik => 'Ditarik';

  @override
  String get stempelDraf => 'Draf';

  @override
  String get stempelMenunggu => 'Menunggu';

  @override
  String get stempelPerluRevisi => 'Perlu revisi';

  @override
  String get stempelDisetujui => 'Disetujui';

  @override
  String get stempelPass => 'PASS';

  @override
  String get stempelFail => 'FAIL';

  @override
  String get stempelDitarik => 'Ditarik';

  @override
  String get stempelAktif => 'Aktif';

  @override
  String get stempelNonaktif => 'Nonaktif';

  @override
  String get stempelLewatJadwal => 'Lewat jadwal';

  @override
  String get stempelBerlaku => 'Berlaku';

  @override
  String get stempelSegera => 'Segera';

  @override
  String get stempelMasaBerlakuBerakhir => 'Masa berlaku berakhir';

  @override
  String get stempelTerbit => 'Terbit';

  @override
  String get stempelSedangDibuat => 'Sedang dibuat';

  @override
  String get stempelGagalDibuat => 'Gagal dibuat';

  @override
  String get stempelMenungguPersetujuan => 'Menunggu persetujuan';

  @override
  String get stempelBaru => 'Baru';

  @override
  String get stempelDiproses => 'Diproses';

  @override
  String get stempelSelesai => 'Selesai';

  @override
  String get stempelDibatalkan => 'Dibatalkan';

  @override
  String get stempelDigantikanRevisi => 'Digantikan revisi';

  @override
  String get stempelBelumTerbit => 'Belum terbit';

  @override
  String stempelSemantik(String kata) {
    return 'Status: $kata';
  }

  @override
  String get navLabBeranda => 'Beranda';

  @override
  String get navLabAntrean => 'Antrean';

  @override
  String get navLabAntreanSemantik => 'Antrean persetujuan';

  @override
  String get navLabKalibrasi => 'Kalibrasi';

  @override
  String get navLabArsip => 'Arsip';

  @override
  String get navLabLainnya => 'Lainnya';

  @override
  String get navLabProfil => 'Profil';

  @override
  String get navLabLencana => 'menunggu';

  @override
  String navLabTabHint(int nomor, int jumlah) {
    return 'Tab $nomor dari $jumlah';
  }

  @override
  String get bandingkanJudul => 'Bandingkan dengan isian asli';

  @override
  String get bandingkanTombol => 'Bandingkan dengan asli teknisi';

  @override
  String get bandingkanTanpaAsli =>
      'Lembar ini belum pernah dikoreksi — belum ada yang berubah.';

  @override
  String bandingkanRingkas(int berubah, int total) {
    return '$berubah dari $total isian berubah';
  }

  @override
  String get bandingkanAsli => 'Asli teknisi';

  @override
  String get bandingkanSekarang => 'Sekarang';

  @override
  String bandingkanDiubahOleh(String nama) {
    return 'Diubah oleh $nama';
  }

  @override
  String bandingkanAlasan(String alasan) {
    return 'Alasan: $alasan';
  }

  @override
  String bandingkanDibekukan(String waktu) {
    return 'Isian asli dibekukan $waktu';
  }

  @override
  String get bandingkanGagal => 'Perbandingan gagal dimuat.';

  @override
  String get bandingkanTidakAdaBerubah => 'Tidak ada isian yang berubah.';

  @override
  String bandingkanTidakBerubahJudul(int jumlah) {
    return '$jumlah isian tidak berubah';
  }

  @override
  String get telusuriJudul => 'Telusuri No. Sertifikat';

  @override
  String get telusuriCari => 'Ketik No. Sertifikat (min. 2 huruf)';

  @override
  String get telusuriPetunjuk =>
      'Ketik minimal 2 huruf nomor sertifikat, termasuk revisi seperti -R1.';

  @override
  String get telusuriKosong => 'Tidak ada sertifikat dengan nomor itu.';

  @override
  String get telusuriGagal => 'Pencarian gagal. Coba lagi.';

  @override
  String get telusuriStatusBerlaku => 'Terbit';

  @override
  String get telusuriStatusDitarik => 'Ditarik';

  @override
  String get telusuriStatusDigantikan => 'Digantikan';

  @override
  String get telusuriStatusDibatalkan => 'Dibatalkan';

  @override
  String get telusuriStatusBelumTerbit => 'Belum terbit';

  @override
  String telusuriTahap(String tahap) {
    return 'Tahap paket: $tahap';
  }

  @override
  String get telusuriLihatPaket => 'Lihat paket';

  @override
  String get telusuriBukaPdf => 'Buka PDF';

  @override
  String get tahapDiterima => 'Diterima';

  @override
  String get tahapDikalibrasi => 'Dikalibrasi';

  @override
  String get tahapMenungguPemeriksaan => 'Menunggu pemeriksaan admin';

  @override
  String get tahapMenungguPengesahan => 'Menunggu pengesahan';

  @override
  String get tahapSertifikatTerbit => 'Sertifikat terbit';

  @override
  String get tahapSiapDiambil => 'Siap diambil';

  @override
  String get tahapDiserahkan => 'Diserahkan';

  @override
  String get arsipBerkasDiubah => 'Nama berkas diubah.';

  @override
  String get jtUbahAksi => 'Ubah jatuh tempo';

  @override
  String get jtUbahJudul => 'Ubah jatuh tempo';

  @override
  String get jtUbahDampak => 'Dampaknya';

  @override
  String get jtUbahDampakSertifikat =>
      'Alat punya sertifikat aktif: tanggal yang tercetak di sertifikat berubah, jadi dibuat REVISI (-R1, -R2, ...). Sertifikat lama tetap tersimpan sebagai riwayat; jadwal alat ikut berubah setelah PDF revisi terbit.';

  @override
  String get jtUbahDampakJadwal =>
      'Alat tanpa sertifikat aktif bertanggal: hanya jadwal alat yang berubah, langsung, dan tercatat di jejak audit.';

  @override
  String get jtUbahTanggal => 'Tanggal jatuh tempo baru';

  @override
  String get jtUbahPilihTanggal => 'Pilih tanggal';

  @override
  String get jtUbahAlasan => 'Alasan';

  @override
  String get jtUbahAlasanMin => 'Alasan minimal 5 huruf.';

  @override
  String get jtUbahTanggalKosong => 'Pilih tanggal dulu.';

  @override
  String get jtUbahSimpan => 'Simpan';

  @override
  String get jtUbahBatal => 'Batal';

  @override
  String get jtUbahBerhasilJadwal => 'Jadwal jatuh tempo diubah.';

  @override
  String jtUbahBerhasilRevisi(String nomor) {
    return 'Dibuat revisi $nomor: tanggal tercetak di sertifikat berubah.';
  }

  @override
  String get sertRingNomor => 'Nomor';

  @override
  String get sertRingPelanggan => 'Pelanggan';

  @override
  String get sertRingAlat => 'Alat';

  @override
  String get sertRingBerlaku => 'Berlaku sampai';

  @override
  String get sertPdfGagal => 'PDF sertifikat gagal dimuat.';

  @override
  String get sertPdfLuring => 'Menampilkan salinan tersimpan (tanpa koneksi).';

  @override
  String kabarBaruJumlah(int n) {
    return '$n kabar baru';
  }

  @override
  String get kabarBaruKetuk => 'Ketuk untuk melihat';

  @override
  String get izinNotifJudul => 'Nyalakan notifikasi?';

  @override
  String get izinNotifIsi =>
      'Supaya kamu langsung tahu saat lembar kerja masuk, sesi disetujui atau perlu revisi, dan sertifikat terbit. Android akan meminta izinmu setelah ini.';

  @override
  String get izinNotifLanjut => 'Lanjut';

  @override
  String get izinNotifNanti => 'Nanti saja';

  @override
  String fotoReviewBelumDicek(int jumlah) {
    return '$jumlah angka kuning belum dicek. Adu dengan potongan fotonya, lalu ketuk tanda cek.';
  }

  @override
  String get fotoReviewTandaiDicek => 'Tandai sudah dicek';

  @override
  String get fotoReviewSudahDicek => 'Sudah dicek';

  @override
  String get fotoReviewIsiCepat => 'Isi cepat, satu per satu';

  @override
  String get fotoReviewKonfirmasiLanjut => 'Konfirmasi dan lanjut';

  @override
  String get fotoReviewTutupKeypad => 'Tutup keypad';

  @override
  String get fotoReviewKeypadHapus => 'Hapus satu karakter';

  @override
  String get fotoReviewKeypadMinus => 'Tanda minus';

  @override
  String get fotoReviewUsulanMesin => 'Usulan mesin: skor mentah, bukan persen';

  @override
  String fotoReviewSisaSel(int jumlah) {
    String _temp0 = intl.Intl.pluralLogic(
      jumlah,
      locale: localeName,
      other: 'Sisa $jumlah sel',
      one: 'Sisa 1 sel',
      zero: 'Semua sel sudah beres',
    );
    return '$_temp0';
  }

  @override
  String get lkAsliMemproses =>
      'Membaca foto di HP… foto tidak dikirim ke mana pun.';

  @override
  String get lkAsliBelumSiap =>
      'Formulir ini belum bisa dipindai. Isi manual dulu.';

  @override
  String get lkAsliGeometriBelumLengkap =>
      'Peta kotak formulir ini belum lengkap. Isi manual dulu.';

  @override
  String get pindaiAiGagal => 'Pembacaan AI gagal, coba lagi atau isi manual.';

  @override
  String get lkAsliKodeTidakTerbaca =>
      'Kode formulir (SIDIK-FM-CAL-xxxx) di pojok kanan bawah tidak terbaca. Foto seluruh lembar, tegak, cukup terang.';

  @override
  String lkAsliFormulirLain(String kode) {
    return 'Ini formulir lain ($kode), bukan formulir untuk alat ini. Pakai lembar yang benar atau isi manual.';
  }

  @override
  String get lkAsliRevisiTidakTerbaca =>
      'Revisi formulir tidak terbaca — foto ulang';

  @override
  String lkAsliRevisiBeda(String terbaca) {
    return 'Revisi formulir di foto ($terbaca) beda dengan yang dipegang sistem. Pakai formulir revisi terbaru atau isi manual.';
  }

  @override
  String lkAsliJangkarKurang(int jumlah) {
    return 'Tulisan cetak formulir yang terbaca terlalu sedikit ($jumlah) untuk meluruskan foto. Foto ulang seluruh lembar.';
  }

  @override
  String get lkAsliJangkarTidakMenyebar =>
      'Bagian formulir yang terbaca menumpuk di satu sisi. Pastikan seluruh lembar masuk frame, lalu foto ulang.';

  @override
  String lkAsliTerisi(int terisi) {
    return '$terisi sel terisi dari foto. Periksa lagi sebelum dikirim.';
  }

  @override
  String get lkAsliKondisiLingkungan => 'Kondisi lingkungan';

  @override
  String lkAsliTerisiCentangManual(int terisi) {
    return '$terisi isian terisi dari foto. Kotak centang (Thermohygro, standar dipakai) tetap diisi manual. Periksa lagi sebelum dikirim.';
  }

  @override
  String get lkAsliTakAdaSel => 'Tidak ada data lembar yang terbaca.';

  @override
  String get lkAsliTabelTakCocok =>
      'Tabel foto tidak cocok dengan formulir ini — isi manual atau foto ulang.';

  @override
  String lkAsliNilaiTakDitempatkan(int n) {
    return '$n nilai dari foto tidak bisa ditempatkan — cek manual.';
  }

  @override
  String get lkAsliGagalUmum =>
      'Foto gagal diproses. Isi manual atau coba foto ulang.';

  @override
  String get lkAsliFotoTerbalik =>
      'Lembar tampak terbalik di foto. Ulangi foto dengan lembar tegak.';

  @override
  String get lkAsliPembacaMati =>
      'Pembaca teks tidak jalan: tidak satu sel pun terbaca. Ulangi foto atau isi manual.';

  @override
  String get lkModulPembacaTeksDiunduh =>
      'Modul pembaca teks sedang diunduh Google Play Services dan butuh internet sekali. Sambungkan internet lalu coba lagi, atau isi manual.';

  @override
  String get lkModulPembacaQrDiunduh =>
      'Modul pembaca QR sedang diunduh Google Play Services dan butuh internet sekali. Sambungkan internet lalu coba lagi, atau isi manual.';

  @override
  String get lkGalatIzinKamera =>
      'Izin kamera ditolak. Ketuk tombol foto lagi lalu pilih Izinkan. Kalau dialog izin tidak muncul lagi, aktifkan Kamera di Pengaturan HP → Aplikasi → PT Sidik Calibration → Izin.';

  @override
  String get lkGalatKameraTidakAda =>
      'Kamera tidak ditemukan di HP ini. Isi angka secara manual.';

  @override
  String get lkGalatKameraSibuk =>
      'Kamera masih terbuka dari percobaan sebelumnya. Tunggu sebentar lalu coba lagi.';

  @override
  String get lkGalatTanpaPlayServices =>
      'Pembaca teks di HP butuh Google Play Services yang aktif dan terbaru. Perbarui Google Play Services lewat Play Store, atau isi angka secara manual.';

  @override
  String get lkGalatServerBelumTersambung =>
      'Server belum bisa dihubungi — mungkin sedang dinyalakan (bisa sampai 1–2 menit) atau sinyal lemah. Tunggu sebentar lalu coba lagi.';

  @override
  String get lkFotoTabelGagalUmum =>
      'Foto tabel gagal diproses. Coba foto ulang atau isi manual.';

  @override
  String get lkServerSedangDinyalakan =>
      'Server sedang dinyalakan, mohon tunggu…';

  @override
  String get lkFotoTertinggalJudul => 'Foto sebelumnya ditemukan';

  @override
  String get lkFotoTertinggalIsi =>
      'HP sempat menutup aplikasi saat kamera terbuka, tapi fotonya tersimpan. Pakai foto ini hanya kalau memang foto lembar ini; kalau ragu, ambil foto baru.';

  @override
  String get lkFotoTertinggalPakai => 'Pakai foto ini';

  @override
  String get lkFotoTertinggalBaru => 'Foto baru';

  @override
  String get lkKameraMemuat => 'Membuka kamera…';

  @override
  String get lkKameraTutup => 'Tutup kamera';

  @override
  String get lkKameraJepret => 'Ambil foto';

  @override
  String get lkKameraJepretGagal =>
      'Foto gagal diambil. Ketuk tombol foto sekali lagi.';

  @override
  String get lkKameraSenterNyalakan => 'Nyalakan senter';

  @override
  String get lkKameraSenterMatikan => 'Matikan senter';

  @override
  String get lkKameraSenterTidakAda =>
      'HP ini tidak punya senter yang bisa dinyalakan dari aplikasi.';

  @override
  String get lkKameraIzinJudul => 'Izin kamera diperlukan';

  @override
  String get lkKameraIzinLangkah =>
      'Kamera dipakai untuk memotret lembar kerja; fotonya dibaca di HP ini dan tidak diunggah. Ketuk Coba lagi lalu pilih Izinkan. Kalau dialog izin tidak muncul lagi, aktifkan Kamera di Pengaturan HP → Aplikasi → PT Sidik Calibration → Izin.';

  @override
  String get lkKameraCobaLagi => 'Coba lagi';

  @override
  String get lkKameraBantuanAlas =>
      'Letakkan lembar di atas alas gelap atau kontras, lalu pastikan seluruh halaman terlihat di dalam bingkai. Ketuk lembar untuk memfokuskan.';

  @override
  String get lkKameraTipGelapNyalakanSenter =>
      'Terlalu gelap. Nyalakan senter (ikon senter di dekat tombol foto).';

  @override
  String get lkKameraTipGelapTambahCahaya =>
      'Masih terlalu gelap. Cari tempat yang lebih terang.';

  @override
  String get lkKameraTipBuram =>
      'Gambar buram. Tahan HP agar diam, lalu ketuk lembar untuk fokus.';

  @override
  String get lkKameraTipBuramGerak =>
      'Gambar tersapu karena HP bergerak. Tahan HP diam sebelum menekan tombol foto.';

  @override
  String get lkKameraTipBayangan =>
      'Ada bayangan di lembar. Geser HP atau tangan supaya cahaya merata.';

  @override
  String get lkKameraTipAgakGelap =>
      'Agak gelap. Senter atau cahaya tambahan membantu bacaan.';

  @override
  String get lkKameraBantuanAlasTabel =>
      'Letakkan lembar di atas alas gelap atau kontras, lalu pastikan seluruh tabel yang difoto terlihat di dalam bingkai. Ketuk lembar untuk memfokuskan.';

  @override
  String get lkKameraTipTerpotongTabel =>
      'Seluruh tabel harus terlihat. Mundurkan HP sampai keempat sisi tabel masuk bingkai.';

  @override
  String get lkKameraPetunjukMati =>
      'Petunjuk otomatis tidak tersedia di HP ini. Pastikan lembar terang, tajam, dan utuh di dalam bingkai sebelum memotret.';

  @override
  String get lkKameraTipSilau =>
      'Terlalu silau. Geser posisi HP atau matikan senter sampai pantulan hilang.';

  @override
  String get lkKameraTipTerpotong =>
      'Seluruh halaman harus terlihat. Mundurkan HP sampai keempat sisi kertas masuk bingkai.';

  @override
  String get lkFotoUlang => 'Foto ulang';

  @override
  String get lkFotoUlangJudul => 'Foto belum bisa dipakai';

  @override
  String get lkFotoUlangTutup => 'Tutup';

  @override
  String get lkAsliHalamanTerpotong =>
      'Halaman terpotong atau tidak masuk semuanya. Potret SELURUH halaman: keempat sudut kertas dan kode formulir di pojok kanan bawah harus terlihat di dalam bingkai, dengan lembar di atas alas gelap supaya tepinya jelas.';

  @override
  String get aturanAsliBukanAngka => 'Bukan angka desimal biasa; ketik sendiri';

  @override
  String get aturanAsliDesimal =>
      'Jumlah desimal tidak cocok dengan resolusi neraca';

  @override
  String get aturanAsliStandarNominal => 'Standard jauh dari nominal keping';

  @override
  String get aturanAsliMpeBelumAda =>
      'MPE kelas belum tersedia, dipakai batas kasar 1%';

  @override
  String get aturanAsliDuaUut =>
      'Dua pembacaan UUT di kolom ini berselisih terlalu jauh';

  @override
  String get aturanAsliBlokTidakLengkap =>
      'Kolom tidak lengkap: sel ini kosong padahal sel lain di kolom yang sama terisi';

  @override
  String get lkAsliPilihAlatDulu =>
      'Pilih alatnya dulu, lalu ketuk tombol kamera \"Foto worksheet\" di atas lembar.';

  @override
  String pembaruanWindowsSiap(String versi) {
    return 'Versi $versi siap — mulai ulang untuk memasang';
  }

  @override
  String get pembaruanWindowsKeterangan =>
      'Simpan pekerjaan dulu. Aplikasi akan tertutup lalu terbuka lagi dengan versi baru.';

  @override
  String get pembaruanWindowsMulaiUlang => 'Mulai ulang sekarang';

  @override
  String get pembaruanWindowsNanti =>
      'Nanti — dipasang saat aplikasi dibuka lagi';

  @override
  String get pembaruanWindowsGagal =>
      'Pembaruan belum bisa dipasang. Tutup lalu buka lagi aplikasinya untuk mencoba lagi.';

  @override
  String get alurAcuanJudul => 'Versi data acuan';

  @override
  String get alurAcuanKelolaSub =>
      'Ajukan, simulasikan, dan aktifkan versi data acuan';

  @override
  String get alurAcuanBuka => 'Alur versi';

  @override
  String get alurAcuanKosong => 'Belum ada versi data.';

  @override
  String get alurAcuanBacaSajaJudul => 'Baca saja di Sidik Studio';

  @override
  String get alurAcuanBacaSajaKet =>
      'Ajukan, simulasi, tolak, dan aktifkan dilakukan dari aplikasi lab oleh admin atau super admin. Pengaktifan wajib oleh orang kedua — bukan yang mengimpor master, menyunting, atau mengajukan draf.';

  @override
  String get alurAcuanSimulasiJudul => 'Simulasi';

  @override
  String get alurAcuanSimBelumAda => 'Belum dijalankan';

  @override
  String get alurAcuanSimTerbaru => 'Terbaru';

  @override
  String get alurAcuanSimKedaluwarsa => 'Kedaluwarsa — jalankan ulang';

  @override
  String get alurAcuanSimGagal => 'Gagal';

  @override
  String alurAcuanRingkasan(
    int total,
    int berubah,
    int cetak,
    int terbit,
    int vonis,
    int gagal,
  ) {
    return '$total sesi · $berubah berubah · $cetak cetak berubah · $terbit sudah terbit · $vonis vonis berubah · $gagal gagal';
  }

  @override
  String alurAcuanBersama(int n) {
    return '$n data bersama antar varian master berubah';
  }

  @override
  String get alurAcuanWajibDiakui => 'Wajib diakui saat aktifkan';

  @override
  String get alurAcuanButirTerbit => 'Angka cetak sertifikat TERBIT berubah';

  @override
  String get alurAcuanButirBersama =>
      'Data bersama antar varian master berubah';

  @override
  String get alurAcuanButirSesiGagal => 'Ada sesi yang gagal disimulasikan';

  @override
  String get alurAcuanLihatLaporan => 'Lihat laporan simulasi';

  @override
  String alurAcuanLog(int n) {
    return 'Log ($n)';
  }

  @override
  String get alurAcuanAksiDibuat => 'Dibuat';

  @override
  String get alurAcuanAksiAjukan => 'Diajukan';

  @override
  String get alurAcuanAksiSimulasi => 'Disimulasikan';

  @override
  String get alurAcuanAksiSahkan => 'Diaktifkan';

  @override
  String get alurAcuanAksiTolak => 'Ditolak';

  @override
  String get alurAcuanAksiBuang => 'Dibuang';

  @override
  String get alurAcuanAksiPensiun => 'Dipensiunkan';

  @override
  String alurAcuanOleh(int id) {
    return 'pengguna #$id';
  }

  @override
  String get alurAcuanAjukan => 'Ajukan';

  @override
  String get alurAcuanJalankanSimulasi => 'Jalankan simulasi';

  @override
  String get alurAcuanTolak => 'Tolak';

  @override
  String get alurAcuanAktifkan => 'Aktifkan';

  @override
  String get alurAcuanAlasan => 'Alasan';

  @override
  String get alurAcuanAlasanMin => 'Minimal 10 karakter.';

  @override
  String get alurAcuanRujukan => 'Rujukan (opsional)';

  @override
  String get alurAcuanTambahRujukan => 'Tambah rujukan';

  @override
  String get alurAcuanHapusRujukan => 'Hapus rujukan';

  @override
  String get alurAcuanRujukanJenis => 'Jenis';

  @override
  String get alurAcuanRujukanNilai => 'Nilai';

  @override
  String get alurAcuanRujukanNilaiWajib => 'Isi nilainya atau hapus barisnya.';

  @override
  String get alurAcuanJenisSertifikatStandar => 'Sertifikat standar';

  @override
  String get alurAcuanJenisIk => 'Instruksi kerja';

  @override
  String get alurAcuanJenisLampiran => 'Lampiran';

  @override
  String get alurAcuanJenisSelMaster => 'Sel master';

  @override
  String get alurAcuanJenisLain => 'Lainnya';

  @override
  String get alurAcuanKirim => 'Kirim';

  @override
  String get alurAcuanBatal => 'Batal';

  @override
  String get alurAcuanSimulasiKonfirmasi =>
      'Hitung ulang semua sesi tersimpan profil ini dengan versi ini? Tidak ada data lab yang ditulis.';

  @override
  String get alurAcuanTolakKet =>
      'Draf dibuang; versi yang sudah diajukan ditolak. Tercatat di log.';

  @override
  String get alurAcuanBerlakuMulai => 'Berlaku mulai';

  @override
  String get alurAcuanUbahTanggal => 'Ubah tanggal';

  @override
  String get alurAcuanSandi => 'Sandi Anda (konfirmasi)';

  @override
  String get alurAcuanSandiWajib => 'Sandi wajib diisi.';

  @override
  String get alurAcuanCatatan => 'Catatan (opsional)';

  @override
  String get alurAcuanPengakuanJudul =>
      'Pengakuan (alasan per butir, min. 10 karakter)';

  @override
  String get alurAcuanAktifkanKet =>
      'Versi aktif sebelumnya pensiun sehari sebelum tanggal ini. Sesi yang sudah berstempel tetap memakai versinya.';

  @override
  String get alurAcuanSimulasiHarusTerbaru =>
      'Simulasi terakhir belum terbaru. Jalankan simulasi ulang sebelum mengaktifkan.';

  @override
  String alurAcuanSuksesAjukan(int nomor) {
    return 'v$nomor diajukan.';
  }

  @override
  String get alurAcuanSuksesSimulasi => 'Simulasi selesai.';

  @override
  String alurAcuanSuksesTolak(int nomor) {
    return 'v$nomor ditolak.';
  }

  @override
  String alurAcuanSuksesAktifkan(int nomor) {
    return 'v$nomor diaktifkan.';
  }

  @override
  String get alurAcuanGalatStatus =>
      'Status versi ini sudah berubah. Muat ulang lalu coba lagi.';

  @override
  String get alurAcuanGalatJenis => 'Alur ini baru untuk versi data (lapis 1).';

  @override
  String get alurAcuanGalatHanyaSuperAdmin =>
      'Versi yang sudah diajukan hanya bisa ditolak super admin.';

  @override
  String get alurAcuanGalatPengesahIkut =>
      'Anda ikut membuat versi ini (mengimpor master, menyunting, atau mengajukan). Pengaktifan harus oleh orang lain.';

  @override
  String get alurAcuanGalatBerlakuLampau =>
      'Tanggal berlaku tidak boleh sebelum hari ini.';

  @override
  String get alurAcuanGalatSimulasiBelumAda =>
      'Jalankan simulasi dulu; versi tidak boleh aktif sebelum dampaknya ditinjau.';

  @override
  String get alurAcuanGalatSimulasiKedaluwarsa =>
      'Isi versi, atau sesi/sertifikat terbit profil ini, berubah sesudah simulasi terakhir. Jalankan simulasi ulang.';

  @override
  String get alurAcuanGalatSimulasiGagal =>
      'Simulasi terakhir gagal. Jalankan ulang.';

  @override
  String alurAcuanGalatPengakuan(String butir) {
    return 'Pengakuan wajib (min. 10 karakter) untuk: $butir';
  }

  @override
  String get alurAcuanGalatRentang =>
      'Ada versi aktif lain yang berlaku mulai tanggal ini atau sesudahnya. Pilih tanggal lebih akhir.';

  @override
  String get alurAcuanGalatSandi => 'Sandi konfirmasi salah.';

  @override
  String get alurAcuanGalatBukanAplikasi =>
      'Aplikasi ini tidak boleh mengubah versi data acuan. Gunakan aplikasi lab.';

  @override
  String get alurAcuanGalatTidakBerwenang =>
      'Anda tidak berwenang melakukan ini.';

  @override
  String get alurAcuanGalatTidakDitemukan =>
      'Versi tidak ditemukan atau tidak tersedia untuk Anda.';

  @override
  String get alurAcuanGalatTerlaluSering =>
      'Terlalu sering. Tunggu sebentar lalu coba lagi.';

  @override
  String get alurAcuanGalatIsian =>
      'Isian ditolak server. Periksa lagi lalu coba lagi.';

  @override
  String get alurAcuanGalatKoneksi =>
      'Server tidak terjangkau. Periksa koneksi lalu coba lagi.';

  @override
  String get alurAcuanGalatUmum => 'Aksi gagal. Coba lagi.';

  @override
  String simAcuanJudul(int nomor) {
    return 'Laporan simulasi v$nomor';
  }

  @override
  String get simAcuanBelumAda => 'Versi ini belum disimulasikan.';

  @override
  String get simAcuanHanyaBerubah => 'Hanya yang berubah';

  @override
  String get simAcuanTidakAdaBerubah => 'Tidak ada sesi yang berubah.';

  @override
  String get simAcuanBerubah => 'Berubah';

  @override
  String get simAcuanCetakBerubah => 'Angka cetak berubah';

  @override
  String get simAcuanVonisBerubah => 'Vonis berubah';

  @override
  String get simAcuanGagal => 'Gagal';

  @override
  String get simAcuanTidakBerubah => 'Tidak berubah';

  @override
  String simAcuanSertifikatTerbit(String nomor) {
    return 'Sertifikat terbit: $nomor';
  }

  @override
  String get simAcuanTabelCetak => 'Tercetak di sertifikat';

  @override
  String get simAcuanTabelSelisih => 'Nilai hitung';

  @override
  String get simAcuanKolomTitik => 'Titik';

  @override
  String get simAcuanKolomKolom => 'Kolom';

  @override
  String get simAcuanKolomLama => 'Lama';

  @override
  String get simAcuanKolomBaru => 'Baru';

  @override
  String get simAcuanKolomSelisih => 'Selisih';

  @override
  String simAcuanTitikTidakTerhitung(String titik) {
    return 'Titik $titik hanya terhitung di satu sisi';
  }

  @override
  String simAcuanPembanding(String versi) {
    return 'Dibandingkan dengan $versi';
  }

  @override
  String get simAcuanBersamaJudul => 'Data bersama antar varian';

  @override
  String simAcuanMasterLain(String nama) {
    return 'Master varian lain: $nama';
  }

  @override
  String get simAcuanSesiJudul => 'Sesi';

  @override
  String get titikSesiJudul => 'Titik ukur';

  @override
  String titikSesiJudulSatuan(String satuan) {
    return 'Titik ukur ($satuan)';
  }

  @override
  String get titikSesiKeterangan =>
      'Disimpan di server — semua perangkat melihat titik yang sama. Titik tidak dihapus: nonaktifkan dengan alasan; pembacaannya tetap tersimpan.';

  @override
  String titikSesiAktifRingkas(int aktif, int maks) {
    return '$aktif aktif (maks. $maks)';
  }

  @override
  String titikSesiPengulangan(int n, int min, int maks) {
    return 'Pengulangan: $n× (boleh $min–$maks; ubah dari menu jumlah kotak di atas)';
  }

  @override
  String titikSesiPengulanganDipatok(int n) {
    return 'Pengulangan dipatok lembar: $n×';
  }

  @override
  String get titikSesiKosong => 'Belum ada titik. Tekan Tambah buat mulai.';

  @override
  String get titikSesiTambah => 'Tambah';

  @override
  String get titikSesiTambahJudul => 'Tambah titik';

  @override
  String get titikSesiNominal => 'Nominal';

  @override
  String titikSesiNominalSatuan(String satuan) {
    return 'Nominal ($satuan)';
  }

  @override
  String get titikSesiAsalProfil => 'Bawaan lembar';

  @override
  String get titikSesiAsalTeknisi => 'Teknisi';

  @override
  String get titikSesiAsalPelanggan => 'Permintaan pelanggan';

  @override
  String get titikSesiAlasanPelanggan =>
      'Dasar permintaan (mis. nomor PO, min. 5 huruf)';

  @override
  String get titikSesiAlasanOpsional => 'Catatan (opsional)';

  @override
  String get titikSesiDenganSebelum =>
      'Juga dibaca sebelum adjustment (as-found)';

  @override
  String get titikSesiFaseSebelumRingkas => 'dengan as-found';

  @override
  String get titikSesiTerkunciPertama => 'titik pertama, wajib aktif';

  @override
  String titikSesiNonaktifLabel(String alasan) {
    return 'nonaktif — $alasan';
  }

  @override
  String get titikSesiAksi => 'Aksi titik';

  @override
  String get titikSesiUbah => 'Ubah nominal';

  @override
  String titikSesiUbahJudul(String nominal) {
    return 'Ubah nominal $nominal';
  }

  @override
  String get titikSesiNonaktifkan => 'Nonaktifkan';

  @override
  String titikSesiNonaktifkanJudul(String nominal) {
    return 'Nonaktifkan titik $nominal';
  }

  @override
  String get titikSesiNonaktifkanPesan =>
      'Pembacaannya TIDAK dihapus — tetap tersimpan dan terlihat di jejak, tapi tidak dihitung dan tidak tercetak di sertifikat.';

  @override
  String get titikSesiAlasan => 'Alasan (min. 5 huruf)';

  @override
  String get titikSesiAktifkan => 'Aktifkan lagi';

  @override
  String get titikSesiDiLuarCmc =>
      'Di luar cakupan CMC akreditasi — sertifikat tertahan sampai titik ini diberi justifikasi atau dinonaktifkan.';

  @override
  String get titikSesiDiLuarCmcBerjustifikasi =>
      'Di luar cakupan CMC, sudah dijustifikasi — admin melihat peringatan.';

  @override
  String get titikSesiJustifikasi => 'Justifikasi CMC';

  @override
  String titikSesiJustifikasiJudul(String nominal) {
    return 'Justifikasi CMC titik $nominal';
  }

  @override
  String titikSesiJustifikasiTerisi(String teks) {
    return 'justifikasi: $teks';
  }

  @override
  String get titikSesiBatal => 'Batal';

  @override
  String get titikSesiSimpan => 'Simpan';

  @override
  String titikSesiTakDidukung(String alasan) {
    return 'Pengaturan titik ukur sesi belum tersedia untuk lembar ini: $alasan';
  }

  @override
  String get titikSesiKonflik =>
      'Titik ukur sesi ini sudah diubah dari perangkat lain. Titik terbaru sudah dimuat dan pembacaanmu tetap di layar. Periksa titiknya, ulangi perubahanmu, lalu simpan lagi.';

  @override
  String get titikSesiDiperbaruiPerangkatLain =>
      'Titik ukur diperbarui dari perangkat lain.';

  @override
  String titikSesiDitolak(String pesan) {
    return 'Titik ukur ditolak: $pesan';
  }

  @override
  String titikSesiPengulanganKurang(int n) {
    return 'Pengulangan tidak bisa di bawah $n: pembacaan sampai pengulangan ke-$n sudah tersimpan dan tidak pernah dihapus.';
  }

  @override
  String get titikSesiGalatTabel => 'Tabel titik ini tidak ada di lembar.';

  @override
  String get titikSesiGalatTidakBolehTambah =>
      'Lembar ini tidak menerima titik di luar nominal kertasnya.';

  @override
  String get titikSesiGalatKembar =>
      'Nominal itu sudah dipakai titik lain (aktif maupun nonaktif).';

  @override
  String get titikSesiGalatAktifPenuh =>
      'Titik aktif sudah maksimal. Nonaktifkan titik lain dulu.';

  @override
  String get titikSesiGalatAktifMinimum =>
      'Titik aktif sudah paling sedikit untuk lembar ini.';

  @override
  String get titikSesiGalatTotalPenuh =>
      'Paling banyak 60 titik per sesi, termasuk yang nonaktif.';

  @override
  String get titikSesiGalatAlasanPendek =>
      'Alasan wajib diisi, minimal 5 huruf.';

  @override
  String get titikSesiGalatAlasanPelanggan =>
      'Titik permintaan pelanggan wajib menyebut dasarnya (min. 5 huruf), mis. nomor PO.';

  @override
  String get titikSesiGalatTidakBolehNonaktif =>
      'Titik di lembar ini tidak bisa dinonaktifkan.';

  @override
  String get titikSesiGalatPertama =>
      'Titik pertama tidak bisa dinonaktifkan — besaran sesi dibaca dari titik pertama.';

  @override
  String get titikSesiGalatPunyaPembacaan =>
      'Titik ini sudah punya pembacaan, nominalnya tidak bisa diubah. Nonaktifkan titiknya, lalu tambah titik baru.';

  @override
  String get titikSesiGalatDipatok =>
      'Nominal titik ini dipatok kertas lembar.';

  @override
  String get titikSesiGalatFase =>
      'Fase sebelum adjustment tidak tersedia di lembar ini.';

  @override
  String get titikSesiGalatTidakAda => 'Titik tidak ditemukan.';

  @override
  String get titikSesiGalatBarisPenuh => 'Semua baris set point sudah terisi.';

  @override
  String get titikSesiGalatAngka => 'Nominal belum terbaca sebagai angka.';

  @override
  String titikSesiBentrokJudul(String nominal) {
    return 'Titik $nominal dinonaktifkan dari perangkat lain';
  }

  @override
  String titikSesiBentrokPesan(String alasan) {
    return 'Alasan: $alasan. Titik ini punya angka di HP ini yang belum tersimpan, dan titik nonaktif tidak boleh menerima pembacaan baru. Pilih yang mau dilakukan.';
  }

  @override
  String get titikSesiBentrokAktifkan => 'Aktifkan lagi titik ini';

  @override
  String get titikSesiBentrokBuang =>
      'Buang angka yang belum tersimpan di titik ini';

  @override
  String get undangAnggota => 'Undang anggota';

  @override
  String undangJudul(String perusahaan) {
    return 'Undang anggota ke $perusahaan';
  }

  @override
  String get undangEmail => 'Email anggota';

  @override
  String get undangEmailKosong => 'Isi alamat email.';

  @override
  String get undangEmailTidakValid => 'Alamat email tidak valid.';

  @override
  String get undangPeran => 'Peran';

  @override
  String get undangPeranPic => 'PIC utama';

  @override
  String get undangPeranStaf => 'Staf';

  @override
  String get undangKirim => 'Kirim undangan';

  @override
  String get undangBatal => 'Batal';

  @override
  String get undangGagalUmum => 'Undangan gagal dikirim. Coba lagi.';

  @override
  String get undangKodeJudul => 'Kode undangan';

  @override
  String undangKodeUntuk(String email) {
    return 'Untuk $email';
  }

  @override
  String get undangSalin => 'Salin';

  @override
  String get undangDisalin => 'Kode disalin';

  @override
  String undangBerlaku(String tanggal) {
    return 'Berlaku sampai $tanggal';
  }

  @override
  String get undangPeringatan =>
      'Salin sekarang — kode tidak bisa dilihat lagi. Berlaku 7 hari. Undangan baru ke email yang sama membatalkan kode lama.';

  @override
  String get undangPetunjukPelanggan =>
      'Di app SIDIK Pelanggan: Masuk → Pakai kode undangan';

  @override
  String get undangTanpaKode =>
      'Undangan dibuat, tetapi kode belum tersedia di versi server ini — gunakan panel.';

  @override
  String get undangTutup => 'Selesai';

  @override
  String get rskJudul => 'Ringkasan sebelum kirim';

  @override
  String rskTahanPesan(int jumlah) {
    return 'Belum bisa dikirim: ada $jumlah hal wajib yang harus dibereskan dulu. Ketuk salah satunya untuk melompat ke sana.';
  }

  @override
  String get rskPeringatanPesan =>
      'Lihat dulu hal-hal ini sebelum kirim. Kamu tetap boleh mengirim apa adanya.';

  @override
  String get rskBagianWajib => 'Wajib dibereskan';

  @override
  String get rskBagianPeringatan => 'Sebaiknya dicek';

  @override
  String rskIdentitasKosong(String label) {
    return '$label masih kosong. Isian ini tercetak di sertifikat.';
  }

  @override
  String rskOcrPerluDicek(int jumlah) {
    return '$jumlah isian bacaan kamera belum dicek. Cek satu per satu dengan alatnya; kirim final ditahan sampai semuanya dicek.';
  }

  @override
  String rskTitikTerisi(int terisi, int total) {
    return 'Titik terisi: $terisi dari $total';
  }

  @override
  String get rskKembali => 'Kembali';

  @override
  String get rskKirim => 'Kirim';

  @override
  String get rskTetapKirim => 'Tetap kirim';

  @override
  String get rskLompatKet => 'Ketuk untuk menuju kolom ini';

  @override
  String get rskTidakBisaLompat =>
      'Kolom itu belum ketemu di layar. Gulir sendiri ke sana.';

  @override
  String get kelolaGrupPengawasan => 'Pengawasan';

  @override
  String get buatTekJudul => 'Buat akun teknisi';

  @override
  String get buatTekSub => 'Akun login baru untuk teknisi, langsung aktif';

  @override
  String get buatTekHanyaAdmin => 'Cuma admin yang bisa bikin akun teknisi.';

  @override
  String get buatTekIntro =>
      'Akun langsung aktif dengan peran Teknisi. Orangnya login pakai ID pegawai atau email. Sandi awal disampaikan langsung ke orangnya.';

  @override
  String get buatTekNama => 'Nama lengkap';

  @override
  String get buatTekEmployeeId => 'ID pegawai';

  @override
  String get buatTekEmail => 'Email';

  @override
  String get buatTekDepartment => 'Departemen (opsional)';

  @override
  String get buatTekPassword => 'Sandi awal';

  @override
  String get buatTekPasswordHelper =>
      'Minimal 8 karakter. Tidak ditampilkan lagi setelah akun dibuat.';

  @override
  String get buatTekPasswordUlang => 'Ulangi sandi awal';

  @override
  String get buatTekSimpan => 'Buat akun';

  @override
  String get buatTekNamaKosong => 'Nama wajib diisi.';

  @override
  String get buatTekEmployeeIdKosong => 'ID pegawai wajib diisi.';

  @override
  String get buatTekEmployeeIdAt =>
      'ID pegawai tidak boleh memuat @. Saat login, tanda @ dibaca sebagai email.';

  @override
  String get buatTekEmailKosong => 'Email wajib diisi.';

  @override
  String get buatTekEmailSalah => 'Format email belum benar.';

  @override
  String get buatTekPasswordPendek => 'Sandi minimal 8 karakter.';

  @override
  String get buatTekPasswordBeda => 'Kedua sandi belum sama.';

  @override
  String get buatTekGagal => 'Akun belum dibuat. Coba lagi.';

  @override
  String buatTekBerhasil(String nama, String employeeId) {
    return 'Akun teknisi $nama dibuat (ID pegawai $employeeId). Sampaikan sandi awalnya langsung ke orangnya, sandi tidak ditampilkan lagi.';
  }

  @override
  String get auditJudul => 'Riwayat perubahan';

  @override
  String get auditSub => 'Siapa mengubah apa, kapan, dari berapa ke berapa';

  @override
  String get auditHanyaAdmin => 'Cuma admin yang bisa lihat riwayat perubahan.';

  @override
  String get auditBacaSaja =>
      'Hanya baca. Riwayat tidak bisa diubah dari sini.';

  @override
  String get auditFilter => 'Filter';

  @override
  String get auditFilterJudul => 'Saring riwayat';

  @override
  String get auditFilterAksi => 'Aksi';

  @override
  String get auditSemua => 'Semua';

  @override
  String get auditAksiDibikin => 'Dibuat';

  @override
  String get auditAksiDiubah => 'Diubah';

  @override
  String get auditAksiDihapus => 'Dihapus';

  @override
  String get auditAksiDipulihkan => 'Dipulihkan';

  @override
  String get auditFilterTipe => 'Jenis data (nama tabel)';

  @override
  String get auditFilterTipeHint => 'mis. standards';

  @override
  String get auditFilterId => 'ID data';

  @override
  String get auditFilterDari => 'Dari tanggal';

  @override
  String get auditFilterSampai => 'Sampai tanggal';

  @override
  String get auditPilihTanggal => 'Pilih tanggal';

  @override
  String get auditTerapkan => 'Terapkan';

  @override
  String get auditReset => 'Reset';

  @override
  String get auditKosong => 'Tidak ada riwayat untuk penyaring ini.';

  @override
  String get auditGagalMuat => 'Riwayat belum bisa dimuat.';

  @override
  String get auditCobaLagi => 'Coba lagi';

  @override
  String get auditMuatLagi => 'Muat lebih banyak';

  @override
  String get auditMuatGagal => 'Halaman berikutnya gagal dimuat. Coba lagi.';

  @override
  String auditOleh(String nama) {
    return 'oleh $nama';
  }

  @override
  String get auditOlehSistem => 'oleh sistem (otomatis)';

  @override
  String auditEntitas(String tipe, String id) {
    return '$tipe #$id';
  }

  @override
  String get auditTanpaRincian => 'Tidak ada rincian kolom untuk aksi ini.';

  @override
  String get auditNilaiKosong => '(kosong)';

  @override
  String get auditNilaiDisembunyikan => '(disembunyikan)';

  @override
  String get auditSebelum => 'Sebelum';

  @override
  String get auditSesudah => 'Sesudah';

  @override
  String get auditCatatan => 'Catatan';

  @override
  String get auditTutup => 'Tutup';

  @override
  String get logoOrgJudul => 'Logo kop sertifikat';

  @override
  String get logoOrgSub =>
      'Logo lab yang dicetak di kop sertifikat (PNG atau JPG)';

  @override
  String get logoOrgHanyaAdmin => 'Cuma admin yang bisa atur logo.';

  @override
  String get logoOrgInfo =>
      'Logo ini dicetak di kop sertifikat. Format PNG atau JPG, maksimal 2 MB. WEBP dan GIF tidak bisa dicetak di PDF.';

  @override
  String get logoOrgBelum =>
      'Belum ada logo khusus. Kop sertifikat memakai logo bawaan.';

  @override
  String get logoOrgUnggah => 'Unggah logo';

  @override
  String get logoOrgGanti => 'Ganti logo';

  @override
  String get logoOrgHapus => 'Hapus logo';

  @override
  String get logoOrgTerunggah => 'Logo diunggah.';

  @override
  String get logoOrgTerhapus => 'Logo dihapus. Kop memakai logo bawaan.';

  @override
  String get logoOrgHapusJudul => 'Hapus logo?';

  @override
  String get logoOrgHapusIsi =>
      'Kop sertifikat berikutnya memakai logo bawaan. Kamu bisa unggah logo lagi kapan saja.';

  @override
  String get logoOrgTerlaluBesar =>
      'Berkas lebih dari 2 MB. Pilih logo yang lebih kecil.';

  @override
  String get logoOrgGagalMuat => 'Logo belum bisa dimuat.';

  @override
  String get logoOrgRetry => 'Coba lagi';

  @override
  String get logoOrgGagal => 'Aksi logo gagal. Coba lagi.';

  @override
  String get logoOrgPratinjauGagal => 'Gambar logo tidak bisa ditampilkan.';

  @override
  String get jlJudul => 'Jenis lembar';

  @override
  String jlKodeTerbaca(String kode) {
    return 'Kode formulir terbaca: $kode';
  }

  @override
  String get jlKodeTidakTerbaca =>
      'Kode formulir tidak terbaca. Pilih jenis lembar sendiri.';

  @override
  String jlKodeTakDikenal(String kode) {
    return 'Kode formulir ini ($kode) tidak ada di daftar lembar. Pilih jenis lembar sendiri.';
  }

  @override
  String jlBeberapaKode(String kode) {
    return 'Terbaca beberapa kode formulir ($kode). Pilih jenis lembar sendiri.';
  }

  @override
  String get jlBeberapaJenis =>
      'Kode ini dipakai beberapa jenis lembar. Pilih yang sesuai dengan alat Anda.';

  @override
  String get jlSatuJenis => 'Usulan jenis lembar. Ganti kalau tidak sesuai.';

  @override
  String get jlDariJudul =>
      'Usulan dari judul tercetak saja (kode tidak terbaca). Periksa lagi.';

  @override
  String get jlPilihManual => 'Pilih jenis lembar manual';

  @override
  String get jlPakai => 'Pakai jenis lembar ini';

  @override
  String get jlCatatan =>
      'Ini hanya petunjuk. Anda yang menentukan jenis lembar; tidak ada yang terisi sebelum Anda konfirmasi.';

  @override
  String get jlDaftarManual => 'Semua jenis lembar';

  @override
  String get pindaiLembarTombol => 'Pindai lembar kerja';

  @override
  String get pindaiLembarKeterangan =>
      'Foto lembarnya: jenisnya dikenali dan isinya terisi sebagai saran, tinggal Anda periksa';

  @override
  String get pindaiLembarMembaca => 'Mengenali jenis lembar...';

  @override
  String get pindaiFotoBuram => 'Foto buram — ulangi?';

  @override
  String get pindaiFotoGelap => 'Foto gelap — ulangi?';

  @override
  String get pindaiFotoSilau => 'Foto silau — ulangi?';

  @override
  String get pindaiFotoUlangi => 'Ulangi';

  @override
  String get pindaiFotoTetapKirim => 'Tetap kirim';

  @override
  String get pindaiLembarButuhKoneksi =>
      'Daftar jenis lembar butuh koneksi. Coba lagi atau mulai manual.';

  @override
  String get gwJudul => 'Garis waktu arsip';

  @override
  String get gwCariHint => 'Cari no. seri, no. sertifikat, atau no. order';

  @override
  String get gwCariHapus => 'Hapus pencarian';

  @override
  String get gwCariMinHuruf => 'Ketik minimal 2 karakter untuk mencari.';

  @override
  String get gwSemuaPt => 'Semua PT';

  @override
  String get gwFilterTanggal => 'Tanggal kalibrasi';

  @override
  String get gwHapusFilter => 'Hapus semua saringan';

  @override
  String get gwPilihPt => 'Pilih pelanggan (PT)';

  @override
  String get gwCariPtHint => 'Cari nama PT';

  @override
  String get gwPtKosong => 'PT tidak ditemukan.';

  @override
  String get gwPtGagal => 'Gagal memuat daftar PT.';

  @override
  String get gwPilihRentang => 'Pilih rentang tanggal kalibrasi';

  @override
  String get gwAkar => 'Semua tahun';

  @override
  String gwJumlahDokumen(int jumlah) {
    return '$jumlah dokumen';
  }

  @override
  String gwTotalDokumen(int jumlah) {
    return 'Total $jumlah dokumen';
  }

  @override
  String get gwKosong => 'Belum ada dokumen di sini.';

  @override
  String gwHasilKosong(String kata) {
    return 'Tidak ada hasil untuk \"$kata\".';
  }

  @override
  String get gwHasilKosongFilter =>
      'Tidak ada sesi yang cocok dengan saringan ini.';

  @override
  String get gwHasilKosongSaran =>
      'Periksa ejaannya, atau coba nomor seri, nomor sertifikat, atau nomor order yang lain.';

  @override
  String gwHasilTotal(int jumlah) {
    return '$jumlah sesi cocok';
  }

  @override
  String get gwGabungSeri =>
      'Satu baris per alat. Sesi lain dari alat yang sama dilipat; yang tampil sertifikat terbit terbaru.';

  @override
  String gwSesiLain(int jumlah) {
    return '$jumlah sesi lain alat ini';
  }

  @override
  String get gwTutupRiwayatLain => 'Tutup sesi lain';

  @override
  String get gwMuatLagi => 'Muat lebih banyak';

  @override
  String get gwMuatLagiGagal =>
      'Gagal memuat halaman berikutnya. Ketuk untuk mencoba lagi.';

  @override
  String get gwTanpaPt => 'Tanpa pelanggan';

  @override
  String get gwGalat403 => 'Akun ini tidak diizinkan melihat arsip ini.';

  @override
  String get gwGalat429 =>
      'Terlalu banyak permintaan. Tunggu sebentar, lalu coba lagi.';

  @override
  String get gwServerLama =>
      'Server belum mendukung pencarian arsip terpadu. Hubungi admin.';

  @override
  String gwNoSeri(String nomor) {
    return 'No. Seri $nomor';
  }

  @override
  String gwOrder(String nomor) {
    return 'Order $nomor';
  }

  @override
  String gwTglKalibrasi(String tanggal) {
    return 'Kalibrasi $tanggal';
  }

  @override
  String gwTglTerbit(String tanggal) {
    return 'Terbit $tanggal';
  }

  @override
  String get gwOffline =>
      'Tidak ada koneksi. Arsip hanya bisa dibuka saat online — periksa jaringan, lalu coba lagi.';

  @override
  String get gwMemuat => 'Memuat';

  @override
  String get cekTandaPerlu => 'Perlu dicek';

  @override
  String get cekTandaSudah => 'Sudah dicek';

  @override
  String get cekSudahSaya => 'Sudah saya cek';

  @override
  String get cekSudahSayaLanjut => 'Sudah saya cek, berikutnya';

  @override
  String get cekLompat => 'Lompat ke isian';

  @override
  String get cekLewati => 'Lewati dulu';

  @override
  String cekPanelTahan(int jumlah) {
    return '$jumlah isian bacaan kamera belum dicek';
  }

  @override
  String get cekPanelAlasan =>
      'Kirim final ditahan sampai semuanya dicek. Yang ragu dicek satu per satu; yang terbaca jelas cukup ketuk Semua benar di tabelnya. Simpan draf tetap bisa.';

  @override
  String cekPanelSel(String judul, String nilai) {
    return '$judul: $nilai';
  }

  @override
  String cekPanelSelNomor(String judul, int nomor, String nilai) {
    return '$judul, pengulangan $nomor: $nilai';
  }

  @override
  String cekPanelSelesai(int jumlah) {
    return 'Semua isian bacaan kamera sudah dicek ($jumlah).';
  }

  @override
  String cekKirimDitahan(int jumlah) {
    return 'Kirim final ditahan: $jumlah isian bacaan kamera belum dicek.';
  }

  @override
  String get cekBukaPemeriksa => 'Cek berikutnya';

  @override
  String get cekSheetJudul => 'Cek isian bacaan kamera';

  @override
  String get cekTutup => 'Tutup';

  @override
  String cekGridSetPoint(int nomor) {
    return 'Set point $nomor';
  }

  @override
  String cekGridSetPointTitik(String titik) {
    return 'Set point $titik';
  }

  @override
  String cekGridTermokopel(int nomor) {
    return 'Termokopel $nomor';
  }

  @override
  String cekGridNomorTermokopel(int nomor) {
    return 'nomor termokopel $nomor';
  }

  @override
  String get cekGridIndikator => 'Indikator';

  @override
  String get cekGridSuhuRuang => 'Suhu ruang';

  @override
  String get detailVerifikasiLewatLembar =>
      'Ini masih draf. Buka lembar kerjanya, cek tiap angka kamera satu per satu, lalu kirim. Tombol konfirmasi massal sengaja disembunyikan di sini.';

  @override
  String get biruAwanKembali => 'Kembali';

  @override
  String get biruAwanSedangDiproses => 'sedang diproses';

  @override
  String biruAwanLabelWajib(String label) {
    return '$label (wajib)';
  }

  @override
  String biruAwanIsianGalat(String pesan) {
    return 'Galat: $pesan';
  }

  @override
  String biruAwanChipJumlah(String label, int jumlah) {
    return '$label, $jumlah';
  }

  @override
  String get biruAwanTanpaKeputusan => 'Tanpa PASS/FAIL';

  @override
  String biruAwanLangkahKe(int n, int total) {
    return 'Langkah $n dari $total';
  }

  @override
  String get biruAwanLangkahSelesai => 'selesai';

  @override
  String get biruAwanLangkahSekarang => 'langkah sekarang';

  @override
  String get biruAwanLangkahBelum => 'belum';

  @override
  String get biruAwanCari => 'Cari';

  @override
  String get shellTutupMenu => 'Tutup menu';

  @override
  String get masukJudul => 'Masuk ke akun lab';

  @override
  String masukAkreditasi(String nomor) {
    return 'Akreditasi KAN $nomor, ISO/IEC 17025';
  }

  @override
  String get masukTampilkanSandi => 'Tampilkan';

  @override
  String get masukSembunyikanSandi => 'Sembunyikan';

  @override
  String get splashTagline => 'Kalibrasi terakreditasi KAN';

  @override
  String get tekBerandaMerek => 'SIDIK Lab';

  @override
  String get tekBerandaKeteranganMerek => 'Kalibrasi terakreditasi KAN';

  @override
  String tekBerandaNotifikasiBelumDibaca(int n) {
    return 'Notifikasi, $n belum dibaca';
  }

  @override
  String tekBerandaDrafBelumDikirim(int n) {
    return '$n draf belum dikirim.';
  }

  @override
  String get tekBerandaBersih => 'Semua lembar sudah terkirim.';

  @override
  String get tekBerandaJudulNetral => 'Lembar kerja kamu';

  @override
  String get tekHeroLabel => 'Kalibrasi baru';

  @override
  String get tekHeroJudul => 'Mulai dari alat yang datang hari ini';

  @override
  String get tekTanpaKoneksi => 'Tanpa koneksi. Daftar ini belum bisa dimuat.';

  @override
  String get tekMemuatDaftar => 'Memuat daftar';

  @override
  String tekBerandaKirimanMenunggu(int n) {
    return '$n kiriman terakhir menunggu approval.';
  }

  @override
  String get biruAwanTutup => 'Tutup';

  @override
  String get biruAwanBuka => 'Buka';

  @override
  String get biruAwanJenisSukses => 'Berhasil';

  @override
  String get biruAwanJenisInfo => 'Informasi';

  @override
  String get biruAwanJenisPeringatan => 'Peringatan';

  @override
  String get biruAwanJenisGalat => 'Galat';

  @override
  String get biruAwanMemuat => 'Memuat';

  @override
  String get jlBertentangan =>
      'Kode dan judul yang tercetak menunjuk jenis lembar yang berbeda. Pilih sendiri.';

  @override
  String get jlSamarCocok =>
      'Cetakannya agak samar, tetapi cocok dengan satu jenis lembar. Periksa lagi sebelum dipakai.';

  @override
  String get jlSamarUsulan =>
      'Cetakannya samar. Ini usulan yang paling dekat, belum ada yang dipilihkan. Pilih yang sesuai dengan alat Anda.';

  @override
  String get saHubJudul => 'Pengelolaan Super Admin';

  @override
  String get saHubKelolaSub => 'Sandi akun Anda';

  @override
  String get saHubPenggunaJudul => 'Pengguna';

  @override
  String get saHubPenggunaSub =>
      'Tambah, ubah, setel ulang sandi, nonaktifkan akun';

  @override
  String get saHubPelangganJudul => 'Pelanggan & anggota';

  @override
  String get saHubPelangganSub => 'Anggota, undangan, dan PIC tiap pelanggan';

  @override
  String get saHubGantiSub => 'Ganti sandi akun Anda sendiri';

  @override
  String get saHubKosong =>
      'Akun ini belum punya layar yang bisa dibuka di sini.';

  @override
  String get saTanpaIzin =>
      'Layar ini hanya untuk akun yang diberi izin oleh server.';

  @override
  String get saBatal => 'Batal';

  @override
  String get saCobaLagi => 'Coba lagi';

  @override
  String get saMuatLagi => 'Muat lebih banyak';

  @override
  String saAksiUntuk(String nama) {
    return 'Aksi untuk $nama';
  }

  @override
  String get saGalatUmum => 'Aksi belum berhasil. Coba lagi.';

  @override
  String get saGalatTidakAda =>
      'Datanya tidak ditemukan, mungkin sudah berubah. Daftar dimuat ulang.';

  @override
  String get saGantiJudul => 'Ganti sandi saya';

  @override
  String get saGantiIntro =>
      'Isi sandi Anda sekarang, lalu sandi baru dua kali. Perangkat lain yang memakai akun ini akan keluar sendiri; perangkat ini tetap masuk.';

  @override
  String get saGantiLama => 'Sandi sekarang';

  @override
  String get saGantiBaru => 'Sandi baru';

  @override
  String get saGantiUlang => 'Ulangi sandi baru';

  @override
  String get saGantiHelper =>
      'Minimal 10 karakter. Kekuatan sandi dinilai server.';

  @override
  String get saGantiLamaKosong => 'Sandi sekarang wajib diisi.';

  @override
  String get saGantiBaruKosong => 'Sandi baru wajib diisi.';

  @override
  String get saGantiBeda => 'Sandi baru dan pengulangannya belum sama.';

  @override
  String get saGantiSimpan => 'Ganti sandi';

  @override
  String get saGantiBerhasil => 'Sandi berhasil diganti.';

  @override
  String saGantiSesiLain(int jumlah) {
    return '$jumlah perangkat lain telah dikeluarkan.';
  }

  @override
  String get saGantiGagal => 'Sandi belum bisa diganti. Coba lagi.';

  @override
  String get saPenggunaJudul => 'Pengguna';

  @override
  String get saPenggunaCari => 'Cari nama, email, atau ID pegawai';

  @override
  String get saPeranSemua => 'Semua peran';

  @override
  String get saPeranAdmin => 'Admin';

  @override
  String get saPeranAdminMasterData => 'Admin (Master Data)';

  @override
  String get saPeranTeknisi => 'Teknisi';

  @override
  String get saPeranViewer => 'Viewer';

  @override
  String get saPenggunaKosong =>
      'Tidak ada pengguna yang cocok dengan saringan ini.';

  @override
  String get saPenggunaGagal => 'Daftar pengguna belum bisa dimuat.';

  @override
  String get saTambahPengguna => 'Tambah pengguna';

  @override
  String get saAksiUbah => 'Ubah data';

  @override
  String get saAksiSetelSandi => 'Setel ulang sandi';

  @override
  String get saAksiNonaktifkan => 'Nonaktifkan akun';

  @override
  String get saAksiAktifkan => 'Aktifkan kembali';

  @override
  String get saAksiSetujui => 'Setujui';

  @override
  String get saAksiTolak => 'Tolak';

  @override
  String saNonaktifJudul(String nama) {
    return 'Nonaktifkan $nama?';
  }

  @override
  String get saNonaktifIsi =>
      'Akun ini tidak bisa masuk lagi dan semua perangkatnya keluar pada permintaan berikutnya. Riwayat kalibrasi dan sertifikat atas namanya tidak berubah. Akun bisa diaktifkan kembali.';

  @override
  String get saNonaktifAksi => 'Nonaktifkan';

  @override
  String get saNonaktifBerhasil => 'Akun dinonaktifkan.';

  @override
  String saAktifJudul(String nama) {
    return 'Aktifkan kembali $nama?';
  }

  @override
  String get saAktifIsi =>
      'Orangnya bisa masuk lagi dengan sandi lamanya. Peran tidak berubah. Bila perlu sandi baru, setel ulang sandinya sesudah ini.';

  @override
  String get saAktifAksi => 'Aktifkan';

  @override
  String get saAktifBerhasil => 'Akun diaktifkan kembali.';

  @override
  String get saAlasanWajib => 'Alasan (wajib, 3 sampai 500 karakter)';

  @override
  String get saAlasanOpsional => 'Alasan (boleh dikosongkan)';

  @override
  String get saAlasanCatatan =>
      'Alasan ini tercatat di riwayat perubahan atas nama Anda.';

  @override
  String get saAlasanPendek => 'Alasan minimal 3 karakter.';

  @override
  String get saAlasanPanjang => 'Alasan maksimal 500 karakter.';

  @override
  String saSetelJudul(String nama) {
    return 'Setel ulang sandi $nama';
  }

  @override
  String get saSetelIsi =>
      'Semua perangkat orang ini keluar. Sampaikan sandi barunya langsung ke orangnya.';

  @override
  String get saSetelLabel => 'Sandi baru';

  @override
  String get saSetelHelper => 'Minimal 8 karakter. Tidak ditampilkan lagi.';

  @override
  String get saSetelPendek => 'Sandi minimal 8 karakter.';

  @override
  String get saSetelAksi => 'Setel ulang';

  @override
  String saSetelBerhasil(String nama) {
    return 'Sandi $nama sudah disetel ulang.';
  }

  @override
  String saSetujuiJudul(String nama) {
    return 'Setujui $nama';
  }

  @override
  String get saSetujuiIsi => 'Pilih peran akun ini.';

  @override
  String get saSetujuiBerhasil => 'Akun disetujui.';

  @override
  String saTolakJudul(String nama) {
    return 'Tolak $nama?';
  }

  @override
  String get saTolakIsi => 'Akun ini dinonaktifkan dan tidak bisa masuk.';

  @override
  String get saTolakBerhasil => 'Pendaftar ditolak.';

  @override
  String get saGalatSudahNonaktif =>
      'Akun ini sudah nonaktif. Daftar dimuat ulang.';

  @override
  String get saGalatSudahAktif => 'Akun ini sudah aktif. Daftar dimuat ulang.';

  @override
  String get saGalatPerluPersetujuan =>
      'Akun ini masih menunggu persetujuan. Gunakan Setujui.';

  @override
  String get saFormTambahJudul => 'Tambah pengguna';

  @override
  String get saFormUbahJudul => 'Ubah pengguna';

  @override
  String get saFormPeran => 'Peran akun';

  @override
  String get saFormIntroTambah =>
      'Akun langsung aktif. Orangnya masuk dengan ID pegawai atau email. Sandi awal disampaikan langsung ke orangnya.';

  @override
  String get saFormIntroUbah =>
      'Hanya kolom yang Anda ubah yang dikirim. Sandi tidak diubah dari sini; pakai Setel ulang sandi.';

  @override
  String get saFormBuat => 'Buat akun';

  @override
  String get saFormSimpan => 'Simpan perubahan';

  @override
  String saFormBerhasilBuat(String nama, String id) {
    return 'Akun $nama dibuat (ID pegawai $id). Sampaikan sandi awalnya langsung ke orangnya dan minta diganti lewat Ganti sandi.';
  }

  @override
  String get saFormBerhasilUbah => 'Perubahan disimpan.';

  @override
  String get saFormTanpaPerubahan => 'Belum ada yang diubah.';

  @override
  String saFormPeranTetap(String peran) {
    return 'Peran $peran tidak bisa diubah dari sini.';
  }

  @override
  String get saPelJudul => 'Pelanggan & anggota';

  @override
  String get saPelCari => 'Cari nama pelanggan';

  @override
  String get saPelKosong => 'Belum ada pelanggan yang cocok.';

  @override
  String get saPelGagal => 'Daftar pelanggan belum bisa dimuat.';

  @override
  String get saDetGagal => 'Anggota pelanggan ini belum bisa dimuat.';

  @override
  String saDetKuota(int aktif, int maks) {
    return '$aktif dari maksimum $maks anggota aktif';
  }

  @override
  String get saDetPicAdmin => 'PIC admin lab';

  @override
  String get saDetPicAdminKosong =>
      'Belum ditunjuk. Notifikasi pelanggan ini ke semua admin.';

  @override
  String get saDetUbahPic => 'Ubah PIC admin';

  @override
  String get saPicJudul => 'Pilih PIC admin';

  @override
  String get saPicIsi =>
      'PIC admin menerima notifikasi pengajuan dan verifikasi alat pelanggan ini.';

  @override
  String get saPicLepas => 'Lepas PIC admin';

  @override
  String get saPicKosong => 'Belum ada admin aktif di lab ini.';

  @override
  String get saPicGagalMuat => 'Daftar admin belum bisa dimuat.';

  @override
  String get saPicBerhasil => 'PIC admin diperbarui.';

  @override
  String get saPicDilepas => 'PIC admin dilepas.';

  @override
  String get saAnggotaJudul => 'Anggota';

  @override
  String get saAnggotaKosong =>
      'Belum ada anggota. Undang orang pertama lewat tombol di atas.';

  @override
  String get saPeranPicUtama => 'PIC utama';

  @override
  String get saPeranStaf => 'Staf';

  @override
  String get saTanpaNamaAnggota => '(akun sudah tidak ada)';

  @override
  String saBergabung(String tanggal) {
    return 'Bergabung $tanggal';
  }

  @override
  String saDinonaktifkanOleh(String tanggal, String oleh) {
    return 'Dinonaktifkan $tanggal oleh $oleh';
  }

  @override
  String saDinonaktifkanSaja(String tanggal) {
    return 'Dinonaktifkan $tanggal';
  }

  @override
  String get saPicTerakhir =>
      'PIC utama terakhir. Undang PIC utama lain dulu sebelum mencabutnya.';

  @override
  String get saCabutAkses => 'Cabut akses';

  @override
  String saCabutJudul(String nama) {
    return 'Cabut akses $nama?';
  }

  @override
  String saCabutIsi(String nama, String perusahaan) {
    return '$nama tidak bisa lagi masuk ke data $perusahaan dan sesinya dicabut. Anggota yang dicabut tetap tercatat sebagai riwayat. Untuk memulihkan, undang ulang orang yang sama.';
  }

  @override
  String get saCabutBerhasil => 'Akses anggota dicabut.';

  @override
  String get saGalatPicTerakhir =>
      'Dia satu-satunya PIC utama aktif, jadi tidak bisa dicabut. Undang PIC utama lain dulu.';

  @override
  String get saGalatSudahNonaktifAnggota =>
      'Anggota ini sudah nonaktif. Daftar dimuat ulang.';

  @override
  String get saUndanganJudul => 'Undangan menunggu';

  @override
  String get saUndanganKosong => 'Tidak ada undangan yang menunggu.';

  @override
  String saUndanganBerlaku(String tanggal) {
    return 'Berlaku sampai $tanggal';
  }

  @override
  String saUndanganOleh(String nama) {
    return 'Diundang oleh $nama';
  }

  @override
  String get saBatalkanUndangan => 'Batalkan undangan';

  @override
  String get saBatalkanJudul => 'Batalkan undangan?';

  @override
  String saBatalkanUntuk(String email) {
    return 'Undangan untuk $email.';
  }

  @override
  String get saBatalkanIsi =>
      'Kodenya tidak berlaku lagi. Untuk mengundang ulang, kirim undangan baru.';

  @override
  String get saBatalkanTidak => 'Tidak jadi';

  @override
  String get saBatalkanBerhasil => 'Undangan dibatalkan.';

  @override
  String get saAlatJudul => 'Alat pelanggan';

  @override
  String get saAlatKosong => 'Pelanggan ini belum punya alat.';

  @override
  String get saAlatGagal => 'Daftar alat belum bisa dimuat.';

  @override
  String get saAlatLanjutGagal => 'Alat berikutnya belum bisa dimuat.';

  @override
  String saAlatSeri(String seri) {
    return 'No. seri $seri';
  }

  @override
  String get saAlatTanpaSeri => 'Tanpa nomor seri';

  @override
  String saAlatJadwal(String tanggal) {
    return 'Kalibrasi ulang $tanggal';
  }

  @override
  String get saAlatTanpaJadwal => 'Belum dijadwalkan kalibrasi ulang';

  @override
  String saAlatJumlahSert(int jumlah) {
    return '$jumlah sertifikat';
  }

  @override
  String get saMemuat => 'Memuat';

  @override
  String get saRiwayatJudul => 'Riwayat sertifikat';

  @override
  String get saRiwayatKosong => 'Alat ini belum punya sertifikat.';

  @override
  String get saRiwayatGagal => 'Riwayat sertifikat belum bisa dimuat.';

  @override
  String get saRiwayatLanjutGagal => 'Sertifikat berikutnya belum bisa dimuat.';

  @override
  String get saRiwayatTanpaTanggal => 'Tanpa tanggal terbit';

  @override
  String saRiwayatTerbit(String tanggal) {
    return 'Terbit $tanggal';
  }

  @override
  String get saSertTerbit => 'Terbit';

  @override
  String get saSertDigantikan => 'Digantikan';

  @override
  String get saSertDitarik => 'Ditarik';

  @override
  String get saSertDibatalkan => 'Dibatalkan';

  @override
  String get saSertGagal => 'Gagal terbit';

  @override
  String get saSertMenunggu => 'Menunggu terbit';

  @override
  String get saSertBuka => 'Buka pratinjau sertifikat';

  @override
  String get saAlatStatusTerkalibrasi => 'Terkalibrasi';

  @override
  String get saAlatStatusMendekati => 'Mendekati jadwal';

  @override
  String get saAlatStatusLewat => 'Lewat jadwal';

  @override
  String get saAlatStatusBelum => 'Belum pernah dikalibrasi';

  @override
  String get saAlatStatusNonaktif => 'Nonaktif';

  @override
  String saAlatHariLagi(int hari) {
    return '$hari hari lagi';
  }

  @override
  String get saAlatHariIni => 'hari ini';

  @override
  String saAlatTerlambat(int hari) {
    return 'terlambat $hari hari';
  }

  @override
  String saAlatTerbaru(String nomor) {
    return 'Sertifikat terbaru $nomor';
  }

  @override
  String saSertDigantikanOleh(String nomor) {
    return 'Digantikan oleh $nomor';
  }

  @override
  String saSertRevisiDari(String nomor) {
    return 'Revisi dari $nomor';
  }

  @override
  String saSertDitarikPada(String tanggal) {
    return 'Ditarik $tanggal';
  }

  @override
  String saSertDibatalkanPada(String tanggal) {
    return 'Dibatalkan $tanggal';
  }

  @override
  String saPelRingkas(int alat, int sertifikat, int anggota) {
    return '$alat alat · $sertifikat sertifikat · $anggota anggota';
  }

  @override
  String get saPelTanpaAkun => 'Belum ada akun pelanggan';

  @override
  String get saDetTanpaAkunIsi =>
      'PT ini punya alat atau sertifikat, tetapi belum ada satu orang pun yang bisa melihatnya. Undang anggota pertama.';

  @override
  String get saDetNamaNormalKosong =>
      'Deteksi PT kembar belum bekerja untuk PT ini. Simpan ulang data PT di layar Pelanggan untuk memperbaikinya.';

  @override
  String get saPindahJudul => 'Pindahkan alat';

  @override
  String get saPindahTombol => 'Pindahkan alat';

  @override
  String get saPindahIntro =>
      'Pindahkan alat beserta sertifikatnya ke PT lain, misalnya bila PT salah ketik atau kembar. Nomor dan isi sertifikat tidak berubah.';

  @override
  String get saPindahTujuan => 'PT tujuan';

  @override
  String get saPindahTujuanKosong => 'Belum dipilih';

  @override
  String get saPindahPilihTujuan => 'Pilih PT tujuan';

  @override
  String get saPindahGantiTujuan => 'Ganti PT tujuan';

  @override
  String get saPindahAlatJudul => 'Alat yang dipindah';

  @override
  String saPindahDipilih(int n) {
    return '$n alat dipilih';
  }

  @override
  String get saPindahPilihMuat => 'Pilih semua yang termuat';

  @override
  String get saPindahKosongkan => 'Kosongkan pilihan';

  @override
  String get saPindahMaks => 'Paling banyak 100 alat sekali pindah.';

  @override
  String get saPindahAlatKosong => 'PT ini tidak punya alat untuk dipindah.';

  @override
  String get saPindahLihatPratinjau => 'Lihat pratinjau';

  @override
  String get saPilihPtJudul => 'Pilih PT tujuan';

  @override
  String get saPilihPtCari => 'Cari nama PT';

  @override
  String get saPilihPtKosong => 'Tidak ada PT lain yang cocok.';

  @override
  String get saPratinjauJudul => 'Pratinjau pemindahan';

  @override
  String get saPratinjauDari => 'Dari';

  @override
  String get saPratinjauKe => 'Ke';

  @override
  String saPratinjauAnggotaPt(int n) {
    return '$n anggota aktif';
  }

  @override
  String saPratinjauAlat(int n) {
    return '$n alat dipindahkan';
  }

  @override
  String saPratinjauSertTerdampak(int n) {
    return '$n sertifikat ikut berpindah';
  }

  @override
  String saPratinjauSertTerlihat(int n) {
    return '$n di antaranya terlihat di aplikasi pelanggan';
  }

  @override
  String get saPratinjauMulai => 'Mulai melihat alat ini';

  @override
  String get saPratinjauBerhenti => 'Berhenti melihat alat ini';

  @override
  String get saPratinjauTidakAda => 'Tidak ada';

  @override
  String saPratinjauPaket(int n) {
    return '$n baris paket/order menunjuk alat ini dan TIDAK ikut pindah.';
  }

  @override
  String get saPeringatanPaket =>
      'Baris paket/order yang menunjuk alat ini tidak ikut pindah.';

  @override
  String get saPeringatanArsip =>
      'Berkas arsip lama tetap di folder PT asal sampai pemilik menjalankan perapian arsip.';

  @override
  String get saPeringatanIsi =>
      'Nomor dan isi sertifikat, termasuk nama pemilik yang tercetak, tidak diubah.';

  @override
  String saPindahEksekusi(int n) {
    return 'Pindahkan $n alat';
  }

  @override
  String saPindahKonfirmJudul(int n, String pt) {
    return 'Pindahkan $n alat ke $pt?';
  }

  @override
  String saPindahKonfirmIsi(int n) {
    return '$n sertifikat ikut berpindah. Sertifikat tidak diubah dan tidak dihapus; alat bisa dipindahkan lagi bila keliru. Tercatat di riwayat perubahan atas nama Anda.';
  }

  @override
  String get saPindahAksi => 'Pindahkan';

  @override
  String saPindahBerhasil(int n, String pt) {
    return '$n alat dipindahkan ke $pt.';
  }

  @override
  String saPindahBerhasilIsi(int s, int t) {
    return '$s sertifikat ikut berpindah ($t terlihat di aplikasi pelanggan).';
  }

  @override
  String get saPindahSelesai => 'Selesai';

  @override
  String get saPratinjauGagal => 'Pratinjau belum bisa dimuat.';

  @override
  String get saPratinjauUlang => 'Ulangi pratinjau';

  @override
  String get saGalatAlatSudahPindah =>
      'Alat sudah dipindah admin lain. Ulangi pratinjau untuk melihat keadaan terbaru.';

  @override
  String get saGalatAlatBukanMilik =>
      'Sebagian alat bukan milik PT asal lagi. Ulangi pratinjau.';

  @override
  String get saGalatPtSama => 'PT tujuan tidak boleh sama dengan PT asal.';

  @override
  String get crudGalatKategoriKembar => 'Sudah ada kategori dengan nama itu.';

  @override
  String crudGalatKategoriDipakai(String rincian) {
    return 'Kategori ini masih dipakai$rincian. Nonaktifkan saja supaya tidak ditawarkan lagi.';
  }

  @override
  String get crudGalatKategoriNonaktif =>
      'Kategori ini nonaktif, jadi tidak bisa dipakai untuk data baru.';

  @override
  String get crudGalatKodeBentrok =>
      'Dua orang membuat kategori bersamaan. Ulangi sekali lagi.';

  @override
  String crudGalatBukanDraf(String status) {
    return 'Hanya draf yang bisa diarsipkan; lembar kerja ini berstatus $status.';
  }

  @override
  String get crudGalatTidakDiarsipkan =>
      'Draf ini sudah tidak diarsipkan. Daftar dimuat ulang.';

  @override
  String get crudGalatStatusBerubah =>
      'Status lembar kerja berubah (mungkin dikirim dari perangkat lain). Muat ulang lalu coba lagi.';

  @override
  String get crudGalatHanyaAdmin =>
      'Hanya Master Data atau Super Admin yang boleh membuka arsip draf.';

  @override
  String crudGalatPenugasanTidakAktif(String status) {
    return 'Penugasan ini sudah $status, jadi tidak bisa diubah atau dibatalkan.';
  }

  @override
  String get crudGalatPenugasanSelesai =>
      'Penugasan ini sudah selesai, jadi tidak bisa dibatalkan.';

  @override
  String get crudGalatItemSudahDikerjakan =>
      'Baris yang sudah ada progresnya tidak bisa dibuang. Ubah jumlahnya saja.';

  @override
  String get crudGalat403 => 'Akun Anda tidak boleh melakukan aksi ini.';

  @override
  String get crudGalat409 =>
      'Data berubah di tempat lain. Muat ulang lalu coba lagi.';

  @override
  String get crudGalat429 =>
      'Terlalu banyak permintaan. Tunggu sebentar lalu coba lagi.';

  @override
  String get crudGalat500 =>
      'Server sedang bermasalah. Coba lagi sebentar; bila berulang, hubungi pengelola sistem.';

  @override
  String get crudGalatKoneksi =>
      'Tidak bisa terhubung ke server. Periksa koneksi lalu coba lagi.';

  @override
  String get crudGalatKoneksiSimpan =>
      'Koneksi terputus saat menyimpan. Data mungkin sudah tersimpan; periksa daftar sebelum membuatnya lagi.';

  @override
  String crudPemakaiAlat(int n) {
    return '$n alat';
  }

  @override
  String crudPemakaiKemampuan(int n) {
    return '$n kemampuan';
  }

  @override
  String crudPemakaiPenugasan(int n) {
    return '$n penugasan';
  }

  @override
  String crudPemakaiMetode(int n) {
    return '$n metode';
  }

  @override
  String crudPemakaiRumus(int n) {
    return '$n rumus';
  }

  @override
  String get crudTanpaIzin => 'Akun Anda tidak punya izin untuk bagian ini.';

  @override
  String get crudSimpan => 'Simpan';

  @override
  String get crudAksiUbah => 'Ubah';

  @override
  String get crudAksiHapus => 'Hapus';

  @override
  String get crudBatalDialog => 'Batal';

  @override
  String get crudTutup => 'Tutup';

  @override
  String get crudHubJudul => 'Order & data lab';

  @override
  String get crudHubKelolaSub =>
      'Order, penugasan, kategori alat, dan arsip draf.';

  @override
  String get crudHubOrderJudul => 'Order';

  @override
  String get crudHubOrderSub =>
      'Catat, ubah, dan hapus order alat dari pelanggan.';

  @override
  String get crudHubPenugasanJudul => 'Penugasan';

  @override
  String get crudHubPenugasanSub =>
      'Ubah atau batalkan penugasan yang masih aktif.';

  @override
  String get crudHubKategoriJudul => 'Kategori alat';

  @override
  String get crudHubKategoriSub =>
      'Tambah, ubah nama, nonaktifkan, dan hapus kategori.';

  @override
  String get crudHubArsipJudul => 'Arsip draf';

  @override
  String get crudHubArsipSub =>
      'Draf lembar kerja yang diarsipkan; pulihkan bila perlu.';

  @override
  String get crudHubKosong => 'Tidak ada menu yang tersedia untuk akun ini.';

  @override
  String get crudOrderJudul => 'Order';

  @override
  String get crudOrderCari => 'Cari nomor order atau PT';

  @override
  String get crudOrderSemua => 'Semua';

  @override
  String get crudOrderKosong => 'Belum ada order.';

  @override
  String get crudOrderKosongCari =>
      'Tidak ada order yang cocok dengan pencarian ini.';

  @override
  String get crudOrderGagal => 'Daftar order belum bisa dimuat.';

  @override
  String get crudOrderBuat => 'Buat order';

  @override
  String crudOrderAlat(int n) {
    return '$n alat';
  }

  @override
  String crudOrderMasuk(String tanggal) {
    return 'Masuk $tanggal';
  }

  @override
  String crudOrderJanji(String tanggal) {
    return 'Janji selesai $tanggal';
  }

  @override
  String get crudOrderTelat => 'Lewat janji';

  @override
  String get crudOrderDetailJudul => 'Detail order';

  @override
  String crudOrderDiterima(String nama) {
    return 'Diterima oleh $nama';
  }

  @override
  String get crudOrderCatatan => 'Catatan';

  @override
  String get crudOrderAlatJudul => 'Alat dalam order';

  @override
  String get crudOrderAlatKosong => 'Order ini belum memuat alat.';

  @override
  String get crudOrderBelumDibagi => 'Belum dibagi';

  @override
  String crudOrderTeknisiNama(String nama) {
    return 'Teknisi: $nama';
  }

  @override
  String get crudOrderKondisi => 'Kondisi saat diterima';

  @override
  String get crudOrderKelengkapan => 'Kelengkapan';

  @override
  String get crudOrderDetailGagal => 'Order ini belum bisa dimuat.';

  @override
  String get crudOrderFormBuat => 'Buat order';

  @override
  String get crudOrderFormUbah => 'Ubah order';

  @override
  String get crudOrderIntroBuat =>
      'Nomor order dibuat otomatis oleh server saat disimpan.';

  @override
  String crudOrderIntroUbah(String nomor) {
    return 'Nomor $nomor tidak berubah. Pelanggan tidak bisa diganti dari sini.';
  }

  @override
  String get crudOrderPelanggan => 'Pelanggan (PT)';

  @override
  String get crudOrderPilihPelanggan => 'Pilih pelanggan';

  @override
  String get crudOrderCariPelanggan => 'Cari nama pelanggan';

  @override
  String get crudOrderPelangganKosong => 'Pelanggan tidak ditemukan.';

  @override
  String get crudOrderPelangganGagal => 'Daftar pelanggan belum bisa dimuat.';

  @override
  String get crudOrderPelangganWajib => 'Pilih pelanggan dulu.';

  @override
  String get crudOrderTanggalMasuk => 'Tanggal alat masuk';

  @override
  String get crudOrderTanggalJanji => 'Janji selesai (opsional)';

  @override
  String get crudOrderPilihTanggal => 'Pilih tanggal';

  @override
  String get crudOrderKosongkanTanggal => 'Kosongkan janji selesai';

  @override
  String get crudOrderTanggalMasukWajib => 'Tanggal masuk wajib diisi.';

  @override
  String get crudOrderJanjiSebelumMasuk =>
      'Janji selesai tidak boleh sebelum tanggal masuk.';

  @override
  String get crudOrderStatus => 'Status';

  @override
  String get crudOrderCatatanLabel => 'Catatan (opsional)';

  @override
  String get crudOrderCatatanPanjang => 'Catatan maksimal 1000 karakter.';

  @override
  String crudOrderAlatBagian(int n) {
    return 'Alat ($n)';
  }

  @override
  String get crudOrderTambahAlat => 'Tambah alat';

  @override
  String get crudOrderAlatWajib => 'Tambahkan minimal satu alat.';

  @override
  String get crudOrderAlatPilihPtDulu =>
      'Pilih pelanggan dulu untuk menambah alat milik PT itu.';

  @override
  String crudOrderBuangAlat(String nama) {
    return 'Buang $nama dari order';
  }

  @override
  String get crudOrderCatatanSesi =>
      'Alat yang sudah masuk kalibrasi tetap berada di order walau dibuang dari daftar ini.';

  @override
  String crudOrderBerhasilBuat(String nomor) {
    return 'Order $nomor dibuat.';
  }

  @override
  String get crudOrderBerhasilUbah => 'Order diubah.';

  @override
  String get crudOrderGalatUmum =>
      'Order belum tersimpan. Periksa isian yang bertanda galat.';

  @override
  String get crudItemTeknisi => 'Teknisi';

  @override
  String get crudItemPilihTeknisi => 'Pilih teknisi';

  @override
  String get crudItemTanpaTeknisi => 'Belum dibagi';

  @override
  String get crudItemTeknisiKosong => 'Belum ada teknisi aktif.';

  @override
  String get crudItemTeknisiGagal => 'Daftar teknisi belum bisa dimuat.';

  @override
  String get crudItemRincian => 'Rincian penerimaan';

  @override
  String get crudItemKondisi => 'Kondisi saat diterima';

  @override
  String get crudItemKelengkapan => 'Kelengkapan';

  @override
  String get crudItemCatatan => 'Catatan alat';

  @override
  String crudPilihAlatJudul(String pt) {
    return 'Pilih alat milik $pt';
  }

  @override
  String get crudPilihAlatCari => 'Cari nama atau nomor seri';

  @override
  String get crudPilihAlatKosong => 'Tidak ada alat yang cocok untuk PT ini.';

  @override
  String get crudPilihAlatGagal => 'Alat belum bisa dimuat.';

  @override
  String get crudPilihAlatSudah => 'Sudah di order';

  @override
  String crudPilihAlatTambah(int n) {
    return 'Tambahkan $n alat';
  }

  @override
  String get crudPilihAlatPilihDulu => 'Pilih alat dulu';

  @override
  String crudOrderHapusJudul(String nomor) {
    return 'Hapus order $nomor?';
  }

  @override
  String get crudOrderHapusIsi =>
      'Order dan daftar alatnya akan dihapus. Order yang alatnya sudah masuk kalibrasi tidak bisa dihapus; ubah statusnya menjadi Dibatalkan agar riwayat tetap utuh.';

  @override
  String get crudOrderHapusAksi => 'Hapus order';

  @override
  String get crudOrderHapusBerhasil => 'Order dihapus.';

  @override
  String get crudOrderHapusDitolak =>
      'Order ini punya alat yang sudah masuk kalibrasi, jadi tidak bisa dihapus. Ubah statusnya menjadi Dibatalkan agar riwayat tetap utuh.';

  @override
  String get crudOrderAlatDikosongkan =>
      'Daftar alat dikosongkan karena pelanggan diganti.';

  @override
  String get crudAlasanWajib => 'Alasan';

  @override
  String get crudAlasanOpsional => 'Alasan (opsional)';

  @override
  String get crudAlasanCatatan =>
      'Alasan 5 sampai 400 karakter; tercatat di jejak audit.';

  @override
  String get crudAlasanCatatanOpsional =>
      'Maksimal 400 karakter; tercatat di jejak audit.';

  @override
  String get crudAlasanPendek => 'Alasan minimal 5 karakter.';

  @override
  String get crudAlasanPanjang => 'Alasan maksimal 400 karakter.';

  @override
  String get crudPenugasanJudul => 'Penugasan';

  @override
  String get crudPenugasanKosong => 'Belum ada penugasan.';

  @override
  String get crudPenugasanKosongStatus =>
      'Tidak ada penugasan dengan status ini.';

  @override
  String get crudPenugasanGagal => 'Daftar penugasan belum bisa dimuat.';

  @override
  String get crudPenugasanSemua => 'Semua';

  @override
  String crudPenugasanTim(String nama) {
    return 'Tim: $nama';
  }

  @override
  String crudPenugasanTarget(String tanggal) {
    return 'Target $tanggal';
  }

  @override
  String get crudPenugasanTerlambat => 'Terlambat';

  @override
  String crudPenugasanProgres(int persen) {
    return '$persen% tuntas';
  }

  @override
  String crudPenugasanBaris(int n) {
    return '$n baris alat';
  }

  @override
  String get crudPenugasanTipeGrup => 'Grup';

  @override
  String get crudPenugasanTipePersonal => 'Personal';

  @override
  String crudPenugasanBatalAlasan(String alasan) {
    return 'Alasan: $alasan';
  }

  @override
  String crudPenugasanBatalOleh(String nama) {
    return 'Dibatalkan oleh $nama';
  }

  @override
  String crudPenugasanBatalPada(String tanggal) {
    return 'Dibatalkan $tanggal';
  }

  @override
  String crudPenugasanBatalOlehPada(String nama, String tanggal) {
    return 'Dibatalkan oleh $nama, $tanggal';
  }

  @override
  String get crudPenugasanAksiBatalkan => 'Batalkan penugasan';

  @override
  String crudPenugasanBatalJudul(String judul) {
    return 'Batalkan penugasan \"$judul\"?';
  }

  @override
  String get crudPenugasanBatalIsi =>
      'Penugasan ditandai Dibatalkan. Anggota, baris alat, dan progres tetap terbaca sebagai riwayat, dan anggota mendapat pemberitahuan.';

  @override
  String get crudPenugasanBatalAksi => 'Batalkan penugasan';

  @override
  String get crudPenugasanBatalBerhasil => 'Penugasan dibatalkan.';

  @override
  String get crudPenugasanUbahJudul => 'Ubah penugasan';

  @override
  String get crudPenugasanUbahIntro =>
      'Hanya penugasan aktif yang bisa diubah. Progres yang sudah dilaporkan teknisi tidak ikut berubah.';

  @override
  String get crudPenugasanJudulLabel => 'Judul';

  @override
  String get crudPenugasanJudulWajib => 'Judul wajib diisi.';

  @override
  String get crudPenugasanJudulPanjang => 'Judul maksimal 150 karakter.';

  @override
  String get crudPenugasanTanggalTarget => 'Target selesai (opsional)';

  @override
  String get crudPenugasanKosongkanTarget => 'Kosongkan target';

  @override
  String get crudPenugasanTanggalLewat =>
      'Tanggal target yang baru tidak boleh sebelum hari ini.';

  @override
  String get crudPenugasanCatatanLabel => 'Catatan (opsional)';

  @override
  String get crudPenugasanCatatanPanjang => 'Catatan maksimal 1000 karakter.';

  @override
  String get crudPenugasanTeknisiBagian => 'Teknisi';

  @override
  String get crudPenugasanTeknisiIntro => 'Yang pertama dipilih menjadi ketua.';

  @override
  String get crudPenugasanKetua => 'Ketua';

  @override
  String get crudPenugasanTeknisiWajib => 'Pilih minimal satu teknisi.';

  @override
  String get crudPenugasanTeknisiMaks => 'Maksimal 20 teknisi.';

  @override
  String crudPenugasanTeknisiNonaktif(String nama) {
    return '$nama (nonaktif)';
  }

  @override
  String crudPenugasanBarisBagian(int n) {
    return 'Baris alat ($n)';
  }

  @override
  String get crudPenugasanBarisWajib => 'Tambahkan minimal satu baris.';

  @override
  String get crudPenugasanBarisMaks => 'Maksimal 50 baris.';

  @override
  String get crudPenugasanTambahBaris => 'Tambah baris';

  @override
  String get crudPenugasanJenisAlat => 'Jenis alat';

  @override
  String get crudPenugasanJenisWajib => 'Jenis alat wajib diisi.';

  @override
  String get crudPenugasanJenisPanjang => 'Jenis alat maksimal 120 karakter.';

  @override
  String get crudPenugasanJumlah => 'Jumlah';

  @override
  String get crudPenugasanJumlahSalah => 'Jumlah harus 1 sampai 999.';

  @override
  String crudPenugasanSelesaiN(int n) {
    return 'Selesai $n';
  }

  @override
  String crudPenugasanPaket(String nomor) {
    return 'Paket $nomor';
  }

  @override
  String get crudPenugasanBarisCatatan => 'Catatan baris (opsional)';

  @override
  String crudPenugasanBuangBaris(String nama) {
    return 'Buang baris $nama';
  }

  @override
  String get crudPenugasanBarisTerkunci =>
      'Sudah ada progres: baris ini tidak bisa dibuang.';

  @override
  String get crudPenugasanBerhasilUbah => 'Penugasan diubah.';

  @override
  String get crudPenugasanGalatUmum =>
      'Penugasan belum tersimpan. Periksa isian yang bertanda galat.';

  @override
  String get crudPenugasanTeknisiGagal => 'Daftar teknisi belum bisa dimuat.';

  @override
  String get crudKategoriJudul => 'Kategori alat';

  @override
  String get crudKategoriKosong => 'Belum ada kategori.';

  @override
  String get crudKategoriKosongSaring =>
      'Tidak ada kategori dengan status ini.';

  @override
  String get crudKategoriGagal => 'Daftar kategori belum bisa dimuat.';

  @override
  String get crudKategoriSemua => 'Semua';

  @override
  String get crudKategoriTambah => 'Tambah kategori';

  @override
  String crudKategoriKode(String kode) {
    return 'Kode: $kode';
  }

  @override
  String crudKategoriTanpaCmc(int n) {
    return '$n tanpa CMC';
  }

  @override
  String crudKategoriNonaktifSejak(String tanggal) {
    return 'Nonaktif sejak $tanggal';
  }

  @override
  String get crudKategoriAksiUbahNama => 'Ubah nama';

  @override
  String get crudKategoriAksiNonaktifkan => 'Nonaktifkan';

  @override
  String get crudKategoriAksiAktifkan => 'Aktifkan kembali';

  @override
  String get crudKategoriAksiHapus => 'Hapus';

  @override
  String get crudKategoriFormTambahJudul => 'Tambah kategori';

  @override
  String get crudKategoriFormTambahIsi =>
      'Kategori adalah kelompok pengukuran, mis. Tekanan atau Massa.';

  @override
  String crudKategoriFormUbahJudul(String nama) {
    return 'Ubah nama $nama';
  }

  @override
  String get crudKategoriFormUbahIsi =>
      'Hanya nama yang berubah; kode kategori tidak pernah berubah.';

  @override
  String get crudKategoriNamaLabel => 'Nama kategori';

  @override
  String get crudKategoriNamaCatatan =>
      'Kode dibuat otomatis dari nama dan tidak berubah sesudahnya.';

  @override
  String get crudKategoriNamaPendek => 'Nama minimal 2 karakter.';

  @override
  String get crudKategoriNamaPanjang => 'Nama maksimal 100 karakter.';

  @override
  String get crudKategoriSimpanTambah => 'Tambah';

  @override
  String get crudKategoriSimpanUbah => 'Simpan nama';

  @override
  String get crudKategoriBerhasilBuat => 'Kategori dibuat.';

  @override
  String get crudKategoriBerhasilUbah => 'Nama kategori diubah.';

  @override
  String get crudGalatKategoriKembarNonaktif =>
      'Sudah ada kategori dengan nama itu, tetapi nonaktif. Aktifkan kembali dari daftar.';

  @override
  String crudKategoriNonaktifJudul(String nama) {
    return 'Nonaktifkan $nama?';
  }

  @override
  String get crudKategoriNonaktifIsi =>
      'Kategori tidak ditawarkan lagi untuk alat, penugasan, dan nama alat baru. Alat lama tetap menampilkannya. Bisa diaktifkan kembali.';

  @override
  String get crudKategoriNonaktifAksi => 'Nonaktifkan';

  @override
  String get crudKategoriNonaktifBerhasil => 'Kategori dinonaktifkan.';

  @override
  String crudKategoriAktifJudul(String nama) {
    return 'Aktifkan $nama kembali?';
  }

  @override
  String get crudKategoriAktifIsi =>
      'Kategori kembali ditawarkan untuk data baru.';

  @override
  String get crudKategoriAktifAksi => 'Aktifkan';

  @override
  String get crudKategoriAktifBerhasil => 'Kategori diaktifkan.';

  @override
  String crudKategoriHapusJudul(String nama) {
    return 'Hapus $nama?';
  }

  @override
  String get crudKategoriHapusIsi =>
      'Kategori yang tidak dipakai apa pun dihapus dari daftar dan tercatat di audit. Yang masih dipakai tidak bisa dihapus; nonaktifkan saja.';

  @override
  String get crudKategoriHapusAksi => 'Hapus kategori';

  @override
  String get crudKategoriHapusBerhasil => 'Kategori dihapus.';

  @override
  String get crudArsipJudul => 'Arsip draf';

  @override
  String get crudArsipIntro =>
      'Draf yang diarsipkan hilang dari daftar teknisi, tetapi pembacaan dan nomor sesinya tetap tersimpan. Pulihkan bila perlu.';

  @override
  String get crudArsipCari => 'Cari nomor sesi, alat, atau PT';

  @override
  String get crudArsipKosong => 'Belum ada draf yang diarsipkan.';

  @override
  String get crudArsipKosongCari =>
      'Tidak ada draf arsip yang cocok dengan pencarian ini.';

  @override
  String get crudArsipGagal => 'Arsip draf belum bisa dimuat.';

  @override
  String crudArsipAlasan(String alasan) {
    return 'Alasan: $alasan';
  }

  @override
  String crudArsipOleh(String nama, String tanggal) {
    return 'Diarsipkan oleh $nama, $tanggal';
  }

  @override
  String crudArsipOlehTanpaNama(String tanggal) {
    return 'Diarsipkan $tanggal';
  }

  @override
  String get crudArsipAksiPulihkan => 'Pulihkan';

  @override
  String crudArsipPulihkanJudul(String nomor) {
    return 'Pulihkan draf $nomor?';
  }

  @override
  String get crudArsipPulihkanIsi =>
      'Draf kembali ke daftar teknisi pemiliknya dengan isi yang sama seperti sebelum diarsipkan.';

  @override
  String get crudArsipPulihkanAksi => 'Pulihkan draf';

  @override
  String get crudArsipPulihkanBerhasil => 'Draf dipulihkan.';

  @override
  String get crudArsipTanpaNomor => 'Tanpa nomor sesi';

  @override
  String crudDrafArsipkanTooltip(String nama) {
    return 'Arsipkan draf $nama';
  }

  @override
  String crudDrafArsipkanJudul(String nama) {
    return 'Arsipkan draf $nama?';
  }

  @override
  String get crudDrafArsipkanIsi =>
      'Draf hilang dari daftar, dashboard, dan laporan. Pembacaan, nomor sesi, dan hasil hitungnya tidak dihapus, dan Master Data bisa memulihkannya.';

  @override
  String get crudDrafArsipkanAksi => 'Arsipkan';

  @override
  String get crudDrafArsipkanBerhasil => 'Draf diarsipkan.';

  @override
  String get crudGalatPernahDikirim =>
      'Draf ini berasal dari lembar yang pernah dikirim lalu dikembalikan, jadi tidak bisa diarsipkan. Lanjutkan lembarnya dan kirim ulang.';

  @override
  String get pindaiPilihSatuJudul => 'Pilih salah satu';

  @override
  String get pindaiJenisLain => 'Jenis lain...';

  @override
  String get pindaiTakDikenaliJudul => 'Jenis lembar belum bisa dikenali';

  @override
  String get pindaiTakDikenaliPesan =>
      'Aplikasi belum yakin ini lembar apa, jadi tidak menebak. Foto ulang dengan judul dan kode formulir di bagian atas lembar terlihat jelas, atau mulai dari \"Mulai kalibrasi\".';

  @override
  String get pindaiBelumBisaJudul => 'Belum bisa dibaca otomatis';

  @override
  String pindaiBelumBisaPesan(String jenis) {
    return 'Lembar $jenis dikenali, tetapi belum bisa dibaca otomatis di aplikasi. Mulai dari \"Mulai kalibrasi\" lalu isi manual.';
  }

  @override
  String get pindaiPerluKonfirmasi =>
      'Kode formulir terbaca jelas, tetapi revisi yang tercetak beda dari yang dipegang aplikasi. Pastikan ini jenis yang benar.';

  @override
  String get pindaiPilihAlatJudul => 'Pilih alat';

  @override
  String pindaiPilihAlatPesan(String jenis, int jumlah) {
    return 'Ada $jumlah alat $jenis. Pilih yang sedang dikalibrasi.';
  }

  @override
  String get pindaiCariAlat => 'Cari alat';

  @override
  String get pindaiPilihAlatNanti => 'Pilih nanti di lembar';

  @override
  String get pindaiMenyiapkanLembar => 'Menyiapkan lembar...';

  @override
  String pindaiBannerOtomatis(String jenis) {
    return 'Dikenali otomatis: $jenis (dari foto). Salah?';
  }

  @override
  String pindaiBannerDipilih(String jenis) {
    return 'Jenis lembar: $jenis (dipilih dari foto). Salah?';
  }

  @override
  String get pindaiGantiJenis => 'Ganti jenis';

  @override
  String get pindaiBannerPilihAlat =>
      'Pilih alat di bawah, lalu ketuk \"Isi dari foto\".';

  @override
  String get pindaiGantiJenisJudul => 'Ganti jenis lembar';

  @override
  String pindaiGantiJenisPesan(String jenis) {
    return 'Sekarang: $jenis. Pilih jenis yang benar, foto yang sama dibaca lagi. Isian yang belum disimpan tidak ikut pindah.';
  }

  @override
  String get lkIsiDariFoto => 'Isi dari foto';

  @override
  String pindaiBannerRingkas(String jenis) {
    return '$jenis · dari foto';
  }

  @override
  String get identitasMencocokkan => 'Mencocokkan alat dengan data terdaftar…';

  @override
  String identitasAlatTerdaftar(String nama) {
    return 'Alat terdaftar: $nama';
  }

  @override
  String get identitasPakaiAlat => 'Pakai alat ini';

  @override
  String get identitasMaksudAnda => 'Maksud Anda?';

  @override
  String identitasSeriDiKertas(String seri) {
    return 'Nomor seri di kertas: $seri';
  }

  @override
  String get identitasBukanSatuPun => 'Bukan salah satunya, alat baru';

  @override
  String get identitasAlatBaruPetunjuk =>
      'Diisi dari kertas. Periksa dulu, lalu buat.';

  @override
  String get identitasBuatLanjut => 'Buat dan lanjut';

  @override
  String get identitasSedangMembuat => 'Membuat…';

  @override
  String get identitasBatal => 'Batal';

  @override
  String get identitasTutup => 'Tutup';

  @override
  String get identitasSeriWajib =>
      'Nomor seri tidak terbaca. Ketik dari badan alat.';

  @override
  String identitasJenisAlat(String jenis) {
    return 'Jenis: $jenis';
  }

  @override
  String get identitasAlamat => 'Alamat';

  @override
  String identitasBedaBaris(String label, String kertas, String terdaftar) {
    return '$label: kertas \"$kertas\", terdaftar \"$terdaftar\"';
  }

  @override
  String get identitasPakaiTerdaftar => 'Pakai yang terdaftar';

  @override
  String get identitasTidakTerbaca =>
      'Identitas di kertas belum terbaca. Pilih alat di bawah, atau buat alat baru.';

  @override
  String get identitasGagalCocok =>
      'Belum bisa mencocokkan alat (server tidak terjangkau). Pilih alat di bawah.';

  @override
  String identitasGagalBuat(String pesan) {
    return 'Alat belum dibuat: $pesan';
  }

  @override
  String get identitasGagalUmum =>
      'Belum berhasil. Periksa sinyal lalu coba lagi.';

  @override
  String identitasSeriSudahTerdaftar(String alat, String pt) {
    return 'Nomor seri ini sudah terdaftar pada alat \"$alat\" ($pt). Pakai alat itu, atau ubah nomor serinya.';
  }

  @override
  String identitasSeriAlatLain(String alat, String pt) {
    return 'Nomor seri ini terdaftar pada alat lain: \"$alat\" ($pt), bukan jenis alat lembar ini. Alat itu tidak dipakai dan tidak ada alat baru yang dibuat. Periksa nomor serinya.';
  }

  @override
  String identitasSeriPemilikBeda(String pemilik) {
    return 'Pemilik di kertas: $pemilik. Pemilik alat terdaftar berbeda; periksa dulu sebelum memakainya.';
  }

  @override
  String get identitasPtMirip =>
      'Ada PT yang mirip. Pilih yang sudah ada, atau tetap buat PT baru.';

  @override
  String get identitasPtBaru => 'Tetap buat PT baru';

  @override
  String identitasPtBaruAkanDidaftarkan(String nama) {
    return 'PT baru akan didaftarkan: $nama';
  }

  @override
  String identitasTanggalKalibrasi(String tanggal) {
    return 'Tanggal kalibrasi di kertas: $tanggal';
  }

  @override
  String identitasTanggalTerima(String tanggal) {
    return 'Tanggal terima di kertas: $tanggal';
  }

  @override
  String get identitasPakaiTanggal => 'Pakai tanggal ini';

  @override
  String get identitasLengkapiNanti =>
      'Rentang dan resolusi alat bisa dilengkapi nanti di Master Alat.';

  @override
  String get identitasBukaAlatBaru => 'Periksa dan buat alat baru';

  @override
  String get ditahanJudul => 'Penerbitan ditahan';

  @override
  String get ditahanIsi =>
      'Penerbitan sertifikat jenis alat ini ditahan menunggu keputusan Technical Manager. Lembar tetap bisa diisi dan dihitung.';

  @override
  String ditahanRujukan(String rujukan) {
    return 'Rujukan TM: $rujukan';
  }

  @override
  String ditahanVarian(String varian) {
    return 'Berlaku untuk: $varian';
  }

  @override
  String get ditahanSelengkapnya => 'Baca alasan lengkap';

  @override
  String get ditahanSetujuTertahan =>
      'Setujui bisa dipakai setelah Technical Manager melepas penahanan.';

  @override
  String get ditahanDialogJudul => 'Penerbitan sertifikat ditahan';

  @override
  String get ditahanDialogIsi =>
      'Sertifikat ini belum bisa diterbitkan. Sesi tetap menunggu persetujuan dan nomor sertifikat yang diketik belum terpakai.';

  @override
  String get ditahanDialogAlasan => 'Alasan';

  @override
  String get ditahanDialogTutup => 'Mengerti';

  @override
  String get crudPenugasanAksiSelesaikan => 'Selesaikan';

  @override
  String get crudPenugasanAksiBukaLagi => 'Buka lagi';

  @override
  String get crudPenugasanSiapDitutup => 'Siap diselesaikan';

  @override
  String crudPenugasanSelesaiPada(String tanggal) {
    return 'Selesai $tanggal';
  }

  @override
  String crudPenugasanSelesaiJudul(String judul) {
    return 'Selesaikan penugasan \"$judul\"?';
  }

  @override
  String get crudPenugasanSelesaiIsi =>
      'Semua baris alat sudah tuntas. Penugasan ditandai Selesai dan anggota mendapat pemberitahuan. Hanya Super Admin yang bisa membukanya lagi.';

  @override
  String get crudPenugasanSelesaiAksi => 'Selesaikan';

  @override
  String get crudPenugasanSelesaiBerhasil => 'Penugasan diselesaikan.';

  @override
  String get crudPenugasanSudahSelesai => 'Penugasan ini sudah selesai.';

  @override
  String crudPenugasanBukaLagiJudul(String judul) {
    return 'Buka lagi penugasan \"$judul\"?';
  }

  @override
  String get crudPenugasanBukaLagiIsi =>
      'Penugasan kembali Aktif: teknisi bisa melapor lagi dan penugasan bisa diselesaikan lagi. Progres yang sudah dilaporkan tidak berubah. Anggota diberi tahu beserta alasan Anda.';

  @override
  String get crudPenugasanBukaLagiAksi => 'Buka lagi';

  @override
  String get crudPenugasanBukaLagiBerhasil => 'Penugasan dibuka lagi.';

  @override
  String crudGalatPenugasanBelumTuntas(int persen) {
    return 'Penugasan ini baru $persen% tuntas. Minta teknisi melaporkan progres semua barisnya dulu, lalu coba lagi.';
  }

  @override
  String get crudGalatPenugasanBelumTuntasUmum =>
      'Penugasan ini belum tuntas. Minta teknisi melaporkan progres semua barisnya dulu, lalu coba lagi.';

  @override
  String get crudGalatPenugasanTidakSelesai =>
      'Penugasan ini tidak berstatus Selesai, jadi tidak bisa dibuka lagi. Penugasan yang dibatalkan tidak dibuka lagi; buat penugasan baru.';

  @override
  String get perhitSesiTidakAda =>
      'Sesi ini sudah tidak ada di server. Mungkin diarsipkan atau dihapus admin.';

  @override
  String get crudPenugasanSudahAktif => 'Penugasan ini sudah dibuka lagi.';

  @override
  String get ocrAwanJudul => 'Usulan bacaan awan';

  @override
  String get ocrAwanPenjelasan =>
      'Ini usulan, bukan hasil. Cocokkan tiap angka dengan kertas, lalu putuskan satu per satu.';

  @override
  String ocrAwanSisa(int jumlah) {
    String _temp0 = intl.Intl.pluralLogic(
      jumlah,
      locale: localeName,
      other: '$jumlah usulan belum diputuskan.',
      zero: 'Semua usulan sudah diputuskan.',
    );
    return '$_temp0';
  }

  @override
  String get ocrAwanSebagian => 'Sebagian sel tidak sempat dibaca awan.';

  @override
  String ocrAwanDilewati(int jumlah) {
    return '$jumlah sel tidak dibaca awan. Isi sendiri atau pakai pembaca di HP.';
  }

  @override
  String get ocrAwanLabelAwan => 'Terbaca awan';

  @override
  String get ocrAwanLabelNormal => 'Dirapikan jadi angka';

  @override
  String get ocrAwanLabelUsulan => 'Usulan angka';

  @override
  String get ocrAwanDuaBentukBeda =>
      'Dua bentuk ini berbeda. Pilih yang sesuai dengan kertas.';

  @override
  String get ocrAwanPakai => 'Pakai usulan';

  @override
  String get ocrAwanUbah => 'Ubah';

  @override
  String get ocrAwanTolak => 'Tolak';

  @override
  String get ocrAwanBatalkan => 'Batalkan';

  @override
  String get ocrAwanSimpan => 'Simpan';

  @override
  String get ocrAwanBatal => 'Batal';

  @override
  String get ocrAwanPerluDicek => 'Perlu dicek';

  @override
  String get ocrAwanDipakai => 'Dipakai';

  @override
  String get ocrAwanDiubah => 'Diubah';

  @override
  String get ocrAwanDitolak => 'Ditolak';

  @override
  String get ocrAwanLabelIsian => 'Angka dari kertas';

  @override
  String get ocrAwanGalatIsian => 'Hanya angka, mis. 4,01';

  @override
  String ocrAwanNilaiPegangan(String teks) {
    return 'Nilai: $teks';
  }

  @override
  String get ocrAwanJudulTanpaUsulan => 'Tanpa usulan, isi sendiri';

  @override
  String get ocrAwanTanpaMerah =>
      'Bacaan awan tidak dipakai. Isi sendiri dari kertas.';

  @override
  String get ocrAwanTanpaKosong =>
      'Awan tidak melihat tulisan di sel ini. Tetap kosong sampai diisi.';

  @override
  String get ocrAwanTanpaBentukTakDikenal =>
      'Bacaan awan bukan angka murni, jadi tidak ditawarkan. Isi sendiri.';

  @override
  String get ocrAwanTanpaIdentitas =>
      'Kolom identitas tidak dibaca awan. Isi sendiri.';

  @override
  String get ocrAwanAlasanTeksMeluber =>
      'Tulisannya keluar dari kotak, bisa jadi terbaca dari kolom sebelah.';

  @override
  String get ocrAwanAlasanDiLuarRentang =>
      'Angkanya di luar rentang wajar titik ini.';

  @override
  String get ocrAwanAlasanMagnitudoMeleset =>
      'Angkanya jauh dari nilai standar titik ini.';

  @override
  String get ocrAwanAlasanAdaKoreksiKarakter =>
      'Ada huruf yang ditebak jadi angka.';

  @override
  String get ocrAwanAlasanDesimalKebanyakan =>
      'Desimalnya lebih banyak dari resolusi alat.';

  @override
  String get ocrAwanAlasanBukanKelipatanResolusi =>
      'Angkanya tidak mungkin keluar dari alat dengan resolusi ini.';

  @override
  String get ocrAwanAlasanJauhDariRepeatLain =>
      'Angkanya jauh beda dari Repeat lain di baris ini.';

  @override
  String get ocrAwanAlasanSebarRepeatTidakDiuji =>
      'Repeat yang terbaca terlalu sedikit untuk dibandingkan.';

  @override
  String get ocrAwanAlasanTerlaluBanyakSubstitusi =>
      'Terlalu banyak huruf yang harus ditebak.';

  @override
  String get ocrAwanAlasanKarakterDiLuarWhitelist =>
      'Ada karakter yang bukan angka, jadi bacaan ditolak.';

  @override
  String get ocrAwanAlasanSpasiDiDalamAngka => 'Ada spasi di tengah angka.';

  @override
  String get ocrAwanAlasanPemisahRibuan =>
      'Ada pemisah ribuan (mis. 1.234,56). Tidak dibuang otomatis.';

  @override
  String get ocrAwanAlasanBentukAngkaTidakWajar =>
      'Bentuk angkanya tidak masuk akal.';

  @override
  String get ocrAwanAlasanDigitKebanyakan =>
      'Digitnya kebanyakan untuk kolom ini.';

  @override
  String get ocrAwanAlasanPemisahDesimalTidakWajar =>
      'Letak koma atau titiknya tidak wajar.';

  @override
  String get ocrAwanAlasanDesimalAmbigu =>
      'Tidak jelas titik itu koma desimal atau pemisah ribuan.';

  @override
  String get ocrAwanAlasanMinusDiTengah => 'Ada tanda minus di tengah angka.';

  @override
  String get ocrAwanAlasanMinusTidakDiizinkan =>
      'Kolom ini tidak boleh bernilai negatif.';

  @override
  String get ocrAwanAlasanTakDikenal =>
      'Ada catatan dari server yang belum dikenal aplikasi ini. Cocokkan dengan kertas.';

  @override
  String get ocrAwanMinta => 'Minta usulan awan';

  @override
  String ocrAwanMeminta(int selesai, int total) {
    return 'Meminta usulan awan ($selesai dari $total)...';
  }

  @override
  String get ocrAwanKeterangan =>
      'Hanya potongan gambar sel angka yang dikirim ke layanan awan, bukan foto utuh dan bukan kolom identitas. Hasilnya hanya usulan; tiap sel tetap diputuskan teknisi.';

  @override
  String ocrAwanTertahanDiHp(int jumlah) {
    return '$jumlah potongan tidak dikirim karena ukurannya di luar batas. Isi sendiri atau pakai pembaca di HP.';
  }

  @override
  String ocrAwanBelumTerkirim(int jumlah) {
    return '$jumlah sel belum sempat dikirim. Isi sendiri atau pakai pembaca di HP.';
  }

  @override
  String get ocrAwanGagalTidakAdaSel =>
      'Tidak ada sel yang perlu dikirim ke awan.';

  @override
  String get ocrAwanGagalFiturMati =>
      'Bacaan awan sedang dimatikan admin. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalAwanBelumSiap =>
      'Bacaan awan belum aktif di server. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalJatahHabis =>
      'Jatah bacaan awan untuk lembar ini sudah habis. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalTerlaluSering =>
      'Permintaan bacaan awan terlalu sering. Coba lagi nanti, atau lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalAwanGagal =>
      'Awan gagal membaca potongan ini. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalDitolakServer =>
      'Server tidak menerima kiriman potongan ini. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalAkses =>
      'Akun ini tidak boleh memakai bacaan awan. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalJaringan =>
      'Tidak ada jaringan atau koneksi terputus. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String get ocrAwanGagalLainnya =>
      'Bacaan awan tidak tersedia saat ini. Lanjut dengan pembaca di HP atau isi sendiri.';

  @override
  String lkAsliStatusJudul(String tabel, String titik) {
    return 'Hasil foto: $tabel, titik $titik';
  }

  @override
  String get lkAsliStatusPetunjuk =>
      'Semua angka dari foto adalah usulan. Ketuk sel untuk mengonfirmasi atau mengetik.';

  @override
  String get lkAsliStatusCadanganGrid =>
      'Tulisan cetak formulir kurang terbaca. Letak sel diambil dari garis tabel, jadi semua angka perlu dicek satu per satu.';

  @override
  String lkAsliStatusUlang(int n) {
    return 'Ulang $n';
  }

  @override
  String get lkAsliStatusLihat => 'Lihat status';

  @override
  String get lkAsliStatusTerbaca => 'Terbaca';

  @override
  String get lkAsliStatusPerluDicek => 'Perlu dicek';

  @override
  String get lkAsliStatusTakTerbaca => 'Tak terbaca';

  @override
  String get lkAsliStatusKosong => 'Kosong';

  @override
  String get lkAsliAlasanTidakAdaTulisan => 'tidak ada tulisan';

  @override
  String get lkAsliAlasanCoretan => 'dicoret';

  @override
  String get lkAsliAlasanTintaTanpaBacaan => 'ada tinta, tidak terbaca';

  @override
  String get lkAsliAlasanKeyakinanRendah => 'keyakinan rendah';

  @override
  String get lkAsliAlasanBukanAngka => 'bukan angka';

  @override
  String get lkAsliAlasanDiLuarKotak => 'keluar kotak';

  @override
  String get lkAsliAlasanFormatTidakCocok => 'desimal tidak sesuai';

  @override
  String get lkAsliAlasanDiLuarPita => 'di luar rentang';

  @override
  String get lkAsliAlasanAturanFormulir => 'aturan formulir';

  @override
  String get lkAsliAlasanGeometriCadangan => 'letak dari garis tabel';

  @override
  String get lkAsliIsianSuhuAwal => 'Suhu awal';

  @override
  String get lkAsliIsianKelembabanAwal => 'RH awal';

  @override
  String get lkAsliIsianSuhuAkhir => 'Suhu akhir';

  @override
  String get lkAsliIsianKelembabanAkhir => 'RH akhir';

  @override
  String get cekTandaYakin => 'Terbaca jelas';

  @override
  String cekSemuaBenar(int jumlah) {
    return 'Semua benar ($jumlah)';
  }
}
