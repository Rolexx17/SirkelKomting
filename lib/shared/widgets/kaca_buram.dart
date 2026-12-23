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
import 'lingkup_latar.dart';

/// 9-J8: ketebalan bahan kaca.
/// - [tipis]: panel kecil & tombol di atas gambar; paling bening. Isinya hanya
///   ikon & label onSurface/onSurfaceVariant (lihat [NadaKaca]).
/// - [tebal]: bar judul, bar aksi, dan pesan maskot.
/// - [lembar]: sheet, menu, dan Drawer; paling pekat karena berisi teks
///   panjang dan tombol berwarna primary/error.
///
/// 9-J13: kaca cair ([KacaBuram.cair]) memakai satu nada & kepekatan sendiri,
/// apa pun variannya.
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

  /// 9-J13: kaca cair. Rentangnya lebih lebar daripada kaca tipis dan hampir
  /// tanpa lapisan warna ([KacaBuram.alfaCair]), jadi kontras gambar di
  /// baliknya jauh lebih banyak tersisa. Hanya onSurface yang ≥ 4,5:1 di
  /// atasnya; onSurfaceVariant, primary, dan error TIDAK.
  static const cairTerang = NadaKaca(
    rentang: 0.49,
    angkat: 0.51,
    kejenuhan: 0.95,
  );
  static const cairGelap = NadaKaca(rentang: 0.36, kejenuhan: 0.80);

  /// Nada kaca cair pada tema [kecerahan].
  static NadaKaca untukCair(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? cairGelap : cairTerang;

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
       bayangan = false,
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
    this.bayangan = true,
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
    this.cair = false,
    this.bayangan = true,
    this.sorotSentuh = false,
    this.kekuatan = 1,
  }) : aktif = true,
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
       bayangan = false,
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

  /// Kepekatan khusus; null = dari [varian].
  final double? alfa;

  /// false = tanpa blur, untuk kaca di atas latar polos atau di atas gambar
  /// yang sudah diburamkan (LatarBuram): hasilnya sama, tanpa biaya blur.
  final bool buram;

  /// 9-J11: true = kaca cair ([KacaCair]): gambar di baliknya terlihat jelas
  /// dan tertekuk di tepinya. 9-J13: untuk kapsul tab, info singkat, FAB, tombol
  /// bulat, menu, dan pesan maskot; teks & ikonnya hanya onSurface.
  final bool cair;

  /// 9-J13: kaca cair berbayangan lembut satu lapis ([PelukisBayanganKaca]).
  /// false untuk menu, yang dipotong tepat di tepinya.
  final bool bayangan;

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

  /// 9-J13: kaca cair hampir tanpa lapisan warna; keterbacaannya dari
  /// [NadaKaca.untukCair].
  static const alfaCair = 0.04;

  /// Kepekatan [varian] (sama di tema terang & gelap).
  static double alfaVarian(VarianKaca varian) => switch (varian) {
    VarianKaca.tipis => alfaTipis,
    VarianKaca.tebal => alfaTebal,
    VarianKaca.lembar => alfaLembar,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final solid = context.kurangiTransparansi;
    final dasar = warna ?? scheme.surface;
    final kepekatan =
        alfa ??
        (!buram
            ? alfaPolos
            : cair
            ? alfaCair
            : alfaVarian(varian));
    final hadir = kekuatan.clamp(0.0, 1.0);
    Color sekuat(Color warna) =>
        hadir == 1 ? warna : warna.withValues(alpha: warna.a * hadir);
    // Lebar 0 = garis rambut: satu piksel fisik di layar mana pun.
    final garis = BorderSide(color: sekuat(scheme.outlineVariant), width: 0);
    final tepi = bentuk;
    // 9-J13: kaca cair yang sedang tampil menggambar tepinya sendiri.
    final cairTampil = cair && tepi != null && buram && !solid && hadir > 0;
    final (terang, _) = TepiCahaya.warna(scheme, cair: cairTampil);
    final barKilau = aktif && buram && !solid && (garisAtas || garisBawah);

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
      final nadanya =
          nada ??
          (cairTampil
              ? NadaKaca.untukCair(scheme.brightness)
              : NadaKaca.untuk(varian, scheme.brightness));
      final biasa = BackdropFilter.grouped(
        enabled: aktif,
        filter: nadanya.saringan(
          cairTampil ? KacaCair.sigmaCadangan : kekuatanBlur,
          kekuatan: hadir,
        ),
        child: latar,
      );
      latar = tepi == null || !cairTampil
          ? biasa
          : _LatarCair(
              bentuk: tepi,
              nada: nadanya,
              terang: terang,
              hadir: hadir,
              // Cadangan tanpa shader: tepinya digambar pelukis yang sama.
              biasa: Stack(
                fit: StackFit.expand,
                children: [
                  biasa,
                  TepiCahaya(bentuk: tepi, kekuatan: hadir, cair: true),
                ],
              ),
              child: latar,
            );
    }

    // P6: Stack. passthrough: ukuran kaca = ukuran child, seperti tanpa kaca.
    Widget isi = Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: latar),
        // 9-E16: di balik kaca ini bukan latar halaman, jadi tombol & kartu di
        // atasnya tidak membelokkan latar itu.
        if (child case final anak?) LingkupLatar.tanpa(anak),
        if (tepi != null && !cairTampil)
          Positioned.fill(
            child: TepiCahaya(bentuk: tepi, kekuatan: hadir),
          ),
        // 9-J13: bar selebar layar: kilau yang sama di sisi yang terlihat.
        if (tepi == null && barKilau)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: PelukisKilauBar(
                  atas: garisAtas,
                  bawah: garisBawah,
                  terang: sekuat(terang),
                  gelap: sekuat(scheme.scrim),
                ),
              ),
            ),
          ),
      ],
    );
    // 9-J13: kaca cair menjawab tekanan jari dengan geserannya, kecuali
    // induknya sudah memantau jari (TombolKaca).
    if (sorotSentuh || (cair && _LingkupTekan.maybeOf(context) == null)) {
      isi = SorotSentuh(aktif: !solid, cahaya: sorotSentuh, child: isi);
    }
    if (tepi == null) return ClipRect(child: isi);
    final arah = Directionality.maybeOf(context);
    final kaca = ClipPath(
      clipper: ShapeBorderClipper(shape: tepi, textDirection: arah),
      child: isi,
    );
    if (!cair) return kaca;
    return CustomPaint(
      painter: cairTampil && bayangan
          ? PelukisBayanganKaca(
              bentuk: tepi,
              warna: scheme.scrim.withValues(
                alpha: PelukisBayanganKaca.kepekatan(scheme.brightness) * hadir,
              ),
              arah: arah,
            )
          : null,
      child: kaca,
    );
  }
}

