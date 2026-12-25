import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import 'cincin_latar.dart';
import 'gambar_matang.dart';
import 'gerak_diam.dart';
import 'kaca_buram.dart';
import 'lingkup_latar.dart';

/// 9-J8: gambar nyata (sampul mata kuliah, avatar, ilustrasi) yang diburamkan
/// besar sebagai latar, ditutup lapisan warna permukaan tembus pandang agar
/// teks di atasnya terbaca. Bukan gradasi: warnanya berasal dari gambarnya.
///
/// Kinerja: di aplikasi, blur, nada, dan lapisannya dimatangkan sekali menjadi
/// satu gambar kecil ([GambarMatang]). Cadangannya (di test, atau bila gagal)
/// `ImageFiltered` pada gambar selebar [lebarCache] piksel; hasilnya sama.
///
/// "Kurangi transparansi" menggantinya dengan warna [warna] solid.
class LatarBuram extends StatelessWidget {
  const LatarBuram({
    super.key,
    required this.path,
    this.warna,
    this.alfa,
    this.pekat = false,
    this.nadaGambar,
    this.sigma = kekuatanBlur,
    this.cincin,
    this.saatMatang,
  });

  /// Path aset dari `AppAssets`; kosong = latar solid.
  final String path;

  /// Lapisan permukaan di atas gambar; null = surface.
  final Color? warna;

  /// Kepekatan lapisan; null = [alfaTerang] / [alfaGelap] ([alfaPekat] bila
  /// [pekat]).
  final double? alfa;

  /// true = untuk area yang juga memuat teks atau tautan berwarna primary
  /// (kartu identitas Profil, Masuk, Daftar): primary & error ≥ 4,5:1 di atas
  /// gambar apa pun.
  final bool pekat;

  /// 9-J15: nada gambar khusus ([LatarHalaman]); null = [nada].
  final NadaKaca? nadaGambar;

  /// Kekuatan blur (sigma, piksel logis).
  final double sigma;

  /// 9-J17: cincin di atas gambarnya ([LatarHalaman]); null = tanpa cincin.
  final CincinLatar? cincin;

  /// 9-J17: penerima gambar matangnya untuk alas kaca; lihat
  /// [TampilanMatang.saatSiap]. null = gambarnya tidak dibagikan.
  final void Function(ResepLatar resep, PasanganMatang gambar)? saatMatang;

  /// Lapisan permukaan: onSurface & onSurfaceVariant tetap ≥ 4,5:1 di atas
  /// sampul & avatar paling gelap dan paling terang (diuji di jelajah_test).
  /// 9-J10: 0,74/0,84 → 0,55/0,65 agar gambarnya lebih terasa; selisihnya
  /// ditutup [nada].
  static const alfaTerang = 0.55;
  static const alfaGelap = 0.65;
  static const alfaPekat = 0.65;

  /// 9-J10: nada gambar di bawah lapisan permukaan (lihat [NadaKaca]).
  static NadaKaca nada(Brightness kecerahan, {bool pekat = false}) =>
      kecerahan == Brightness.dark
      ? _nadaGelap
      : pekat
      ? _nadaPekatTerang
      : _nadaTerang;
  static const _nadaTerang = NadaKaca(rentang: 1, kejenuhan: 1);
  static const _nadaPekatTerang = NadaKaca(rentang: 0.36, angkat: 0.64);
  static const _nadaGelap = NadaKaca(rentang: 0.70);

  static const kekuatanBlur = 28.0;

  /// Lebar gambar saat didekode: cukup untuk gambar yang diburamkan.
  static const lebarCache = GambarMatang.lebarAsal;

  /// Gambar diperbesar sedikit agar tepi buramnya berada di luar area latar.
  static const _skala = GambarMatang.skala;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dasar = warna ?? scheme.surface;
    if (path.isEmpty || context.kurangiTransparansi) {
      return ColoredBox(color: dasar);
    }
    final kepekatan =
        alfa ??
        (pekat
            ? alfaPekat
            : scheme.brightness == Brightness.dark
            ? alfaGelap
            : alfaTerang);

    final nadanya = nadaGambar ?? nada(scheme.brightness, pekat: pekat);
    final cincinnya = cincin;

