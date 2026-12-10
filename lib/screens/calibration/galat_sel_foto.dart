import '../../services/auth_service.dart';

/// Kode galat server untuk gerbang "Tahan sampai dicek" di sisi API
/// (`422 sel_foto_belum_dicek`, docs/kontrak-api.md bagian Kalibrasi).
const kodeSelFotoBelumDicek = 'sel_foto_belum_dicek';

/// Jumlah sel hasil foto yang menurut server belum dicek, atau `null` kalau
/// [error] bukan penolakan gerbang itu.
///
/// Gerbang di HP biasanya sudah menahan lebih dulu; ini jaring untuk keadaan
/// HP dan server tidak sepakat (mis. sel yatim yang tidak tampil di daftar
/// cek). Jumlah dari server dipakai apa adanya; bentuk yang tak terbaca jatuh
/// ke panjang daftar `sel`, minimal 1.
int? jumlahSelFotoDitahanServer(Object? error) {
  if (error is! ApiException ||
      error.status != 422 ||
      error.body['kode'] != kodeSelFotoBelumDicek) {
    return null;
  }

  final jumlah = error.body['jumlah'];
  if (jumlah is int && jumlah > 0) return jumlah;

  final sel = error.body['sel'];
  if (sel is List && sel.isNotEmpty) return sel.length;

  return 1;
}
