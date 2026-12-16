import '../../models/bacaan_lembar_awan.dart';
import '../../models/lembar_kerja.dart';
import '../../services/identitas_kertas.dart' show parseTanggalKertas;
import '../calibration/cek_bacaan_kamera.dart' show StatusCekSel;
import '../calibration/lembar_kerja_state.dart';

/// Isian lembar di LUAR tabel yang ikut terbaca dari foto: bidang identitas /
/// spesifikasi (range, resolusi, ...) menurut KUNCI field profil, dan kotak
/// centang standar. Semuanya USULAN dan hanya menyentuh kotak yang masih
/// kosong ATAU yang isinya masih persis hasil kamera sebelumnya (pindai ulang
/// memperbaiki bacaan lama); nilai teknisi tidak pernah ditimpa, dan bacaan
/// kosong tidak pernah menimpa apa pun. Yang tidak punya tempat di lembar ini
/// dilewati. Dipisah dari `lembar_kerja_state.dart` (beku): hanya
/// memakai anggota publiknya.
extension TambahanFotoIsian on LembarKerjaState {
  /// Tuang bidang di luar tabel ke kotak teks lembar. Dua sumber, urutan ini:
  ///  1. `data.semantik.bidang` (server memetakan ke kunci field profil);
  ///  2. label identitas -> field "range"/"resolusi" bila lembar ini punya
  ///     TEPAT SATU kotak untuk maksud itu (dua rentang = tidak ditebak).
  ///
  /// Mengembalikan jumlah kotak yang terisi.
  int terapkanBidangAwan(BacaanLembarAwan b) {
    var terisi = 0;
    final tipe = _tipeField();
    final satuanField = _satuanField();

    bool isi(String kode, String nilai) {
      final kotak = teks[kode];
      var v = nilai.trim();
      if (kotak == null || v.isEmpty) return false;
      final t = tipe[kode];
      // Kotak angka hanya menerima tulisan yang memang satu angka; satuan di
      // belakangnya diterima bila SAMA dengan satuan field (angka tak diubah).
      if (t == TipeField.angka) {
        final angka = _angkaBersatuan(v, satuanField[kode]);
        if (angka == null) return false;
        v = angka;
      }
      // Terisi: hanya boleh ditimpa bila isinya masih hasil kamera yang belum
      // diubah/dikonfirmasi teknisi.
      if (kotak.text.trim().isNotEmpty) {
        final masihKamera =
            isianDariFoto.contains(kode) &&
            cekIsian.status(kode, ditandai: true, teks: kotak.text) ==
                StatusCekSel.perluCek;
        if (!masihKamera) return false;
      }
      if (t != TipeField.teks &&
          t != TipeField.teksPanjang &&
          t != TipeField.angka) {
        return false;
      }
      kotak.text = v;
      isianDariFoto.add(kode);
      cekIsian.tandai(kode, kotak.text);
      terisi++;

      return true;
    }

    // Field PILIHAN (mis. Lokasi Inlab/Insitu): server mengirim LABEL opsi yang
    // tercetak ("Inlab") atau kodenya ("lab"). Hanya cocok PERSIS dengan label
    // ATAU nilai SATU opsi (tanpa beda huruf besar/kecil) yang diisi; selain
    // itu dibiarkan kosong. Kotak yang sudah diketik teknisi tidak ditimpa.
    final fieldPerKode = {
      for (final bagian in bentuk.bagian)
        for (final f in bagian.field) f.kode: f,
    };
    bool isiPilihan(String kode, String teksPilihan) {
      final f = fieldPerKode[kode];
      final kotak = teks[kode];
      if (f == null || kotak == null || f.spesifikasiAlat) return false;
      final k = teksPilihan.trim().toLowerCase();
      if (k.isEmpty) return false;
      final cocok = {
        for (final p in f.pilihan)
          if (p.label.trim().toLowerCase() == k ||
              p.nilai.trim().toLowerCase() == k)
            p.nilai,
      };
      if (cocok.length != 1) return false;
      if (kotak.text.trim().isNotEmpty &&
          !(isianDariFoto.contains(kode) &&
              cekIsian.status(kode, ditandai: true, teks: kotak.text) ==
                  StatusCekSel.perluCek)) {
        return false;
      }
      if (kotak.text == cocok.single) return false;
      kotak.text = cocok.single;
      isianDariFoto.add(kode);
      cekIsian.tandai(kode, kotak.text);
      terisi++;

      return true;
    }

    // Tanggal tulisan kertas (hari-bulan-tahun, `parseTanggalKertas` tidak
    // menebak): kosong, masih bawaan, atau masih tanggal kamera sebelumnya.
    bool isiTanggal(String kode, String teksTanggal) {
      final tgl = parseTanggalKertas(teksTanggal, sekarang: DateTime.now());
      if (tgl == null || !tanggalBolehDiisiKamera(kode)) return false;
      if (tanggal[kode] == tgl) return false;
      tanggal.tulisSistem(kode, tgl);
      tanggalDariKamera[kode] = tgl;
      return true;
    }

    final sem = b.semantik;
    if (sem != null) {
      for (final e in sem.bidang.entries) {
        final v = e.value;
        if (!v.bisaDiisi || v.teks == null) continue;
        if (tipe[e.key] == TipeField.pilihan) {
          if (!v.ragu) isiPilihan(e.key, v.teks!);
          continue;
        }
        if (tipe[e.key] == TipeField.tanggal) {
          // Tanggal: hanya yang valid DAN tidak ragu; ambigu = dibiarkan.
          if (!v.ragu && isiTanggal(e.key, v.teks!)) terisi++;
          continue;
        }
        isi(e.key, v.teks!);
      }
    }

    // Cadangan lewat label tercetak (juga bila semantik gagal / timeout).
    for (final i in b.identitas) {
      final nilai = i.nilai;
      if (nilai == null) continue;
      final l = i.label.toLowerCase();
      final maksud = _labelRange.hasMatch(l)
          ? _Maksud.range
          : _labelResolusi.hasMatch(l)
          ? _Maksud.resolusi
          : null;
      if (maksud == null) continue;
      final calon = [
        for (final k in teks.keys)
          if (_cocokMaksud(k, maksud)) k,
      ];
      // Tepat satu kotak yang kosong; lebih dari satu = ambigu, dibiarkan.
      if (calon.length != 1) continue;
      isi(calon.single, nilai);
    }

    // Cadangan 2 (berlaku untuk lembar APA PUN, terdaftar atau tidak): label
    // yang tercetak di foto = label kotak lembar (teks dinormalkan, nomor urut
    // dibuang). Dua sumber: baris identitas, dan sel tabel foto berbentuk
    // "Label : nilai satuan" (kotak dimensi alat). Hanya kotak angka/teks yang
    // masih kosong dan yang SATU-SATUNYA berlabel itu; kotak yang diurus
    // sistem (alat terpilih, teknisi, pemeriksa) tidak disentuh. Nilai dituang
    // apa adanya dan ditandai "dari foto" seperti yang lain.
    // Kunci label ganda (mis. "1. Name" untuk alat DAN pemilik) = ambigu:
    // dihitung di semua kotak, termasuk yang diurus sistem, supaya nama alat
    // tidak pernah mendarat di kotak pemilik.
    final perLabel = <String, List<String>>{};
    for (final bagian in bentuk.bagian) {
      for (final f in bagian.field) {
        final k = _kunciLabel(f.label);
        if (k.isNotEmpty) perLabel.putIfAbsent(k, () => []).add(f.kode);
      }
    }
    final bagianPenutup = {
      for (final bagian in bentuk.bagian)
        if (bagian.kode == 'penutup')
          for (final f in bagian.field) f.kode,
    };
    void dariLabel(String label, String? nilai) {
      if (nilai == null) return;
      final calon = perLabel[_kunciLabel(label)];
      if (calon == null || calon.length != 1) return;
      final kode = calon.single;
      if (_kodeDiurusSistem.hasMatch(kode) || bagianPenutup.contains(kode)) {
        return;
      }
      isi(kode, nilai);
    }

    for (final i in b.identitas) {
      dariLabel(i.label, i.nilai);
    }
    for (final t in b.tabel) {
      for (final baris in t.baris) {
        for (final sel in baris) {
          final m = _labelNilai.firstMatch(sel.teks ?? '');
          if (m == null) continue;
          final angka = _angkaDenganSatuan.firstMatch(m.group(2)!.trim());
          if (angka != null) dariLabel(m.group(1)!, angka.group(1));
        }
      }
    }

    if (terisi > 0) {
      adaIsianDariFoto = true;
      revisiCek.value++;
    }

    return terisi;
  }

