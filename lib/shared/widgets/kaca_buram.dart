import 'dart:math' as math;
import 'dart:ui' as ui show Gradient, ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show BackdropFilterLayer, RenderPhysicalShape, RenderProxyBox;
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../state/pengaturan_provider.dart';
import 'kaca_cair.dart';
import 'lingkup_latar.dart';

/// 9-J8: ketebalan bahan kaca.
/// - [tipis]: panel kecil & tombol di atas gambar; paling bening. Isinya hanya
///   ikon & label onSurface/onSurfaceVariant (lihat [NadaKaca]).
/// - [tebal]: rail dan kartu info denah. Pesan maskot memakai nadanya dengan
///   kepekatan sendiri ([KacaBuram.pesan], 9-C21).
/// - [lembar]: sheet, dialog, menu, Drawer, kartu tur, bar aksi, dan panel lantai
///   Denah; paling pekat karena berisi teks panjang dan tombol berwarna
///   primary/error.
///
/// 9-J13: kaca cair ([KacaBuram.cair]) memakai satu nada & kepekatan sendiri.
/// 9-J16: kecuali [lembar] yang cair, "permukaan besar": tepinya kaca cair,
/// tengahnya tetap bernada & sepekat lembar.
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

  /// 9-J13: kaca cair. Rentangnya lebih lebar daripada kaca tipis dan hampir
  /// tanpa lapisan warna ([KacaBuram.alfaCair]), jadi kontras gambar di
  /// baliknya jauh lebih banyak tersisa. Hanya onSurface yang ≥ 4,5:1 di
  /// atasnya; onSurfaceVariant, primary, dan error TIDAK.
  static const cairTerang = NadaKaca(
    rentang: 0.49,
    angkat: 0.51,
    kejenuhan: 0.95,
  );

  /// 9.16c: rentang 0,36 → 0,345, sehingga warna paling terang (hijau murni) pun
  /// ≥ 4,5:1 terhadap onSurface.
  static const cairGelap = NadaKaca(rentang: 0.345, kejenuhan: 0.80);

  /// 9-J21: kapsul tab & info singkat ([KacaBuram.navigasi]). Terang-gelap isi di
  /// baliknya ditekan lebih jauh daripada kaca cair lain, karena label di atasnya
  /// kecil dan selalu dibaca selagi isinya bergerak.
  static const navigasiTerang = NadaKaca(
    rentang: 0.36,
    angkat: 0.64,
    kejenuhan: 0.95,
  );
  static const navigasiGelap = NadaKaca(rentang: 0.34, kejenuhan: 0.80);

  /// Nada [KacaBuram.navigasi] pada tema [kecerahan].
  static NadaKaca untukNavigasi(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? navigasiGelap : navigasiTerang;

  /// 9-C18: tetesan di atas ikon tab ([KacaTetesan]): warnanya apa adanya, jadi
  /// kontras ikon & label di baliknya sama dengan sebelum tertutup.
  static const tetesan = NadaKaca(rentang: 1, kejenuhan: 1);

  /// 9-J16: tepi permukaan besar: di tengah-tengah antara kaca cair dan bagian
  /// tengahnya. Kaca cair penuh di sana memperlihatkan halaman yang diredupkan
  /// tirai sebagai pita keabu-abuan.
  static final tepiBesarTerang = antara(cairTerang, tebalTerang, 0.5);
  static final tepiBesarGelap = antara(cairGelap, gelap, 0.5);

  /// Nada tepi permukaan besar pada tema [kecerahan].
  static NadaKaca untukTepiBesar(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? tepiBesarGelap : tepiBesarTerang;

  /// Nada di antara [a] (t = 0) dan [b] (t = 1).
  static NadaKaca antara(NadaKaca a, NadaKaca b, double t) => NadaKaca(
    rentang: a.rentang + (b.rentang - a.rentang) * t,
    angkat: a.angkat + (b.angkat - a.angkat) * t,
    kejenuhan: a.kejenuhan + (b.kejenuhan - a.kejenuhan) * t,
  );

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
/// 1. blur isi di belakangnya + lapisan warna tembus pandang ([VarianKaca]),
///    dengan kilau di sisi yang menghadap cahaya (9-J18: di belakang isinya);
/// 2. [child];
/// 3. tepi cahaya: satu garis tipis, paling terang di kiri atas, sehingga kaca
///    terasa punya ketebalan ([TepiCahaya]);
/// 4. sorot sentuh (opsional): cahaya lembut di titik jari, sekali.
///
/// Dasar: Apple HIG — kedalaman lewat bahan tembus pandang: pengguna tahu
/// masih ada isi di balik bar, tanpa bayangan. Warna di balik kaca selalu isi
/// nyata (kartu, sampul, avatar), bukan gradasi hias.
///
/// 9-C18: selalu berbentuk dan mengambang; tidak ada lagi bar kaca selebar layar.
/// [child] selalu berada di tempat yang sama di pohon widget saat "Kurangi
/// transparansi" berganti, sehingga state dan GlobalKey di dalamnya aman
/// (pelajaran 9.1b).
///
/// 9-J10: kaca jauh lebih bening (alfa ≤ 0,55). Keterbacaan teksnya dijaga
/// [NadaKaca], bukan oleh kepekatan lapisannya.
///
/// 9-R11: kaca TIDAK BOLEH dipudarkan dengan Opacity/FadeTransition. Di dalam
/// lapisan ber-opasitas < 1, BackdropFilter hanya memburamkan isi lapisan itu,
/// sehingga blurnya baru muncul tiba-tiba saat opasitas tepat 1. Pakai
/// [kekuatan] untuk memunculkan dan menghilangkannya.
///
/// Kinerja: memakai `BackdropFilter.grouped`, jadi kaca-kaca di bawah satu
/// [GrupKaca] (MainShell, Detail, Pembaca) berbagi satu kali pemburaman.
class KacaBuram extends StatelessWidget {
  /// Kaca tipis: tombol, chip, dan panel kecil di atas gambar.
  const KacaBuram.tipis({
    super.key,
    this.child,
    this.warna,
    this.alfa,
    this.bentuk = const StadiumBorder(),
    this.cair = false,
    this.navigasi = false,
    this.bayangan = true,
    this.sorotSentuh = false,
    this.kekuatan = 1,
    this.tenang = true,
  }) : assert(cair || !navigasi, 'navigasi hanya untuk kaca cair'),
       varian = VarianKaca.tipis,
       abaikanHalangan = false,
       garisTepi = true,
       _pesan = false;

  /// Kaca tebal yang mengambang: kapsul navigasi, rail, kartu info denah.
  const KacaBuram.tebal({
    super.key,
    this.child,
    this.warna,
    this.alfa,
    this.bentuk = bentukLembar,
    this.varian = VarianKaca.tebal,
    this.cair = false,
    this.bayangan = true,
    this.sorotSentuh = false,
    this.kekuatan = 1,
    this.tenang = true,
    this.abaikanHalangan = false,
  }) : garisTepi = true,
       navigasi = false,
       _pesan = false;

  /// 9-C21: pesan maskot: kaca buram biasa yang SAMA dari frame pertama sampai
  /// terakhir, dan jauh lebih pekat ([alfaPesan]), karena pesannya hanya sebentar
  /// dan harus terbaca dalam sekali lirik. Putih di tema terang,
  /// surfaceContainerHigh di tema gelap; berbayangan lembut seperti kaca cair.
  const KacaBuram.pesan({
    super.key,
    this.child,
    this.kekuatan = 1,
    this.garisTepi = true,
  }) : varian = VarianKaca.tebal,
       bentuk = bentukPesan,
       bayangan = true,
       cair = false,
       navigasi = false,
       tenang = true,
       abaikanHalangan = false,
       warna = null,
       alfa = null,
       sorotSentuh = false,
       _pesan = true;

  /// 9-J16: permukaan besar yang berisi teks panjang (sheet, dialog, menu,
  /// Drawer, kartu tur, form Masuk & Daftar; 9-C18: bar aksi & panel lantai
  /// Denah): tepinya bening & tertekuk seperti
  /// kapsul tab, tengahnya buram & pekat. Isinya berjarak paling sedikit
  /// [AppSizes.tepiPermukaan] dari tepi; teks onSurface, onSurfaceVariant,
  /// primary, dan error ≥ 4,5:1 mulai 16 px ke dalam.
  const KacaBuram.permukaan({
    super.key,
    this.child,
    this.bentuk = bentukLembar,
    this.bayangan = true,
    this.kekuatan = 1,
    this.tenang = true,
    this.abaikanHalangan = false,
  }) : varian = VarianKaca.lembar,
       cair = true,
       navigasi = false,
       garisTepi = true,
       _pesan = false,
       warna = null,
       alfa = null,
       sorotSentuh = false;

  final Widget? child;
  final VarianKaca varian;

  /// Warna dasar kaca (dari colorScheme); null = surface.
  final Color? warna;

  /// Bentuk kaca yang mengambang.
  final ShapeBorder bentuk;

  /// Kepekatan khusus; null = dari [varian].
  final double? alfa;

  /// 9-J11: true = kaca cair ([KacaCair]): gambar di baliknya terlihat jelas
  /// dan tertekuk di tepinya. 9-J13: untuk kapsul tab, info singkat, FAB, tombol
  /// bulat, dan kapsul judul (9-C18); teks & ikonnya hanya onSurface.
  final bool cair;

  /// 9-J21: true untuk kapsul tab & info singkat: kaca cair yang isi di baliknya
  /// diburamkan ([KacaCair.sigmaNavigasi]) sampai tidak ada huruf atau garis yang
  /// terbaca, lebih pekat ([alfaNavigasi], [NadaKaca.untukNavigasi]), dan hampir
  /// tidak membelok. Garis cahaya, bayangan, dan bentuknya tetap.
  ///
  /// Dasar: rasio sinyal–derau (Nielsen 8) — di balik label yang selalu tampil,
  /// teks lain yang setengah terbaca berebut perhatian dengannya.
  final bool navigasi;

  /// 9-J13: kaca cair berbayangan lembut satu lapis ([PelukisBayanganKaca]).
  /// false untuk menu, yang dipotong tepat di tepinya.
  final bool bayangan;

  /// true = cahaya lembut muncul di titik jari saat ditekan.
  final bool sorotSentuh;

  /// 9-R11: seberapa jauh kaca sudah hadir (0–1): blur, nada, lapisan warna,
  /// dan tepi cahayanya naik bersama. 0 = tidak terlihat dan tanpa filter.
  /// [child] tidak ikut memudar.
  final double kekuatan;

  /// 9-J16: false selama kacanya bergerak oleh animasi yang tidak dikenalinya
  /// (kartu tur & cakram Splash yang membal, Drawer yang meluncur): kaca cair
  /// memakai cadangannya, lalu mengental setelah true. Transisi halaman, sheet,
  /// dan dialog dikenali sendiri. Untuk beberapa kaca yang bergerak bersama:
  /// [LingkupTenang].
  final bool tenang;

  /// 9-J16: true = tetap kaca cair walau KacaCair.terhalang; untuk Drawer itu
  /// sendiri.
  final bool abaikanHalangan;

  /// 9-R19: false = tanpa garis cahaya, karena tepinya sudah punya bingkai lain
  /// (ruas cincin maskot).
  final bool garisTepi;

  /// Lihat [KacaBuram.pesan].
  final bool _pesan;

  /// Sudut kaca lembar (sheet, dialog, kartu mengambang).
  static const bentukLembar = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusXL)),
  );

  /// Sudut pesan maskot: kapsul bila tingginya ≤ 64, dan kartu bersudut 32.
  static const bentukPesan = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusMengambang)),
  );

  /// Kekuatan blur (sigma, piksel logis).
  static const kekuatanBlur = 20.0;

  /// Kepekatan lapisan warna. 9-J10: 0,60–0,84 → 0,36–0,50, sehingga warna isi
  /// di baliknya jelas terlihat. Kontras teks ≥ 4,5:1 dijaga [NadaKaca] dan
  /// diuji di jelajah_test di atas putih, hitam, dan sampul paling terang &
  /// gelap. 9-J16: lembar 0,50 → 0,54, agar primary & error tetap ≥ 4,5:1 di 16
  /// px dari tepinya yang kini bening.
  static const alfaTipis = 0.36;
  static const alfaTebal = 0.44;
  static const alfaLembar = 0.54;

  /// 9-J13: kaca cair hampir tanpa lapisan warna; keterbacaannya dari
  /// [NadaKaca.untukCair].
  static const alfaCair = 0.04;

  /// 9-J21: kapsul tab & info singkat ([navigasi]).
  static const alfaNavigasi = 0.46;

  /// 9-C21: satu-satunya pengecualian dari batas kepekatan 0,55 (9-J10): pesan
  /// maskot ([KacaBuram.pesan]) tampil 2–4 detik di atas halaman apa pun, jadi
  /// keterbacaannya didahulukan daripada warna isi di baliknya.
  static double alfaPesan(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? 0.88 : 0.84;

  /// Warna dasar [KacaBuram.pesan].
  static Color warnaPesan(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? scheme.surfaceContainerHigh
      : scheme.surfaceContainerLowest;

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
    final dasar = warna ?? (_pesan ? warnaPesan(scheme) : scheme.surface);
    // 9-J16: permukaan besar bernada & sepekat lembar; hanya tepinya yang cair.
    final besar = cair && varian == VarianKaca.lembar;
    final kepekatan =
        alfa ??
        (_pesan
            ? alfaPesan(scheme.brightness)
            : navigasi
            ? alfaNavigasi
            : cair && !besar
            ? alfaCair
            : alfaVarian(varian));
    final hadir = kekuatan.clamp(0.0, 1.0);
    Color sekuat(Color warna) =>
        hadir == 1 ? warna : warna.withValues(alpha: warna.a * hadir);
    final tepi = bentuk;
    final (terang, kilau) = CahayaKaca.warna(scheme.brightness);
    // 9-J13: kaca cair yang sedang tampil menggambar tepinya sendiri.
    final cairTampil = cair && !solid && hadir > 0;

    Widget latar = AnimatedContainer(
      // Selama [kekuatan] dianimasikan dari luar, warnanya mengikuti langsung.
      duration: hadir < 1
          ? Duration.zero
          : AppMotion.durasi(context, AppMotion.pendek),
      curve: AppMotion.kurva,
      color: sekuat(solid ? dasar : dasar.withValues(alpha: kepekatan)),
    );
    if (!solid && hadir > 0) {
      final nadaCair = navigasi
          ? NadaKaca.untukNavigasi(scheme.brightness)
          : NadaKaca.untukCair(scheme.brightness);
      final nadanya = cairTampil && !besar
          ? nadaCair
          : NadaKaca.untuk(varian, scheme.brightness);
      final biasa = BackdropFilter.grouped(
        filter: nadanya.saringan(
          !cairTampil
              ? kekuatanBlur
              : besar
              ? KacaCair.sigmaCadanganLembar
              : navigasi
              ? KacaCair.sigmaNavigasi
              : KacaCair.sigmaCadangan,
          kekuatan: hadir,
        ),
        child: latar,
      );
      latar = !cairTampil
          ? biasa
          : _LatarCair(
              bentuk: tepi,
              nada: nadanya,
              nadaTepi: besar
                  ? NadaKaca.untukTepiBesar(scheme.brightness)
                  : nadaCair,
              lembar: besar
                  ? (
                      warna: dasar.withValues(alpha: kepekatan),
                      porsiTepi: KacaCair.porsiAlfaTepi(scheme.brightness),
                    )
                  : null,
              navigasi: navigasi,
              tenang: tenang,
              abaikanHalangan: abaikanHalangan,
              terang: terang,
              kilau: kilau.a,
              hadir: hadir,
              // Cadangan tanpa shader: tepinya digambar pelukis yang sama.
              biasa: Stack(
                fit: StackFit.expand,
                children: [
                  biasa,
                  TepiCahaya(bentuk: tepi, kekuatan: hadir, kilau: true),
                ],
              ),
              // Lapisan permukaan besar digambar shadernya, karena kepekatannya
              // berbeda di tepi & di tengah.
              child: besar
                  ? ColoredBox(color: dasar.withValues(alpha: 0))
                  : latar,
            );
    }

    // P6: Stack. passthrough: ukuran kaca = ukuran child, seperti tanpa kaca.
    Widget isi = Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          // 9-J18: kilaunya di belakang isi, sehingga teks & gambar di atasnya
          // tidak ikut memutih.
          child: CustomPaint(
            foregroundPainter: cairTampil || solid
                ? null
                : PelukisTepiCahaya(
                    bentuk: tepi,
                    terang: terang,
                    kilau: sekuat(kilau),
                    arah: Directionality.maybeOf(context),
                    garisTepi: false,
                  ),
            child: latar,
          ),
        ),
        // 9-E16: di balik kaca ini bukan latar halaman, jadi tombol & kartu di
        // atasnya tidak membelokkan latar itu.
        if (child case final anak?) LingkupLatar.tanpa(anak),
        if (!cairTampil && garisTepi)
          Positioned.fill(
            child: TepiCahaya(bentuk: tepi, kekuatan: hadir, solid: solid),
          ),
      ],
    );
    // 9-J13: kaca cair menjawab tekanan jari dengan geserannya, kecuali
    // induknya sudah memantau jari (TombolKaca). 9-J16: permukaan besar tidak,
    // karena menekan satu tombol di dalamnya bukan menekan lembarnya.
    if (sorotSentuh ||
        (cair && !besar && _LingkupTekan.maybeOf(context) == null)) {
      isi = SorotSentuh(aktif: !solid, cahaya: sorotSentuh, child: isi);
    }
    final arah = Directionality.maybeOf(context);
    final kaca = ClipPath(
      clipper: ShapeBorderClipper(shape: tepi, textDirection: arah),
      child: isi,
    );
    if (!cair && !_pesan) return kaca;
    final mengambang = cairTampil || (_pesan && !solid && hadir > 0);
    final ragam = besar ? RagamBayangan.kartu : RagamBayangan.cair;
    return CustomPaint(
      painter: mengambang && bayangan
          ? PelukisBayanganKaca(
              bentuk: tepi,
              warna: sekuat(ragam.warna(scheme)),
              ragam: ragam,
              arah: arah,
            )
          : null,
      child: kaca,
    );
  }
}

