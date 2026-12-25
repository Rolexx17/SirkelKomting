import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../features/maskot/pintasan_maskot.dart';
import '../../features/notifikasi/notifikasi_strings.dart';
import '../../state/pengaturan_provider.dart';
import 'bar_mengambang.dart';
import 'kendali_maskot.dart';
import 'ketuk_mengecil.dart';
import 'lingkup_pintasan.dart';
import 'maskot_sirkel.dart';
import 'reaksi_maskot.dart';

/// 9-C16: sakelar "Tampilkan maskot" di Pengaturan.
extension MaskotContext on BuildContext {
  /// true = halaman menyediakan tempat untuk maskot. Dipanggil di dalam build;
  /// bernilai true bila PengaturanProvider tidak terpasang (cuplikan di test).
  bool get maskotNyala {
    final konteks = this;
    // P10: context.select — hanya dibangun ulang saat pengaturan ini berubah.
    return konteks.select<PengaturanProvider?, bool>((p) => p?.maskot ?? true);
  }

  /// 9-C28: true = judul halaman ini menyediakan tempat untuk maskot: ia menyala
  /// dan tidak sedang tinggal di rail. Dipanggil di dalam build.
  bool get maskotDiJudul {
    final diRail =
        dependOnInheritedWidgetOfExactType<MaskotDiRail>()?.dipegang ?? false;
    return maskotNyala && !diRail;
  }
}

/// 9-C28: keputusan MainShell bahwa rumah maskot ada di rail, untuk judul keempat
/// tab di bawahnya. Rail dan judulnya membaca nilai yang sama di build yang sama,
/// jadi selalu tepat satu yang punya rumah.
class MaskotDiRail extends InheritedWidget {
  const MaskotDiRail({super.key, required this.dipegang, required super.child});

  final bool dipegang;

  @override
  bool updateShouldNotify(MaskotDiRail lama) => lama.dipegang != dipegang;
}

/// 9-C16: rumah maskot: tempatnya di dalam sebuah halaman, seperti foto profil di
/// samping judul App Store. Karena bagian dari halamannya, ia tergulir dan
/// bertransisi bersamanya.
///
/// Sebuah halaman boleh punya dua rumah: [besar] di baris judul dan [kecil] di
/// kiri judul ringkas; [tampil] menentukan mana yang dihuni. Di antara semua
/// halaman hanya satu yang aktif: route teratas dan tab yang tampil. Rumah lain
/// hanya gambar diam.
///
/// 9-C28: di layar ber-rail, keempat tab MainShell berbagi satu rumah di rail
/// ([MaskotDiRail]), yang tidak ikut tergulir.
///
/// Selama maskot keluar menyampaikan pesan ([KendaliMaskot.diLuar]) rumahnya
/// kosong, tetapi ukurannya tetap.
///
/// Dasar: Apple HIG — kontinuitas ruang: ia berangkat dari tempat yang terlihat
/// dan pulang ke sana, jadi asal pesannya jelas.
class RumahMaskot extends StatefulWidget {
  const RumahMaskot({
    super.key,
    this.ukuran = besar,
    this.tampil = true,
    this.ruangTanda,
    this.warnaRuas,
    this.sumber,
    this.pengganti,
  });

  /// Diameter maskot. Di bawah [besar] area ketuknya diperluas tempat ia
  /// dipasang ([KapsulJudul.awalan]).
  final double ukuran;

  /// false = menyusut dan menghilang, karena penghuninya pindah ke rumah lain di
  /// halaman yang sama.
  final bool tampil;

  /// 9-R21: sejauh apa "z" boleh naik di atas rumahnya (px); null = tidak keluar
  /// dari kapsul judulnya di rumah kecil, dan tidak sampai ke lingkaran kaca
  /// tombol di rumah besar.
  final double? ruangTanda;

  /// null = warna logo di atas permukaan.
  final List<Color>? warnaRuas;

