import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/theme/warna_sirkel.dart';

/// Ilustrasi keadaan kosong (8-E1): lingkaran 8 kursi putus-putus, 3 di
/// antaranya terisi warna logo, dengan [ikon] di tengah. Menggantikan
/// ilustrasi PNG di EmptyState.
///
/// Dasar: show, don't tell — kursi kosong menggambarkan "belum ada isinya,
/// masih ada tempat untukmu" tanpa kalimat panjang; warnanya dari logo
/// (identitas). Berputar masuk −40° → 0° sekali saat tampil (0 ms bila
/// animasi dimatikan).
class IlustrasiKursi extends StatelessWidget {
  const IlustrasiKursi({
    super.key,
    this.ukuran = 120,
    this.ikon = Icons.add,
    this.semanticsLabel,
  });

  /// Diameter ilustrasi.
  final double ukuran;

  /// Ikon di lingkaran tengah.
  final IconData ikon;

  /// Label pembaca layar; null = dekoratif (tidak dibacakan), misalnya di
  /// EmptyState yang judulnya sudah menjelaskan keadaan.
  final String? semanticsLabel;

  /// Sudut awal putaran masuk (derajat).
  static const _putarAwal = -40.0;

  /// Diameter lingkaran tengah terhadap [ukuran].
  static const _rasioTengah = 0.42;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final tengah = ukuran * _rasioTengah;

    final gambar = SizedBox.square(
      dimension: ukuran,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: _putarAwal, end: 0),
            duration: AppMotion.durasi(context, AppMotion.panjang),
            curve: AppMotion.kurva,
            builder: (context, derajat, child) =>
                Transform.rotate(angle: derajat * math.pi / 180, child: child),
            child: CustomPaint(
              size: Size.square(ukuran),
              painter: PelukisKursi(
                warnaGaris: scheme.outline,
                warnaTerisi: [
                  scheme.primaryContainer,
                  warna.aksenContainer,
                  warna.lembutContainer,
                ],
              ),
            ),
          ),
          Container(
            width: tengah,
            height: tengah,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, size: tengah * 0.5, color: scheme.primary),
          ),
        ],
      ),
    );

    final label = semanticsLabel;
    if (label == null) return ExcludeSemantics(child: gambar);
    return Semantics(image: true, label: label, child: gambar);
  }
}

/// Painter lingkaran kursi [IlustrasiKursi]. Publik untuk test.
class PelukisKursi extends CustomPainter {
  PelukisKursi({required this.warnaGaris, required this.warnaTerisi});

  final Color warnaGaris;

  /// Warna kursi terisi, berurutan untuk indeks di [indeksTerisi].
  final List<Color> warnaTerisi;

  static const jumlahKursi = 8;

  /// Kursi yang terisi (menyebar, tidak berdampingan semua).
  static const indeksTerisi = [1, 4, 6];

  /// Jari-jari kursi terhadap diameter ilustrasi.
  static const _rasioKursi = 0.1;

  /// Banyak potongan garis putus-putus di setiap kursi kosong.
  static const _potongan = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final d = math.min(size.width, size.height);
    final rKursi = d * _rasioKursi;
    final rLingkar = d / 2 - rKursi - 1;
    final pusat = size.center(Offset.zero);
    final garis = Paint()
      ..color = warnaGaris
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, d / 80)
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < jumlahKursi; i++) {
      final sudut = -math.pi / 2 + i * 2 * math.pi / jumlahKursi;
      final titik = pusat + Offset(math.cos(sudut), math.sin(sudut)) * rLingkar;
      final urutan = indeksTerisi.indexOf(i);
      if (urutan >= 0 && warnaTerisi.isNotEmpty) {
        canvas.drawCircle(
          titik,
          rKursi,
          Paint()..color = warnaTerisi[urutan % warnaTerisi.length],
        );
        continue;
      }
      // Kursi kosong: lingkaran putus-putus.
      final kotak = Rect.fromCircle(center: titik, radius: rKursi);
      const langkah = 2 * math.pi / _potongan;
      for (var p = 0; p < _potongan; p++) {
        canvas.drawArc(kotak, p * langkah, langkah * 0.55, false, garis);
      }
    }
  }

  @override
  bool shouldRepaint(PelukisKursi oldDelegate) =>
      oldDelegate.warnaGaris != warnaGaris ||
      !listEquals(oldDelegate.warnaTerisi, warnaTerisi);
}
