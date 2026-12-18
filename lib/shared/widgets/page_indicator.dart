import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';

/// Titik penanda halaman. Titik aktif melebar 24 px (primary), lainnya 8 px (outlineVariant).
class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.semanticsLabel,
  });

  final int count;
  final int currentIndex;

  /// Label pembaca layar, misalnya "Langkah 2 dari 6" (7-R2). null = titik
  /// tidak diberi label (dekoratif, seperti di Onboarding).
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final titik = Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final aktif = i == currentIndex;
        // Umpan balik: titik aktif melebar & berganti warna halus saat slide berpindah.
        return AnimatedContainer(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          curve: AppMotion.kurva,
          margin: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
          width: aktif ? AppSizes.xl : AppSizes.s,
          height: AppSizes.s,
          decoration: BoxDecoration(
            color: aktif ? scheme.primary : scheme.outlineVariant,
            borderRadius: const BorderRadius.all(Radius.circular(AppSizes.xs)),
          ),
        );
      }),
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
