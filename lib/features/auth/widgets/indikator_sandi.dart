import 'package:flutter/material.dart';

import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../auth_strings.dart';
import '../auth_validator.dart';

/// Bilah dan label kekuatan kata sandi; tidak tampil selama sandi masih kosong.
/// Dipakai di Daftar dan di sheet Ubah kata sandi (Profil).
class IndikatorSandi extends StatelessWidget {
  const IndikatorSandi({
    super.key,
    required this.sandi,
    this.tampilkanSaran = true,
  });

  final String sandi;

  /// false = kalimat saran ("Gunakan 8+ karakter…") disembunyikan, misalnya
  /// saat sheet padat di HP landscape dengan keyboard terbuka.
  final bool tampilkanSaran;

  @override
  Widget build(BuildContext context) {
    // Umpan balik: indikator muncul/hilang dengan tinggi yang berubah halus.
    return AnimatedSize(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      curve: AppMotion.kurva,
      alignment: Alignment.topCenter,
      child: sandi.isEmpty
          ? const SizedBox(width: double.infinity)
          : _isi(context),
    );
  }

  static const _tinggiBilah = 4.0;

  Widget _isi(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Satu tingkat → (porsi bilah, warna, label). Warna dari tema, bukan hex.
    final (porsi, warna, label) = switch (AuthValidator.kekuatanSandi(sandi)) {
      KekuatanSandi.lemah => (1 / 3, scheme.error, AuthStrings.sandiLemah),
      KekuatanSandi.sedang => (2 / 3, scheme.tertiary, AuthStrings.sandiSedang),
      KekuatanSandi.kuat => (1.0, scheme.primary, AuthStrings.sandiKuat),
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Umpan balik ("cangkir berubah sesuai pilihan"): panjang & warna
          // bilah mengikuti kekuatan sandi secara halus setiap kali mengetik.
          LayoutBuilder(
            builder: (context, constraints) => Container(
              height: _tinggiBilah,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(_tinggiBilah / 2),
              ),
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: AppMotion.durasi(context, AppMotion.sedang),
                curve: AppMotion.kurva,
                width: constraints.maxWidth * porsi,
                decoration: BoxDecoration(
                  color: warna,
                  borderRadius: BorderRadius.circular(_tinggiBilah / 2),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          // Umpan balik: label lemah/sedang/kuat berganti dengan fade.
          AnimatedSwitcher(
            duration: AppMotion.durasi(context, AppMotion.pendek),
            layoutBuilder: (sekarang, sebelumnya) => Stack(
              alignment: Alignment.centerLeft,
              children: [...sebelumnya, ?sekarang],
            ),
            child: Text(
              label,
              key: ValueKey(label),
              style: text.labelMedium?.copyWith(color: warna),
            ),
          ),
          if (porsi < 1 && tampilkanSaran)
            Text(
              AuthStrings.saranSandi,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
