import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'denah_data.dart';
import 'sirkel_strings.dart';

/// P5/P6: CustomPainter denah satu lantai Gedung Utama. Menggambar dinding,
/// koridor, ruang berlabel, pintu, ruang tujuan (primary + pin aksen), titik
/// "Kamu di sini" di pintu masuk, dan rute putus-putus. Semua warna diambil dari
/// [scheme] sehingga denah rapi di tema terang maupun gelap.
class DenahPainter extends CustomPainter {
  DenahPainter({
    required this.lantai,
    required this.tujuan,
    required this.scheme,
    required this.gayaTeks,
    required this.warnaPin,
    required this.warnaTitikPin,
    this.jatuhPin,
  }) : super(repaint: jatuhPin);

  final LantaiDenah lantai;

  /// Ruang tujuan sesi; null bila lokasi tidak ada di denah.
  final TujuanDenah? tujuan;
  final ColorScheme scheme;

  /// Gaya dasar label (keluarga huruf tema); ukuran diatur sesuai skala.
  final TextStyle gayaTeks;

  /// 8-J3: pin ruang tujuan berwarna aksen logo (WarnaSirkel) agar paling
  /// menonjol di denah (Dasar: Von Restorff); titik di dalamnya onAksen.
  final Color warnaPin;
  final Color warnaTitikPin;

  /// 9-J7: ketinggian pin di atas ruangnya (satuan denah) selama pin jatuh;
  /// 0 atau null = sudah mendarat. Hanya denah yang digambar ulang saat
  /// nilainya berubah.
  final Animation<double>? jatuhPin;

  @override
  void paint(Canvas canvas, Size size) {
    // Satu satuan denah = s piksel.
    final s = size.width / DenahData.lebar;
    Rect r(Rect k) =>
        Rect.fromLTRB(k.left * s, k.top * s, k.right * s, k.bottom * s);
    Offset p(Offset o) => o * s;

    final t = tujuan;
    // Nama ruang tujuan bila ruang itu ada di lantai ini; null bila tidak.
    final ruangTujuan = t != null && t.lantai == lantai.nomor ? t.ruang : null;
    final garis = math.max(1.0, 0.3 * s);

    // 1. Lantai bangunan = warna koridor; dinding luar tebal.
    final bangunan = RRect.fromRectAndRadius(
      r(DenahData.bangunan),
      Radius.circular(1.5 * s),
    );
    canvas.drawRRect(bangunan, Paint()..color = scheme.surfaceContainerHighest);
    canvas.drawRRect(
      bangunan,
      Paint()
        ..color = scheme.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = garis * 2,
    );

    // 2. Ruang-ruang.
    for (final ruang in lantai.ruang) {
      final disorot = ruang.nama == ruangTujuan;
      _gambarRuang(canvas, ruang, r(ruang.kotak), s, garis, disorot);
    }

    // 3. Bukaan di dinding luar Lt. 1: pintu masuk & pintu samping.
    if (lantai.nomor == 1) {
      final bukaan = Paint()
        ..color = scheme.surfaceContainerHighest
        ..strokeWidth = garis * 3;
      canvas.drawLine(
        p(DenahData.pintuMasuk.translate(-2.5, 0)),
        p(DenahData.pintuMasuk.translate(2.5, 0)),
        bukaan,
      );
      canvas.drawLine(
        p(DenahData.pintuSamping.translate(0, -2.5)),
        p(DenahData.pintuSamping.translate(0, 2.5)),
        bukaan,
      );
    }

    // 4. Rute putus-putus dari pintu masuk/tangga ke ruang tujuan.
    final rute = t == null ? const <Offset>[] : DenahData.rute(lantai.nomor, t);
    if (rute.length > 1) {
      _gambarRute(canvas, [for (final o in rute) p(o)], s);
    }
    // Titik awal: "Kamu di sini" di pintu masuk Lt. 1; di lantai tujuan lain,
    // titik di pintu tangga (awal rute lantai itu).
    if (lantai.nomor == 1) {
      _gambarTitikAwal(canvas, p(DenahData.pintuMasuk), s, garis);
      _teks(
        canvas,
        SirkelStrings.kamuDiSini,
        Rect.fromLTWH(
          (DenahData.pintuMasuk.dx + 2.5) * s,
          (DenahData.bangunan.bottom + 0.6) * s,
          30 * s,
          5 * s,
        ),
        s,
        warna: scheme.tertiary,
        tebal: true,
        rataKiri: true,
      );
    } else if (rute.length > 1) {
      _gambarTitikAwal(canvas, p(rute.first), s, garis);
    }

    // 5. Pin di ruang tujuan.
    if (ruangTujuan != null) {
      final ruang = lantai.cari(ruangTujuan);
      if (ruang != null) _gambarPin(canvas, p(ruang.kotak.center), s);
    }
  }

