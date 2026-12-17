import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';

/// Bar aksi tetap di bawah halaman (Detail Sirkel, Detail Materi, Buat Sirkel,
/// Pengajuan mentor) dengan susunan seragam: latar surfaceContainer, aman area
/// bawah (SafeArea), isi dibatasi [lebarMaks] dan ditengahkan, padding
/// horizontal [AppSizes.pagePadding] dan vertikal [AppSizes.sm]. [child]
/// selebar bar, jadi satu tombol tunggal otomatis melebar penuh.
class BarAksiBawah extends StatelessWidget {
  const BarAksiBawah({
    super.key,
    required this.child,
    this.lebarMaks = AppSizes.maxContentWidth,
  });

  final Widget child;

  /// P7: lebar maksimum isi bar di layar lebar (bawaan sama dengan konten).
  final double lebarMaks;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        // heightFactor 1: tinggi bar mengikuti isinya, bukan setinggi layar.
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: lebarMaks),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding,
                vertical: AppSizes.sm,
              ),
              child: SizedBox(width: double.infinity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
