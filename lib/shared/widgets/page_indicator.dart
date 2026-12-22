import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'pil_meleleh.dart';

/// Titik penanda halaman. Titik aktif berupa pil memanjang 28 px (primary),
/// lainnya titik 8 px (outlineVariant). 9-R9: pilnya satu dan meluncur
/// "meleleh" ke halaman berikutnya ([PilMeleleh], sama dengan pil tab bawah),
/// sementara titik-titik di sekitarnya memberi ruang.
class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.semanticsLabel,
  });

  final int count;
  final int currentIndex;

  /// 8-R1: lebar pil titik aktif (semula 24).
  static const lebarAktif = 28.0;

  /// Label pembaca layar, misalnya "Langkah 2 dari 6" (7-R2). null = titik
  /// tidak diberi label (dekoratif, seperti di Onboarding).
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final deretan = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final aktif = i == currentIndex;
        // Umpan balik: ruang titik aktif melebar halus saat slide berpindah;
        // warnanya dari pil di atasnya.
        return AnimatedContainer(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          curve: AppMotion.kurva,
          margin: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
          width: aktif ? lebarAktif : AppSizes.s,
          height: AppSizes.s,
          // Pil (StadiumBorder) seperti chip dan tombol Iterasi 8.
          decoration: ShapeDecoration(
            color: aktif
                ? scheme.outlineVariant.withValues(alpha: 0)
                : scheme.outlineVariant,
            shape: const StadiumBorder(),
          ),
        );
      }),
    );
    // Ruang titik ke-i dimulai di i × (titik + jarak kiri-kanan).
    const langkah = AppSizes.s + AppSizes.xs * 2;
    final titik = Stack(
      children: [
        deretan,
        Positioned.fill(
          child: PilMeleleh(
            kotak: Rect.fromLTWH(
              currentIndex * langkah + AppSizes.xs,
              0,
              lebarAktif,
              AppSizes.s,
            ),
            warna: scheme.primary,
          ),
        ),
      ],
    );
    final label = semanticsLabel;
    if (label == null) return titik;
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(child: titik),
    );
  }
}
