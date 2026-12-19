import 'package:flutter/material.dart';

import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/warna_sirkel.dart';
import '../../../shared/widgets/cincin_progres.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../lencana_progres.dart';
import '../profil_strings.dart';

/// Satu lencana di Profil: lingkaran berwarna berisi ikon, dengan nama di
/// bawahnya. 8-R2: lencana yang belum didapat tampil sebagai cincin progres
/// ungu (lembut) berisi angka "nilai/target" (goal-gradient).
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

  /// Warna latar lingkaran lencana didapat, lihat [warnaKe].
  /// Hanya dipakai bila lencana sudah didapat.
  final Color latar;
  final Color warnaIkon;

  /// Sisi kotak ikon; Profil menyesuaikannya dengan lebar sel (48–72).
  final double ukuranKotak;
  final VoidCallback? onTap;

  // Ukuran lencana dari spesifikasi 15 (56); 8-R2: bentuk lingkaran.
  static const ukuranBawaan = 56.0;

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

  /// Pasangan (latar, ikon) untuk lencana ke-[indeks]. 8-R2: bergiliran
  /// tiga warna logo Sirkel (indigo · kuning · ungu muda, versi container).
  /// Dipakai di Profil dan sheet Semua lencana agar warnanya sama.
  static (Color, Color) warnaKe(BuildContext context, int indeks) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final pilihan = [
      (scheme.primaryContainer, scheme.onPrimaryContainer),
      (warna.aksenContainer, warna.onAksenContainer),
      (warna.lembutContainer, warna.onLembutContainer),
    ];
    return pilihan[indeks % pilihan.length];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final didapat = progres.didapat;

    // 8-R4: lencana bisa diketuk (membuka detail) → efek tekan seperti kartu
    // lain. KetukMengecil memakai Listener, jadi onTap InkWell tetap jalan.
    return KetukMengecil(
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppSizes.radiusM)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Belum didapat → cincin progres berisi "nilai/target".
              KotakLencana(
                progres: progres,
                latar: latar,
                warnaIkon: warnaIkon,
                ukuran: ukuranKotak,
                angka: true,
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
            ],
          ),
        ),
      ),
    );
  }
}

/// Lencana bulat (bawaan 56). Didapat = lingkaran [latar] berisi ikon;
/// belum didapat = CincinProgres warna lembut (ungu logo) yang terisi sesuai
/// progres, berisi angka "nilai/target" ([angka] true) atau ikon lencana.
/// Dipakai di [LencanaItem] dan sheet lencana.
///
/// Dasar: goal-gradient — lencana yang belum didapat menunjukkan seberapa
/// dekat targetnya, bukan sekadar abu-abu.
class KotakLencana extends StatelessWidget {
  const KotakLencana({
    super.key,
    required this.progres,
    required this.latar,
    required this.warnaIkon,
    this.ukuran = LencanaItem.ukuranBawaan,
    this.angka = false,
  });

  final ProgresLencana progres;
  final Color latar;
  final Color warnaIkon;
  final double ukuran;

  /// true = angka "nilai/target" di tengah cincin (lencana belum didapat).
  final bool angka;

  static const _porsiIkon = 0.45;
  static const _porsiTebal = 0.08;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    if (progres.didapat) {
      return Container(
        width: ukuran,
        height: ukuran,
        decoration: BoxDecoration(color: latar, shape: BoxShape.circle),
        // Ikon ikut membesar bersama lingkaran (±45% diameter).
        child: Icon(
          progres.lencana.ikon,
          color: warnaIkon,
          size: ukuran * _porsiIkon,
        ),
      );
    }
    final tebal = ukuran * _porsiTebal;
    return CincinProgres(
      nilai: progres.rasio,
      ukuran: ukuran,
      tebal: tebal,
      warna: warna.lembut,
      warnaLatar: warna.lembutContainer,
      semanticsLabel: ProfilStrings.semantikProgresLencana(
        progres.lencana.nama,
        progres.nilaiTampil,
        progres.target,
      ),
      child: Padding(
        padding: EdgeInsets.all(tebal),
        child: angka
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  ProfilStrings.progres(progres.nilaiTampil, progres.target),
                  style: text.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
              )
            : Icon(
                progres.lencana.ikon,
                color: scheme.onSurfaceVariant,
                size: ukuran * _porsiIkon,
              ),
      ),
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