/// 9-J18: bayangan lembut menurut yang melemparnya: [buram] = sigma blur dan
/// [turun] = geserannya ke bawah (px).
enum RagamBayangan {
  /// 9-J13: kaca cair yang mengambang di atas isi.
  cair(buram: 7, turun: 3, alfaTerang: 0.12, alfaGelap: 0.25),

  /// Kartu & lembar di atas latar halaman.
  kartu(buram: 11, turun: 5, alfaTerang: 0.10, alfaGelap: 0.30),

  /// Tombol & pil: lebih rapat, separuh kepekatan kartu.
  tombol(buram: 6, turun: 2, alfaTerang: 0.05, alfaGelap: 0.15);

  const RagamBayangan({
    required this.buram,
    required this.turun,
    required this.alfaTerang,
    required this.alfaGelap,
  });

  final double buram;
  final double turun;
  final double alfaTerang;
  final double alfaGelap;

  /// Sejauh ini dari tepi kacanya bayangannya masih terlihat (px).
  double get jangkauan => buram * 3 + turun;

  /// Porsi primary di warna bayangan kartu tema terang: bernada kebiruan, bukan
  /// abu-abu.
  static const _porsiBiru = 0.35;

  Color warna(ColorScheme scheme) {
    if (scheme.brightness == Brightness.dark) {
      return scheme.scrim.withValues(alpha: alfaGelap);
    }
    final dasar = this == cair
        ? scheme.scrim
        : Color.lerp(scheme.onSurface, scheme.primary, _porsiBiru)!;
    return dasar.withValues(alpha: alfaTerang);
  }
}

