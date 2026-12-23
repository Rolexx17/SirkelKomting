import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/pil_meleleh.dart';

/// 9-C18: keadaan penanda tab pada satu saat: letaknya (dalam kolom, boleh
/// pecahan) dan seberapa bening warnanya ([bening]: 0 = diam, 1 = paling tipis,
/// lensanya penuh). Fungsi murni agar mudah diuji.
@immutable
class KeadaanTetesan {
  const KeadaanTetesan({
    required this.kiri,
    required this.kanan,
    required this.bening,
    this.solid = false,
  });

  final double kiri;
  final double kanan;
  final double bening;

  /// true = pekat dan tanpa garis cahaya (mode Kurangi, Kurangi transparansi).
  final bool solid;

  /// Kepekatan primaryContainer saat diam, dan yang paling tipis di jalan.
  /// Ikon & label onPrimaryContainer ≥ 4,5:1 di atasnya (diuji di shell_test).
  static const pekat = 0.85;
  static const tipisSekali = 0.10;

  /// Ikon tepat di balik lensanya membesar sejauh ini.
  static const skalaIkon = 1.15;

  /// Sejauh ini dari pusat penanda (dalam kolom) ikonnya kembali seukuran biasa.
  static const _jangkauan = 0.75;

  /// Penanda yang memanjang satu kolom menipis sejauh ini, sehingga isinya terasa
  /// tetap: melar ke samping, memipih ke atas.
  static const _porsiTipis = 0.14;
  static const _palingTipis = 0.86;
  static const _palingTebal = 1.03;

  /// 9-C20: bagian perjalanan ([kotakMeleleh]) saat warnanya selesai menipis, dan
  /// saat tepi depannya sampai sehingga warnanya mulai menebal lagi. Selesai
  /// menebal tepat saat pantulannya selesai.
  static const _selesaiMenipis = 0.35;
  static const _depanSampai = 0.5;

  static double _halus(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// Kebeningan pada bagian perjalanan [t] (0–1), bila berangkat dari [awal].
  /// [ditahan]: jari masih menyeretnya, jadi tidak menebal.
  static double beningPada(double t, {double awal = 0, bool ditahan = false}) {
    final menipis = awal + (1 - awal) * _halus(t / _selesaiMenipis);
    if (ditahan) return menipis;
    return menipis * (1 - _halus((t - _depanSampai) / (1 - _depanSampai)));
  }

  /// Kepekatan warnanya saat ini.
  double get kepekatan => solid ? 1 : pekat + (tipisSekali - pekat) * bening;

  double get lebar => kanan - kiri;
  double get pusat => (kiri + kanan) / 2;

  /// Skala ikon tab ke-[i].
  double skala(int i) {
    final dekat = 1 - (pusat - (i + 0.5)).abs() / _jangkauan;
    return 1 + (skalaIkon - 1) * bening * dekat.clamp(0.0, 1.0);
  }

  /// Seberapa penuh warna penandanya menutupi tab ke-[i] (0–1): menentukan warna
  /// ikon & labelnya, dari onSurface ke onPrimaryContainer.
  double tertutup(int i) {
    final irisan = math.min(kanan, i + 1.0) - math.max(kiri, i.toDouble());
    return irisan.clamp(0.0, 1.0) * (1 - bening);
  }

  /// Tingginya terhadap penanda yang diam.
  double get tipis {
    final penuh = (1 - _porsiTipis * (lebar - 1)).clamp(
      _palingTipis,
      _palingTebal,
    );
    return 1 + (penuh - 1) * bening;
  }

  /// Kotaknya di bar seukuran [ukuran] berisi [jumlah] kolom.
  Rect kotak(Size ukuran, int jumlah, EdgeInsets jarak) {
    final kolom = ukuran.width / jumlah;
    final utuh = jarak.deflateRect(
      Rect.fromLTRB(kiri * kolom, 0, kanan * kolom, ukuran.height),
    );
    return Rect.fromCenter(
      center: utuh.center,
      width: utuh.width,
      height: utuh.height * tipis,
    );
  }
}

/// 9-C18: penanda tab bawah. 9-C20: selalu benda yang sama, yaitu kaca berwarna
/// primaryContainer dengan satu garis cahaya, bahan yang sama dengan indikator
/// TabBar ([IndikatorKaca]). Selama berpindah tab atau diseret jari ([seret])
/// hanya warnanya yang menipis, sambil lensanya ([KacaTetesan]) muncul di ATAS
/// ikon: melar searah geraknya, memperjelas ikon yang dilewatinya, lalu menebal
/// lagi selagi mendarat dengan satu pantulan.
///
/// Letak dan kebeningannya dari satu perjalanan yang sama ([_jalan]), jadi bisa
/// disela & berbalik arah tanpa loncatan warna. [isi] membangun NavigationBar di
/// antara warna & lensanya; ketukan, semantik, dan tooltip-nya tetap milik
/// NavigationBar. Mode Kurangi: langsung berpindah. "Kurangi transparansi":
/// meluncur tanpa menipis. Keduanya solid.
///
/// Dasar: Apple HIG — manipulasi langsung: penandanya sebuah benda yang ikut
/// digeser jari, bukan warna yang berganti tempat.
class TetesanTab extends StatefulWidget {
  const TetesanTab({
    super.key,
    required this.jumlah,
    required this.indeks,
    required this.seret,
    required this.warna,
    required this.bentukPil,
    required this.jarak,
    required this.isi,
  });

