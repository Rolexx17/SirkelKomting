import 'dart:math' as math;
import 'dart:ui' as ui show Gradient, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show BackdropFilterLayer, RenderProxyBox;
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/pengaturan_provider.dart';
import 'kaca_cair.dart';

/// 9-J8: ketebalan bahan kaca.
/// - [tipis]: kapsul navigasi, tombol bulat, dan FAB; paling bening. Isinya
///   hanya ikon & label onSurface/onSurfaceVariant (lihat [NadaKaca]).
/// - [tebal]: bar judul, bar aksi, dan pesan maskot.
/// - [lembar]: sheet, menu, dan Drawer; paling pekat karena berisi teks
///   panjang dan tombol berwarna primary/error.
enum VarianKaca { tipis, tebal, lembar }

/// 9-J10: nada warna isi di balik kaca. Dipasang sebagai matriks warna SETELAH
/// blur, sehingga kaca boleh jauh lebih bening tanpa mengorbankan teks:
/// - terang-gelap isi di baliknya dipersempit ke arah permukaan: di tema terang
///   diangkat ke arah putih ([angkat]), di tema gelap diredupkan;
/// - warnanya ([kejenuhan]) hampir tidak dikurangi, jadi sampul & kartu tetap
///   terlihat berwarna di balik kaca.
///
/// Dasar: keterbacaan ditentukan beda terang-gelap (WCAG), bukan warna. Karena
/// itu yang ditekan hanya terang-gelapnya.
@immutable
class NadaKaca {
  const NadaKaca({
    required this.rentang,
    this.angkat = 0,
    this.kejenuhan = _kejenuhanKaca,
  });

  /// Sisa rentang terang-gelap isi di belakang kaca (1 = tidak ditekan).
  final double rentang;

  /// Tambahan terang (0–1); [rentang] + [angkat] = 1 → putih tetap putih.
  final double angkat;

  /// Kekuatan warna isi di belakang kaca (1 = seperti aslinya).
  final double kejenuhan;

  static const _kejenuhanKaca = 0.90;

  /// Kaca tipis tema terang: onSurface & onSurfaceVariant ≥ 4,5:1 di atas isi
  /// apa pun. Teks primary/error tidak diletakkan di atasnya.
  static const tipisTerang = NadaKaca(rentang: 0.42, angkat: 0.58);

  /// Kaca tebal & lembar tema terang: primary & error juga ≥ 4,5:1.
  static const tebalTerang = NadaKaca(rentang: 0.22, angkat: 0.78);

  /// Tema gelap: satu nada untuk semua varian.
  static const gelap = NadaKaca(rentang: 0.42);

  /// Halaman di belakang dialog (tema terang): hampir rata, karena kartu
  /// dialognya sendiri tembus pandang di atasnya.
  static const dialogTerang = NadaKaca(rentang: 0.12, angkat: 0.88);

  /// Nada untuk kaca [varian] pada tema [kecerahan].
  static NadaKaca untuk(VarianKaca varian, Brightness kecerahan) =>
      kecerahan == Brightness.dark
      ? gelap
      : varian == VarianKaca.tipis
      ? tipisTerang
      : tebalTerang;

  /// Bobot terang tiap kanal warna (Rec. 709).
  static const _merah = 0.2126, _hijau = 0.7152, _biru = 0.0722;

  /// (rentang, angkat, kejenuhan) pada [kekuatan] 0–1; 0 = warna apa adanya.
  (double, double, double) _pada(double kekuatan) => (
    1 + (rentang - 1) * kekuatan,
    angkat * kekuatan,
    1 + (kejenuhan - 1) * kekuatan,
  );

  /// Matriks 4×5 untuk `ColorFilter.matrix`.
  List<double> matriks([double kekuatan = 1]) {
    final (r, a, k) = _pada(kekuatan);
    final sisa = r - k;
    final geser = a * 255;
    return [
      k + sisa * _merah, sisa * _hijau, sisa * _biru, 0, geser, //
      sisa * _merah, k + sisa * _hijau, sisa * _biru, 0, geser, //
      sisa * _merah, sisa * _hijau, k + sisa * _biru, 0, geser, //
      0, 0, 0, 1, 0, //
    ];
  }

