import 'dart:ui' as ui show FragmentShader;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../core/constants/app_motion.dart';
import '../../core/theme/bahan_isi.dart';
import 'kaca_buram.dart';
import 'kaca_cair.dart';
import 'kaca_isi.dart';
import 'lingkup_latar.dart';

/// 9-J17: alas kaca di belakang [child] yang membelokkan latar halaman di
/// baliknya ([KacaIsi]). Digambar di atas latar BahanIsi milik komponennya
/// sendiri; karena hasilnya pekat, latar itu tertutup selama lensanya hadir dan
/// langsung terlihat lagi bila tidak. Jadi cadangannya bukan tiruan, melainkan
/// komponen yang sama.
///
/// Memakai cadangannya, dengan pudar [AppMotion.latarMuncul], bila: shader atau
/// gambar latarnya belum siap, "Kurangi transparansi" menyala, [aktif] false,
/// atau bar judul tempatnya berada sudah menjadi kaca (halaman digulir). Tanpa
/// [LingkupLatar] (sheet, dialog, di dalam kartu lain, test) tidak ada lensa,
/// hanya kilaunya ([KilauKaca]), yang selalu berada di belakang [child].
class AlasKaca extends StatelessWidget {
  const AlasKaca({
    super.key,
    required this.ragam,
    required this.warna,
    required this.bentuk,
    this.aktif = true,
    this.gambarTepi = false,
    this.bertinta = false,
    this.berkilau = true,
    this.lapisan,
    required this.child,
  });

  /// Kepekatan isi di tengah & di tepi.
  final RagamKaca ragam;

  /// Warna isi; kepekatannya diabaikan (dari [ragam]).
  final Color warna;
  final ShapeBorder bentuk;
  final bool aktif;

  /// true = garis tepinya ikut digambar, karena yang asli (di latar komponennya)
  /// tertutup alas ini. Card menggambarnya di depan: false.
  final bool gambarTepi;

  /// true = lapisan tekan InkWell & ListTile di dalam [child] tergambar di atas
  /// alas ini, bukan di balik kartunya.
  final bool bertinta;

  /// false = cadangannya tanpa kilau, untuk tombol tanpa latar (tombol teks di
  /// dalam dialog & menu).
  final bool berkilau;

  /// Warna lapisan tekan tombol; null = bukan tombol.
  final Color? lapisan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final latar = KacaIsi.diizinkan ? LingkupLatar.maybeOf(context) : null;
    final utama = ragam == RagamKaca.utama;
    if (latar == null) {
      return KilauKaca(
        bentuk: bentuk,
        utama: utama,
        aktif: aktif && berkilau,
        child: child,
      );
    }
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final (tengah, tepi) = gelap ? ragam.gelap : ragam.terang;
    // P6: Stack. passthrough: ukurannya = ukuran child, seperti tanpa alas.
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: _AlasMemudar(
            latar: latar,
            bentuk: bentuk,
            isi: warna,
            tengah: tengah,
            tepi: tepi,
            utama: utama,
            berkilau: aktif && berkilau,
            gambarTepi: gambarTepi,
            aktif: aktif,
            lapisan: lapisan,
          ),
        ),
        LingkupLatar.tanpa(
          bertinta
              ? Material(type: MaterialType.transparency, child: child)
              : child,
        ),
      ],
    );
  }
}

/// Bagian [AlasBelakang.child] yang ditempati alasnya.
enum SasaranAlas {
  /// Seluruhnya (SearchBar).
  utuh,

  /// Badan chip, tanpa ruang ketuk 48 di sekelilingnya.
  badanChip,

  /// Kotak kolom isian, tanpa helper & galat di bawahnya.
  kolom,
}