/// 9-J13: bayangan lembut SATU lapis di luar kaca cair, satu-satunya bayangan di
/// aplikasi. Di balik kacanya sendiri tidak digambar, karena kaca itu bening.
///
/// Dasar: kaca yang hampir tanpa warna kehilangan batasnya di atas latar polos;
/// bayangan tipis mengembalikan kesan mengambang tanpa menambah garis.
class PelukisBayanganKaca extends CustomPainter {
  const PelukisBayanganKaca({
    required this.bentuk,
    required this.warna,
    this.arah,
  });

  final ShapeBorder bentuk;
  final Color warna;
  final TextDirection? arah;

  static const buram = 7.0;
  static const turun = 3.0;
  static const alfaTerang = 0.12;
  static const alfaGelap = 0.25;

  static double kepekatan(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? alfaGelap : alfaTerang;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final kotak = Offset.zero & size;
    final jalur = bentuk.getOuterPath(kotak, textDirection: arah);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(kotak.inflate(buram * 3 + turun))
          ..addPath(jalur, Offset.zero),
      )
      ..drawPath(
        jalur.shift(const Offset(0, turun)),
        Paint()
          ..color = warna
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, buram),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(PelukisBayanganKaca lama) =>
      lama.bentuk != bentuk || lama.warna != warna || lama.arah != arah;
}

/// 9-J11: latar kaca cair bila [KacaCair.aktif] dan jatahnya masih ada
/// (9-J13: [KacaCair.maksBersamaan]); selain itu [biasa]. Selama halaman
/// masuk/keluar/ditarik atau Drawer terbuka juga [biasa]: letak kacanya saat itu
/// berubah di setiap frame tanpa digambar ulang, sedangkan shadernya bergantung
/// pada letak itu.
class _LatarCair extends StatefulWidget {
  const _LatarCair({
    required this.bentuk,
    required this.nada,
    required this.terang,
    required this.hadir,
    required this.biasa,
    required this.child,
  });

  final ShapeBorder bentuk;
  final NadaKaca nada;
  final Color terang;
  final double hadir;
  final Widget biasa;
  final Widget child;

