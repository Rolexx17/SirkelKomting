import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/theme/warna_sirkel.dart';

/// Ledakan konfeti sekali dari tengah (8-E1), untuk dua momen puncak:
/// gabung sirkel berhasil dan materi tuntas (8.2).
///
/// Dasar: peak–end rule — momen berhasil dibuat paling berkesan, tetapi
/// singkat ([AppMotion.konfeti]), sekali, lalu hilang (tidak menggambar apa
/// pun lagi). Posisi keping berasal dari Random berseed tetap agar hasil
/// render stabil (test & tangkapan layar). Tidak menangkap sentuhan dan
/// tidak dibacakan pembaca layar; tidak tampil sama sekali bila animasi
/// dimatikan.
class Konfeti extends StatefulWidget {
  const Konfeti({super.key, this.aktif = true, this.jumlah = 24, this.child});

  /// false = tidak meledak. Berubah false → true memicu satu ledakan baru.
  final bool aktif;

  /// Banyak keping.
  final int jumlah;

  /// Isi di bawah konfeti; null = konfeti mengisi ruang induknya (mis.
  /// Positioned.fill di belakang ilustrasi).
  final Widget? child;

  /// Seed acak tetap.
  static const seed = 8;

  @override
  State<Konfeti> createState() => _KonfetiState();
}

class _KonfetiState extends State<Konfeti> with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: AppMotion.konfeti,
  );
  bool _dimulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dimulai) return;
    _dimulai = true;
    if (widget.aktif) _ledakkan();
  }

  @override
  void didUpdateWidget(Konfeti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.aktif && !oldWidget.aktif) _ledakkan();
  }

  void _ledakkan() {
    // Animasi dimatikan: konfeti dilewati (tidak ada gerak yang tersisa).
    if (AppMotion.durasi(context, AppMotion.konfeti) == Duration.zero) return;
    _kontrol.forward(from: 0);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final palet = [
      scheme.primary,
      warna.aksen,
      warna.lembut,
      warna.lembutContainer,
    ];

    // Hanya selama animasi berjalan painter dipasang; sebelum & sesudahnya
    // tidak ada yang digambar.
    final lapisan = AnimatedBuilder(
      animation: _kontrol,
      builder: (context, _) {
        if (!_kontrol.isAnimating) return const SizedBox.expand();
        return SizedBox.expand(
          child: CustomPaint(
            painter: PelukisKonfeti(
              kemajuan: _kontrol.value,
              jumlah: widget.jumlah,
              palet: palet,
            ),
          ),
        );
      },
    );
    final konfeti = IgnorePointer(child: ExcludeSemantics(child: lapisan));
    final isi = widget.child;
    if (isi == null) return konfeti;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        isi,
        Positioned.fill(child: konfeti),
      ],
    );
  }
}

/// Painter keping konfeti pada [kemajuan] 0–1. Publik untuk test.
class PelukisKonfeti extends CustomPainter {
  PelukisKonfeti({
    required this.kemajuan,
    required this.jumlah,
    required this.palet,
  });

  final double kemajuan;
  final int jumlah;
  final List<Color> palet;

  /// Keping mulai memudar setelah [_awalPudar] dari durasi.
  static const _awalPudar = 0.6;

  /// Ukuran dasar keping (px).
  static const _ukuranKeping = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (kemajuan <= 0 || kemajuan >= 1 || palet.isEmpty) return;
    final acak = math.Random(Konfeti.seed);
    final pusat = size.center(Offset.zero);
    final jarak = math.max(size.shortestSide, 120.0) * 0.6;
    final gerak = Curves.easeOutCubic.transform(kemajuan);
    final opasitas = kemajuan < _awalPudar
        ? 1.0
        : (1 - kemajuan) / (1 - _awalPudar);

    for (var i = 0; i < jumlah; i++) {
      // Nilai acak diambil berurutan & lengkap untuk setiap keping, sehingga
      // keping ke-i selalu sama di setiap frame.
      final sudut = acak.nextDouble() * 2 * math.pi;
      final laju = 0.45 + acak.nextDouble() * 0.55;
      final putar = (acak.nextDouble() - 0.5) * 4 * math.pi;
      final bulat = acak.nextBool();
      final skala = 0.7 + acak.nextDouble() * 0.6;
      final warna = palet[i % palet.length];

      // Keping terlempar keluar lalu sedikit jatuh (gravitasi ringan).
      final posisi =
          pusat +
          Offset(math.cos(sudut), math.sin(sudut)) * (jarak * laju * gerak) +
          Offset(0, jarak * 0.35 * kemajuan * kemajuan);
      final cat = Paint()..color = warna.withValues(alpha: opasitas);
      final u = _ukuranKeping * skala;

      canvas.save();
      canvas.translate(posisi.dx, posisi.dy);
      canvas.rotate(putar * kemajuan);
      if (bulat) {
        canvas.drawCircle(Offset.zero, u / 2, cat);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: u * 1.6,
              height: u * 0.7,
            ),
            const Radius.circular(1),
          ),
          cat,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PelukisKonfeti oldDelegate) =>
      oldDelegate.kemajuan != kemajuan ||
      oldDelegate.jumlah != jumlah ||
      !listEquals(oldDelegate.palet, palet);
}