/// 9-E16: lensa di BELAKANG komponen yang latarnya tidak bisa diganti dari luar
/// (chip, SearchBar, kolom isian). Lensanya tanpa warna; warna isian, warna
/// terpilih, garis tepi, dan perilakunya tetap milik komponen itu, yang memang
/// sudah tembus pandang.
class AlasBelakang extends StatelessWidget {
  const AlasBelakang({
    super.key,
    required this.sasaran,
    required this.bentuk,
    required this.child,
  });

  final SasaranAlas sasaran;
  final ShapeBorder bentuk;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!KacaIsi.diizinkan) return child;
    final latar = LingkupLatar.maybeOf(context);
    if (latar == null) return child;
    final tema = Theme.of(context);
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: _AlasMemudar(
            latar: latar,
            bentuk: bentuk,
            isi: tema.colorScheme.surface,
            tengah: 0,
            tepi: 0,
            gambarTepi: false,
            aktif: true,
            sasaran: sasaran,
          ),
        ),
        // Tidak ada alas di dalam alas: DropdownMenu ikut menyusun semua butir
        // menunya (TextButton) untuk mengukur lebarnya.
        LingkupLatar.tanpa(
          // Chip menggambar canvasColor yang pekat di bawah warnanya sendiri.
          // Susunannya tetap sama saat transparansi dikurangi (GlobalKey tur).
          sasaran == SasaranAlas.badanChip
              ? Theme(
                  data: context.kacaIsi.solid
                      ? tema
                      : tema.copyWith(canvasColor: Colors.transparent),
                  child: child,
                )
              : child,
        ),
      ],
    );
  }
}

/// Alas yang memudar masuk & keluar saat [aktif] berganti.
class _AlasMemudar extends StatelessWidget {
  const _AlasMemudar({
    required this.latar,
    required this.bentuk,
    required this.isi,
    required this.tengah,
    required this.tepi,
    this.utama = false,
    this.berkilau = true,
    required this.gambarTepi,
    required this.aktif,
    this.lapisan,
    this.sasaran = SasaranAlas.utuh,
  });

  final LatarMatang latar;
  final ShapeBorder bentuk;
  final Color isi;
  final double tengah;
  final double tepi;

  /// true = cahaya untuk kaca berwarna primary.
  final bool utama;

  /// Kilau cadangannya, selama lensanya belum menutupinya.
  final bool berkilau;
  final bool gambarTepi;
  final bool aktif;
  final Color? lapisan;
  final SasaranAlas sasaran;

  @override
  Widget build(BuildContext context) {
    final bahan = context.kacaIsi;
    // Di bar judul yang sudah menjadi kaca, yang ada di baliknya bukan lagi
    // latar halaman, melainkan isi yang tergulir.
    final diBarKaca =
        context
            .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()
            ?.isScrolledUnder ??
        false;
    Widget alas(double kuat, Color? lapis) => _Alas(
      latar: latar,
      bentuk: bentuk,
      isi: isi,
      tengah: tengah,
      tepi: tepi,
      terang: utama ? bahan.terangUtama : bahan.terang,
      kilau: utama ? bahan.kilauUtama : bahan.kilau,
      berkilau: berkilau && !bahan.solid,
      gambarTepi: gambarTepi,
      kuat: kuat,
      lapisan: lapis ?? isi.withValues(alpha: 0),
      sasaran: sasaran,
    );
    // Umpan balik: lensa ↔ cadangannya berganti dengan pudar, dan lapisan tekan
    // muncul-hilang halus seperti lapisan bawaan tombol.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: aktif && !diBarKaca && !bahan.solid ? 1 : 0),
      duration: AppMotion.durasi(context, AppMotion.latarMuncul),
      builder: (context, kuat, _) => lapisan == null
          ? alas(kuat, null)
          : TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: lapisan),
              duration: AppMotion.durasi(context, AppMotion.tekan),
              builder: (context, lapis, _) => alas(kuat, lapis),
            ),
    );
  }
}

