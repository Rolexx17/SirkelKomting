import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/constants/app_motion.dart';

/// 9-J9: kartu di daftar vertikal yang bereaksi saat digulir: begitu tepinya
/// masuk layar, kartu membesar 0,94 → 1 dan memudar masuk 0,7 → 1 dalam
/// [AppMotion.zonaTepi] pertama. Di tengah layar ukurannya tepat 1; kartu
/// pertama di puncak dan kartu terakhir di ujung tampil penuh.
///
/// Dihitung dari letaknya saat menggambar (paint), tanpa setState per kartu dan
/// tanpa mengubah layout. Efeknya hanya gambar: kotak ketuk, semantics, dan
/// kotak yang diukur tur tetap ukuran sebenarnya.
///
/// Kartunya sendiri di dalam RepaintBoundary, jadi menggulir hanya menyusun
/// ulang gambarnya. Tanpa efek di luar daftar vertikal, atau bila gerak
/// dikurangi.
///
/// Dasar: Apple HIG Motion — kedalaman: isi terasa datang dari balik tepi
/// layar, mengikuti jari yang menggulir.
class ReaksiGulir extends StatelessWidget {
  const ReaksiGulir({super.key, this.tutupAtas = 0, required this.child});

  /// Tinggi bar yang menutupi tepi atas daftar bila tidak diketahui viewport
  /// (daftar di dalam NestedScrollView). Bar SliverAppBar biasa dihitung
  /// sendiri.
  final double tutupAtas;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gulir = Scrollable.maybeOf(context, axis: Axis.vertical);
    return RepaintBoundary(
      child: _ReaksiGulir(
        posisi: _bergerak(context) ? gulir?.position : null,
        tutupAtas: tutupAtas,
        tutupBawah: MediaQuery.paddingOf(context).bottom,
        child: RepaintBoundary(child: child),
      ),
    );
  }
}

bool _bergerak(BuildContext context) =>
    AppMotion.durasi(context, AppMotion.sedang) != Duration.zero;

/// Letak sebuah kotak di daftar yang menggulirnya, saat menggambar.
class _Letak {
  const _Letak(this.atas, this.tepiAtas, this.tepiBawah);

  /// Tepi atas kotak & batas area yang terlihat, dalam koordinat viewport.
  final double atas;
  final double tepiAtas;
  final double tepiBawah;

  static _Letak? dari(RenderBox kotak) {
    RenderObject? anak = kotak;
    while (anak != null && anak.parent is! RenderViewportBase) {
      anak = anak.parent;
    }
    final layar = anak?.parent;
    if (anak is! RenderSliver || layar is! RenderViewportBase) return null;
    // Bar yang menempel di atas daftar (SliverAppBar pinned).
    var bar = 0.0;
    for (
      RenderSliver? s = layar.firstChild;
      s != null && s != anak;
      s = layar.childAfter(s)
    ) {
      bar += s.geometry?.maxScrollObstructionExtent ?? 0;
    }
    return _Letak(
      kotak.localToGlobal(Offset.zero, ancestor: layar).dy,
      bar,
      layar.size.height,
    );
  }
}

class _ReaksiGulir extends SingleChildRenderObjectWidget {
  const _ReaksiGulir({
    required this.posisi,
    required this.tutupAtas,
    required this.tutupBawah,
    required super.child,
  });

  final ScrollPosition? posisi;
  final double tutupAtas;
  final double tutupBawah;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderReaksiGulir(posisi, tutupAtas, tutupBawah);

  @override
  void updateRenderObject(BuildContext context, RenderReaksiGulir objek) {
    objek
      ..posisi = posisi
      ..tutupAtas = tutupAtas
      ..tutupBawah = tutupBawah;
  }
}

/// Dasar bersama: menggambar ulang setiap [posisi] gulir berubah.
abstract class _RenderIkutGulir extends RenderProxyBox {
  _RenderIkutGulir(this._posisi);

  ScrollPosition? _posisi;
  ScrollPosition? get posisi => _posisi;
  set posisi(ScrollPosition? baru) {
    if (identical(baru, _posisi)) return;
    if (attached) {
      _posisi?.removeListener(markNeedsPaint);
      baru?.addListener(markNeedsPaint);
    }
    _posisi = baru;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _posisi?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _posisi?.removeListener(markNeedsPaint);
    super.detach();
  }
}

/// Publik agar [kehadiran]-nya bisa diperiksa test.
class RenderReaksiGulir extends _RenderIkutGulir {
  RenderReaksiGulir(super.posisi, this._tutupAtas, this._tutupBawah);

  double _tutupAtas;
  set tutupAtas(double nilai) {
    if (nilai == _tutupAtas) return;
    _tutupAtas = nilai;
    markNeedsPaint();
  }

  double _tutupBawah;
  set tutupBawah(double nilai) {
    if (nilai == _tutupBawah) return;
    _tutupBawah = nilai;
    markNeedsPaint();
  }

