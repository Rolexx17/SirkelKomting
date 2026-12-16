import 'package:flutter/material.dart';

import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/sesi.dart';
import '../../../data/models/sirkel.dart';
import '../../../shared/widgets/avatar_stack.dart';
import '../../../shared/widgets/cover_image.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../sirkel_saya/jadwal_util.dart';
import '../beranda_strings.dart';

/// Kartu sesi berikutnya berlatar primary. Hierarki sama dengan SirkelCard dan
/// SesiCard: label hari ("HARI INI", "BESOK", "KAMIS, 5 NOV") → MATA KULIAH →
/// judul topik → avatar + nama mentor → jam & mode, lalu anggota dan tombol sesi.
class HariIniCard extends StatelessWidget {
  const HariIniCard({
    super.key,
    required this.sirkel,
    required this.sesi,
    required this.label,
    required this.bisaMasuk,
    required this.onBukaSesi,
  });

  final Sirkel sirkel;

  /// Sesi yang ditampilkan; jamnya diambil dari [Sesi.waktu].
  final Sesi sesi;

  /// Label hari, dihitung Beranda lewat `BerandaScreen.labelSesi`.
  final String label;

  /// true bila sesi ≤ 15 menit lagi atau sedang berlangsung → tombol "Masuk sesi";
  /// selain itu "Detail sesi". Keduanya membuka sheet detail sesi.
  final bool bisaMasuk;
  final VoidCallback onBukaSesi;

  static const _ukuranSampul = 104.0;
  static const _radiusSampul = 20.0;
  static const _ukuranAvatar = 28.0;
  static const _ukuranIkonJam = 18.0;
  static const _maksAvatar = 3;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final teksLembut = scheme.onPrimary.withValues(alpha: 0.8);

    final mode = sirkel.mode == ModeBelajar.online
        ? BerandaStrings.online
        : BerandaStrings.offline;
    final avatar = sirkel.anggota
        .take(_maksAvatar)
        .map((a) => a.avatar)
        .toList();
    // Anggota yang tidak tampil fotonya ditulis sebagai "+N".
    final sisaAnggota = sirkel.anggota.length - avatar.length;

    // P5: Container berhias (warna primary, sudut 24) menjadi latar kartu.
    return Container(
      padding: const EdgeInsets.all(AppSizes.l),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      // P6: Stack menumpuk sampul di kanan atas, di atas susunan teks dan tombol.
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ruang kanan dikosongkan selebar sampul agar teks tidak tertimpa.
              Padding(
                padding: const EdgeInsets.only(
                  right: _ukuranSampul + AppSizes.sm,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _ukuranSampul),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium?.copyWith(color: teksLembut),
                      ),
                      const SizedBox(height: AppSizes.xs),
                      // Overline mata kuliah (gaya sama dengan SirkelCard, warna
                      // onPrimary karena latarnya primary).
                      Text(
                        sirkel.mataKuliah.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        sirkel.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.s),
                      Row(
                        children: [
                          UserAvatar(
                            imagePath: sirkel.mentor.avatar,
                            nama: sirkel.mentor.nama,
                            size: AppSizes.avatarS,
                          ),
                          const SizedBox(width: AppSizes.s),
                          Expanded(
                            child: Text(
                              sirkel.mentor.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodyMedium?.copyWith(
                                color: teksLembut,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: _ukuranIkonJam,
                            color: scheme.onPrimary,
                          ),
                          const SizedBox(width: AppSizes.s),
                          Flexible(
                            child: Text(
                              BerandaStrings.jamMode(jamDari(sesi.waktu), mode),
                              style: text.titleSmall?.copyWith(
                                color: scheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.m),
              Row(
                children: [
                  // Tombol diukur lebih dulu; avatar mengecil bila ruang sempit (layar 320 px).
                  Flexible(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AvatarStack(
                              images: avatar,
                              size: _ukuranAvatar,
                              extra: sisaAnggota,
                            ),
                            const SizedBox(width: AppSizes.s),
                            // Jumlah anggota ditulis agar avatar tidak terbaca
                            // sebagai jumlah kursi.
                            Text(
                              BerandaStrings.jumlahAnggota(
                                sirkel.anggota.length,
                              ),
                              style: text.labelMedium?.copyWith(
                                color: teksLembut,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.surface,
                      foregroundColor: scheme.primary,
                    ),
                    onPressed: onBukaSesi,
                    // Umpan balik: label berganti halus dari "Detail sesi" ke
                    // "Masuk sesi" saat waktu sesi sudah dekat.
                    child: AnimatedSwitcher(
                      duration: AppMotion.durasi(context, AppMotion.sedang),
                      child: Text(
                        bisaMasuk
                            ? BerandaStrings.masukSesi
                            : BerandaStrings.detailSesi,
                        key: ValueKey(bisaMasuk),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: CoverImage(
              path: sirkel.cover,
              width: _ukuranSampul,
              height: _ukuranSampul,
              radius: _radiusSampul,
            ),
          ),
        ],
      ),
    );
  }
}
