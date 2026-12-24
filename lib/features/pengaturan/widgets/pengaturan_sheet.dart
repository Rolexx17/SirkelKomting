import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../state/pengaturan_provider.dart';
import '../pengaturan_strings.dart';
import 'lingkaran_tema.dart';

/// 9-C27: sheet pilihan Pengaturan, setinggi isinya. Setiap perubahan langsung
/// berlaku, jadi tidak ada tombol simpan; sheetnya ditutup dengan digeser atau
/// diketuk di luarnya.
///
/// Dasar: umpan balik seketika (Nielsen 1) — hasil pilihannya terlihat di halaman
/// di balik sheet, sebelum sheetnya ditutup.
Future<void> showTemaSheet(BuildContext context) =>
    _buka(context, PengaturanStrings.tema, const _PilihanTema());

/// Gerak & animasi (9-C7) dan "Kurangi transparansi" (9-C8).
Future<void> showGerakSheet(BuildContext context) =>
    _buka(context, PengaturanStrings.gerakDanKaca, const _PilihanGerak());

/// Pengingat sesi: nyala atau mati, dan berapa menit sebelumnya.
Future<void> showPengingatSheet(BuildContext context) =>
    _buka(context, PengaturanStrings.pengingatSesi, const _PilihanPengingat());

Future<void> _buka(BuildContext context, String judul, Widget isi) =>
    showSheetPilihan<void>(
      context,
      builder: (context) => Column(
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
            child: Text(judul, style: Theme.of(context).textTheme.titleLarge),
          ),
          isi,
          const SizedBox(height: AppSizes.m),
        ],
      ),
    );

class _PilihanTema extends StatelessWidget {
  const _PilihanTema();

  @override
  // P11: Radio tema; RadioGroup (Flutter ≥ 3.35) memegang pilihannya.
  Widget build(BuildContext context) => RadioGroup<ThemeMode>(
    groupValue: context.select<PengaturanProvider, ThemeMode>(
      (p) => p.modeTema,
    ),
    onChanged: (mode) {
      if (mode == null) return;
      final pengaturan = context.read<PengaturanProvider>();
      // 9-C9: tema baru membesar dari titik yang disentuh.
      LingkaranTema.ganti(context, () => pengaturan.aturModeTema(mode));
    },
    child: Column(
      children: [
        for (final (mode, ikon) in const [
          (ThemeMode.light, Icons.light_mode_outlined),
          (ThemeMode.dark, Icons.dark_mode_outlined),
          (ThemeMode.system, Icons.brightness_auto_outlined),
        ])
          KetukMengecil(
            child: RadioListTile<ThemeMode>(
              value: mode,
              secondary: Icon(ikon),
              title: Text(PengaturanStrings.namaTema(mode)),
            ),
          ),
      ],
    ),
  );
}

class _PilihanGerak extends StatelessWidget {
  const _PilihanGerak();

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<PengaturanProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 9-C7: langsung berlaku di seluruh aplikasi (GerakAplikasi).
        RadioGroup<ModeGerak>(
          groupValue: pengaturan.modeGerak,
          onChanged: (mode) {
            if (mode != null) {
              context.read<PengaturanProvider>().aturModeGerak(mode);
            }
          },
          child: Column(
            children: [
              for (final (mode, ikon, keterangan) in const [
                (
                  ModeGerak.selaluTampil,
                  Icons.animation,
                  PengaturanStrings.gerakSelaluSub,
                ),
                (
                  ModeGerak.ikutiSistem,
                  Icons.settings_suggest_outlined,
                  PengaturanStrings.gerakSistemSub,
                ),
                (
                  ModeGerak.kurangi,
                  Icons.motion_photos_off_outlined,
                  PengaturanStrings.gerakKurangiSub,
                ),
              ])
                KetukMengecil(
                  child: RadioListTile<ModeGerak>(
                    value: mode,
                    secondary: Icon(ikon),
                    title: Text(PengaturanStrings.namaGerak(mode)),
                    subtitle: Text(keterangan),
                  ),
                ),
            ],
          ),
        ),
        Divider(
          indent: AppSizes.tepiPermukaan,
          endIndent: AppSizes.tepiPermukaan,
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        // P11: Switch bahan kaca (aksesibilitas).
        KetukMengecil(
          child: SwitchListTile(
            secondary: const Icon(Icons.blur_off),
            title: const Text(PengaturanStrings.kurangiTransparansi),
            subtitle: const Text(PengaturanStrings.kurangiTransparansiSub),
            value: pengaturan.kurangiTransparansi,
            onChanged: (v) =>
                context.read<PengaturanProvider>().aturKurangiTransparansi(v),
          ),
        ),
      ],
    );
  }
}

class _PilihanPengingat extends StatelessWidget {
  const _PilihanPengingat();

  /// Langkah Slider pengingat (menit).
  static const _langkahMenit = 5;

  /// Kepekatan teks yang nonaktif (Material 3).
  static const _alfaMati = 0.38;

  @override
  Widget build(BuildContext context) {
    final pengaturan = context.watch<PengaturanProvider>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final aktif = pengaturan.notifikasiAktif;
    final menit = pengaturan.pengingatMenit;
    const minimal = PengaturanProvider.pengingatMinimal;
    const maksimal = PengaturanProvider.pengingatMaksimal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // P11: Switch pengingat sesi.
        KetukMengecil(
          child: SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text(PengaturanStrings.ingatkanSaya),
            subtitle: const Text(PengaturanStrings.pengingatSesiSub),
            value: aktif,
            onChanged: (v) =>
                context.read<PengaturanProvider>().aturNotifikasiAktif(v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.tepiPermukaan,
            AppSizes.sm,
            AppSizes.tepiPermukaan,
            0,
          ),
          child: Text(
            PengaturanStrings.ingatkan(menit),
            style: text.bodyLarge?.copyWith(
              color: aktif
                  ? null
                  : scheme.onSurface.withValues(alpha: _alfaMati),
            ),
          ),
        ),
        // P11: Slider 5–60 menit, langkah 5, label nilai. Nonaktif (onChanged
        // null) bila pengingat dimatikan.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.s),
          child: Slider(
            value: menit.toDouble(),
            min: minimal.toDouble(),
            max: maksimal.toDouble(),
            divisions: (maksimal - minimal) ~/ _langkahMenit,
            label: PengaturanStrings.menit(menit),
            onChanged: aktif
                ? (v) => context.read<PengaturanProvider>().aturPengingatMenit(
                    v.round(),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
