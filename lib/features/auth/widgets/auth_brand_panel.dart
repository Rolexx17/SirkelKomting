import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/app_logo.dart';

/// Panel kiri berlatar primary di layar lebar (≥ 840): logo, nama aplikasi,
/// tagline, dan ilustrasi. Dipakai AuthFormLayout untuk Masuk dan Daftar.
///
/// Isi panel menyesuaikan tinggi yang tersedia: di HP landscape dengan keyboard
/// terbuka (tinggi tinggal ±100–180 px) ilustrasi dan tagline disembunyikan
/// dan isinya bisa digulir, sehingga tidak pernah "BOTTOM OVERFLOWED".
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  static const _ukuranLogo = 72.0;
  static const _ukuranLogoKecil = 40.0;
  static const _ukuranNama = 40.0;
  static const _ukuranNamaKecil = 28.0;
  static const _jarakHurufNama = -1.2;
  static const _lebarMaksIlustrasi = 400.0;

  /// Di atas tinggi ini ilustrasi ikut tampil (logo + nama + tagline + gambar).
  static const _tinggiLengkap = 360.0;

  /// Di atas tinggi ini tagline masih tampil; di bawahnya hanya logo + nama.
  static const _tinggiTagline = 200.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: scheme.primary,
      child: SafeArea(
        right: false,
        // P7: LayoutBuilder membaca tinggi panel, yang ikut mengecil saat
        // keyboard muncul (Scaffold mengecilkan body setinggi keyboard).
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tinggi = constraints.maxHeight;
            if (tinggi >= _tinggiLengkap) return _lengkap(context);
            return _ringkas(context, tampilTagline: tinggi >= _tinggiTagline);
          },
        ),
      ),
    );
  }

  /// Tampilan penuh; ilustrasi Flexible mengecil mengikuti sisa tinggi.
  Widget _lengkap(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const AppLogo(size: _ukuranLogo, withBackground: true),
          const SizedBox(height: AppSizes.m),
          _nama(context, _ukuranNama),
          const SizedBox(height: AppSizes.s),
          _tagline(context),
          const SizedBox(height: AppSizes.xl),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _lebarMaksIlustrasi),
              child: Image.asset(AppAssets.onboarding1, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }

  /// Tampilan sempit: tanpa ilustrasi, logo lebih kecil, dan bisa digulir
  /// sebagai pengaman terakhir (misalnya ukuran huruf sistem diperbesar).
  Widget _ringkas(BuildContext context, {required bool tampilTagline}) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: _ukuranLogoKecil, withBackground: true),
            const SizedBox(height: AppSizes.s),
            _nama(context, _ukuranNamaKecil),
            if (tampilTagline) ...[
              const SizedBox(height: AppSizes.xs),
              _tagline(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _nama(BuildContext context, double ukuran) {
    return Text(
      AppStrings.appName.toLowerCase(),
      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
        fontSize: ukuran,
        fontWeight: FontWeight.w800,
        letterSpacing: _jarakHurufNama,
        color: Theme.of(context).colorScheme.onPrimary,
      ),
    );
  }

  Widget _tagline(BuildContext context) {
    return Text(
      AppStrings.tagline,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
      ),
    );
  }
}
