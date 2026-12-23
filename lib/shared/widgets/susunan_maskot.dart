import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxParentData, RenderShiftedBox;

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'maskot_sirkel.dart';

/// 9-C14: letak maskot di dinding kanan layar, satu sumber untuk tampilan &
/// test. "Dinding" = tepi kanan layar, atau tepi area aman bila ada takik di
/// kanan (iPhone landscape).
abstract final class LetakMaskot {
  /// Titik tengahnya pada porsi tinggi layar ini.
  static const porsiAwal = 0.28;

  /// Lebar yang terlihat saat diam & saat menyingkir (halaman digulir).
  /// Jarak isi halaman ke tepi layar 20, jadi saat diam ia menutupi isi paling
  /// banyak 4 px.
  static const terlihatDiam = 24.0;
  static const terlihatSingkir = 8.0;

  /// Batas digeser naik & turun, diukur dari area aman.
  static const batasAtas = 56.0;
  static const batasBawah = 160.0;

  /// Lebar terbesar pesan: selalu tersisa [sisaLebar] dari lebar layar.
  static const lebarPesan = 360.0;
  static const sisaLebar = 24.0;

  /// Lebar maskot yang terlihat saat diam. Di samping takik ia tampil utuh,
  /// karena separuhnya tidak boleh berada di area takik.
  static double lebarDiam(EdgeInsets aman) =>
      aman.right > 0 ? MaskotSirkel.ukuran : terlihatDiam;

  /// Titik tengah vertikal untuk [porsi] tinggi [layar], di dalam batasnya.
  static double tengahY(Size layar, EdgeInsets aman, double porsi) {
    const jari = MaskotSirkel.ukuran / 2;
    final atas = aman.top + batasAtas + jari;
    final bawah = layar.height - aman.bottom - batasBawah - jari;
    return (layar.height * porsi).clamp(atas, math.max(atas, bawah));
  }
}

/// 9-C14: maskot dan pesannya di atas halaman. [pesan] (sebuah [KapsulPesan])
/// memekar ke KIRI dari dinding, dan [maskot] duduk di ujung kirinya; tanpa
/// pesan ia menempel separuh di dinding. Selain di keduanya, sentuhan
/// diteruskan ke halaman.
class SusunanMaskot extends StatelessWidget {
  const SusunanMaskot({
    super.key,
    required this.aman,
    required this.porsiY,
    required this.terlihat,
    required this.gerak,
    required this.geser,
    this.terbang = kAlwaysCompleteAnimation,
    this.terbangDari,
    this.pesan,
    this.maskot,
  });

  final EdgeInsets aman;

  /// Letak vertikal (lihat [LetakMaskot.tengahY]).
  final double porsiY;

  /// Lebar maskot yang terlihat dari dinding (px); 0 = di balik dinding.
  final Animation<double> terlihat;

  /// Gerak pesan: 0 = belum memekar, 1 = penuh.
  final Animation<double> gerak;

  /// Geseran jari mendatar (px), positif = ke kanan.
  final Animation<double> geser;

  /// 9-R14: logo Splash terbang dari [terbangDari] ke tempatnya.
  final Animation<double> terbang;
  final Rect? terbangDari;

  final Widget? pesan;
  final Widget? maskot;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      // Di samping takik, maskot menyingkir di balik tepi area aman.
      clipper: _PotongDinding(aman.right),
      child: CustomMultiChildLayout(
        delegate: _TataMaskot(
          aman: aman,
          porsiY: porsiY,
          terlihat: terlihat,
          gerak: gerak,
          geser: geser,
          terbang: terbang,
          terbangDari: terbangDari,
        ),
        children: [
          if (pesan != null) LayoutId(id: _Bagian.pesan, child: pesan!),
          if (maskot != null) LayoutId(id: _Bagian.maskot, child: maskot!),
        ],
      ),
    );
  }
}

enum _Bagian { pesan, maskot }

class _PotongDinding extends CustomClipper<Rect> {
  const _PotongDinding(this.amanKanan);

  final double amanKanan;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, 0, math.max(0, size.width - amanKanan), size.height);

  @override
  bool shouldReclip(_PotongDinding lama) => lama.amanKanan != amanKanan;
}

class _TataMaskot extends MultiChildLayoutDelegate {
  _TataMaskot({
    required this.aman,
    required this.porsiY,
    required this.terlihat,
    required this.gerak,
    required this.geser,
    required this.terbang,
    required this.terbangDari,
  }) : super(relayout: Listenable.merge([terlihat, gerak, geser, terbang]));

