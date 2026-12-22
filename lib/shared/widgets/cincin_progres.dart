import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// Cincin progres (8-R1): lingkaran latar + busur nilai berujung bulat yang
/// dimulai dari atas, dengan [child] opsional di tengah (angka atau avatar).
///
/// Dasar: identitas dari logo + show, don't tell — cincin logo dipakai hanya
/// untuk progres nyata (hitung mundur sesi, lencana, bagian materi), sehingga
/// seberapa dekat pengguna dengan tujuannya terlihat tanpa perlu dibaca.
///
/// Mode [segmen]: cincin dibagi N ruas bercelah (mis. 3 seperti logo, atau
/// jumlah lencana); [nilai] mengisi ruas berurutan searah jarum jam.
///
/// Isi beranimasi dari 0 ke [nilai] saat pertama tampil, dan dari nilai lama
/// ke nilai baru saat [nilai] berubah (selama [lama]); 0 ms bila animasi
/// dimatikan.
class CincinProgres extends StatelessWidget {
  const CincinProgres({
    super.key,
    required this.nilai,
    required this.semanticsLabel,
    this.ukuran = 48,
    this.tebal = 4,
    this.warna,
    this.warnaLatar,
    this.warnaSegmen,
    this.segmen,
    this.membal = false,
    this.lama = AppMotion.cincin,
    this.isiPenuh = false,
    this.child,
  });

  /// Progres 0–1 (dijepit ke rentang itu).
  final double nilai;

  /// Label pembaca layar, misalnya "3 dari 5 bagian dibaca".
  final String semanticsLabel;

  /// Diameter luar cincin.
  final double ukuran;

  /// Tebal busur.
  final double tebal;

  /// Warna busur nilai; null = primary.
  final Color? warna;

  /// Warna lingkaran latar; null = surfaceContainerHighest.
  final Color? warnaLatar;

  /// Mode segmen: warna ruas bergiliran (mis. primary/aksen/lembut seperti
  /// logo). null = semua ruas memakai [warna].
  final List<Color>? warnaSegmen;

  /// Jumlah ruas; null atau ≤ 1 = cincin utuh.
  final int? segmen;

  /// 9-R10: true = busurnya mendarat dengan satu pantulan tipis (lencana,
  /// materi tuntas).
  final bool membal;

  /// 9-R12: lama gerak ke nilai baru. Cincin yang nilainya berubah setiap
  /// detik memakai durasi pendek agar geraknya tidak saling menyambung.
  final Duration lama;

  /// 9-E12: true = [child] sendiri berbentuk lingkaran dan mengatur jaraknya
  /// dari cincin (avatar), jadi boleh mengisi seluruh bagian dalamnya.
  final bool isiPenuh;

  /// Isi di tengah cincin. 9-E12: dibatasi ke persegi selebar [porsiIsi] dari
  /// diameter dalam cincin dan mengecil bila tidak muat, sehingga tidak pernah
  /// menyentuh cincinnya (kecuali [isiPenuh]).
  final Widget? child;

  /// Sisi persegi isi terhadap diameter dalam. Persegi terbesar di dalam
  /// lingkaran bersisi 0,707 diameternya, jadi keempat sudutnya selalu di dalam.
  static const porsiIsi = 0.70;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = nilai.isNaN ? 0.0 : nilai.clamp(0.0, 1.0);
    final isiTengah = child == null || isiPenuh
        ? child
        : SizedBox.square(
            dimension: math.max(0, ukuran - tebal * 2) * porsiIsi,
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          );

    return Semantics(
      container: true,
      label: semanticsLabel,
      child: SizedBox.square(
        dimension: ukuran,
        // TweenAnimationBuilder: pertama kali dari begin (0) ke target; bila
        // target berubah, dari nilai saat ini ke target baru. end tidak
        // pernah null (jebakan assertion di brief).
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: target),
          duration: AppMotion.durasi(context, lama),
          curve: membal ? AppMotion.kurvaMembalTipis : AppMotion.kurva,
          builder: (context, isi, tengah) => CustomPaint(
            painter: PelukisCincin(
              // Pantulan tidak pernah melewati cincin penuh.
              nilai: isi.clamp(0.0, 1.0),
              tebal: tebal,
              warna: warna ?? scheme.primary,
              warnaLatar: warnaLatar ?? scheme.surfaceContainerHighest,
              warnaSegmen: warnaSegmen,
              segmen: segmen,
            ),
            child: tengah,
          ),
          child: isiTengah == null ? null : Center(child: isiTengah),
        ),
      ),
    );
  }
}

/// Painter [CincinProgres]. Publik agar nilai yang tergambar bisa diperiksa
/// di test (lihat [sudutIsi]).
class PelukisCincin extends CustomPainter {
  PelukisCincin({
    required this.nilai,
    required this.tebal,
    required this.warna,
    required this.warnaLatar,
    this.warnaSegmen,
    this.segmen,
  });

  final double nilai;
  final double tebal;
  final Color warna;
  final Color warnaLatar;
  final List<Color>? warnaSegmen;
  final int? segmen;

  /// Celah antar-ruas yang terlihat (radian, di luar ujung bulat).
  static const _celah = 0.12;

  /// Titik mulai: arah jam 12.
  static const _awal = -math.pi / 2;

  /// Sudut busur nilai pada cincin utuh (radian): 2π × [nilai].
  /// nilai 0,5 → π (setengah lingkaran).
  double get sudutIsi => 2 * math.pi * nilai;

  /// Banyak ruas yang terisi penuh pada mode segmen.
  int get ruasPenuh {
    final n = segmen ?? 1;
    return (nilai * n + 1e-9).floor().clamp(0, n);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = math.min(size.width, size.height);
    final r = (d - tebal) / 2;
    if (r <= 0) return;
    final kotak = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    Paint kuas(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = tebal
      ..strokeCap = StrokeCap.round;

    final n = segmen ?? 1;
    if (n <= 1) {
      canvas.drawCircle(
        kotak.center,
        r,
        kuas(warnaLatar)..strokeCap = StrokeCap.butt,
      );
      if (nilai > 0) {
        canvas.drawArc(kotak, _awal, sudutIsi, false, kuas(warna));
      }
      return;
    }

    // Mode segmen: setiap ruas menyapu (2π/n − celah − ujung bulat), agar
    // celah tetap terlihat walau ujungnya bulat.
    final langkah = 2 * math.pi / n;
    final ujung = (tebal / 2) / r;
    final sapuan = math.max(langkah - _celah - ujung * 2, 0.01);
    final warnaRuas = warnaSegmen;
    for (var i = 0; i < n; i++) {
      final mulai = _awal + langkah * i + _celah / 2 + ujung;
      canvas.drawArc(kotak, mulai, sapuan, false, kuas(warnaLatar));
      final isi = (nilai * n - i).clamp(0.0, 1.0);
      if (isi <= 0) continue;
      final c = warnaRuas == null || warnaRuas.isEmpty
          ? warna
          : warnaRuas[i % warnaRuas.length];
      canvas.drawArc(kotak, mulai, sapuan * isi, false, kuas(c));
    }
  }

  @override
  bool shouldRepaint(PelukisCincin oldDelegate) =>
      oldDelegate.nilai != nilai ||
      oldDelegate.tebal != tebal ||
      oldDelegate.warna != warna ||
      oldDelegate.warnaLatar != warnaLatar ||
      oldDelegate.segmen != segmen ||
      !listEquals(oldDelegate.warnaSegmen, warnaSegmen);
}