  @override
  State<_LatarCair> createState() => _LatarCairState();
}

class _LatarCairState extends State<_LatarCair> {
  Animation<double>? _masuk;
  Animation<double>? _keluar;
  Animation<double>? _tekan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rute = ModalRoute.of(context);
    _masuk = rute?.animation;
    _keluar = rute?.secondaryAnimation;
    _tekan = _LingkupTekan.maybeOf(context);
    // Tab yang tidak terlihat (Visibility) dan halaman yang tertutup penuh
    // halaman lain (TickerMode mati) tidak memakai jatah.
    if (Visibility.of(context) && TickerMode.valuesOf(context).enabled) {
      KacaCair.minta(this);
    } else {
      KacaCair.lepas(this);
    }
  }

  @override
  void dispose() {
    KacaCair.lepas(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        KacaCair.siap,
        KacaCair.perubahanJatah,
        KacaCair.terhalang,
        _masuk,
        _keluar,
        _tekan,
      ]),
      builder: (context, _) {
        final tenang =
            !KacaCair.terhalang.value &&
            (_masuk?.isCompleted ?? true) &&
            (_keluar?.isDismissed ?? true);
        if (!tenang || !KacaCair.aktif || !KacaCair.punyaJatah(this)) {
          return widget.biasa;
        }
        return _FilterCair(
          bentuk: widget.bentuk,
          nada: widget.nada,
          terang: widget.terang,
          hadir: widget.hadir,
          belok: 1 + KacaCair.tambahTekan * (_tekan?.value ?? 0),
          layar: MediaQuery.sizeOf(context),
          rasio: MediaQuery.devicePixelRatioOf(context),
          child: widget.child,
        );
      },
    );
  }
}

class _FilterCair extends SingleChildRenderObjectWidget {
  const _FilterCair({
    required this.bentuk,
    required this.nada,
    required this.terang,
    required this.hadir,
    required this.belok,
    required this.layar,
    required this.rasio,
    required super.child,
  });

  final ShapeBorder bentuk;
  final NadaKaca nada;
  final Color terang;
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
        lama.terang != baru.terang ||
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

  /// Sudut sisi kiri & kanan (pesan maskot hanya membulat di kiri).
  (double, double) get _radius {
    final sudut = sudutKaca(_atur.bentuk, size);
    return (sudut.topLeft.x, sudut.topRight.x);
  }

