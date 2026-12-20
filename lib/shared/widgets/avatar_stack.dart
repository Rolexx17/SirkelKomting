import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import 'user_avatar.dart';

/// Deretan avatar yang saling menimpa, ditutup lingkaran "+N" bila [extra] > 0.
/// Dipakai di kartu Hari ini (Beranda) dan SirkelCard.
///
/// 8-C1: setiap avatar berbingkai 2 px warna latar ([warnaLatar]) dan
/// tumpang 10 px, sehingga wajah teman tetap terbaca walau bertumpuk
/// (Dasar: Self-Determination Theory — rasa terhubung dari wajah teman).
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.images,
    this.nama = const [],
    this.size = 28,
    this.extra = 0,
    this.warnaLatar,
  });

  /// Path aset avatar dari `AppAssets`, urut dari kiri.
  final List<String> images;

  /// 9-C3: nama pemilik tiap avatar (sejajar [images]). Avatar tanpa foto
  /// (mis. peserta contoh tanpa akun) menampilkan inisial nama ini, bukan
  /// ikon orang. Boleh lebih pendek dari [images] (sisanya tanpa nama).
  final List<String> nama;
  final double size;

  /// Jumlah orang lain yang tidak ditampilkan fotonya.
  final int extra;

  /// Warna latar tempat deretan ini diletakkan (warna bingkai tiap avatar);
  /// null = surface.
  final Color? warnaLatar;

  /// Lebar bagian avatar yang tertimpa avatar berikutnya (8-C1: 8 → 10).
  static const _tumpuk = AppSizes.s + UserAvatar.tebalCincin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Dibaca nullable: AvatarStack juga dipasang di tema tanpa WarnaSirkel
    // (mis. uji widget kecil); saat itu memakai warna container colorScheme.
    final warna = Theme.of(context).extension<WarnaSirkel>();
    final bingkai = warnaLatar ?? scheme.surface;
    // 9-C3: inisial bertumpuk bergantian warna (indigo · kuning · ungu muda,
    // warna logo) agar tiap orang tetap terbedakan.
    final latarInisial = [
      scheme.primaryContainer,
      warna?.aksenContainer ?? scheme.secondaryContainer,
      warna?.lembutContainer ?? scheme.tertiaryContainer,
    ];
    final teksInisial = [
      scheme.onPrimaryContainer,
      warna?.onAksenContainer ?? scheme.onSecondaryContainer,
      warna?.onLembutContainer ?? scheme.onTertiaryContainer,
    ];
    final jumlah = images.length + (extra > 0 ? 1 : 0);
    if (jumlah == 0) return const SizedBox.shrink();

    // Setiap avatar bergeser (size - 10) dari sebelumnya. Lebar total dihitung
    // persis agar Stack tidak memotong avatar terakhir dan tidak overflow.
    final langkah = size - _tumpuk;
    final lebar = size + langkah * (jumlah - 1);

    return SizedBox(
      width: lebar,
      height: size,
      // P6: Stack + Positioned menumpuk avatar dari kiri ke kanan.
      child: Stack(
        children: [
          for (var i = 0; i < images.length; i++)
            Positioned(
              left: langkah * i,
              child: UserAvatar(
                imagePath: images[i],
                nama: i < nama.length ? nama[i] : null,
                size: size,
                withRing: true,
                warnaBingkai: bingkai,
                warnaLatarInisial: latarInisial[i % latarInisial.length],
                warnaTeksInisial: teksInisial[i % teksInisial.length],
              ),
            ),
          if (extra > 0)
            Positioned(
              left: langkah * images.length,
              child: Container(
                width: size,
                height: size,
                padding: const EdgeInsets.all(UserAvatar.tebalCincin),
                decoration: BoxDecoration(
                  color: bingkai,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  backgroundColor: scheme.surfaceContainerHigh,
                  foregroundColor: scheme.onSurface,
                  // FittedBox mengecilkan "+N" bila avatar kecil atau angkanya panjang.
                  child: Padding(
                    padding: const EdgeInsets.all(UserAvatar.tebalCincin),
                    child: FittedBox(
                      child: Text(
                        '+$extra',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
