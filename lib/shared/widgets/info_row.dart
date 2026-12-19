import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';

/// Baris informasi: ikon primary di kiri, lalu label, nilai, keterangan opsional,
/// dan aksi opsional di kanan (misalnya tombol "Lihat denah").
///
/// 8-J3: ikon dalam lingkaran surfaceContainerHigh 36, label labelSmall, nilai
/// bodyMedium tebal.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    this.warnaSubtitle,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;

  /// Warna keterangan; null = onSurfaceVariant. Dipakai label status sesi
  /// (misalnya "Sedang berlangsung" berwarna tertiary).
  final Color? warnaSubtitle;
  final Widget? trailing;

  /// Diameter lingkaran ikon.
  static const ukuranIkon = 36.0;

  /// Jarak kiri teks dari tepi baris (lingkaran ikon + jarak), untuk
  /// menyejajarkan elemen di bawah InfoRow dengan teksnya.
  static const indentTeks = ukuranIkon + AppSizes.m;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: ukuranIkon,
          height: ukuranIkon,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: AppSizes.l, color: scheme.primary),
        ),
        const SizedBox(width: AppSizes.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: text.bodySmall?.copyWith(
                    color: warnaSubtitle ?? scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: AppSizes.s), trailing!],
      ],
    );
  }
}
