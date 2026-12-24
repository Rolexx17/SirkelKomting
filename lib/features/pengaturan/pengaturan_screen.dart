import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/utils/suara.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../state/pengaturan_provider.dart';
import 'pengaturan_strings.dart';
import 'widgets/pengaturan_sheet.dart';

/// Layar Pengaturan. 9-C27: hanya baris utamanya, dalam tiga kartu bergrup:
/// Tampilan, Maskot, dan Notifikasi. Yang punya beberapa pilihan menulis nilainya
/// saat ini dan membuka sheetnya (pengaturan_sheet.dart); yang hanya nyala atau
/// mati langsung sakelar.
///
/// Dasar: penyingkapan bertahap (progressive disclosure) & hukum Hick — yang
/// terlihat hanya enam keputusan, dan rinciannya muncul saat dicari.
///
/// Nilai dibaca & disimpan di PengaturanProvider, jadi langsung berlaku di
/// seluruh aplikasi (tema MaterialApp, pengingat di Notifikasi).
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<PengaturanProvider>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // 9-E15: onSurface, karena primary kurang kontras langsung di atas gambar
    // latar.
    final judulBagian = text.titleSmall?.copyWith(
      color: scheme.onSurface,
      fontWeight: FontWeight.w800,
    );
    final pemisah = Divider(
      indent: AppSizes.m,
      endIndent: AppSizes.m,
      color: scheme.surfaceContainerHigh,
    );

    return Scaffold(
      // 9-C6: judul besar gaya iOS; isi masuk bertahap di bawahnya.
      // Barisnya rata dengan pemisahnya; judul terpanjangnya mendapat ruang.
      body: ListTileTheme.merge(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
        child: CustomScrollView(
          slivers: [
            const SliverJudulBesar(judul: PengaturanStrings.judul),
            SliverIsiHalaman(
              children: [
                _Judul(PengaturanStrings.tampilan, gaya: judulBagian),
                // 8-C3: setiap bagian dalam kartu bergrup (sudut 24) dengan
                // pemisah warna permukaan.
                KartuKaca(
                  child: Column(
                    children: [
                      _Baris(
                        ikon: Icons.palette_outlined,
                        judul: PengaturanStrings.tema,
                        nilai: PengaturanStrings.namaTema(pengaturan.modeTema),
                        onTap: () => showTemaSheet(context),
                      ),
                      pemisah,
                      _Baris(
                        ikon: Icons.animation,
                        judul: PengaturanStrings.gerakDanKaca,
                        nilai: PengaturanStrings.nilaiGerakDanKaca(
                          pengaturan.modeGerak,
                          kurangiTransparansi: pengaturan.kurangiTransparansi,
                        ),
                        onTap: () => showGerakSheet(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                _Judul(PengaturanStrings.bagianMaskot, gaya: judulBagian),
                KartuKaca(
                  child: Column(
                    children: [
                      // P11: Switch maskot (9-R14).
                      KetukMengecil(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.face_outlined),
                          title: const Text(PengaturanStrings.maskot),
                          value: pengaturan.maskot,
                          onChanged: (v) =>
                              context.read<PengaturanProvider>().aturMaskot(v),
                        ),
                      ),
                      pemisah,
                      // P11: Switch sapaan otomatis (9-J14); nonaktif selama
                      // maskotnya dimatikan.
                      KetukMengecil(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.chat_bubble_outline),
                          title: const Text(PengaturanStrings.sapaanMaskot),
                          value: pengaturan.maskot && pengaturan.sapaanMaskot,
                          onChanged: pengaturan.maskot
                              ? (v) => context
                                    .read<PengaturanProvider>()
                                    .aturSapaanMaskot(v)
                              : null,
                        ),
                      ),
                      pemisah,
                      // P11: Switch suara (9-J22); menyalakannya langsung
                      // memperdengarkan contohnya.
                      KetukMengecil(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.volume_up_outlined),
                          title: const Text(PengaturanStrings.suara),
                          value: pengaturan.suara,
                          onChanged: (v) {
                            context.read<PengaturanProvider>().aturSuara(v);
                            if (v) Suara.putar(NadaSuara.muncul);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                _Judul(PengaturanStrings.notifikasi, gaya: judulBagian),
                KartuKaca(
                  child: _Baris(
                    ikon: Icons.notifications_active_outlined,
                    judul: PengaturanStrings.pengingatSesi,
                    nilai: pengaturan.notifikasiAktif
                        ? PengaturanStrings.menitSebelumnya(
                            pengaturan.pengingatMenit,
                          )
                        : PengaturanStrings.mati,
                    onTap: () => showPengingatSheet(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 9-C27: satu baris yang membuka sheet; [nilai] = pilihannya saat ini.
class _Baris extends StatelessWidget {
  const _Baris({
    required this.ikon,
    required this.judul,
    required this.nilai,
    required this.onTap,
  });

  final IconData ikon;
  final String judul;
  final String nilai;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => KetukMengecil(
    child: ListTile(
      leading: Icon(ikon),
      title: Text(judul),
      subtitle: Text(nilai),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

/// Judul bagian pengaturan.
class _Judul extends StatelessWidget {
  const _Judul(this.teks, {this.gaya});

  final String teks;
  final TextStyle? gaya;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.xs,
        AppSizes.s,
        AppSizes.xs,
        AppSizes.s,
      ),
      child: Text(teks, style: gaya),
    );
  }
}
