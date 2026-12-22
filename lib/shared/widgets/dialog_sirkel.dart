import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-R7: satu pintu dialog aplikasi (pengganti `showDialog`), dengan gerak ala
/// alert iOS: latar meredup, dialog memudar masuk sambil mengecil dari skala
/// 1,06 ke 1, lalu ditutup dengan pudar cepat. Langsung tampil bila animasi
/// dimatikan.
///
/// Dasar: Apple HIG Motion — gerak singkat yang memusatkan perhatian ke
/// keputusan yang diminta, lalu diam.
///
/// Perilaku lain sama dengan `showDialog`: tema dari [context] pemanggil,
/// aman area sistem, ketuk di luar menutup dialog bila [barrierDismissible]
/// (hasil null), dan hasil `Navigator.pop` dikembalikan. Isi [builder] tetap
/// AlertDialog `scrollable: true` (aturan 7.5, lihat sheet_form.dart).
Future<T?> tampilkanDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final tema = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor:
        DialogTheme.of(context).barrierColor ??
        Theme.of(context).colorScheme.scrim.withValues(alpha: _alfaLatar),
    transitionDuration: AppMotion.durasi(context, AppMotion.dialog),
    pageBuilder: (_, _, _) =>
        SafeArea(child: tema.wrap(Builder(builder: builder))),
    transitionBuilder: (_, animasi, _, child) => _transisi(animasi, child),
  );
}

/// Kepekatan latar di belakang dialog (sama dengan bawaan Material).
const _alfaLatar = 0.54;

/// Dipanggil setiap frame transisi, jadi arah geraknya dibaca dari status:
/// menutup = hanya memudar (skala tetap 1) dan selesai lebih awal.
Widget _transisi(Animation<double> animasi, Widget child) {
  final menutup = animasi.status == AnimationStatus.reverse;
  final pudar = CurveTween(
    curve: menutup ? AppMotion.kurvaDialogKeluar : AppMotion.kurvaMelambat,
  );
  final skala = Tween<double>(
    begin: menutup ? 1 : AppMotion.skalaDialog,
    end: 1,
  ).chain(CurveTween(curve: AppMotion.kurvaMelambat));
  return FadeTransition(
    opacity: animasi.drive(pudar),
    child: ScaleTransition(scale: animasi.drive(skala), child: child),
  );
}
