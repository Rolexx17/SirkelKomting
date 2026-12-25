import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show VelocityTracker;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show SpringSimulation;

import '../../shared/widgets/kaca_cair.dart';
import '../constants/app_haptik.dart';
import '../constants/app_motion.dart';
import '../constants/app_sizes.dart';

/// 9-J8: membuka named route [nama] dengan gerak "zoom": kartu [asal] membesar
/// menjadi halaman penuh, dan mengecil kembali ke kartu saat ditutup.
///
/// - [asal]: context kartu yang diketuk; letak & ukurannya dibaca lagi saat
///   menutup, jadi tetap tepat walau daftar bergeser.
/// - [pratinjau]: gambar kartu itu (tanpa onTap, Hero, dan GlobalKey), tampil
///   di awal gerak lalu memudar menjadi isi halaman.
/// - [ganti]: true = menggantikan halaman ini (Buat sirkel → Detail).
/// - [bisaDitarik]: false = tanpa tarik ke bawah untuk menutup (form berisian);
///   geser dari tepi kiri tetap bisa.
///
/// Halamannya tetap diambil dari tabel route aplikasi (`AppRoutes.routes`), dan
/// `RouteSettings` berisi [nama] & [argumen] seperti `pushNamed`. Bila gerak
/// dikurangi, atau kartunya tidak terlihat dan [ganti] false, halaman dibuka
/// dengan `pushNamed` biasa.
///
/// Sampul TIDAK memakai Hero di jalur ini, agar tidak ada dua gerak sekaligus.
Future<void> bukaDenganZoom(
  BuildContext context, {
  required BuildContext asal,
  required String nama,
  Object? argumen,
  required Widget pratinjau,
  double radius = AppSizes.radiusM,
  bool ganti = false,
  bool bisaDitarik = true,
}) async {
  final navigator = Navigator.of(context);
  final mati = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final halaman = _halaman(navigator, nama, argumen);
  final kartu = AsalZoom(asal, pratinjau: pratinjau, radius: radius);
  final kotak = kartu.kotakDi(navigator);
  if (mati || halaman == null || (kotak == null && !ganti)) {
    if (ganti) {
      await navigator.pushReplacementNamed(nama, arguments: argumen);
    } else {
      await navigator.pushNamed(nama, arguments: argumen);
    }
    return;
  }
  final rute = RuteZoom<void>(
    builder: halaman,
    asal: kartu,
    kotakAwal: kotak,
    bisaDitarik: bisaDitarik,
    settings: RouteSettings(name: nama, arguments: argumen),
  );
  if (ganti) {
    await navigator.pushReplacement(rute);
  } else {
    await navigator.push(rute);
  }
}

/// Pembangun halaman [nama] dari tabel `routes` MaterialApp; null bila tidak
/// terdaftar. Route yang dibuat tabel itu hanya dibaca `builder`-nya.
WidgetBuilder? _halaman(
  NavigatorState navigator,
  String nama,
  Object? argumen,
) {
  final rute = navigator.widget.onGenerateRoute?.call(
    RouteSettings(name: nama, arguments: argumen),
  );
  return rute is MaterialPageRoute ? rute.builder : null;
}

/// Kartu asal [RuteZoom]: letaknya, sudutnya, dan gambarnya.
class AsalZoom {
  AsalZoom(this._kartu, {required this.pratinjau, required this.radius});

  final BuildContext _kartu;
  final Widget pratinjau;
  final double radius;

  /// Kotak kartu di koordinat [navigator]; null bila kartu sudah tidak
  /// terpasang atau berada di luar layar.
  Rect? kotakDi(NavigatorState navigator) {
    if (!_kartu.mounted || !navigator.mounted) return null;
    final kotak = _kartu.findRenderObject();
    final lapisan = navigator.context.findRenderObject();
    if (kotak is! RenderBox || !kotak.attached || !kotak.hasSize) return null;
    if (lapisan is! RenderBox || !lapisan.hasSize) return null;
    final hasil =
        kotak.localToGlobal(Offset.zero, ancestor: lapisan) & kotak.size;
    return hasil.isFinite && hasil.overlaps(Offset.zero & lapisan.size)
        ? hasil
        : null;
  }
}

