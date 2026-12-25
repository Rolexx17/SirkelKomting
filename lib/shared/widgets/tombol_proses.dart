import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/bahan_isi.dart';
import 'kaca_buram.dart';
import 'kartu_kaca.dart';
import 'ketuk_mengecil.dart';
import 'momen_sukses.dart';
import 'spinner_tombol.dart';

/// 9-J9: tombol utama yang berubah bentuk mengikuti prosesnya:
/// tombol penuh → menyusut menjadi lingkaran berisi indikator proses →
/// centang tergambar ([TombolProsesState.sukses]).
///
/// - Selama proses & setelah berhasil tombol tidak bisa ditekan lagi, dan
///   pembaca layar mendengar keadaannya.
/// - Bila proses gagal ([memproses] kembali false), tombol melebar lagi. Isian
///   yang salah diperiksa SEBELUM [memproses] diisi true, jadi tombolnya tidak
///   berubah bentuk.
/// - Hanya bentuk yang digambar yang berubah: tempatnya di layout tetap, jadi
///   isi di sekitarnya tidak bergeser.
/// - Gerak dikurangi: tombol tetap lebar, labelnya berganti indikator.
///
/// Dasar: Apple HIG — kontinuitas: hasil tampil di tempat yang tadi disentuh;
/// peak–end rule.
class TombolProses extends StatefulWidget {
  const TombolProses({
    super.key,
    required this.label,
    required this.onPressed,
    this.memproses = false,
    this.isi,
  });

  final String label;

  /// null = nonaktif (misalnya sirkel penuh).
  final VoidCallback? onPressed;
  final bool memproses;

  /// Pengganti Text([label]) bila labelnya beranimasi sendiri; [label] tetap
  /// dibacakan pembaca layar.
  final Widget? isi;

  @override
  State<TombolProses> createState() => TombolProsesState();
}

