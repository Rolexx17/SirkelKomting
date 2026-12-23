import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../state/pengaturan_provider.dart';
import '../maskot/kenalan_sheet.dart';
import 'pengaturan_strings.dart';
import 'widgets/lingkaran_tema.dart';

/// Layar Pengaturan: tema (Radio) + info singkat (Switch, 9-C11) & maskot
/// (Switch, 9-R14), gerak & animasi (Radio, 9-C7) + kurangi transparansi
/// (Switch, 9-C8), dan pengingat sesi (Switch + Slider).
/// Nilai dibaca & disimpan di PengaturanProvider, jadi langsung berlaku di
/// seluruh aplikasi (tema MaterialApp, pengingat di Notifikasi).
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  /// Langkah Slider pengingat (menit).
  static const _langkahMenit = 5;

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
    final aktif = pengaturan.notifikasiAktif;
    final menit = pengaturan.pengingatMenit;

    return Scaffold(
      // 9-C6: judul besar gaya iOS; isi masuk bertahap di bawahnya.
      body: CustomScrollView(
        slivers: [
          const SliverJudulBesar(judul: PengaturanStrings.judul),
          SliverIsiHalaman(
            children: [
              _Judul(PengaturanStrings.tampilan, gaya: judulBagian),
              // 8-C3: setiap bagian dalam kartu bergrup (sudut 24) dengan
              // pemisah warna permukaan.
              KartuKaca(
                // P11: Radio tema; RadioGroup (Flutter ≥ 3.35) memegang pilihan.
                child: RadioGroup<ThemeMode>(
                  groupValue: pengaturan.modeTema,
                  onChanged: (mode) {
                    if (mode == null) return;
                    final pengaturan = context.read<PengaturanProvider>();
                    // 9-C9: tema baru membesar dari titik yang disentuh.
                    LingkaranTema.ganti(
                      context,
                      () => pengaturan.aturModeTema(mode),
                    );
                  },
                  child: Column(
                    children: [
                      const KetukMengecil(
                        child: RadioListTile<ThemeMode>(
                          value: ThemeMode.light,
                          secondary: Icon(Icons.light_mode_outlined),
                          title: Text(PengaturanStrings.terang),
                        ),
                      ),
                      pemisah,
                      const KetukMengecil(
                        child: RadioListTile<ThemeMode>(
                          value: ThemeMode.dark,
                          secondary: Icon(Icons.dark_mode_outlined),
                          title: Text(PengaturanStrings.gelap),
                        ),
                      ),
                      pemisah,
                      const KetukMengecil(
                        child: RadioListTile<ThemeMode>(
                          value: ThemeMode.system,
                          secondary: Icon(Icons.brightness_auto_outlined),
                          title: Text(PengaturanStrings.ikutiSistem),
                        ),
                      ),
                      pemisah,
                      // P11: Switch info singkat di atas kapsul tab.
                      KetukMengecil(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.short_text),
                          title: const Text(PengaturanStrings.infoSingkat),
                          subtitle: const Text(
                            PengaturanStrings.infoSingkatSub,
                          ),
                          value: pengaturan.infoSingkat,
                          onChanged: (v) => context
                              .read<PengaturanProvider>()
                              .aturInfoSingkat(v),
                        ),
                      ),
                      pemisah,
                      // P11: Switch maskot (9-R14).
                      KetukMengecil(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.face_outlined),
                          title: const Text(PengaturanStrings.maskot),
                          subtitle: const Text(PengaturanStrings.maskotSub),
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
                          subtitle: const Text(
                            PengaturanStrings.sapaanMaskotSub,
                          ),
                          value: pengaturan.maskot && pengaturan.sapaanMaskot,
                          onChanged: pengaturan.maskot
                              ? (v) => context
                                    .read<PengaturanProvider>()
                                    .aturSapaanMaskot(v)
                              : null,
                        ),
                      ),
                      pemisah,
                      // 9-C23: tetap ada selama maskotnya dimatikan.
                      const BarisKenalanMaskot(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.m),
              _Judul(PengaturanStrings.gerak, gaya: judulBagian),
              KartuKaca(
                // 9-C7: langsung berlaku di seluruh aplikasi (GerakAplikasi).
                child: RadioGroup<ModeGerak>(
                  groupValue: pengaturan.modeGerak,
                  onChanged: (mode) {
                    if (mode != null) {
                      context.read<PengaturanProvider>().aturModeGerak(mode);
                    }
                  },
                  child: Column(
                    children: [
                      const KetukMengecil(
                        child: RadioListTile<ModeGerak>(
                          value: ModeGerak.selaluTampil,
                          secondary: Icon(Icons.animation),
                          title: Text(PengaturanStrings.gerakSelalu),
                          subtitle: Text(PengaturanStrings.gerakSelaluSub),
                        ),
                      ),
                      pemisah,
                      const KetukMengecil(
                        child: RadioListTile<ModeGerak>(
                          value: ModeGerak.ikutiSistem,
                          secondary: Icon(Icons.settings_suggest_outlined),
                          title: Text(PengaturanStrings.gerakSistem),
                          subtitle: Text(PengaturanStrings.gerakSistemSub),
                        ),
                      ),
                      pemisah,
                      const KetukMengecil(
                        child: RadioListTile<ModeGerak>(
                          value: ModeGerak.kurangi,
                          secondary: Icon(Icons.motion_photos_off_outlined),
                          title: Text(PengaturanStrings.gerakKurangi),
                          subtitle: Text(PengaturanStrings.gerakKurangiSub),
                        ),
                      ),
                      pemisah,
                      // P11: Switch bahan kaca (aksesibilitas).
                      KetukMengecil(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.blur_off),
                          title: const Text(
                            PengaturanStrings.kurangiTransparansi,
                          ),
                          subtitle: const Text(
                            PengaturanStrings.kurangiTransparansiSub,
                          ),
                          value: pengaturan.kurangiTransparansi,
                          onChanged: (v) => context
                              .read<PengaturanProvider>()
                              .aturKurangiTransparansi(v),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.m),
              _Judul(PengaturanStrings.notifikasi, gaya: judulBagian),
              KartuKaca(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // P11: Switch pengingat sesi.
                    KetukMengecil(
                      child: SwitchListTile(
                        secondary: const Icon(
                          Icons.notifications_active_outlined,
                        ),
                        title: const Text(PengaturanStrings.pengingatSesi),
                        subtitle: const Text(
                          PengaturanStrings.pengingatSesiSub,
                        ),
                        value: aktif,
                        onChanged: (v) => context
                            .read<PengaturanProvider>()
                            .aturNotifikasiAktif(v),
                      ),
                    ),
                    pemisah,
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.m,
                        AppSizes.sm,
                        AppSizes.m,
                        0,
                      ),
                      child: Text(
                        PengaturanStrings.ingatkan(menit),
                        style: text.bodyLarge?.copyWith(
                          color: aktif
                              ? null
                              : scheme.onSurface.withValues(alpha: 0.38),
                        ),
                      ),
                    ),
                    // P11: Slider 5–60 menit, langkah 5, label nilai.
                    // Nonaktif (onChanged null) bila pengingat dimatikan.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.s,
                        0,
                        AppSizes.s,
                        AppSizes.s,
                      ),
                      child: Slider(
                        value: menit.toDouble(),
                        min: PengaturanProvider.pengingatMinimal.toDouble(),
                        max: PengaturanProvider.pengingatMaksimal.toDouble(),
                        divisions:
                            (PengaturanProvider.pengingatMaksimal -
                                PengaturanProvider.pengingatMinimal) ~/
                            _langkahMenit,
                        label: PengaturanStrings.menit(menit),
                        onChanged: aktif
                            ? (v) => context
                                  .read<PengaturanProvider>()
                                  .aturPengingatMenit(v.round())
                            : null,
                      ),
                    ),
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
