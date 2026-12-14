import '../core/utils/parse_list.dart';

/// Template pindai lembar kerja — `GET /api/worksheet-templates/{kode}`.
///
/// Bentuk tabelnya diturunkan backend dari `CalibrationProfile::bentukLembarKerja()`,
/// jadi alat ke-7 dan seterusnya otomatis kebagian tanpa nyentuh HP. **Jangan
/// ada satu pun bentuk lembar yang ditulis ulang di sini** — jumlah titik,
/// jumlah kolom pengulangan, satuan, dan desimal semuanya dari respons ini.
class WorksheetTemplate {
  const WorksheetTemplate({
    required this.templateId,
    required this.versi,
    required this.kodeDokumen,
    required this.judul,
    required this.tabel,
    required this.sel,
    required this.siapPindai,
    this.alasanBelumSiap,
    this.ukuranReferensi,
    this.marker = const [],
    this.jangkar = const [],
    this.qrIsi,
    this.kertas = 'cetak',
    this.revisi,
    this.modeUji = false,
    this.halamanPt,
    this.jangkarTeks = const [],
    this.selAsli = const [],
    this.isian = const [],
    this.centang = const [],
    this.perluKonfirmasiLab = false,
    this.revisiTercetak = true,
    this.asli = AsliDiDaftar.tidakAda,
  });

  /// Salinan dengan [tabel] dan/atau [selAsli] diganti; semua field lain sama.
  /// Dipakai alur foto yang MEMPERLUAS baris grid sesuai kertas
  /// (`perluas_baris_foto.dart`).
  WorksheetTemplate dengan({
    List<TabelTemplate>? tabel,
    List<SelTemplateAsli>? selAsli,
  }) => WorksheetTemplate(
    templateId: templateId,
    versi: versi,
    kodeDokumen: kodeDokumen,
    judul: judul,
    tabel: tabel ?? this.tabel,
    sel: sel,
    siapPindai: siapPindai,
    alasanBelumSiap: alasanBelumSiap,
    ukuranReferensi: ukuranReferensi,
    marker: marker,
    jangkar: jangkar,
    qrIsi: qrIsi,
    kertas: kertas,
    revisi: revisi,
    modeUji: modeUji,
    halamanPt: halamanPt,
    jangkarTeks: jangkarTeks,
    selAsli: selAsli ?? this.selAsli,
    isian: isian,
    centang: centang,
    perluKonfirmasiLab: perluKonfirmasiLab,
    revisiTercetak: revisiTercetak,
    asli: asli,
  );

  /// Ringkasan formulir ASLI untuk entri ini di `GET /worksheet-templates`
  /// (kunci `asli`). Hanya terisi dari DAFTAR; template satuan (`cetak` maupun
  /// `?kertas=asli`) tidak membawanya, jadi bawaannya [AsliDiDaftar.tidakAda].
  ///
  /// BUKAN [siapPindai]/[modeUji] di atas: yang di tingkat atas itu lembar
  /// CETAK bermarker, yang di dalam [asli] itu formulir ASLI lab.
  final AsliDiDaftar asli;

  /// `cetak` = lembar bermarker + QR buatan sistem (kontrak lama, semua field
  /// di atas). `asli` = formulir SIDIK-FM-CAL asli lab tanpa marker & QR —
  /// `GET /worksheet-templates/{kode}?kertas=asli`, `FormulirAsli` di API.
  ///
  /// Dua bentuk ini BEDA ruang koordinatnya, dan itu alasan field asli
  /// dipisah, bukan menumpang [sel]/[ukuranReferensi]: kotak cetak dalam
  /// piksel citra warp, kotak asli TERNORMAL 0..1 terhadap halaman PDF.
  final String kertas;

  bool get kertasAsli => kertas == 'asli';

  /// Revisi TERCETAK formulir asli (`"4"`). Dikirim balik sebagai
  /// `template_versi` — ini revisi yang DIPEGANG aplikasi, bukan yang dibaca
  /// dari foto (itu `revisi_terbaca`).
  final String? revisi;

  /// Sakelar server `OCR_FORMULIR_ASLI_UJI`: formulir yang belum lulus ≥20 foto
  /// boleh dicoba, dengan tidak satu butir pun hijau. Tidak pernah menyalakan
  /// [siapPindai].
  final bool modeUji;

