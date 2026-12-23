import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/theme/bahan_isi.dart';
import 'kaca_buram.dart';

/// 9-C8: gerak pil penanda yang "meleleh": tepi depan berangkat lebih dulu ke
/// arah tujuan sehingga pil melebar, lalu tepi belakang menyusul dan pil
/// menyusut pas di tempat barunya (pegas). Fungsi murni agar mudah diuji.
///
/// Dasar: Apple HIG Motion — kontinuitas ruang: mata mengikuti satu penanda
/// yang berpindah, bukan dua penanda yang hilang dan muncul.
Rect kotakMeleleh(Rect dari, Rect ke, double t) {
  if (t <= 0) return dari;
  if (t >= 1) return ke;
  final depan = AppMotion.kurvaMelambat.transform(t);
  // 9-C9: tepi belakang melewati tujuannya sekali (±7% dari perjalanannya)
  // lalu kembali, sehingga pil mendarat dengan satu lonjakan yang jelas.
  final belakang = const Interval(
    0.25,
    1,
    curve: AppMotion.kurvaMembalTipis,
  ).transform(t);
  double tepi(double a, double b, {required bool didepan}) =>
      a + (b - a) * (didepan ? depan : belakang);
  final keKanan = ke.center.dx >= dari.center.dx;
  final keBawah = ke.center.dy >= dari.center.dy;
  return Rect.fromLTRB(
    tepi(dari.left, ke.left, didepan: !keKanan),
    tepi(dari.top, ke.top, didepan: !keBawah),
    tepi(dari.right, ke.right, didepan: keKanan),
    tepi(dari.bottom, ke.bottom, didepan: keBawah),
  );
}

/// 9-C8: satu pil berwarna [warna] di kotak [kotak] (koordinat induknya) yang
/// meluncur meleleh setiap [kotak] berganti; bisa disela di tengah jalan.
/// Letakkan di dalam Stack di belakang isinya. Langsung berpindah bila gerak
/// dikurangi, atau bila [langsung] true (ukuran layar berubah).
class PilMeleleh extends StatefulWidget {
  const PilMeleleh({
    super.key,
    required this.kotak,
    required this.warna,
    this.bentuk = const StadiumBorder(),
    this.langsung = false,
  });

  final Rect kotak;
  final Color warna;
  final ShapeBorder bentuk;
  final bool langsung;

  /// Penanda pil yang terlihat (dipakai test).
  static const kunciPil = ValueKey('pil-meleleh');

  @override
  State<PilMeleleh> createState() => _PilMelelehState();
}

class _PilMelelehState extends State<PilMeleleh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: AppMotion.meleleh,
    value: 1,
  );
  late Rect _dari = widget.kotak;

  Rect get _kini => kotakMeleleh(_dari, widget.kotak, _kontrol.value);

  @override
  void didUpdateWidget(PilMeleleh oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kotak == widget.kotak) return;
    if (AppMotion.durasi(context, AppMotion.meleleh) == Duration.zero) {
      _kontrol.value = 1;
      return;
    }
    // Hanya ukuran ruangnya yang berubah: gerak yang sedang berjalan
    // diteruskan ke kotak baru, dan pil yang diam langsung mengikuti.
    if (widget.langsung) return;
    // Disela: berangkat dari bentuk pil yang sedang terlihat.
    _dari = kotakMeleleh(_dari, oldWidget.kotak, _kontrol.value);
    _kontrol.forward(from: 0);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _kontrol,
      builder: (context, pil) => Stack(
        children: [Positioned.fromRect(rect: _kini, child: pil!)],
      ),
      child: DecoratedBox(
        key: PilMeleleh.kunciPil,
        decoration: ShapeDecoration(color: widget.warna, shape: widget.bentuk),
      ),
    );
  }
}

/// 9-C8: pil meleleh di belakang deretan [jumlah] kolom sama lebar (tab bawah,
/// strip tanggal): menempati kolom ke-[indeks] dengan jarak [jarak] dari tepi
/// kolomnya.
class PilKolom extends StatefulWidget {
  const PilKolom({
    super.key,
    required this.jumlah,
    required this.indeks,
    required this.warna,
    this.bentuk = const StadiumBorder(),
    this.jarak = EdgeInsets.zero,
    this.seret,
  });

  /// 9-C9: letak pil (dalam kolom, boleh pecahan) selama jari menyeretnya;
  /// null = di [indeks]. Dilepas → pil meluncur dari letak jari ke kolomnya.
  final ValueNotifier<double?>? seret;

  final int jumlah;
  final int indeks;
  final Color warna;
  final ShapeBorder bentuk;
  final EdgeInsets jarak;

  @override
  State<PilKolom> createState() => _PilKolomState();
}

class _PilKolomState extends State<PilKolom> {
  /// Ukuran induk terakhir; bila berubah, pil langsung mengikuti tanpa gerak.
  Size? _ukuran;

