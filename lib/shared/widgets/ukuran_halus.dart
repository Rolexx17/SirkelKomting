import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';

/// 9-J6 (9.6b): ukuran [child] berubah halus saat isinya berganti. Pengganti
/// `AnimatedSize` di seluruh aplikasi, dan satu-satunya tempat memakainya.
///
/// Bila animasi dimatikan, [child] dikembalikan apa adanya. `AnimatedSize`
/// berdurasi 0 tidak boleh dipakai: animasinya selesai di tengah layout,
/// sehingga Flutter melempar "RenderAnimatedSize was mutated in its own
/// performLayout implementation" pada layout berikutnya, juga saat ukurannya
/// tetap. Tata letak akhirnya sama: di luar animasi `AnimatedSize` meneruskan
/// batas ukuran ke [child] dan berukuran persis seperti [child], jadi
/// [alignment] hanya berpengaruh selama ukuran bergerak.
class UkuranHalus extends StatelessWidget {
  const UkuranHalus({
    super.key,
    required this.child,
    this.alignment = Alignment.center,
    this.duration = AppMotion.sedang,
    this.curve = AppMotion.kurva,
    this.clipBehavior = Clip.hardEdge,
  });

  final Widget child;

  /// Tepi [child] yang diam selama ukuran bergerak.
  final AlignmentGeometry alignment;

  /// Durasi dari AppMotion; dibaca lewat [AppMotion.durasi].
  final Duration duration;
  final Curve curve;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final lama = AppMotion.durasi(context, duration);
    if (lama == Duration.zero) return child;
    return AnimatedSize(
      duration: lama,
      curve: curve,
      alignment: alignment,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}
