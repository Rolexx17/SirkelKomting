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
///
/// 9-J26: kanvasnya tepat sebesar isi lantainya ([LantaiDenah.batas]), dan
/// setiap tulisannya ([label]) terbaca tanpa diperbesar.
class DenahPainter extends CustomPainter {
  DenahPainter({
    required this.lantai,
    required this.tujuan,
    required this.scheme,
    required this.gayaTeks,
    required this.warnaPin,
    required this.warnaTitikPin,
    required this.skalaTeks,
    this.jatuhPin,
  }) : super(repaint: jatuhPin);

  final LantaiDenah lantai;

  /// Ruang tujuan sesi; null bila lokasi tidak ada di denah.
  final TujuanDenah? tujuan;
  final ColorScheme scheme;

  /// Gaya dasar label (keluarga huruf tema); ukuran diatur sesuai skala.
  final TextStyle gayaTeks;

  /// Skala teks pengguna, diikuti sejauh tulisannya masih muat.
  final TextScaler skalaTeks;

  /// 8-J3: pin ruang tujuan berwarna aksen logo (WarnaSirkel) agar paling
  /// menonjol di denah (Dasar: Von Restorff); titik di dalamnya onAksen.
  final Color warnaPin;
  final Color warnaTitikPin;

  /// 9-J7: ketinggian pin di atas ruangnya (satuan denah) selama pin jatuh;
  /// 0 atau null = sudah mendarat. Hanya denah yang digambar ulang saat
  /// nilainya berubah.
  final Animation<double>? jatuhPin;

  /// Satu satuan denah = sekian piksel di kanvas seukuran [size].
  double skala(Size size) => size.width / lantai.batas.width;

  /// Titik & kotak denah di kanvas seukuran [size].
  Offset titik(Offset o, Size size) => (o - lantai.batas.topLeft) * skala(size);
  Rect kotak(Rect k, Size size) =>
      Rect.fromPoints(titik(k.topLeft, size), titik(k.bottomRight, size));

  /// Rute di lantai ini (satuan denah); kosong bila tidak dilalui.
  List<Offset> get rute => switch (tujuan) {
    final t? => DenahData.rute(lantai.nomor, t),
    null => const [],
  };

  /// Nama ruang tujuan bila ruang itu ada di lantai ini; null bila tidak.
  String? get _ruangTujuan => switch (tujuan) {
    final t? when t.lantai == lantai.nomor => t.ruang,
    _ => null,
  };

  static double _garis(double s) => math.max(1.0, 0.3 * s);
  static double _tebalRute(double s) => math.max(2.0, 0.7 * s);
  static double _jariTitik(double s) => math.max(5.0, 1.6 * s);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final s = skala(size);
    Rect r(Rect k) => kotak(k, size);
    Offset p(Offset o) => titik(o, size);

    final ruangTujuan = _ruangTujuan;
    final garis = _garis(s);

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
    // Ruang tujuan digambar terakhir, jadi garis sorotannya utuh.
    final disorot = lantai.cari(ruangTujuan ?? '');
    for (final ruang in [
      ...lantai.ruang.where((r) => r != disorot),
      ?disorot,
    ]) {
      _gambarRuang(canvas, ruang, size, disorot: ruang == disorot);
    }

    // 3. Bukaan di dinding luar Lt. 1: pintu masuk & pintu samping.
    if (lantai.berpintuMasuk) {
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
    final rute = this.rute;
    if (rute.length > 1) {
      _gambarRute(canvas, [for (final o in rute) p(o)], s);
    }
    // Titik awal: "Kamu di sini" di pintu masuk Lt. 1; di lantai tujuan lain,
    // titik di pintu tangga (awal rute lantai itu).
    if (lantai.berpintuMasuk) {
      _gambarTitikAwal(canvas, p(DenahData.pintuMasuk), s, garis);
    } else if (rute.length > 1) {
      _gambarTitikAwal(canvas, p(rute.first), s, garis);
    }

    // 5. Tulisan.
    for (final tulisan in label(size)) {
      final pelukis = _pelukisTeks(tulisan.teks, tulisan.gaya)..layout();
      pelukis.paint(canvas, tulisan.kotak.topLeft);
      pelukis.dispose();
    }

    // 6. Pin di ruang tujuan.
    if (ruangTujuan != null) {
      final ruang = lantai.cari(ruangTujuan);
      if (ruang != null) _gambarPin(canvas, p(ruang.kotak.center), s);
    }
  }

