import 'dart:math' as math;
import 'dart:ui' as ui show FragmentProgram, FragmentShader, ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';
import '../../core/theme/warna_sirkel.dart';
import 'kaca_buram.dart';

/// 9-J13: cahaya di tepi kaca, seolah lampunya di kiri atas. Satu sumber untuk
/// kedua shader ([KacaCair], KacaIsi) dan pelukis tepi ([PelukisTepiCahaya]),
/// sehingga kaca cair, kaca isi, cadangannya, dan kaca biasa bertepi sama.
///
/// 9-J18: hanya SATU garis tipis di tepi, dan kilau yang meluruh ke dalam di sisi
/// yang menghadap cahaya. Garis kedua, garis abu-abu, dan gelap di dalam tepi
/// dihapus, karena bersama-sama tampak seperti bingkai timbul; kartu terpisah
/// dari latarnya lewat bayangan lembut ([PelukisBayanganKaca]).
abstract final class CahayaKaca {
  /// Arah ke sumber cahaya (kiri atas).
  static const arah = Offset(-0.55, -0.83);

  /// Garis tepi: letaknya di dalam tepi dan lebarnya (px). Terangnya mengikuti
  /// kurva lonceng, jadi tidak bertepi tegas.
  static const letakGaris = 0.45;
  static const lebarGaris = 0.42;

  /// Tebal garis pelukis yang jumlah cahayanya sama dengan kurva itu
  /// ([lebarGaris] × √π).
  static const tebalGaris = 0.74;

  /// Terang garis di semua sisi, dan tambahannya di sisi yang membelakangi
  /// cahaya; sisi yang menghadapnya 1.
  static const dasar = 0.30;
  static const balik = 0.18;

  /// Jarak luruh kilau ke arah dalam (px).
  static const lebarKilau = 7.0;

  /// Kuat garis & kilau di tema terang dan gelap.
  static const garisTerang = 0.95;
  static const garisGelap = 0.42;
  static const kilauTerang = 0.22;
  static const kilauGelap = 0.10;

  /// Di atas warna primary cahaya putih jauh lebih menonjol, jadi diredupkan:
  /// garisnya di tema terang, kilaunya di kedua tema.
  static const porsiGarisUtama = 0.60;
  static const porsiKilauUtama = 0.55;

  /// Warna garis tepi & kilau; kepekatannya = kuatnya. [utama]: kaca berwarna
  /// primary.
  static (Color garis, Color kilau) warna(
    Brightness kecerahan, {
    bool utama = false,
  }) {
    final gelap = kecerahan == Brightness.dark;
    return (
      warnaCahayaKaca.withValues(
        alpha: gelap ? garisGelap : garisTerang * (utama ? porsiGarisUtama : 1),
      ),
      warnaCahayaKaca.withValues(
        alpha:
            (gelap ? kilauGelap : kilauTerang) * (utama ? porsiKilauUtama : 1),
      ),
    );
  }

  /// Seberapa jauh tepi berarah keluar [normal] menghadap cahaya (`depan`) atau
  /// membelakanginya (`balik`), 0–1.
  static ({double depan, double balik}) hadap(Offset normal) {
    final h = normal.dx * arah.dx + normal.dy * arah.dy;
    double halus(double x) {
      final t = x.clamp(0.0, 1.0);
      return t * t * (3 - 2 * t);
    }

    return (depan: halus(h), balik: halus(-h));
  }

  /// Terang garis (0–1) di tepi yang mengarah ke [normal].
  static double garis(Offset normal) {
    final h = hadap(normal);
    return dasar + (1 - dasar) * h.depan + balik * h.balik;
  }

  /// Terang kilau (0–1) sejauh [dalam] px dari tepi yang mengarah ke [normal].
  static double kilau(Offset normal, double dalam) =>
      math.exp(-dalam / lebarKilau) * hadap(normal).depan;
}