  /// 9-C28: pintasan yang dibuka maskotnya bila rumahnya di luar halamannya;
  /// null = halaman tempat rumah ini berada.
  final SumberPintasan? Function()? sumber;

  /// 9-C28: yang mengisi tempatnya selama maskot disembunyikan (tur); null =
  /// kosong.
  final Widget? pengganti;

  static const besar = MaskotSirkel.ukuran;
  static const kecil = KapsulJudul.ukuranAwalan;

  /// Jarak rumah kecil ke tepi atas kapsulnya, dikurangi garis tepinya.
  static const _ruangKapsul = (KapsulJudul.tinggi - kecil) / 2 - 1;

  @override
  State<RumahMaskot> createState() => RumahMaskotState();
}

/// Publik agar test bisa memeriksa [aktif].
class RumahMaskotState extends State<RumahMaskot>
    with SingleTickerProviderStateMixin
    implements TempatMaskot {
  static final _kendali = KendaliMaskot.bersama;

  /// unbounded: pantulannya melewati 1 sebentar.
  late final AnimationController _skala = AnimationController.unbounded(
    vsync: this,
    value: widget.tampil ? 1 : 0,
  );

  bool _nyala = true;
  bool _terlihat = true;
  bool _aktif = false;
  bool _tenang = false;

  /// Pantulan saat pindah rumah, dan saat pulang membawa kabar.
  static const _puncakMuncul = 1.08;
  static const _skalaMendarat = 0.86;
  static const _puncakMendarat = 1.12;

  /// Bagian tepi maskot yang boleh tertutup sebelum ia dianggap tidak terlihat.
  static const _bolehTertutup = 0.15;

  /// true = maskot di rumah ini yang hidup, dan pesan keluar dari sini.
  bool get aktif => _aktif;

  @override
  List<Color>? get warnaRuas => widget.warnaRuas;

  @override
  SumberPintasan? get sumberPintasan {
    if (!mounted) return null;
    final sumber = widget.sumber;
    return sumber == null ? LingkupPintasan.cari(context) : sumber();
  }

  @override
  KapsulMaskot? get kapsul => mounted ? KapsulJudul.di(context) : null;

  @override
  String? get namaLayar =>
      mounted ? ModalRoute.settingsOf(context)?.name : null;

  @override
  bool get tenang => _tenang;

  @override
  void initState() {
    super.initState();
    _kendali
      ..pasang(this)
      ..addListener(_saatKendaliBerubah);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _nyala = context.watch<PengaturanProvider?>()?.maskot ?? true;
    _tenang =
        !_gerakBoleh ||
        (MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    _perbaruiTerlihat();
  }

  @override
  void didUpdateWidget(RumahMaskot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _perbaruiTerlihat();
    if (oldWidget.tampil == widget.tampil) return;
    // 9-J24: selama maskotnya di luar, rumahnya langsung siap menerimanya.
    if (!_gerakBoleh || _kendali.diLuar) {
      _skala.value = widget.tampil ? 1 : 0;
    } else if (widget.tampil) {
      _skala.animateWith(
        AppMotion.membal(awal: _skala.value, puncak: _puncakMuncul),
      );
    } else {
      _skala.animateTo(0, duration: AppMotion.pendek, curve: AppMotion.kurva);
    }
  }

  @override
  void dispose() {
    _kendali
      ..removeListener(_saatKendaliBerubah)
      ..aturAktif(this, aktif: false)
      ..lepas(this);
    _skala.dispose();
    super.dispose();
  }

  bool get _gerakBoleh =>
      AppMotion.durasi(context, AppMotion.lamaMembal) != Duration.zero;

  /// Tab lain di IndexedStack dan halaman yang tertutup route lain (juga dialog
  /// & sheet) tidak aktif.
  ///
  /// Dibaca ulang juga di didUpdateWidget: Flutter menjalankannya SEBELUM
  /// didChangeDependencies, jadi nilai yang tersimpan bisa masih milik keadaan
  /// sebelum halaman lain terbuka.
  void _perbaruiTerlihat() {
    _terlihat =
        Visibility.of(context) && (ModalRoute.isCurrentOf(context) ?? true);
    _perbaruiAktif();
  }

  void _perbaruiAktif() {
    _aktif = _nyala && _terlihat && widget.tampil && !_kendali.terhalang;
    _kendali.aturAktif(this, aktif: _aktif);
  }

  void _saatKendaliBerubah() {
    if (!mounted) return;
    setState(_perbaruiAktif);
  }

  @override
  void mendarat() {
    if (!mounted || !_gerakBoleh) return;
    _skala.animateWith(
      AppMotion.membalMaskot(awal: _skalaMendarat, puncak: _puncakMendarat),
    );
  }

  @override
  Rect? kotakTerlihat() {
    if (!mounted || !_aktif) return null;
    final kotak = context.findRenderObject();
    if (kotak is! RenderBox || !kotak.attached || !kotak.hasSize) return null;
    final layar = context
        .getInheritedWidgetOfExactType<MediaQuery>()
        ?.data
        .size;
    if (layar == null) return null;
    final diLayar = MatrixUtils.transformRect(
      kotak.getTransformTo(null),
      Offset.zero & kotak.size,
    );
    // Yang tersisa setelah dipotong area gulir & bentuk di atasnya.
    var terlihat = Offset.zero & layar;
    RenderObject anak = kotak;
    for (var induk = kotak.parent; induk != null; induk = induk.parent) {
      final potong = induk.describeApproximatePaintClip(anak);
      if (potong != null && potong.isFinite) {
        terlihat = terlihat.intersect(
          MatrixUtils.transformRect(induk.getTransformTo(null), potong),
        );
      }
      anak = induk;
    }
    final inti = diLayar.deflate(diLayar.shortestSide * _bolehTertutup);
    return terlihat.contains(inti.topLeft) &&
            terlihat.contains(inti.bottomRight)
        ? diLayar
        : null;
  }

  void _ketuk() => _kendali.saatDiketuk?.call();

  /// 9-R16: ditekan lama → kaget; panelnya tidak ikut terbuka.
  void _tekanLama() => _kendali.reaksi(ReaksiMaskot.kaget);

  @override
  Widget build(BuildContext context) {
    if (!_nyala || _kendali.diLuar || _kendali.tersembunyi) {
      return SizedBox.square(
        dimension: widget.ukuran,
        child: _kendali.tersembunyi ? widget.pengganti : null,
      );
    }
    return IgnorePointer(
      ignoring: !widget.tampil,
      child: ExcludeSemantics(
        excluding: !widget.tampil,
        child: Tooltip(
          message: NotifikasiStrings.maskot,
          excludeFromSemantics: true,
          child: Semantics(
            container: true,
            button: true,
            label: NotifikasiStrings.maskot,
            onTap: _ketuk,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _ketuk,
              onLongPress: _tekanLama,
              child: SizedBox.square(
                dimension: widget.ukuran,
                child: KetukMengecil(
                  ukuran: UkuranKetuk.ikon,
                  child: AnimatedBuilder(
                    animation: _skala,
                    builder: (context, maskot) =>
                        _skala.value <= 0 && !widget.tampil
                        ? const SizedBox.shrink()
                        : Transform.scale(scale: _skala.value, child: maskot),
                    // 9-R16: hanya maskotnya yang dibangun ulang saat bereaksi.
                    child: ValueListenableBuilder(
                      valueListenable: _kendali.tampilan,
                      builder: (context, kini, _) {
                        final t = _aktif ? kini : TampilanMaskot.biasa;
                        return MaskotSirkel(
                          raut: t.raut,
                          efek: t.efek,
                          lirik: t.lirik,
                          hidup: _aktif,
                          ruangTanda:
                              widget.ruangTanda ??
                              (widget.ukuran <= RumahMaskot.kecil
                                  ? RumahMaskot._ruangKapsul
                                  : MaskotSirkel.ruangTandaBawaan),
                          warnaRuas: widget.warnaRuas,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
