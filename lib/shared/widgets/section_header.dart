import 'package:flutter/material.dart';

/// Judul bagian (titleMedium) di kiri, keterangan kecil opsional di sampingnya,
/// dan tombol teks opsional di kanan, misalnya "Mata kuliahmu  KRS 2026/2027
/// Ganjil" + "Atur".
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;

  /// Keterangan kecil (labelMedium, warna onSurfaceVariant) di samping judul.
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
          child: Row(
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
              if (keterangan != null) ...[
                const SizedBox(width: _jarakKeterangan),
                Flexible(
                  child: Text(
                    keterangan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (label != null) TextButton(onPressed: onAction, child: Text(label)),
      ],
    );
  }

  static const _jarakKeterangan = 8.0;
}