/// 9-J16: lapisan warna permukaan besar: [warna] beserta kepekatannya di tengah,
/// dan porsi kepekatan itu tepat di tepi (KacaCair.porsiAlfaTepi).
typedef LapisanLembar = ({Color warna, double porsiTepi});

/// 9-J11: "kaca cair": kaca membelokkan gambar di belakangnya seperti lensa,
/// lewat shader buatan sendiri (`shaders/kaca_cair.frag`).
///
/// 9-J15: lebih cair: tepinya lebih lebar, gambarnya tertarik lebih jauh dan
/// lebih tajam, dan pinggiran warnanya lebih terasa. Nadanya tidak berubah, jadi
/// kontras teksnya sama.
///
/// 9-J13: kacanya pekat. Tepinya selebar [lebarTepi] melengkung seperti kaca
/// tebal (hukum Snell, indeks 1,5) dan menarik gambar sejauh [geseranTerjauh];
/// gambarnya tajam di tepi dan lembut di tengah, dan nadanya
/// ([NadaKaca.cairTerang]) menyisakan jauh lebih banyak kontras daripada kaca
/// biasa. Karena itu teks & ikon di atasnya HANYA onSurface.
///
/// 9-J16: permukaan besar (`varian: lembar`: sheet, dialog, menu, Drawer, kartu
/// tur, form Masuk & Daftar) bertepi sama, tetapi mulai [kedalaman] px ke dalam
/// kacanya buram & pekat, sehingga teks panjang dan warna primary/error terbaca.
/// Peralihannya ([kepekatan]) sehalus kartu KacaIsi.
///
/// 9-J16: "mengental": selama bergerak semua kaca cair memakai cadangannya; begitu
/// diam, tepinya membening & menekuk bertahap ([racikan], [Pengental]).
///
/// 9-J21: kapsul tab & info singkat dikecualikan: di baliknya diburamkan
/// [sigmaNavigasi] dan hampir tidak membelok ([belokNavigasi]), tanpa pisah
/// warna, karena teks yang lewat di balik labelnya mengganggu.
///
/// Berkas ini memuat shadernya, membuat filternya, dan membagi jatahnya
/// ([maksBersamaan]). Yang memasangnya KacaBuram dengan `cair: true`: kapsul tab,
/// info singkat, FAB, tombol bulat, kapsul judul, dan pesan maskot; 9-C18: juga
/// tetesan di bar tab (KacaTetesan). Bila [aktif] false,
/// semuanya memakai cadangan: nada, tepi, dan bayangan yang sama, tanpa
/// pembelokan.
///
/// Dasar: Apple HIG (Liquid Glass) — isi di belakang bar tetap terlihat, dan
/// tepi yang membelok menegaskan bahwa bar ini lapisan terpisah di atasnya.
abstract final class KacaCair {
  static const aset = 'shaders/kaca_cair.frag';

  /// Sakelar pengembang: false = selalu cadangannya.
  static bool diizinkan = true;

  /// Alat bantu di HP: tepi kaca diwarnai menurut ukuran tekstur yang diberikan
  /// mesin: hijau = dari titik asal layar sampai menutupi kaca, biru = seukuran
  /// kaca, merah = tidak cocok (pembelokannya otomatis mati). Bisa dinyalakan
  /// saat build: `--dart-define=KACA_PERIKSA=true`.
  static bool periksa = const bool.fromEnvironment('KACA_PERIKSA');

  /// Buram dasar yang sangat ringan (tepi tetap tajam); di tengah kaca shader
  /// menambah perataan 12 titik berjari [jariRata].
  static const sigma = 1.0;
  static const jariRata = 5.5;

  /// 9-C18: buram tetesan di atas ikon tab: hanya menghaluskan pikselnya.
  static const sigmaJernih = 0.3;

  /// Buram kaca cadangan (tanpa shader).
  static const sigmaCadangan = 6.0;

  // ---- 9-J21: kapsul tab & info singkat (KacaBuram.navigasi) ----

