import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/rute_zoom.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/models/app_user.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/dialog_sirkel.dart';
import '../../shared/widgets/ikon_jam_pasir.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../state/auth_provider.dart';
import '../profil/pengajuan_mentor_screen.dart';
import 'buat_sirkel_strings.dart';

/// Pintu masuk Buat Sirkel, dipakai FAB Jelajah (semua ukuran layar, 7-J1).
/// Hanya mentor yang sudah disetujui yang dibawa ke form. Peserta diajak
/// mengajukan diri, dan yang pengajuannya masih ditinjau diberi tahu statusnya.
/// Mengembalikan true bila form Buat Sirkel dibuka.
///
/// 9-J9: bila [asal] (context tombol yang diketuk) dan [pratinjau]-nya diisi,
/// form membesar dari tombol itu. Form tidak bisa ditutup dengan tarikan ke
/// bawah, agar isian tidak hilang tanpa sengaja saat menggulir.
Future<bool> bukaBuatSirkel(
  BuildContext context, {
  BuildContext? asal,
  Widget? pratinjau,
}) async {
  final status = context.read<AuthProvider>().statusMentor;
  if (status == StatusMentor.mentor) {
    if (asal == null || pratinjau == null) {
      await Navigator.of(context).pushNamed(AppRoutes.buatSirkel);
    } else {
      await bukaDenganZoom(
        context,
        asal: asal,
        nama: AppRoutes.buatSirkel,
        pratinjau: pratinjau,
        bisaDitarik: false,
      );
    }
    return true;
  }
  if (status == StatusMentor.peserta) {
    await _tawarkanPengajuan(context);
  } else {
    await _infoDitinjau(context);
  }
  return false;
}

/// 9-E3: membuka Buat Sirkel dalam MODE UBAH untuk sirkel [sirkelId] (menu
/// mentor di Detail Sirkel). Argumen route = id sirkel; route tetap sama.
Future<void> bukaUbahSirkel(BuildContext context, String sirkelId) =>
    Navigator.of(context).pushNamed(AppRoutes.buatSirkel, arguments: sirkelId);

/// Dialog untuk peserta: jelaskan syaratnya, lalu buka form pengajuan mentor.
Future<void> _tawarkanPengajuan(BuildContext context) async {
  final ajukan = await tampilkanDialog<bool>(
    context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      // 8-E3: ikon dalam lingkaran aksenContainer (ajakan jadi mentor).
      icon: IkonLingkaranDialog(
        ikon: Icons.school,
        latar: dialogContext.warna.aksenContainer,
        warnaIkon: dialogContext.warna.onAksenContainer,
      ),
      title: const Text(BuatSirkelStrings.khususMentorJudul),
      content: const Text(BuatSirkelStrings.khususMentorPesan),
      actions: [
        KetukMengecil(
          child: TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(BuatSirkelStrings.nanti),
          ),
        ),
        KetukMengecil(
          child: FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(BuatSirkelStrings.ajukanMentor),
          ),
        ),
      ],
    ),
  );
  if (ajukan != true || !context.mounted) return;

  // Pengajuan mentor 2 tahap memakai halaman yang sama dengan tombol
  // "Jadi mentor" di Profil.
  await bukaPengajuanMentor(context);
}

/// Dialog untuk pengguna yang pengajuan mentornya masih ditinjau.
Future<void> _infoDitinjau(BuildContext context) {
  return tampilkanDialog<void>(
    context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      // 8-E3: ikon dalam lingkaran primaryContainer (status ditinjau).
      icon: IkonLingkaranDialog(
        // 9-C15: jam pasir yang berjalan, sama dengan label statusnya.
        gambar: const IkonJamPasir(ukuran: IkonLingkaranDialog.ukuranIkon),
        latar: Theme.of(dialogContext).colorScheme.primaryContainer,
        warnaIkon: Theme.of(dialogContext).colorScheme.onPrimaryContainer,
      ),
      title: const Text(BuatSirkelStrings.ditinjauJudul),
      content: const Text(BuatSirkelStrings.ditinjauPesan),
      actions: [
        KetukMengecil(
          child: TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(BuatSirkelStrings.mengerti),
          ),
        ),
      ],
    ),
  );
}

/// 8-E3: ikon dialog di dalam lingkaran tonal (dialog Khusus mentor &
/// Pengajuan sedang ditinjau).
class IkonLingkaranDialog extends StatelessWidget {
  const IkonLingkaranDialog({
    super.key,
    this.ikon,
    this.gambar,
    required this.latar,
    required this.warnaIkon,
  }) : assert((ikon == null) != (gambar == null), 'isi salah satu');

  final IconData? ikon;

  /// Pengganti [ikon]; warnanya mengikuti IconTheme.
  final Widget? gambar;
  final Color latar;
  final Color warnaIkon;

  static const ukuran = 56.0;
  static const ukuranIkon = AppSizes.xxl - AppSizes.xs;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: latar, shape: BoxShape.circle),
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(size: ukuranIkon, color: warnaIkon),
          child: gambar ?? Icon(ikon),
        ),
      ),
    );
  }
}
