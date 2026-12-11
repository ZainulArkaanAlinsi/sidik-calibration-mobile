import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../services/gerbang_mutu_foto.dart';

/// Pemeriksa mutu yang dipakai alur pindai (tes menggantinya).
final pemeriksaMutuFotoProvider = Provider<PemeriksaMutuFoto>(
  (ref) => periksaMutuFoto,
);

/// Hasil gerbang mutu satu foto.
typedef HasilGerbangFoto = ({MasalahFoto? masalah, bool ulangi});

/// Periksa [bita] sebelum dikirim. Foto baik: langsung lanjut, TANPA dialog.
/// Foto jelas bermasalah: satu pertanyaan singkat [Ulangi] / [Tetap kirim].
/// `ulangi == true` = teknisi memilih jepret ulang (kirim dibatalkan).
/// Menutup dialog lewat tombol back = "Tetap kirim" (tidak menahan teknisi).
Future<HasilGerbangFoto> gerbangMutuFoto(
  BuildContext context,
  Uint8List bita, {
  PemeriksaMutuFoto periksa = periksaMutuFoto,
}) async {
  final masalah = await periksa(bita);
  if (masalah == null || !context.mounted) {
    return (masalah: masalah, ulangi: false);
  }
  final ulangi = await _tanyaUlangi(context, masalah);

  return (masalah: masalah, ulangi: ulangi);
}

Future<bool> _tanyaUlangi(BuildContext context, MasalahFoto masalah) async {
  final l10n = AppLocalizations.of(context);
  final judul = switch (masalah) {
    MasalahFoto.buram => l10n.pindaiFotoBuram,
    MasalahFoto.gelap => l10n.pindaiFotoGelap,
    MasalahFoto.silau => l10n.pindaiFotoSilau,
  };
  final pilih = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(judul),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.pindaiFotoTetapKirim),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.pindaiFotoUlangi),
        ),
      ],
    ),
  );

  return pilih ?? false;
}
