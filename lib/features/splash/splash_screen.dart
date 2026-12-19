import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../../shared/widgets/masuk_bertahap.dart';

/// Layar pembuka: logo, nama aplikasi, tagline, dan label SDG 4.
/// Setelah 2 detik otomatis pindah ke Onboarding.
///
/// 8-R3: latar primary, LogoSirkel beranimasi sekali, wordmark ExtraBold, dan
/// pil SDG 4. Timer tidak berubah.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Key pil label SDG 4 (dipakai test).
  static const kunciPilSdg = ValueKey('pil-sdg4');

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Nilai khusus Splash dari spesifikasi 01 (Bagian 10 brief).
  static const _durasi = Duration(seconds: 2);

  /// 8-R3: diameter LogoSirkel di Splash.
  static const _ukuranLogo = 112.0;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // P1 (lifecycle): Timer dibuat sekali saat layar pertama kali dibangun.
    _timer = Timer(_durasi, _keOnboarding);
  }

  void _keOnboarding() {
    // Cek mounted: saat Timer selesai, layar bisa saja sudah ditutup (misalnya hot restart).
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
  }

  @override
  void dispose() {
    // Timer dibatalkan agar tidak memanggil navigasi dari layar yang sudah dibuang.
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: scheme.primary,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                // Scroll hanya sebagai pengaman di landscape pendek (915×412).
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSizes.pagePadding),
                  // 8-R3: isi Splash muncul bertahap (logo → nama → tagline).
                  child: MasukBertahap(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Dasar: identitas dari logo — cincin 3 ruas digambar
                      // dari kode dan tergambar berurutan sekali (< 1 detik),
                      // sehingga logo ikut warna tema di atas latar primary.
                      LogoSirkel(
                        ukuran: _ukuranLogo,
                        animasi: true,
                        warnaRuas: LogoSirkel.warnaDiAtasPrimary(context),
                      ),
                      const SizedBox(height: AppSizes.l),
                      Text(
                        AppStrings.appName,
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.s),
                      Text(
                        AppStrings.tagline,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              // 8-R3: label SDG 4 berbentuk pil berwarna resmi SDG 4 — satu-
              // satunya warna di luar colorScheme/WarnaSirkel.
              child: Container(
                key: SplashScreen.kunciPilSdg,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.m,
                  vertical: AppSizes.s,
                ),
                decoration: const ShapeDecoration(
                  color: AppTheme.sdg4Red,
                  shape: StadiumBorder(),
                ),
                child: Text(
                  AppStrings.sdgLabel,
                  textAlign: TextAlign.center,
                  style: text.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    // primaryFixed tetap terang di tema terang & gelap, jadi
                    // teks selalu terbaca di atas merah SDG 4 (kontras ≥ 4,5).
                    color: scheme.primaryFixed,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
