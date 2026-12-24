import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/warna_sirkel.dart';

/// Logo Sirkel yang digambar dari kode (8-R1): cincin 3 ruas + titik tengah,
/// mengikuti bentuk assets/images/logo.png (ruas kanan atas indigo, ruas bawah
/// ungu muda, ruas kiri atas kuning, titik kuning).
///
/// Dasar: identitas dari logo — bentuk cincin ini menjadi motif progres di
/// seluruh aplikasi (CincinProgres), jadi logonya sendiri ikut digambar dengan
/// cara yang sama, tajam di semua ukuran dan mengikuti warna tema.
///
/// [animasi] true: ketiga ruas tergambar berurutan lalu titik muncul memantul
/// (total < 1 detik, sekali); langsung utuh bila animasi dimatikan.
class LogoSirkel extends StatefulWidget {
  const LogoSirkel({
    super.key,
    this.ukuran = 56,
    this.animasi = false,
    this.warnaRuas,
  });

  /// Diameter luar cincin (logical pixel).
  final double ukuran;
  final bool animasi;

  /// Warna 3 ruas searah jarum jam dari kanan atas: [indigo, ungu, kuning].
  /// null = warna logo di atas permukaan (primary, lembut, aksen). Untuk latar
  /// primary pakai [LogoSirkel.warnaDiAtasPrimary].
  final List<Color>? warnaRuas;

  /// Warna ruas di atas latar primary (panel identitas): indigo
  /// diganti primary terang (primaryContainer), ungu diganti lembutContainer.
  static List<Color> warnaDiAtasPrimary(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    return [scheme.primaryContainer, warna.lembutContainer, warna.aksen];
  }

  /// Urutan animasi (ms): ruas mulai setiap [_jedaRuas], masing-masing
  /// berdurasi [_durasiRuas], lalu titik muncul selama [_durasiTitik].
  static const _durasiRuas = 350, _jedaRuas = 150, _durasiTitik = 300;
  static const _awalTitik = _jedaRuas * 2 + _durasiRuas;
  static const _total = _awalTitik + _durasiTitik;

  /// 9-R25: saat (ms) setiap ruas mulai tergambar, untuk suara Splash.
  static const mulaiRuas = [0, _jedaRuas, _jedaRuas * 2];

  @override
  State<LogoSirkel> createState() => _LogoSirkelState();
}

class _LogoSirkelState extends State<LogoSirkel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: LogoSirkel._total),
  );
  bool _dimulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dimulai) return;
    _dimulai = true;
    final durasi = AppMotion.durasi(
      context,
      const Duration(milliseconds: LogoSirkel._total),
    );
    if (!widget.animasi || durasi == Duration.zero) {
      _kontrol.value = 1;
    } else {
      _kontrol.forward();
    }
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  /// Progres 0–1 bagian animasi yang dimulai pada [awalMs] selama [lamaMs].
  double _bagian(int awalMs, int lamaMs, Curve kurva) {
    final t = ((_kontrol.value * LogoSirkel._total - awalMs) / lamaMs).clamp(
      0.0,
      1.0,
    );
    return kurva.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final ruas =
        widget.warnaRuas ?? [scheme.primary, warna.lembut, warna.aksen];

    return Semantics(
      image: true,
      label: AppStrings.logoSirkel,
      child: SizedBox.square(
        dimension: widget.ukuran,
        child: AnimatedBuilder(
          animation: _kontrol,
          builder: (context, _) => CustomPaint(
            painter: PelukisLogoSirkel(
              warnaRuas: ruas,
              warnaTitik: warna.aksen,
              progresRuas: [
                for (var i = 0; i < 3; i++)
                  _bagian(
                    LogoSirkel._jedaRuas * i,
                    LogoSirkel._durasiRuas,
                    AppMotion.kurva,
                  ),
              ],
              skalaTitik: _bagian(
                LogoSirkel._awalTitik,
                LogoSirkel._durasiTitik,
                AppMotion.kurvaPegas,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Painter logo Sirkel. Perbandingan diambil dari logo.png (dinormalkan ke
/// diameter luar cincin): tebal ruas 18%, jari-jari titik 10,7%; tiap ruas
/// menyapu ±94° dengan celah ±26°, ruas pertama mulai −77° (sedikit kanan
/// dari arah jam 12).
class PelukisLogoSirkel extends CustomPainter {
  PelukisLogoSirkel({
    required this.warnaRuas,
    required this.warnaTitik,
    this.progresRuas = const [1, 1, 1],
    this.skalaTitik = 1,
  });

  final List<Color> warnaRuas;
  final Color warnaTitik;

  /// Progres gambar setiap ruas (0–1).
  final List<double> progresRuas;

  /// Skala titik tengah (0 = belum tampil; bisa sedikit > 1 saat memantul).
  final double skalaTitik;

  /// Geometrinya juga dipakai maskot (PelukisMaskot, 9-R14).
  static const rasioTebal = 0.18, rasioTitik = 0.107;
  static const _derajat = math.pi / 180;
  static const awalRuas = -77 * _derajat;
  static const sapuanRuas = 94 * _derajat;
  static const langkahRuas = 120 * _derajat;

  @override
  void paint(Canvas canvas, Size size) {
    final d = math.min(size.width, size.height);
    final pusat = size.center(Offset.zero);
    final tebal = d * rasioTebal;
    final r = (d - tebal) / 2;
    final kotak = Rect.fromCircle(center: pusat, radius: r);

    for (var i = 0; i < 3; i++) {
      final p = i < progresRuas.length ? progresRuas[i] : 1.0;
      if (p <= 0) continue;
      canvas.drawArc(
        kotak,
        awalRuas + langkahRuas * i,
        sapuanRuas * p,
        false,
        Paint()
          ..color = warnaRuas[i % warnaRuas.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = tebal
          ..strokeCap = StrokeCap.round,
      );
    }
    if (skalaTitik > 0) {
      canvas.drawCircle(
        pusat,
        d * rasioTitik * skalaTitik,
        Paint()..color = warnaTitik,
      );
    }
  }

  @override
  bool shouldRepaint(PelukisLogoSirkel oldDelegate) =>
      oldDelegate.skalaTitik != skalaTitik ||
      oldDelegate.warnaTitik != warnaTitik ||
      !listEquals(oldDelegate.progresRuas, progresRuas) ||
      !listEquals(oldDelegate.warnaRuas, warnaRuas);
}
