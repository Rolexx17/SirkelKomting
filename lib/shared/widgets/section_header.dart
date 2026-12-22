import 'package:flutter/material.dart';

import 'ketuk_mengecil.dart';

/// Judul bagian (8-C1): judul titleLarge ExtraBold, subjudul kecil opsional di
/// bawahnya, dan tombol teks opsional di kanan, misalnya "Mata kuliahmu" /
/// "KRS 2026/2027 Ganjil" + "Atur".
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;

  /// Subjudul kecil (bodySmall, warna onSurfaceVariant) di bawah judul.
  final String? subtitle;

  /// Teks tombol di kanan; tombol tidak tampil bila null.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    final keterangan = subtitle;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                // 9-C5 (V3): judul bagian boleh dua baris di huruf besar.
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleLarge,
              ),
              if (keterangan != null)
                Text(
                  keterangan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        // Tinggi minimum 48 (target sentuh) dari textButtonTheme.
        if (label != null)
          KetukMengecil(
            child: TextButton(onPressed: onAction, child: Text(label)),
          ),
      ],
    );
  }
}
