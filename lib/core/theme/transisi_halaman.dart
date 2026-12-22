import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// 9-J6: transisi halaman gaya iOS di semua platform: halaman baru meluncur
/// dari kanan, halaman lama bergeser pelan (parallax), dan halaman bisa
/// ditutup dengan menggeser dari tepi kiri layar.
///
/// Dasar: Apple HIG Motion — kontinuitas ruang (halaman datang dari kanan dan
/// kembali ke kanan) dan gerak yang bisa disela jari.
///
/// Bila animasi dimatikan halaman langsung tampil di posisi akhirnya, tanpa
/// geser-tepi (tombol kembali tetap ada). Geser-tepi juga tidak aktif di
/// halaman pertama dan di halaman yang PopScope-nya melarang kembali
/// (dijaga `ModalRoute.popGestureEnabled` milik Flutter). Route transparan
/// (tur), dialog, dan bottom sheet punya transisinya sendiri.
class TransisiHalamanSirkel extends PageTransitionsBuilder {
  const TransisiHalamanSirkel();

  static const _ios = CupertinoPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _ios.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _ios.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _ios.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    return _ios.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

/// Tema transisi untuk semua platform. `const`, sehingga dua tema yang dibuat
/// ulang tetap setara (==) dan tidak memicu animasi tema (pelajaran 8.1c).
const temaTransisiHalaman = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: TransisiHalamanSirkel(),
    TargetPlatform.fuchsia: TransisiHalamanSirkel(),
    TargetPlatform.iOS: TransisiHalamanSirkel(),
    TargetPlatform.linux: TransisiHalamanSirkel(),
    TargetPlatform.macOS: TransisiHalamanSirkel(),
    TargetPlatform.windows: TransisiHalamanSirkel(),
  },
);
