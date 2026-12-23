import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'ketuk_mengecil.dart';

/// 9-J8: tombol bulat berbahan kaca (44, ikon 20; 9-J13: kaca cair) untuk kembali, tutup,
/// dan aksi di bar atas. 9-C18: bar atas tidak lagi berlatar, jadi tombolnya
/// mengambang sendiri di atas isi yang tergulir.
///
/// Bungkus tombol biasa (BackButton, IconButton, PopupMenuButton), sehingga
/// tooltip, semantics, dan perilakunya tetap milik tombol itu. 9-J9: kaca dan
/// ikonnya membal bersama saat diketuk.
///
/// [melayang] false = tanpa kaca, karena belum ada isi di baliknya (halaman di
/// puncak, lihat TombolBar). 9-R11: lewat [KacaBuram.kekuatan], bukan opasitas,
/// sehingga blurnya ikut berkurang bertahap. Ikonnya hanya onSurface.
class TombolKaca extends StatelessWidget {
  const TombolKaca({super.key, this.melayang = true, required this.child});

  final bool melayang;
  final Widget child;

  static const ukuran = AppSizes.circleButton;
  static const ukuranIkon = 20.0;

  /// Kepekatan ikon tombol yang nonaktif (Material 3).
  static const _alfaMati = 0.38;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.onSurface;
    return Center(
      child: SizedBox.square(
        dimension: ukuran,
        child: KetukMengecil(
          ukuran: UkuranKetuk.ikon,
          enabled: switch (child) {
            final IconButton tombol => tombol.onPressed != null,
            _ => true,
          },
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
                    cair: true,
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
                        foregroundColor: WidgetStateProperty<Color?>.fromMap({
                          WidgetState.disabled: warna.withValues(
                            alpha: _alfaMati,
                          ),
                          WidgetState.any: warna,
                        }),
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