  /// Ukuran halaman formulir asli dalam POINT (pH: 792×612 lanskap). Pecahan
  /// sah — A4 itu 595,28×841,89 pt — jadi bukan `int` seperti [ukuranReferensi].
  final ({double w, double h})? halamanPt;

  /// Tulisan cetak formulir (kata per kata dari PDF) berikut kotaknya — bahan
  /// homography. Urutannya PENTING: `indeks` yang dikirim balik menunjuk ke
  /// posisi di daftar ini.
  final List<JangkarTeks> jangkarTeks;

  /// Sel tabel formulir asli, urut seperti dikirim server. Kuncinya dipakai
  /// APA ADANYA — sama aturannya dengan [sel].
  final List<SelTemplateAsli> selAsli;

  /// Isian di luar tabel yang DIBUKA buat pindai (tahap 1: Env. Condition).
  final List<IsianTemplate> isian;

  /// Kotak centang (Usage Check per baris, TH-n per pilihan).
  final List<CentangTemplate> centang;

  /// Tombol "Pindai formulir kertas" boleh tampil?
  ///
  /// Formulir asli yang belum terverifikasi tetap boleh dicoba selama server
  /// menyalakan mode uji — keputusan pemilik (K1, 9 Okt 2026). Di produksi
  /// sakelarnya mati, jadi tombolnya memang tersembunyi.
  ///
  /// Formulir yang pemetaannya masih ASUMSI POSISIONAL ([perluKonfirmasiLab])
  /// tidak pernah boleh, apa pun mode ujinya: angka bisa mendarat di titik yang
  /// salah, dan itu bukan soal vonis kuning/hijau.
  bool get bolehDipindaiAsli =>
      kertasAsli && !perluKonfirmasiLab && (siapPindai || modeUji);

  /// Server menandai peta formulir ini masih menunggu konfirmasi lab
  /// (`perlu_konfirmasi_lab`). Pintu "Foto lembar kerja" disembunyikan.
  final bool perluKonfirmasiLab;

  /// `false` HANYA bila server menyatakan formulir ini tidak mencetak teks
  /// revisi (0538). Selain itu revisi wajib terbaca di foto.
  final bool revisiTercetak;

  /// Jumlah butir (sel + isian + centang) yang kotaknya `null` — titik peta
  /// yang tidak jatuh di tepat satu kotak draf. Butir begitu TIDAK dibaca, dan
  /// server menolak lembarnya; jadi HP berhenti sebelum kamera dibuka.
  int get kotakAsliHilang =>
      selAsli.where((s) => s.kotak == null).length +
      isian.where((i) => i.kotak == null).length +
      centang.where((c) => c.kotak == null).length;

  final String templateId;
  final int versi;
  final String kodeDokumen;
  final String judul;
  final List<TabelTemplate> tabel;

  /// Peta kunci sel → kotak koordinat di ruang [ukuranReferensi].
  ///
  /// Kuncinya dipakai APA ADANYA waktu ngirim hasil pindai. HP nggak pernah
  /// nyusun kunci sendiri dari indeks tampilan: kiriman berkunci asing bikin
  /// SATU LEMBAR PENUH ditolak, dan kunci yang ngarang bisa mendaratkan angka
  /// di sel yang salah tanpa ada yang error.
  final Map<String, KotakSel> sel;

  /// `false` = lembar ini belum boleh dipindai. Tombolnya dimatiin dan
  /// [alasanBelumSiap] ditampilin apa adanya.
  ///
  /// Sekarang keenam alat masih `false` (`geometri_belum_diverifikasi`):
  /// koordinat selnya belum diukur dari lembar CETAK asli, dan koordinat
  /// tebakan berarti angka mendarat di sel yang salah. Ini bukan bug yang perlu
  /// diakalin dari HP — nyalain paksa buat "nyoba dulu" cuma bikin teknisi
  /// percaya fitur yang belum boleh dipakai.
  final bool siapPindai;
  final String? alasanBelumSiap;

  /// Ukuran citra hasil warp yang dipakai koordinat [sel], mis. 1654×2339.
  /// `null` selama geometrinya belum diukur.
  final ({int w, int h})? ukuranReferensi;

