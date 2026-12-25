import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'gerak_diam.dart';

/// 9-C15: jam pasir yang sungguh berjalan, tanda "Sedang ditinjau": pasirnya
/// mengalir ±2 detik, lalu jamnya berbalik dengan satu pantulan, berulang
/// selama statusnya tampil. Diam (gerak dikurangi, tidak terlihat, atau
/// [bergerak] false) = setengah terisi.
///
/// Geraknya lewat [GerakDiam] dengan semua syarat berhentinya, kecuali batas
/// 20 detik tanpa sentuhan: tinjauannya sendiri 30 detik.
///
/// Dasar: visibilitas status sistem (heuristik Nielsen 1) — sesuatu yang bergerak
/// pelan mengatakan "masih dikerjakan" tanpa perlu dibaca.
class IkonJamPasir extends StatelessWidget {
  const IkonJamPasir({
    super.key,
    this.ukuran = AppSizes.iconS,
    this.warna,
    this.bergerak = true,
  });

  final double ukuran;

  /// null = warna IconTheme di sekitarnya.
  final Color? warna;

  /// false = selalu diam, untuk baris kedua dan seterusnya di sebuah daftar
  /// (paling banyak dua gerak diam per layar).
  final bool bergerak;

  @override
  Widget build(BuildContext context) {
    final warnanya =
        warna ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;
    Widget gambar(double putaran) => CustomPaint(
      size: Size.square(ukuran),
      painter: PelukisJamPasir(putaran: putaran, warna: warnanya),
    );
    return SizedBox.square(
      dimension: ukuran,
      child: bergerak
          ? GerakDiam.bangun(
              ragam: RagamDiam.jamPasir,
              builder: (context, putaran) => gambar(putaran),
            )
          : gambar(0),
    );
  }
}

/// Pelukis [IkonJamPasir] pada satu [putaran] (0–1). Di 0 dan 1 jamnya tegak
/// dan setengah terisi, jadi putarannya menyambung tanpa lompatan.
class PelukisJamPasir extends CustomPainter {
  const PelukisJamPasir({required this.putaran, required this.warna});

  final double putaran;
  final Color warna;

  /// Porsi putaran untuk mengalir; sisanya berbalik.
  static const _alir = 1 - AppMotion.jamPasirBalik;
  static const _balik = KurvaMembal(0.12);

  /// Kisi gambar (sama dengan ikon Material).
  static const _kisi = 24.0;
  static const _leher = 12.0;
  static const _tinggiPasir = 7.4;

  /// Isi bagian ATAS jam (0–1; bagian bawah = sisanya) dan sudut jamnya pada
  /// [putaran]: setengah → habis, berbalik setengah lingkaran, lalu penuh →
  /// setengah.
  static ({double atas, double sudut}) keadaan(double putaran) {
    const habis = _alir / 2;
    if (putaran <= habis) return (atas: 0.5 - putaran / _alir, sudut: 0);
    const tegak = habis + AppMotion.jamPasirBalik;
    if (putaran < tegak) {
      final t = (putaran - habis) / AppMotion.jamPasirBalik;
      return (atas: 0, sudut: math.pi * _balik.transform(t));
    }
    return (atas: 1 - (putaran - tegak) / _alir, sudut: 0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (:atas, :sudut) = keadaan(putaran);
    final kuas = Paint()..color = warna;
    canvas
      ..save()
      ..scale(size.shortestSide / _kisi)
      ..translate(_kisi / 2, _kisi / 2)
      ..rotate(sudut)
      ..translate(-_kisi / 2, -_kisi / 2);

    // Pasir: dipotong bentuk kaca, lalu dua persegi setinggi isinya.
    canvas
      ..save()
      ..clipPath(_kaca(8.4, 11.6))
      ..drawRect(
        Rect.fromLTRB(0, _leher - _tinggiPasir * atas, _kisi, _leher),
        kuas,
      )
      ..drawRect(
        Rect.fromLTRB(
          0,
          _leher + 8 - _tinggiPasir * (1 - atas),
          _kisi,
          _leher + 8,
        ),
        kuas,
      )
      ..restore();
    // Aliran di leher, hanya selama mengalir.
    if (sudut == 0 && atas > 0 && putaran > 0 && putaran < 1) {
      canvas.drawRect(
        const Rect.fromLTRB(11.5, _leher, 12.5, _leher + 7),
        kuas,
      );
    }

    final garis = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(_kaca(7, 11.2), garis)
      ..drawLine(const Offset(5.5, 3), const Offset(18.5, 3), garis)
      ..drawLine(const Offset(5.5, 21), const Offset(18.5, 21), garis)
      ..restore();
  }

  /// Dua corong yang bertemu di leher; [sisi] = tepi kiri badannya, [leher] =
  /// tepi kiri lehernya (sisi kanannya cerminannya).
  static Path _kaca(double sisi, double leher) => Path()
    ..moveTo(sisi, 3.5)
    ..lineTo(sisi, 7)
    ..lineTo(leher, _leher)
    ..lineTo(sisi, 17)
    ..lineTo(sisi, 20.5)
    ..lineTo(_kisi - sisi, 20.5)
    ..lineTo(_kisi - sisi, 17)
    ..lineTo(_kisi - leher, _leher)
    ..lineTo(_kisi - sisi, 7)
    ..lineTo(_kisi - sisi, 3.5)
    ..close();

  @override
  bool shouldRepaint(PelukisJamPasir lama) =>
      lama.putaran != putaran || lama.warna != warna;
}