  /// Hasil nada ini pada [warna] (rumus yang sama dengan [matriks]), untuk
  /// menghitung kontras di test.
  Color terapkan(Color warna) {
    final (r, a, k) = _pada(1);
    final terang = _merah * warna.r + _hijau * warna.g + _biru * warna.b;
    double kanal(double c) => (k * c + (r - k) * terang + a).clamp(0.0, 1.0);
    return warna.withValues(
      red: kanal(warna.r),
      green: kanal(warna.g),
      blue: kanal(warna.b),
    );
  }

  /// Blur lalu nada ini: isi yang diburamkan → warnanya disesuaikan.
  ui.ImageFilter saringan(
    double sigma, {
    double kekuatan = 1,
    TileMode? tepi,
  }) => ui.ImageFilter.compose(
    outer: ColorFilter.matrix(matriks(kekuatan)),
    inner: ui.ImageFilter.blur(
      sigmaX: sigma * kekuatan,
      sigmaY: sigma * kekuatan,
      tileMode: tepi,
    ),
  );
}

/// 9-J8: pengaturan "Kurangi transparansi" (seperti di iOS).
extension TransparansiContext on BuildContext {
  /// true = semua kaca menjadi bahan solid. Dipanggil di dalam build; bernilai
  /// false bila PengaturanProvider tidak terpasang (cuplikan widget di test).
  bool get kurangiTransparansi {
    final konteks = this;
    // P10: context.select — kaca hanya dibangun ulang saat pengaturan ini
    // berubah.
    return konteks.select<PengaturanProvider?, bool>(
      (p) => p?.kurangiTransparansi ?? false,
    );
  }
}

/// 9-J6: bahan kaca buram: isi di belakang [child] terlihat samar di bawah
/// lapisan warna permukaan. Satu-satunya tempat BackdropFilter di aplikasi.
///
/// 9-J8 (v2, "Liquid Glass"): empat lapisan, dari bawah ke atas:
/// 1. blur isi di belakangnya + lapisan warna tembus pandang ([VarianKaca]);
/// 2. [child];
/// 3. tepi cahaya: garis tipis terang di tepi atas/kiri dan redup di bawah,
///    sehingga kaca terasa punya ketebalan ([TepiCahaya]);
/// 4. sorot sentuh (opsional): cahaya lembut di titik jari, sekali.
///
/// Dasar: Apple HIG — kedalaman lewat bahan tembus pandang: pengguna tahu
/// masih ada isi di balik bar, tanpa bayangan. Warna di balik kaca selalu isi
/// nyata (kartu, sampul, avatar), bukan gradasi hias.
///
/// [aktif] false = latar solid tanpa blur dan tanpa garis (bar judul sebelum
/// halaman digulir). [child] selalu berada di tempat yang sama di pohon widget
/// saat [aktif] atau "Kurangi transparansi" berganti, sehingga state dan
/// GlobalKey di dalamnya aman (pelajaran 9.1b).
///
/// 9-J10: kaca jauh lebih bening (alfa ≤ 0,50). Keterbacaan teksnya dijaga
/// [NadaKaca], bukan oleh kepekatan lapisannya.
///
/// 9-R11: kaca TIDAK BOLEH dipudarkan dengan Opacity/FadeTransition. Di dalam
/// lapisan ber-opasitas < 1, BackdropFilter hanya memburamkan isi lapisan itu,
/// sehingga blurnya baru muncul tiba-tiba saat opasitas tepat 1. Pakai
/// [kekuatan] untuk memunculkan dan menghilangkannya.
///
/// Kinerja: memakai `BackdropFilter.grouped`, jadi kaca-kaca di bawah satu
/// [GrupKaca] (MainShell, Detail, Pembaca) berbagi satu kali pemburaman. Kaca yang
/// tidak punya apa pun untuk diburamkan memakai [buram] false.
class KacaBuram extends StatelessWidget {
  /// Bar selebar layar (persegi, tanpa tepi cahaya; tepinya garis rambut).
  const KacaBuram({
    super.key,
    this.child,
    this.aktif = true,
    this.varian = VarianKaca.tebal,
    this.warna,
    this.warnaDiam,
    this.garisAtas = false,
    this.garisBawah = false,
    this.kekuatan = 1,
  }) : bentuk = null,
       alfa = null,
       nada = null,
       buram = true,
       cair = false,
       sorotSentuh = false;