/// 9-J8: gerak tanda tangan aplikasi: kartu membesar menjadi halaman detail.
///
/// - Membuka: kotak kartu (sudut 24) melebar menjadi layar penuh (sudut 0);
///   gambar kartu memudar menjadi isi halaman setelah ±40% perjalanan.
/// - Menutup: mengecil kembali ke kartunya. Bila kartunya sudah tidak ada,
///   halaman mengecil sedikit sambil memudar.
/// - TARIK UNTUK MENUTUP: saat isi halaman di puncak, tarik ke bawah dari mana
///   saja, atau geser dari tepi kiri. Halaman mengecil & membulat mengikuti
///   jari; dilepas melewati ambang (atau dilempar) → menutup ke kartu, selain
///   itu kembali penuh dengan pegas. Getar ringan sekali saat melewati ambang.
///
/// Dasar: Apple HIG Motion — kontinuitas ruang: pengguna melihat dari mana
/// halaman berasal dan ke mana ia kembali, dan geraknya bisa disela jari.
class RuteZoom<T> extends PageRoute<T> {
  RuteZoom({
    required this.builder,
    required this.asal,
    required this.kotakAwal,
    this.bisaDitarik = true,
    super.settings,
  });

  final WidgetBuilder builder;
  final AsalZoom asal;

  /// Kotak kartu saat diketuk; null = halaman muncul dari tengah.
  final Rect? kotakAwal;

  /// 9-J9: true = isi di puncak bisa ditarik ke bawah untuk menutup.
  final bool bisaDitarik;

  @override
  Duration get transitionDuration => AppMotion.zoom;

  @override
  Duration get reverseTransitionDuration => AppMotion.zoomTutup;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  /// Halaman di bawahnya tidak digambar selama halaman ini penuh; saat ditarik
  /// ia harus terlihat, jadi lapisan ini sementara dianggap tembus.
  void _perlihatkanBawah(bool tampil) {
    if (overlayEntries.isEmpty) return;
    if (!tampil && animation?.status != AnimationStatus.completed) return;
    overlayEntries.first.opaque = !tampil;
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: Builder(builder: builder),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _GerakZoom(rute: this, animasi: animation, child: child);
}

/// Bentuk halaman pada satu saat: kotaknya di layar dan sudutnya. Publik agar
/// perhitungannya bisa diuji tanpa widget.
@immutable
class BentukZoom {
  const BentukZoom(this.kotak, this.sudut);

  final Rect kotak;
  final double sudut;

  /// Jarak tarikan (px) yang membuat halaman mengecil penuh.
  static const tarikanPenuh = 320.0;

  /// Skala terkecil halaman saat ditarik.
  static const skalaTarik = 0.78;
  static const _sudutTarik = 40.0;

  /// Porsi gerak jari yang diikuti halaman.
  static const _ikutJari = 0.6;

  /// Seberapa jauh halaman ditarik (0–1) untuk geseran jari [geser].
  static double kemajuanTarik(Offset geser) =>
      (math.max(geser.dx.abs(), geser.dy) / tarikanPenuh).clamp(0.0, 1.0);

  /// Halaman selebar [layar] yang ditarik sejauh [geser].
  static BentukZoom ditarik(Size layar, Offset geser) {
    final k = kemajuanTarik(geser);
    if (k == 0) return BentukZoom(Offset.zero & layar, 0);
    final skala = 1 - (1 - skalaTarik) * k;
    final ukuran = layar * skala;
    return BentukZoom(
      Offset(
            (layar.width - ukuran.width) / 2 + geser.dx * _ikutJari,
            (layar.height - ukuran.height) * 0.3 + geser.dy * _ikutJari,
          ) &
          ukuran,
      // Sudut membulat cepat di awal tarikan.
      _sudutTarik * math.min(1, k * 5),
    );
  }