  /// Seberapa jauh kartu sudah masuk layar saat terakhir digambar: 0 = baru
  /// menyentuh tepi, 1 = penuh.
  double get kehadiran => _kehadiran;
  double _kehadiran = 1;

  double get skala =>
      AppMotion.skalaTepi + (1 - AppMotion.skalaTepi) * _kehadiran;
  double get opasitas =>
      AppMotion.opasitasTepi + (1 - AppMotion.opasitasTepi) * _kehadiran;

  double _hitung() {
    if (posisi == null) return 1;
    final letak = _Letak.dari(this);
    if (letak == null) return 1;
    final dariBawah = letak.tepiBawah - _tutupBawah - letak.atas;
    final dariAtas = letak.atas + size.height - letak.tepiAtas - _tutupAtas;
    final masuk = dariBawah < dariAtas ? dariBawah : dariAtas;
    return (masuk / AppMotion.zonaTepi).clamp(0.0, 1.0);
  }

  final _lapisanSkala = LayerHandle<TransformLayer>();
  final _lapisanPudar = LayerHandle<OpacityLayer>();

  @override
  bool get alwaysNeedsCompositing => child != null && posisi != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    _kehadiran = _hitung();
    if (_kehadiran == 1) {
      _lapisanSkala.layer = null;
      _lapisanPudar.layer = null;
      super.paint(context, offset);
      return;
    }
    final tengah = size.center(Offset.zero);
    final bentuk = Matrix4.identity()
      ..translateByDouble(tengah.dx, tengah.dy, 0, 1)
      ..scaleByDouble(skala, skala, 1, 1)
      ..translateByDouble(-tengah.dx, -tengah.dy, 0, 1);
    _lapisanPudar.layer = context.pushOpacity(
      offset,
      (opasitas * 255).round(),
      (context, offset) {
        _lapisanSkala.layer = context.pushTransform(
          true,
          offset,
          bentuk,
          super.paint,
          oldLayer: _lapisanSkala.layer,
        );
      },
      oldLayer: _lapisanPudar.layer,
    );
  }

  @override
  void dispose() {
    _lapisanSkala.layer = null;
    _lapisanPudar.layer = null;
    super.dispose();
  }
}

/// 9-J9: sampul di dalam kartu daftar vertikal yang bergeser paling jauh
/// [AppMotion.geserParallax] px di dalam bingkainya saat digulir. Gambarnya
/// diperbesar secukupnya agar tepinya tidak pernah terlihat; ukuran bingkai
/// tidak berubah. Diam (tetapi sama besar) di luar daftar, sehingga gambar kartu
/// saat zoom sama dengan kartunya.
class ParallaxSampul extends StatelessWidget {
  const ParallaxSampul({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!_bergerak(context)) return child;
    final gulir = Scrollable.maybeOf(context, axis: Axis.vertical);
    return ClipRect(
      child: RepaintBoundary(
        child: _ParallaxSampul(
          posisi: gulir?.position,
          child: RepaintBoundary(child: child),
        ),
      ),
    );
  }
}

class _ParallaxSampul extends SingleChildRenderObjectWidget {
  const _ParallaxSampul({required this.posisi, required super.child});

  final ScrollPosition? posisi;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderParallaxSampul(posisi);

  @override
  void updateRenderObject(BuildContext context, RenderParallaxSampul objek) =>
      objek.posisi = posisi;
}

/// Publik agar [geser]-nya bisa diperiksa test.
class RenderParallaxSampul extends _RenderIkutGulir {
  RenderParallaxSampul(super.posisi);

  /// Geseran sampul saat terakhir digambar (± [AppMotion.geserParallax]).
  double get geser => _geser;
  double _geser = 0;

  final _lapisan = LayerHandle<TransformLayer>();

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final letak = posisi == null ? null : _Letak.dari(this);
    _geser = 0;
    if (letak != null) {
      final jangkauan = (letak.tepiBawah - letak.tepiAtas) / 2;
      final pusat = letak.atas + size.height / 2 - letak.tepiAtas - jangkauan;
      _geser = jangkauan <= 0
          ? 0
          : (pusat / jangkauan).clamp(-1.0, 1.0) * -AppMotion.geserParallax;
    }
    final skala = 1 + 2 * AppMotion.geserParallax / size.height;
    final tengah = size.center(Offset.zero);
    _lapisan.layer = context.pushTransform(
      true,
      offset,
      Matrix4.identity()
        ..translateByDouble(tengah.dx, tengah.dy + _geser, 0, 1)
        ..scaleByDouble(skala, skala, 1, 1)
        ..translateByDouble(-tengah.dx, -tengah.dy, 0, 1),
      super.paint,
      oldLayer: _lapisan.layer,
    );
  }

  @override
  void dispose() {
    _lapisan.layer = null;
    super.dispose();
  }
}