  /// Empat penanda sudut di ruang [ukuranReferensi], urut id 0..3.
  ///
  /// Ini TUJUAN warp — bukan sudut halaman. Markernya dicetak agak masuk ke
  /// dalam kertas, jadi meratakan foto ke pojok halaman menggeser seluruh grid
  /// sebesar jarak itu.
  final List<({double x, double y})> marker;

  /// Label yang TERCETAK di lembar (nomor Repeat) berikut kotaknya.
  ///
  /// Ini penangkal paling ampuh buat kesalahan "geser satu baris": penjagaan
  /// lain ngukur geometri, yang ini **baca isinya**. Kalau grid kegeser, label
  /// yang kebaca di posisi baris ke-2 bakal `3`.
  final List<JangkarTemplate> jangkar;

  /// Isi QR yang tercetak di lembar (`conductivity_meter|v1`).
  ///
  /// Dipakai buat MEMBANDINGKAN sama QR yang beneran kebaca dari foto —
  /// **bukan** buat dikirim balik seolah-olah kebaca. Nyalin nilai ini ke
  /// `qr.isi` tanpa mindai fotonya sama dengan ngaku baca sesuatu yang nggak
  /// pernah dilihat, dan yang dikorbanin persis penjagaan versi lembar.
  final String? qrIsi;

  factory WorksheetTemplate.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] ?? json) as Map<String, dynamic>;
    final geometri = data['geometri'] as Map<String, dynamic>?;
    final ukuran = geometri?['ukuran_referensi'] as Map<String, dynamic>?;

    if (data['kertas'] == 'asli') return WorksheetTemplate._asli(data);

    return WorksheetTemplate(
      templateId: data['template_id'] as String? ?? '',
      versi: (data['versi'] as num?)?.toInt() ?? 0,
      kodeDokumen: data['kode_dokumen'] as String? ?? '',
      judul: data['judul'] as String? ?? '',
      tabel: parseListAman(data['tabel'], TabelTemplate.fromJson),
      sel: {
        for (final e
            in (data['sel'] as Map<String, dynamic>? ??
                    const <String, dynamic>{})
                .entries)
          if (e.value is Map<String, dynamic>)
            e.key: KotakSel.fromJson(e.value as Map<String, dynamic>),
      },
      siapPindai: data['siap_pindai'] as bool? ?? false,
      alasanBelumSiap: data['alasan_belum_siap'] as String?,
      ukuranReferensi: ukuran == null
          ? null
          : (
              w: (ukuran['w'] as num?)?.toInt() ?? 0,
              h: (ukuran['h'] as num?)?.toInt() ?? 0,
            ),
      marker: [
        for (final m in geometri?['marker'] as List<dynamic>? ?? const [])
          if (m is Map<String, dynamic>)
            (
              x: (m['x'] as num?)?.toDouble() ?? 0,
              y: (m['y'] as num?)?.toDouble() ?? 0,
            ),
      ],
      // `jangkar` ada di level atas respons, bukan di dalam `geometri`.
      jangkar: parseListAman(data['jangkar'], JangkarTemplate.fromJson),
      qrIsi: (geometri?['qr'] as Map<String, dynamic>?)?['isi'] as String?,
      // Hanya ada di entri daftar. Kunci hilang (server/APK lama) = tidak ada.
      asli: AsliDiDaftar.dari(data['asli'], bolehAi: data['boleh_ai'] == true),
    );
  }

  /// Formulir asli (`kertas: "asli"`) — bentuknya `FormulirAsli::untukKode()`
  /// di repo API.
  ///
  /// [sel] sengaja DIBIARKAN KOSONG: entri sel asli tidak punya `x/y/w/h` di
  /// tingkat atas (kotaknya bersarang di `kotak`, ternormal), dan membacanya
  /// lewat [KotakSel.fromJson] menghasilkan kotak 0×0 yang kelihatan sah.
  factory WorksheetTemplate._asli(Map<String, dynamic> data) {
    final geometri = data['geometri'] as Map<String, dynamic>? ?? const {};
    final ukuran = geometri['ukuran_referensi'] as Map<String, dynamic>?;
    final w = (ukuran?['w'] as num?)?.toDouble();
    final h = (ukuran?['h'] as num?)?.toDouble();

    final selMentah = data['sel'];

    return WorksheetTemplate(
      templateId: data['template_id'] as String? ?? '',
      versi: (data['versi'] as num?)?.toInt() ?? 0,
      kodeDokumen: data['kode_dokumen'] as String? ?? '',
      judul: data['judul'] as String? ?? '',
      tabel: parseListAman(data['tabel'], TabelTemplate.fromJson),
      sel: const {},
      siapPindai: data['siap_pindai'] as bool? ?? false,
      alasanBelumSiap: data['alasan_belum_siap'] as String?,
      kertas: 'asli',
      revisi: data['revisi'] == null ? null : '${data['revisi']}',
      modeUji: data['mode_uji'] as bool? ?? false,
      perluKonfirmasiLab: data['perlu_konfirmasi_lab'] as bool? ?? false,
      revisiTercetak: data['revisi_tercetak'] as bool? ?? true,
      halamanPt: w == null || h == null || w <= 0 || h <= 0
          ? null
          : (w: w, h: h),
      jangkarTeks: parseListAman(
        geometri['jangkar_teks'],
        JangkarTeks.fromJson,
      ),
      selAsli: [
        if (selMentah is Map<String, dynamic>)
          for (final e in selMentah.entries)
            if (e.value is Map<String, dynamic>)
              SelTemplateAsli.fromJson(e.key, e.value as Map<String, dynamic>),
      ],
      isian: parseListAman(data['isian'], IsianTemplate.fromJson),
      centang: parseListAman(data['centang'], CentangTemplate.fromJson),
    );
  }
}