    final gambar = ImageFiltered(
      imageFilter: nadanya.saringan(sigma, tepi: TileMode.clamp),
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        cacheWidth: lebarCache,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) =>
            ColoredBox(color: scheme.surfaceContainerHighest),
      ),
    );

    final caraLama = RepaintBoundary(
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.scale(scale: _skala, child: gambar),
            ColoredBox(color: dasar.withValues(alpha: kepekatan)),
            if (cincinnya != null)
              CustomPaint(painter: PelukisCincinLatar(cincinnya)),
          ],
        ),
      ),
    );
    if (!GambarMatang.diizinkan) return IgnorePointer(child: caraLama);

    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, batas) => batas.biggest.isEmpty
            ? ColoredBox(color: dasar)
            : TampilanMatang(
                resep: (
                  path: path,
                  tema: scheme.brightness,
                  warna: dasar,
                  alfa: kepekatan,
                  nada: (
                    rentang: nadanya.rentang,
                    angkat: nadanya.angkat,
                    kejenuhan: nadanya.kejenuhan,
                  ),
                  sigma: sigma,
                  ukuran: GambarMatang.bulatkan(batas.biggest),
                  cincin: cincinnya,
                  berpasangan: saatMatang != null,
                ),
                cadangan: caraLama,
                saatSiap: saatMatang,
              ),
      ),
    );
  }
}

/// 9-J15: latar satu layar penuh di belakang isi sebuah halaman ([child]): gambar
/// nyata yang diburamkan besar, lebih berwarna dari aslinya, ditutup lapisan
/// surface. Di atasnya isi halaman memakai "kaca isi" (BahanIsi), sehingga kartu
/// terlihat seperti kaca tanpa memburamkan apa pun lagi.
///
/// Diam di tempat; hanya bergeser [porsiGulir] × guliran, paling jauh
/// [geserMaks]. Gambarnya sudah matang ([GambarMatang]), jadi yang bekerja saat
/// digulir hanya Transform.
///
/// 9-J17: di atas gambarnya ada dua cincin besar logo Sirkel ([cincin]). Cincin
/// itu bergerak lebih lambat daripada kartu, dan kartu & tombol membelokkannya
/// di tepi (gambarnya dibagikan lewat [LingkupLatar]), sehingga kacanya terasa
/// cair.
///
/// Di bawah gambarnya selalu ada surface yang pekat, jadi halaman di bawah route
/// ini tidak pernah terlihat tembus selama transisi atau zoom kartu.
///
/// Dipasang satu kali per halaman, di pembungkus route (AppRoutes) dan di
/// MainShell (gambarnya mengikuti tab). Layar tidak memasangnya sendiri.
///
/// Dasar: Apple HIG (Materials) — bahan tembus pandang butuh isi di baliknya;
/// warnanya datang dari sampul yang sedang relevan, bukan gradasi hias.
class LatarHalaman extends StatefulWidget {
  const LatarHalaman({
    super.key,
    required this.path,
    this.kunci,
    this.cincin = true,
    required this.child,
  });

  /// Path aset gambar latarnya (lihat `gambar_latar.dart`).
  final String path;

  /// Pembeda isi yang bergantian di halaman yang sama (tab MainShell): geseran
  /// latar disimpan per kunci, seperti posisi gulirnya.
  final Object? kunci;

  /// 9-J17: false = tanpa cincin, untuk halaman bacaan (Pembaca).
  final bool cincin;
  final Widget child;

  /// Kepekatan lapisan surface di atas gambarnya. 9-J17: 0,60 → 0,68 dan 0,80 →
  /// 0,86, mengimbangi busur cincin di atasnya: onSurfaceVariant tetap ≥ 4,5:1
  /// tepat di atas busur (0,66 hanya 4,42 di sampul statistika).
  static const alfaTerang = 0.68;
  static const alfaGelap = 0.86;

  /// 9-J17: kepekatan busur cincin. 9-J18: 0,165 → 0,20 dan 0,11 → 0,12, karena
  /// warnanya kini lebih terang; tidak boleh lebih kuat, agar halamannya bersih.
  static const alfaCincinTerang = 0.20;
  static const alfaCincinGelap = 0.12;

  /// Gambarnya 1,7 kali lebih berwarna; terang-gelapnya tidak ditekan, karena
  /// lapisan surface-nya yang menjaga keterbacaan teks.
  static const nada = NadaKaca(rentang: 1, kejenuhan: 1.7);

