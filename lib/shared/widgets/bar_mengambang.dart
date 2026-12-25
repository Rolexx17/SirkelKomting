import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show BoxHitTestResult, BoxParentData, RenderShiftedBox;

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import 'kaca_buram.dart';
import 'kartu_kaca.dart';
import 'kendali_maskot.dart';
import 'tombol_kaca.dart';

/// 9-C18: kapan judul ringkas (dan kaca bar lainnya) muncul dan hilang, menurut
/// sisa judul besar yang masih terlihat (px). Batas munculnya lebih kecil daripada
/// batas hilangnya, sehingga guliran yang berhenti tepat di batasnya, atau jari
/// yang bergetar di sana, tidak membuatnya berkedip.
///
/// Semua bagian bar memakai satu objek ini. [perbarui] boleh dipanggil beberapa
/// kali dalam satu frame: sisa yang sama selalu memberi jawaban yang sama.
class AmbangBar {
  AmbangBar({this._muncul = 0, this._hilang = double.infinity});

  double _muncul;
  double _hilang;
  bool _tampil = false;

  bool get tampil => _tampil;

  /// Muncul saat sisanya ≤ [muncul], hilang lagi saat ≥ [hilang].
  void atur({required double muncul, required double hilang}) {
    assert(hilang > muncul);
    _muncul = muncul;
    _hilang = hilang;
  }

  bool perbarui(double sisa) {
    if (_tampil ? sisa >= _hilang : sisa <= _muncul) _tampil = !_tampil;
    return _tampil;
  }
}

/// 9-C18: [AmbangBar] untuk semua yang berada di dalam satu SliverAppBar: tombol,
/// kapsul judul, dan jalur di baliknya.
class LingkupBar extends InheritedWidget {
  const LingkupBar({super.key, required this.ambang, required super.child});

  final AmbangBar ambang;

  static double? _sisa(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    return ukuran == null ? null : ukuran.currentExtent - ukuran.minExtent;
  }

  /// true = judul besarnya sudah lewat, jadi judul ringkas yang tampil.
  static bool judulLewat(BuildContext context) {
    final sisa = _sisa(context);
    final lingkup = context.dependOnInheritedWidgetOfExactType<LingkupBar>();
    return sisa != null && (lingkup?.ambang.perbarui(sisa) ?? false);
  }

  /// true = ada isi yang tergulir ke balik bar, jadi jalurnya digambar dan
  /// tombolnya berupa kaca. Selain setelah [judulLewat], juga saat hanya isi tab
  /// yang tergulir (SliverJudulBesar.paksaKaca).
  static bool tergulir(BuildContext context) {
    final lewat = judulLewat(context);
    final diBalik =
        context
            .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()
            ?.isScrolledUnder ??
        false;
    return lewat || diBalik;
  }

  /// true = [context] berada di dalam bar yang isinya bisa lewat di baliknya.
  static bool ada(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupBar>() != null;

  @override
  bool updateShouldNotify(LingkupBar lama) => !identical(lama.ambang, ambang);
}

/// 9-C18: tombol ikon di bar judul besar. Di puncak halaman tanpa alas; begitu isi
/// tergulir di baliknya menjadi [TombolKaca] yang mengambang (9-C29: juga di
/// kepala yang menyatu).
class TombolBar extends StatelessWidget {
  const TombolBar({super.key, required this.child});

  /// BackButton atau IconButton; efek tekannya dari [TombolKaca].
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      TombolKaca(melayang: LingkupBar.tergulir(context), child: child);
}

/// 9-C18: judul ringkas di kapsul kaca cair di tengah bar, di antara tombol-
/// tombolnya. Lebarnya mengikuti [child]; yang tidak muat dipotong elipsis.
///
/// Muncul dengan membal dari tengahnya ([AppMotion.membal]), dan menyusut kembali
/// ke sana saat [tampil] false. Isinya disusun sekali seukuran akhirnya; yang
/// bergerak hanya skalanya, dan setelah diam tidak meminta frame lagi.
///
/// Di atas kaca cair teksnya hanya onSurface. 9-C29: kapsul yang sama dipakai
/// semua judul ringkas, juga di kepala yang menyatu (kolom cari, filter, TabBar).
///
/// 9-J24: bila maskotnya tinggal di [awalan], pesannya tumbuh dari kapsul ini
/// ([KapsulMaskot]). Selama itu kapsulnya kosong (tanpa kaca & teks), tetapi
/// tempatnya tetap dan judulnya tetap dibacakan.
///
/// Dasar: Apple HIG — kontinuitas ruang: nama halaman tidak pernah hilang, hanya
/// berpindah ke tempat yang lebih kecil.
class KapsulJudul extends StatefulWidget {
  const KapsulJudul({
    super.key,
    required this.tampil,
    this.tetap = false,
    this.awalan,
    required this.child,
  });

  final bool tampil;