/// Kunci `asli` pada satu entri `GET /worksheet-templates`: kesiapan formulir
/// ASLI lab untuk jenis lembar itu (kontrak API `perintah-frontend-templat-asli`).
///
/// Semua bendera datang dari server; HP tidak menghitung kesiapan sendiri.
/// [boleh] hanya MENGGABUNGKAN bendera itu persis seperti penolakan di server
/// (`PemrosesScanLembarKerja`), supaya tombol beranda tidak pernah lebih longgar
/// dari server.
///
/// Tahan kunci hilang: `asli` tidak ada atau bukan peta = [tidakAda], dan
/// bendera yang kurang = `false`/`null` (APK ini boleh bertemu server yang
/// belum mengirimnya). Satu pengecualian, ke arah aman: `perlu_konfirmasi_lab`
/// yang hilang atau bukan bool dibaca `true` (pintu tertutup).
class AsliDiDaftar {
  const AsliDiDaftar({
    this.ada = false,
    this.kodeDokumen,
    this.revisi,
    this.siapPindai = false,
    this.modeUji = false,
    this.perluKonfirmasiLab = false,
    this.mode,
    this.bolehAi = false,
  });

  /// `peta` = formulir asli terpetakan, `ai` = tanpa peta (jalur AI). `null` =
  /// server lama yang belum mengirimnya.
  final String? mode;

  /// Server menyatakan jenis ini punya lembar yang bisa dibaca jalur AI
  /// (`boleh_ai` di entri daftar), tanpa peta formulir kertas.
  final bool bolehAi;

  /// Boleh dipindai lewat peta ([boleh]) ATAU lewat jalur AI ([bolehAi]).
  bool get bisaDipindai => boleh || bolehAi;

  /// Tidak ada formulir asli yang bisa dipilih tanpa kode FM dari kertas.
  static const tidakAda = AsliDiDaftar();

  /// Server punya formulir asli yang bisa dipilih untuk jenis ini. `false`
  /// bukan berarti "tidak punya formulir": template ber-banyak formulir
  /// (Micrometer 0522.A-D) juga `false`, dan jalur pindai dari kertas tetap
  /// menemukannya lewat kode FM yang terbaca.
  final bool ada;

  /// Kode FM tercetak TANPA `_Rev.n` (`SIDIK-FM-CAL-0509`).
  final String? kodeDokumen;

  /// Nomor revisi saja (`"4"`); `null` = tidak tercatat.
  final String? revisi;

  /// Geometri formulir terbukti di foto nyata (>= 20 foto).
  final bool siapPindai;

  /// Saklar server `OCR_FORMULIR_ASLI_UJI`: boleh dicoba, semua sel maksimal
  /// kuning.
  final bool modeUji;