/// Publik agar pemanggil bisa menunggu [sukses] lewat GlobalKey.
class TombolProsesState extends State<TombolProses>
    with SingleTickerProviderStateMixin {
  /// 0 = tombol penuh, 1 = lingkaran. unbounded: bentuknya memantul sekali.
  late final AnimationController _bentuk = AnimationController.unbounded(
    vsync: this,
    value: widget.memproses ? 1 : 0,
  );
  bool _berhasil = false;
  Completer<void>? _centang;

  bool get _sibuk => widget.memproses || _berhasil;

  /// Menggambar centang di tombol; selesai saat centangnya utuh, sehingga
  /// pemanggil bisa langsung berpindah halaman. Tanpa jeda bila gerak
  /// dikurangi.
  Future<void> sukses() async {
    if (!mounted || _berhasil) return;
    if (AppMotion.durasi(context, AppMotion.centangTombol) == Duration.zero) {
      return;
    }
    final centang = _centang = Completer<void>();
    setState(() => _berhasil = true);
    _ubahBentuk();
    await centang.future;
  }

  void _selesai() {
    final centang = _centang;
    if (centang != null && !centang.isCompleted) centang.complete();
  }

  void _ubahBentuk() {
    final tujuan = _sibuk ? 1.0 : 0.0;
    if (AppMotion.durasi(context, AppMotion.lamaMembal) == Duration.zero) {
      // Tetap lebar (lihat keterangan kelas).
      _bentuk.value = 0;
      return;
    }
    if (_bentuk.value == tujuan && !_bentuk.isAnimating) return;
    _bentuk.animateWith(
      AppMotion.membal(
        awal: _bentuk.value,
        akhir: tujuan,
        puncak: _sibuk ? _puncakSusut : -_puncakLebar,
      ),
    );
  }

  /// Seberapa jauh bentuknya melewati lingkaran / lebar penuh.
  static const _puncakSusut = 1.03;
  static const _puncakLebar = 0.02;

  @override
  void didUpdateWidget(TombolProses oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.memproses != widget.memproses) _ubahBentuk();
  }

  @override
  void dispose() {
    // Halaman ditutup di tengah centang: penunggunya tetap dilanjutkan.
    _selesai();
    _bentuk.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pendek = AppMotion.durasi(context, AppMotion.pendek);
    final sibuk = _sibuk;
    final bahan = context.kacaIsi;
    final kapsul = bahan.kapsulUtama;
    final tepi = kapsul is BentukKaca ? kapsul : null;
    final isi = Semantics(
      liveRegion: sibuk,
      label: _berhasil
          ? AppStrings.tombolBerhasil(widget.label)
          : widget.memproses
          ? AppStrings.tombolMemproses(widget.label)
          : widget.label,
      excludeSemantics: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Label tetap ada (transparan) agar lebar tombol tidak berubah.
          AnimatedOpacity(
            opacity: sibuk ? 0 : 1,
            duration: pendek,
            curve: AppMotion.kurva,
            child:
                widget.isi ?? Text(widget.label, textAlign: TextAlign.center),
          ),
          AnimatedSwitcher(
            duration: pendek,
            child: _berhasil
                ? CentangTergambar(
                    ukuran: AppSizes.l,
                    lama: AppMotion.centangTombol,
                    saatSelesai: _selesai,
                  )
                : widget.memproses
                // P14: Progress Indicator di dalam tombol.
                ? ProgressIndicatorTheme(
                    data: ProgressIndicatorThemeData(color: scheme.onPrimary),
                    child: const SpinnerTombol(),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
    return KetukMengecil(
      ukuran: UkuranKetuk.tombol,
      enabled: widget.onPressed != null && !sibuk,
      child: AnimatedBuilder(
        animation: _bentuk,
        builder: (context, isi) {
          final bentuk = BentukProses(_bentuk.value, tepi: tepi);
          return BayanganTombol(
            aktif: sibuk || widget.onPressed != null,
            child: FilledButton(
              onPressed: sibuk ? null : widget.onPressed,
              style: FilledButton.styleFrom(
                shape: bentuk,
                // Bentuknya sudah digerakkan pegas, bukan oleh tombol.
                animationDuration: Duration.zero,
                // Selama proses warnanya tetap aktif: ini bukan tombol
                // nonaktif.
                disabledBackgroundColor: sibuk ? bahan.utama : null,
                disabledForegroundColor: sibuk ? scheme.onPrimary : null,
                // 9-E16: alas kacanya ikut menyusut bersama tombolnya.
                backgroundBuilder: AlasTombol.proses(bentuk, sibuk: sibuk),
              ),
              child: isi,
            ),
          );
        },
        child: isi,
      ),
    );
  }
}

/// Bentuk pil yang menyusut ke lingkaran di tengahnya sesuai [susut] (0–1).
/// Publik agar lebarnya bisa diperiksa test.
@immutable
class BentukProses extends OutlinedBorder implements BentukBerkotak {
  const BentukProses(this.susut, {super.side, this.tepi});

  final double susut;

  /// 9-J15: tepi cahaya yang ikut menyusut; null = tanpa (Kurangi transparansi).
  final BentukKaca? tepi;

  /// Kotak yang benar-benar tergambar di dalam tombol [rect].
  @override
  Rect kotak(Rect rect) => Rect.fromCenter(
    center: rect.center,
    width: math.max(
      rect.height * 0.8,
      lerpDouble(rect.width, math.min(rect.width, rect.height), susut)!,
    ),
    height: rect.height,
  );

  Path _jalur(Rect rect) {
    final k = kotak(rect);
    return Path()
      ..addRRect(RRect.fromRectAndRadius(k, Radius.circular(k.height / 2)));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _jalur(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _jalur(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      tepi?.paint(canvas, kotak(rect), textDirection: textDirection);

  @override
  BentukProses copyWith({BorderSide? side}) =>
      BentukProses(susut, side: side ?? this.side, tepi: tepi);

  @override
  BentukProses scale(double t) =>
      BentukProses(susut, side: side.scale(t), tepi: tepi);

  @override
  bool operator ==(Object other) =>
      other is BentukProses &&
      other.susut == susut &&
      other.side == side &&
      other.tepi == tepi;

  @override
  int get hashCode => Object.hash(susut, side, tepi);
}