  /// Kaca tipis: tombol, chip, dan panel kecil di atas gambar.
  const KacaBuram.tipis({
    super.key,
    this.child,
    this.warna,
    this.alfa,
    ShapeBorder this.bentuk = const StadiumBorder(),
    this.buram = true,
    this.cair = false,
    this.sorotSentuh = false,
    this.kekuatan = 1,
  }) : varian = VarianKaca.tipis,
       nada = null,
       aktif = true,
       warnaDiam = null,
       garisAtas = false,
       garisBawah = false;

  /// Kaca tebal yang mengambang: kapsul navigasi, kartu form, kartu tur.
  const KacaBuram.tebal({
    super.key,
    this.child,
    this.warna,
    this.alfa,
    ShapeBorder this.bentuk = bentukLembar,
    this.varian = VarianKaca.tebal,
    this.buram = true,
    this.sorotSentuh = false,
    this.kekuatan = 1,
  }) : aktif = true,
       cair = false,
       nada = null,
       warnaDiam = null,
       garisAtas = false,
       garisBawah = false;

  /// 9-R9: memburamkan seluruh area di belakang dialog kaca, ditutup tirai
  /// [warna] sepekat [alfa]. 9-R11: blur & tirainya muncul bersama lewat
  /// [kekuatan]. Hanya dipasang bila transparansi tidak dikurangi.
  const KacaBuram.latar({
    super.key,
    required Color this.warna,
    required double this.alfa,
    required NadaKaca this.nada,
    this.kekuatan = 1,
  }) : child = null,
       aktif = true,
       varian = VarianKaca.lembar,
       warnaDiam = null,
       bentuk = null,
       buram = true,
       cair = false,
       sorotSentuh = false,
       garisAtas = false,
       garisBawah = false;

  final Widget? child;
  final bool aktif;
  final VarianKaca varian;

  /// Warna dasar kaca (dari colorScheme); null = surface.
  final Color? warna;

  /// Latar saat [aktif] false; null = [warna] solid.
  final Color? warnaDiam;

  /// Bentuk kaca yang mengambang; null = persegi penuh (bar).
  final ShapeBorder? bentuk;

  /// Kepekatan khusus, misalnya kaca bertint primary; null = dari [varian].
  final double? alfa;

  /// false = tanpa blur, untuk kaca di atas latar polos atau di atas gambar
  /// yang sudah diburamkan (LatarBuram): hasilnya sama, tanpa biaya blur.
  final bool buram;

  /// 9-J11: true = tepinya membelokkan gambar di belakangnya bila didukung
  /// ([KacaCair]). Hanya untuk kapsul tab, info singkat, dan FAB.
  final bool cair;

  /// true = cahaya lembut muncul di titik jari saat ditekan.
  final bool sorotSentuh;

  /// 9-R11: seberapa jauh kaca sudah hadir (0–1): blur, nada, lapisan warna,
  /// dan tepi cahayanya naik bersama. 0 = tidak terlihat dan tanpa filter.
  /// [child] tidak ikut memudar.
  final double kekuatan;

  /// Nada khusus; null = [NadaKaca.untuk] varian & temanya.
  final NadaKaca? nada;

  /// Garis rambut di tepi atas (bar aksi bawah) atau bawah (bar judul).
  final bool garisAtas;
  final bool garisBawah;