  /// Bentuk di antara kartu ([dari]) dan halaman ([ke]) pada progres [p].
  static BentukZoom antara(BentukZoom dari, BentukZoom ke, double p) =>
      BentukZoom(
        Rect.lerp(dari.kotak, ke.kotak, p)!,
        lerpDouble(dari.sudut, ke.sudut, p)!,
      );
}

class _GerakZoom extends StatefulWidget {
  const _GerakZoom({
    required this.rute,
    required this.animasi,
    required this.child,
  });

  final RuteZoom<dynamic> rute;
  final Animation<double> animasi;
  final Widget child;

  @override
  State<_GerakZoom> createState() => _GerakZoomState();
}

class _GerakZoomState extends State<_GerakZoom>
    with SingleTickerProviderStateMixin {
  /// Progres kartu (0) → halaman (1) dengan kurva melambat di kedua arah.
  late CurvedAnimation _kurva = _buatKurva();

  /// Halaman kembali penuh setelah ditarik tidak sampai ambang: 1 → 0.
  late final AnimationController _pulang;

  /// Geseran jari saat ini; Offset.zero = tidak ditarik.
  Offset _geser = Offset.zero;
  Offset _geserLepas = Offset.zero;

  /// Jari yang sedang menarik & letaknya; [_acuan] = letak saat tarikan mulai.
  int? _jari;
  Offset _posisi = Offset.zero;
  Offset? _acuan;
  VelocityTracker? _laju;
  bool _lewatAmbang = false;
  bool _menutup = false;

  /// Jarak tarikan & laju lemparan yang menutup halaman.
  static const _ambang = 110.0;
  static const _lajuLempar = 900.0;

  /// Lebar tepi kiri tempat geseran mendatar dimulai (sama dengan iOS).
  static const _lebarTepi = 20.0;

  /// Isi halaman muncul (gambar kartu memudar) pada rentang progres ini.
  static const _pudarKartu = Interval(0.4, 0.8);

  /// Kepekatan tirai di belakang halaman yang belum penuh.
  static const _alfaTirai = 0.32;

  /// Halaman tanpa kartu asal: mengecil ke skala ini sambil memudar.
  static const _skalaTanpaKartu = 0.86;

  @override
  void initState() {
    super.initState();
    _pulang = AnimationController.unbounded(vsync: this)
      ..addListener(_saatPulang);
  }

  CurvedAnimation _buatKurva() => CurvedAnimation(
    parent: widget.animasi,
    curve: AppMotion.kurvaMelambat,
    reverseCurve: AppMotion.kurvaMelambat.flipped,
  );

  @override
  void didUpdateWidget(_GerakZoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animasi != widget.animasi) {
      _kurva.dispose();
      _kurva = _buatKurva();
    }
  }

  /// Halaman di bawahnya diperlihatkan selama ditarik. 9-J13: selama itu kaca
  /// cair tidak membelok, karena letaknya bergeser bersama halamannya.
  void _perlihatkanBawah(bool tampil) {
    widget.rute._perlihatkanBawah(tampil);
    KacaCair.terhalang.value = _menarik = tampil;
  }

  bool _menarik = false;

