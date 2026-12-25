import 'dart:math' as math;
import 'dart:ui' show PathMetric, lerpDouble;

import 'package:flutter/material.dart';

import 'gerak_pesan.dart';
import 'maskot_sirkel.dart';

/// 9-R19: ketiga ruas cincin maskot yang menjadi bingkai kapsul pesannya.
///
/// Cincinnya terlepas dari wajah, melebar menjadi lingkaran kapsul, lalu
/// memanjang mengikuti tepinya. Peralihannya dihitung (pusat, ukuran, sudut,
/// tebal), bukan pudar silang, jadi tidak pernah ada dua cincin: maskotnya
/// berhenti menggambar cincinnya sendiri begitu yang ini mulai
/// ([MaskotSirkel.lepas]).
///
/// Hanya hiasan: tidak dibacakan, tidak menerima sentuhan, dan bukan satu-satunya
/// penanda jenis pesan (raut, teks, dan ikonnya juga berbeda).
///
/// Dasar: Apple HIG — kontinuitas ruang: bentuk yang sama berubah wujud, jadi
/// pengguna tahu pesannya milik maskot itu.
class BingkaiMaskot extends StatelessWidget {
  const BingkaiMaskot({super.key, required this.gerak});

  final GerakPesan gerak;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: CustomPaint(
        painter: PelukisBingkai(
          gerak: gerak,
          warnaRuas: MaskotSirkel.warnaBawaan(context),
        ),
      ),
    ),
  );
}

/// Bentuk bingkainya pada satu saat: satu [garis] kapsul dan tiga [ruas]-nya.
@immutable
class SusunanBingkai {
  const SusunanBingkai._({
    required this.garis,
    required this.ruas,
    required this.tebal,
  });

  /// Pada [maju] 0 tepat menutupi cincin maskot yang berpusat di [maskot] dan
  /// berdiameter [sisi], pada 1 menempel di dalam tepi [kapsul]. [putar] dalam
  /// radian; [tekan] 0–1 menebalkannya.
  factory SusunanBingkai.dari({
    required Rect kapsul,
    required Offset maskot,
    required double maju,
    double sisi = LetakPesan.maskot,
    double putar = 0,
    double tekan = 0,
  }) {
    final cincin = sisi * (1 - PelukisMaskot.rasioTebal);
    final tepi = kapsul.deflate(jarakTepi);
    final kotak = Rect.fromCenter(
      center: Offset.lerp(maskot, kapsul.center, maju)!,
      width: math.max(1, lerpDouble(cincin, tepi.width, maju)!),
      height: math.max(1, lerpDouble(cincin, tepi.height, maju)!),
    );
    final sudutKapsul =
        math.min(kapsul.shortestSide / 2, LetakPesan.sudut) - jarakTepi;
    final sudut = math.min(
      kotak.shortestSide / 2,
      math.max(0.0, lerpDouble(cincin / 2, sudutKapsul, maju)!),
    );
    final garis = _kapsul(kotak, sudut);
    final ukur = garis.computeMetrics().first;
    final keliling = ukur.length;
    // Setengah panjang ruas, terhadap kelilingnya. Ujungnya membulat, jadi
    // celahnya dihitung dari ujung bulatan itu.
    final setengah = lerpDouble(
      _setengahCincin,
      math.max(0.0, 1 / 6 - (celah + tebalDiam) / (2 * keliling)),
      maju,
    )!;
    return SusunanBingkai._(
      garis: garis,
      tebal: lerpDouble(
        sisi * PelukisMaskot.rasioTebal,
        tebalDiam + math.max(0, tekan),
        maju,
      )!,
      ruas: [
        for (var i = 0; i < 3; i++)
          _potong(
            ukur,
            (_tengahPertama + i / 3 + putar / (2 * math.pi) - setengah) *
                keliling,
            2 * setengah * keliling,
          ),
      ],
    );
  }

  final Path garis;

  /// Urutannya sama dengan warna ruas logo; yang pertama di kanan atas.
  final List<Path> ruas;
  final double tebal;

  /// Tebal bingkai yang diam, jarak tengah garisnya dari tepi kapsul, dan celah
  /// di antara dua ruas (px).
  static const tebalDiam = 3.2;
  static const jarakTepi = 1.75;
  static const celah = 12.0;

  /// Tengah ruas pertama & setengah panjang setiap ruas cincin (terhadap satu
  /// putaran, dari tengah atas): sama dengan geometri logonya.
  static const _tengahPertama = 60 / 360;
  static const _setengahCincin = 47 / 360;

  /// Kapsul dari tengah atas, searah jarum jam.
  static Path _kapsul(Rect k, double r) {
    final sudut = Radius.circular(r);
    return Path()
      ..moveTo(k.center.dx, k.top)
      ..lineTo(k.right - r, k.top)
      ..arcToPoint(Offset(k.right, k.top + r), radius: sudut)
      ..lineTo(k.right, k.bottom - r)
      ..arcToPoint(Offset(k.right - r, k.bottom), radius: sudut)
      ..lineTo(k.left + r, k.bottom)
      ..arcToPoint(Offset(k.left, k.bottom - r), radius: sudut)
      ..lineTo(k.left, k.top + r)
      ..arcToPoint(Offset(k.left + r, k.top), radius: sudut)
      ..close();
  }

  /// Potongan sepanjang [panjang] mulai dari [awal], juga bila melewati titik
  /// mulainya garis.
  static Path _potong(PathMetric ukur, double awal, double panjang) {
    final mulai = awal % ukur.length;
    final lewat = mulai + panjang - ukur.length;
    if (lewat <= 0) return ukur.extractPath(mulai, mulai + panjang);
    return ukur.extractPath(mulai, ukur.length)
      ..addPath(ukur.extractPath(0, lewat), Offset.zero);
  }
}

/// Digambar ulang hanya selama ada yang bergerak atau kapsulnya disusun ulang.
class PelukisBingkai extends CustomPainter {
  PelukisBingkai({required this.gerak, required this.warnaRuas})
    : super(repaint: Listenable.merge([gerak.semua, gerak.bentuk]));

  final GerakPesan gerak;
  final List<Color> warnaRuas;

  /// null selama cincinnya masih di maskotnya.
  SusunanBingkai? get susunan {
    final maju = gerak.tahap.bingkai;
    if (maju <= 0) return null;
    final bentuk = gerak.bentuk.value;
    return SusunanBingkai.dari(
      kapsul: bentuk.kapsul,
      maskot: bentuk.maskot,
      maju: maju,
      sisi: bentuk.sisi,
      putar: gerak.putar,
      tekan: gerak.tekan.value,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final susunan = this.susunan;
    if (susunan == null) return;
    for (final (i, ruas) in susunan.ruas.indexed) {
      canvas.drawPath(
        ruas,
        Paint()
          ..color = warnaRuas[i % warnaRuas.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = susunan.tebal
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(PelukisBingkai lama) =>
      lama.gerak != gerak || lama.warnaRuas != warnaRuas;
}