  final EdgeInsets aman;
  final double porsiY;
  final Animation<double> terlihat;
  final Animation<double> gerak;
  final Animation<double> geser;
  final Animation<double> terbang;
  final Rect? terbangDari;

  @override
  void performLayout(Size size) {
    final dinding = size.width - aman.right;
    final tengah = LetakMaskot.tengahY(size, aman, porsiY);
    var kiri = dinding - terlihat.value + geser.value;

    if (hasChild(_Bagian.pesan)) {
      final ukuran = layoutChild(
        _Bagian.pesan,
        BoxConstraints(maxWidth: math.max(0, dinding), maxHeight: size.height),
      );
      kiri = dinding - ukuran.width + geser.value;
      positionChild(_Bagian.pesan, Offset(kiri, tengah - ukuran.height / 2));
      // Maskot ikut ke ujung kiri kapsul yang memekar.
      final (mekar, _) = KapsulPesan.mekarPada(
        gerak.value,
        menutup: gerak.status == AnimationStatus.reverse,
      );
      kiri += KapsulPesan.jarakTepi * mekar.clamp(0.0, 1.0);
    }

    if (hasChild(_Bagian.maskot)) {
      const sisi = MaskotSirkel.ukuran;
      final tempat = Rect.fromLTWH(kiri, tengah - sisi / 2, sisi, sisi);
      final asal = terbangDari;
      final kotak = asal == null
          ? tempat
          : Rect.lerp(
              asal,
              tempat,
              AppMotion.kurvaMelambat.transform(terbang.value.clamp(0.0, 1.0)),
            )!;
      layoutChild(_Bagian.maskot, BoxConstraints.tight(kotak.size));
      positionChild(_Bagian.maskot, kotak.topLeft);
    }
  }

  @override
  bool shouldRelayout(_TataMaskot lama) =>
      lama.aman != aman ||
      lama.porsiY != porsiY ||
      lama.terbangDari != terbangDari ||
      lama.terlihat != terlihat ||
      lama.gerak != gerak ||
      lama.geser != geser ||
      lama.terbang != terbang;
}

/// 9-C14: kapsul kaca pesan maskot. Lebarnya memekar lebih dulu dari lebar
/// maskot yang terlihat ([terlihat]), tingginya menyusul
/// ±[AppMotion.jedaTinggiPulau], masing-masing dengan satu lonjakan; isinya
/// muncul setelah bentuknya hampir penuh. Menutup: isi hilang dulu, lalu
/// bentuknya menyusut ke dinding tanpa lonjakan.
///
/// Yang dianimasikan bentuknya, bukan skala teksnya, jadi teks tidak pernah
/// gepeng. Kacanya hadir lewat [KacaBuram.kekuatan], bukan opasitas (9-R11).
class KapsulPesan extends StatelessWidget {
  const KapsulPesan({
    super.key,
    required this.gerak,
    required this.terlihat,
    required this.aman,
    required this.child,
  });

  final Animation<double> gerak;
  final Animation<double> terlihat;
  final EdgeInsets aman;

  /// Isi di sebelah kanan maskot.
  final Widget child;

  /// Jarak maskot ke tepi kiri kapsul saat penuh.
  static const jarakTepi = 6.0;
  static const _tinggiMin = MaskotSirkel.ukuran + jarakTepi * 2;

  static const _hadir = Interval(0, 0.25, curve: AppMotion.kurva);
  static const _lebar = Interval(0, 0.8, curve: KurvaMembal(0.05));
  static final _tinggi = Interval(
    AppMotion.jedaTinggiPulau.inMicroseconds / AppMotion.pulau.inMicroseconds,
    0.92,
    curve: const KurvaMembal(0.1),
  );
  static const _pudarIsi = Interval(0.26, 0.5, curve: AppMotion.kurva);
  static const _susut = Interval(0, 0.6, curve: AppMotion.kurva);
  static const _pudarTutup = Interval(0.55, 0.9);

  /// Kemajuan lebar & tinggi kapsul pada [t] (0 = sebesar maskot, 1 = penuh);
  /// melewati 1 sekali saat membuka.
  static (double lebar, double tinggi) mekarPada(
    double t, {
    bool menutup = false,
  }) => (
    (menutup ? _susut : _lebar).transform(t),
    (menutup ? _susut : _tinggi).transform(t),
  );