  @override
  Widget build(BuildContext context) {
    // P7: lebar kolom mengikuti lebar induknya.
    return LayoutBuilder(
      builder: (context, batas) {
        final ukuran = batas.biggest;
        final berubah = _ukuran != null && _ukuran != ukuran;
        _ukuran = ukuran;
        final lebar = ukuran.width / widget.jumlah;
        Widget pil(double? diseret) => PilMeleleh(
          kotak: widget.jarak.deflateRect(
            Rect.fromLTWH(
              lebar * (diseret ?? widget.indeks),
              0,
              lebar,
              ukuran.height,
            ),
          ),
          warna: widget.warna,
          bentuk: widget.bentuk,
          langsung: berubah || diseret != null,
        );
        final seret = widget.seret;
        return seret == null
            ? pil(null)
            : ValueListenableBuilder<double?>(
                valueListenable: seret,
                builder: (context, diseret, _) => pil(diseret),
              );
      },
    );
  }
}

/// 9-C8: pil meleleh di belakang tujuan yang letaknya tidak seragam
/// (NavigationRail): kotak [kunci] ke-[indeks] diukur setelah setiap frame
/// yang membangunnya, lalu pil berukuran [ukuranPil] diletakkan di tengahnya.
/// [child] digambar di atas pil.
class PilTerukur extends StatefulWidget {
  const PilTerukur({
    super.key,
    required this.kunci,
    required this.indeks,
    required this.ukuranPil,
    required this.warna,
    required this.child,
  });

  final List<GlobalKey> kunci;
  final int indeks;
  final Size ukuranPil;
  final Color warna;
  final Widget child;

  @override
  State<PilTerukur> createState() => _PilTerukurState();
}

class _PilTerukurState extends State<PilTerukur> {
  Rect? _kotak;
  int? _indeksTerukur;
  bool _langsung = false;

  /// Letak pil di koordinat widget ini; null bila tujuan belum terpasang.
  Rect? _ukur() {
    final sini = context.findRenderObject();
    final tujuan = widget.kunci[widget.indeks].currentContext
        ?.findRenderObject();
    if (sini is! RenderBox || tujuan is! RenderBox) return null;
    if (!sini.hasSize || !tujuan.hasSize) return null;
    final tengah = tujuan.localToGlobal(
      tujuan.size.center(Offset.zero),
      ancestor: sini,
    );
    return Rect.fromCenter(
      center: tengah,
      width: widget.ukuranPil.width,
      height: widget.ukuranPil.height,
    );
  }

  void _perbarui() {
    if (!mounted) return;
    final kotak = _ukur();
    if (kotak == null || kotak == _kotak) return;
    setState(() {
      // Tujuan sama tetapi letaknya bergeser (layar diputar): tanpa gerak.
      _langsung = _indeksTerukur == widget.indeks;
      _indeksTerukur = widget.indeks;
      _kotak = kotak;
    });
  }

  @override
  Widget build(BuildContext context) {
    SchedulerBinding.instance.addPostFrameCallback((_) => _perbarui());
    final kotak = _kotak;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: kotak == null
              ? const SizedBox.shrink()
              : PilMeleleh(
                  kotak: kotak,
                  warna: widget.warna,
                  langsung: _langsung,
                ),
        ),
        widget.child,
      ],
    );
  }
}

/// 9-C8: indikator TabBar berbahan kaca: pil berwarna [warna] dengan tepi
/// cahaya ([terang], [redup], [gelap]; lihat [PelukisTepiCahaya]). Dipakai bersama
/// `TabIndicatorAnimation.elastic`, sehingga pil meluncur sambil meregang.
class IndikatorKaca extends Decoration {
  const IndikatorKaca({
    required this.warna,
    required this.terang,
    required this.redup,
    required this.gelap,
  });

  /// Indikator TabBar aplikasi: primaryContainer (teks onPrimaryContainer dari
  /// tema) dengan tepi cahaya [TepiCahaya].
  /// 9-J15: [solid] (Kurangi transparansi) = pekat tanpa tepi cahaya.
  factory IndikatorKaca.untuk(ColorScheme scheme, {bool solid = false}) {
    final (terang, redup) = TepiCahaya.warna(scheme);
    if (solid) {
      final tanpa = scheme.scrim.withValues(alpha: 0);
      return IndikatorKaca(
        warna: scheme.primaryContainer,
        terang: tanpa,
        redup: tanpa,
        gelap: tanpa,
      );
    }
    return IndikatorKaca(
      warna: scheme.primaryContainer.withValues(alpha: BahanIsi.alfaWarna),
      terang: terang,
      redup: redup,
      gelap: scheme.scrim,
    );
  }

  final Color warna;
  final Color terang;
  final Color redup;
  final Color gelap;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _PelukisIndikator(this);

  @override
  bool operator ==(Object other) =>
      other is IndikatorKaca &&
      other.warna == warna &&
      other.terang == terang &&
      other.redup == redup &&
      other.gelap == gelap;

  @override
  int get hashCode => Object.hash(warna, terang, redup, gelap);
}

class _PelukisIndikator extends BoxPainter {
  _PelukisIndikator(this.hias);

  final IndikatorKaca hias;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final kotak = offset & configuration.size!;
    final pil = RRect.fromRectAndRadius(
      kotak,
      Radius.circular(kotak.height / 2),
    );
    canvas.drawRRect(pil, Paint()..color = hias.warna);
    // 9-J15: tepi cahaya yang sama dengan kaca isi lainnya.
    BentukKaca.kapsul(
      terang: hias.terang,
      redup: hias.redup,
      gelap: hias.gelap,
    ).paint(canvas, kotak);
  }
}

/// 9-C8: getar ringan saat tab TabBar diketuk (bukan saat digeser).
void getarTab(int indeks) => AppHaptik.ringan();
