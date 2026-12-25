import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-J9: ragam gerak saat layar diam.
enum RagamDiam {
  /// Geser & skala sangat kecil, untuk latar gambar buram.
  hanyut(AppMotion.hanyut),

  /// Naik-turun paling jauh [GerakDiam.tinggiApung], untuk ilustrasi.
  apung(AppMotion.apung),

  /// Membesar paling jauh [GerakDiam.skalaNapas], untuk satu penanda waktu.
  napas(AppMotion.napas),

  /// 9-C15: digambar sendiri lewat [GerakDiam.bangun] (IkonJamPasir). Menandai
  /// proses yang sedang berjalan, jadi tidak berhenti setelah
  /// [AppMotion.batasDiam].
  jamPasir(AppMotion.jamPasir, tanpaBatas: true),

  /// 9-R21: "z" di atas kepala maskot yang tidur, digambar sendiri lewat
  /// [GerakDiam.bangun] (MaskotSirkel). Justru berjalan saat layarnya didiamkan,
  /// jadi tidak berhenti setelah [AppMotion.batasDiam].
  mendengkur(AppMotion.mendengkur, tanpaBatas: true);

  const RagamDiam(this.lama, {this.tanpaBatas = false});

  /// Lama satu putaran (pergi lalu kembali ke posisi diam).
  final Duration lama;

  /// true = tetap berjalan walau layar lama tidak disentuh; semua syarat
  /// berhenti lainnya tetap berlaku.
  final bool tanpaBatas;
}

/// 9-J9: SATU-SATUNYA gerak yang berulang saat layar diam (selain denyut tur).
/// Paling banyak dua per layar, ditambah "z" maskot selama ia tidur (9-R21), dan
/// tidak pernah di dalam isi daftar.
///
/// BERHENTI di posisi diamnya, tanpa ticker, bila salah satu benar:
/// - gerak dikurangi, atau pembaca layar aktif;
/// - aplikasi tidak di depan, halaman ini bukan yang teratas, atau tab-nya
///   tidak terlihat (IndexedStack tidak mematikan ticker sendiri, tetapi
///   memberi tahu lewat [Visibility]);
/// - isi sedang digulir;
/// - [AppMotion.batasDiam] tanpa sentuhan (hidup lagi saat disentuh), kecuali
///   [RagamDiam.tanpaBatas].
///
/// Kinerja: satu elemen yang bergerak membuat seluruh frame digambar ulang,
/// termasuk setiap BackdropFilter di layar itu. Karena itu syarat berhentinya
/// ketat. [child] dibungkus RepaintBoundary dan hanya digeser dari luar: yang
/// dihemat hanya menyusun ulang perintah gambarnya. Impeller tidak menyimpan
/// hasil gambarnya (tanpa raster cache), jadi blur di dalam [child] tetap
/// dihitung setiap frame; blur yang tetap dimatangkan dulu dengan GambarMatang.
///
/// KESELAMATAN TEST: [diizinkan] bawaannya false, sehingga pumpAndSettle tidak
/// menggantung. Hanya `main.dart` yang menyalakannya.
///
/// Dasar: Apple HIG Motion — gerak latar boleh ada bila halus, jarang, dan
/// tidak pernah bersaing dengan isi.
class GerakDiam extends StatefulWidget {
  const GerakDiam({
    super.key,
    required this.ragam,
    this.digulir,
    required Widget this.child,
  }) : builder = null;

  /// 9-C15: gerak yang digambar [builder] dari putarannya (0–1, 0 = diam),
  /// bukan geseran & skala sebuah child.
  const GerakDiam.bangun({
    super.key,
    required this.ragam,
    this.digulir,
    required Widget Function(BuildContext context, double putaran) this.builder,
  }) : child = null;

  final RagamDiam ragam;

  /// true selama isi layar digulir, untuk gerak yang berada di luar daftarnya
  /// (latar di belakang CustomScrollView). Gulir yang membungkus widget ini
  /// dipantau sendiri.
  final ValueNotifier<bool>? digulir;
  final Widget? child;
  final Widget Function(BuildContext context, double putaran)? builder;

  /// Dinyalakan sekali di main.dart sebelum runApp.
  static bool diizinkan = false;

  static const tinggiApung = 6.0;
  static const skalaNapas = 1.03;
  static const jarakHanyut = 8.0;

  /// Latar yang hanyut selalu sedikit lebih besar dari bingkainya, sehingga
  /// tepinya tidak pernah masuk ke layar. Induknya wajib memotong (ClipRect).
  static const skalaHanyut = 1.08;

  @override
  State<GerakDiam> createState() => GerakDiamState();
}

