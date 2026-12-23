import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/pil_meleleh.dart';

/// 9-C18: keadaan penanda tab pada satu saat: letaknya (dalam kolom, boleh
/// pecahan) dan seberapa jauh pil primary-nya sudah menjadi tetesan kaca
/// ([hadir]: 0 = pil, 1 = tetesan). Fungsi murni agar mudah diuji.
@immutable
class KeadaanTetesan {
  const KeadaanTetesan({
    required this.kiri,
    required this.kanan,
    required this.hadir,
  });

  final double kiri;
  final double kanan;
  final double hadir;

  /// Ikon tepat di balik tetesan membesar sejauh ini, seperti di balik lensa.
  static const skalaIkon = 1.15;

  /// Sejauh ini dari pusat tetesan (dalam kolom) ikonnya kembali seukuran biasa.
  static const _jangkauan = 0.75;

  /// Tetesan yang memanjang satu kolom menipis sejauh ini, sehingga isinya terasa
  /// tetap: melar ke samping, memipih ke atas.
  static const _porsiTipis = 0.14;
  static const _palingTipis = 0.86;
  static const _palingTebal = 1.03;

  double get lebar => kanan - kiri;
  double get pusat => (kiri + kanan) / 2;

  /// Skala ikon tab ke-[i].
  double skala(int i) {
    final dekat = 1 - (pusat - (i + 0.5)).abs() / _jangkauan;
    return 1 + (skalaIkon - 1) * hadir * dekat.clamp(0.0, 1.0);
  }

  /// Seberapa penuh pil primary menutupi tab ke-[i] (0–1): menentukan warna ikon
  /// & labelnya, onPrimary hanya di atas pil.
  double tertutup(int i) {
    final irisan = math.min(kanan, i + 1.0) - math.max(kiri, i.toDouble());
    return irisan.clamp(0.0, 1.0) * (1 - hadir);
  }

  /// Tingginya terhadap pil yang diam.
  double get tipis {
    final penuh = (1 - _porsiTipis * (lebar - 1)).clamp(
      _palingTipis,
      _palingTebal,
    );
    return 1 + (penuh - 1) * hadir;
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

/// 9-C18: penanda tab bawah. Diam: pil primary di belakang isinya, seperti
/// sebelumnya. Selama berpindah tab atau diseret jari ([seret]), pilnya menjadi
/// tetesan kaca ([KacaTetesan]) di ATAS ikon: melar searah geraknya, memperjelas
/// ikon yang dilewatinya, lalu mendarat dengan satu pantulan dan kembali menjadi
/// pil. Bisa disela di tengah jalan, juga berbalik arah.
///
/// [isi] membangun NavigationBar di antara keduanya dengan keadaan saat ini;
/// ketukan, semantik, dan tooltip-nya tetap milik NavigationBar. Mode Kurangi:
/// pil langsung berpindah. "Kurangi transparansi": pil biasa yang meluncur.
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
  final Color warna;
  final ShapeBorder bentukPil;

  /// Jarak pil dari tepi kolomnya.
  final EdgeInsets jarak;
  final Widget Function(BuildContext context, KeadaanTetesan keadaan) isi;

  @override
  State<TetesanTab> createState() => _TetesanTabState();
}

class _TetesanTabState extends State<TetesanTab> with TickerProviderStateMixin {
  /// Perjalanan dari [_dari] ke kolom tujuan ([kotakMeleleh]).
  late final AnimationController _jalan;

  /// 0 = pil primary, 1 = tetesan.
  late final AnimationController _hadir;
  late final Listenable _gerak;

  /// Letak keberangkatannya: tepi kiri & kanan, dalam kolom.
  late (double, double) _dari = _kolom(widget.indeks.toDouble());
  double? _seret;

  /// false = tetap pil (transparansi dikurangi); dibaca saat build.
  bool _boleh = true;

  /// Porsi perjalanan saat tetesannya mulai kembali menjadi pil: tepi depannya
  /// sudah sampai, tepi belakangnya sedang mendarat.
  static const _porsiMendarat = 0.6;

  /// Lebih membulat daripada pilnya.
  static const _bentukTetesan = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusMengambang)),
  );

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

  @override
  void initState() {
    super.initState();
    _jalan = AnimationController(
      vsync: this,
      duration: AppMotion.meleleh,
      value: 1,
    )..addListener(_saatJalan);
    _hadir = AnimationController(
      vsync: this,
      duration: AppMotion.tekan,
      reverseDuration: AppMotion.pendek,
    );
    _gerak = Listenable.merge([_jalan, _hadir]);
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
    // Disela: berangkat dari bentuk yang sedang terlihat.
    _dari = _letak(oldWidget.indeks);
    _berangkat();
  }

  void _saatSeret() {
    final lama = _seret;
    final baru = widget.seret.value;
    if (baru == lama) return;
    setState(() => _seret = baru);
    if (baru != null) {
      _menetes();
    } else if (lama != null) {
      _dari = _kolom(lama);
      _berangkat();
    }
  }

  bool get _bergerak =>
      AppMotion.durasi(context, AppMotion.meleleh) != Duration.zero;

  void _menetes() {
    if (_boleh && _bergerak && !_hadir.status.isForwardOrCompleted) {
      _hadir.forward();
    }
  }

  void _berangkat() {
    if (!_bergerak) {
      _jalan.value = 1;
      _hadir.value = 0;
      return;
    }
    _menetes();
    _jalan.forward(from: 0);
  }

  /// Mendarat: tetesannya kembali menjadi pil selagi tepinya memantul.
  void _saatJalan() {
    if (_seret == null &&
        _jalan.value >= _porsiMendarat &&
        _hadir.status.isForwardOrCompleted) {
      _hadir.reverse();
    }
  }

  @override
  void dispose() {
    widget.seret.removeListener(_saatSeret);
    _jalan.dispose();
    _hadir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _boleh = !context.kurangiTransparansi;
    return AnimatedBuilder(
      animation: _gerak,
      builder: (context, _) {
        final (kiri, kanan) = _letak(widget.indeks);
        final keadaan = KeadaanTetesan(
          kiri: kiri,
          kanan: kanan,
          hadir: _hadir.value,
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
                  color: widget.warna.withValues(
                    alpha: widget.warna.a * (1 - keadaan.hadir),
                  ),
                  shape: widget.bentukPil,
                ),
              ),
            ),
            widget.isi(context, keadaan),
            if (keadaan.hadir > 0)
              penanda(
                KacaTetesan(hadir: keadaan.hadir, bentuk: _bentukTetesan),
              ),
          ],
        );
      },
    );
  }
}
