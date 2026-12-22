import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';

/// 9-J9: dua gambar berukuran sama ([kosong] dan [isi]); [isi] naik mengisi dari
/// bawah saat [terisi] menjadi true, dan turun lagi saat false. Dipakai ikon
/// simpan dan ikon tab bawah.
///
/// Diam: hanya satu gambar yang terpasang. Selama berganti: [kosong] di
/// belakang dan [isi] terpotong di depannya. Langsung berganti bila gerak
/// dikurangi.
class IsiDariBawah extends StatelessWidget {
  const IsiDariBawah({
    super.key,
    required this.terisi,
    this.dariKosong = false,
    required this.kosong,
    required this.isi,
  });

  final bool terisi;

  /// true = pengisian juga berjalan saat pertama tampil (ikon tab baru dibuat
  /// tepat ketika tabnya dipilih); false = yang baru tampil langsung utuh.
  final bool dariKosong;
  final Widget kosong;
  final Widget isi;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: dariKosong ? 0 : null, end: terisi ? 1 : 0),
      duration: AppMotion.durasi(context, AppMotion.sedang),
      curve: AppMotion.kurva,
      builder: (context, porsi, _) => porsi == 0
          ? kosong
          : porsi == 1
          ? isi
          : Stack(
              children: [
                kosong,
                ClipRect(clipper: _PotongBawah(porsi), child: isi),
              ],
            ),
    );
  }
}

/// Memperlihatkan bagian bawah setinggi [porsi] (0–1).
class _PotongBawah extends CustomClipper<Rect> {
  const _PotongBawah(this.porsi);

  final double porsi;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * (1 - porsi), size.width, size.height);

  @override
  bool shouldReclip(_PotongBawah lama) => lama.porsi != porsi;
}