  /// Centang standar: tiap kotak yang TERCENTANG jelas (tanpa ragu) dicocokkan
  /// ke baris standar lembar lewat kemiripan label tercetak; hanya baris yang
  /// sudah terdaftar di master (punya `standard_id`) bisa dicentang. Kotak
  /// kosong / tidak jelas tidak menyentuh apa pun (centang lama tidak dilepas).
  ///
  /// Mengembalikan jumlah centang yang dipasang.
  int terapkanCentangAwan(List<CentangAwan> centang) {
    var terpasang = 0;
    final dipakai = <int>{};

    for (final bagian in bentuk.bagian) {
      if (bagian.baris.isEmpty) continue;
      final baris = bagian.baris;
      for (final c in centang) {
        if (c.dicentang != true || c.ragu) continue;
        final k = _kataLabel(c.label);
        if (k.isEmpty) continue;
        var terbaik = -1;
        var skorTerbaik = 0.0;
        var kembar = false;
        for (var i = 0; i < baris.length; i++) {
          final r = baris[i];
          final skor = [
            _kemiripan(k, _kataLabel(r.label)),
            _kemiripan(k, _kataLabel(r.labelCetak ?? '')),
            _kemiripan(k, _kataLabel(r.serialNumber ?? '')),
          ].reduce((a, b) => a > b ? a : b);
          if (skor > skorTerbaik) {
            skorTerbaik = skor;
            terbaik = i;
            kembar = false;
          } else if (skor == skorTerbaik && skor > 0) {
            kembar = true;
          }
        }
        if (terbaik < 0 || kembar || skorTerbaik < 0.34) {
          // Tanpa kemiripan kata: nomor urut tercetak ("3. Filter Std. ...")
          // = baris ke-3 daftar standar lembar (urutan kertas = urutan baris).
          final n = _nomorUrut.firstMatch(c.label.trim());
          final urut = n == null ? null : int.tryParse(n.group(1)!);
          if (urut == null ||
              urut < 1 ||
              urut > baris.length ||
              skorTerbaik > 0) {
            continue;
          }
          terbaik = urut - 1;
        }
        final id = baris[terbaik].standardId;
        if (id == null || dipakai.contains(id)) continue;
        final u = usage(id);
        if (u.dipakai) {
          dipakai.add(id);
          continue;
        }
        u.dipakai = true;
        centangDariFoto.add(id);
        cekIsian.tandai('standar|$id', 'dipakai');
        dipakai.add(id);
        terpasang++;
      }
    }

    if (terpasang > 0) {
      adaIsianDariFoto = true;
      revisiCek.value++;
    }

    return terpasang;
  }

