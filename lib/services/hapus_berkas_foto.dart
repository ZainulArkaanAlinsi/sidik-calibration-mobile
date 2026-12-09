import 'dart:io';

/// Hapus berkas foto sementara sesudah byte-nya terbaca. Galat ditelan:
/// sampah yang tak terhapus bukan alasan menolak foto (sapuan
/// `sapuBerkasPindaiLama` membersihkannya kemudian).
Future<void> hapusBerkasFoto(File berkas) async {
  try {
    await berkas.delete();
  } catch (_) {
    // Terkunci / sudah hilang.
  }
}
