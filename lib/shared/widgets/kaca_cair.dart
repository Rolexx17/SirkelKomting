import 'dart:math' as math;
import 'dart:ui' as ui show FragmentProgram, FragmentShader, ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'kaca_buram.dart';

/// 9-J11: "kaca cair": tepi kaca membelokkan gambar di belakangnya seperti tepi
/// lensa, lewat shader buatan sendiri (`shaders/kaca_cair.frag`).
///
/// Berkas ini hanya memuat shadernya dan membuat filternya. Yang memasangnya
/// KacaBuram.tipis dengan `cair: true`, dan hanya di tiga tempat: kapsul tab,
/// info singkat, dan FAB. Bila [aktif] false, ketiganya persis kaca biasa.
///
/// Dasar: Apple HIG (Liquid Glass) — tepi yang membelok menegaskan bahwa bar ini
/// lapisan terpisah di atas isi, tanpa bayangan dan tanpa warna tambahan.
abstract final class KacaCair {
  static const aset = 'shaders/kaca_cair.frag';

  /// Sakelar pengembang: false = selalu kaca biasa.
  static bool diizinkan = true;

  /// Alat bantu di HP: tepi kaca diwarnai menurut ukuran tekstur yang diberikan
  /// mesin: hijau = dari titik asal layar sampai menutupi kaca, biru = seukuran
  /// kaca, merah = tidak cocok (pembelokannya otomatis mati).
  static bool periksa = false;

  /// Buram yang lebih ringan dari kaca biasa (sigma 20): pada gambar yang sangat
  /// buram, pembelokan beberapa piksel tidak terlihat.
  static const sigma = 6.0;

  /// Lebar tepi yang membelok, juga geseran terjauhnya (piksel logis).
  static const lebarTepi = 12.0;

  static ui.FragmentProgram? _program;

  /// true setelah shadernya siap. Tetap false bila mesin gambarnya tidak
  /// mendukung (bukan Impeller, termasuk saat test) atau gagal dimuat.
  static ValueListenable<bool> get siap => _siap;
  static final _siap = ValueNotifier<bool>(false);

  /// true selama Drawer terbuka: pembelokan dimatikan (diatur MainShell).
  static final terhalang = ValueNotifier<bool>(false);

  static bool get aktif => diizinkan && _siap.value && _program != null;

  /// Dipanggil sekali di main.dart tanpa ditunggu; layar pertama tidak tertahan.
  static Future<void> muat() async {
    if (_siap.value || !ui.ImageFilter.isShaderFilterSupported) return;
    try {
      _program = await ui.FragmentProgram.fromAsset(aset);
      _siap.value = true;
    } on Object catch (galat) {
      // Kaca biasa tetap dipakai.
      debugPrint('Kaca cair tidak tersedia: $galat');
    }
  }

  /// Buram ringan → pembelokan tepi → [nada], untuk kaca di [kotak] pada layar
  /// berukuran [layar] (keduanya piksel fisik). [rasio] = piksel fisik per
  /// piksel logis; [radius] piksel logis; [hadir] seperti KacaBuram.kekuatan;
  /// [belok] 0–1. Hanya dipanggil bila [aktif].
  static ui.ImageFilter saringan({
    required Rect kotak,
    required Size layar,
    required double rasio,
    required double radius,
    required NadaKaca nada,
    required double hadir,
    required double belok,
  }) {
    // Shader baru untuk setiap perubahan: filter yang sudah dipakai mesin tidak
    // boleh ikut berubah. Uniform 0 & 1 (ukuran tekstur) diisi mesin.
    final ui.FragmentShader shader = _program!.fragmentShader();
    final nilai = [
      kotak.left,
      kotak.top,
      kotak.width,
      kotak.height,
      layar.width,
      layar.height,
      math.min(radius * rasio, kotak.shortestSide / 2),
      lebarTepi * rasio,
      belok * hadir,
      periksa ? 1.0 : 0.0,
    ];
    for (final (i, n) in nilai.indexed) {
      shader.setFloat(i + 2, n);
    }
    return ui.ImageFilter.compose(
      outer: ColorFilter.matrix(nada.matriks(hadir)),
      inner: ui.ImageFilter.compose(
        outer: ui.ImageFilter.shader(shader),
        inner: ui.ImageFilter.blur(
          sigmaX: sigma * hadir,
          sigmaY: sigma * hadir,
          tileMode: TileMode.clamp,
        ),
      ),
    );
  }
}