  /// Buramnya (px), sama untuk shader dan cadangannya. Lebih lebar daripada huruf
  /// judul kartu, jadi teks di baliknya melebur menjadi satu bidang warna.
  static const sigmaNavigasi = 18.0;

  /// Porsi geserannya terhadap kaca cair biasa (±7 dari 46 px).
  static const belokNavigasi = 0.15;

  // ---- 9-J16: permukaan besar ----

  /// Sakelar pengembang untuk membandingkan kelancaran di HP: shader permukaan
  /// besar mati (cadangannya dipakai), kaca cair lainnya tetap.
  /// `--dart-define=KACA_RINGAN=true`.
  static bool ringan = const bool.fromEnvironment('KACA_RINGAN');

  /// Buram dasarnya, dan perataan tengahnya: 3 cincin × 8 titik, yang terjauh
  /// berjari [jariLembar] (8, 16, dan 24 px).
  static const sigmaLembar = 4.0;
  static const jariLembar = 24.0;

  /// Buram cadangannya, seburam tengah shadernya sehingga pergantiannya tidak
  /// terlihat.
  static const sigmaCadanganLembar = 14.0;

  /// Tengahnya penuh sejauh ini dari tepi.
  static const kedalaman = 24.0;

  /// Porsi kepekatan lapisannya tepat di tepi. Lebih tipis dari ini halaman yang
  /// diredupkan tirai terlihat sebagai pita, terutama di tema terang.
  static double porsiAlfaTepi(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? 0.65 : 0.80;

  /// Seberapa penuh bahan tengah permukaan besar sejauh [dalam] px dari tepinya
  /// (0–1): rumus yang sama dengan shadernya dan KacaIsi.
  static double kepekatan(double dalam) {
    final t = math
        .pow((dalam / kedalaman).clamp(0.0, 1.0), _pangkatIsi)
        .toDouble();
    return t * t * t * (t * (6 * t - 15) + 10);
  }

  static const _pangkatIsi = 0.62;

  /// Nilai kaca pada tahap [kental]: 0 = sama dengan cadangannya, 1 = penuh.
  /// [nada] = nada kacanya (permukaan besar: nada tengahnya); [nadaTepi] = nada
  /// di tepinya bila sudah penuh; [lembar] null = kaca cair biasa. [jernih]:
  /// gambar di baliknya tidak diburamkan atau diratakan. [navigasi]: buramnya
  /// tetap [sigmaNavigasi] di semua tahap, jadi hanya tepinya yang mengental.
  static ({
    double sigma,
    double jari,
    double belok,
    double porsiTepi,
    NadaKaca tepi,
  })
  racikan(
    double kental, {
    required LapisanLembar? lembar,
    required NadaKaca nada,
    required NadaKaca nadaTepi,
    bool jernih = false,
    bool navigasi = false,
  }) {
    final besar = lembar != null;
    double antara(double a, double b) => a + (b - a) * kental;
    return (
      sigma: jernih
          ? sigmaJernih
          : navigasi
          ? sigmaNavigasi
          : besar
          ? antara(sigmaCadanganLembar, sigmaLembar)
          : antara(sigmaCadangan, sigma),
      jari: jernih || navigasi ? 0 : (besar ? jariLembar : jariRata) * kental,
      belok: navigasi ? belokNavigasi * kental : kental,
      porsiTepi: antara(1, lembar?.porsiTepi ?? 1.0),
      tepi: NadaKaca.antara(nada, nadaTepi, kental),
    );
  }

  /// Lebar tepi yang melengkung; pada kaca kecil paling lebar [porsiTepi] dari
  /// setengah sisi terpendeknya (piksel logis).
  static const lebarTepi = 30.0;
  static const porsiTepi = 0.9;

  /// Geseran gambar terjauh, tepat di tepi, untuk tepi selebar [lebarTepi].
  static const geseranTerjauh = 46.0;

  /// Tambahan geseran saat kacanya ditekan.
  static const tambahTekan = 0.35;

  /// Paling banyak sekian kaca cair ber-shader sekaligus; berikutnya memakai
  /// cadangan sampai ada yang pergi.
  static const maksBersamaan = 6;

  /// Lebar tepi & geseran terjauh untuk kaca seukuran [kaca] (piksel logis).
  static ({double tepi, double geser}) optik(Size kaca) {
    final tepi = math.min(lebarTepi, porsiTepi * kaca.shortestSide / 2);
    return (tepi: tepi, geser: geseranTerjauh * tepi / lebarTepi);
  }

  static ui.FragmentProgram? _program;

  /// true setelah shadernya siap. Tetap false bila mesin gambarnya tidak
  /// mendukung (bukan Impeller, termasuk saat test) atau gagal dimuat.
  static ValueListenable<bool> get siap => _siap;
  static final _siap = ValueNotifier<bool>(false);

  /// true selama Drawer terbuka: pembelokan dimatikan (diatur MainShell).
  static final terhalang = ValueNotifier<bool>(false);

  static bool get aktif => diizinkan && _siap.value && _program != null;

  // ---- Jatah ----

  /// Kaca cair yang sedang terlihat, urut kedatangannya.
  static final _pemakai = <Object>{};

  /// Berubah saat jatah berpindah tangan.
  static ValueListenable<int> get perubahanJatah => _perubahanJatah;
  static final _perubahanJatah = ValueNotifier<int>(0);

  static void minta(Object pemakai) => _pemakai.add(pemakai);

  /// Yang menunggu diberi tahu setelah frame ini, karena [lepas] dipanggil di
  /// tengah pembangunan atau pelepasan widget.
  static void lepas(Object pemakai) {
    final adaYangMenunggu = _pemakai.length > maksBersamaan;
    if (!_pemakai.remove(pemakai) || !adaYangMenunggu) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _perubahanJatah.value++,
    );
  }

