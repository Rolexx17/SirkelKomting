import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_haptik.dart';
import 'sirkel_strings.dart';

/// 9-J4: satu-satunya pintu ke Clipboard di aplikasi (dijaga test aturan
/// kode jelajah_test). Dipakai "Ajak teman" dan "Salin tautan" sheet sesi.
Future<void> salinKeClipboard(String teks) =>
    Clipboard.setData(ClipboardData(text: teks));

/// 9-J3: "Ajak teman" — menyalin tautan sirkel [sirkelId] ke Clipboard
/// (simulasi, tanpa server), lalu memberi tahu lewat SnackBar dan getar
/// ringan. Dipakai AppBar Detail Sirkel dan dialog gabung.
///
/// Dasar: Self-Determination Theory (rasa terhubung) — mengajak teman
/// belajar bareng cukup satu ketukan.
Future<void> salinTautanSirkel(BuildContext context, String sirkelId) async {
  final messenger = ScaffoldMessenger.of(context);
  await salinKeClipboard(SirkelStrings.tautanSirkel(sirkelId));
  AppHaptik.ringan();
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text(SirkelStrings.tautanDisalin)));
}