  /// true = [child] selalu terlihat, juga tanpa kapsulnya: halaman yang tidak
  /// punya judul besar (Detail materi).
  final bool tetap;

  /// Tempat maskot di kiri teks, sebesar [ukuranAwalan] dengan area ketuk
  /// [ketukAwalan]; null = tanpa tempat.
  final Widget? awalan;
  final Widget child;

  /// Tinggi paling kecilnya; judul dua baris (Pembaca) boleh sedikit lebih
  /// tinggi di huruf besar, asal tetap di dalam bar.
  static const tinggi = 40.0;
  static const ukuranAwalan = 28.0;
  static const ketukAwalan = 44.0;

  /// Penanda kaca kapsulnya (dipakai test).
  static const kunciKaca = ValueKey('kapsul-judul');

  static const _skalaAwal = 0.6;
  static const _puncak = 1.06;

  /// Awalannya sepusat dengan ujung kapsul yang membulat.
  static const _tepiAwalan = (tinggi - ukuranAwalan) / 2;

  /// Kapsul tempat [context] menjadi [awalan]-nya; tidak mendaftar sebagai
  /// pendengar.
  static KapsulMaskot? di(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_LingkupKapsul>()?.kapsul;

  @override
  State<KapsulJudul> createState() => _KapsulJudulState();
}

class _LingkupKapsul extends InheritedWidget {
  const _LingkupKapsul({required this.kapsul, required super.child});

  final KapsulMaskot kapsul;

  @override
  bool updateShouldNotify(_LingkupKapsul lama) =>
      !identical(lama.kapsul, kapsul);
}

class _KapsulJudulState extends State<KapsulJudul>
    with SingleTickerProviderStateMixin
    implements KapsulMaskot {
  static final _kendali = KendaliMaskot.bersama;

  // unbounded: pegasnya melewati 1 sebentar.
  late final AnimationController _hadir;

  /// Badan kapsulnya, tanpa ruang ketuk di sekitarnya.
  final _kunciBadan = GlobalKey();

  @override
  void initState() {
    super.initState();
    _hadir = AnimationController.unbounded(
      vsync: this,
      value: widget.tampil ? 1 : 0,
    );
    _kendali.addListener(_saatKendaliBerubah);
  }

  void _saatKendaliBerubah() {
    if (mounted && widget.awalan != null) setState(() {});
  }

  /// 9-J24: true selama pesan maskot menempati kapsul ini. Syaratnya sama dengan
  /// rumah maskot yang aktif (RumahMaskot): halaman teratas, tab yang tampil, dan
  /// tidak tertutup.
  bool _kosong(BuildContext context) =>
      Visibility.of(context) &&
      (ModalRoute.isCurrentOf(context) ?? true) &&
      widget.awalan != null &&
      widget.tampil &&
      _kendali.diLuar &&
      !_kendali.terhalang;

  @override
  Rect? get kotakKapsul {
    if (!mounted || !widget.tampil) return null;
    final kotak = _kunciBadan.currentContext?.findRenderObject();
    return kotak is RenderBox && kotak.attached && kotak.hasSize
        ? MatrixUtils.transformRect(
            kotak.getTransformTo(null),
            Offset.zero & kotak.size,
          )
        : null;
  }

  @override
  Rect get tempatMaskot {
    final tinggi = kotakKapsul?.height ?? KapsulJudul.tinggi;
    return Rect.fromLTWH(
      KapsulJudul._tepiAwalan,
      (tinggi - KapsulJudul.ukuranAwalan) / 2,
      KapsulJudul.ukuranAwalan,
      KapsulJudul.ukuranAwalan,
    );
  }

  @override
  Widget get salinan {
    final media = context.getInheritedWidgetOfExactType<MediaQuery>();
    final isi = Center(child: _susunIsi(const SizedBox.shrink()));
    return InheritedTheme.capture(
      from: context,
      to: null,
    ).wrap(media == null ? isi : MediaQuery(data: media.data, child: isi));
  }

  @override
  void didUpdateWidget(KapsulJudul oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tampil == widget.tampil) return;
    // 9-J24: selama maskotnya di luar kapsulnya kosong, jadi ia langsung di
    // ukuran akhirnya, siap menerima pesan yang menyusut ke sana.
    final langsung =
        AppMotion.durasi(context, AppMotion.lamaMembal) == Duration.zero ||
        (widget.awalan != null && _kendali.diLuar);
    if (langsung) {
      _hadir.value = widget.tampil ? 1 : 0;
    } else if (widget.tampil) {
      _hadir.animateWith(
        AppMotion.membal(awal: _hadir.value, puncak: KapsulJudul._puncak),
      );
    } else {
      _hadir.animateTo(0, duration: AppMotion.pendek, curve: AppMotion.kurva);
    }
  }

  @override
  void dispose() {
    _kendali.removeListener(_saatKendaliBerubah);
    _hadir.dispose();
    super.dispose();
  }

