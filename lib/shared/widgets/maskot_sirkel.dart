import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/theme/warna_sirkel.dart';
import 'gerak_diam.dart';
import 'logo_sirkel.dart';

/// 9-R14: raut maskot.
enum RautMaskot {
  /// Mata bulat, senyum kecil.
  diam,

  /// Mata melengkung, senyum lebar; cincinnya berputar sekali.
  senang,

  /// Mata bulat, senyum lebar; cincinnya membal.
  kabar,

  /// Mata terpejam.
  tidur,
}

/// 9-R14: bentuk wajah pada satu saat, sehingga raut berpindah halus.
@immutable
class BentukRaut {
  const BentukRaut({this.lengkung = 0, this.pejam = 0, this.senyum = 0});

  factory BentukRaut.untuk(RautMaskot raut) => switch (raut) {
    RautMaskot.diam => const BentukRaut(senyum: 0.3),
    RautMaskot.senang => const BentukRaut(lengkung: 1, senyum: 1),
    RautMaskot.kabar => const BentukRaut(senyum: 1),
    RautMaskot.tidur => const BentukRaut(pejam: 1, senyum: 0.15),
  };

  /// Bentuk di antara [a] dan [b] pada [t] (0–1).
  factory BentukRaut.antara(BentukRaut a, BentukRaut b, double t) => BentukRaut(
    lengkung: lerpDouble(a.lengkung, b.lengkung, t)!,
    pejam: lerpDouble(a.pejam, b.pejam, t)!,
    senyum: lerpDouble(a.senyum, b.senyum, t)!,
  );

  /// 1 = mata melengkung ke atas (senang).
  final double lengkung;

  /// 1 = mata terpejam.
  final double pejam;

  /// 0 = senyum pendek, 1 = senyum lebar.
  final double senyum;

  @override
  bool operator ==(Object other) =>
      other is BentukRaut &&
      other.lengkung == lengkung &&
      other.pejam == pejam &&
      other.senyum == senyum;

  @override
  int get hashCode => Object.hash(lengkung, pejam, senyum);
}

/// 9-R14: maskot Sirkel, yaitu cincin logo (geometri [PelukisLogoSirkel],
/// ruasnya lebih tipis) dengan wajah di tempat titik tengahnya. Digambar dari
/// kode, jadi tajam di semua ukuran dan mengikuti warna tema.
class PelukisMaskot extends CustomPainter {
  const PelukisMaskot({
    required this.warnaRuas,
    required this.warnaTitik,
    required this.warnaAlas,
    required this.warnaWajah,
    this.wujud = 1,
    this.alas = 1,
    this.raut = const BentukRaut(senyum: 0.3),
    this.lirik = Offset.zero,
    this.putar = 0,
    this.skalaCincin = 1,
  });

  /// Warna 3 ruas, urutannya sama dengan [LogoSirkel.warnaRuas].
  final List<Color> warnaRuas;

  /// Warna titik logo; berubah menjadi [warnaWajah] sesuai [wujud].
  final Color warnaTitik;
  final Color warnaAlas;
  final Color warnaWajah;

  /// 0 = persis logo (satu titik di tengah), 1 = maskot (dua mata + senyum).
  final double wujud;

  /// 0 = alas wajah hanya di dalam cincin (Splash), 1 = sampai tepi luar
  /// cincin, sehingga isi layar tidak mengintip lewat celah ruasnya.
  final double alas;
  final BentukRaut raut;

  /// Arah lirikan (panjang paling jauh 1).
  final Offset lirik;

  /// Putaran cincin (radian) & skalanya; wajahnya tetap tegak.
  final double putar;
  final double skalaCincin;

  static const rasioTebal = 0.14;
  static const _rasioMata = 0.055;
  static const _jarakMata = 0.125;
  static const _tebalGaris = 0.036;

  /// Geseran pupil terjauh terhadap diameter: ≤ 2 px pada ukuran 44.
  static const rasioLirik = 0.045;