  void _gambarRuang(
    Canvas canvas,
    RuangDenah ruang,
    Rect kotak,
    double s,
    double garis,
    bool disorot,
  ) {
    final (isi, teks) = disorot
        ? (scheme.primaryContainer, scheme.onPrimaryContainer)
        : switch (ruang.jenis) {
            JenisRuang.ruang => (scheme.surfaceContainerLow, scheme.onSurface),
            JenisRuang.toilet || JenisRuang.lift || JenisRuang.tangga => (
              scheme.secondaryContainer,
              scheme.onSecondaryContainer,
            ),
            JenisRuang.luar => (
              scheme.tertiaryContainer,
              scheme.onTertiaryContainer,
            ),
            JenisRuang.terbuka => (
              scheme.surfaceContainerHighest,
              scheme.onSurfaceVariant,
            ),
          };

    final luar = ruang.jenis == JenisRuang.luar;
    final bentuk = RRect.fromRectAndRadius(
      kotak,
      Radius.circular((luar ? 3 : 0.6) * s),
    );
    if (ruang.jenis != JenisRuang.terbuka) {
      canvas.drawRRect(bentuk, Paint()..color = isi);
      canvas.drawRRect(
        bentuk,
        Paint()
          ..color = disorot ? scheme.primary : scheme.outlineVariant
          ..style = PaintingStyle.stroke
          ..strokeWidth = disorot ? garis * 2.5 : garis,
      );
    }

    // Area terbuka tanpa label (void di atas lobi): arsir diagonal tipis.
    if (ruang.jenis == JenisRuang.terbuka && ruang.teks.isEmpty) {
      final arsir = Paint()
        ..color = scheme.outlineVariant
        ..strokeWidth = garis;
      canvas.save();
      canvas.clipRect(kotak);
      for (var x = kotak.left - kotak.height; x < kotak.right; x += 2.5 * s) {
        canvas.drawLine(
          Offset(x, kotak.bottom),
          Offset(x + kotak.height, kotak.top),
          arsir,
        );
      }
      canvas.restore();
    }

    // Tangga: garis anak tangga tipis agar mudah dikenali.
    if (ruang.jenis == JenisRuang.tangga) {
      final anak = Paint()
        ..color = scheme.onSecondaryContainer.withValues(alpha: 0.25)
        ..strokeWidth = garis;
      for (var y = kotak.top + 2 * s; y < kotak.bottom - s; y += 2 * s) {
        canvas.drawLine(
          Offset(kotak.left + s, y),
          Offset(kotak.right - s, y),
          anak,
        );
      }
    }

    // Pintu: celah berwarna koridor di dinding ruang.
    final pintu = ruang.pintu;
    if (pintu != null && !luar) {
      final o = pintu * s;
      final mendatar =
          (pintu.dy - ruang.kotak.top).abs() < 0.01 ||
          (pintu.dy - ruang.kotak.bottom).abs() < 0.01;
      final celah = Paint()
        ..color = disorot ? scheme.primary : scheme.surfaceContainerHighest
        ..strokeWidth = garis * 2.5;
      canvas.drawLine(
        mendatar ? o.translate(-2 * s, 0) : o.translate(0, -2 * s),
        mendatar ? o.translate(2 * s, 0) : o.translate(0, 2 * s),
        celah,
      );
    }

    // Label: ruang tujuan diberi ruang di atas untuk pin.
    if (ruang.teks.isNotEmpty) {
      final area = disorot
          ? Rect.fromLTRB(
              kotak.left,
              kotak.center.dy,
              kotak.right,
              kotak.bottom,
            )
          : kotak;
      _teks(canvas, ruang.teks, area, s, warna: teks, tebal: disorot);
    }
  }

