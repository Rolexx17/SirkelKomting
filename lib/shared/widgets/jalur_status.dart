import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show PipelineOwner;

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'gambar_matang.dart';
import 'lingkup_latar.dart';

/// 9-C18: jalur di balik bar atas. Bar atas tidak lagi berlatar selebar layar,
/// jadi isi yang tergulir lewat sampai ke tepi atas layar. Di sini gambar latar
/// halamannya ([LatarMatang]) digambar sekali lagi di atas isi itu, lalu memudar.
/// Tanpa blur, garis, atau warna sendiri: yang terlihat hanya isi yang larut ke
/// dalam latarnya.
///
/// Jalurnya penuh setinggi status bar + [penuh], lalu memudar dalam [pudar] px
/// berikutnya (9-C19):
/// - bar berisi tombol & kapsul judul: [penuhBar] & [pudarBar], jadi tidak ada
///   potongan teks yang terbaca di sela-selanya;
/// - kepala yang menyatu (kolom cari, filter, TabBar): penuh sampai tepi bawah
///   kepalanya, sehingga isi larut sebelum sampai ke sana;
/// - hanya jam & baterai (bawaan: Denah, dan Pembaca yang barnya menyingkir).
///
/// [tampil] false (halaman di puncak) = tidak menggambar apa pun. Tanpa gambar
/// latar (Kurangi transparansi, di test, atau belum siap): warna surface dengan
/// pudar yang sama.
///
/// Letakkan di `flexibleSpace` bar, di belakang tombol dan judulnya. Bagian yang
/// memudar boleh melewati tepi bawah bar, jadi Stack-nya tidak memotong.
///
/// Dasar: Apple HIG — isi mendapat seluruh layar, tetapi ikon sistem tidak
/// pernah beradu dengan teks di baliknya.
class JalurStatus extends StatelessWidget {
  const JalurStatus({
    super.key,
    this.tampil = true,
    this.penuh = 0,
    this.pudar = pudarPendek,
    this.kekuatan = 1,
  });

  final bool tampil;

  /// Sejauh ini di bawah status bar jalurnya masih penuh.
  final double penuh;

  /// Jarak memudarnya sesudah itu.
  final double pudar;

  /// Pengali kepekatannya (0–1), untuk jalur yang hadir mengikuti gerak lain.
  final double kekuatan;

  /// Untuk jam & baterai saja.
  static const pudarPendek = AppSizes.m;

  /// Penuh sampai tengah tombol, lalu habis 8 px di bawah bar ringkas.
  static const penuhBar = kToolbarHeight / 2;
  static const pudarBar = kToolbarHeight / 2 + AppSizes.s;

  /// Bagian yang memudar sepanjang [pudar] digambar sekian lapis, masing-masing
  /// paling tebal [tebalIrisan] px, sehingga tangganya tidak terlihat.
  static int banyakIrisan(double pudar) =>
      math.max(_irisanMinimum, (pudar / tebalIrisan).ceil());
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
    final atas = MediaQuery.paddingOf(context).top + penuh;
    // Layar tanpa status bar, dan tidak ada bar yang perlu dijaga.
    if (atas <= 0) return const SizedBox.shrink();
    final warna = Theme.of(context).colorScheme.surface;
    final latar = LingkupLatar.maybeOf(context);
    return IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: atas + pudar,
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

  /// Tinggi bagian yang penuh, dari tepi atas layar.
  double get tinggiPenuh => _atas;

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
    final pudar = size.height - _atas;
    if (pudar <= 0) return;
    final irisan = JalurStatus.banyakIrisan(pudar);
    final tinggi = pudar / irisan;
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