  Widget _susunIsi(Widget? awalan) => Padding(
    padding: EdgeInsets.only(
      left: awalan == null ? AppSizes.m : KapsulJudul._tepiAwalan,
      right: AppSizes.m,
      top: AppSizes.xs / 2,
      bottom: AppSizes.xs / 2,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (awalan != null) ...[
          SizedBox.square(dimension: KapsulJudul.ukuranAwalan, child: awalan),
          const SizedBox(width: AppSizes.s),
        ],
        Flexible(child: widget.child),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final awalan = widget.awalan;
    final kosong = _kosong(context);
    final isi = _susunIsi(
      awalan == null ? null : _LingkupKapsul(kapsul: this, child: awalan),
    );
    return AnimatedBuilder(
      animation: _hadir,
      builder: (context, isi) {
        final nilai = _hadir.value;
        final ada = widget.tampil || nilai > 0;
        if (!ada && !widget.tetap) return const SizedBox.shrink();
        final hadir = nilai.clamp(0.0, 1.0);
        final skala =
            KapsulJudul._skalaAwal + (1 - KapsulJudul._skalaAwal) * nilai;
        // Yang sedang pergi tidak dibacakan: judul besarnya sudah kembali.
        final kapsul = ExcludeSemantics(
          excluding: !widget.tampil && !widget.tetap,
          child: ConstrainedBox(
            key: _kunciBadan,
            constraints: const BoxConstraints(minHeight: KapsulJudul.tinggi),
            // P6: Stack. Ukurannya dari isinya, kacanya mengisi.
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (ada && !kosong)
                  Positioned.fill(
                    child: Transform.scale(
                      scale: skala,
                      child: KacaBuram.tipis(
                        key: KapsulJudul.kunciKaca,
                        cair: true,
                        kekuatan: hadir,
                        tenang: !_hadir.isAnimating,
                      ),
                    ),
                  ),
                // Kapsulnya yang membal; opasitas hanya untuk teksnya.
                Transform.scale(
                  scale: widget.tetap ? 1 : skala,
                  child: Opacity(
                    opacity: kosong ? 0 : (widget.tetap ? 1 : hadir),
                    // Judulnya tetap satu header bagi pembaca layar.
                    alwaysIncludeSemantics: kosong,
                    child: isi,
                  ),
                ),
              ],
            ),
          ),
        );
        return awalan == null ? kapsul : _RuangKetuk(child: kapsul);
      },
      child: isi,
    );
  }
}

/// 9-C16: memperluas area ketuk [KapsulJudul.awalan] menjadi
/// [KapsulJudul.ketukAwalan] ke segala arah tanpa mengubah tampilan kapsulnya:
/// ruangnya paling sedikit setinggi itu, dan sentuhan di ujung kirinya
/// diteruskan ke titik tengah awalannya (cara yang sama dengan area ketuk 48 px
/// tombol Material).
class _RuangKetuk extends SingleChildRenderObjectWidget {
  const _RuangKetuk({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderRuangKetuk();
}

class _RenderRuangKetuk extends RenderShiftedBox {
  _RenderRuangKetuk() : super(null);

  static BoxConstraints _batasAnak(BoxConstraints batas) =>
      batas.copyWith(minHeight: 0);

  static Size _ukuranDari(Size anak, BoxConstraints batas) => batas.constrain(
    Size(anak.width, math.max(anak.height, KapsulJudul.ketukAwalan)),
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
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

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (position.dx > KapsulJudul.ketukAwalan) {
      return super.hitTest(result, position: position);
    }
    // Awalannya sepusat dengan ujung kapsul yang membulat.
    final tengah = Offset(KapsulJudul.tinggi / 2, size.height / 2);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(tengah),
      position: tengah,
      hitTest: (hasil, _) => super.hitTest(hasil, position: tengah),
    );
  }
}

/// 8-C3: TabBar di dalam wadah pil (9-E15: kaca isi) sehingga tampak seperti
/// tombol tersegmen; indikatornya pil kaca (9-C8). 9-C19: dipakai semua TabBar yang
/// menempel di kepala halaman (Sirkel saya, Simpanan).
class TabTersegmen extends StatelessWidget implements PreferredSizeWidget {
  const TabTersegmen({super.key, required this.tabBar});

  final TabBar tabBar;

  /// Jarak wadah ke tab.
  static const jarakDalam = AppSizes.xs / 2;

  @override
  Size get preferredSize =>
      Size.fromHeight(tabBar.preferredSize.height + jarakDalam * 2);

  @override
  Widget build(BuildContext context) {
    final bahan = context.kacaIsi;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      child: WadahKaca(
        ragam: RagamKaca.isian,
        warna: bahan.isian,
        bentuk: bahan.kapsul,
        padding: const EdgeInsets.all(jarakDalam),
        child: tabBar,
      ),
    );
  }
}