  /// Kotak centang PILIHAN (Location Inlab/Insitu, TH-n "Thermohygro used"):
  /// untuk tiap kolom bertipe pilihan yang masih kosong, kotak yang tercentang
  /// jelas (tanpa ragu) dan cocok PENUH dengan tepat satu pilihan kolom itu
  /// mengisinya. Dua kotak tercentang yang menunjuk pilihan berbeda di satu
  /// kolom = tidak ditebak. Kolom yang sudah terisi tidak pernah ditimpa.
  ///
  /// Mengembalikan jumlah kolom yang terisi.
  int terapkanCentangPilihanAwan(List<CentangAwan> centang) {
    final tercentang = [
      for (final c in centang)
        if (c.dicentang == true && !c.ragu && _kataLabel(c.label).isNotEmpty) c,
    ];
    if (tercentang.isEmpty) return 0;

    var terisi = 0;
    for (final bagian in bentuk.bagian) {
      for (final f in bagian.field) {
        if (f.tipe != TipeField.pilihan || f.pilihan.isEmpty) continue;
        if (f.spesifikasiAlat) continue;
        final kotak = teks[f.kode];
        if (kotak == null || kotak.text.trim().isNotEmpty) continue;

        final cocok = <String>{};
        for (final c in tercentang) {
          final k = _kataLabel(c.label);
          for (final p in f.pilihan) {
            // Himpunan kata HARUS sama persis (label pilihan, atau grup + label):
            // "Buffer 1" tidak boleh mengisi pilihan "TH-1".
            final kp = _kataLabel(p.label);
            final kg = _kataLabel('${p.grup ?? ''} ${p.label}');
            if (kp.isNotEmpty && (_samaKata(k, kp) || _samaKata(k, kg))) {
              cocok.add(p.nilai);
            }
          }
        }
        if (cocok.length != 1) continue;

        kotak.text = cocok.single;
        isianDariFoto.add(f.kode);
        cekIsian.tandai(f.kode, kotak.text);
        terisi++;
      }
    }

    if (terisi > 0) {
      adaIsianDariFoto = true;
      revisiCek.value++;
    }

    return terisi;
  }

  Map<String, String?> _satuanField() => {
    for (final bagian in bentuk.bagian)
      for (final f in bagian.field) f.kode: f.satuan,
  };

  Map<String, TipeField> _tipeField() => {
    for (final bagian in bentuk.bagian)
      for (final f in bagian.field) f.kode: f.tipe,
  };
}

enum _Maksud { range, resolusi }

