import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';

/// Spinner kecil pengganti label tombol selama proses simulasi (masuk, daftar).
class SpinnerTombol extends StatelessWidget {
  const SpinnerTombol({super.key});

  static const _ketebalan = 2.5;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: AppSizes.l,
      child: CircularProgressIndicator(strokeWidth: _ketebalan),
    );
  }
}

/// 9-R8: isi tombol utama yang berganti halus antara [label] dan
/// [SpinnerTombol] (pudar + skala) saat [memproses] berubah, tanpa mengubah
/// ukuran tombol secara tiba-tiba.
class IsiTombolProses extends StatelessWidget {
  const IsiTombolProses({
    super.key,
    required this.memproses,
    required this.label,
  });

  final bool memproses;
  final String label;

  /// Skala awal isi yang baru masuk.
  static const _skalaAwal = 0.8;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.pendek),
      switchInCurve: AppMotion.kurva,
      switchOutCurve: AppMotion.kurva,
      transitionBuilder: (child, animasi) => FadeTransition(
        opacity: animasi,
        child: ScaleTransition(
          scale: Tween<double>(begin: _skalaAwal, end: 1).animate(animasi),
          child: child,
        ),
      ),
      child: memproses
          ? const SpinnerTombol(key: ValueKey('spinner'))
          : Text(label, key: ValueKey(label)),
    );
  }
}
