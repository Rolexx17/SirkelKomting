import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../maskot/kenalan_sheet.dart';
import 'pengaturan_strings.dart';

/// Layar Bantuan & FAQ: baris "Panduan pengguna baru" (7-C2) & "Kenalan dengan
/// maskot" (9-C23), lalu pertanyaan umum dalam ExpansionTile (ketuk untuk
/// membuka jawaban).
class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      // 9-C6: judul besar gaya iOS; isi masuk bertahap di bawahnya.
      body: CustomScrollView(
        slivers: [
          const SliverJudulBesar(judul: PengaturanStrings.judulBantuan),
          SliverIsiHalaman(
            children: [
              // 8-C3: baris panduan dan FAQ masing-masing dalam kartu
              // bergrup (sudut 24) dengan pemisah warna permukaan.
              KartuKaca(
                child: Column(
                  children: [
                    KetukMengecil(
                      child: ListTile(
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
                    ),
                    Divider(
                      indent: AppSizes.m,
                      endIndent: AppSizes.m,
                      color: scheme.surfaceContainerHigh,
                    ),
                    BarisKenalanMaskot(warnaIkon: scheme.primary),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.m),
              KartuKaca(
                child: Column(
                  children: [
                    for (final (i, (tanya, jawab))
                        in PengaturanStrings.faq.indexed) ...[
                      if (i > 0)
                        Divider(
                          indent: AppSizes.m,
                          endIndent: AppSizes.m,
                          color: scheme.surfaceContainerHigh,
                        ),
                      ExpansionTile(
                        // Tanpa garis bawaan saat terbuka; pemisah antar-
                        // pertanyaan sudah ada.
                        shape: const Border(),
                        collapsedShape: const Border(),
                        leading: Icon(
                          Icons.help_outline,
                          color: scheme.primary,
                        ),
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
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