  @override
  void paint(Canvas canvas, Size size) {
    final d = math.min(size.width, size.height);
    if (d <= 0) return;
    final w = wujud.clamp(0.0, 1.0);
    final pusat = size.center(Offset.zero);
    final tebal = d * lerpDouble(PelukisLogoSirkel.rasioTebal, rasioTebal, w)!;

    if (w > 0) {
      canvas.drawCircle(
        pusat,
        lerpDouble(d / 2 - tebal, d / 2 - 0.5, alas.clamp(0.0, 1.0))!,
        Paint()..color = warnaAlas.withValues(alpha: warnaAlas.a * w),
      );
    }

    canvas
      ..save()
      ..translate(pusat.dx, pusat.dy)
      ..rotate(putar)
      ..scale(skalaCincin);
    final kotak = Rect.fromCircle(center: Offset.zero, radius: (d - tebal) / 2);
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
        kotak,
        PelukisLogoSirkel.awalRuas + PelukisLogoSirkel.langkahRuas * i,
        PelukisLogoSirkel.sapuanRuas,
        false,
        Paint()
          ..color = warnaRuas[i % warnaRuas.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = tebal
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
    _lukisWajah(canvas, pusat, d, w);
  }

  void _lukisWajah(Canvas canvas, Offset pusat, double d, double w) {
    final warna = Color.lerp(warnaTitik, warnaWajah, w)!;
    final isi = Paint()..color = warna;
    final garis = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = d * _tebalGaris
      ..strokeCap = StrokeCap.round;
    final geser = lirik * (d * rasioLirik * w);
    final jari = d * lerpDouble(PelukisLogoSirkel.rasioTitik, _rasioMata, w)!;

    // Dua mata berangkat dari titik logo yang sama lalu berpisah.
    final tutup = math.max(raut.pejam, math.min(1.0, raut.lengkung * 2));
    for (final sisi in const [-1.0, 1.0]) {
      final mata =
          pusat + Offset(sisi * d * _jarakMata * w, -d * 0.04 * w) + geser;
      if (tutup < 0.85) {
        canvas.drawOval(
          Rect.fromCenter(
            center: mata,
            width: jari * 2,
            height: jari * 2 * (1 - tutup),
          ),
          isi,
        );
      }
      if (tutup > 0.5) {
        // Senang melengkung ke atas, terpejam melengkung ke bawah.
        final lekuk = raut.lengkung > 0
            ? -jari * 3 * raut.lengkung
            : jari * 1.4 * raut.pejam;
        final dasar = mata.translate(0, -lekuk / 4);
        canvas.drawPath(
          Path()
            ..moveTo(dasar.dx - jari * 1.5, dasar.dy)
            ..quadraticBezierTo(
              dasar.dx,
              dasar.dy + lekuk,
              dasar.dx + jari * 1.5,
              dasar.dy,
            ),
          garis,
        );
      }
    }

    // Senyumnya muncul setelah kedua mata berpisah.
    final muncul = ((w - 0.5) * 2).clamp(0.0, 1.0);
    if (muncul == 0) return;
    final lebar = d * lerpDouble(0.055, 0.115, raut.senyum)! * muncul;
    final dalam = d * lerpDouble(0.03, 0.09, raut.senyum)! * muncul;
    final senyum = pusat + Offset(0, d * 0.095) + geser * 0.5;
    canvas.drawPath(
      Path()
        ..moveTo(senyum.dx - lebar, senyum.dy)
        ..quadraticBezierTo(
          senyum.dx,
          senyum.dy + dalam * 2,
          senyum.dx + lebar,
          senyum.dy,
        ),
      garis,
    );
  }

  @override
  bool shouldRepaint(PelukisMaskot lama) =>
      lama.wujud != wujud ||
      lama.alas != alas ||
      lama.raut != raut ||
      lama.lirik != lirik ||
      lama.putar != putar ||
      lama.skalaCincin != skalaCincin ||
      lama.warnaTitik != warnaTitik ||
      lama.warnaAlas != warnaAlas ||
      lama.warnaWajah != warnaWajah ||
      !listEquals(lama.warnaRuas, warnaRuas);
}

/// 9-R14: maskot Sirkel yang hidup: rautnya berpindah halus, dan selama [hidup]
/// ia berkedip sekali setiap 4–6 detik serta melirik ke sentuhan terakhir.
/// Mengisi ukuran yang diberikan induknya (bawaan [ukuran]).
///
/// Kedipannya dari Timer sekali-jalan, bukan ticker yang berjalan terus. Setelah
/// [AppMotion.batasDiam] tanpa sentuhan ia TIDUR: tidak ada Timer kedip dan tidak
/// ada frame yang digambar sampai layar disentuh. Semua itu juga mati (raut dan
/// pesannya tetap berjalan) bila [GerakDiam.diizinkan] false (test), gerak
/// dikurangi, pembaca layar aktif, atau aplikasi tidak di depan.
///
/// Dasar: Apple HIG Motion — gerak latar halus & jarang; rasa terhubung
/// (Self-Determination Theory): kabar datang dari satu teman yang dikenali.
class MaskotSirkel extends StatefulWidget {
  const MaskotSirkel({
    super.key,
    this.raut = RautMaskot.diam,
    this.lirik = Offset.zero,
    this.hidup = false,
    this.wujud = 1,
    this.alas = 1,
    this.warnaRuas,
  });

