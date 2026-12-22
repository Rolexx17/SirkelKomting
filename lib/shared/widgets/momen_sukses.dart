import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'dialog_sirkel.dart';

/// 9-R8: centang yang tergambar sekali: lingkaran memantul masuk, lalu garis
/// centangnya ditarik dari kiri ke kanan. Langsung utuh bila gerak dikurangi.
///
/// Dasar: peak–end rule — tanda berhasil yang jelas dan singkat di akhir
/// sebuah proses.
class CentangTergambar extends StatelessWidget {
  const CentangTergambar({super.key, this.ukuran = 72, this.saatSelesai});

  final double ukuran;

  /// Dipanggil sekali setelah centang selesai tergambar.
  final VoidCallback? saatSelesai;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, AppMotion.sukses),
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
    final tarik = _tarikGaris.transform(progres);
    if (tarik <= 0) return;
    final jalur = Path()
      ..moveTo(sisi * 0.29, sisi * 0.52)
      ..lineTo(sisi * 0.44, sisi * 0.67)
      ..lineTo(sisi * 0.72, sisi * 0.36);
    final ukuran = jalur.computeMetrics().first;
    canvas.drawPath(
      ukuran.extractPath(0, ukuran.length * tarik),
      Paint()
        ..color = warnaGaris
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

/// 9-R8: momen sukses singkat (pengajuan dikirim, sirkel terbit): getar
/// berhasil, lalu [CentangTergambar] + [pesan] di tengah layar yang menutup
/// dirinya sendiri setelah tergambar (±[AppMotion.sukses]). Selesai saat
/// tertutup, jadi pemanggil bisa langsung berpindah halaman.
///
/// Bila gerak dikurangi hanya getar, tanpa dialog dan tanpa jeda.
Future<void> tampilkanMomenSukses(BuildContext context, String pesan) async {
  AppHaptik.berhasil();
  if (AppMotion.durasi(context, AppMotion.sukses) == Duration.zero) return;
  await tampilkanDialog<void>(
    context,
    barrierDismissible: false,
    builder: (_) => _MomenSukses(pesan: pesan),
  );
}

class _MomenSukses extends StatelessWidget {
  const _MomenSukses({required this.pesan});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      content: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CentangTergambar(
              saatSelesai: () {
                // Hanya menutup dialog ini sendiri.
                if (ModalRoute.of(context)?.isCurrent ?? false) {
                  Navigator.of(context).pop();
                }
              },
            ),
            const SizedBox(height: AppSizes.m),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
