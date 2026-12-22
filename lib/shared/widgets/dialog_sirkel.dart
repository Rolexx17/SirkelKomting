import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'sheet_form.dart' show alfaTirai;

/// 9-R7: satu pintu dialog aplikasi (pengganti `showDialog`), dengan gerak ala
/// alert iOS: latar meredup, dialog memudar masuk sambil mengecil dari skala
/// [AppMotion.skalaDialog] ke 1, lalu ditutup dengan pudar cepat. Langsung
/// tampil bila animasi dimatikan.
///
/// 9-R9: kartunya berbahan kaca: halaman di belakangnya diburamkan sekali,
/// lalu dialog tembus pandang bertepi cahaya digambar di atasnya (AlertDialog
/// tetap dipakai). Aksi utama (FilledButton) bertulisan tebal ala iOS.
/// "Kurangi transparansi" → dialog solid tanpa blur.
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
        Theme.of(context).colorScheme.scrim.withValues(alpha: alfaTirai),
    transitionDuration: AppMotion.durasi(context, AppMotion.dialog),
    pageBuilder: (_, _, _) => tema.wrap(
      _LatarDialog(
        child: SafeArea(child: Builder(builder: builder)),
      ),
    ),
    transitionBuilder: (_, animasi, _, child) => _transisi(animasi, child),
  );
}

/// 9-R9: blur seluruh halaman + tema dialog kaca untuk [child].
class _LatarDialog extends StatelessWidget {
  const _LatarDialog({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final scheme = tema.colorScheme;
    final solid = context.kurangiTransparansi;
    final (terang, redup) = TepiCahaya.warna(scheme);
    final kepekatan = KacaBuram.alfaVarian(
      VarianKaca.lembar,
      scheme.brightness,
    );
    return Theme(
      data: tema.copyWith(
        dialogTheme: solid
            ? null
            : tema.dialogTheme.copyWith(
                backgroundColor: scheme.surface.withValues(alpha: kepekatan),
                shape: BentukKaca(
                  borderRadius: BorderRadius.circular(AppSizes.radiusXL),
                  terang: terang,
                  redup: redup,
                ),
              ),
        filledButtonTheme: FilledButtonThemeData(
          style: tema.filledButtonTheme.style?.copyWith(
            textStyle: WidgetStatePropertyAll(
              tema.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Ketukan di luar dialog tetap sampai ke tirai (menutup dialog).
          IgnorePointer(
            child: solid ? const SizedBox.shrink() : const KacaBuram.latar(),
          ),
          child,
        ],
      ),
    );
  }
}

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