/// Publik agar test bisa memeriksa [berjalan].
class GerakDiamState extends State<GerakDiam>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _putaran = AnimationController(
    vsync: this,
    duration: widget.ragam.lama,
  );

  /// Semua gulir di atas widget ini (isi layar, lalu yang membungkusnya).
  final _gulir = <ScrollPosition>[];
  Timer? _batasDiam;
  bool _dipantau = false;
  bool _depan = true;
  bool _menganggur = false;

  /// true selama putarannya berjalan.
  bool get berjalan => _berjalan;
  bool _berjalan = false;

  bool get _diaktifkan =>
      GerakDiam.diizinkan &&
      AppMotion.durasi(context, widget.ragam.lama) != Duration.zero &&
      !(MediaQuery.maybeAccessibleNavigationOf(context) ?? false);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lepasGulir();
    if (!_diaktifkan) {
      _hentikanPantauan();
      _diamkan(langsung: true);
      return;
    }
    if (!_dipantau) {
      _dipantau = true;
      WidgetsBinding.instance.addObserver(this);
      GestureBinding.instance.pointerRouter.addGlobalRoute(_saatDisentuh);
      widget.digulir?.addListener(_perbarui);
      final keadaan = WidgetsBinding.instance.lifecycleState;
      _depan = keadaan == null || keadaan == AppLifecycleState.resumed;
      _hitungDiam();
    }
    for (
      var s = Scrollable.maybeOf(context);
      s != null;
      s = Scrollable.maybeOf(s.context)
    ) {
      _gulir.add(s.position);
      s.position.isScrollingNotifier.addListener(_perbarui);
    }
    _perbarui();
  }

  @override
  void didUpdateWidget(GerakDiam oldWidget) {
    super.didUpdateWidget(oldWidget);
    _putaran.duration = widget.ragam.lama;
    if (_dipantau && oldWidget.digulir != widget.digulir) {
      oldWidget.digulir?.removeListener(_perbarui);
      widget.digulir?.addListener(_perbarui);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _depan = state == AppLifecycleState.resumed;
    _perbarui();
  }

  void _saatDisentuh(PointerEvent e) {
    if (e is! PointerDownEvent) return;
    _menganggur = false;
    _hitungDiam();
    _perbarui();
  }

  void _hitungDiam() {
    _batasDiam?.cancel();
    if (widget.ragam.tanpaBatas) return;
    _batasDiam = Timer(AppMotion.batasDiam, () {
      _menganggur = true;
      _perbarui();
    });
  }

  /// Memulai atau menghentikan putaran sesuai keadaan saat ini.
  void _perbarui() {
    if (!mounted) return;
    final terlihat =
        _depan &&
        Visibility.of(context) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    final digulir =
        (widget.digulir?.value ?? false) ||
        _gulir.any((p) => p.isScrollingNotifier.value);
    if (_diaktifkan && terlihat && !digulir && !_menganggur) {
      if (_berjalan) return;
      _berjalan = true;
      _putaran.repeat();
    } else {
      _diamkan(langsung: !terlihat);
    }
  }

  /// Kembali ke posisi diam: seketika bila tidak terlihat, selain itu lewat
  /// jalan terdekat dengan halus.
  void _diamkan({required bool langsung}) {
    if (!_berjalan && !_putaran.isAnimating) return;
    _berjalan = false;
    if (langsung) {
      _putaran.value = 0;
      return;
    }
    _putaran.animateTo(
      _putaran.value < 0.5 ? 0 : 1,
      duration: AppMotion.panjang,
      curve: AppMotion.kurva,
    );
  }

  void _lepasGulir() {
    for (final p in _gulir) {
      p.isScrollingNotifier.removeListener(_perbarui);
    }
    _gulir.clear();
  }

  void _hentikanPantauan() {
    _batasDiam?.cancel();
    _batasDiam = null;
    if (!_dipantau) return;
    _dipantau = false;
    WidgetsBinding.instance.removeObserver(this);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_saatDisentuh);
    widget.digulir?.removeListener(_perbarui);
  }

  @override
  void dispose() {
    _lepasGulir();
    _hentikanPantauan();
    _putaran.dispose();
    super.dispose();
  }

  /// Geseran & skala pada putaran [t] (0–1); di 0 dan 1 tepat di posisi diam.
  static (Offset, double) bentuk(RagamDiam ragam, double t) {
    final sudut = 2 * math.pi * t;
    // 0 → 1 → 0, halus di kedua ujungnya.
    final naik = (1 - math.cos(sudut)) / 2;
    return switch (ragam) {
      RagamDiam.hanyut => (
        Offset(
          GerakDiam.jarakHanyut * math.sin(sudut),
          GerakDiam.jarakHanyut / 2 * math.sin(sudut * 2),
        ),
        GerakDiam.skalaHanyut + 0.02 * naik,
      ),
      RagamDiam.apung => (Offset(0, -GerakDiam.tinggiApung * naik), 1.0),
      RagamDiam.napas => (Offset.zero, 1 + (GerakDiam.skalaNapas - 1) * naik),
      RagamDiam.jamPasir || RagamDiam.mendengkur => (Offset.zero, 1.0),
    };
  }

  @override
  Widget build(BuildContext context) {
    final bangun = widget.builder;
    if (bangun != null) {
      return RepaintBoundary(
        child: AnimatedBuilder(
          animation: _putaran,
          builder: (context, _) => bangun(context, _putaran.value),
        ),
      );
    }
    return AnimatedBuilder(
      animation: _putaran,
      builder: (context, isi) {
        final (geser, skala) = bentuk(widget.ragam, _putaran.value);
        return Transform.translate(
          offset: geser,
          child: Transform.scale(scale: skala, child: isi),
        );
      },
      child: RepaintBoundary(child: widget.child),
    );
  }
}
