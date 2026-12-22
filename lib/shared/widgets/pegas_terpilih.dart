import 'package:flutter/material.dart';

import 'ketuk_mengecil.dart';

/// 9-J8: [child] (chip saringan) memantul sekali setiap [terpilih] berganti,
/// bersamaan dengan pergantian warnanya. Diam saat pertama tampil dan bila
/// gerak dikurangi.
///
/// 9-J9: skalanya milik [KetukMengecil] yang sama dengan efek tekannya. Chip
/// yang diketuk memantul karena ketukan; chip yang nilainya berganti dari menu
/// atau "Atur ulang" memantul lewat [KetukMengecilState.membal]. Jadi tidak
/// pernah ada dua skala yang bertumpuk.
///
/// Dasar: Apple HIG Motion — pegas singkat yang menjawab pilihan pengguna.
class PegasTerpilih extends StatefulWidget {
  const PegasTerpilih({
    super.key,
    required this.terpilih,
    this.ukuran = UkuranKetuk.tombol,
    required this.child,
  });

  /// Nilai yang dipantau (dibandingkan dengan ==): status terpilih, atau
  /// pilihan yang sedang dipakai.
  final Object? terpilih;
  final UkuranKetuk ukuran;
  final Widget child;

  @override
  State<PegasTerpilih> createState() => _PegasTerpilihState();
}

class _PegasTerpilihState extends State<PegasTerpilih> {
  final _ketuk = GlobalKey<KetukMengecilState>();

  @override
  void didUpdateWidget(PegasTerpilih oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.terpilih != widget.terpilih) _ketuk.currentState?.membal();
  }

  @override
  Widget build(BuildContext context) =>
      KetukMengecil(key: _ketuk, ukuran: widget.ukuran, child: widget.child);
}