  final RautMaskot raut;

  /// Arah lirikan tetap (ke arah pesannya); Offset.zero = ke sentuhan terakhir.
  final Offset lirik;

  /// true = boleh berkedip, melirik, dan tidur.
  final bool hidup;

  /// Lihat [PelukisMaskot.wujud] & [PelukisMaskot.alas] (terbang dari Splash).
  final double wujud;
  final double alas;

  /// null = warna logo di atas permukaan (primary, lembut, aksen).
  final List<Color>? warnaRuas;

  static const ukuran = 44.0;

  /// Warna ruas maskot di atas permukaan.
  static List<Color> warnaBawaan(BuildContext context) => [
    Theme.of(context).colorScheme.primary,
    context.warna.lembut,
    context.warna.aksen,
  ];

  @override
  State<MaskotSirkel> createState() => MaskotSirkelState();
}

/// Publik agar test bisa memeriksa [rautKini].
class MaskotSirkelState extends State<MaskotSirkel>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _gerakRaut;
  late final AnimationController _gerakLirik;
  late final AnimationController _gerakCincin;
  late final AnimationController _kedip;

  late BentukRaut _dari = BentukRaut.untuk(widget.raut);
  late BentukRaut _ke = _dari;
  late Offset _lirikDari = widget.lirik;
  late Offset _lirikKe = widget.lirik;

  /// Arah sentuhan terakhir dari maskot (vektor satuan).
  Offset _sentuhan = Offset.zero;

  /// true = cincin berputar (senang), false = membal (kabar).
  bool _berputar = false;

  Timer? _tungguKedip;
  Timer? _tungguTidur;
  int _giliranKedip = 0;
  bool _hidup = false;
  bool _tidur = false;
  bool _depan = true;
  bool _sentuhanTerpasang = false;

  /// Raut yang sedang dituju, termasuk tidur.
  RautMaskot get rautKini =>
      _tidur && widget.raut == RautMaskot.diam ? RautMaskot.tidur : widget.raut;

  @override
  void initState() {
    super.initState();
    _gerakRaut = AnimationController(vsync: this, value: 1);
    _gerakLirik = AnimationController(vsync: this, value: 1);
    _gerakCincin = AnimationController(
      vsync: this,
      duration: AppMotion.sukses,
      value: 1,
    );
    _kedip = AnimationController(vsync: this, duration: AppMotion.kedip);
    final keadaan = WidgetsBinding.instance.lifecycleState;
    _depan = keadaan == null || keadaan == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aturHidup();
  }

  @override
  void didUpdateWidget(MaskotSirkel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _aturHidup();
    if (oldWidget.raut != widget.raut) {
      _aturRaut();
      if (_gerakBoleh &&
          (widget.raut == RautMaskot.senang ||
              widget.raut == RautMaskot.kabar)) {
        _berputar = widget.raut == RautMaskot.senang;
        _gerakCincin.forward(from: 0);
      }
    }
    if (oldWidget.lirik != widget.lirik) _aturLirik();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _depan = state == AppLifecycleState.resumed;
    if (mounted) _aturHidup();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lepasSentuhan();
    _tungguKedip?.cancel();
    _tungguTidur?.cancel();
    _gerakRaut.dispose();
    _gerakLirik.dispose();
    _gerakCincin.dispose();
    _kedip.dispose();
    super.dispose();
  }

  bool get _gerakBoleh =>
      AppMotion.durasi(context, AppMotion.sedang) != Duration.zero;

  // ---- Raut & lirikan ----

  static double _halus(double t) => AppMotion.kurva.transform(t);

  void _aturRaut() {
    final ke = BentukRaut.untuk(rautKini);
    if (ke == _ke) return;
    _dari = BentukRaut.antara(_dari, _ke, _halus(_gerakRaut.value));
    _ke = ke;
    _jalankan(_gerakRaut, AppMotion.sedang);
  }