  /// Pemetaan kolom ke titik masih asumsi: server MENOLAK pindai formulir ini
  /// apa pun bendera lainnya.
  final bool perluKonfirmasiLab;

  /// Aturan "boleh dipindai" persis seperti kontrak:
  /// `ada && !perluKonfirmasiLab && (siapPindai || modeUji) && revisi != null`.
  bool get boleh =>
      ada && !perluKonfirmasiLab && (siapPindai || modeUji) && revisi != null;

  factory AsliDiDaftar.dari(Object? json, {bool bolehAi = false}) {
    if (json is! Map<String, dynamic>) {
      return bolehAi ? const AsliDiDaftar(bolehAi: true) : tidakAda;
    }

    // Revisi hanya teks atau angka (`"4"` / `4`); peta, daftar, dsb. = tidak
    // tercatat (server menolak pindai tanpa revisi angka).
    final revisiMentah = json['revisi'];
    final revisi = revisiMentah is String || revisiMentah is num
        ? '$revisiMentah'.trim()
        : null;

    // Hanya `true` sungguhan yang menyalakan bendera. Pengecualian: nilai
    // `perlu_konfirmasi_lab` yang HILANG atau bukan bool dibaca TRUE (menutup
    // pintu). Server selalu mengirim keenam kunci, jadi kunci ini hilang hanya
    // pada bentuk yang tidak dikenal; salah baca ke arah itu cuma
    // menyembunyikan tombol, tidak pernah melonggarkan server.
    final konfirmasi = json['perlu_konfirmasi_lab'];

    return AsliDiDaftar(
      ada: json['ada'] == true,
      kodeDokumen: json['kode_dokumen'] is String
          ? json['kode_dokumen'] as String
          : null,
      revisi: revisi == null || revisi.isEmpty ? null : revisi,
      siapPindai: json['siap_pindai'] == true,
      modeUji: json['mode_uji'] == true,
      perluKonfirmasiLab: konfirmasi is bool ? konfirmasi : true,
      mode: json['mode'] is String ? json['mode'] as String : null,
      bolehAi: bolehAi,
    );
  }
}

/// Kotak TERNORMAL 0..1 terhadap halaman, atau `null` — butir yang letaknya
/// tidak diketahui server. `null` = jangan dibaca, bukan "kotak 0×0".
KotakSel? _kotakTernormal(Object? json) =>
    json is Map<String, dynamic> ? KotakSel.fromJson(json) : null;

/// Satu kata cetak formulir asli berikut kotaknya (ternormal).
class JangkarTeks {
  const JangkarTeks({required this.teks, required this.kotak});

  final String teks;
  final KotakSel kotak;

  factory JangkarTeks.fromJson(Map<String, dynamic> json) => JangkarTeks(
    teks: '${json['teks'] ?? ''}',
    kotak: KotakSel.fromJson(
      json['kotak'] as Map<String, dynamic>? ?? const {},
    ),
  );
}

/// Satu sel tabel formulir asli.
///
/// Bagian kuncinya (`tabel_id`, `baris_ke`, `repeat_no`, `field_id`) dibaca
/// dari entri server, BUKAN dipecah dari string kunci — kunci itu bahasa
/// server dan bentuknya boleh berubah tanpa HP ikut tahu.
class SelTemplateAsli {
  const SelTemplateAsli({
    required this.kunci,
    required this.tabelId,
    required this.barisKe,
    required this.repeatNo,
    required this.fieldId,
    this.tahap,
    this.aturan,
    this.titikUkur,
    this.standardId,
    this.kotak,
  });

  final String kunci;
  final String tabelId;

  /// `tahap` tabelnya (`sebelum_adjustment`/`sesudah_adjustment`). Bersama
  /// [tabelId] dipakai mencocokkan tabel lembar: dua tabel tidak boleh
  /// tertukar hanya karena grupnya sama.
  final String? tahap;

  /// Batas angka sel ini dari server (`aturan`), dipakai memeriksa di HP.
  final AturanSelAsli? aturan;
  final int barisKe;
  final int repeatNo;
  final String fieldId;

  /// Bukti pembanding, bukan bagian kunci — sama dengan jalur cetak.
  final double? titikUkur;
  final int? standardId;

