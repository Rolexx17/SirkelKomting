import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show PipelineOwner;

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'gambar_matang.dart';
import 'lingkup_latar.dart';

/// 9-C18: jalur di balik jam & baterai. Bar atas tidak lagi berlatar selebar
/// layar, jadi isi yang tergulir lewat sampai ke tepi atas layar. Di sini gambar
/// latar halamannya ([LatarMatang]) digambar sekali lagi di atas isi itu, setinggi
/// status bar, lalu memudar dalam [sejauh] px berikutnya. Tanpa blur, garis, atau
/// warna sendiri: yang terlihat hanya isi yang menghilang ke dalam latarnya.
///
/// 9.16c: bar yang berisi tombol & kapsul judul memakai jalur sepanjang barnya,
/// sehingga potongan teks di sela-selanya makin samar ke atas.
///
/// [tampil] false (halaman di puncak) = tidak menggambar apa pun. Tanpa gambar
/// latar (Kurangi transparansi, di test, atau belum siap): warna surface dengan
/// pudar yang sama.
///
/// Letakkan di `flexibleSpace` bar, di belakang tombol dan judulnya.
///
/// Dasar: Apple HIG — isi mendapat seluruh layar, tetapi ikon sistem tidak
/// pernah beradu dengan teks di baliknya.
class JalurStatus extends StatelessWidget {
  const JalurStatus({
    super.key,
    this.tampil = true,
    this.sejauh = pudar,
    this.kekuatan = 1,
  });

  final bool tampil;

  /// Jarak memudarnya di bawah status bar: [pudar], atau setinggi bar ringkasnya.
  final double sejauh;

  /// Pengali kepekatannya (0–1), untuk jalur yang hadir mengikuti gerak lain.
  final double kekuatan;

  /// Jarak memudar yang pendek: hanya untuk jam & baterai (Denah, dan Pembaca
  /// yang barnya sudah menyingkir).
  static const pudar = AppSizes.m;

  /// Bagian yang memudar sepanjang [sejauh] digambar sekian lapis, masing-masing
  /// paling tebal [tebalIrisan] px, sehingga tangganya tidak terlihat.
  static int banyakIrisan(double sejauh) =>
      math.max(_irisanMinimum, (sejauh / tebalIrisan).ceil());
  static const tebalIrisan = 1.5;
  static const _irisanMinimum = 24;

  /// Kepekatan sejauh [t] (0–1) ke dalam bagian yang memudar: rata di kedua
  /// ujungnya, sehingga tidak terlihat sebagai garis.
  static double kepekatan(double t) {
    final x = t.clamp(0.0, 1.0);
    return 1 - x * x * (3 - 2 * x);
  }

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.paddingOf(context).top;
    // HP landscape & layar lebar tanpa status bar.
    if (atas == 0) return const SizedBox.shrink();
    final warna = Theme.of(context).colorScheme.surface;
    final latar = LingkupLatar.maybeOf(context);
    return IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: atas + sejauh,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: tampil ? 1 : 0),
          duration: AppMotion.durasi(context, AppMotion.pendek),
          curve: AppMotion.kurva,
          builder: (context, kuat, _) => _Jalur(
            latar: latar,
            warna: warna,
            atas: atas,
            kuat: kuat * kekuatan,
          ),
        ),
      ),
    );
  }
}

class _Jalur extends LeafRenderObjectWidget {
  const _Jalur({
    required this.latar,
    required this.warna,
    required this.atas,
    required this.kuat,
  });

  final LatarMatang? latar;
  final Color warna;
  final double atas;
  final double kuat;

  @override
  RenderJalurStatus createRenderObject(BuildContext context) =>
      RenderJalurStatus._(latar, warna, atas, kuat);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderJalurStatus renderObject,
  ) => renderObject._atur(latar, warna, atas, kuat);
}

/// Menggambar jalurnya di lapisannya sendiri, dan hanya mengulangnya bila latar
/// halamannya bergeser atau berganti. Publik agar kuatnya bisa diperiksa test.
class RenderJalurStatus extends RenderBox {
  RenderJalurStatus._(this._latar, this._warna, this._atas, this._kuat);