/// 9-J13: bayangan lembut SATU lapis di luar kaca, satu-satunya bayangan di
/// aplikasi. Di balik kacanya sendiri tidak digambar, karena kaca itu bening.
///
/// 9-J18: juga di belakang setiap kartu, tombol, dan pil ([BayanganKaca],
/// [BayanganTombol]), menggantikan garis tepi abu-abu sebagai batasnya.
///
/// Dasar: kaca yang hampir tanpa warna kehilangan batasnya di atas latar polos;
/// bayangan tipis mengembalikan kesan mengambang tanpa menambah garis.
class PelukisBayanganKaca extends CustomPainter {
  const PelukisBayanganKaca({
    required this.bentuk,
    required this.warna,
    required this.ragam,
    this.arah,
  });

  final ShapeBorder bentuk;
  final Color warna;
  final RagamBayangan ragam;
  final TextDirection? arah;

  @override
  void paint(Canvas canvas, Size size) => lukis(
    canvas,
    Offset.zero & size,
    bentuk: bentuk,
    warna: warna,
    ragam: ragam,
    arah: arah,
  );

  /// Bayangan kaca [bentuk] yang menempati [kotak].
  static void lukis(
    Canvas canvas,
    Rect kotak, {
    required ShapeBorder bentuk,
    required Color warna,
    required RagamBayangan ragam,
    TextDirection? arah,
  }) {
    final isi = kotakKaca(bentuk, kotak);
    if (isi.isEmpty || warna.a == 0) return;
    final kaca = sudutKaca(bentuk, isi.size, arah: arah).toRRect(isi);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(isi.inflate(ragam.jangkauan))
          ..addRRect(kaca),
      )
      ..drawRRect(
        kaca.shift(Offset(0, ragam.turun)),
        Paint()
          ..color = warna
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, ragam.buram),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(PelukisBayanganKaca lama) =>
      lama.bentuk != bentuk ||
      lama.warna != warna ||
      lama.ragam != ragam ||
      lama.arah != arah;
}

