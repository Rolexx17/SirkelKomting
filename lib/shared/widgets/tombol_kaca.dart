import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'ketuk_mengecil.dart';

/// 9-J8: tombol bulat berbahan kaca (44, ikon 20; 9-J13: kaca cair) untuk kembali, tutup,
/// dan aksi di bar atas yang melayang di atas gambar (Detail sirkel, Detail
/// materi) atau di atas bacaan (Pembaca, Denah).
///
/// Bungkus tombol biasa (BackButton, IconButton, PopupMenuButton), sehingga
/// tooltip, semantics, dan perilakunya tetap milik tombol itu. 9-J9: kaca dan
/// ikonnya membal bersama saat diketuk.
///
/// [melayang] false = kacanya menghilang, karena tombol sudah berada di atas
/// bar kaca (header sudah menciut). 9-R11: lewat [KacaBuram.kekuatan], bukan
/// opasitas, sehingga blurnya ikut berkurang bertahap. Ikonnya hanya onSurface.
class TombolKaca extends StatelessWidget {
  const TombolKaca({
    super.key,
    this.melayang = true,
    this.diAtasBar = false,
    required this.child,
  });

  final bool melayang;

  /// true = tombol selalu berada di atas bar kaca (Pembaca, Denah): cukup
  /// lapisan & tepi cahaya, tanpa blur kedua (kaca tidak diburamkan dua kali).
  final bool diAtasBar;
  final Widget child;

  static const ukuran = AppSizes.circleButton;
  static const ukuranIkon = 20.0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(
        dimension: ukuran,
        child: KetukMengecil(
          ukuran: UkuranKetuk.ikon,
          child: SorotSentuh(
            aktif: melayang && !context.kurangiTransparansi,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: melayang ? 1 : 0),
                  duration: AppMotion.durasi(context, AppMotion.pendek),
                  curve: AppMotion.kurva,
                  builder: (context, kekuatan, _) => KacaBuram.tipis(
                    bentuk: const CircleBorder(),
                    buram: !diAtasBar,
                    cair: !diAtasBar,
                    kekuatan: kekuatan,
                  ),
                ),
                IconTheme.merge(
                  data: const IconThemeData(size: ukuranIkon),
                  child: IconButtonTheme(
                    data: IconButtonThemeData(
                      style: ButtonStyle(
                        iconSize: const WidgetStatePropertyAll(ukuranIkon),
                        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                        foregroundColor: WidgetStatePropertyAll(
                          Theme.of(context).colorScheme.onSurface,
                        ),
                      ).merge(IconButtonTheme.of(context).style),
                    ),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
