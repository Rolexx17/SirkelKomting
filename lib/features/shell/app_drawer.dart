import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/app_user.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/sheet_form.dart';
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
///
/// 8-C3: kepala berisi logo + avatar + nama ExtraBold; destinasi berbentuk pil
/// (indikator dari tema); grup dipisah garis tipis. Isi & tujuan item tetap.
/// 9-C8: berlatar kaca; layar di belakangnya terlihat buram. 9-J16: mengambang
/// ([_LembarDrawer]).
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
    // 9-C7: destinasi masuk bertahap setiap Drawer dibuka (isi Drawer dibuat
    // baru saat dibuka). NavigationDrawer menghitung destinasi dari tipenya,
    // jadi efek masuknya berada di dalam TujuanDrawer.
    const tujuan = [
      (ikon: Icons.groups_outlined, label: ShellStrings.sirkelSaya),
      (ikon: Icons.bookmarks_outlined, label: ShellStrings.simpanan),
      (ikon: Icons.settings_outlined, label: ShellStrings.pengaturan),
      (ikon: Icons.tour_outlined, label: ShellStrings.panduan),
      (ikon: Icons.help_outline, label: ShellStrings.bantuan),
      (ikon: Icons.info_outline, label: ShellStrings.tentang),
    ];

    final drawer = NavigationDrawer(
      // Alfa 0: latar sebenarnya digambar KacaBuram.
      backgroundColor: scheme.surface.withValues(alpha: 0),
      elevation: 0,
      selectedIndex: null,
      onDestinationSelected: (i) => _pilih(context, i),
      // 8-C3: indikator destinasi pil (StadiumBorder), sama dengan tab bawah.
      indicatorShape: const StadiumBorder(),
      children: [
        const ItemMasukBertahap(indeks: 0, child: _KepalaDrawer()),
        Divider(
          indent: AppSizes.xl,
          endIndent: AppSizes.xl,
          color: scheme.surfaceContainerHigh,
        ),
        const SizedBox(height: AppSizes.s),
        for (final (i, t) in tujuan.indexed)
          TujuanDrawer(urutan: i + 1, icon: Icon(t.ikon), label: Text(t.label)),
        Divider(
          indent: AppSizes.xl,
          endIndent: AppSizes.xl,
          color: scheme.surfaceContainerHigh,
        ),
        // Aksi yang mengakhiri sesi berwarna error, sama dengan menu Profil.
        TujuanDrawer(
          urutan: tujuan.length + 1,
          icon: Icon(Icons.logout, color: scheme.error),
          label: Text(
            ShellStrings.keluar,
            style: TextStyle(color: scheme.error),
          ),
        ),
        const SizedBox(height: AppSizes.m),
      ],
    );
    return _LembarDrawer(child: drawer);
  }
}

/// 9-J16: lembar kaca Drawer yang mengambang [AppSizes.jarakMengambang] dari tepi
/// layar dan bersudut 32, dengan bahan yang sama seperti sheet.
///
/// Drawer bukan route, jadi kacanya tidak tahu kapan ia selesai meluncur:
/// letaknya dibaca setelah setiap frame yang memang digambar. Kacanya mengental
/// setelah Drawer terbuka penuh.
class _LembarDrawer extends StatefulWidget {
  const _LembarDrawer({required this.child});

  final Widget child;

  @override
  State<_LembarDrawer> createState() => _LembarDrawerState();
}

class _LembarDrawerState extends State<_LembarDrawer> {
  bool _terbuka = false;

  static const _bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusMengambang)),
  );

  @override
  void initState() {
    super.initState();
    _pantau();
  }

  void _pantau() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final kotak = context.findRenderObject();
      if (kotak is RenderBox && kotak.hasSize) {
        // Terbuka penuh = tepi kirinya tepat di tepi layar.
        final terbuka = kotak.localToGlobal(Offset.zero).dx > -0.5;
        if (terbuka != _terbuka) setState(() => _terbuka = terbuka);
      }
      _pantau();
    });
  }

  @override
  Widget build(BuildContext context) {
    const jarak = AppSizes.jarakMengambang;
    final media = MediaQuery.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(jarak, jarak, 0, jarak),
      child: KacaBuram.permukaan(
        bentuk: _bentuk,
        tenang: _terbuka,
        abaikanHalangan: true,
        // Jarak ke status bar & nav bar sebagian sudah disediakan di atas.
        child: MediaQuery(
          data: media.copyWith(
            padding: media.padding.copyWith(
              top: math.max(0.0, media.padding.top - jarak),
              bottom: math.max(0.0, media.padding.bottom - jarak),
            ),
          ),
          child: widget.child,
        ),
      ),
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
  // 7-C5: showSheetPilihan (isScrollControlled + isi bisa digulir); dulu
  // tinggi sheet dibatasi ±9/16 layar sehingga terpotong di HP landscape.
  final pilihan = await showSheetPilihan<bool>(
    context,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.m),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.tepiPermukaan,
              0,
              AppSizes.tepiPermukaan,
              AppSizes.s,
            ),
            child: Text(
              ShellStrings.panduan,
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
          ),
          KetukMengecil(
            child: ListTile(
              leading: const Icon(Icons.touch_app_outlined),
              title: const Text(ShellStrings.turInteraktif),
              subtitle: const Text(ShellStrings.turInteraktifSub),
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
          ),
          KetukMengecil(
            child: ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: const Text(ShellStrings.panduanBergambar),
              subtitle: const Text(ShellStrings.panduanBergambarSub),
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
          ),
        ],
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

/// 9-J6: destinasi Drawer dengan efek tekan (mengecil sekilas). InkWell
/// bawaan NavigationDrawer mengunci warna tekannya transparan, jadi tanpa
/// riak destinasi tidak memberi tanda ditekan. 9-C7: masuk bertahap menurut
/// [urutan].
class TujuanDrawer extends NavigationDrawerDestination {
  const TujuanDrawer({
    super.key,
    this.urutan = 0,
    required super.icon,
    required super.label,
  });

  final int urutan;

  @override
  Widget build(BuildContext context) => ItemMasukBertahap(
    indeks: urutan,
    child: KetukMengecil(child: super.build(context)),
  );
}

/// Kepala drawer: logo kecil + nama aplikasi, lalu avatar, nama ExtraBold,
/// prodi · semester (8-C3, sama dengan Profil), dan label peran.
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
        AppSizes.tepiPermukaan,
        AppSizes.l,
        AppSizes.tepiPermukaan,
        AppSizes.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 8-C3: identitas aplikasi di kepala drawer (Dasar: identitas dari
          // logo).
          Row(
            children: [
              const LogoSirkel(ukuran: _ukuranLogo),
              const SizedBox(width: AppSizes.s),
              Text(
                AppStrings.appName,
                style: text.titleMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.m),
          Row(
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
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      ShellStrings.prodiSemester(
                        pengguna.prodi,
                        AppStrings.labelSemester(auth.akademik.semester),
                      ),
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
        ],
      ),
    );
  }

  static const _ukuranLogo = 24.0;
}