  @override
  void dispose() {
    if (_menarik) {
      // Setelah frame ini: pendengarnya tidak boleh dibangun ulang di tengah
      // pelepasan.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => KacaCair.terhalang.value = false,
      );
    }
    _kurva.dispose();
    _pulang.dispose();
    super.dispose();
  }

  /// Halaman boleh ditarik: sedang penuh, di atas, dan boleh dikembalikan
  /// (PopScope dihormati, sama dengan geser-tepi iOS).
  bool get _bolehDitarik => !_menutup && widget.rute.popGestureEnabled;

  void _aturGeser(Offset geser) {
    final lewat = geser.dy > _ambang || geser.dx > _ambang;
    if (lewat && !_lewatAmbang) AppHaptik.ringan();
    _lewatAmbang = lewat;
    setState(() => _geser = geser);
  }

  void _mulaiTarik() {
    _pulang.stop();
    _lewatAmbang = false;
    _perlihatkanBawah(true);
  }

  /// Jari dilepas: menutup bila melewati ambang atau dilempar [laju] px/detik.
  void _lepas(double laju) {
    if (_menutup || _geser == Offset.zero) {
      if (!_menutup) _perlihatkanBawah(false);
      return;
    }
    if ((_lewatAmbang || laju > _lajuLempar) && _bolehDitarik) {
      _menutup = true;
      widget.rute.navigator?.pop();
      return;
    }
    _geserLepas = _geser;
    _pulang.animateWith(
      SpringSimulation(AppMotion.pegasHalus, 1, 0, 0, snapToEnd: true),
    );
  }

  void _saatPulang() {
    if (_menutup) return;
    setState(() => _geser = _geserLepas * math.max(0, _pulang.value));
    if (_pulang.value <= 0) _perlihatkanBawah(false);
  }

  // ---- Tarik ke bawah: jarinya dipantau Listener (tidak merebut gulir),
  // mulainya ditandai guliran yang melewati puncak. ----

  void _jariTurun(PointerDownEvent e) {
    if (_jari != null || _menutup) return;
    _jari = e.pointer;
    _posisi = e.position;
    _laju = VelocityTracker.withKind(e.kind)
      ..addPosition(e.timeStamp, e.position);
  }

  void _jariBergerak(PointerMoveEvent e) {
    if (e.pointer != _jari) return;
    _posisi = e.position;
    _laju?.addPosition(e.timeStamp, e.position);
    final acuan = _acuan;
    if (acuan == null) return;
    final selisih = _posisi - acuan;
    _aturGeser(selisih.dy <= 0 ? Offset.zero : selisih);
  }

  void _jariLepas(PointerEvent e) {
    if (e.pointer != _jari) return;
    final menarik = _acuan != null;
    final laju = e is PointerUpEvent
        ? _laju?.getVelocity().pixelsPerSecond.dy ?? 0
        : 0.0;
    _jari = null;
    _acuan = null;
    _laju = null;
    if (menarik) _lepas(laju);
  }

  bool _pantauGulir(ScrollNotification n) {
    if (!widget.rute.bisaDitarik) return false;
    if (_jari == null || n.metrics.axis != Axis.vertical) return false;
    final batas = n.metrics.minScrollExtent;
    // Dua bentuk "melewati puncak": gulir memantul (posisi < batas) dan gulir
    // yang berhenti di batas (OverscrollNotification).
    final melewatiPuncak = switch (n) {
      ScrollUpdateNotification(dragDetails: _?, :final metrics) =>
        metrics.pixels < batas,
      OverscrollNotification(
        dragDetails: _?,
        :final metrics,
        :final overscroll,
      ) =>
        overscroll < 0 && metrics.pixels <= batas,
      _ => null,
    };
    if (melewatiPuncak == null) return false;
    if (melewatiPuncak && _acuan == null) {
      if (!_bolehDitarik) return false;
      _acuan = _posisi;
      _mulaiTarik();
    } else if (!melewatiPuncak && _acuan != null) {
      // Jari kembali naik sampai isi bergulir lagi: tarikan dibatalkan.
      _acuan = null;
      _aturGeser(Offset.zero);
      _perlihatkanBawah(false);
    }
    return false;
  }

  // ---- Geser dari tepi kiri. ----

  void _tepiMulai(DragStartDetails _) {
    if (_bolehDitarik) _mulaiTarik();
  }

  void _tepiGeser(DragUpdateDetails d) {
    if (!_bolehDitarik) return;
    final geser = _geser + d.delta;
    _aturGeser(Offset(math.max(0, geser.dx), math.max(0, geser.dy)));
  }

  void _tepiLepas(DragEndDetails d) => _lepas(d.velocity.pixelsPerSecond.dx);

  /// Geseran tepi kalah dari gulir: jangan mengganggu tarikan ke bawah.
  void _tepiBatal() {
    if (_acuan == null) _lepas(0);
  }

  @override
  Widget build(BuildContext context) {
    final layar = MediaQuery.sizeOf(context);
    final p = _kurva.value;
    final status = widget.animasi.status;
    final menutup =
        status == AnimationStatus.reverse ||
        status == AnimationStatus.dismissed;
    final navigator = widget.rute.navigator;
    final kartu = menutup && navigator != null
        ? widget.rute.asal.kotakDi(navigator)
        : widget.rute.kotakAwal;
    final penuh = Offset.zero & layar;
    // Tanpa kartu asal: dari/ke tengah layar, sambil memudar.
    final dari = kartu == null
        ? BentukZoom(
            Rect.fromCenter(
              center: penuh.center,
              width: layar.width * _skalaTanpaKartu,
              height: layar.height * _skalaTanpaKartu,
            ),
            AppSizes.radiusXL,
          )
        : BentukZoom(kartu, widget.rute.asal.radius);
    final bentuk = BentukZoom.antara(
      dari,
      BentukZoom.ditarik(layar, _geser),
      p,
    );
    final diam = p == 1 && _geser == Offset.zero;
    final skala = layar.width == 0 ? 1.0 : bentuk.kotak.width / layar.width;
    final tampilKartu = kartu != null && p < _pudarKartu.end;

    return Listener(
      onPointerDown: _jariTurun,
      onPointerMove: _jariBergerak,
      onPointerUp: _jariLepas,
      onPointerCancel: _jariLepas,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.scrim.withValues(
          alpha: diam
              ? 0
              : _alfaTirai * p * (1 - BentukZoom.kemajuanTarik(_geser) * 0.7),
        ),
        // P6: halaman (selalu anak pertama, jadi state-nya aman), tepi geser,
        // lalu gambar kartu selama masih terlihat.
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              clipper: _PotongZoom(bentuk),
              clipBehavior: diam ? Clip.none : Clip.antiAlias,
              child: Opacity(
                opacity: kartu == null ? p.clamp(0.0, 1.0) : 1,
                child: Transform(
                  transform: Matrix4.identity()
                    ..translateByDouble(
                      bentuk.kotak.left,
                      bentuk.kotak.top,
                      0,
                      1,
                    )
                    ..scaleByDouble(skala, skala, 1, 1),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _pantauGulir,
                    child: widget.child,
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: _lebarTepi + MediaQuery.paddingOf(context).left,
                height: double.infinity,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  excludeFromSemantics: true,
                  onHorizontalDragStart: _tepiMulai,
                  onHorizontalDragUpdate: _tepiGeser,
                  onHorizontalDragEnd: _tepiLepas,
                  onHorizontalDragCancel: _tepiBatal,
                ),
              ),
            ),
            if (tampilKartu)
              _GambarKartu(
                bentuk: bentuk,
                ukuran: kartu.size,
                kepekatan: 1 - _pudarKartu.transform(p.clamp(0.0, 1.0)),
                child: widget.rute.asal.pratinjau,
              ),
          ],
        ),
      ),
    );
  }
}