  /// Sudut kaca lembar (sheet, dialog, kartu mengambang).
  static const bentukLembar = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusXL)),
  );

  /// Kekuatan blur (sigma, piksel logis).
  static const kekuatanBlur = 20.0;

  /// Kepekatan lapisan warna. 9-J10: 0,60–0,84 → 0,36–0,50, sehingga warna isi
  /// di baliknya jelas terlihat. Kontras teks ≥ 4,5:1 dijaga [NadaKaca] dan
  /// diuji di jelajah_test di atas putih, hitam, dan sampul paling terang &
  /// gelap.
  static const alfaTipis = 0.36;
  static const alfaTebal = 0.44;
  static const alfaLembar = 0.50;

  /// Kaca tanpa blur ([buram] false) di atas latar polos: tidak ada yang perlu
  /// terlihat di baliknya, jadi lebih pekat agar kartunya tetap tampak.
  static const alfaPolos = 0.72;

  /// Kaca bertint primary dengan isi onPrimary (FAB, tombol Lanjut). Tetap
  /// pekat: warnanya sendiri yang membuat teks onPrimary terbaca.
  static const alfaTintTerang = 0.88;
  static const alfaTintGelap = 0.80;

  /// Kepekatan [varian] (sama di tema terang & gelap).
  static double alfaVarian(VarianKaca varian) => switch (varian) {
    VarianKaca.tipis => alfaTipis,
    VarianKaca.tebal => alfaTebal,
    VarianKaca.lembar => alfaLembar,
  };

  /// Kepekatan kaca bertint primary pada tema [kecerahan].
  static double alfaTint(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? alfaTintGelap : alfaTintTerang;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final solid = context.kurangiTransparansi;
    final dasar = warna ?? scheme.surface;
    final kepekatan = alfa ?? (buram ? alfaVarian(varian) : alfaPolos);
    final hadir = kekuatan.clamp(0.0, 1.0);
    Color sekuat(Color warna) =>
        hadir == 1 ? warna : warna.withValues(alpha: warna.a * hadir);
    // Lebar 0 = garis rambut: satu piksel fisik di layar mana pun.
    final garis = BorderSide(color: sekuat(scheme.outlineVariant), width: 0);
    final tepi = bentuk;

    Widget latar = AnimatedContainer(
      // Selama [kekuatan] dianimasikan dari luar, warnanya mengikuti langsung.
      duration: hadir < 1
          ? Duration.zero
          : AppMotion.durasi(context, AppMotion.pendek),
      curve: AppMotion.kurva,
      color: sekuat(
        !aktif
            ? warnaDiam ?? dasar
            : solid
            ? dasar
            : dasar.withValues(alpha: kepekatan),
      ),
      // foregroundDecoration: garis tidak menambah ukuran bar.
      foregroundDecoration: BoxDecoration(
        border: Border(
          top: aktif && garisAtas ? garis : BorderSide.none,
          bottom: aktif && garisBawah ? garis : BorderSide.none,
        ),
      ),
    );
    if (buram && !solid && hadir > 0) {
      final nadanya = nada ?? NadaKaca.untuk(varian, scheme.brightness);
      final biasa = BackdropFilter.grouped(
        enabled: aktif,
        filter: nadanya.saringan(kekuatanBlur, kekuatan: hadir),
        child: latar,
      );
      latar = !cair || tepi == null
          ? biasa
          : _LatarCair(
              bentuk: tepi,
              nada: nadanya,
              hadir: hadir,
              biasa: biasa,
              child: latar,
            );
    }

    // P6: Stack. passthrough: ukuran kaca = ukuran child, seperti tanpa kaca.
    Widget isi = Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: latar),
        ?child,
        if (tepi != null)
          Positioned.fill(
            child: TepiCahaya(bentuk: tepi, kekuatan: hadir),
          ),
      ],
    );
    if (sorotSentuh) isi = SorotSentuh(aktif: !solid, child: isi);
    return tepi == null
        ? ClipRect(child: isi)
        : ClipPath(
            clipper: ShapeBorderClipper(
              shape: tepi,
              textDirection: Directionality.maybeOf(context),
            ),
            child: isi,
          );
  }
}

/// 9-J11: latar kaca cair bila [KacaCair.aktif]; selain itu [biasa].
/// Pembelokannya mati selama halaman masuk/keluar atau Drawer terbuka, karena
/// letak kacanya saat itu berubah di setiap frame.
class _LatarCair extends StatelessWidget {
  const _LatarCair({
    required this.bentuk,
    required this.nada,
    required this.hadir,
    required this.biasa,
    required this.child,
  });

