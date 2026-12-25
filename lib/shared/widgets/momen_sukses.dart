import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-R8: centang yang tergambar sekali: lingkaran memantul masuk, lalu garis
/// centangnya ditarik dari kiri ke kanan. Langsung utuh bila gerak dikurangi.
/// 9-J9: dipakai di dalam TombolProses (dulu di dialog tersendiri).
///
/// Dasar: peak–end rule — tanda berhasil yang jelas dan singkat di akhir
/// sebuah proses.
class CentangTergambar extends StatelessWidget {
  const CentangTergambar({
    super.key,
    this.ukuran = 72,
    this.lama = AppMotion.sukses,
    this.saatSelesai,
  });

  final double ukuran;

  /// Lama menggambar, dari AppMotion.
  final Duration lama;

  /// Dipanggil sekali setelah centang selesai tergambar.
  final VoidCallback? saatSelesai;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, lama),
      onEnd: saatSelesai,
      builder: (context, t, _) => CustomPaint(
        size: Size.square(ukuran),
        painter: PelukisCentang(
          progres: t,
          warnaLatar: scheme.primary,
          warnaGaris: scheme.onPrimary,
        ),
      ),
    );
  }
}

/// Pelukis [CentangTergambar]: [progres] 0–1 (lingkaran di 60% pertama, garis
/// centang di 60% terakhir).
class PelukisCentang extends CustomPainter {
  const PelukisCentang({
    required this.progres,
    required this.warnaLatar,
    required this.warnaGaris,
  });

  final double progres;
  final Color warnaLatar;
  final Color warnaGaris;

  static const _masukLingkaran = Interval(0, 0.6, curve: AppMotion.kurvaPegas);
  static const _tarikGaris = Interval(0.4, 1, curve: AppMotion.kurva);

  @override
  void paint(Canvas canvas, Size size) {
    final sisi = size.shortestSide;
    canvas.drawCircle(
      size.center(Offset.zero),
      sisi / 2 * math.max(0, _masukLingkaran.transform(progres)),
      Paint()..color = warnaLatar,
    );
    gariskan(canvas, sisi, _tarikGaris.transform(progres), warnaGaris);
  }

  /// Garis centang di kotak bersisi [sisi], tergambar sejauh [tarik] (0–1).
  /// 9-C21: juga dipakai ikon pesan maskot.
  static void gariskan(Canvas canvas, double sisi, double tarik, Color warna) {
    if (tarik <= 0) return;
    final jalur = Path()
      ..moveTo(sisi * 0.29, sisi * 0.52)
      ..lineTo(sisi * 0.44, sisi * 0.67)
      ..lineTo(sisi * 0.72, sisi * 0.36);
    final ukuran = jalur.computeMetrics().first;
    canvas.drawPath(
      ukuran.extractPath(0, ukuran.length * tarik),
      Paint()
        ..color = warna
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = sisi * 0.09,
    );
  }

  @override
  bool shouldRepaint(PelukisCentang lama) =>
      lama.progres != progres ||
      lama.warnaLatar != warnaLatar ||
      lama.warnaGaris != warnaGaris;
}
