import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-R7: angka yang berhitung sekali dari 0 ke [nilai] saat pertama tampil,
/// lalu dari nilai lama ke nilai baru setiap kali [nilai] berubah.
///
/// 9-R9: berhitung seperti odometer: setiap digit adalah kolom yang bergulir
/// ke atas; kolom di kirinya baru ikut bergulir saat digit di kanannya
/// melewati 9. Begitu selesai, angkanya menjadi satu teks biasa.
///
/// Dasar: Self-Determination Theory (rasa mampu) + Apple HIG Motion —
/// perubahan progres terlihat terjadi, lalu diam.
///
/// Lebar setiap digit sama (angka tabular), sehingga teks di sampingnya tidak
/// bergetar selama berhitung. Pembaca layar langsung membaca nilai akhir.
/// Langsung menampilkan [nilai] bila animasi dimatikan.
class AngkaBerjalan extends StatelessWidget {
  const AngkaBerjalan(
    this.nilai, {
    super.key,
    this.desimal = 0,
    this.format,
    this.style,
  });

  final num nilai;

  /// Jumlah angka di belakang koma pada format bawaan.
  final int desimal;

  /// Mengubah [nilai] menjadi teks akhir, misalnya "3 dari 6 lencana"; null =
  /// angka saja dengan koma desimal ("25,5"). Angka pertama di teks itu yang
  /// bergulir, sisanya diam.
  final String Function(num nilai)? format;

  /// null = gaya teks induk.
  final TextStyle? style;

  static final _polaAngka = RegExp(r'\d+(?:,(\d+))?');

  @override
  Widget build(BuildContext context) {
    final akhir = nilai.toDouble();
    final gaya = (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final teks =
        format?.call(nilai) ??
        nilai.toStringAsFixed(desimal).replaceAll('.', ',');
    final angka = _polaAngka.firstMatch(teks);
    final diam = Text(teks, semanticsLabel: teks, style: gaya);
    if (angka == null) return diam;

    final berhitung = TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: akhir),
      duration: AppMotion.durasi(context, AppMotion.angka),
      curve: AppMotion.kurva,
      builder: (context, v, _) {
        // Di akhir selalu teks utuh dengan nilai persis.
        if (v == akhir) return diam;
        final awalan = teks.substring(0, angka.start);
        final akhiran = teks.substring(angka.end);
        final kolom = OdometerDigit(
          nilai: v,
          panjang: angka[0]!.replaceAll(',', '').length,
          desimal: angka[1]?.length ?? 0,
          gaya: gaya,
        );
        return Semantics(
          label: teks,
          excludeSemantics: true,
          child: awalan.isEmpty && akhiran.isEmpty
              // Tidak pernah meluap di ubin sempit atau huruf besar.
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: kolom,
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (awalan.isNotEmpty)
                      Flexible(child: Text(awalan, style: gaya)),
                    kolom,
                    if (akhiran.isNotEmpty)
                      Flexible(child: Text(akhiran, style: gaya)),
                  ],
                ),
        );
      },
    );
    if (akhir == 0) return berhitung;
    return _Mendarat(nilai: akhir, child: berhitung);
  }
}

/// 9-R10: selama berhitung angkanya sedikit di bawah, lalu mendarat dengan satu
/// pantulan kecil. Hanya letaknya yang memantul; nilainya tidak pernah melewati
/// nilai akhir. Diulang setiap [nilai] berubah.
class _Mendarat extends StatefulWidget {
  const _Mendarat({required this.nilai, required this.child});

  final double nilai;
  final Widget child;

  @override
  State<_Mendarat> createState() => _MendaratState();
}

class _MendaratState extends State<_Mendarat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: AppMotion.angka,
    value: 1,
  );
  bool _dimulai = false;

  static const _jarak = 5.0;
  static const _turun = Interval(0, 0.25, curve: AppMotion.kurva);
  static const _naik = Interval(0.5, 1, curve: KurvaMembal(0.35));

  void _mulai() {
    if (AppMotion.durasi(context, AppMotion.angka) == Duration.zero) return;
    _kontrol.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dimulai) return;
    _dimulai = true;
    _mulai();
  }

  @override
  void didUpdateWidget(_Mendarat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nilai != widget.nilai) _mulai();
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _kontrol,
    builder: (context, angka) => Transform.translate(
      offset: Offset(
        0,
        _jarak *
            (_turun.transform(_kontrol.value) -
                _naik.transform(_kontrol.value)),
      ),
      child: angka,
    ),
    child: widget.child,
  );
}

/// 9-R9: satu saat dari odometer: kolom-kolom digit untuk [nilai] yang sedang
/// berhitung, paling sedikit [panjang] kolom (jumlah digit nilai akhirnya),
/// [desimal] di antaranya di belakang koma. Digit depan yang belum tercapai
/// dikosongkan, bukan ditulis 0.
class OdometerDigit extends StatelessWidget {
  const OdometerDigit({
    super.key,
    required this.nilai,
    required this.panjang,
    this.desimal = 0,
    this.gaya,
  });

  final double nilai;
  final int panjang;
  final int desimal;
  final TextStyle? gaya;

  /// Posisi setiap kolom, dari kiri: 3,4 = digit 3 sudah bergulir 40% menuju
  /// 4. Kolom selain yang paling kanan hanya bergulir selama digit di kanannya
  /// bergulir dari 9 ke 0. Fungsi murni agar mudah diuji.
  static List<double> posisi(double nilai, {int panjang = 1, int desimal = 0}) {
    final skala = math.max(0, nilai) * math.pow(10, desimal);
    var sisa = skala.floor();
    var geser = (skala - sisa).toDouble();
    final kolom = <double>[];
    while (kolom.length < math.max(panjang, desimal + 1) || sisa > 0) {
      final digit = sisa % 10;
      kolom.insert(0, digit + geser);
      if (digit != 9) geser = 0;
      sisa ~/= 10;
    }
    return kolom;
  }

  @override
  Widget build(BuildContext context) {
    final kolom = posisi(nilai, panjang: panjang, desimal: desimal);
    final utuh = kolom.length - desimal;
    // Kolom depan yang masih 0 (kecuali satuan).
    var kosong = 0;
    while (kosong < utuh - 1 && kolom[kosong] < 1) {
      kosong++;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, p) in kolom.indexed) ...[
          if (i == utuh) Text(',', style: gaya),
          _kolom(p, depan: i < kosong),
        ],
      ],
    );
  }

  /// Digit yang keluar ke atas dan digit berikutnya yang masuk dari bawah.
  Widget _kolom(double posisi, {required bool depan}) {
    final digit = posisi.floor();
    final geser = posisi - digit;
    return ClipRect(
      child: Stack(
        children: [
          FractionalTranslation(
            translation: Offset(0, -geser),
            child: Text(depan ? '' : '$digit', style: gaya),
          ),
          FractionalTranslation(
            translation: Offset(0, 1 - geser),
            child: Text('${(digit + 1) % 10}', style: gaya),
          ),
        ],
      ),
    );
  }
}
