import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/widgets/logo_sirkel.dart';
import '../../../shared/widgets/masuk_bertahap.dart';
import '../../../shared/widgets/rumah_maskot.dart';

/// Panel kiri berlatar primary di layar lebar (≥ 840): logo, nama aplikasi,
/// tagline, dan ilustrasi. Dipakai AuthFormLayout untuk Masuk dan Daftar.
///
/// 8-R3: logo PNG diganti [LogoSirkel] (warna ruas di atas primary) dan
/// wordmark "Sirkel" ExtraBold, sama dengan Splash. Dasar: identitas dari logo.
/// 9-C16: logonya hidup, yaitu rumah maskot ([RumahMaskot]) dengan warna ruas
/// yang sama; logo diam hanya bila maskot dimatikan.
///
/// Isi panel menyesuaikan tinggi yang tersedia: di HP landscape dengan keyboard
/// terbuka (tinggi tinggal ±100–180 px) ilustrasi dan tagline disembunyikan
/// dan isinya bisa digulir, sehingga tidak pernah "BOTTOM OVERFLOWED".
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  static const _ukuranLogo = 72.0;
  static const _ukuranLogoKecil = 40.0;
  static const _lebarMaksIlustrasi = 400.0;

  /// Di atas tinggi ini ilustrasi ikut tampil (logo + nama + tagline + gambar).
  static const _tinggiLengkap = 360.0;

  /// Di atas tinggi ini tagline masih tampil; di bawahnya hanya logo + nama.
  static const _tinggiTagline = 200.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maskot = context.maskotNyala;

    return ColoredBox(
      color: scheme.primary,
      child: SafeArea(
        right: false,
        // P7: LayoutBuilder membaca tinggi panel, yang ikut mengecil saat
        // keyboard muncul (Scaffold mengecilkan body setinggi keyboard).
        // 9-R8: isi panel masuk halus sekali. Di luar LayoutBuilder, sehingga
        // tidak diulang saat keyboard membuka atau menutup.
        child: ItemMasukBertahap(
          indeks: 1,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tinggi = constraints.maxHeight;
              if (tinggi >= _tinggiLengkap) {
                return _lengkap(context, maskot: maskot);
              }
              return _ringkas(
                context,
                maskot: maskot,
                tampilTagline: tinggi >= _tinggiTagline,
              );
            },
          ),
        ),
      ),
    );
  }

  /// Tampilan penuh; ilustrasi Flexible mengecil mengikuti sisa tinggi.
  Widget _lengkap(BuildContext context, {required bool maskot}) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (maskot)
            RumahMaskot(
              ukuran: _ukuranLogo,
              warnaRuas: LogoSirkel.warnaDiAtasPrimary(context),
            )
          else
            LogoSirkel(
              ukuran: _ukuranLogo,
              animasi: true,
              warnaRuas: LogoSirkel.warnaDiAtasPrimary(context),
            ),
          const SizedBox(height: AppSizes.m),
          _nama(context, Theme.of(context).textTheme.displaySmall),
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
  Widget _ringkas(
    BuildContext context, {
    required bool maskot,
    required bool tampilTagline,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (maskot)
              RumahMaskot(warnaRuas: LogoSirkel.warnaDiAtasPrimary(context))
            else
              // Tanpa animasi: panel ini muncul saat keyboard terbuka, logo
              // tidak perlu tergambar ulang.
              LogoSirkel(
                ukuran: _ukuranLogoKecil,
                warnaRuas: LogoSirkel.warnaDiAtasPrimary(context),
              ),
            const SizedBox(height: AppSizes.s),
            _nama(context, Theme.of(context).textTheme.headlineMedium),
            if (tampilTagline) ...[
              const SizedBox(height: AppSizes.xs),
              _tagline(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _nama(BuildContext context, TextStyle? gaya) {
    return Text(
      AppStrings.appName,
      style: gaya?.copyWith(
        fontWeight: FontWeight.w800,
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

/// 8-R3: logo + wordmark "Sirkel" dalam satu baris, di atas form Masuk pada
/// layar < 840 (di layar lebar logo sudah ada di [AuthBrandPanel]). 9-C16:
/// logonya rumah maskot.
class MerekSirkel extends StatelessWidget {
  const MerekSirkel({super.key});

  static const _ukuranLogo = 40.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (context.maskotNyala)
          const RumahMaskot()
        else
          const LogoSirkel(ukuran: _ukuranLogo, animasi: true),
        const SizedBox(width: AppSizes.sm),
        Text(
          AppStrings.appName,
          style: text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
