import 'dart:ui' show PointerDeviceKind;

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

  /// 9-J7: mouse & trackpad juga bisa menyeret isi (Chrome/laptop), sehingga
  /// pantulan dan tarik-untuk-segarkan terasa sama seperti dengan jari. Roda
  /// mouse tetap menggulir seperti biasa.
  static const perangkatSeret = <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.mouse,
    PointerDeviceKind.unknown,
  };

  @override
  Set<PointerDeviceKind> get dragDevices => perangkatSeret;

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
