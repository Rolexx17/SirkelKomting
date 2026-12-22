import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-R7: angka yang berhitung sekali dari 0 ke [nilai] saat pertama tampil,
/// lalu dari nilai lama ke nilai baru setiap kali [nilai] berubah.
///
/// Dasar: Self-Determination Theory (rasa mampu) + Apple HIG Motion —
/// perubahan progres terlihat terjadi, lalu diam.
///
/// Lebar setiap digit sama (angka tabular), sehingga teks di sampingnya tidak
/// bergetar selama berhitung. Pembaca layar langsung membaca nilai akhir.
/// Langsung menampilkan [nilai] bila animasi dimatikan.
class AngkaBerjalan extends StatelessWidget {
  const AngkaBerjalan(
    this.nilai, {
    super.key,
    this.desimal = 0,
    this.format,
    this.style,
  });

  final num nilai;

  /// Jumlah angka di belakang koma selama berhitung dan pada format bawaan.
  final int desimal;

  /// Mengubah nilai yang sedang tampil menjadi teks, misalnya "3 dari 6
  /// lencana"; null = angka saja dengan koma desimal ("25,5"). Nilai yang
  /// diterima sudah dibulatkan ke [desimal].
  final String Function(num nilai)? format;

  /// null = gaya teks induk.
  final TextStyle? style;

  String _teks(num v) =>
      format?.call(v) ?? v.toStringAsFixed(desimal).replaceAll('.', ',');

  @override
  Widget build(BuildContext context) {
    final akhir = nilai.toDouble();
    final gaya = (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: akhir),
      duration: AppMotion.durasi(context, AppMotion.angka),
      curve: AppMotion.kurva,
      builder: (context, v, _) => Text(
        // Di akhir selalu nilai persis, tanpa sisa pembulatan.
        _teks(v == akhir ? nilai : _bulatkan(v)),
        semanticsLabel: _teks(nilai),
        style: gaya,
      ),
    );
  }

  num _bulatkan(double v) =>
      desimal == 0 ? v.round() : num.parse(v.toStringAsFixed(desimal));
}