/// Gambar kartu asal yang diperbesar mengikuti [bentuk], rata atas.
class _GambarKartu extends StatelessWidget {
  const _GambarKartu({
    required this.bentuk,
    required this.ukuran,
    required this.kepekatan,
    required this.child,
  });

  final BentukZoom bentuk;

  /// Ukuran kartu aslinya: disusun sekali, lalu hanya diperbesar.
  final Size ukuran;
  final double kepekatan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skala = ukuran.width == 0 ? 1.0 : bentuk.kotak.width / ukuran.width;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Opacity(
          opacity: kepekatan,
          child: ClipRRect(
            clipper: _PotongZoom(bentuk),
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: Transform(
                transform: Matrix4.identity()
                  ..translateByDouble(bentuk.kotak.left, bentuk.kotak.top, 0, 1)
                  ..scaleByDouble(skala, skala, 1, 1),
                child: OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: ukuran.width,
                  maxWidth: ukuran.width,
                  minHeight: ukuran.height,
                  maxHeight: ukuran.height,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Memotong halaman menjadi kotak bersudut bulat [bentuk].
class _PotongZoom extends CustomClipper<RRect> {
  const _PotongZoom(this.bentuk);

  final BentukZoom bentuk;

  @override
  RRect getClip(Size size) =>
      RRect.fromRectAndRadius(bentuk.kotak, Radius.circular(bentuk.sudut));

  @override
  bool shouldReclip(_PotongZoom lama) =>
      lama.bentuk.kotak != bentuk.kotak || lama.bentuk.sudut != bentuk.sudut;
}
