import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show SpringSimulation;

import '../../core/constants/app_motion.dart';

/// 9-J8: [child] (chip saringan) memantul tipis sekali setiap [terpilih]
/// berganti, bersamaan dengan pergantian warnanya. Diam saat pertama tampil
/// dan bila gerak dikurangi.
///
/// Dasar: Apple HIG Motion — pegas singkat yang menjawab pilihan pengguna.
class PegasTerpilih extends StatefulWidget {
  const PegasTerpilih({super.key, required this.terpilih, required this.child});

  final bool terpilih;
  final Widget child;

  /// Skala awal pantulan.
  static const skalaAwal = 0.92;

  @override
  State<PegasTerpilih> createState() => _PegasTerpilihState();
}

class _PegasTerpilihState extends State<PegasTerpilih>
    with SingleTickerProviderStateMixin {
  // unbounded: pegas boleh melewati 1 sebentar.
  late final AnimationController _skala = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(PegasTerpilih oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.terpilih == widget.terpilih) return;
    if (AppMotion.durasi(context, AppMotion.panjang) == Duration.zero) return;
    _skala
      ..value = PegasTerpilih.skalaAwal
      ..animateWith(
        SpringSimulation(
          AppMotion.pegasTekan,
          PegasTerpilih.skalaAwal,
          1,
          0,
          snapToEnd: true,
        ),
      );
  }

  @override
  void dispose() {
    _skala.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _skala, child: widget.child);
}
