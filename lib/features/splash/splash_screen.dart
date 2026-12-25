import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/suara.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../../shared/widgets/maskot_sirkel.dart';
import '../notifikasi/widgets/banner_kabar.dart';

/// Layar pembuka: logo, nama aplikasi, tagline, dan label SDG 4. Setelah
/// [AppMotion.splash] otomatis pindah ke Onboarding; satu ketukan di mana saja
/// melewatinya.
///
/// 9-R13: cerita singkat dari tagline "nggak ada yang ketinggalan": logo
/// tergambar, berubah menjadi maskot, lalu tiga teman datang dan duduk di celah
/// cincinnya; yang terakhir terlambat dan tetap ditunggu. 9-R14: saat keluar,
/// logonya terbang ke rumah maskot di Onboarding (9-C16).
///
/// 9-R18: panggungnya cakram kaca cair yang membal masuk. Kacanya mengangkat
/// latar primary mendekati surface, jadi logonya memakai warna aslinya, sama
/// dengan maskot di halaman berikutnya.
///
/// 9-R25: setiap langkah ceritanya berbunyi sekali, tepat saat geraknya terlihat.
///
/// 9-R6: pil SDG 4 tembus pandang dengan kotak merah kecil "4" (aksen resmi
/// SDG, bukan blok merah).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Key pil label SDG 4 (dipakai test).
  static const kunciPilSdg = ValueKey('pil-sdg4');

  /// Key kotak merah kecil "4" di dalam pil (dipakai test).
  static const kunciKotakSdg = ValueKey('kotak-sdg4');

  /// Key logo yang diserahkan ke maskot saat Splash selesai (dipakai test).
  static const kunciLogo = ValueKey('logo-splash');

  /// 9-R6: opasitas latar pil (onPrimary di atas primary). Rendah agar tembus
  /// pandang dan teks onPrimary tetap berkontras ≥ 4,5.
  static const opasitasPilSdg = 0.12;

  /// 9-R18: key cakram kaca di balik logo (dipakai test).
  static const kunciCakram = ValueKey('cakram-splash');

  /// 9-R13: opasitas dua ruas cincin besar di pojok (onPrimary).
  static const opasitasPojok = 0.06;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  /// Diameter logo, avatar, dan panggung yang memuat keduanya.
  static const _ukuranLogo = 120.0;
  static const _ukuranAvatar = 36.0;
  static const _panggung = 160.0;
  static const _tepiAvatar = 3.0;

  /// 9-R18: cakram kaca seukuran panggungnya, membesar dari separuh ukurannya.
  /// Lebih pekat dari kaca cair biasa: di baliknya hanya satu warna, jadi yang
  /// perlu terlihat adalah cakramnya.
  static const _skalaCakram = 0.5;
  static const _alfaCakram = 0.36;
  static const _lamaCakram = 520, _hadirCakram = 200;

  /// 9-R6: sisi kotak merah "4" (ikut skala teks).
  static const _ukuranKotakSdg = 20.0;

  /// Urutan cerita (ms). Logo tergambar sendiri sampai [_jadiMaskot]
  /// (LogoSirkel); [_menoleh] = maskot melirik ke teman ketiga yang belum
  /// datang, [_lengkap] = ia sampai.
  static const _jadiMaskot = 950, _lamaJadi = 450;
  static const _menoleh = 2050, _lengkap = 2600;
  static const _masukNama = 900, _masukTagline = 2100, _lamaTeks = 500;

  /// Tiga teman: avatar, sudut celah cincinnya (derajat), mulai, dan lamanya.
  static const _teman = [
    (AppAssets.avatarNadia, 150.0, 1400, 420),
    (AppAssets.avatarRaka, 30.0, 1700, 420),
    (AppAssets.avatarSinta, -90.0, 2100, 500),
  ];

  /// Teman datang dari luar layar: jaraknya porsi lebar (kiri & kanan) atau
  /// tinggi (atas) layar. Mendarat dengan satu lonjakan tipis.
  static const _jarakSamping = 0.65;
  static const _jarakAtas = 0.6;
  static const _mendarat = KurvaMembal(0.03);

  /// 9-R25: suara ceritanya dan saatnya (ms), urut waktu. Teman berbunyi saat
  /// menyentuh celahnya, bukan saat berangkat.
  static final _suara = <(NadaSuara, int)>[
    for (final (i, nada) in const [
      NadaSuara.pembukaRuas1,
      NadaSuara.pembukaRuas2,
      NadaSuara.pembukaRuas3,
    ].indexed)
      (nada, LogoSirkel.mulaiRuas[i]),
    (NadaSuara.pembukaMaskot, _jadiMaskot),
    for (final (i, nada) in const [
      NadaSuara.pembukaTeman1,
      NadaSuara.pembukaTeman2,
      NadaSuara.pembukaTeman3,
    ].indexed)
      (nada, _saatMendarat(_teman[i])),
    (NadaSuara.pembukaLengkap, _lengkap),
  ];

  static int _saatMendarat((String, double, int, int) teman) =>
      teman.$3 + (teman.$4 * _mendarat.sampai).round();

  static const _naikTeks = 12.0;

  /// Onboarding memudar masuk selama logonya terbang.
  static const _masukHalaman = Interval(0.1, 0.8, curve: AppMotion.kurva);

  final _kunciLogo = GlobalKey();
  late final AnimationController _cerita = AnimationController(
    vsync: this,
    duration: AppMotion.splashCerita,
  );
  Timer? _timer;
  bool _selesai = false;

  /// 9-R25: suara berikutnya di [_suara].
  int _suaraKe = 0;

  /// true setelah logonya menjadi milik lapisan maskot.
  bool _diserahkan = false;

  int get _ms =>
      (_cerita.value * AppMotion.splashCerita.inMilliseconds).round();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery (animasi dimatikan atau tidak) baru bisa dibaca di sini.
    if (_timer != null) return;
    for (final (avatar, _, _, _) in _teman) {
      precacheImage(AssetImage(avatar), context);
    }
    final diam =
        AppMotion.durasi(context, AppMotion.splashCerita) == Duration.zero;
    if (diam) {
      _cerita.value = 1;
      Suara.putar(NadaSuara.pembukaLengkap);
    } else {
      _cerita
        ..addListener(_bunyikan)
        ..forward();
    }
    // P1 (lifecycle): Timer dibuat sekali saat layar pertama kali dibangun.
    _timer = Timer(
      diam ? AppMotion.splashSingkat : AppMotion.splash,
      _keOnboarding,
    );
  }

  /// 9-R25: suara yang saatnya baru terlewati di frame ini. Dipicu nilai
  /// ceritanya, bukan Timer, jadi tetap bersama geraknya walau ada frame yang
  /// terlambat. Setelah layarnya dilewati, sisanya tidak diputar.
  void _bunyikan() {
    while (!_selesai &&
        _suaraKe < _suara.length &&
        _ms >= _suara[_suaraKe].$2) {
      Suara.putar(_suara[_suaraKe++].$1);
    }
  }

  void _keOnboarding() {
    // Cek mounted: saat Timer selesai, layar bisa saja sudah ditutup (misalnya
    // hot restart). Ketukan kedua tidak berpindah dua kali.
    if (!mounted || _selesai) return;
    _selesai = true;
    _timer?.cancel();
    final kotak = _kunciLogo.currentContext?.findRenderObject();
    if (kotak is RenderBox && kotak.hasSize) {
      final diterima =
          BannerKabar.terpasang?.terbangkan(
            kotak.localToGlobal(Offset.zero) & kotak.size,
            wujud: _wujud,
          ) ??
          false;
      if (diterima) {
        // 9-R25: "muncul" menyusul saat ia mendarat di rumahnya (BannerKabar).
        Suara.putar(NadaSuara.pembukaTerbang);
        setState(() => _diserahkan = true);
      }
    }
    // 9-R8: halaman pertama muncul dengan pudar mulus dari latar Splash (bukan
    // bergeser seperti halaman lain, karena Splash tidak bisa dikembalikan).
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: AppRoutes.onboarding),
        transitionDuration: AppMotion.durasi(context, AppMotion.terbang),
        pageBuilder: (context, _, _) =>
            AppRoutes.routes[AppRoutes.onboarding]!(context),
        transitionsBuilder: (context, animasi, _, child) => FadeTransition(
          opacity: animasi.drive(CurveTween(curve: _masukHalaman)),
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Timer dibatalkan agar tidak memanggil navigasi dari layar yang sudah dibuang.
    _timer?.cancel();
    _cerita.dispose();
    super.dispose();
  }

  /// Kemajuan 0–1 bagian cerita yang mulai pada [awal] selama [lama] (ms).
  double _bagian(int awal, int lama, [Curve kurva = AppMotion.kurva]) =>
      kurva.transform(((_ms - awal) / lama).clamp(0.0, 1.0));

  /// 0 = logo, 1 = maskot.
  double get _wujud => _bagian(_jadiMaskot, _lamaJadi);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: scheme.primary,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _keOnboarding,
        child: CustomPaint(
          painter: _PelukisPojok(
            scheme.onPrimary.withValues(alpha: SplashScreen.opasitasPojok),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    // Scroll hanya sebagai pengaman di landscape pendek
                    // (915×412).
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSizes.pagePadding),
                      // Teman yang datang dari tepi melewati area gulirnya.
                      clipBehavior: Clip.none,
                      child: AnimatedBuilder(
                        animation: _cerita,
                        builder: (context, _) => Column(
                          children: [
                            _panggungLogo(context),
                            const SizedBox(height: AppSizes.m),
                            _masuk(
                              _masukNama,
                              Text(
                                AppStrings.appName,
                                textAlign: TextAlign.center,
                                style: text.displaySmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.s),
                            _masuk(
                              _masukTagline,
                              Text(
                                AppStrings.tagline,
                                textAlign: TextAlign.center,
                                style: text.bodyMedium?.copyWith(
                                  color: scheme.onPrimary.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  // Kiri-kanan lebih rapat agar label SDG 4 muat satu baris di
                  // 360.
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.s,
                    vertical: AppSizes.pagePadding,
                  ),
                  child: _pilSdg(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Teks yang memudar masuk sambil naik mulai [awal] (ms).
  Widget _masuk(int awal, Widget teks) {
    final hadir = _bagian(awal, _lamaTeks);
    return Opacity(
      opacity: hadir,
      child: Transform.translate(
        offset: Offset(0, _naikTeks * (1 - hadir)),
        child: teks,
      ),
    );
  }

  /// Logo → maskot, dan ketiga teman di celah cincinnya.
  Widget _panggungLogo(BuildContext context) {
    return Semantics(
      image: true,
      label: AppStrings.logoSirkel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: _panggung,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            _cakram(),
            SizedBox.square(
              key: _kunciLogo,
              dimension: _ukuranLogo,
              child: _diserahkan
                  ? null
                  : KeyedSubtree(
                      key: SplashScreen.kunciLogo,
                      child: _ms < _jadiMaskot
                          // Dasar: identitas dari logo — cincin 3 ruas digambar
                          // dari kode dan tergambar berurutan sekali.
                          ? const LogoSirkel(ukuran: _ukuranLogo, animasi: true)
                          : MaskotSirkel(
                              wujud: _wujud,
                              alas: 0,
                              kecepatanDasar: true,
                              raut: _ms >= _lengkap
                                  ? RautMaskot.senang
                                  : RautMaskot.diam,
                              lirik: _ms >= _menoleh && _ms < _lengkap
                                  ? const Offset(0, -1)
                                  : Offset.zero,
                            ),
                    ),
            ),
            for (final teman in _teman) _avatar(context, teman),
          ],
        ),
      ),
    );
  }

  /// 9-R18: cakram kaca cair yang membal sekali; tepinya mengental setelah
  /// berhenti.
  Widget _cakram() => Transform.scale(
    scale:
        _skalaCakram +
        (1 - _skalaCakram) * _bagian(0, _lamaCakram, AppMotion.kurvaMembal),
    child: KacaBuram.tipis(
      key: SplashScreen.kunciCakram,
      bentuk: const CircleBorder(),
      cair: true,
      alfa: _alfaCakram,
      kekuatan: _bagian(0, _hadirCakram),
      tenang: _ms >= _lamaCakram,
      child: const SizedBox.square(dimension: _panggung),
    ),
  );

  Widget _avatar(BuildContext context, (String, double, int, int) teman) {
    final (gambar, derajat, awal, lama) = teman;
    final layar = MediaQuery.sizeOf(context);
    final sudut = derajat * math.pi / 180;
    final dariAtas = derajat == -90;
    final jauh = dariAtas
        ? layar.height * _jarakAtas
        : layar.width * _jarakSamping;
    final sampai = _bagian(awal, lama, _mendarat);
    // Di luar layar; tidak digambar sebelum waktunya datang.
    if (_ms < awal) return const SizedBox.shrink();
    return Transform.translate(
      offset: Offset.fromDirection(
        sudut,
        _ukuranLogo / 2 -
            PelukisMaskot.rasioTebal * _ukuranLogo / 2 +
            jauh * (1 - sampai),
      ),
      child: Container(
        width: _ukuranAvatar,
        height: _ukuranAvatar,
        padding: const EdgeInsets.all(_tepiAvatar),
        decoration: BoxDecoration(
          // Sewarna cakramnya, sehingga tepinya tampak seperti celah.
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
        ),
        child: CircleAvatar(backgroundImage: AssetImage(gambar)),
      ),
    );
  }

  /// 9-R6: pil label SDG 4. Kotak "4" memakai warna resmi SDG 4 — satu-satunya
  /// warna di luar colorScheme/WarnaSirkel. 9-R13: teksnya selalu satu baris
  /// (muat di 360 px pada skala 1,3; di atas itu mengecil).
  Widget _pilSdg(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sisi = MediaQuery.textScalerOf(context).scale(_ukuranKotakSdg);
    return Container(
      key: SplashScreen.kunciPilSdg,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.s,
        AppSizes.s,
        AppSizes.sm,
        AppSizes.s,
      ),
      decoration: ShapeDecoration(
        color: scheme.onPrimary.withValues(alpha: SplashScreen.opasitasPilSdg),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Angkanya sudah disebut di teks, jadi tidak dibaca dua kali.
          ExcludeSemantics(
            child: Container(
              key: SplashScreen.kunciKotakSdg,
              width: sisi,
              height: sisi,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppTheme.sdg4Red,
                borderRadius: BorderRadius.all(
                  Radius.circular(AppSizes.radiusS),
                ),
              ),
              child: Text(
                AppStrings.sdgAngka,
                style: text.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.onSdg4Red,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.s),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                AppStrings.sdgLabel,
                maxLines: 1,
                style: text.labelLarge?.copyWith(
                  color: scheme.onPrimary,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 9-R13: dua ruas cincin logo yang besar & samar di pojok kanan atas dan kiri
/// bawah. Satu [warna], tanpa gradasi.
class _PelukisPojok extends CustomPainter {
  const _PelukisPojok(this.warna);

  final Color warna;

  /// Diameter cincinnya terhadap sisi terpendek layar.
  static const _porsi = 1.1;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide * _porsi;
    final tebal = d * PelukisLogoSirkel.rasioTebal;
    final garis = Paint()
      ..color = warna
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..strokeCap = StrokeCap.round;
    canvas.clipRect(Offset.zero & size);
    void ruas(Offset pusat, double tengah) => canvas.drawArc(
      Rect.fromCircle(center: pusat, radius: (d - tebal) / 2),
      tengah - PelukisLogoSirkel.sapuanRuas / 2,
      PelukisLogoSirkel.sapuanRuas,
      false,
      garis,
    );
    // Berpusat di pojoknya, jadi yang terlihat hanya ruas yang menghadap layar.
    ruas(Offset(size.width, 0), math.pi * 3 / 4);
    ruas(Offset(0, size.height), -math.pi / 4);
  }

  @override
  bool shouldRepaint(_PelukisPojok lama) => lama.warna != warna;
}