  /// Kekuatan blur untuk layar seukuran [layar]. Gambarnya diperbesar mengikuti
  /// layar, jadi di layar yang lebih panjang dari 800 px blurnya ikut membesar;
  /// tanpa ini bagian gelap gambarnya kembali tegas dan onSurfaceVariant turun di
  /// bawah 4,5:1.
  static double sigmaUntuk(Size layar) =>
      LatarBuram.kekuatanBlur * math.max(1, layar.longestSide / 800);

  /// 9-J17: 0,12 → 0,25 dan 48 → 96, agar tekukan di tepi kartu terlihat
  /// berjalan saat digulir.
  static const porsiGulir = 0.25;
  static const geserMaks = 96.0;

  /// Cincin dengan warna logo yang dilembutkan (9-J18: peran sendiri di
  /// [WarnaSirkel]): kuning, indigo, dan ungu.
  static CincinLatar cincinUntuk(ColorScheme scheme, WarnaSirkel warna) => (
    kuning: warna.cincinKuning,
    indigo: warna.cincinIndigo,
    ungu: warna.cincinUngu,
    alfa: scheme.brightness == Brightness.dark
        ? alfaCincinGelap
        : alfaCincinTerang,
    ruangBawah: geserMaks,
  );

  /// Kepekatan lapisan surface pada tema [kecerahan].
  static double alfa(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? alfaGelap : alfaTerang;

  /// Geseran latar untuk isi yang tergulir sejauh [gulir] px.
  static double geserUntuk(double gulir) =>
      (gulir * porsiGulir).clamp(0.0, geserMaks);

  @override
  State<LatarHalaman> createState() => _LatarHalamanState();
}

class _LatarHalamanState extends State<LatarHalaman>
    with SingleTickerProviderStateMixin {
  final _geser = ValueNotifier<double>(0);
  final _tersimpan = <Object?, double>{};
  final _kunciKotak = GlobalKey();

  /// 9-J17: gambar latar untuk alas kaca di halaman ini.
  late final LatarMatang _matang;
  Brightness? _tema;

  @override
  void initState() {
    super.initState();
    _matang = LatarMatang(
      vsync: this,
      kotak: () {
        final kotak = _kunciKotak.currentContext?.findRenderObject();
        return kotak is RenderBox ? kotak : null;
      },
      ruangBawah: LatarHalaman.geserMaks,
      geserAsli: _geser,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Gambar tema lama tidak dibelokkan kartu bertema baru.
    final tema = Theme.of(context).brightness;
    if (_tema != null && _tema != tema) _matang.lepas();
    _tema = tema;
  }

  void _saatMatang(ResepLatar resep, PasanganMatang gambar) {
    // Halaman yang sedang memudar pergi (pindah tab) tidak ikut memasang.
    if (resep.path != widget.path || resep.tema != _tema) {
      gambar.dispose();
      return;
    }
    _matang.pasang(
      gambar,
      lama: _matang.diam ? Duration.zero : AppMotion.latarMuncul,
    );
  }

  @override
  void didUpdateWidget(LatarHalaman oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kunci != widget.kunci) {
      _geser.value = _tersimpan[widget.kunci] ?? 0;
    }
  }

  /// Hanya guliran utama halaman: vertikal dan setinggi lebih dari separuh
  /// halamannya (bukan carousel atau daftar kecil di dalam kartu).
  ///
  /// Daftar yang ternyata lebih pendek dari perkiraannya kembali ke ujungnya
  /// sendiri, dan memberi tahu di tengah layout. Saat itu ukuran halaman ini
  /// belum boleh dibaca, jadi ditunda sampai frame itu selesai.
  bool _pantauGulir(ScrollNotification n) {
    final posisi = n.metrics;
    if (posisi.axis != Axis.vertical) return false;
    final penjadwal = SchedulerBinding.instance;
    if (penjadwal.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      penjadwal.addPostFrameCallback((_) {
        if (mounted) _geserLatar(posisi);
      });
    } else {
      _geserLatar(posisi);
    }
    return false;
  }

  void _geserLatar(ScrollMetrics posisi) {
    final tinggi = context.size?.height ?? 0;
    if (posisi.viewportDimension <= tinggi / 2) return;
    _geser.value = _tersimpan[widget.kunci] = LatarHalaman.geserUntuk(
      posisi.pixels,
    );
  }

  @override
  void dispose() {
    _matang.dispose();
    _geser.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final scheme = tema.colorScheme;
    final warna = tema.extension<WarnaSirkel>();
    final diam = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _matang.diam = diam;
    // Umpan balik: gambar latar berganti dengan pudar silang (pindah tab).
    final latar = AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.panjang),
      layoutBuilder: (sekarang, sebelumnya) =>
          Stack(fit: StackFit.expand, children: [...sebelumnya, ?sekarang]),
      child: LatarBuram(
        key: ValueKey(widget.path),
        path: widget.path,
        alfa: LatarHalaman.alfa(scheme.brightness),
        nadaGambar: LatarHalaman.nada,
        sigma: LatarHalaman.sigmaUntuk(MediaQuery.sizeOf(context)),
        cincin: widget.cincin && warna != null
            ? LatarHalaman.cincinUntuk(scheme, warna)
            : null,
        saatMatang: _saatMatang,
      ),
    );
    return Stack(
      key: _kunciKotak,
      fit: StackFit.expand,
      children: [
        ColoredBox(color: scheme.surface),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          // Cadangan di bawah layar: tepinya tidak terlihat saat bergeser.
          bottom: -LatarHalaman.geserMaks,
          child: ValueListenableBuilder<double>(
            valueListenable: _geser,
            // Hanya digeser: gambar matangnya tidak dibuat ulang.
            builder: (context, geser, latar) => Transform.translate(
              offset: Offset(0, diam ? 0 : -geser),
              child: latar,
            ),
            child: latar,
          ),
        ),
        NotificationListener<ScrollNotification>(
          onNotification: _pantauGulir,
          child: LingkupLatar(latar: _matang, child: widget.child),
        ),
      ],
    );
  }
}