  void _pantau() {
    if (_memantau) return;
    _memantau = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _memantau = false;
      if (!attached || !hasSize) return;
      if (_baca() != _kotak) markNeedsPaint();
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
    _kotak = _baca();
    final (radiusKiri, radiusKanan) = _radius;
    final layar = _atur.layar * _atur.rasio;
    final kunci = (
      _kotak,
      layar,
      radiusKiri,
      radiusKanan,
      _atur.nada,
      _atur.terang,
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
        radiusKiri: radiusKiri,
        radiusKanan: radiusKanan,
        nada: _atur.nada,
        terang: _atur.terang,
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

/// 9-J17: bentuk yang hanya menempati sebagian kotaknya (tombol yang sedang
/// menyusut menjadi lingkaran), sehingga alas kacanya ikut menyusut.
abstract interface class BentukBerkotak {
  /// Bagian [rect] yang benar-benar tergambar.
  Rect kotak(Rect rect);
}

/// Bagian [rect] yang ditempati kaca [bentuk].
Rect kotakKaca(ShapeBorder bentuk, Rect rect) => switch (bentuk) {
  final BentukBerkotak b => b.kotak(rect),
  _ => rect,
};

/// Sudut setiap pojok kaca [bentuk] seukuran [ukuran], sudah dibatasi setengah
/// sisi terpendeknya. Selain persegi membulat dianggap kapsul/lingkaran.
BorderRadius sudutKaca(ShapeBorder bentuk, Size ukuran, {TextDirection? arah}) {
  final maks = ukuran.shortestSide / 2;
  final asal = switch (bentuk) {
    RoundedRectangleBorder(:final borderRadius) => borderRadius,
    BentukKaca(:final borderRadius) => borderRadius,
    _ => null,
  };
  if (asal == null) return BorderRadius.all(Radius.circular(maks));
  final sudut = asal.resolve(arah ?? TextDirection.ltr);
  Radius batasi(Radius r) => Radius.circular(math.min(r.x, maks));
  return BorderRadius.only(
    topLeft: batasi(sudut.topLeft),
    topRight: batasi(sudut.topRight),
    bottomRight: batasi(sudut.bottomRight),
    bottomLeft: batasi(sudut.bottomLeft),
  );
}

/// 9-J8: garis tepi kaca: terang di kiri atas, redup di kanan bawah, seolah
/// cahaya datang dari atas. 9-J13: terangnya mengikuti arah setiap bagian tepi
/// ([CahayaKaca]), ditambah kilau di sisi dalamnya. Tidak menerima sentuhan dan
/// tidak menambah ukuran.
class TepiCahaya extends StatelessWidget {
  const TepiCahaya({
    super.key,
    required this.bentuk,
    this.kekuatan = 1,
    this.cair = false,
  });

  final ShapeBorder bentuk;

  /// 9-R11: kepekatan garis (0–1), mengikuti [KacaBuram.kekuatan].
  final double kekuatan;

  /// true = tepi kaca cair (cadangan shadernya); lihat [warna].
  final bool cair;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (terang, redup) = warna(scheme, cair: cair);
    Color sekuat(Color warna) =>
        kekuatan == 1 ? warna : warna.withValues(alpha: warna.a * kekuatan);
    return IgnorePointer(
      child: CustomPaint(
        painter: PelukisTepiCahaya(
          bentuk: bentuk,
          terang: sekuat(terang),
          redup: sekuat(redup),
          gelap: sekuat(scheme.scrim),
          arah: Directionality.maybeOf(context),
        ),
      ),
    );
  }

  /// Warna garis tepi yang menghadap cahaya & yang tidak, untuk [scheme].
  ///
  /// [cair]: yang tidak menghadap cahaya tinggal [CahayaKaca.sisa], karena
  /// batasnya sudah ditegaskan bayangan. Kaca biasa tidak berbayangan, jadi di
  /// tema terang sisi itu tetap garis tipis abu-abu.
  static (Color terang, Color redup) warna(
    ColorScheme scheme, {
    bool cair = false,
  }) {
    final gelap = scheme.brightness == Brightness.dark;
    final terang = gelap
        ? scheme.onSurface.withValues(alpha: 0.56)
        : scheme.surfaceContainerLowest;
    return (
      terang,
      gelap || cair
          ? terang.withValues(alpha: terang.a * CahayaKaca.sisa)
          : scheme.outlineVariant.withValues(alpha: 0.80),
    );
  }
}

/// Pelukis [TepiCahaya]: garis setebal 1 px yang paling terang di kiri atas,
/// kilau ±5 px di dalam sisi yang menghadap & membelakangi cahaya, dan gelap
/// tipis di dalam tepi kanan bawah. Publik agar warnanya bisa diperiksa di
/// test.
class PelukisTepiCahaya extends CustomPainter {
  const PelukisTepiCahaya({
    required this.bentuk,
    required this.terang,
    required this.redup,
    required this.gelap,
    this.arah,
    this.garisTepi = true,
  });

  final ShapeBorder bentuk;
  final Color terang;
  final Color redup;

  /// Warna gelap di dalam tepi kanan bawah; kepekatannya dari [CahayaKaca].
  final Color gelap;
  final TextDirection? arah;

  /// false = hanya kilau di sisi dalamnya; garis tepinya digambar yang lain.
  final bool garisTepi;

  static const tebal = 1.0;

  /// Banyak contoh arah di setiap pojok yang membulat.
  static const _contohPojok = 6;

  /// Warna garis di tepi yang mengarah ke [normal].
  Color garisPada(Offset normal) {
    final (:depan, :balik) = CahayaKaca.hadap(normal);
    if (depan > 0) return Color.lerp(redup, terang, depan)!;
    final pantulan = terang.withValues(
      alpha: terang.a * (CahayaKaca.sisa + CahayaKaca.pantulan),
    );
    return Color.lerp(redup, pantulan, balik)!;
  }

  /// Warna kilau & gelap sejauh [dalam] px dari tepi yang mengarah ke [normal].
  Color dalamPada(Offset normal, double dalam) {
    final (kilau: k, gelap: g) = CahayaKaca.diDalam(normal, dalam);
    final atas = terang.withValues(alpha: terang.a * k);
    if (g == 0) return atas;
    return Color.alphaBlend(atas, gelap.withValues(alpha: gelap.a * g));
  }

  /// Kuas yang warnanya bergantung pada arah tepi: sebuah sapuan melingkar dari
  /// titik tengah [kotak]. Setiap titik tepi punya satu sudut dari sana, dan
  /// arah tepinya di sudut itu diketahui, jadi hasilnya tepat untuk kapsul,
  /// lingkaran, dan persegi membulat.
  Paint _kuas(
    Rect kotak,
    BorderRadius sudut,
    Color Function(Offset normal) warnaPada,
  ) {
    final a = kotak.width / 2;
    final b = kotak.height / 2;
    final warna = <Color>[warnaPada(const Offset(1, 0))];
    final henti = <double>[0];
    // Searah jarum jam dari kanan: pojok kanan bawah, kiri bawah, kiri atas,
    // kanan atas. Di antara dua pojok arahnya tetap.
    final pojok = [
      (sudut.bottomRight.x, 1.0, 1.0),
      (sudut.bottomLeft.x, -1.0, 1.0),
      (sudut.topLeft.x, -1.0, -1.0),
      (sudut.topRight.x, 1.0, -1.0),
    ];
    for (final (i, (r, sx, sy)) in pojok.indexed) {
      for (var j = 0; j <= _contohPojok; j++) {
        final miring = (i + j / _contohPojok) * math.pi / 2;
        final normal = Offset(math.cos(miring), math.sin(miring));
        final titik = Offset(
          sx * (a - r) + r * normal.dx,
          sy * (b - r) + r * normal.dy,
        );
        var putar = math.atan2(titik.dy, titik.dx) / (2 * math.pi);
        // Pojok pertama berada di 0–¼ putaran, tiga lainnya setelahnya.
        if (putar < 0) putar += 1;
        // Pembulatan: tidak pernah mundur, dan pojok terakhir berakhir di 1.
        if (i == 3 && putar < 0.5) putar = 1;
        warna.add(warnaPada(normal));
        henti.add(math.max(henti.last, putar.clamp(0.0, 1.0)));
      }
    }
    warna.add(warna.first);
    henti.add(1);
    return Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..shader = ui.Gradient.sweep(kotak.center, warna, henti);
  }

  /// 9-J15: garis & kuas yang sudah dibuat, menurut ukuran, sudut, dan warnanya.
  /// Kartu sejenis di satu daftar berukuran sama, jadi sapuan warnanya cukup
  /// dibuat sekali. Yang paling lama dibuang setelah [maksTersimpan].
  static final _tersimpan = <Object, List<(RRect, Paint)>>{};
  static const maksTersimpan = 64;

  /// Banyak susunan garis yang sedang disimpan (untuk test).
  static int get jumlahTersimpan => _tersimpan.length;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide <= tebal) return;
    final kunci = (
      size,
      sudutKaca(bentuk, size, arah: arah),
      terang,
      redup,
      gelap,
      garisTepi,
    );
    var daftar = _tersimpan[kunci];
    if (daftar == null) {
      daftar = _garis(size);
      if (_tersimpan.length >= maksTersimpan) {
        _tersimpan.remove(_tersimpan.keys.first);
      }
      _tersimpan[kunci] = daftar;
    }
    for (final (kotak, kuas) in daftar) {
      canvas.drawRRect(kotak, kuas);
    }
  }