  /// Teks di tengah [area] (atau rata kiri), maksimal 2 baris, ukuran ikut skala.
  void _teks(
    Canvas canvas,
    String isi,
    Rect area,
    double s, {
    required Color warna,
    bool tebal = false,
    bool rataKiri = false,
  }) {
    final ukuran = (2.4 * s).clamp(8.0, 14.0);
    final painter = TextPainter(
      text: TextSpan(
        text: isi,
        style: gayaTeks.copyWith(
          fontSize: ukuran,
          height: 1.15,
          color: warna,
          fontWeight: tebal ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      textAlign: rataKiri ? TextAlign.left : TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: math.max(0, area.width - s));
    final posisi = rataKiri
        ? Offset(area.left, area.center.dy - painter.height / 2)
        : area.center - Offset(painter.width / 2, painter.height / 2);
    painter.paint(canvas, posisi);
    painter.dispose();
  }

  /// Garis rute putus-putus berwarna primary.
  void _gambarRute(Canvas canvas, List<Offset> titik, double s) {
    final jalur = Path()..moveTo(titik.first.dx, titik.first.dy);
    for (final o in titik.skip(1)) {
      jalur.lineTo(o.dx, o.dy);
    }
    final cat = Paint()
      ..color = scheme.primary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(2.0, 0.7 * s);
    final panjangGaris = 2.0 * s, jeda = 1.4 * s;
    for (final ui.PathMetric bagian in jalur.computeMetrics()) {
      var jarak = 0.0;
      while (jarak < bagian.length) {
        final akhir = math.min(jarak + panjangGaris, bagian.length);
        canvas.drawPath(bagian.extractPath(jarak, akhir), cat);
        jarak = akhir + jeda;
      }
    }
  }

  /// Titik awal rute (lingkaran tertiary bercincin).
  void _gambarTitikAwal(Canvas canvas, Offset o, double s, double garis) {
    final jari = math.max(5.0, 1.6 * s);
    canvas.drawCircle(o, jari + garis * 2, Paint()..color = scheme.surface);
    canvas.drawCircle(o, jari, Paint()..color = scheme.tertiary);
  }

  /// Pin lokasi (tetes) di atas [ujung]; ujung runcing tepat di [ujung].
  ///
  /// 9-J7: selama jatuh pin digambar lebih tinggi dan memudar masuk. Nilai
  /// negatif (pegas melewati titik diam) dipantulkan ke atas, seperti benda
  /// yang memantul di lantai.
  void _gambarPin(Canvas canvas, Offset tujuanPin, double s) {
    final tinggi = (jatuhPin?.value ?? 0).abs();
    final ujung = tujuanPin.translate(0, -tinggi * s);
    final alfa =
        ((AppMotion.tinggiJatuhPin - tinggi) /
                (AppMotion.tinggiJatuhPin * _porsiPudarPin))
            .clamp(0.0, 1.0);
    final jari = math.max(6.0, 2.2 * s);
    final pusat = ujung.translate(0, -jari * 1.6);
    final bentuk = Path()
      ..moveTo(ujung.dx, ujung.dy)
      ..lineTo(pusat.dx - jari * 0.8, pusat.dy + jari * 0.6)
      ..arcToPoint(
        Offset(pusat.dx + jari * 0.8, pusat.dy + jari * 0.6),
        radius: Radius.circular(jari),
        largeArc: true,
      )
      ..close();
    canvas.drawPath(bentuk, Paint()..color = warnaPin.withValues(alpha: alfa));
    canvas.drawCircle(
      pusat,
      jari * 0.4,
      Paint()..color = warnaTitikPin.withValues(alpha: alfa),
    );
  }

  /// Pin sudah terlihat penuh setelah menempuh porsi jatuh ini.
  static const _porsiPudarPin = 0.3;

  @override
  bool shouldRepaint(DenahPainter lama) =>
      lama.lantai != lantai ||
      lama.tujuan != tujuan ||
      lama.scheme != scheme ||
      lama.gayaTeks != gayaTeks ||
      lama.warnaPin != warnaPin ||
      lama.warnaTitikPin != warnaTitikPin ||
      lama.jatuhPin != jatuhPin;
}