  /// Ternormal 0..1; `null` = jangan dibaca.
  final KotakSel? kotak;

  factory SelTemplateAsli.fromJson(String kunci, Map<String, dynamic> json) =>
      SelTemplateAsli(
        kunci: json['kunci'] as String? ?? kunci,
        tabelId: json['tabel_id'] as String? ?? '',
        barisKe: (json['baris_ke'] as num?)?.toInt() ?? 0,
        repeatNo: (json['repeat_no'] as num?)?.toInt() ?? 0,
        fieldId: json['field_id'] as String? ?? '',
        tahap: json['tahap'] as String?,
        aturan: AturanSelAsli.dari(json['aturan']),
        titikUkur: (json['titik_ukur'] as num?)?.toDouble(),
        standardId: (json['standard_id'] as num?)?.toInt(),
        kotak: _kotakTernormal(json['kotak']),
      );
}

/// Batas angka satu sel — salinan `aturan` server (`ValidasiSel::periksaKeras`).
/// Di luar batas = MERAH dan dikosongkan di HP; server tetap memutuskan ulang.
class AturanSelAsli {
  const AturanSelAsli({
    this.min,
    this.maks,
    this.nominal,
    this.rasioMin,
    this.rasioMaks,
    this.resolusi,
    this.desimal,
    this.izinkanMinus,
    this.bolehBulat,
  });

  final double? min;
  final double? maks;
  final double? nominal;
  final double? rasioMin;
  final double? rasioMaks;

  /// `izinkan_minus` dari server: sel ini boleh bertanda minus. `null` = server
  /// tidak menyebut. Dipakai gerbang format mesin angka
  /// (`AturanFormatSel.dari`), tidak oleh [lolos].
  final bool? izinkanMinus;

  /// Resolusi & jumlah desimal yang diharapkan server
  /// (`TemplateLembarKerja::aturanPembacaan`). Dipakai aturan nalar
  /// formulir asli (`AturanFormulirAsli`), tidak oleh [lolos].
  final double? resolusi;
  final int? desimal;

  /// `boleh_bulat` dari server: sel ini boleh ditulis "0" polos (tanpa pemisah
  /// dan tanpa desimal), mis. baris M0 timbangan Piston. FIELD USULAN: server
  /// BELUM mengirimnya, jadi sekarang selalu `null`. Hanya bool sungguhan
  /// yang dibaca; tanpa penanda ini gerbang format mesin angka menolak "0"
  /// polos (`AturanFormatSel.nolBulat`). Dipakai gerbang format, tidak oleh
  /// [lolos].
  final bool? bolehBulat;

  static AturanSelAsli? dari(Object? json) {
    if (json is! Map<String, dynamic> || json['tipe'] != 'desimal') return null;

    double? d(String k) => (json[k] as num?)?.toDouble();

    return AturanSelAsli(
      min: d('min'),
      maks: d('maks'),
      nominal: d('nominal'),
      rasioMin: d('rasio_min'),
      rasioMaks: d('rasio_maks'),
      resolusi: d('resolusi'),
      desimal: (json['desimal'] as num?)?.toInt(),
      // Hanya bool sungguhan: 0/1 atau "true" dari server yang aneh = tidak
      // diketahui, bukan galat yang menjatuhkan seluruh templat.
      izinkanMinus: json['izinkan_minus'] is bool
          ? json['izinkan_minus'] as bool
          : null,
      bolehBulat: json['boleh_bulat'] is bool
          ? json['boleh_bulat'] as bool
          : null,
    );
  }

  /// Sama dengan server: rentang min/maks, lalu rasio ke nominal (penangkap
  /// koma geser) — nol tidak dirasiokan.
  bool lolos(double nilai) {
    if ((min != null && nilai < min!) || (maks != null && nilai > maks!)) {
      return false;
    }

    final nom = nominal;
    if (nom != null && nom.abs() > 0 && nilai != 0) {
      final rasio = (nilai / nom).abs();
      if ((rasioMin != null && rasio < rasioMin!) ||
          (rasioMaks != null && rasio > rasioMaks!)) {
        return false;
      }
    }

    return true;
  }
}

