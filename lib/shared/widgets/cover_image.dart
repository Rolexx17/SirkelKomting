import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';

/// Gambar sampul dari aset dengan sudut membulat. Dipakai hampir di semua kartu dan header.
class CoverImage extends StatelessWidget {
  const CoverImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.radius = AppSizes.radiusInput,
  });

  /// Path aset dari `AppAssets`.
  final String path;
  final double? width;
  final double? height;

  /// Radius sudut; isi 0 bila sudut sudah dipotong oleh induknya (misalnya Card).
  /// 8-E2: bawaan 16 (gambar di dalam isi); sejak radiusM naik ke 24 sampul
  /// di dalam kartu memakai 0 dan ikut sudut pembungkusnya ([SampulSisipan]).
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // P5: ClipRRect memotong gambar persegi menjadi bersudut bulat.
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        // Bila path salah/aset belum dipasang, tampilkan kotak abu berikon gambar
        // agar layout tidak rusak dan aplikasi tidak menampilkan layar error.
        errorBuilder: (context, error, stackTrace) => Container(
          width: width,
          height: height,
          color: scheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: Icon(Icons.image_outlined, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

/// 9-E15: sampul ([child]) yang disisipkan [AppSizes.sisipanSampul] dari tepi atas,
/// kiri, dan kanan kartu kaca, sehingga kartunya terlihat seperti bingkai kaca.
///
/// Dasar: sudut konsentris (Apple HIG) — sudut sampul = sudut kartu − jaraknya,
/// jadi lebar bingkainya sama di sisi maupun di pojok.
class SampulSisipan extends StatelessWidget {
  const SampulSisipan({
    super.key,
    this.radiusKartu = AppSizes.radiusM,
    required this.child,
  });

  /// Sudut kartu pembungkusnya.
  final double radiusKartu;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSizes.sisipanSampul,
      AppSizes.sisipanSampul,
      AppSizes.sisipanSampul,
      0,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radiusKartu - AppSizes.sisipanSampul),
      child: child,
    ),
  );
}
