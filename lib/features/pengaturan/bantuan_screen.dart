import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../routes/app_routes.dart';
import 'pengaturan_strings.dart';

/// Layar Bantuan & FAQ: baris "Panduan pengguna baru" (7-C2) lalu pertanyaan
/// umum dalam ExpansionTile (ketuk untuk membuka jawaban).
class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(PengaturanStrings.judulBantuan)),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
              children: [
                ListTile(
                  leading: Icon(
                    Icons.auto_stories_outlined,
                    color: scheme.primary,
                  ),
                  title: const Text(PengaturanStrings.panduanBaru),
                  subtitle: const Text(PengaturanStrings.panduanBaruSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.panduan),
                ),
                const Divider(indent: AppSizes.m, endIndent: AppSizes.m),
                for (final (tanya, jawab) in PengaturanStrings.faq)
                  ExpansionTile(
                    leading: Icon(Icons.help_outline, color: scheme.primary),
                    title: Text(tanya),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      AppSizes.m,
                      0,
                      AppSizes.m,
                      AppSizes.m,
                    ),
                    expandedAlignment: Alignment.centerLeft,
                    children: [
                      Text(
                        jawab,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