/// Isian di luar tabel (mis. `suhu_awal`). [cara] mengikuti PANDUAN §4.
class IsianTemplate {
  const IsianTemplate({required this.kode, this.cara, this.kotak});

  final String kode;
  final String? cara;
  final KotakSel? kotak;

  factory IsianTemplate.fromJson(Map<String, dynamic> json) => IsianTemplate(
    kode: json['kode'] as String? ?? '',
    cara: json['cara'] as String?,
    kotak: _kotakTernormal(json['kotak']),
  );
}

/// Kotak centang formulir asli.
///
/// Identitasnya `kode` + [pilihan] (TH-n: satu nilai yang dipilih) ATAU `kode`
/// + [barisKe] (Usage Check per baris tercetak). HP tidak pernah menebak baris
/// dari urutan (PANDUAN §6 butir 5) — keduanya dikirim balik apa adanya.
class CentangTemplate {
  const CentangTemplate({
    required this.kode,
    this.pilihan,
    this.barisKe,
    this.label,
    this.kotak,
  });

  final String kode;
  final String? pilihan;
  final int? barisKe;

  /// Tulisan baris tercetak (Usage Check), mis. `pH Buffer Solutions 4`.
  final String? label;
  final KotakSel? kotak;

  /// Identitas yang sama dengan `idCentang()` di server.
  String get id => '$kode|${pilihan ?? ''}|${barisKe ?? ''}';

  factory CentangTemplate.fromJson(Map<String, dynamic> json) =>
      CentangTemplate(
        kode: json['kode'] as String? ?? '',
        pilihan: json['pilihan'] as String?,
        barisKe: (json['baris_ke'] as num?)?.toInt(),
        label: json['label'] as String?,
        kotak: _kotakTernormal(json['kotak']),
      );
}

/// Satu label tercetak yang ikut dibaca sebagai bukti barisnya nggak geser.
class JangkarTemplate {
  const JangkarTemplate({
    required this.fieldId,
    required this.repeatNo,
    required this.teks,
    required this.kotak,
  });

  final String fieldId;
  final int repeatNo;

  /// Teks yang MESTI kebaca di kotak itu. Yang dikirim balik ke server cuma
  /// cocok/nggaknya — servernya yang mutusin artinya.
  final String teks;

  /// Kotak di ruang citra hasil warp. Bisa `0×0` selama geometrinya masih
  /// rangka: berkas `ocr:rangka-geometri` nulis `{x:0,y:0,w:0,h:0}` buat semua
  /// jangkar. Kotak sebesar itu nggak bisa dipotong, jadi jangkarnya nggak
  /// dibaca — dan yang dikirim BUKAN `cocok: true` karangan, tapi nggak ada
  /// sama sekali, biar servernya yang nolak dengan alasan yang jujur.
  final KotakSel kotak;

  bool get bisaDibaca => kotak.w >= 1 && kotak.h >= 1;

  factory JangkarTemplate.fromJson(Map<String, dynamic> json) =>
      JangkarTemplate(
        fieldId: json['field_id'] as String? ?? '',
        repeatNo: (json['repeat_no'] as num?)?.toInt() ?? 0,
        teks: '${json['teks'] ?? ''}',
        kotak: KotakSel.fromJson(
          json['kotak'] as Map<String, dynamic>? ?? const {},
        ),
      );
}

/// Satu tabel di template pindai.
class TabelTemplate {
  const TabelTemplate({
    required this.tabelId,
    required this.judul,
    required this.baris,
    required this.kolom,
    required this.pengulangan,
    this.tahap,
    this.labelPengulangan = const {},
  });

  /// Label pengulangan yang tercetak di kertas (piston: 1 -> "M0", 2 -> "M1").
  /// Kosong bila kertas tidak mencetaknya; server mengirim `[]` atau peta.
  final Map<int, String> labelPengulangan;

  /// Tahap tabel; bersama [tabelId] menentukan tabel lembar yang dituju.
  final String? tahap;