  List<(RRect, Paint)> _garis(Size size) {
    final daftar = <(RRect, Paint)>[];
    void garis(double dalam, Color Function(Offset normal) warnaPada) {
      final kotak = (Offset.zero & size).deflate(dalam);
      if (kotak.shortestSide <= tebal * 2) return;
      final sudut = _sudutDi(size, dalam);
      daftar.add((sudut.toRRect(kotak), _kuas(kotak, sudut, warnaPada)));
    }

    // Kilau: garis-garis 1 px yang makin redup ke arah dalam.
    for (var i = 1; i < CahayaKaca.lebarKilau; i++) {
      final dalam = i + tebal / 2;
      garis(dalam, (normal) => dalamPada(normal, dalam));
    }
    if (garisTepi) garis(tebal / 2, garisPada);
    return daftar;
  }

  /// Sudut [bentuk] seukuran [luar] setelah disusutkan [dalam] px, sehingga
  /// garisnya sejajar dengan tepi luarnya.
  BorderRadius _sudutDi(Size luar, double dalam) {
    final sudut = sudutKaca(bentuk, luar, arah: arah);
    Radius susut(Radius r) => Radius.circular(math.max(0, r.x - dalam));
    return BorderRadius.only(
      topLeft: susut(sudut.topLeft),
      topRight: susut(sudut.topRight),
      bottomRight: susut(sudut.bottomRight),
      bottomLeft: susut(sudut.bottomLeft),
    );
  }