  final ShapeBorder bentuk;
  final NadaKaca nada;
  final double hadir;
  final Widget biasa;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rute = ModalRoute.of(context);
    final masuk = rute?.animation;
    final keluar = rute?.secondaryAnimation;
    return AnimatedBuilder(
      animation: Listenable.merge([
        KacaCair.siap,
        KacaCair.terhalang,
        masuk,
        keluar,
      ]),
      builder: (context, _) {
        if (!KacaCair.aktif) return biasa;
        final tenang =
            !KacaCair.terhalang.value &&
            (masuk?.isCompleted ?? true) &&
            (keluar?.isDismissed ?? true);
        return _FilterCair(
          bentuk: bentuk,
          nada: nada,
          hadir: hadir,
          belok: tenang ? 1 : 0,
          layar: MediaQuery.sizeOf(context),
          rasio: MediaQuery.devicePixelRatioOf(context),
          child: child,
        );
      },
    );
  }
}

class _FilterCair extends SingleChildRenderObjectWidget {
  const _FilterCair({
    required this.bentuk,
    required this.nada,
    required this.hadir,
    required this.belok,
    required this.layar,
    required this.rasio,
    required super.child,
  });

  final ShapeBorder bentuk;
  final NadaKaca nada;
  final double hadir;
  final double belok;
  final Size layar;
  final double rasio;

  @override
  _RenderFilterCair createRenderObject(BuildContext context) =>
      _RenderFilterCair(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFilterCair renderObject,
  ) => renderObject.atur(this);
}

/// Seperti RenderBackdropFilter, tetapi filternya bergantung pada letak kaca di
/// layar. Letaknya dibaca saat menggambar, dan diperiksa lagi setelah setiap
/// frame yang memang digambar (tanpa meminta frame baru), karena kaca bisa
/// bergeser bersama induknya tanpa digambar ulang.
class _RenderFilterCair extends RenderProxyBox {
  _RenderFilterCair(this._atur);

  _FilterCair _atur;
  Rect _kotak = Rect.zero;
  Object? _kunciFilter;
  ui.ImageFilter? _filter;
  bool _memantau = false;

  void atur(_FilterCair baru) {
    final lama = _atur;
    _atur = baru;
    if (lama.bentuk != baru.bentuk ||
        lama.nada != baru.nada ||
        lama.hadir != baru.hadir ||
        lama.belok != baru.belok ||
        lama.layar != baru.layar ||
        lama.rasio != baru.rasio) {
      markNeedsPaint();
    }
  }

  /// Kotak kaca di layar (piksel fisik, dibulatkan).
  Rect _baca() {
    final logis = MatrixUtils.transformRect(
      getTransformTo(null),
      Offset.zero & size,
    );
    double fisik(double n) => (n * _atur.rasio).roundToDouble();
    return Rect.fromLTRB(
      fisik(logis.left),
      fisik(logis.top),
      fisik(logis.right),
      fisik(logis.bottom),
    );
  }

  double get _radius => switch (_atur.bentuk) {
    RoundedRectangleBorder(:final borderRadius) =>
      borderRadius.resolve(TextDirection.ltr).topLeft.x,
    _ => size.shortestSide / 2,
  };

  void _pantau() {
    if (_memantau) return;
    _memantau = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _memantau = false;
      if (!attached || !hasSize) return;
      if (_atur.belok > 0 && _baca() != _kotak) markNeedsPaint();
      _pantau();
    });
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || size.isEmpty) {
      layer = null;
      return;
    }
    // Tanpa pembelokan letaknya tidak dipakai, jadi filternya tidak perlu
    // dibuat ulang selama halaman bergeser.
    if (_atur.belok > 0) _kotak = _baca();
    final layar = _atur.layar * _atur.rasio;
    final kunci = (
      _kotak,
      layar,
      _radius,
      _atur.nada,
      _atur.hadir,
      _atur.belok,
      KacaCair.periksa,
    );
    if (kunci != _kunciFilter) {
      _kunciFilter = kunci;
      _filter = KacaCair.saringan(
        kotak: _kotak,
        layar: Size(layar.width.roundToDouble(), layar.height.roundToDouble()),
        rasio: _atur.rasio,
        radius: _radius,
        nada: _atur.nada,
        hadir: _atur.hadir,
        belok: _atur.belok,
      );
    }
    final lama = layer;
    final lapisan = lama is BackdropFilterLayer ? lama : BackdropFilterLayer();
    lapisan.filter = _filter;
    context.pushLayer(lapisan, super.paint, offset);
    layer = lapisan;
    _pantau();
  }
}