  /// Di dinding layar hanya sudut kirinya yang membulat; di samping takik
  /// (tidak ada dinding yang terlihat) semuanya.
  ShapeBorder get _bentuk => RoundedRectangleBorder(
    borderRadius: aman.right > 0
        ? const BorderRadius.all(Radius.circular(AppSizes.radiusXL))
        : const BorderRadius.horizontal(
            left: Radius.circular(AppSizes.radiusXL),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final layar = MediaQuery.sizeOf(context);
    final lebarMaks = math.max(
      MaskotSirkel.ukuran,
      math.min(
        LetakMaskot.lebarPesan,
        layar.width - aman.horizontal - LetakMaskot.sisaLebar,
      ),
    );
    // Material: gaya teks bawaan untuk isi di atas Navigator.
    final isi = Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _tinggiMin),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            jarakTepi + MaskotSirkel.ukuran + AppSizes.s,
            AppSizes.s,
            AppSizes.m,
            AppSizes.s,
          ),
          child: child,
        ),
      ),
    );
    return AnimatedBuilder(
      animation: gerak,
      builder: (context, isi) {
        final t = gerak.value;
        final menutup = gerak.status == AnimationStatus.reverse;
        final (lebar, tinggi) = mekarPada(t, menutup: menutup);
        return KacaBuram.tebal(
          warna: Theme.of(context).colorScheme.surfaceContainer,
          bentuk: _bentuk,
          // 9-J13: teks di atasnya hanya onSurface.
          cair: true,
          kekuatan: _hadir.transform(t),
          // 9-J16: tepinya mengental setelah selesai memekar.
          tenang: t == 1,
          child: _Mekar(
            lebar: lebar,
            tinggi: tinggi,
            lebarAwal: terlihat.value,
            lebarMaks: lebarMaks,
            // Yang memudar hanya isinya, bukan kacanya.
            child: Opacity(
              opacity: (menutup ? _pudarTutup : _pudarIsi).transform(t),
              child: isi,
            ),
          ),
        );
      },
      child: isi,
    );
  }
}

/// Bingkai yang ukurannya di antara (lebarAwal × ukuran maskot) dan ukuran penuh
/// [child] (paling lebar [lebarMaks]). [child] disusun sekali pada ukuran
/// penuhnya, rata kiri & di tengah vertikal.
class _Mekar extends SingleChildRenderObjectWidget {
  const _Mekar({
    required this.lebar,
    required this.tinggi,
    required this.lebarAwal,
    required this.lebarMaks,
    required super.child,
  });

  final double lebar;
  final double tinggi;
  final double lebarAwal;
  final double lebarMaks;

  @override
  _RenderMekar createRenderObject(BuildContext context) =>
      _RenderMekar(lebar, tinggi, lebarAwal, lebarMaks);

  @override
  void updateRenderObject(BuildContext context, _RenderMekar renderObject) =>
      renderObject.atur(lebar, tinggi, lebarAwal, lebarMaks);
}

class _RenderMekar extends RenderShiftedBox {
  _RenderMekar(this._lebar, this._tinggi, this._lebarAwal, this._lebarMaks)
    : super(null);

  double _lebar;
  double _tinggi;
  double _lebarAwal;
  double _lebarMaks;

  void atur(double lebar, double tinggi, double lebarAwal, double lebarMaks) {
    if (lebar == _lebar &&
        tinggi == _tinggi &&
        lebarAwal == _lebarAwal &&
        lebarMaks == _lebarMaks) {
      return;
    }
    _lebar = lebar;
    _tinggi = tinggi;
    _lebarAwal = lebarAwal;
    _lebarMaks = lebarMaks;
    markNeedsLayout();
  }

  Size _ukuranDari(Size anak, BoxConstraints batas) => batas.constrain(
    Size(
      math.max(0, lerpDouble(_lebarAwal, anak.width, _lebar)!),
      math.max(0, lerpDouble(MaskotSirkel.ukuran, anak.height, _tinggi)!),
    ),
  );

  BoxConstraints _batasAnak(BoxConstraints batas) =>
      BoxConstraints(maxWidth: _lebarMaks, maxHeight: batas.maxHeight);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final anak = child;
    if (anak == null) return constraints.smallest;
    return _ukuranDari(anak.getDryLayout(_batasAnak(constraints)), constraints);
  }

  @override
  void performLayout() {
    final anak = child;
    if (anak == null) {
      size = constraints.smallest;
      return;
    }
    anak.layout(_batasAnak(constraints), parentUsesSize: true);
    size = _ukuranDari(anak.size, constraints);
    (anak.parentData! as BoxParentData).offset = Offset(
      0,
      (size.height - anak.size.height) / 2,
    );
  }
}