/// 9-J18: bayangan lembut di belakang kartu atau pil [child] yang berbentuk
/// [bentuk]. Di luar potongan kartunya, jadi tidak ikut terpotong. Tanpa
/// bayangan bila transparansi dikurangi (susunan widgetnya tetap sama).
class BayanganKaca extends StatelessWidget {
  const BayanganKaca({
    super.key,
    required this.bentuk,
    this.ragam = RagamBayangan.kartu,
    this.aktif = true,
    required this.child,
  });

  final ShapeBorder bentuk;
  final RagamBayangan ragam;
  final bool aktif;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: aktif && !context.kacaIsi.solid
        ? PelukisBayanganKaca(
            bentuk: bentuk,
            warna: ragam.warna(Theme.of(context).colorScheme),
            ragam: ragam,
            arah: Directionality.maybeOf(context),
          )
        : null,
    child: child,
  );
}

/// 9-J18: bayangan lembut di belakang tombol [child]. Bentuk & letaknya dibaca
/// dari badan tombolnya saat menggambar: area ketuknya bisa lebih tinggi (pil
/// 36 di area 48), dan TombolProses menyusut. Tombol tanpa latar (tombol teks di
/// dalam dialog) tidak berbayangan.
class BayanganTombol extends SingleChildRenderObjectWidget {
  const BayanganTombol({
    super.key,
    this.aktif = true,
    required Widget super.child,
  });

  final bool aktif;

  Color? _warna(BuildContext context) => aktif && !context.kacaIsi.solid
      ? RagamBayangan.tombol.warna(Theme.of(context).colorScheme)
      : null;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderBayanganTombol(_warna(context));

