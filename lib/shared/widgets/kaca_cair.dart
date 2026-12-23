import 'dart:math' as math;
import 'dart:ui' as ui show FragmentProgram, FragmentShader, ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'kaca_buram.dart';

/// 9-J13: cahaya di tepi kaca, seolah lampunya di kiri atas. Satu sumber untuk
/// shader ([KacaCair]) dan pelukis tepi ([PelukisTepiCahaya]), sehingga kaca
/// cair, cadangannya, dan kaca biasa bertepi sama.
abstract final class CahayaKaca {
  /// Arah ke sumber cahaya (kiri atas).
  static const arah = Offset(-0.55, -0.83);

  /// Terang garis tepi yang tidak menghadap cahaya, dan tambahannya di sisi yang
  /// membelakangi cahaya (kanan bawah).
  static const sisa = 0.16;
  static const pantulan = 0.42;

  /// Kilau di sisi dalam tepi: lebarnya (px) dan kuatnya di kiri atas; di kanan
  /// bawah separuhnya.
  static const lebarKilau = 5.0;
  static const kuatKilau = 0.40;
  static const porsiBalik = 0.5;

  /// Gelap tipis di dalam tepi kanan bawah: jaraknya dari tepi (px) & kuatnya.
  static const letakGelap = 2.5;
  static const kuatGelap = 0.12;

  /// Seberapa jauh tepi berarah keluar [normal] menghadap cahaya (`depan`) atau
  /// membelakanginya (`balik`), 0–1.
  static ({double depan, double balik}) hadap(Offset normal) {
    final h = normal.dx * arah.dx + normal.dy * arah.dy;
    return (depan: h > 0 ? h * h : 0, balik: h < 0 ? h * h : 0);
  }

  /// Kepekatan kilau & gelap sejauh [dalam] px dari tepi yang mengarah ke
  /// [normal].
  static ({double kilau, double gelap}) diDalam(Offset normal, double dalam) {
    final (:depan, :balik) = hadap(normal);
    final turun = (1 - dalam / lebarKilau).clamp(0.0, 1.0);
    return (
      kilau: turun * turun * (depan + porsiBalik * balik) * kuatKilau,
      gelap:
          (1 - (dalam - letakGelap).abs() / 2).clamp(0.0, 1.0) *
          balik *
          kuatGelap,
    );
  }
}

/// 9-J11: "kaca cair": kaca membelokkan gambar di belakangnya seperti lensa,
/// lewat shader buatan sendiri (`shaders/kaca_cair.frag`).
///
/// 9-J15: lebih cair: tepinya lebih lebar, gambarnya tertarik lebih jauh dan
/// lebih tajam, pinggiran warnanya lebih terasa, dan ada garis pantulan kedua di
/// sisi dalam lengkungannya. Nadanya tidak berubah, jadi kontras teksnya sama.
///
/// 9-J13: kacanya pekat. Tepinya selebar [lebarTepi] melengkung seperti kaca
/// tebal (hukum Snell, indeks 1,5) dan menarik gambar sejauh [geseranTerjauh];
/// gambarnya tajam di tepi dan lembut di tengah, dan nadanya
/// ([NadaKaca.cairTerang]) menyisakan jauh lebih banyak kontras daripada kaca
/// biasa. Karena itu teks & ikon di atasnya HANYA onSurface.
///
/// Berkas ini memuat shadernya, membuat filternya, dan membagi jatahnya
/// ([maksBersamaan]). Yang memasangnya KacaBuram dengan `cair: true`: kapsul tab,
/// info singkat, FAB, tombol bulat, menu, dan pesan maskot. Bila [aktif] false,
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

  /// Buram kaca cadangan (tanpa shader).
  static const sigmaCadangan = 6.0;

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

  /// Buram ringan → shader (pembelokan, perataan tengah, [nada], cahaya tepi
  /// [terang]), untuk kaca di [kotak] pada layar berukuran [layar] (keduanya
  /// piksel fisik). [rasio] = piksel fisik per piksel logis; [radiusKiri] &
  /// [radiusKanan] piksel logis; [hadir] seperti KacaBuram.kekuatan; [belok]
  /// 0 = tanpa pembelokan, 1 = penuh, lebih dari 1 = ditekan. Hanya dipanggil
  /// bila [aktif].
  static ui.ImageFilter saringan({
    required Rect kotak,
    required Size layar,
    required double rasio,
    required double radiusKiri,
    required double radiusKanan,
    required NadaKaca nada,
    required Color terang,
    required double hadir,
    required double belok,
  }) {
    // Shader baru untuk setiap perubahan: filter yang sudah dipakai mesin tidak
    // boleh ikut berubah. Uniform 0 & 1 (ukuran tekstur) diisi mesin.
    final ui.FragmentShader shader = _program!.fragmentShader();
    final (:tepi, :geser) = optik(kotak.size / rasio);
    final radiusMaks = kotak.shortestSide / 2;
    final nilai = [
      kotak.left, kotak.top, kotak.width, kotak.height, //
      layar.width, layar.height, //
      math.min(radiusKiri * rasio, radiusMaks),
      math.min(radiusKanan * rasio, radiusMaks),
      tepi * rasio, geser * rasio, jariRata * rasio, rasio, //
      nada.rentang, nada.angkat, nada.kejenuhan, hadir, //
      terang.r, terang.g, terang.b, terang.a, //
      CahayaKaca.arah.dx, CahayaKaca.arah.dy, //
      CahayaKaca.sisa, CahayaKaca.pantulan, //
      CahayaKaca.lebarKilau, CahayaKaca.kuatKilau, //
      CahayaKaca.letakGelap, CahayaKaca.kuatGelap, //
      belok * hadir,
      periksa ? 1.0 : 0.0,
    ];
    for (final (i, n) in nilai.indexed) {
      shader.setFloat(i + 2, n);
    }
    return ui.ImageFilter.compose(
      outer: ui.ImageFilter.shader(shader),
      inner: ui.ImageFilter.blur(
        sigmaX: sigma * hadir,
        sigmaY: sigma * hadir,
        tileMode: TileMode.clamp,
      ),
    );
  }
}
