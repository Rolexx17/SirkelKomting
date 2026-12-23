import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 9-E18: teks yang katanya tidak pernah terpotong di tengah. [child] (Text)
/// tetap terlipat antarkata seperti biasa; hanya bila kata terpanjangnya lebih
/// lebar daripada ruangnya, seluruh teks mengecil sampai kata itu muat.
///
/// Memakai render object, bukan LayoutBuilder, karena induknya sering
/// IntrinsicHeight (ubin angka yang disamakan tingginya). Teksnya disusun sekali.
///
/// Dasar: keterbacaan — kata yang utuh sedikit lebih kecil masih langsung
/// dikenali, kata yang terpenggal tidak.
class KataUtuh extends SingleChildRenderObjectWidget {
  const KataUtuh({super.key, required Widget super.child});

  @override
  RenderKataUtuh createRenderObject(BuildContext context) => RenderKataUtuh();
}

/// Publik agar skalanya bisa diperiksa test.
class RenderKataUtuh extends RenderProxyBox {
  double _skala = 1;

  /// 1 = ukuran aslinya.
  double get skala => _skala;

  /// Kelebihan lebar agar pembulatan tidak melipat kata terpanjangnya.
  static const _longgar = 0.5;

  double _skalaUntuk(double lebar) {
    final isi = child;
    if (isi == null || !lebar.isFinite || lebar <= 0) return 1;
    final kata = isi.getMinIntrinsicWidth(double.infinity);
    return kata <= lebar ? 1 : lebar / (kata + _longgar);
  }

  static BoxConstraints _batasIsi(BoxConstraints batas, double skala) =>
      skala == 1
      ? batas
      : BoxConstraints(
          minWidth: batas.minWidth / skala,
          maxWidth: batas.maxWidth / skala,
          minHeight: batas.minHeight / skala,
          maxHeight: batas.maxHeight / skala,
        );

  @override
  void performLayout() {
    final isi = child;
    if (isi == null) {
      size = constraints.smallest;
      return;
    }
    _skala = _skalaUntuk(constraints.maxWidth);
    isi.layout(_batasIsi(constraints, _skala), parentUsesSize: true);
    size = constraints.constrain(isi.size * _skala);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final isi = child;
    if (isi == null) return constraints.smallest;
    final skala = _skalaUntuk(constraints.maxWidth);
    return constraints.constrain(
      isi.getDryLayout(_batasIsi(constraints, skala)) * skala,
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final skala = _skalaUntuk(width);
    return (child?.getMinIntrinsicHeight(width / skala) ?? 0) * skala;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final skala = _skalaUntuk(width);
    return (child?.getMaxIntrinsicHeight(width / skala) ?? 0) * skala;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final jarak = child?.getDistanceToActualBaseline(baseline);
    return jarak == null ? null : jarak * _skala;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final skala = _skalaUntuk(constraints.maxWidth);
    final jarak = child?.getDryBaseline(
      _batasIsi(constraints, skala),
      baseline,
    );
    return jarak == null ? null : jarak * skala;
  }

  Matrix4 get _bentuk => Matrix4.diagonal3Values(_skala, _skala, 1);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_skala == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _bentuk,
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (_skala != 1) transform.multiply(_bentuk);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _skala == 1
      ? super.hitTestChildren(result, position: position)
      : result.addWithPaintTransform(
          transform: _bentuk,
          position: position,
          hitTest: (result, position) =>
              super.hitTestChildren(result, position: position),
        );
}
