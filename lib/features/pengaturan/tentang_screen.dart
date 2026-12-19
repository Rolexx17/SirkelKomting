import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../auth/auth_strings.dart';
import 'pengaturan_strings.dart';

/// Layar Tentang Sirkel: logo, versi, masalah yang diselesaikan, SDG 4 target
/// 4.3, dan nama tim pengembang (8-C3: info dalam satu kartu bergrup).
class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  static const _ukuranLogo = 72.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isi = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);

    // 8-C3: satu baris info di dalam kartu bergrup.
    Widget bagian(IconData ikon, String judul, String teks) => Padding(
      padding: const EdgeInsets.all(AppSizes.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: scheme.primary),
          const SizedBox(width: AppSizes.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(teks, style: isi),
              ],
            ),
          ),
        ],
      ),
    );
    final pemisah = Divider(
      indent: AppSizes.m,
      endIndent: AppSizes.m,
      color: scheme.surfaceContainerHigh,
    );

    return Scaffold(
      appBar: AppBar(title: const Text(PengaturanStrings.judulTentang)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              children: [
                // 8-C3: LogoSirkel (digambar dari kode, tergambar sekali) +
                // wordmark ExtraBold + versi. Dasar: identitas dari logo.
                const Center(
                  child: LogoSirkel(ukuran: _ukuranLogo, animasi: true),
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  AppStrings.appName,
                  textAlign: TextAlign.center,
                  style: text.headlineMedium,
                ),
                Text(
                  PengaturanStrings.versi(PengaturanStrings.versiAplikasi),
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.s),
                Text(
                  AppStrings.tagline,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium,
                ),
                // 7.5b: Sirkel khusus mahasiswa S1.
                Text(
                  PengaturanStrings.untukS1,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      bagian(
                        Icons.lightbulb_outline,
                        PengaturanStrings.masalahJudul,
                        PengaturanStrings.masalahIsi,
                      ),
                      pemisah,
                      bagian(
                        Icons.school_outlined,
                        PengaturanStrings.sdgJudul,
                        PengaturanStrings.sdgIsi,
                      ),
                      pemisah,
                      bagian(
                        Icons.groups_outlined,
                        PengaturanStrings.timJudul,
                        PengaturanStrings.timNama,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                // 7-R1: halaman Ketentuan yang sama dengan Daftar, tanpa tombol
                // "Saya mengerti" (dibuka tanpa argumen).
                Card(
                  child: ListTile(
                    leading: Icon(Icons.gavel_outlined, color: scheme.primary),
                    title: const Text(AuthStrings.ketentuanJudul),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.ketentuan),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