  @override
  void updateRenderObject(
    BuildContext context,
    RenderBayanganTombol renderObject,
  ) => renderObject.warna = _warna(context);
}

/// Publik agar bayangannya bisa diperiksa test.
class RenderBayanganTombol extends RenderProxyBox {
  RenderBayanganTombol(this._warna);

  /// null = tanpa bayangan.
  Color? get warna => _warna;
  Color? _warna;
  set warna(Color? baru) {
    if (baru == _warna) return;
    _warna = baru;
    markNeedsPaint();
  }

  /// Badan tombol (atau kartu dialog): Material pertama yang berbentuk di dalam
  /// [akar].
  static RenderPhysicalShape? badan(RenderObject akar) {
    if (akar is RenderPhysicalShape) return akar;
    RenderPhysicalShape? hasil;
    akar.visitChildren((anak) => hasil ??= badan(anak));
    return hasil;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final warna = _warna;
    final isi = child;
    final bentuknya = warna == null || isi == null ? null : badan(isi);
    final pemotong = bentuknya?.clipper;
    if (warna != null &&
        bentuknya != null &&
        bentuknya.color.a > 0 &&
        pemotong is ShapeBorderClipper) {
      PelukisBayanganKaca.lukis(
        context.canvas,
        MatrixUtils.transformRect(
          bentuknya.getTransformTo(this),
          Offset.zero & bentuknya.size,
        ).shift(offset),
        bentuk: pemotong.shape,
        warna: warna,
        ragam: RagamBayangan.tombol,
        arah: pemotong.textDirection,
      );
    }
    super.paint(context, offset);
  }
}

/// 9-J11: latar kaca cair bila [KacaCair.aktif] dan jatahnya masih ada
/// (9-J13: [KacaCair.maksBersamaan]); selain itu [biasa]. Selama kacanya bergerak
/// (halaman masuk/keluar/ditarik, Drawer terbuka, [tenang] false) juga [biasa]:
/// letaknya saat itu berubah di setiap frame tanpa digambar ulang, sedangkan
/// shadernya bergantung pada letak itu. 9-J16: begitu diam, tepinya mengental
/// ([Pengental]).
///
/// 9-J16: kaca di halaman yang tertutup sheet, dialog, atau menu melepas
/// jatahnya setelah tepinya kembali rata.
class _LatarCair extends StatefulWidget {
  const _LatarCair({
    required this.bentuk,
    required this.nada,
    required this.nadaTepi,
    required this.lembar,
    required this.terang,
    required this.kilau,
    required this.hadir,
    required this.navigasi,
    required this.tenang,
    required this.abaikanHalangan,
    required this.biasa,
    required this.child,
  });

  final ShapeBorder bentuk;
  final NadaKaca nada;
  final NadaKaca nadaTepi;

  /// Lapisan permukaan besar; null = kaca cair biasa.
  final LapisanLembar? lembar;
  final Color terang;
  final double kilau;
  final double hadir;
  final bool navigasi;
  final bool tenang;
  final bool abaikanHalangan;
  final Widget biasa;
  final Widget child;

  @override
  State<_LatarCair> createState() => _LatarCairState();
}