  /// true bila [pemakai] termasuk [maksBersamaan] yang pertama datang.
  static bool punyaJatah(Object pemakai) =>
      _pemakai.take(maksBersamaan).any((p) => identical(p, pemakai));

  /// Dipanggil sekali di main.dart tanpa ditunggu; layar pertama tidak tertahan.
  static Future<void> muat() async {
    if (_siap.value || !ui.ImageFilter.isShaderFilterSupported) return;
    try {
      _program = await ui.FragmentProgram.fromAsset(aset);
      _siap.value = true;
    } on Object catch (galat) {
      // Cadangannya tetap dipakai.
      debugPrint('Kaca cair tidak tersedia: $galat');
    }
  }

  /// Buram ringan → shader: pembelokan, perataan tengah, [nada], garis tepi
  /// [terang], dan kilau sekuat [kilau]. Hanya dipanggil bila [aktif].
  ///
  /// - [kotak], [layar], [ujung]: piksel fisik; [ujung] = pojok kanan bawah kaca
  ///   yang tidak terpotong layar. [rasio] = piksel fisik per piksel logis.
  /// - [sudut]: piksel logis.
  /// - [hadir]: seperti KacaBuram.kekuatan.
  /// - [belok]: 0 = tanpa pembelokan, 1 = penuh, lebih dari 1 = ditekan.
  /// - [nadaTepi], [lembar], [kental], [jernih], [navigasi]: lihat [racikan].
  static ui.ImageFilter saringan({
    required Rect kotak,
    required Offset ujung,
    required Size layar,
    required double rasio,
    required BorderRadius sudut,
    required NadaKaca nada,
    required NadaKaca nadaTepi,
    required LapisanLembar? lembar,
    required Color terang,
    required double kilau,
    required double hadir,
    required double belok,
    required double kental,
    bool jernih = false,
    bool navigasi = false,
  }) {
    // Shader baru untuk setiap perubahan: filter yang sudah dipakai mesin tidak
    // boleh ikut berubah. Uniform 0 & 1 (ukuran tekstur) diisi mesin.
    final ui.FragmentShader shader = _program!.fragmentShader();
    final (:tepi, :geser) = optik(kotak.size / rasio);
    final radiusMaks = kotak.shortestSide / 2;
    final racik = racikan(
      kental,
      lembar: lembar,
      nada: nada,
      nadaTepi: nadaTepi,
      jernih: jernih,
      navigasi: navigasi,
    );
    final diTepi = racik.tepi;
    final lapisan = lembar?.warna;
    final nilai = [
      kotak.left, kotak.top, kotak.width, kotak.height, //
      layar.width, layar.height, //
      for (final r in [
        sudut.topLeft.x,
        sudut.topRight.x,
        sudut.bottomRight.x,
        sudut.bottomLeft.x,
      ])
        math.min(r * rasio, radiusMaks),
      tepi * rasio, geser * rasio, racik.jari * rasio, rasio, //
      diTepi.rentang, diTepi.angkat, diTepi.kejenuhan, hadir, //
      terang.r, terang.g, terang.b, terang.a, //
      CahayaKaca.arah.dx, CahayaKaca.arah.dy, //
      CahayaKaca.dasar, CahayaKaca.balik, //
      CahayaKaca.letakGaris, CahayaKaca.lebarGaris, //
      CahayaKaca.lebarKilau, kilau, //
      nada.rentang, nada.angkat, nada.kejenuhan, racik.jari * rasio, //
      lapisan?.r ?? 0.0, lapisan?.g ?? 0.0, //
      lapisan?.b ?? 0.0, lapisan?.a ?? 0.0, //
      kedalaman, racik.porsiTepi, //
      ujung.dx, ujung.dy, //
      belok * hadir * racik.belok,
      periksa ? 1.0 : 0.0,
      navigasi ? 0.0 : 1.0,
    ];
    for (final (i, n) in nilai.indexed) {
      shader.setFloat(i + 2, n);
    }
    return ui.ImageFilter.compose(
      outer: ui.ImageFilter.shader(shader),
      inner: ui.ImageFilter.blur(
        sigmaX: racik.sigma * hadir,
        sigmaY: racik.sigma * hadir,
        tileMode: TileMode.clamp,
      ),
    );
  }
}

