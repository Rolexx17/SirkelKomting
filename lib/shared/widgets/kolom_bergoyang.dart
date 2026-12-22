import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-R7: membuat [child] bergoyang mendatar singkat ([AppMotion.ayunanGoyang]
/// ayunan yang mengecil) saat [KolomBergoyangState.goyang] dipanggil, lalu
/// kembali tepat ke posisinya. Tanpa goyang bila animasi dimatikan.
///
/// Dasar: Apple HIG — isyarat "ditolak" yang langsung dikenali (seperti sandi
/// salah di layar kunci), melengkapi pesan galat, bukan menggantikannya.
/// 9-R10/9-E9: juga untuk lencana yang belum didapat dan kuota di batasnya
/// ([simpangan] lebih kecil).
class KolomBergoyang extends StatefulWidget {
  const KolomBergoyang({
    super.key,
    this.simpangan = simpanganBawaan,
    required this.child,
  });

  final Widget child;

  /// Simpangan terjauh ke kiri/kanan (piksel).
  final double simpangan;

  static const simpanganBawaan = 10.0;

  /// Isyarat kecil: "belum bisa", bukan galat.
  static const simpanganKecil = 4.0;

  @override
  State<KolomBergoyang> createState() => KolomBergoyangState();
}

class KolomBergoyangState extends State<KolomBergoyang>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(vsync: this);

  void goyang() {
    final lama = AppMotion.durasi(context, AppMotion.goyang);
    if (lama == Duration.zero) return;
    _kontrol
      ..duration = lama
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  /// Gelombang sinus yang meluruh; 0 di awal dan di akhir.
  double _geser(double t) => t == 0 || t == 1
      ? 0
      : widget.simpangan *
            (1 - t) *
            math.sin(2 * math.pi * AppMotion.ayunanGoyang * t);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _kontrol,
      builder: (context, child) => Transform.translate(
        offset: Offset(_geser(_kontrol.value), 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}