class _LatarCairState extends State<_LatarCair>
    with SingleTickerProviderStateMixin {
  late final Pengental _pengental = Pengental(this);
  Animation<double>? _masuk;
  Animation<double>? _keluar;
  Animation<double>? _tekan;

  /// [LingkupTenang] di atasnya.
  bool _lingkupTenang = true;

  /// Kacanya berada di halaman teratas dan di tab yang tampil.
  bool _terlihat = false;
  bool _teratas = true;

  /// Mode Kurangi: tanpa gerak mengental.
  bool _langsung = false;

  @override
  void initState() {
    super.initState();
    _pengental.gerak.addStatusListener(_saatStatus);
    KacaCair.siap.addListener(_perbarui);
    KacaCair.perubahanJatah.addListener(_perbarui);
    KacaCair.terhalang.addListener(_perbarui);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rute = ModalRoute.of(context);
    _pantauRute(rute?.animation, rute?.secondaryAnimation);
    _tekan = _LingkupTekan.maybeOf(context);
    _lingkupTenang = LingkupTenang.di(context);
    // Tab yang tidak terlihat (Visibility) dan halaman yang tertutup penuh
    // halaman lain (TickerMode mati) tidak memakai jatah.
    _terlihat = Visibility.of(context) && TickerMode.valuesOf(context).enabled;
    _teratas = rute?.isCurrent ?? true;
    _langsung = AppMotion.durasi(context, AppMotion.mengental) == Duration.zero;
    _perbarui();
  }

  @override
  void didUpdateWidget(_LatarCair oldWidget) {
    super.didUpdateWidget(oldWidget);
    _perbarui();
  }

  /// Statusnya ikut didengarkan: transisi berdurasi nol (mode Kurangi) selesai
  /// setelah nilainya diberitahukan.
  void _pantauRute(Animation<double>? masuk, Animation<double>? keluar) {
    if (identical(masuk, _masuk) && identical(keluar, _keluar)) return;
    for (final lama in [_masuk, _keluar]) {
      lama
        ?..removeListener(_perbarui)
        ..removeStatusListener(_saatStatus);
    }
    _masuk = masuk;
    _keluar = keluar;
    for (final baru in [masuk, keluar]) {
      baru
        ?..addListener(_perbarui)
        ..addStatusListener(_saatStatus);
    }
  }

  void _saatStatus(AnimationStatus _) => _perbarui();

  void _perbarui() {
    final terhalang = KacaCair.terhalang.value && !widget.abaikanHalangan;
    final bergerak =
        terhalang ||
        !widget.tenang ||
        !_lingkupTenang ||
        !(_masuk?.isCompleted ?? true) ||
        !(_keluar?.isDismissed ?? true);
    final perlu =
        _terlihat &&
        _teratas &&
        !terhalang &&
        !(widget.lembar != null && KacaCair.ringan);
    if (perlu) KacaCair.minta(this);
    _pengental.arahkan(
      boleh: perlu && !bergerak && KacaCair.aktif && KacaCair.punyaJatah(this),
      bergerak: bergerak || !_terlihat,
      langsung: _langsung,
    );
    if (!perlu && _pengental.rata) KacaCair.lepas(this);
  }

  @override
  void dispose() {
    KacaCair.siap.removeListener(_perbarui);
    KacaCair.perubahanJatah.removeListener(_perbarui);
    KacaCair.terhalang.removeListener(_perbarui);
    _pantauRute(null, null);
    _pengental.dispose();
    KacaCair.lepas(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pengental.gerak, _tekan]),
      builder: (context, _) {
        if (_pengental.rata || !KacaCair.aktif) return widget.biasa;
        return _FilterCair(
          bentuk: widget.bentuk,
          nada: widget.nada,
          nadaTepi: widget.nadaTepi,
          lembar: widget.lembar,
          terang: widget.terang,
          kilau: widget.kilau,
          hadir: widget.hadir,
          belok: 1 + KacaCair.tambahTekan * (_tekan?.value ?? 0),
          kental: _pengental.nilai,
          layar: MediaQuery.sizeOf(context),
          rasio: MediaQuery.devicePixelRatioOf(context),
          navigasi: widget.navigasi,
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
    required this.nadaTepi,
    required this.lembar,
    required this.terang,
    required this.kilau,
    required this.hadir,
    required this.belok,
    required this.kental,
    required this.layar,
    required this.rasio,
    this.jernih = false,
    this.navigasi = false,
    required super.child,
  });

  final ShapeBorder bentuk;
  final NadaKaca nada;
  final NadaKaca nadaTepi;
  final LapisanLembar? lembar;
  final Color terang;
  final double kilau;
  final double hadir;
  final double belok;
  final double kental;
  final Size layar;
  final double rasio;

  /// Lihat [KacaCair.saringan].
  final bool jernih;
  final bool navigasi;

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
        lama.nadaTepi != baru.nadaTepi ||
        lama.lembar != baru.lembar ||
        lama.terang != baru.terang ||
        lama.kilau != baru.kilau ||
        lama.hadir != baru.hadir ||
        lama.belok != baru.belok ||
        lama.kental != baru.kental ||
        lama.layar != baru.layar ||
        lama.jernih != baru.jernih ||
        lama.navigasi != baru.navigasi ||
        lama.rasio != baru.rasio) {
      markNeedsPaint();
    }
  }

  /// [kotak] di koordinat [asal] → layar (piksel fisik, dibulatkan).
  Rect _diLayar(RenderObject asal, Rect kotak) {
    final logis = MatrixUtils.transformRect(asal.getTransformTo(null), kotak);
    double fisik(double n) => (n * _atur.rasio).roundToDouble();
    return Rect.fromLTRB(
      fisik(logis.left),
      fisik(logis.top),
      fisik(logis.right),
      fisik(logis.bottom),
    );
  }

  /// Kotak kaca di layar.
  Rect _baca() => _diLayar(this, Offset.zero & size);

  /// Pojok kanan bawah [kaca] yang tidak terpotong layar atau area gulir di
  /// atasnya (panel form yang digulir): sejauh itulah gambar di baliknya ada.
  Offset _bacaUjung(Rect kaca) {
    var kanan = math.min(kaca.right, _atur.layar.width * _atur.rasio);
    var bawah = math.min(kaca.bottom, _atur.layar.height * _atur.rasio);
    RenderObject anak = this;
    for (var induk = parent; induk != null; induk = induk.parent) {
      final potong = induk.describeApproximatePaintClip(anak);
      if (potong != null && potong.isFinite) {
        final batas = _diLayar(induk, potong);
        kanan = math.min(kanan, batas.right);
        bawah = math.min(bawah, batas.bottom);
      }
      anak = induk;
    }
    return Offset(kanan, bawah);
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
    final ujung = _bacaUjung(_kotak);
    final sudut = sudutKaca(_atur.bentuk, size);
    final layar = _atur.layar * _atur.rasio;
    final kunci = (
      (_kotak, ujung, layar, sudut),
      (_atur.nada, _atur.nadaTepi, _atur.lembar, _atur.terang, _atur.kilau),
      (_atur.hadir, _atur.belok, _atur.kental, KacaCair.periksa),
    );
    if (kunci != _kunciFilter) {
      _kunciFilter = kunci;
      _filter = KacaCair.saringan(
        kotak: _kotak,
        ujung: ujung,
        layar: Size(layar.width.roundToDouble(), layar.height.roundToDouble()),
        rasio: _atur.rasio,
        sudut: sudut,
        nada: _atur.nada,
        nadaTepi: _atur.nadaTepi,
        lembar: _atur.lembar,
        terang: _atur.terang,
        kilau: _atur.kilau,
        hadir: _atur.hadir,
        belok: _atur.belok,
        kental: _atur.kental,
        jernih: _atur.jernih,
        navigasi: _atur.navigasi,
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

/// 9-C18: false = semua kaca cair di bawah [child] sedang digeser bersama induknya
/// (kedua bar Pembaca yang menyingkir), jadi memakai cadangannya sampai diam;
/// lihat [KacaBuram.tenang].
class LingkupTenang extends InheritedWidget {
  const LingkupTenang({super.key, required this.tenang, required super.child});

  final bool tenang;

  static bool di(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupTenang>()?.tenang ??
      true;

  @override
  bool updateShouldNotify(LingkupTenang lama) => lama.tenang != tenang;
}

/// 9-C18: lensa penanda tab, di ATAS isi yang sudah digambar (ikon & label tab):
/// bening, membelokkannya sedikit di tepi, tanpa meratakan tengahnya. Dipasang
/// hanya selama penandanya bergerak.
///
/// 9-C20: tanpa warna & garis cahaya sendiri; keduanya milik penandanya, yang
/// terlihat terus. Jadi tanpa shader atau tanpa jatah tersisa bayangannya saja.
///
/// Tidak mengental: letaknya digambar ulang di setiap frame geraknya, jadi
/// lensanya selalu tepat dan langsung penuh. Tidak menerima sentuhan.
class KacaTetesan extends StatefulWidget {
  const KacaTetesan({super.key, required this.hadir, required this.bentuk});

  /// Seberapa jauh lensanya hadir (0–1).
  final double hadir;
  final ShapeBorder bentuk;

  /// 9.16d: porsi geseran kaca cair biasa (±7 dari 46 px). Tetesannya hanya
  /// selebar satu tab; geseran yang lebih besar memecah label di tepinya.
  static const belok = 0.15;

  @override
  State<KacaTetesan> createState() => _KacaTetesanState();
}

class _KacaTetesanState extends State<KacaTetesan> {
  @override
  void initState() {
    super.initState();
    KacaCair.minta(this);
    KacaCair.siap.addListener(_perbarui);
    KacaCair.perubahanJatah.addListener(_perbarui);
  }

  void _perbarui() => setState(() {});

  @override
  void dispose() {
    KacaCair.siap.removeListener(_perbarui);
    KacaCair.perubahanJatah.removeListener(_perbarui);
    KacaCair.lepas(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (terang, kilau) = CahayaKaca.warna(scheme.brightness);
    final arah = Directionality.maybeOf(context);
    final bentuk = widget.bentuk;
    final hadir = widget.hadir.clamp(0.0, 1.0);
    Color sekuat(Color warna) => warna.withValues(alpha: warna.a * hadir);
    const ragam = RagamBayangan.cair;
    return IgnorePointer(
      child: CustomPaint(
        painter: PelukisBayanganKaca(
          bentuk: bentuk,
          warna: sekuat(ragam.warna(scheme)),
          ragam: ragam,
          arah: arah,
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: bentuk, textDirection: arah),
          child: KacaCair.aktif && KacaCair.punyaJatah(this)
              ? _FilterCair(
                  bentuk: bentuk,
                  nada: NadaKaca.tetesan,
                  nadaTepi: NadaKaca.tetesan,
                  lembar: null,
                  terang: terang.withValues(alpha: 0),
                  kilau: kilau.a,
                  hadir: hadir,
                  belok: KacaTetesan.belok,
                  kental: 1,
                  layar: MediaQuery.sizeOf(context),
                  rasio: MediaQuery.devicePixelRatioOf(context),
                  jernih: true,
                  child: ColoredBox(color: scheme.surface.withValues(alpha: 0)),
                )
              : const SizedBox.expand(),
        ),
      ),
    );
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

/// 9-J8: tepi kaca, seolah cahaya datang dari kiri atas ([CahayaKaca]). 9-J18:
/// satu garis tipis; dengan [kilau] juga kilau di sisi dalamnya. Tidak menerima
/// sentuhan dan tidak menambah ukuran.
class TepiCahaya extends StatelessWidget {
  const TepiCahaya({
    super.key,
    required this.bentuk,
    this.kekuatan = 1,
    this.kilau = false,
    this.solid = false,
  });

  final ShapeBorder bentuk;

  /// 9-R11: kepekatannya (0–1), mengikuti [KacaBuram.kekuatan].
  final double kekuatan;

  /// true = kilaunya ikut digambar, untuk tepi yang berada di BELAKANG isi
  /// kacanya (cadangan kaca cair).
  final bool kilau;

  /// true = "Kurangi transparansi": panelnya bukan kaca, dan cahaya putih tidak
  /// terlihat di atas permukaan solid. Batasnya garis outlineVariant yang rata.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (terang, warnaKilau) = CahayaKaca.warna(scheme.brightness);
    Color sekuat(Color warna) =>
        kekuatan == 1 ? warna : warna.withValues(alpha: warna.a * kekuatan);
    return IgnorePointer(
      child: CustomPaint(
        painter: PelukisTepiCahaya(
          bentuk: bentuk,
          terang: sekuat(solid ? scheme.outlineVariant : terang),
          kilau: kilau ? sekuat(warnaKilau) : null,
          rata: solid,
          arah: Directionality.maybeOf(context),
        ),
      ),
    );
  }
}

/// Pelukis tepi kaca tanpa shader, dengan angka yang sama dari [CahayaKaca]: satu
/// garis tipis yang paling terang di kiri atas, dan kilau yang meluruh ke dalam.
/// Publik agar susunannya bisa diperiksa di test.
class PelukisTepiCahaya extends CustomPainter {
  const PelukisTepiCahaya({
    required this.bentuk,
    required this.terang,
    this.kilau,
    this.arah,
    this.garisTepi = true,
    this.rata = false,
  });

  final ShapeBorder bentuk;

  /// Warna garis tepi & kilau; kepekatannya = kuatnya di sisi paling terang.
  final Color terang;

  /// null = tanpa kilau.
  final Color? kilau;
  final TextDirection? arah;

  /// false = hanya kilaunya; garis tepinya digambar yang lain.
  final bool garisTepi;

  /// true = garisnya sama terang di semua sisi (bahan solid).
  final bool rata;

  /// Banyak contoh arah di setiap pojok yang membulat.
  static const _contohPojok = 6;

  /// Kilau digambar sebagai sekian pita. Lebarnya diatur agar terangnya turun
  /// sama banyak di setiap pita, jadi peralihannya tidak terlihat.
  static const banyakPita = 8;

  /// Pita ke-[i]: jarak tengahnya dari tepi, lebarnya, dan terangnya (0–1).
  static ({double tengah, double lebar, double terang}) pita(int i) {
    double jarak(int k) => k == banyakPita
        ? CahayaKaca.lebarKilau * 3
        : -CahayaKaca.lebarKilau * math.log(1 - k / banyakPita);
    final awal = jarak(i);
    final akhir = jarak(i + 1);
    return (
      tengah: (awal + akhir) / 2,
      lebar: akhir - awal,
      terang: 1 - (i + 0.5) / banyakPita,
    );
  }

  /// Warna garis berwarna [terang] di tepi yang mengarah ke [normal].
  static Color garisPada(Color terang, Offset normal) =>
      terang.withValues(alpha: terang.a * CahayaKaca.garis(normal));

  /// Kuas selebar [tebal] yang warnanya bergantung pada arah tepi: sebuah sapuan
  /// melingkar dari titik tengah [kotak]. Setiap titik tepi punya satu sudut
  /// dari sana, dan arah tepinya di sudut itu diketahui, jadi hasilnya tepat
  /// untuk kapsul, lingkaran, dan persegi membulat.
  Paint _kuas(
    Rect kotak,
    BorderRadius sudut,
    double tebal,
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
    final kotak = kotakKaca(bentuk, Offset.zero & size);
    if (kotak.shortestSide <= CahayaKaca.tebalGaris * 2) return;
    final kunci = (
      kotak,
      sudutKaca(bentuk, kotak.size, arah: arah),
      terang,
      kilau,
      garisTepi,
      rata,
    );
    var daftar = _tersimpan[kunci];
    if (daftar == null) {
      daftar = susunan(kotak);
      if (_tersimpan.length >= maksTersimpan) {
        _tersimpan.remove(_tersimpan.keys.first);
      }
      _tersimpan[kunci] = daftar;
    }
    for (final (garis, kuas) in daftar) {
      canvas.drawRRect(garis, kuas);
    }
  }

  /// Semua yang digambar untuk kaca di [kaca]: pita kilau dari tepi ke dalam,
  /// lalu garis tepinya.
  List<(RRect, Paint)> susunan(Rect kaca) {
    final daftar = <(RRect, Paint)>[];
    void garis(
      double dalam,
      double tebal,
      Color Function(Offset normal) warnaPada,
    ) {
      final kotak = kaca.deflate(dalam);
      if (kotak.shortestSide <= tebal) return;
      final sudut = _sudutDi(kaca.size, dalam);
      daftar.add((sudut.toRRect(kotak), _kuas(kotak, sudut, tebal, warnaPada)));
    }

    if (kilau case final kilau? when kilau.a > 0) {
      for (var i = 0; i < banyakPita; i++) {
        final (:tengah, :lebar, terang: kuat) = pita(i);
        garis(
          tengah,
          lebar,
          (normal) => kilau.withValues(
            alpha: kilau.a * kuat * CahayaKaca.hadap(normal).depan,
          ),
        );
      }
    }
    if (garisTepi) {
      garis(
        CahayaKaca.letakGaris,
        CahayaKaca.tebalGaris,
        (normal) => rata ? terang : garisPada(terang, normal),
      );
    }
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
      lama.kilau != kilau ||
      lama.arah != arah ||
      lama.garisTepi != garisTepi ||
      lama.rata != rata;
}

/// 9-J18: kilau kaca isi tanpa lensa, di belakang [child]: kaca berwarna primary
/// ([utama]) diredupkan. Susunannya tetap sama bila tidak [aktif].
class KilauKaca extends StatelessWidget {
  const KilauKaca({
    super.key,
    required this.bentuk,
    this.utama = false,
    this.aktif = true,
    required this.child,
  });

  final ShapeBorder bentuk;
  final bool utama;
  final bool aktif;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (terang, kilau) = CahayaKaca.warna(
      Theme.of(context).brightness,
      utama: utama,
    );
    return CustomPaint(
      painter: aktif && !context.kacaIsi.solid
          ? PelukisTepiCahaya(
              bentuk: bentuk,
              terang: terang,
              kilau: kilau,
              arah: Directionality.maybeOf(context),
              garisTepi: false,
            )
          : null,
      child: child,
    );
  }
}

/// Bentuk bertepi cahaya untuk widget Material yang menggambar latarnya sendiri
/// (9-R9: AlertDialog; 9-J15: kartu, tombol, chip, dan pil "kaca isi").
///
/// Garis tepinya digambar [paint] dengan pelukis yang sama seperti kaca lainnya
/// ([PelukisTepiCahaya]), jadi tidak ada widget, filter, atau lapisan tambahan:
/// aman dipakai di item daftar. 9-J18: hanya garisnya, karena Material
/// menggambarnya di atas isi; kilaunya di belakang isi ([KilauKaca]).
class BentukKaca extends OutlinedBorder {
  /// Persegi membulat bersudut [borderRadius].
  const BentukKaca({
    super.side,
    required BorderRadiusGeometry this.borderRadius,
    required this.terang,
  });

  /// Kapsul (lingkaran bila sisinya sama panjang).
  const BentukKaca.kapsul({super.side, required this.terang})
    : borderRadius = null;

  const BentukKaca._({
    super.side,
    required this.borderRadius,
    required this.terang,
  });

  /// null = kapsul.
  final BorderRadiusGeometry? borderRadius;

  /// Warna garis tepinya, lihat [CahayaKaca.warna].
  final Color terang;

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

  /// Dengan [side] (misalnya kartu galat), garis itulah satu-satunya tepinya.
  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (_bergaris) {
      canvas.drawRRect(
        _kotak(rect, textDirection).deflate(side.width / 2),
        side.toPaint(),
      );
      return;
    }
    canvas.save();
    canvas.translate(rect.left, rect.top);
    PelukisTepiCahaya(
      bentuk: this,
      terang: terang,
      arah: textDirection,
    ).paint(canvas, rect.size);
    canvas.restore();
  }

  @override
  BentukKaca copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      BentukKaca._(
        side: side ?? this.side,
        borderRadius: borderRadius ?? this.borderRadius,
        terang: terang,
      );

  @override
  BentukKaca scale(double t) => BentukKaca._(
    side: side.scale(t),
    borderRadius: borderRadius == null ? null : borderRadius! * t,
    terang: terang,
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
      );

  @override
  bool operator ==(Object other) =>
      other is BentukKaca &&
      other.side == side &&
      other.borderRadius == borderRadius &&
      other.terang == terang;

  @override
  int get hashCode => Object.hash(side, borderRadius, terang);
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
