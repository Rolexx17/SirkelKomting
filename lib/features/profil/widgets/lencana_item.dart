import 'package:flutter/material.dart';

import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../lencana_progres.dart';
import '../profil_strings.dart';

/// Satu lencana di Profil: kotak berwarna berisi ikon, dengan nama di bawahnya.
/// Lencana yang belum didapat tampil abu-abu dengan angka progres ("3/4").
class LencanaItem extends StatelessWidget {
  const LencanaItem({
    super.key,
    required this.progres,
    required this.latar,
    required this.warnaIkon,
    this.ukuranKotak = LencanaItem.ukuranBawaan,
    this.onTap,
  });

  final ProgresLencana progres;

  /// Warna dari colorScheme (misalnya tertiaryContainer), lihat [warnaKe].
  /// Hanya dipakai bila lencana sudah didapat.
  final Color latar;
  final Color warnaIkon;

  /// Sisi kotak ikon; Profil menyesuaikannya dengan lebar sel (48–72).
  final double ukuranKotak;
  final VoidCallback? onTap;

  // Ukuran kotak lencana dari spesifikasi 15 (kotak 56, sudut 18).
  static const ukuranBawaan = 56.0;
  static const _radiusKotak = 18.0;

  // Grid lencana fleksibel di Profil: satu sel ±88 px, 3–6 kolom, kotak 48–72.
  static const lebarSel = 88.0;
  static const kolomMin = 3, kolomMaks = 6;
  static const ukuranMin = 48.0, ukuranMaks = 72.0;
  static const _porsiKotak = 0.6;

  /// Jumlah kolom lencana untuk lebar isi [lebar]: lebar ÷ 88, dibatasi 3–6.
  static int kolomUntukLebar(double lebar) =>
      (lebar ~/ lebarSel).clamp(kolomMin, kolomMaks);

  /// Sisi kotak ikon untuk sel selebar [lebarSelIni]: 60% lebar sel, 48–72.
  static double ukuranUntukSel(double lebarSelIni) =>
      (lebarSelIni * _porsiKotak).clamp(ukuranMin, ukuranMaks);

  /// Pasangan (latar, ikon) untuk lencana ke-[indeks], berulang setiap 4 lencana
  /// sesuai spesifikasi 15. Dipakai di Profil dan sheet Semua lencana agar warnanya sama.
  static (Color, Color) warnaKe(ColorScheme scheme, int indeks) {
    final pilihan = [
      (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      (scheme.primaryContainer, scheme.onPrimaryContainer),
      (scheme.secondaryContainer, scheme.onSecondaryContainer),
      (scheme.surfaceContainerHighest, scheme.onSurface),
    ];
    return pilihan[indeks % pilihan.length];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final didapat = progres.didapat;

    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(AppSizes.radiusM)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KotakLencana(
              ikon: progres.lencana.ikon,
              // Belum didapat → warna netral agar beda jelas dengan yang sudah didapat.
              latar: didapat ? latar : scheme.surfaceContainerHigh,
              warnaIkon: didapat ? warnaIkon : scheme.outline,
              ukuran: ukuranKotak,
            ),
            const SizedBox(height: AppSizes.s),
            Text(
              progres.lencana.nama,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(
                color: didapat ? null : scheme.onSurfaceVariant,
              ),
            ),
            if (!didapat)
              Text(
                ProfilStrings.progres(progres.nilaiTampil, progres.target),
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kotak ikon lencana (bawaan 56 × 56, sudut 18). Dipakai di [LencanaItem] dan sheet lencana.
class KotakLencana extends StatelessWidget {
  const KotakLencana({
    super.key,
    required this.ikon,
    required this.latar,
    required this.warnaIkon,
    this.ukuran = LencanaItem.ukuranBawaan,
  });

  final IconData ikon;
  final Color latar;
  final Color warnaIkon;
  final double ukuran;

  static const _porsiIkon = 0.45;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: latar,
        borderRadius: const BorderRadius.all(
          Radius.circular(LencanaItem._radiusKotak),
        ),
      ),
      // Ikon ikut membesar bersama kotak (±45% sisi kotak).
      child: Icon(ikon, color: warnaIkon, size: ukuran * _porsiIkon),
    );
  }
}

/// Bilah progres (lencana, sertifikat) yang terisi dari 0 ke [rasio] saat
/// pertama tampil, lalu ke nilai baru bila berubah.
class BilahProgres extends StatelessWidget {
  const BilahProgres({super.key, required this.rasio});

  /// 0–1.
  final double rasio;

  @override
  Widget build(BuildContext context) {
    // Umpan balik: bilah terisi halus saat Profil/sheet lencana dibuka.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: rasio),
      duration: AppMotion.durasi(context, AppMotion.panjang),
      curve: AppMotion.kurva,
      builder: (context, v, _) => LinearProgressIndicator(value: v),
    );
  }
}