/// 9-J8: kaca-kaca di bawah [child] yang tampil bersamaan dan tidak saling
/// menumpuk (bar atas, tombol, bar bawah) berbagi satu kali pemburaman layar.
/// Kuncinya disimpan di State, jadi tidak berganti saat halaman dibangun ulang.
class GrupKaca extends StatefulWidget {
  const GrupKaca({super.key, required this.child});

  final Widget child;

  @override
  State<GrupKaca> createState() => _GrupKacaState();
}

class _GrupKacaState extends State<GrupKaca> {
  final _kunci = BackdropKey();

  @override
  Widget build(BuildContext context) =>
      BackdropGroup(backdropKey: _kunci, child: widget.child);
}

/// 9-J8: garis tepi kaca: terang di kiri atas, redup di kanan bawah, seolah
/// cahaya datang dari atas. 9-J10: lebih tegas, dengan pantulan di kanan bawah
/// dan kilau tipis di dalam tepi atas (lihat [PelukisTepiCahaya]). Tidak
/// menerima sentuhan dan tidak menambah ukuran.
class TepiCahaya extends StatelessWidget {
  const TepiCahaya({super.key, required this.bentuk, this.kekuatan = 1});

  final ShapeBorder bentuk;

  /// 9-R11: kepekatan garis (0–1), mengikuti [KacaBuram.kekuatan].
  final double kekuatan;

  @override
  Widget build(BuildContext context) {
    final (terang, redup) = warna(Theme.of(context).colorScheme);
    Color sekuat(Color warna) =>
        kekuatan == 1 ? warna : warna.withValues(alpha: warna.a * kekuatan);
    return IgnorePointer(
      child: CustomPaint(
        painter: PelukisTepiCahaya(
          bentuk: bentuk,
          terang: sekuat(terang),
          redup: sekuat(redup),
          arah: Directionality.maybeOf(context),
        ),
      ),
    );
  }

  /// Warna ujung terang & redup garis tepi untuk [scheme].
  static (Color terang, Color redup) warna(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? (
          scheme.onSurface.withValues(alpha: 0.56),
          scheme.onSurface.withValues(alpha: 0.10),
        )
      : (
          scheme.surfaceContainerLowest,
          scheme.outlineVariant.withValues(alpha: 0.80),
        );
}

/// Pelukis [TepiCahaya]: garis terang di kiri atas yang meredup, pantulan
/// tipis di kanan bawah, dan kilau di sisi dalam tepi atas. Publik agar
/// warnanya bisa diperiksa di test.
class PelukisTepiCahaya extends CustomPainter {
  const PelukisTepiCahaya({
    required this.bentuk,
    required this.terang,
    required this.redup,
    this.arah,
  });

  final ShapeBorder bentuk;
  final Color terang;
  final Color redup;
  final TextDirection? arah;

  static const tebal = 1.0;

  /// Kepekatan pantulan kanan bawah & kilau dalam terhadap [terang].
  static const _pantulan = 0.45;
  static const _kilau = 0.40;

  /// Kilau berada sejauh ini di dalam tepi, dan habis setelah [_tinggiKilau].
  static const _jarakKilau = 1.5;
  static const _tinggiKilau = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide <= tebal) return;
    final kotak = (Offset.zero & size).deflate(tebal / 2);
    Color sebagian(double porsi) => terang.withValues(alpha: terang.a * porsi);
    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..shader = ui.Gradient.linear(
        kotak.topLeft,
        kotak.bottomRight,
        [terang, redup, redup, sebagian(_pantulan)],
        const [0, 0.45, 0.75, 1],
      );
    canvas.drawPath(bentuk.getOuterPath(kotak, textDirection: arah), garis);

