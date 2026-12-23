import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/page_indicator.dart';
import '../../shared/widgets/pegas_terpilih.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/spinner_tombol.dart';
import 'onboarding_page.dart';
import 'onboarding_strings.dart';

/// Tiga slide perkenalan aplikasi dengan PageView, lalu menuju halaman Masuk.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _slides = [
    OnboardingItem(
      gambar: AppAssets.onboarding1,
      judul: OnboardingStrings.judul1,
      deskripsi: OnboardingStrings.deskripsi1,
    ),
    OnboardingItem(
      gambar: AppAssets.onboarding2,
      judul: OnboardingStrings.judul2,
      deskripsi: OnboardingStrings.deskripsi2,
    ),
    OnboardingItem(
      gambar: AppAssets.onboarding3,
      judul: OnboardingStrings.judul3,
      deskripsi: OnboardingStrings.deskripsi3,
    ),
  ];

  final _controller = PageController();
  int _indeks = 0;

  bool get _slideTerakhir => _indeks == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // pushReplacement: Onboarding dibuang dari riwayat, jadi tombol kembali di Masuk tidak ke sini.
  void _keMasuk() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.masuk);
  }

  void _lanjut() {
    if (_slideTerakhir) {
      _keMasuk();
      return;
    }
    // Indeks tidak diubah di sini; onPageChanged yang memperbaruinya (juga saat digeser).
    // 8-R4: durasi dari AppMotion; animasi dimatikan → langsung pindah
    // (animateToPage tidak menerima durasi 0).
    final durasi = AppMotion.durasi(context, AppMotion.panjang);
    if (durasi == Duration.zero) {
      _controller.jumpToPage(_indeks + 1);
      return;
    }
    _controller.nextPage(duration: durasi, curve: AppMotion.kurva);
  }

  /// Selisih slide [i] dengan posisi PageView saat ini (0 = sedang tampil).
  double _posisiRelatif(BuildContext context, int i) {
    if (MediaQuery.disableAnimationsOf(context)) return 0;
    final siap = _controller.hasClients && _controller.position.haveDimensions;
    final halaman = siap
        ? _controller.page ?? _indeks.toDouble()
        : _indeks.toDouble();
    return (i - halaman).clamp(-1.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    // 9-R13: di potret titik indikator rata kiri, sejajar judul & deskripsi.
    final potret = MediaQuery.orientationOf(context) == Orientation.portrait;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 9-C16: logo Splash mendarat di kiri atas dan menjadi maskot,
            // sejajar dengan teks di bawahnya.
            Padding(
              padding: const EdgeInsets.only(
                left: AppSizes.pagePadding,
                right: AppSizes.s,
              ),
              child: Row(
                children: [
                  if (context.maskotNyala) const RumahMaskot(),
                  const Spacer(),
                  // 9-R18: pil kaca dari tema (AlasTombol).
                  KetukMengecil(
                    child: TextButton(
                      onPressed: _keMasuk,
                      child: const Text(OnboardingStrings.lewati),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _indeks = i),
                // AnimatedBuilder membaca posisi PageView setiap frame geser
                // untuk parallax ilustrasi; tanpa animasi bila gerak dimatikan.
                itemBuilder: (context, i) => AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) => OnboardingPage(
                    item: _slides[i],
                    geser: _posisiRelatif(context, i),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.m,
                AppSizes.pagePadding,
                AppSizes.pagePadding,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: potret ? Alignment.centerLeft : Alignment.center,
                    // 9-R18: di dalam kapsul kaca, yang tepi kirinya sejajar
                    // dengan teks. Titik tidak aktif hanya outlineVariant,
                    // jadi di atas gambar latar ia mudah hilang.
                    child: WadahKaca(
                      ragam: RagamKaca.sekunder,
                      bentuk: context.kacaIsi.kapsul,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s,
                        vertical: AppSizes.s,
                      ),
                      child: PageIndicator(
                        count: _slides.length,
                        currentIndex: _indeks,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.m),
                  // P7: di layar lebar tombol tidak melebar penuh, maksimal
                  // 560.
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.maxContentWidth,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      // 9-E15: kapsul kaca isi bertint primary dari tema.
                      // 9-R10: kapsulnya membal saat ditekan, dan sekali lagi
                      // saat berganti menjadi "Mulai sekarang".
                      child: PegasTerpilih(
                        terpilih: _slideTerakhir,
                        child: FilledButton(
                          onPressed: _lanjut,
                          // 9-R8: "Lanjut" → "Mulai sekarang" berganti halus.
                          child: IsiTombolProses(
                            memproses: false,
                            label: _slideTerakhir
                                ? OnboardingStrings.mulaiSekarang
                                : OnboardingStrings.lanjut,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