  /// **Identitas tabel dari server — unik per tabel lembar.** Pakai apa adanya
  /// bersama [tahap]. Dasarnya `grup ?? tahap`; kalau dua tabel sama dasarnya
  /// (Before/After 0515) server menambah `_{tahap}`.
  ///
  /// Catatan lama: **`grup ?? tahap`, BUKAN `tahap` doang.**
  ///
  /// Spectrophotometer punya tiga tabel ber-`tahap` sama
  /// (`sesudah_adjustment`) yang cuma dibedain `grup`. Pakai `tahap` doang
  /// bikin ketiganya saling nimpa, dan angka Holmium mendarat di baris
  /// Didynium tanpa satu pun error muncul.
  final String tabelId;

  final String judul;
  final List<BarisTemplate> baris;
  final List<KolomTemplate> kolom;
  final List<int> pengulangan;

  factory TabelTemplate.fromJson(Map<String, dynamic> json) => TabelTemplate(
    tabelId: json['tabel_id'] as String? ?? '',
    tahap: json['tahap'] as String?,
    judul: json['judul'] as String? ?? '',
    baris: parseListAman(json['baris'], BarisTemplate.fromJson),
    kolom: parseListAman(json['kolom'], KolomTemplate.fromJson),
    pengulangan: (json['pengulangan'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((e) => e.toInt())
        .toList(),
    labelPengulangan: {
      if (json['label_pengulangan'] is Map)
        for (final e in (json['label_pengulangan'] as Map).entries)
          if (int.tryParse('${e.key}') != null && e.value is String)
            int.parse('${e.key}'): e.value as String,
    },
  );
}

/// Satu baris tabel template — nomor barisnya yang jadi bagian kunci sel.
class BarisTemplate {
  const BarisTemplate({
    required this.barisKe,
    required this.titikUkur,
    required this.label,
    this.tipe,
    this.standardId,
    this.satuan,
    this.resolusi,
    this.desimal,
  });

  final int barisKe;
  final double titikUkur;
  final String label;

  /// Bentuk isi baris: `angka` atau `jam` (baris `Time` Autoklaf). `null` = server
  /// tidak menyebutnya. Dipakai OCR awan: hanya baris `angka` yang potongannya
  /// boleh dikirim, dan `null` TIDAK dianggap `angka` (gagal tertutup).
  final String? tipe;

  /// Bukti pembanding yang ikut dikirim balik per sel, **bukan** bagian kunci.
  /// Kalau HP ngirim nilai yang beda dari template, seluruh pemetaan dibatalin
  /// — dan itu memang yang diinginkan.
  final int? standardId;

  final String? satuan;
  final double? resolusi;

  /// `null` kalau `equipment_id` nggak ikut dikirim: satuan/resolusi/desimal
  /// lahir dari alat pelanggan. Jangan diisi nilai bawaan sendiri.
  final int? desimal;

  factory BarisTemplate.fromJson(Map<String, dynamic> json) => BarisTemplate(
    barisKe: (json['baris_ke'] as num?)?.toInt() ?? 0,
    titikUkur: (json['titik_ukur'] as num?)?.toDouble() ?? 0,
    label: json['label'] as String? ?? '',
    tipe: json['tipe'] is String ? json['tipe'] as String : null,
    standardId: (json['standard_id'] as num?)?.toInt(),
    satuan: json['satuan'] as String?,
    resolusi: (json['resolusi'] as num?)?.toDouble(),
    desimal: (json['desimal'] as num?)?.toInt(),
  );
}

/// Satu kolom di dalam sel — `field_id` yang jadi bagian kunci sel.
class KolomTemplate {
  const KolomTemplate({
    required this.fieldId,
    required this.label,
    this.satuan,
  });

  final String fieldId;
  final String label;
  final String? satuan;

  factory KolomTemplate.fromJson(Map<String, dynamic> json) => KolomTemplate(
    fieldId: json['field_id'] as String? ?? '',
    label: json['label'] as String? ?? '',
    satuan: json['satuan'] as String?,
  );
}

/// Kotak satu sel di ruang citra hasil warp.
class KotakSel {
  const KotakSel({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });

  final double x;
  final double y;
  final double w;
  final double h;

  factory KotakSel.fromJson(Map<String, dynamic> json) => KotakSel(
    x: (json['x'] as num?)?.toDouble() ?? 0,
    y: (json['y'] as num?)?.toDouble() ?? 0,
    w: (json['w'] as num?)?.toDouble() ?? 0,
    h: (json['h'] as num?)?.toDouble() ?? 0,
  );
}