    final dalam = kotak.deflate(_jarakKilau);
    if (dalam.shortestSide <= tebal * 2) return;
    final kilau = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..shader = ui.Gradient.linear(
        dalam.topCenter,
        dalam.topCenter + Offset(0, math.min(_tinggiKilau, dalam.height / 2)),
        [sebagian(_kilau), sebagian(0)],
      );
    canvas.drawPath(bentuk.getOuterPath(dalam, textDirection: arah), kilau);
  }

  @override
  bool shouldRepaint(PelukisTepiCahaya lama) =>
      lama.bentuk != bentuk ||
      lama.terang != terang ||
      lama.redup != redup ||
      lama.arah != arah;
}

/// 9-R9: bentuk kartu bertepi cahaya untuk widget Material yang menggambar
/// latarnya sendiri (AlertDialog), lihat [TepiCahaya].
class BentukKaca extends RoundedRectangleBorder {
  const BentukKaca({
    super.borderRadius,
    required this.terang,
    required this.redup,
  });

  final Color terang;
  final Color redup;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.save();
    canvas.translate(rect.left, rect.top);
    PelukisTepiCahaya(
      bentuk: RoundedRectangleBorder(borderRadius: borderRadius),
      terang: terang,
      redup: redup,
      arah: textDirection,
    ).paint(canvas, rect.size);
    canvas.restore();
  }

  @override
  BentukKaca copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      BentukKaca(
        borderRadius: borderRadius ?? this.borderRadius,
        terang: terang,
        redup: redup,
      );

  @override
  bool operator ==(Object other) =>
      other is BentukKaca &&
      other.borderRadius == borderRadius &&
      other.terang == terang &&
      other.redup == redup;

  @override
  int get hashCode => Object.hash(borderRadius, terang, redup);
}

/// 9-J8: cahaya lembut di titik jari saat [child] ditekan, memudar dalam
/// [AppMotion.sorot]. Memakai Listener sehingga tidak merebut ketukan. Diam
/// bila [aktif] false atau gerak dikurangi.
class SorotSentuh extends StatefulWidget {
  const SorotSentuh({super.key, this.aktif = true, required this.child});

  final bool aktif;
  final Widget child;

  @override
  State<SorotSentuh> createState() => _SorotSentuhState();
}

class _SorotSentuhState extends State<SorotSentuh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: AppMotion.sorot,
  );
  Offset _titik = Offset.zero;

  void _tekan(PointerDownEvent detail) {
    if (!widget.aktif) return;
    if (AppMotion.durasi(context, AppMotion.sorot) == Duration.zero) return;
    _titik = detail.localPosition;
    _kontrol.forward(from: 0);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: _tekan,
      child: AnimatedBuilder(
        animation: _kontrol,
        builder: (context, child) => CustomPaint(
          foregroundPainter: PelukisSorot(
            kemajuan: _kontrol.value,
            titik: _titik,
            // Terang di tema gelap, bernada primary di tema terang (cahaya
            // putih tidak terlihat di atas kaca terang).
            warna: scheme.brightness == Brightness.dark
                ? scheme.onSurface
                : scheme.primary,
          ),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Pelukis [SorotSentuh] pada [kemajuan] 0–1 (0 dan 1 = tidak menggambar).
class PelukisSorot extends CustomPainter {
  const PelukisSorot({
    required this.kemajuan,
    required this.titik,
    required this.warna,
  });

  final double kemajuan;
  final Offset titik;
  final Color warna;

  static const _jariJari = 90.0;
  static const _alfaPuncak = 0.20;

  /// Porsi durasi untuk muncul; sisanya memudar.
  static const _muncul = 0.25;

  /// Kepekatan cahaya saat ini.
  double get kepekatan => kemajuan <= 0 || kemajuan >= 1
      ? 0
      : _alfaPuncak *
            (kemajuan < _muncul
                ? kemajuan / _muncul
                : (1 - kemajuan) / (1 - _muncul));

  @override
  void paint(Canvas canvas, Size size) {
    if (kepekatan == 0) return;
    canvas.drawCircle(
      titik,
      _jariJari,
      Paint()
        ..shader = ui.Gradient.radial(titik, _jariJari, [
          warna.withValues(alpha: kepekatan),
          warna.withValues(alpha: 0),
        ]),
    );
  }

  @override
  bool shouldRepaint(PelukisSorot lama) =>
      lama.kemajuan != kemajuan || lama.titik != titik || lama.warna != warna;
}