  /// Warna isi & tulisan [ruang].
  (Color, Color) _warnaRuang(RuangDenah ruang, {required bool disorot}) =>
      disorot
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

  void _gambarRuang(
    Canvas canvas,
    RuangDenah ruang,
    Size size, {
    required bool disorot,
  }) {
    final s = skala(size);
    final garis = _garis(s);
    final kotak = this.kotak(ruang.kotak, size);
    final (isi, _) = _warnaRuang(ruang, disorot: disorot);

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
      for (final y in anakTangga(size)) {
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
      final o = titik(pintu, size);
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
  }

  /// 9-J26: letak (y) garis anak tangga: berjarak rata, berhenti di atas &
  /// bawah tulisannya sehingga tidak pernah mencoretnya.
  List<double> anakTangga(Size size) {
    final tangga = lantai.ruang
        .where((r) => r.jenis == JenisRuang.tangga)
        .firstOrNull;
    if (tangga == null) return const [];
    final s = skala(size);
    final kotak = this.kotak(tangga.kotak, size);
    final tulisan = label(size)
        .where((l) => l.nama == tangga.nama)
        .firstOrNull
        ?.kotak
        .inflate(_jarakRapat * s);
    return [
      for (var y = kotak.top + 2 * s; y < kotak.bottom - s; y += 2 * s)
        if (tulisan == null || y < tulisan.top || y > tulisan.bottom) y,
    ];
  }

  // ---- 9-J26: tulisan ----

  /// Ukuran huruf dasar (px): sekian satuan denah, tidak lebih kecil atau lebih
  /// besar dari batas ini. Yang tidak muat mengecil ([_susun]).
  static const _porsiHuruf = 3.0;
  static const hurufTerkecil = 10.0;
  static const hurufTerbesar = 14.0;

  /// Jarak tulisan ke dinding kiri & kanan ruangnya (satuan denah): lega bila
  /// muat, dan rapat bila hurufnya terpaksa mengecil.
  static const _jarakLega = 1.5;
  static const _jarakRapat = 0.5;

  Size? _ukuranLabel;
  List<LabelDenah> _label = const [];

  /// Semua tulisan di kanvas seukuran [size]: pecahan baris, letak, dan
  /// ukurannya. Dihitung sekali selama ukurannya sama, jadi pin yang jatuh
  /// tidak menghitungnya ulang di setiap frame.
  List<LabelDenah> label(Size size) {
    if (size == _ukuranLabel) return _label;
    _ukuranLabel = size;
    return _label = _hitungLabel(size);
  }

  List<LabelDenah> _hitungLabel(Size size) {
    final s = skala(size);
    final jalur = [for (final o in rute) titik(o, size)];
    return [
      for (final ruang in lantai.ruang)
        if (ruang.teks.isNotEmpty)
          _susun(
            ruang.nama,
            ruang.teks,
            _areaTulisan(ruang, size, jalur),
            s,
            warna: _warnaRuang(ruang, disorot: ruang.nama == _ruangTujuan).$2,
            tebal: ruang.nama == _ruangTujuan,
          ),
      if (lantai.berpintuMasuk)
        _susun(
          SirkelStrings.kamuDiSini,
          SirkelStrings.kamuDiSini,
          _areaPenanda(size),
          s,
          warna: scheme.tertiary,
          tebal: true,
          rataKiri: true,
        ),
    ];
  }

  /// Bagian [ruang] yang boleh ditulisi: separuh bawah ruang tujuan (atasnya
  /// untuk pin), dan sisi yang lebih lebar bila ada rute yang melewatinya.
  Rect _areaTulisan(RuangDenah ruang, Size size, List<Offset> jalur) {
    final k = kotak(ruang.kotak, size);
    if (ruang.nama == _ruangTujuan) {
      return Rect.fromLTRB(k.left, k.center.dy, k.right, k.bottom);
    }
    final setengah = _tebalRute(skala(size)) / 2;
    for (var i = 1; i < jalur.length; i++) {
      final a = jalur[i - 1], b = jalur[i];
      final tegak = (a.dx - b.dx).abs() < 0.01;
      final melewati =
          a.dx > k.left &&
          a.dx < k.right &&
          math.min(a.dy, b.dy) < k.center.dy &&
          math.max(a.dy, b.dy) > k.center.dy;
      if (!tegak || !melewati) continue;
      final kiri = Rect.fromLTRB(k.left, k.top, a.dx - setengah, k.bottom);
      final kanan = Rect.fromLTRB(a.dx + setengah, k.top, k.right, k.bottom);
      return kanan.width > kiri.width + 0.5 ? kanan : kiri;
    }
    return k;
  }

  /// Tempat "Kamu di sini": di bawah dinding, di kanan titiknya.
  Rect _areaPenanda(Size size) {
    final s = skala(size);
    final garis = _garis(s);
    final pita = kotak(DenahData.kotakPenanda, size);
    return Rect.fromLTRB(
      titik(DenahData.pintuMasuk, size).dx + _jariTitik(s) + garis * 2,
      pita.top + garis,
      pita.right,
      pita.bottom,
    );
  }

  /// Menyusun [isi] di dalam [area]: satu baris bila muat dengan lega, atau dua
  /// baris yang paling seimbang. Kata tidak pernah dipecah; bila tidak muat,
  /// hurufnya mengecil sampai muat.
  LabelDenah _susun(
    String nama,
    String isi,
    Rect area,
    double s, {
    required Color warna,
    bool tebal = false,
    bool rataKiri = false,
  }) {
    final gaya = gayaTeks.copyWith(
      fontSize: skalaTeks.scale(
        (_porsiHuruf * s).clamp(hurufTerkecil, hurufTerbesar),
      ),
      height: 1.15,
      letterSpacing: 0,
      color: warna,
      fontWeight: tebal ? FontWeight.w700 : FontWeight.w500,
    );
    Size ukur(String teks) {
      final pelukis = _pelukisTeks(teks, gaya)..layout();
      final ukuran = pelukis.size;
      pelukis.dispose();
      return ukuran;
    }

    // Pengecilan (maks 1) agar [ukuran] berjarak [jarak] dari dindingnya.
    double muat(Size ukuran, double jarak) => [
      1.0,
      math.max(1.0, area.width - jarak * 2 * s) / ukuran.width,
      math.max(1.0, area.height - _jarakRapat * 2 * s) / ukuran.height,
    ].reduce(math.min);

    var (teks, ukuran) = (isi, ukur(isi));
    if (muat(ukuran, _jarakLega) < 1) {
      final kata = isi.split(' ');
      (String, Size)? dua;
      for (var i = 1; i < kata.length; i++) {
        final pecahan = '${kata.take(i).join(' ')}\n${kata.skip(i).join(' ')}';
        final ukuranPecahan = ukur(pecahan);
        if (dua == null || ukuranPecahan.width < dua.$2.width) {
          dua = (pecahan, ukuranPecahan);
        }
      }
      if (dua != null &&
          (muat(dua.$2, _jarakLega) == 1 ||
              muat(dua.$2, _jarakRapat) > muat(ukuran, _jarakRapat))) {
        (teks, ukuran) = dua;
      }
    }
    final kecil = muat(ukuran, _jarakRapat);
    // Diukur lagi: lebar huruf tidak persis sebanding dengan ukurannya.
    final gayaAkhir = gaya.copyWith(fontSize: gaya.fontSize! * kecil);
    final pelukis = _pelukisTeks(teks, gayaAkhir)..layout();
    final akhir = pelukis.size;
    pelukis.dispose();
    return LabelDenah(
      nama: nama,
      teks: teks,
      gaya: gayaAkhir,
      area: area,
      kotak: rataKiri
          ? Rect.fromLTWH(
              area.left + _jarakRapat * s,
              area.center.dy - akhir.height / 2,
              akhir.width,
              akhir.height,
            )
          : Rect.fromCenter(
              center: area.center,
              width: akhir.width,
              height: akhir.height,
            ),
    );
  }

  static TextPainter _pelukisTeks(String teks, TextStyle gaya) => TextPainter(
    text: TextSpan(text: teks, style: gaya),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  );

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
      ..strokeWidth = _tebalRute(s);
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
    final jari = _jariTitik(s);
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
      lama.skalaTeks != skalaTeks ||
      lama.warnaPin != warnaPin ||
      lama.warnaTitikPin != warnaTitikPin ||
      lama.jatuhPin != jatuhPin;
}

/// 9-J26: satu tulisan di denah, dalam piksel kanvasnya.
@immutable
class LabelDenah {
  const LabelDenah({
    required this.nama,
    required this.teks,
    required this.gaya,
    required this.area,
    required this.kotak,
  });

  /// Nama ruangnya ([RuangDenah.nama]), atau penandanya.
  final String nama;

  /// Yang ditulis, dengan `\n` di antara barisnya.
  final String teks;
  final TextStyle gaya;

  /// Bagian ruang yang boleh ditulisi, dan kotak tulisannya di sana.
  final Rect area;
  final Rect kotak;
}
