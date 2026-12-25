import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 9-J17: warna & kepekatan cincin di latar halaman. Record, jadi dua resep
/// latar yang isinya sama tetap setara.
///
/// `ruangBawah`: bagian bawah latar yang berada di luar layar (cadangan saat
/// bergeser); letak cincin dihitung terhadap layarnya saja.
typedef CincinLatar = ({
  Color kuning,
  Color indigo,
  Color ungu,
  double alfa,
  double ruangBawah,
});

/// 9-J17: dua cincin besar logo Sirkel di latar halaman: masing-masing tiga
/// busur berujung bulat, bertepi tegas, tanpa gradasi.
///
/// Dasar: kaca baru terasa membelokkan sesuatu bila di baliknya ada bentuk;
/// bentuknya diambil dari logo, bukan hiasan baru. Kepekatannya tetap rendah
/// agar halamannya bersih.
class PelukisCincinLatar extends CustomPainter {
  const PelukisCincinLatar(this.cincin);

  final CincinLatar cincin;

  /// Ukurannya ditulis untuk layar selebar [lebarAcuan]; layar yang lebih lebar
  /// memperbesarnya sampai [lebarMaks].
  static const lebarAcuan = 360.0;
  static const lebarMaks = 480.0;

  /// Cincin 1 di kanan atas: jarak pusatnya dari tepi KANAN (318 pada layar
  /// 360), sehingga di layar lebar kedua cincin tidak bertumpuk.
  static const pusatKanan = Offset(42, 196);

  /// Cincin 2 di kiri bawah: jarak dari tepi kiri, dan porsi tinggi layar.
  static const pusatKiri = 22.0;
  static const porsiTinggi = 0.76;

  static void lukis(Canvas canvas, Size ukuran, CincinLatar cincin) {
    final skala = math.min(ukuran.width, lebarMaks) / lebarAcuan;
    final tinggiLayar = math.max(0.0, ukuran.height - cincin.ruangBawah);
    final (:kuning, :indigo, :ungu, :alfa, ruangBawah: _) = cincin;

    /// [busur]: sudut awal & akhir (0° = kanan, searah jarum jam) dan warnanya.
    void satu(
      Offset pusat,
      double jari,
      double tebal,
      List<(double, double, Color)> busur,
    ) {
      final kotak = Rect.fromCircle(center: pusat, radius: jari * skala);
      for (final (awal, akhir, warna) in busur) {
        canvas.drawArc(
          kotak,
          awal * math.pi / 180,
          (akhir - awal) * math.pi / 180,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = tebal * skala
            ..strokeCap = StrokeCap.round
            ..color = warna.withValues(alpha: 1),
        );
      }
    }

    // Satu lapisan ber-alfa untuk semua busur: di tempat yang bertumpuk (layar
    // sangat pendek) warnanya tidak menjadi dua kali lebih pekat. Hanya sekali,
    // saat latarnya dimatangkan.
    canvas.saveLayer(
      Offset.zero & ukuran,
      Paint()..color = kuning.withValues(alpha: alfa),
    );
    satu(
      Offset(ukuran.width - pusatKanan.dx * skala, pusatKanan.dy * skala),
      176,
      60,
      [(112, 226, kuning), (250, 352, indigo), (16, 88, ungu)],
    );
    satu(Offset(pusatKiri * skala, porsiTinggi * tinggiLayar), 150, 54, [
      (196, 292, indigo),
      (318, 400, ungu),
      (66, 172, kuning),
    ]);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) => lukis(canvas, size, cincin);

  @override
  bool shouldRepaint(PelukisCincinLatar lama) => lama.cincin != cincin;
}