  @override
  bool shouldRepaint(PelukisTepiCahaya lama) =>
      lama.bentuk != bentuk ||
      lama.terang != terang ||
      lama.redup != redup ||
      lama.gelap != gelap ||
      lama.arah != arah ||
      lama.garisTepi != garisTepi;
}

/// 9-J13: kilau [CahayaKaca] untuk bar kaca selebar layar, hanya di tepi yang
/// terlihat: tepi [atas] bar aksi menghadap cahaya, tepi [bawah] bar judul
/// membelakanginya. Garis rambutnya sendiri tetap dari [KacaBuram].
class PelukisKilauBar extends CustomPainter {
  const PelukisKilauBar({
    required this.atas,
    required this.bawah,
    required this.terang,
    required this.gelap,
  });

  final bool atas;
  final bool bawah;
  final Color terang;
  final Color gelap;

  @override
  void paint(Canvas canvas, Size size) {
    final pelukis = PelukisTepiCahaya(
      bentuk: const RoundedRectangleBorder(),
      terang: terang,
      redup: terang,
      gelap: gelap,
    );
    for (var i = 1; i < CahayaKaca.lebarKilau; i++) {
      final dalam = i + 0.5;
      void baris(Offset normal, double y) => canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 1),
        Paint()..color = pelukis.dalamPada(normal, dalam),
      );
      if (atas) baris(const Offset(0, -1), i.toDouble());
      if (bawah) baris(const Offset(0, 1), size.height - i - 1);
    }
  }

  @override
  bool shouldRepaint(PelukisKilauBar lama) =>
      lama.atas != atas ||
      lama.bawah != bawah ||
      lama.terang != terang ||
      lama.gelap != gelap;
}

/// Bentuk bertepi cahaya untuk widget Material yang menggambar latarnya sendiri
/// (9-R9: AlertDialog; 9-J15: kartu, tombol, chip, dan pil "kaca isi").
///
/// Garis tepi & kilaunya digambar [paint] dengan pelukis yang sama seperti kaca
/// lainnya ([PelukisTepiCahaya]), jadi tidak ada widget, filter, atau lapisan
/// tambahan: aman dipakai di item daftar.
class BentukKaca extends OutlinedBorder {
  /// Persegi membulat bersudut [borderRadius].
  const BentukKaca({
    super.side,
    required BorderRadiusGeometry this.borderRadius,
    required this.terang,
    required this.redup,
    required this.gelap,
  });

  /// Kapsul (lingkaran bila sisinya sama panjang).
  const BentukKaca.kapsul({
    super.side,
    required this.terang,
    required this.redup,
    required this.gelap,
  }) : borderRadius = null;

  const BentukKaca._({
    super.side,
    required this.borderRadius,
    required this.terang,
    required this.redup,
    required this.gelap,
  });

  /// null = kapsul.
  final BorderRadiusGeometry? borderRadius;

  /// Lihat [PelukisTepiCahaya].
  final Color terang;
  final Color redup;
  final Color gelap;

  bool get _bergaris => side.style != BorderStyle.none && side.width > 0;

  RRect _kotak(Rect rect, TextDirection? arah) =>
      sudutKaca(this, rect.size, arah: arah).toRRect(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_kotak(rect, textDirection));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path()
    ..addRRect(
      _kotak(rect, textDirection).deflate(math.max(side.strokeInset, 0)),
    );

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => canvas.drawRRect(_kotak(rect, textDirection), paint);

