import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'kaca_buram.dart';

/// 9-J18: potongan ClipRect yang menyisakan ruang untuk bayangan kartu di
/// sekelilingnya ([RagamBayangan.kartu]), sehingga isi yang bergeser tetap
/// terpotong tanpa memotong bayangannya. [porsi] 0 = tepat di tepinya.
class PotongBayangan extends CustomClipper<Rect> {
  const PotongBayangan([this.porsi = 1]);

  final double porsi;

  @override
  Rect getClip(Size size) =>
      (Offset.zero & size).inflate(RagamBayangan.kartu.jangkauan * porsi);

  @override
  bool shouldReclip(PotongBayangan lama) => lama.porsi != porsi;
}

/// 9-C31: potongan ClipRect yang hanya memotong di sisi kiri & kanan, sehingga
/// deretan mendatar berhenti di tepinya tanpa memotong bayangan di atas & bawah
/// kartunya.
class PotongSamping extends CustomClipper<Rect> {
  const PotongSamping();

  @override
  Rect getClip(Size size) {
    final ruang = RagamBayangan.kartu.jangkauan;
    return Rect.fromLTRB(0, -ruang, size.width, size.height + ruang);
  }

  @override
  bool shouldReclip(PotongSamping lama) => false;
}

/// Pengganti SizeTransition untuk kartu: [child] membuka dari atas sambil
/// memudar masuk, dan bayangannya tidak terpotong setelah terbuka penuh.
class MembukaHalus extends AnimatedWidget {
  const MembukaHalus({
    super.key,
    required Animation<double> animasi,
    required this.child,
  }) : super(listenable: animasi);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animasi = listenable as Animation<double>;
    final porsi = math.max(0.0, animasi.value);
    return ClipRect(
      clipper: PotongBayangan(porsi),
      child: Align(
        alignment: Alignment.topLeft,
        heightFactor: porsi,
        child: FadeTransition(opacity: animasi, child: child),
      ),
    );
  }
}