  final int jumlah;
  final int indeks;

  /// Letak pil (dalam kolom, boleh pecahan) selama jari menyeretnya; null = tidak.
  final ValueNotifier<double?> seret;

  /// Warna penandanya; kepekatannya dari [KeadaanTetesan.kepekatan].
  final Color warna;
  final ShapeBorder bentukPil;

  /// Jarak pil dari tepi kolomnya.
  final EdgeInsets jarak;
  final Widget Function(BuildContext context, KeadaanTetesan keadaan) isi;

  @override
  State<TetesanTab> createState() => _TetesanTabState();
}

class _TetesanTabState extends State<TetesanTab>
    with SingleTickerProviderStateMixin {
  /// Perjalanan dari [_dari] ke kolom tujuan ([kotakMeleleh]). Selama diseret
  /// letaknya mengikuti jari, dan perjalanan ini hanya menentukan kebeningannya.
  late final AnimationController _jalan;

  /// Letak keberangkatannya: tepi kiri & kanan, dalam kolom, dan kebeningannya.
  late (double, double) _dari = _kolom(widget.indeks.toDouble());
  double _beningAwal = 0;
  double? _seret;

  /// Mode Kurangi atau transparansi dikurangi; dibaca saat build.
  bool _solid = false;

  static (double, double) _kolom(double letak) => (letak, letak + 1);
  static Rect _ruas((double, double) r) => Rect.fromLTRB(r.$1, 0, r.$2, 1);

  (double, double) _letak(int tujuan) {
    final seret = _seret;
    if (seret != null) return _kolom(seret);
    final kini = kotakMeleleh(
      _ruas(_dari),
      _ruas(_kolom(tujuan.toDouble())),
      _jalan.value,
    );
    return (kini.left, kini.right);
  }

  bool get _bergerak =>
      AppMotion.durasi(context, AppMotion.meleleh) != Duration.zero;

  double get _bening => _solid
      ? 0
      : KeadaanTetesan.beningPada(
          _jalan.value,
          awal: _beningAwal,
          ditahan: _seret != null,
        );

  @override
  void initState() {
    super.initState();
    _jalan = AnimationController(
      vsync: this,
      duration: AppMotion.meleleh,
      value: 1,
    );
    widget.seret.addListener(_saatSeret);
  }

  @override
  void didUpdateWidget(TetesanTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.seret, widget.seret)) {
      oldWidget.seret.removeListener(_saatSeret);
      widget.seret.addListener(_saatSeret);
    }
    if (oldWidget.indeks == widget.indeks) return;
    // Disela: berangkat dari bentuk & kebeningan yang sedang terlihat.
    final bening = _bening;
    _dari = _letak(oldWidget.indeks);
    _berangkat(bening);
  }

  void _saatSeret() {
    final lama = _seret;
    final baru = widget.seret.value;
    if (baru == lama) return;
    if (lama != null && baru != null) {
      setState(() => _seret = baru);
      return;
    }
    // Dibaca sebelum [_seret] berganti: warnanya diteruskan, bukan melompat.
    final bening = _bening;
    setState(() {
      _seret = baru;
      if (lama != null) _dari = _kolom(lama);
    });
    _berangkat(bening);
  }

  void _berangkat(double bening) {
    _beningAwal = bening;
    if (_bergerak) {
      _jalan.forward(from: 0);
    } else {
      _jalan.value = 1;
    }
  }

  @override
  void dispose() {
    widget.seret.removeListener(_saatSeret);
    _jalan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final solid = _solid = !_bergerak || context.kurangiTransparansi;
    return AnimatedBuilder(
      animation: _jalan,
      builder: (context, _) {
        final (kiri, kanan) = _letak(widget.indeks);
        final keadaan = KeadaanTetesan(
          kiri: kiri,
          kanan: kanan,
          bening: _bening,
          solid: solid,
        );
        // P7: kotaknya mengikuti ukuran bar, juga saat kapsulnya mengecil.
        Widget penanda(Widget anak) => Positioned.fill(
          child: LayoutBuilder(
            builder: (context, batas) => Stack(
              children: [
                Positioned.fromRect(
                  rect: keadaan.kotak(
                    batas.biggest,
                    widget.jumlah,
                    widget.jarak,
                  ),
                  child: anak,
                ),
              ],
            ),
          ),
        );
        return Stack(
          children: [
            penanda(
              DecoratedBox(
                key: PilMeleleh.kunciPil,
                decoration: ShapeDecoration(
                  color: widget.warna.withValues(alpha: keadaan.kepekatan),
                  shape: widget.bentukPil,
                ),
              ),
            ),
            widget.isi(context, keadaan),
            if (keadaan.bening > 0)
              penanda(
                KacaTetesan(hadir: keadaan.bening, bentuk: widget.bentukPil),
              ),
            // Di atas lensanya, jadi garisnya sama kuat saat diam & bergerak.
            if (!solid) penanda(TepiCahaya(bentuk: widget.bentukPil)),
          ],
        );
      },
    );
  }
}