  LatarMatang? _latar;
  Color _warna;
  double _atas;
  double _kuat;

  /// 0 = tidak menggambar apa pun.
  double get kuat => _kuat;

  void _atur(LatarMatang? latar, Color warna, double atas, double kuat) {
    if (!identical(latar, _latar)) {
      if (attached) _latar?.removeListener(markNeedsPaint);
      _latar = latar;
      if (attached) latar?.addListener(markNeedsPaint);
    } else if (warna == _warna && atas == _atas && kuat == _kuat) {
      return;
    }
    _warna = warna;
    _atas = atas;
    _kuat = kuat;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _latar?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _latar?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.biggest;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_kuat == 0 || size.isEmpty) return;
    final canvas = context.canvas;
    final lapisan = _latar?.lapisan ?? const <(PasanganMatang, double)>[];
    final gambar = lapisan.isEmpty ? null : _kotakGambar();
    if (gambar == null || !lapisan.any((lapis) => lapis.$2 >= 1)) {
      _lukisPolos(canvas, offset);
    }
    if (gambar == null) return;
    for (final (pasangan, hadir) in lapisan) {
      _lukisGambar(canvas, offset, pasangan, gambar, _kuat * hadir);
    }
  }

  /// Kotak seluruh gambar latar di koordinat jalur ini; null bila jalurnya tidak
  /// berada di atas latar itu.
  Rect? _kotakGambar() {
    final latar = _latar;
    final dasar = latar?.kotak();
    if (latar == null || dasar == null || !dasar.hasSize) return null;
    RenderObject? leluhur = parent;
    while (leluhur != null && !identical(leluhur, dasar)) {
      leluhur = leluhur.parent;
    }
    if (leluhur == null) return null;
    final pojok = MatrixUtils.transformPoint(
      getTransformTo(dasar),
      Offset.zero,
    );
    return Rect.fromLTWH(
      -pojok.dx,
      -pojok.dy - latar.geser,
      dasar.size.width,
      dasar.size.height + latar.ruangBawah,
    );
  }

  void _lukisGambar(
    Canvas canvas,
    Offset offset,
    PasanganMatang pasangan,
    Rect kotak,
    double kuat,
  ) {
    final gambar = pasangan.tajam;
    final sumber = Rect.fromLTWH(
      0,
      0,
      gambar.width.toDouble(),
      gambar.height.toDouble(),
    );
    void iris(double dari, double tinggi, double alfa) {
      canvas
        ..save()
        // Tanpa penghalusan tepi: irisannya bersambung tanpa celah.
        ..clipRect(
          Rect.fromLTWH(offset.dx, offset.dy + dari, size.width, tinggi),
          doAntiAlias: false,
        )
        ..drawImageRect(
          gambar,
          sumber,
          kotak.shift(offset),
          Paint()
            ..color = _warna.withValues(alpha: alfa)
            ..filterQuality = FilterQuality.medium,
        )
        ..restore();
    }

    iris(0, _atas, kuat);
    final sejauh = size.height - _atas;
    if (sejauh <= 0) return;
    final irisan = JalurStatus.banyakIrisan(sejauh);
    final tinggi = sejauh / irisan;
    for (var i = 0; i < irisan; i++) {
      iris(
        _atas + i * tinggi,
        tinggi,
        kuat * JalurStatus.kepekatan((i + 0.5) / irisan),
      );
    }
  }

  void _lukisPolos(Canvas canvas, Offset offset) {
    const banyak = 16;
    final porsiAtas = _atas / size.height;
    canvas.drawRect(
      offset & size,
      Paint()
        ..shader = ui.Gradient.linear(
          offset,
          offset + Offset(0, size.height),
          [
            for (var i = 0; i <= banyak; i++)
              _warna.withValues(
                alpha: _kuat * JalurStatus.kepekatan(i / banyak),
              ),
          ],
          [
            for (var i = 0; i <= banyak; i++)
              porsiAtas + (1 - porsiAtas) * i / banyak,
          ],
        ),
    );
  }
}
