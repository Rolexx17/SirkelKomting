import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';

/// Pembungkus ilustrasi PNG (onboarding, Panduan bergambar, kartu sambutan tur).
/// Sejak Iterasi 8 layar kosong dan dialog Gabung memakai bentuk dari kode
/// (IlustrasiKursi, LingkaranKursi), jadi tidak lagi memakai widget ini.
///
/// Ilustrasi digambar untuk latar terang, sehingga di tema gelap warna
/// pastelnya terlalu mencolok. Di tema gelap ilustrasi diberi bingkai
/// berbahan kaca isi (sudut 24, 9-E15) dan sedikit diredupkan; asetnya
/// tidak diubah.
/// Di tema terang [child] tampil apa adanya.
class BingkaiIlustrasi extends StatelessWidget {
  const BingkaiIlustrasi({
    super.key,
    required this.child,
    this.ringkas = false,
  });

  final Widget child;

  /// true = padding bingkai kecil, untuk ilustrasi berukuran kecil.
  final bool ringkas;

  /// Opasitas ilustrasi di tema gelap agar tidak menyilaukan.
  static const opasitasGelap = 0.88;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.brightness == Brightness.light) return child;

    return DecoratedBox(
      decoration: context.kacaIsi.hiasan(),
      child: Padding(
        padding: EdgeInsets.all(ringkas ? AppSizes.xs : AppSizes.m),
        child: Opacity(opacity: opasitasGelap, child: child),
      ),
    );
  }
}
