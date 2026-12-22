import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/bingkai_ilustrasi.dart';
import '../../shared/widgets/gerak_diam.dart';
import '../../shared/widgets/masuk_bertahap.dart';

/// Data satu slide Onboarding: path ilustrasi, judul, dan deskripsi.
class OnboardingItem {
  const OnboardingItem({
    required this.gambar,
    required this.judul,
    required this.deskripsi,
  });

  final String gambar;
  final String judul;
  final String deskripsi;
}

/// Isi satu slide Onboarding (ilustrasi + teks).
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.item, this.geser = 0});

  final OnboardingItem item;

  /// Posisi slide relatif terhadap halaman yang sedang tampil (−1…1) saat
  /// digeser. Dipakai untuk parallax ringan ilustrasi.
  final double geser;

  /// Ilustrasi tertinggal 30% dari teks, jadi terlihat bergerak lebih lambat.
  static const _porsiParallax = 0.3;

  /// 9-R8: teks sudah hilang penuh setelah halaman bergeser 1/[_laluPudar]
  /// layar, sehingga dua teks tidak saling menumpuk.
  static const _laluPudar = 1.6;

  /// Rasio lebar : tinggi aset ilustrasi onboarding (960 × 780 px).
  static const _rasioIlustrasi = 960 / 780;

  @override
  Widget build(BuildContext context) {
    // P7: LayoutBuilder membaca lebar yang benar-benar tersedia untuk slide ini.
    return LayoutBuilder(
      builder: (context, constraints) {
        // P7: orientasi dibaca langsung dari layar. Row (ilustrasi kiri, teks kanan)
        // dipakai saat landscape, karena tinggi layar terlalu pendek untuk Column,
        // atau saat lebar ≥ 840 (desktop). Tablet portrait (mis. 768×1024) tetap
        // Column: lebarnya ≥ 600, tetapi layarnya tinggi sehingga Column lebih lega.
        final landscape =
            MediaQuery.orientationOf(context) == Orientation.landscape;
        final pakaiRow =
            landscape || constraints.maxWidth >= Responsive.expandedBreakpoint;

        // Umpan balik: saat slide digeser, ilustrasi bergeser sedikit lebih
        // lambat dari teks (parallax ringan). Diam (geser 0) saat tidak digeser.
        // AspectRatio membuat kotak ilustrasi pas dengan gambarnya, sehingga
        // bingkai tema gelap (BingkaiIlustrasi, 6-R6) memeluk gambar.
        final gambar = FractionalTranslation(
          translation: Offset(geser * _porsiParallax, 0),
          child: Align(
            // 9-R13: di potret tepi kirinya sejajar dengan teks.
            alignment: pakaiRow ? Alignment.center : Alignment.centerLeft,
            child: AspectRatio(
              aspectRatio: _rasioIlustrasi,
              // 9-R10: ilustrasi mengapung pelan saat halaman diam.
              child: GerakDiam(
                ragam: RagamDiam.apung,
                child: BingkaiIlustrasi(
                  child: Image.asset(item.gambar, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        );

        if (pakaiRow) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.xxl),
            child: Row(
              children: [
                Expanded(child: gambar),
                const SizedBox(width: AppSizes.xxl),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(child: _teks(context)),
                  ),
                ),
              ],
            ),
          );
        }

        // Ponsel: Column. Expanded membuat ilustrasi mengecil, bukan terpotong, di layar pendek.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: gambar),
              const SizedBox(height: AppSizes.xl),
              _teks(context),
              const SizedBox(height: AppSizes.xl),
            ],
          ),
        );
      },
    );
  }

  /// 9-R13: selalu rata kiri, sehingga awal setiap baris berada di tempat yang
  /// sama dan mata tidak perlu mencarinya.
  Widget _teks(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // 8-R3: judul headlineMedium ExtraBold (dari tema) dan deskripsi bodyLarge;
    // teks setiap halaman muncul bertahap saat halaman pertama kali tampil.
    // 9-R8: selama digeser, teks halaman lama memudar bersamaan dengan
    // munculnya teks halaman baru (pudar silang mengikuti jari).
    return Opacity(
      opacity: (1 - geser.abs() * _laluPudar).clamp(0.0, 1.0),
      child: MasukBertahap(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.judul, style: text.headlineMedium),
          const SizedBox(height: AppSizes.sm),
          Text(
            item.deskripsi,
            style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