/// 9-J16: kaca cair yang "mengental": 0 = cadangannya, 1 = tepinya bening &
/// tertekuk penuh. Naik selama [AppMotion.mengental] setelah kacanya diam; kembali
/// ke 0 saat itu juga bila kacanya bergerak lagi, karena pembelokannya bergantung
/// pada letaknya, atau bertahap bila hanya tertutup sheet & dialog.
///
/// Dasar: kesinambungan — bahan yang berubah tiba-tiba terbaca sebagai kedipan;
/// yang membening setelah mendarat terasa seperti cairan yang tenang.
class Pengental {
  Pengental(TickerProvider vsync)
    : gerak = AnimationController(vsync: vsync, duration: AppMotion.mengental);

  final AnimationController gerak;

  double get nilai => AppMotion.kurva.transform(gerak.value);

  /// true = sepenuhnya cadangannya.
  bool get rata => gerak.value == 0;

  /// [boleh]: kacanya diam, terlihat, dan mendapat jatah. [langsung]: tanpa
  /// gerak (mode Kurangi).
  void arahkan({
    required bool boleh,
    required bool bergerak,
    required bool langsung,
  }) {
    final status = gerak.status;
    if (boleh) {
      if (langsung) {
        if (gerak.value != 1) gerak.value = 1;
      } else if (!status.isForwardOrCompleted) {
        gerak.forward();
      }
    } else if (bergerak || langsung) {
      if (gerak.value != 0 || gerak.isAnimating) gerak.value = 0;
    } else if (status.isForwardOrCompleted) {
      gerak.reverse();
    }
  }

  void dispose() => gerak.dispose();
}
