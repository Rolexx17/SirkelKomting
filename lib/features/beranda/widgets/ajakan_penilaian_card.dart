import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/bahan_isi.dart';
import '../../../data/models/sesi.dart';
import '../../../data/models/sirkel.dart';
import '../../../shared/widgets/kartu_kaca.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../sirkel_saya/jadwal_util.dart';
import '../../sirkel_saya/sirkel_saya_strings.dart';

/// 9-C2 (U2): kartu kecil di bawah bento Beranda untuk sesi selesai terbaru
/// yang belum dinilai: `Bagaimana sesi <mata kuliah> <kapan>?` + 5 bintang
/// yang bisa langsung diketuk (membuka sheet penilaian dengan bintang itu).
///
/// Dasar: peak–end rule — penilaian diminta dekat dengan akhir sesi, dalam
/// satu ketukan; tanpa dark pattern — boleh diabaikan, tidak memblokir apa pun.
class AjakanPenilaianCard extends StatelessWidget {
  const AjakanPenilaianCard({
    super.key,
    required this.sirkel,
    required this.sesi,
    required this.sekarang,
    required this.onPilihBintang,
  });

  final Sirkel sirkel;
  final Sesi sesi;

  /// Waktu acuan teks `hari ini/kemarin/<hari> lalu`.
  final DateTime sekarang;

  /// Dipanggil dengan bintang 1–5 yang diketuk.
  final ValueChanged<int> onPilihBintang;

  static const _jumlahBintang = 5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warnaTeks = scheme.onTertiaryContainer;

    // Warna sama dengan kartu penilaian di Sirkel saya (tertiaryContainer).
    return KartuKaca(
      margin: EdgeInsets.zero,
      ragam: RagamKaca.warna,
      color: context.kacaIsi.berwarna(scheme.tertiaryContainer),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.m,
          AppSizes.m,
          AppSizes.m,
          AppSizes.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              SirkelSayaStrings.tanyaPenilaian(
                sirkel.mataKuliah,
                kapanSesiLalu(sesi.waktu, sekarang),
              ),
              style: text.titleSmall?.copyWith(
                color: warnaTeks,
                fontWeight: FontWeight.w700,
              ),
            ),
            // Lima bintang kosong; tooltip = "N dari 5 bintang".
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= _jumlahBintang; i++)
                  KetukMengecil(
                    child: IconButton(
                      tooltip: SirkelSayaStrings.labelBintang(i),
                      color: warnaTeks,
                      onPressed: () => onPilihBintang(i),
                      icon: const Icon(Icons.star_outline_rounded),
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