/// Semua yang menentukan gambar satu alas. Record, jadi nilai yang sama tidak
/// menggambar ulang.
typedef _Aturan = ({
  ShapeBorder bentuk,
  TextDirection? arah,
  Color isi,
  double tengah,
  double tepi,
  Color terang,
  Color kilau,
  bool berkilau,
  bool gambarTepi,
  double kuat,
  Color lapisan,
  SasaranAlas sasaran,
  double ditekan,
});

class _Alas extends LeafRenderObjectWidget {
  const _Alas({
    required this.latar,
    required this.bentuk,
    required this.isi,
    required this.tengah,
    required this.tepi,
    required this.terang,
    required this.kilau,
    required this.berkilau,
    required this.gambarTepi,
    required this.kuat,
    required this.lapisan,
    required this.sasaran,
  });

  final LatarMatang latar;
  final ShapeBorder bentuk;
  final Color isi;
  final double tengah;
  final double tepi;
  final Color terang;
  final Color kilau;
  final bool berkilau;
  final bool gambarTepi;
  final double kuat;
  final Color lapisan;
  final SasaranAlas sasaran;

  _Aturan _aturan(BuildContext context, LingkupKetuk? ketuk) => (
    bentuk: bentuk,
    arah: Directionality.maybeOf(context),
    isi: isi,
    tengah: tengah,
    tepi: tepi,
    terang: terang,
    kilau: kilau,
    berkilau: berkilau,
    gambarTepi: gambarTepi,
    kuat: kuat,
    lapisan: lapisan,
    sasaran: sasaran,
    ditekan: ketuk?.ditekan ?? 0,
  );

  /// Semua guliran yang menggeser alas ini, dari yang terdekat. Yang di luarnya
  /// dibaca tanpa ketergantungan: bila posisinya diganti, LatarMatang.pantau
  /// tetap menyusulkannya.
  static List<ScrollPosition> _guliran(BuildContext context) {
    final daftar = <ScrollPosition>[];
    ScrollableState? gulir = Scrollable.maybeOf(context);
    while (gulir != null) {
      daftar.add(gulir.position);
      gulir = gulir.context.findAncestorStateOfType<ScrollableState>();
    }
    return daftar;
  }

  @override
  RenderAlasKaca createRenderObject(BuildContext context) {
    final ketuk = LingkupKetuk.maybeOf(context);
    return RenderAlasKaca._(
      latar,
      _aturan(context, ketuk),
      _guliran(context),
      ketuk?.skala,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderAlasKaca renderObject) {
    final ketuk = LingkupKetuk.maybeOf(context);
    renderObject._atur(
      latar,
      _aturan(context, ketuk),
      _guliran(context),
      ketuk?.skala,
    );
  }
}

/// Menggambar satu alas. Lapisan gambarnya sendiri ([isRepaintBoundary]), jadi
/// digambar ulang tanpa menyentuh isi kartunya, dan hanya bila guliran, geseran
/// latar, tekanan jari, atau letaknya berubah. Letaknya dibaca saat menggambar,
/// setelah layout, sehingga tidak pernah tertinggal satu frame saat digulir.
///
/// Publik agar letak & banyak penggambarannya bisa diperiksa test.
class RenderAlasKaca extends RenderBox implements PemantauLetak {
  RenderAlasKaca._(this._latar, this._aturan, this._gulir, this._skala);

  LatarMatang _latar;
  _Aturan _aturan;
  List<ScrollPosition> _gulir;
  Animation<double>? _skala;

  ui.FragmentShader? _shader;
  Rect? _letak;
  RenderBox? _sasaran;

  /// true setelah diminta menggambar ulang, sampai benar-benar digambar. Alas
  /// di tab yang tersembunyi tetap true, jadi tidak ikut diperiksa.
  bool _kotor = true;

  /// Letaknya di latar saat terakhir digambar; null = memakai cadangannya.
  Rect? get letak => _letak;

  /// Berapa kali alas ini digambar.
  int get jumlahGambar => _jumlahGambar;
  int _jumlahGambar = 0;

