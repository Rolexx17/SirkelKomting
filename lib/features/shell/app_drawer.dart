import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/models/app_user.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../state/auth_provider.dart';
import '../profil/keluar_akun.dart';
import '../profil/profil_strings.dart';
import '../tur/tur_pengenalan.dart';
import 'main_shell.dart';
import 'shell_strings.dart';

/// P9: NavigationDrawer Material 3 milik MainShell. Dibuka dari ikon menu di
/// Beranda (ponsel) atau di NavigationRail (layar lebar). Berisi kepala akun,
/// pintasan halaman, Panduan aplikasi (tur 6-R4), dan Keluar (dialog 6-R5).
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.shell});

  /// Dipakai untuk navigasi setelah drawer ditutup dan untuk memutar tur.
  final MainShellState shell;

  static const _sirkelSaya = 0,
      _simpanan = 1,
      _pengaturan = 2,
      _panduan = 3,
      _bantuan = 4,
      _tentang = 5,
      _keluar = 6;

  void _pilih(BuildContext context, int indeks) {
    Scaffold.of(context).closeDrawer();
    // Aksi memakai context MainShell karena drawer sudah ditutup.
    final ctx = shell.context;
    final navigator = Navigator.of(ctx);
    switch (indeks) {
      case _sirkelSaya:
        navigator.pushNamed(AppRoutes.sirkelSaya);
      case _simpanan:
        navigator.pushNamed(AppRoutes.simpanan);
      case _pengaturan:
        navigator.pushNamed(AppRoutes.pengaturan);
      case _panduan:
        // 7-C2: pilih tur interaktif atau panduan bergambar.
        showPilihanPanduanSheet(ctx, shell: shell);
      case _bantuan:
        navigator.pushNamed(AppRoutes.bantuan);
      case _tentang:
        navigator.pushNamed(AppRoutes.tentang);
      case _keluar:
        konfirmasiKeluarAkun(ctx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return NavigationDrawer(
      selectedIndex: null,
      onDestinationSelected: (i) => _pilih(context, i),
      children: [
        const _KepalaDrawer(),
        const Divider(indent: AppSizes.xl, endIndent: AppSizes.xl),
        const SizedBox(height: AppSizes.s),
        const NavigationDrawerDestination(
          icon: Icon(Icons.groups_outlined),
          label: Text(ShellStrings.sirkelSaya),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.bookmarks_outlined),
          label: Text(ShellStrings.simpanan),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.settings_outlined),
          label: Text(ShellStrings.pengaturan),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.tour_outlined),
          label: Text(ShellStrings.panduan),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.help_outline),
          label: Text(ShellStrings.bantuan),
        ),
        const NavigationDrawerDestination(
          icon: Icon(Icons.info_outline),
          label: Text(ShellStrings.tentang),
        ),
        const Divider(indent: AppSizes.xl, endIndent: AppSizes.xl),
        // Aksi yang mengakhiri sesi berwarna error, sama dengan menu Profil.
        NavigationDrawerDestination(
          icon: Icon(Icons.logout, color: scheme.error),
          label: Text(
            ShellStrings.keluar,
            style: TextStyle(color: scheme.error),
          ),
        ),
        const SizedBox(height: AppSizes.m),
      ],
    );
  }
}

/// 7-C2: sheet kecil "Panduan aplikasi" berisi dua pilihan: tur interaktif
/// (sorotan di layar, [mulaiTur]) atau panduan bergambar (route
/// [AppRoutes.panduan]).
Future<void> showPilihanPanduanSheet(
  BuildContext context, {
  required MainShellState shell,
}) async {
  final pilihan = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.l,
                0,
                AppSizes.l,
                AppSizes.s,
              ),
              child: Text(
                ShellStrings.panduan,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.touch_app_outlined),
              title: const Text(ShellStrings.turInteraktif),
              subtitle: const Text(ShellStrings.turInteraktifSub),
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
            ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: const Text(ShellStrings.panduanBergambar),
              subtitle: const Text(ShellStrings.panduanBergambarSub),
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  if (pilihan == null || !context.mounted) return;
  if (pilihan) {
    await mulaiTur(context, shell: shell);
  } else {
    await Navigator.of(context).pushNamed(AppRoutes.panduan);
  }
}

/// Kepala drawer: avatar, nama, prodi · angkatan, dan label peran.
class _KepalaDrawer extends StatelessWidget {
  const _KepalaDrawer();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();
    final pengguna = auth.pengguna;
    if (pengguna == null) return const SizedBox(height: AppSizes.xl);

    // 6-C6: label peran memakai label status bersama, sama dengan Profil.
    final (jenis, label) = switch (auth.statusMentor) {
      StatusMentor.mentor => (
        JenisStatus.terverifikasi,
        ProfilStrings.peranMentor,
      ),
      StatusMentor.menunggu => (
        JenisStatus.menunggu,
        ProfilStrings.peranMenunggu,
      ),
      StatusMentor.peserta => (JenisStatus.peserta, ProfilStrings.peranPeserta),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.xl,
        AppSizes.l,
        AppSizes.m,
        AppSizes.m,
      ),
      child: Row(
        children: [
          UserAvatar(
            imagePath: pengguna.avatar,
            nama: pengguna.nama,
            size: AppSizes.avatarM,
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pengguna.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                Text(
                  ShellStrings.prodiAngkatan(pengguna.prodi, pengguna.angkatan),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                LabelStatus(jenis, teks: label),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
