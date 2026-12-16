import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/app_user.dart';
import '../../routes/app_routes.dart';
import '../../state/auth_provider.dart';
import '../profil/widgets/pengajuan_mentor_sheet.dart';
import 'buat_sirkel_strings.dart';

/// Pintu masuk Buat Sirkel, dipakai FAB Jelajah (ponsel) dan FAB NavigationRail.
/// Hanya mentor yang sudah disetujui yang dibawa ke form. Peserta diajak
/// mengajukan diri, dan yang pengajuannya masih ditinjau diberi tahu statusnya.
/// Mengembalikan true bila form Buat Sirkel dibuka.
Future<bool> bukaBuatSirkel(BuildContext context) async {
  final status = context.read<AuthProvider>().statusMentor;
  if (status == StatusMentor.mentor) {
    await Navigator.of(context).pushNamed(AppRoutes.buatSirkel);
    return true;
  }
  if (status == StatusMentor.peserta) {
    await _tawarkanPengajuan(context);
  } else {
    await _infoDitinjau(context);
  }
  return false;
}

/// Dialog untuk peserta: jelaskan syaratnya, lalu buka form pengajuan mentor.
Future<void> _tawarkanPengajuan(BuildContext context) async {
  final ajukan = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(BuatSirkelStrings.khususMentorJudul),
      content: const Text(BuatSirkelStrings.khususMentorPesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text(BuatSirkelStrings.nanti),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text(BuatSirkelStrings.ajukanMentor),
        ),
      ],
    ),
  );
  if (ajukan != true || !context.mounted) return;

  // Pengajuan per mata kuliah (dengan pemeriksaan nilai & semester) memakai
  // sheet yang sama dengan tombol "Jadi mentor" di Profil.
  await showPengajuanMentorSheet(context);
}

/// Dialog untuk pengguna yang pengajuan mentornya masih ditinjau.
Future<void> _infoDitinjau(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(BuatSirkelStrings.ditinjauJudul),
      content: const Text(BuatSirkelStrings.ditinjauPesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text(BuatSirkelStrings.mengerti),
        ),
      ],
    ),
  );
}