  void _atur(
    LatarMatang latar,
    _Aturan aturan,
    List<ScrollPosition> gulir,
    Animation<double>? skala,
  ) {
    if (!identical(latar, _latar) ||
        !identical(skala, _skala) ||
        !listEquals(gulir, _gulir)) {
      if (attached) _berhentiMendengar();
      _latar = latar;
      _skala = skala;
      _gulir = gulir;
      if (attached) _dengarkan();
      markNeedsPaint();
    }
    if (aturan != _aturan) {
      _aturan = aturan;
      markNeedsPaint();
    }
  }

  void _dengarkan() {
    _latar
      ..addListener(markNeedsPaint)
      ..daftar(this);
    for (final posisi in _gulir) {
      posisi.addListener(markNeedsPaint);
    }
    _skala?.addListener(markNeedsPaint);
  }

  void _berhentiMendengar() {
    _latar
      ..removeListener(markNeedsPaint)
      ..cabut(this);
    for (final posisi in _gulir) {
      posisi.removeListener(markNeedsPaint);
    }
    _skala?.removeListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _dengarkan();
  }

  @override
  void detach() {
    _berhentiMendengar();
    _sasaran = null;
    super.detach();
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }

  @override
  void markNeedsPaint() {
    _kotor = true;
    super.markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.biggest;

  /// Kotak yang ditempati alas di koordinatnya sendiri.
  Rect? _kotakAlas() {
    final utuh = Offset.zero & size;
    if (_aturan.sasaran == SasaranAlas.utuh) {
      return kotakKaca(_aturan.bentuk, utuh);
    }
    final induk = parent;
    if (induk is! RenderStack) return null;
    var sasaran = _sasaran;
    if (sasaran == null || !sasaran.attached) {
      final isi = induk.childAfter(this);
      sasaran = _sasaran = isi == null ? null : _cari(isi);
    }
    if (sasaran == null || !sasaran.hasSize) return null;
    // Alas ini selalu di titik asal Stack-nya (Positioned.fill).
    return MatrixUtils.transformRect(
      sasaran.getTransformTo(induk),
      Offset.zero & sasaran.size,
    );
  }

  RenderBox? _cari(RenderObject akar) {
    final cocok = switch (_aturan.sasaran) {
      SasaranAlas.badanChip => akar is RenderPhysicalShape,
      // Garis tepi kolom: satu-satunya yang digambar di depan selebar kolomnya.
      SasaranAlas.kolom =>
        akar is RenderCustomPaint &&
            akar.foregroundPainter != null &&
            akar.hasSize &&
            akar.size.width >= size.width - 1,
      SasaranAlas.utuh => true,
    };
    if (cocok && akar is RenderBox) return akar;
    RenderBox? hasil;
    akar.visitChildren((anak) => hasil ??= _cari(anak));
    return hasil;
  }

  /// Letak [kotak] di gambar latar, sudah termasuk geserannya; null bila alas
  /// ini tidak berada di atas latar itu (misalnya di dalam menu, yang digambar
  /// di Overlay).
  Rect? _hitungLetak(Rect kotak) {
    final dasar = _latar.kotak();
    if (dasar == null || !dasar.hasSize) return null;
    RenderObject? leluhur = parent;
    while (leluhur != null && !identical(leluhur, dasar)) {
      leluhur = leluhur.parent;
    }
    if (leluhur == null) return null;
    return MatrixUtils.transformRect(
      getTransformTo(dasar),
      kotak,
    ).translate(0, _latar.geser);
  }

  /// Selisih letak (piksel logis) yang belum terlihat.
  static const _toleransi = 0.05;

  @override
  void periksaLetak() {
    final lama = _letak;
    if (_kotor || lama == null || !attached || !hasSize) return;
    final kotak = _kotakAlas();
    final baru = kotak == null ? null : _hitungLetak(kotak);
    if (baru == null ||
        (baru.topLeft - lama.topLeft).distance > _toleransi ||
        (baru.bottomRight - lama.bottomRight).distance > _toleransi) {
      markNeedsPaint();
    }
  }

  /// 0 = tidak ditekan, 1 = ditekan; melewati 0 sebentar saat membal.
  double get _tekan {
    final skala = _skala;
    return skala == null || _aturan.ditekan == 1
        ? 0
        : (1 - skala.value) / (1 - _aturan.ditekan);
  }

  /// Pengali geserannya: 1 = biasa, lebih besar selama ditekan.
  double get belok => 1 + KacaCair.tambahTekan * _tekan;

  @override
  void paint(PaintingContext context, Offset offset) {
    _kotor = false;
    _jumlahGambar++;
    _letak = null;
    if (size.isEmpty) return;
    final kotak = _kotakAlas();
    if (kotak == null || kotak.isEmpty) return;
    final lapisan = _latar.lapisan;
    final kuat = _aturan.kuat;
    final letak = kuat == 0 || lapisan.isEmpty ? null : _hitungLetak(kotak);
    final shader = letak == null ? null : _shader ??= KacaIsi.buat();
    // Lensa yang sudah penuh pekat dan berkilau sendiri; selain itu kilau
    // cadangannya terlihat di baliknya.
    final tertutup =
        shader != null && lapisan.any((lapis) => lapis.$2 * kuat >= 1);
    if (!tertutup && _aturan.berkilau) {
      _lukisKilau(context.canvas, offset + kotak.topLeft, kotak.size);
    }
    if (letak == null || shader == null) return;
    _letak = letak;

    final dasar = _latar.kotak()!.size;
    final sudut = sudutKaca(_aturan.bentuk, kotak.size, arah: _aturan.arah);
    final bidang = sudut.toRRect(Offset.zero & kotak.size);
    final canvas = context.canvas;
    canvas.save();
    // Koordinat shader dihitung dari pojok kiri atas alasnya.
    canvas.translate(offset.dx + kotak.left, offset.dy + kotak.top);
    for (final (gambar, hadir) in lapisan) {
      KacaIsi.isi(
        shader,
        gambar: gambar,
        alas: kotak.size,
        letak: letak,
        latar: Size(dasar.width, dasar.height + _latar.ruangBawah),
        sudut: sudut,
        isi: _aturan.isi,
        tengah: _aturan.tengah,
        diTepi: _aturan.tepi,
        terang: _aturan.terang,
        kilau: _aturan.kilau,
        gambarTepi: _aturan.gambarTepi,
        belok: belok,
        lapisan: _aturan.lapisan,
        hadir: hadir * kuat,
      );
      canvas.drawRRect(bidang, Paint()..shader = shader);
    }
    canvas.restore();
    _latar.pantau();
  }

  /// Kilau yang sama seperti di shadernya ([KilauKaca]).
  void _lukisKilau(Canvas canvas, Offset asal, Size ukuran) {
    canvas
      ..save()
      ..translate(asal.dx, asal.dy);
    PelukisTepiCahaya(
      bentuk: _aturan.bentuk,
      terang: _aturan.terang,
      kilau: _aturan.kilau,
      arah: _aturan.arah,
      garisTepi: false,
    ).paint(canvas, ukuran);
    canvas.restore();
  }
}

/// 9-J17: skala tekan KetukMengecil untuk alas kaca di dalamnya, sehingga
/// gambar di baliknya makin tertekuk selama ditekan dan membal bersama
/// kartunya. [ditekan] = skalanya saat jari menahan.
class LingkupKetuk extends InheritedWidget {
  const LingkupKetuk({
    super.key,
    required this.skala,
    required this.ditekan,
    required super.child,
  });

  final Animation<double> skala;
  final double ditekan;

  static LingkupKetuk? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupKetuk>();

  @override
  bool updateShouldNotify(LingkupKetuk lama) =>
      lama.skala != skala || lama.ditekan != ditekan;
}