  /// Dengan [side] (misalnya kartu galat), garis itulah tepinya dan cahaya hanya
  /// menambah kilau di dalamnya.
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.save();
    canvas.translate(rect.left, rect.top);
    PelukisTepiCahaya(
      bentuk: this,
      terang: terang,
      redup: redup,
      gelap: gelap,
      arah: textDirection,
      garisTepi: !_bergaris,
    ).paint(canvas, rect.size);
    canvas.restore();
    if (_bergaris) {
      canvas.drawRRect(
        _kotak(rect, textDirection).deflate(side.width / 2),
        side.toPaint(),
      );
    }
  }

  @override
  BentukKaca copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      BentukKaca._(
        side: side ?? this.side,
        borderRadius: borderRadius ?? this.borderRadius,
        terang: terang,
        redup: redup,
        gelap: gelap,
      );

  @override
  BentukKaca scale(double t) => BentukKaca._(
    side: side.scale(t),
    borderRadius: borderRadius == null ? null : borderRadius! * t,
    terang: terang,
    redup: redup,
    gelap: gelap,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is BentukKaca ? _antara(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is BentukKaca ? _antara(this, b, t) : super.lerpTo(b, t);

  /// Kapsul ↔ persegi membulat tidak punya bentuk antara: berganti di tengah.
  static BentukKaca _antara(BentukKaca a, BentukKaca b, double t) =>
      BentukKaca._(
        side: BorderSide.lerp(a.side, b.side, t),
        borderRadius: a.borderRadius == null || b.borderRadius == null
            ? (t < 0.5 ? a : b).borderRadius
            : BorderRadiusGeometry.lerp(a.borderRadius, b.borderRadius, t),
        terang: Color.lerp(a.terang, b.terang, t)!,
        redup: Color.lerp(a.redup, b.redup, t)!,
        gelap: Color.lerp(a.gelap, b.gelap, t)!,
      );

  @override
  bool operator ==(Object other) =>
      other is BentukKaca &&
      other.side == side &&
      other.borderRadius == borderRadius &&
      other.terang == terang &&
      other.redup == redup &&
      other.gelap == gelap;

  @override
  int get hashCode => Object.hash(side, borderRadius, terang, redup, gelap);
}

/// 9-J8: cahaya lembut di titik jari saat [child] ditekan, memudar dalam
/// [AppMotion.sorot]. 9-J13: kaca cair di dalam [child] juga makin membelok
/// selama ditekan, lalu membal kembali saat dilepas ([_LingkupTekan]). Memakai
/// Listener sehingga tidak merebut ketukan. Diam bila [aktif] false atau gerak
/// dikurangi.
class SorotSentuh extends StatefulWidget {
  const SorotSentuh({
    super.key,
    this.aktif = true,
    this.cahaya = true,
    required this.child,
  });

  final bool aktif;

  /// false = tanpa cahaya di titik jari, hanya geseran kaca cairnya.
  final bool cahaya;
  final Widget child;

  @override
  State<SorotSentuh> createState() => _SorotSentuhState();
}

class _SorotSentuhState extends State<SorotSentuh>
    with TickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: AppMotion.sorot,
  );

  /// 0 = tidak ditekan, 1 = ditekan; unbounded karena pantulannya melewati 0.
  late final AnimationController _tekan = AnimationController.unbounded(
    vsync: this,
  );
  Offset _titik = Offset.zero;

  /// Pantulan geseran kaca saat dilepas, terhadap tambahan tekannya.
  static const _pantul = 0.35;

  bool get _bergerak =>
      widget.aktif &&
      AppMotion.durasi(context, AppMotion.sorot) != Duration.zero;

  void _turun(PointerDownEvent detail) {
    if (!_bergerak) return;
    if (widget.cahaya) {
      _titik = detail.localPosition;
      _kontrol.forward(from: 0);
    }
    // Cadangan tanpa shader tidak membelok, jadi tidak ada yang digerakkan.
    if (KacaCair.aktif) {
      _tekan.animateTo(1, duration: AppMotion.tekan, curve: AppMotion.kurva);
    }
  }

  void _lepas(PointerEvent _) {
    if (_tekan.value == 0 && !_tekan.isAnimating) return;
    if (!_bergerak) {
      _tekan.value = 0;
      return;
    }
    _tekan.animateWith(
      AppMotion.membal(awal: _tekan.value, akhir: 0, puncak: -_pantul),
    );
  }

  @override
  void dispose() {
    _tekan.dispose();
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: _turun,
      onPointerUp: _lepas,
      onPointerCancel: _lepas,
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
        child: _LingkupTekan(tekan: _tekan, child: widget.child),
      ),
    );
  }
}

/// 9-J13: seberapa kuat kaca ditekan (0–1, memantul saat dilepas), dari
/// [SorotSentuh] ke kaca cair di dalamnya.
class _LingkupTekan extends InheritedWidget {
  const _LingkupTekan({required this.tekan, required super.child});

  final Animation<double> tekan;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LingkupTekan>()?.tekan;

  @override
  bool updateShouldNotify(_LingkupTekan lama) => lama.tekan != tekan;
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
