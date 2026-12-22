import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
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
/// pil SDG 4. Timer tidak berubah. 9-R6: pil SDG 4 tembus pandang dengan kotak
/// merah kecil "4" (aksen resmi SDG, bukan blok merah).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Key pil label SDG 4 (dipakai test).
  static const kunciPilSdg = ValueKey('pil-sdg4');

  /// Key kotak merah kecil "4" di dalam pil (dipakai test).
  static const kunciKotakSdg = ValueKey('kotak-sdg4');

  /// 9-R6: opasitas latar pil (onPrimary di atas primary). Rendah agar tembus
  /// pandang dan teks onPrimary tetap berkontras ≥ 4,5.
  static const opasitasPilSdg = 0.12;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Nilai khusus Splash dari spesifikasi 01 (Bagian 10 brief).
  static const _durasi = Duration(seconds: 2);

  /// 8-R3: diameter LogoSirkel di Splash.
  static const _ukuranLogo = 112.0;

  /// 9-R6: sisi kotak merah "4" (ikut skala teks).
  static const _ukuranKotakSdg = 20.0;

  /// 9-R9: logo membesar melewati layar sejauh ini sambil memudar, seolah
  /// layar berikutnya berada di balik logo.
  static const _skalaKeluar = 7.0;

  /// Halaman berikutnya muncul setelah logo mulai membesar, dari sedikit lebih
  /// kecil ke ukuran penuh.
  static const _masukHalaman = Interval(0.2, 1, curve: AppMotion.kurvaMelambat);
  static const _skalaHalaman = 0.92;

  Timer? _timer;

  /// 0 = diam, 1 = logo sudah melewati layar.
  late final AnimationController _keluar;

  @override
  void initState() {
    super.initState();
    _keluar = AnimationController(vsync: this, duration: AppMotion.sukses);
    // P1 (lifecycle): Timer dibuat sekali saat layar pertama kali dibangun.
    _timer = Timer(_durasi, _keOnboarding);
  }

  void _keOnboarding() {
    // Cek mounted: saat Timer selesai, layar bisa saja sudah ditutup (misalnya hot restart).
    if (!mounted) return;
    final lama = AppMotion.durasi(context, AppMotion.sukses);
    if (lama != Duration.zero) _keluar.forward();
    // 9-R8: halaman pertama muncul dengan pudar mulus dari latar Splash (bukan
    // bergeser seperti halaman lain, karena Splash tidak bisa dikembalikan).
    // 9-R9: + zoom, melanjutkan gerak logo yang membuka layar.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: AppRoutes.onboarding),
        transitionDuration: lama,
        pageBuilder: (context, _, _) =>
            AppRoutes.routes[AppRoutes.onboarding]!(context),
        transitionsBuilder: (context, animasi, _, child) {
          final kurva = animasi.drive(CurveTween(curve: _masukHalaman));
          return FadeTransition(
            opacity: kurva,
            child: ScaleTransition(
              scale: kurva.drive(Tween(begin: _skalaHalaman, end: 1)),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    // Timer dibatalkan agar tidak memanggil navigasi dari layar yang sudah dibuang.
    _timer?.cancel();
    _keluar.dispose();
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
                  // Logo yang membesar (9-R9) boleh melewati area gulirnya.
                  clipBehavior: Clip.none,
                  // 8-R3: isi Splash muncul bertahap (logo → nama → tagline).
                  child: MasukBertahap(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Dasar: identitas dari logo — cincin 3 ruas digambar
                      // dari kode dan tergambar berurutan sekali (< 1 detik),
                      // sehingga logo ikut warna tema di atas latar primary.
                      AnimatedBuilder(
                        animation: _keluar,
                        builder: (context, logo) {
                          final t = Curves.easeInCubic.transform(_keluar.value);
                          return Opacity(
                            opacity: 1 - _keluar.value,
                            child: Transform.scale(
                              scale: 1 + (_skalaKeluar - 1) * t,
                              child: logo,
                            ),
                          );
                        },
                        child: LogoSirkel(
                          ukuran: _ukuranLogo,
                          animasi: true,
                          warnaRuas: LogoSirkel.warnaDiAtasPrimary(context),
                        ),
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
              // Kiri-kanan lebih rapat agar label SDG 4 muat satu baris di 360.
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s,
                vertical: AppSizes.pagePadding,
              ),
              child: _pilSdg(context),
            ),
          ],
        ),
      ),
    );
  }

  /// 9-R6: pil label SDG 4. Kotak "4" memakai warna resmi SDG 4 — satu-satunya
  /// warna di luar colorScheme/WarnaSirkel. Teks satu baris bila muat, dua
  /// baris rata tengah saat huruf besar.
  Widget _pilSdg(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sisi = MediaQuery.textScalerOf(context).scale(_ukuranKotakSdg);
    return Container(
      key: SplashScreen.kunciPilSdg,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.s,
        AppSizes.s,
        AppSizes.sm,
        AppSizes.s,
      ),
      decoration: ShapeDecoration(
        color: scheme.onPrimary.withValues(alpha: SplashScreen.opasitasPilSdg),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Angkanya sudah disebut di teks, jadi tidak dibaca dua kali.
          ExcludeSemantics(
            child: Container(
              key: SplashScreen.kunciKotakSdg,
              width: sisi,
              height: sisi,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.sdg4Red,
                borderRadius: BorderRadius.all(
                  Radius.circular(AppSizes.radiusS),
                ),
              ),
              child: Text(
                AppStrings.sdgAngka,
                style: text.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.onSdg4Red,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.s),
          Flexible(
            child: Text(
              AppStrings.sdgLabel,
              textAlign: TextAlign.center,
              style: text.labelLarge?.copyWith(
                color: scheme.onPrimary,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