/// Kotak yang diisi sistem (alat terpilih, teknisi, pemeriksa), bukan dari foto.
final _kodeDiurusSistem = RegExp(r'^(equipment|teknisi|reviewer|room_id)');

/// "Panjang (P) : 0,35 m" -> label "Panjang (P)", nilai "0,35 m".
final _labelNilai = RegExp(r'^\s*([^:=\d][^:=]{1,40}?)\s*[:=]\s*(\S.*)$');

/// Bilangan di awal, boleh diikuti satuan pendek ("0,35 m", "0,0142 m³").
final _angkaDenganSatuan = RegExp(r'^([+-]?\d+(?:[.,]\d+)?)\s*[^\d\s]{0,4}$');

/// Kunci pembanding label: huruf kecil, nomor urut dan tanda baca dibuang.
String _kunciLabel(String s) => s
    .toLowerCase()
    .replaceFirst(RegExp(r'^\s*\d{1,2}\s*[.)]\s*'), '')
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .trim();

final _nomorUrut = RegExp(r'^(\d{1,2})\s*[.)]');

final _satuAngka = RegExp(r'^[+-]?\d+(?:[.,]\d+)?$');

final _angkaDenganToken = RegExp(r'^([+-]?\d+(?:[.,]\d+)?)\s*(\S{1,6})$');

/// Kelompok satuan yang dianggap SAMA tulisan (`°C`/`C`/`oC`, `%`/`%RH`/`RH`).
String? _kelompokSatuan(String? s) {
  final k = (s ?? '')
      .toLowerCase()
      .replaceAll('º', '°')
      .replaceAll('℃', '°c')
      .replaceAll(RegExp(r'\s+'), '');
  return switch (k) {
    '°c' || 'c' || 'oc' => 'celsius',
    '%' || '%rh' || 'rh' => 'persen',
    _ => null,
  };
}

/// Angka murni dari [v]: satu angka tanpa satuan, atau angka + token satuan
/// yang kelompoknya sama dengan [satuanField] ("23,5 °C" di kotak °C ->
/// "23,5"). Angkanya tidak diubah; satuan lain/tak dikenal = `null`.
String? _angkaBersatuan(String v, String? satuanField) {
  if (_satuAngka.hasMatch(v)) return v;
  final m = _angkaDenganToken.firstMatch(v);
  if (m == null) return null;
  final token = _kelompokSatuan(m.group(2));
  if (token == null || token != _kelompokSatuan(satuanField)) return null;
  return m.group(1);
}

final _labelRange = RegExp(
  r'\b(range|rentang|measuring|capacity|kapasitas)\b',
  caseSensitive: false,
);
final _labelResolusi = RegExp(
  r'(resolu|sensitiv|readab|division|skala)',
  caseSensitive: false,
);

bool _cocokMaksud(String kode, _Maksud m) {
  final ujung = (kode.contains('.') ? kode.split('.').last : kode)
      .toLowerCase();
  if (ujung.contains('satuan') ||
      ujung.contains('unit') ||
      ujung.contains('varian')) {
    return false;
  }

  return switch (m) {
    _Maksud.range => ujung.contains('rentang') || ujung.contains('range'),
    _Maksud.resolusi =>
      ujung.contains('resolusi') || ujung.contains('resolution'),
  };
}

/// Kata bermakna dari label standar (huruf kecil, tanpa nomor urut / tanda
/// baca; kata < 3 huruf dan kata umum dibuang).
Set<String> _kataLabel(String s) {
  const umum = {'filter', 'std', 'standard', 'standar', 'used', 'the', 'dan'};
  final bersih = s
      .toLowerCase()
      .replaceFirst(_nomorUrut, '')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();

  // Angka pendek ("4", "10" di "Buffer 4") membedakan baris yang namanya sama.
  return {
    for (final w in bersih.split(' '))
      if ((w.length >= 3 || RegExp(r'^\d+$').hasMatch(w)) && !umum.contains(w))
        w,
  };
}

/// Kemiripan dua himpunan kata: kata sama, atau salah satu awalan kata lain
/// (>= 4 huruf), dibagi ukuran himpunan terkecil.
bool _samaKata(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);

double _kemiripan(Set<String> a, Set<String> b) {
  if (a.isEmpty || b.isEmpty) return 0;
  var cocok = 0;
  for (final x in a) {
    final ada = b.any(
      (y) =>
          x == y ||
          (x.length >= 4 && y.startsWith(x)) ||
          (y.length >= 4 && x.startsWith(y)),
    );
    if (ada) cocok++;
  }

  return cocok / (a.length < b.length ? a.length : b.length);
}
