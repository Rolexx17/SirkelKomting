import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/sheet_form.dart';
import 'buat_sirkel_strings.dart';

/// Membuka bottom sheet berisi 6 sampul. Mengembalikan path sampul yang diketuk,
/// atau null bila sheet ditutup tanpa memilih.
Future<String?> showSampulPickerSheet(
  BuildContext context, {
  String? terpilih,
}) {
  // 7-E5 (7.5b): showSheetPilihan = isScrollControlled + useSafeArea + drag
  // handle + lebar maks (P7); seluruh isi bisa digulir di HP landscape.
  return showSheetPilihan<String>(
    context,
    builder: (_) => _SampulPickerSheet(terpilih: terpilih),
  );
}

/// Key bingkai sampul terpilih (8-E3, dipakai test).
const kunciBingkaiTerpilih = ValueKey('bingkai-sampul-terpilih');

class _SampulPickerSheet extends StatelessWidget {
  const _SampulPickerSheet({this.terpilih});

  final String? terpilih;

  static const _tebalBingkai = 3.0;
  static const _ukuranCentang = 24.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // P7: 3 kolom di ponsel; di layar lebar/landscape 6 kolom agar muat satu baris.
    final kolom = Responsive.columns(
      context,
      compact: 3,
      medium: 6,
      expanded: 6,
    );

    // P6: gulir & SafeArea bawah disediakan showSheetPilihan, jadi sheet tidak
    // overflow di landscape yang pendek.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.tepiPermukaan,
        0,
        AppSizes.tepiPermukaan,
        AppSizes.tepiPermukaan,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            BuatSirkelStrings.sheetJudul,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSizes.m),
          GridView.count(
            crossAxisCount: kolom,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSizes.s,
            crossAxisSpacing: AppSizes.s,
            childAspectRatio: 4 / 3,
            children: [
              for (final sampul in AppAssets.covers)
                // 8-E4: ubin sampul bisa diketuk → efek tekan seperti kartu lain.
                KetukMengecil(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSizes.radiusInput),
                    onTap: () => Navigator.pop(context, sampul),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // 8-E3: sudut 16 (gambar di dalam isi sheet).
                        CoverImage(path: sampul, radius: AppSizes.radiusInput),
                        // Penanda sampul yang sedang dipakai: bingkai primary 3 px
                        // + centang dalam lingkaran primary.
                        if (sampul == terpilih) ...[
                          DecoratedBox(
                            key: kunciBingkaiTerpilih,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppSizes.radiusInput,
                              ),
                              border: Border.all(
                                color: scheme.primary,
                                width: _tebalBingkai,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSizes.s),
                              // Umpan balik: centang muncul memantul sekali
                              // (kurva pegas); langsung tampil bila animasi
                              // dimatikan.
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: 1),
                                duration: AppMotion.durasi(
                                  context,
                                  AppMotion.panjang,
                                ),
                                curve: AppMotion.kurvaPegas,
                                builder: (context, skala, child) =>
                                    Transform.scale(scale: skala, child: child),
                                child: Container(
                                  width: _ukuranCentang,
                                  height: _ukuranCentang,
                                  decoration: BoxDecoration(
                                    color: scheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    size: AppSizes.iconS,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
