import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/bahan_isi.dart';
import '../../../core/theme/warna_sirkel.dart';
import '../../../shared/widgets/cincin_progres.dart';
import '../../../shared/widgets/kartu_kaca.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../beranda_strings.dart';

/// 9-C2 (U1): pengisi slot kartu sorotan Beranda saat belum ada sesi
/// mendatang. Bergaya sama dengan HariIniCard (latar `sorotan`, sudut 28):
/// judul santai, satu kalimat ajakan, cincin kosong, dan tombol kontras
/// "Cari sirkel".
///
/// Dasar: goal-gradient & show don't tell — cincin yang masih kosong
/// menunjukkan tempat sesi pertamamu nanti; tanpa jalan buntu, aksi
/// berikutnya langsung tersedia.
class AjakanSesiCard extends StatelessWidget {
  const AjakanSesiCard({super.key, required this.onCariSirkel});

  /// Dipanggil tombol "Cari sirkel" (Beranda membuka tab Jelajah).
  final VoidCallback onCariSirkel;

  /// Cincin kosong sedikit lebih kecil dari cincin hitung mundur (76).
  static const _ukuranCincin = 64.0;
  static const _tebalCincin = 6.0;

  /// Opasitas teks sekunder & lingkaran latar cincin di atas sorotan
  /// (sama dengan HariIniCard).
  static const _opasitasLembut = 0.92;
  static const _opasitasLatarCincin = 0.24;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final bahan = context.kacaIsi;
    final text = Theme.of(context).textTheme;
    final teks = warna.onSorotan;

    // P5: Container berhias (WadahKaca berwarna sorotan, sudut 28), sama dengan
    // kartu sesi.
    return WadahKaca(
      ragam: RagamKaca.utama,
      warna: bahan.pekat(warna.sorotan),
      bentuk: bahan.bentukUtama(AppSizes.radiusSorotan),
      padding: const EdgeInsets.all(AppSizes.l),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  BerandaStrings.ajakanSesiJudul,
                  style: text.titleLarge?.copyWith(
                    color: teks,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  BerandaStrings.ajakanSesiPesan,
                  style: text.bodyMedium?.copyWith(
                    color: teks.withValues(alpha: _opasitasLembut),
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                // Warna dibalik (onSorotan) agar kontras, sama dengan tombol
                // aksi sesi di HariIniCard.
                KetukMengecil(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: warna.onSorotan,
                      foregroundColor: warna.sorotan,
                    ),
                    onPressed: onCariSirkel,
                    icon: const Icon(Icons.search),
                    label: const Text(BerandaStrings.cariSirkel),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          CincinProgres(
            nilai: 0,
            ukuran: _ukuranCincin,
            tebal: _tebalCincin,
            warna: warna.aksen,
            warnaLatar: teks.withValues(alpha: _opasitasLatarCincin),
            semanticsLabel: BerandaStrings.semantikJadwalKosong,
            child: Icon(Icons.event_available_outlined, color: teks),
          ),
        ],
      ),
    );
  }
}