  void _aturLirik() {
    final ke = widget.lirik != Offset.zero ? widget.lirik : _sentuhan;
    if (ke == _lirikKe) return;
    _lirikDari = Offset.lerp(_lirikDari, _lirikKe, _halus(_gerakLirik.value))!;
    _lirikKe = ke;
    _jalankan(_gerakLirik, AppMotion.pendek);
  }

  void _jalankan(AnimationController kontrol, Duration lama) {
    final durasi = AppMotion.durasi(context, lama);
    if (durasi == Duration.zero) {
      kontrol.value = 1;
      return;
    }
    kontrol
      ..duration = durasi
      ..forward(from: 0);
  }

  // ---- Hidup saat diam ----

  void _aturHidup() {
    final boleh =
        widget.hidup &&
        GerakDiam.diizinkan &&
        _depan &&
        _gerakBoleh &&
        !(MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    if (boleh == _hidup) return;
    _hidup = boleh;
    if (boleh) {
      _sentuhanTerpasang = true;
      GestureBinding.instance.pointerRouter.addGlobalRoute(_saatDisentuh);
      _bangun();
      return;
    }
    _lepasSentuhan();
    _tungguKedip?.cancel();
    _tungguTidur?.cancel();
    _tungguKedip = null;
    _tidur = false;
    _sentuhan = Offset.zero;
    _aturRaut();
    _aturLirik();
  }

  void _lepasSentuhan() {
    if (!_sentuhanTerpasang) return;
    _sentuhanTerpasang = false;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_saatDisentuh);
  }

  void _saatDisentuh(PointerEvent e) {
    if (e is! PointerDownEvent || !mounted) return;
    final kotak = context.findRenderObject();
    if (kotak is RenderBox && kotak.attached && kotak.hasSize) {
      final arah =
          e.position - kotak.localToGlobal(kotak.size.center(Offset.zero));
      _sentuhan = arah.distance == 0 ? Offset.zero : arah / arah.distance;
    }
    _bangun();
    _aturLirik();
  }

  void _bangun() {
    _tidur = false;
    _tungguTidur?.cancel();
    _tungguTidur = Timer(AppMotion.batasDiam, _tidurkan);
    if (_tungguKedip == null) _jadwalkanKedip();
    _aturRaut();
  }

  void _tidurkan() {
    _tungguKedip?.cancel();
    _tungguKedip = null;
    _tidur = true;
    _sentuhan = Offset.zero;
    _aturRaut();
    _aturLirik();
  }

  void _jadwalkanKedip() {
    const jeda = AppMotion.jedaKedip;
    _tungguKedip = Timer(jeda[_giliranKedip++ % jeda.length], () {
      if (rautKini == RautMaskot.diam) _kedip.forward(from: 0);
      _jadwalkanKedip();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ruas = widget.warnaRuas ?? MaskotSirkel.warnaBawaan(context);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _gerakRaut,
          _gerakLirik,
          _gerakCincin,
          _kedip,
        ]),
        builder: (context, _) {
          final raut = BentukRaut.antara(_dari, _ke, _halus(_gerakRaut.value));
          final c = _gerakCincin.value;
          final k = _kedip.value;
          final kedip = k < 1 ? math.sin(math.pi * k) : 0.0;
          return CustomPaint(
            size: const Size.square(MaskotSirkel.ukuran),
            painter: PelukisMaskot(
              warnaRuas: ruas,
              warnaTitik: context.warna.aksen,
              warnaAlas: scheme.surface,
              warnaWajah: scheme.onSurface,
              wujud: widget.wujud,
              alas: widget.alas,
              raut: BentukRaut(
                lengkung: raut.lengkung,
                pejam: math.max(raut.pejam, kedip),
                senyum: raut.senyum,
              ),
              lirik: Offset.lerp(
                _lirikDari,
                _lirikKe,
                _halus(_gerakLirik.value),
              )!,
              putar: _berputar && c < 1
                  ? 2 * math.pi * AppMotion.kurvaMembalTipis.transform(c)
                  : 0,
              skalaCincin: _berputar || c == 1
                  ? 1
                  : 1 + 0.12 * math.sin(2 * math.pi * c) * (1 - c),
            ),
          );
        },
      ),
    );
  }
}