/// 9-J8: panel kaca di atas gambarnya sendiri: [LatarBuram] + cahaya kaca +
/// [child]. Tampak seperti kaca di atas gambar tanpa biaya BackdropFilter.
/// Dipakai kartu identitas Profil (avatar) dan pratinjau Buat sirkel (sampul yang
/// sedang dipilih): gambarnya berbeda dari LatarHalaman di belakangnya.
class PanelKacaGambar extends StatelessWidget {
  const PanelKacaGambar({
    super.key,
    required this.path,
    required this.child,
    this.warna,
    this.pekat = false,
    this.bentuk = bentukKartu,
    this.hanyut = false,
  });

  final String path;
  final Widget child;
  final Color? warna;

  /// Lihat [LatarBuram.pekat].
  final bool pekat;
  final ShapeBorder bentuk;

  /// 9-R10: true = gambarnya hanyut sangat pelan saat layar diam ([GerakDiam]).
  final bool hanyut;

  static const bentukKartu = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusM)),
  );

  @override
  Widget build(BuildContext context) {
    // Umpan balik: gambar latar berganti dengan pudar silang (sampul baru
    // dipilih di Buat sirkel).
    final latar = AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      layoutBuilder: (sekarang, sebelumnya) =>
          Stack(fit: StackFit.expand, children: [...sebelumnya, ?sekarang]),
      child: LatarBuram(
        key: ValueKey(path),
        path: path,
        warna: warna,
        pekat: pekat,
      ),
    );
    // 9-J18: bayangannya di luar potongannya, seperti kartu lainnya.
    return BayanganKaca(
      bentuk: bentuk,
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: bentuk),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: hanyut
                  ? GerakDiam(ragam: RagamDiam.hanyut, child: latar)
                  : latar,
            ),
            // Lapisan tekan ListTile/InkWell di dalam panel tergambar di sini,
            // di atas gambar. 9-E16: tombolnya berada di atas gambar panel ini,
            // bukan di atas latar halaman, jadi tidak membelokkan latar itu.
            // 9-J18: kilaunya di atas gambar, di belakang isinya.
            KilauKaca(
              bentuk: bentuk,
              child: Material(
                type: MaterialType.transparency,
                child: LingkupLatar.tanpa(child),
              ),
            ),
            Positioned.fill(child: TepiCahaya(bentuk: bentuk)),
          ],
        ),
      ),
    );
  }
}
