import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../state/pengaturan_provider.dart';
import 'pengaturan_strings.dart';

/// Layar Pengaturan: tema (Radio) dan pengingat sesi (Switch + Slider).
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
    final judulBagian = text.titleSmall?.copyWith(
      color: scheme.primary,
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
      appBar: AppBar(title: const Text(PengaturanStrings.judul)),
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
                _Judul(PengaturanStrings.tampilan, gaya: judulBagian),
                // 8-C3: setiap bagian dalam kartu bergrup (sudut 24) dengan
                // pemisah warna permukaan.
                Card(
                  // P11: Radio tema; RadioGroup (Flutter ≥ 3.35) memegang pilihan.
                  child: RadioGroup<ThemeMode>(
                    groupValue: pengaturan.modeTema,
                    onChanged: (mode) {
                      if (mode != null) {
                        context.read<PengaturanProvider>().aturModeTema(mode);
                      }
                    },
                    child: Column(
                      children: [
                        const RadioListTile<ThemeMode>(
                          value: ThemeMode.light,
                          secondary: Icon(Icons.light_mode_outlined),
                          title: Text(PengaturanStrings.terang),
                        ),
                        pemisah,
                        const RadioListTile<ThemeMode>(
                          value: ThemeMode.dark,
                          secondary: Icon(Icons.dark_mode_outlined),
                          title: Text(PengaturanStrings.gelap),
                        ),
                        pemisah,
                        const RadioListTile<ThemeMode>(
                          value: ThemeMode.system,
                          secondary: Icon(Icons.brightness_auto_outlined),
                          title: Text(PengaturanStrings.ikutiSistem),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                _Judul(PengaturanStrings.notifikasi, gaya: judulBagian),
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // P11: Switch pengingat sesi.
                      SwitchListTile(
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
          ),
        ),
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
