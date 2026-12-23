import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import 'kartu_kaca.dart';

/// 9-E15: pil kaca isi kecil di belakang teks atau label status yang berada
/// langsung di atas LatarHalaman.
///
/// Dasar: keterbacaan (WCAG 1.4.3) — warna primary, error, dan tertiary hanya
/// ±3,3:1 di atas gambar latar, tetapi ≥ 4,5:1 di atas kaca ini.
class PilKaca extends StatelessWidget {
  const PilKaca({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WadahKaca(
      ragam: RagamKaca.sekunder,
      bentuk: context.kacaIsi.kapsul,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      child: child,
    );
  }
}
