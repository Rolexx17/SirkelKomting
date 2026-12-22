import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../features/materi/materi_strings.dart';
import '../../features/profil/profil_strings.dart';
import '../../features/sirkel/sirkel_strings.dart';
import 'ikon_jam_pasir.dart';

/// Status yang tampil sebagai label di beberapa layar (kartu sirkel, Detail
/// Sirkel, Profil, Drawer, pengajuan mentor, materi).
enum JenisStatus {
  penuh,
  selesai,
  berlangsung,
  terverifikasi,
  menunggu,
  peserta,

  /// Materi sudah selesai dibaca (MateriCard & Detail Materi, 7-E3).
  selesaiBaca,

  /// 9-J3: sirkel dibatalkan mentor (Detail Sirkel, SirkelCard, Riwayat).
  dibatalkan,
}

/// Warna dan ikon tetap tiap status. Satu sumber untuk semua layar, jadi
/// status yang sama selalu tampil dengan warna dan ikon yang sama.
({Color warna, IconData ikon}) gayaStatus(
  ColorScheme scheme,
  JenisStatus jenis,
) => switch (jenis) {
  JenisStatus.penuh => (
    warna: scheme.error,
    ikon: Icons.do_not_disturb_on_outlined,
  ),
  JenisStatus.selesai => (
    warna: scheme.onSurfaceVariant,
    ikon: Icons.check_circle_outline,
  ),
  JenisStatus.berlangsung => (
    warna: scheme.tertiary,
    ikon: Icons.play_circle_outline,
  ),
  JenisStatus.terverifikasi => (warna: scheme.primary, ikon: Icons.verified),
  JenisStatus.menunggu => (warna: scheme.tertiary, ikon: Icons.hourglass_top),
  JenisStatus.peserta => (
    warna: scheme.onSurfaceVariant,
    ikon: Icons.person_outline,
  ),
  JenisStatus.selesaiBaca => (warna: scheme.primary, ikon: Icons.task_alt),
  JenisStatus.dibatalkan => (warna: scheme.error, ikon: Icons.event_busy),
};

/// Label status statis (ikon kecil + teks, tanpa bentuk chip agar tidak tampak
/// seperti tombol). Warna dan ikon diambil dari [gayaStatus]. 9-C15: ikon status
/// menunggu berupa [IkonJamPasir] yang berjalan; begitu disetujui, ia berganti
/// menjadi centang terverifikasi dengan pantulan.
class LabelStatus extends StatelessWidget {
  const LabelStatus(
    this.jenis, {
    super.key,
    this.teks,
    this.gaya,
    this.warna,
    this.maxBaris = _maksBaris,
    this.diam = false,
  });

  final JenisStatus jenis;

  /// Pengganti teks bawaan, misalnya "Mentor" untuk status terverifikasi di
  /// Profil. null = [teksBawaan].
  final String? teks;

  /// Gaya dasar teks (warnanya diganti warna status). null = labelMedium.
  final TextStyle? gaya;

  /// 8-J2: pengganti warna status untuk ikon & teks bila label diletakkan di
  /// atas latar berwarna (mis. kartu sorotan Beranda), agar kontras tetap
  /// ≥ 4,5:1. null = warna dari [gayaStatus].
  final Color? warna;

  /// Teks bawaan tiap status.
  static String teksBawaan(JenisStatus jenis) => switch (jenis) {
    JenisStatus.penuh => SirkelStrings.penuh,
    JenisStatus.selesai => SirkelStrings.selesai,
    JenisStatus.berlangsung => SirkelStrings.sedangBerlangsung,
    JenisStatus.terverifikasi => ProfilStrings.terverifikasi,
    JenisStatus.menunggu => ProfilStrings.peranMenunggu,
    JenisStatus.peserta => ProfilStrings.peranPeserta,
    JenisStatus.selesaiBaca => MateriStrings.selesaiDibaca,
    JenisStatus.dibatalkan => SirkelStrings.dibatalkan,
  };

  /// Teks yang tampil: [teks] bila diisi, selain itu [teksBawaan].
  String get teksTampil => teks ?? teksBawaan(jenis);

  /// Bawaan paling banyak dua baris; sisanya elipsis.
  static const _maksBaris = 2;

  /// 8.2b: jumlah baris maksimum (mis. 1 untuk pil di sampul SirkelCard).
  final int maxBaris;

  /// true = jam pasirnya tidak bergerak (baris kedua dst. di sebuah daftar).
  final bool diam;

  @override
  Widget build(BuildContext context) {
    final gayaBawaan = gayaStatus(Theme.of(context).colorScheme, jenis);
    final warna = this.warna ?? gayaBawaan.warna;
    final ikon = gayaBawaan.ikon;
    final dasar = gaya ?? Theme.of(context).textTheme.labelMedium;
    // 6.5b: satu Text.rich (ikon sebagai WidgetSpan + teks). Di lebar terbatas
    // (misalnya Expanded di samping tombol) teks terlipat atau elipsis; di
    // lebar tak terbatas (FittedBox SirkelCard) tetap satu baris.
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: switch (jenis) {
              JenisStatus.menunggu ||
              JenisStatus.terverifikasi => AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.lamaMembal),
                transitionBuilder: (anak, animasi) => ScaleTransition(
                  scale: animasi.drive(
                    CurveTween(curve: AppMotion.kurvaMembal),
                  ),
                  child: anak,
                ),
                child: jenis == JenisStatus.menunggu
                    ? IkonJamPasir(
                        key: ValueKey(jenis),
                        warna: warna,
                        bergerak: !diam,
                      )
                    : Icon(
                        ikon,
                        key: ValueKey(jenis),
                        size: AppSizes.iconS,
                        color: warna,
                      ),
              ),
              _ => Icon(ikon, size: AppSizes.iconS, color: warna),
            },
          ),
          const WidgetSpan(child: SizedBox(width: AppSizes.xs)),
          TextSpan(text: teksTampil),
        ],
      ),
      maxLines: maxBaris,
      overflow: TextOverflow.ellipsis,
      style: dasar?.copyWith(color: warna),
    );
  }
}
