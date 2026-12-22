import 'package:flutter/material.dart';

/// 9-J6: perilaku gulir seluruh aplikasi (dipasang di MaterialApp): daftar
/// memantul di ujungnya pada semua platform, tanpa efek glow/stretch Material.
///
/// Dasar: Apple HIG Motion — gerak berbasis fisika; pantulan memberi tahu
/// pengguna bahwa daftar sudah sampai ujung. Widget yang membawa physics
/// sendiri (PageView, TabBarView, CarouselView) tetap memakainya di atas
/// perilaku ini.
class PerilakuGulirSirkel extends MaterialScrollBehavior {
  const PerilakuGulirSirkel();

  static const fisika = BouncingScrollPhysics(
    parent: RangeMaintainingScrollPhysics(),
  );

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => fisika;

  /// Pantulan sudah menjadi penanda ujung, jadi tanpa indikator tambahan.
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
