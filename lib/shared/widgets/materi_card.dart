import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/materi.dart';
import '../../features/materi/materi_strings.dart';
import 'cover_image.dart';
import 'ikon_simpan.dart';
import 'user_avatar.dart';

/// Kartu satu materi untuk grid Ruang Materi dan Simpanan. Hierarki sama dengan
/// SirkelCard: sampul → MATA KULIAH → judul → avatar + nama pengunggah.
/// Format & jumlah halaman cukup ditampilkan di Detail Materi.
class MateriCard extends StatelessWidget {
  const MateriCard({super.key, required this.materi, this.onTap, this.heroTag});

  final Materi materi;
  final VoidCallback? onTap;

  /// Tag Hero sampul (lihat [tagSampul]); null = tanpa Hero.
  final Object? heroTag;

  /// Tag Hero unik per konteks layar (Ruang Materi, Simpanan).
  static String tagSampul(String konteks, String materiId) =>
      'materi-$konteks-$materiId';

  static const tinggiSampul = 92.0;
  static const ukuranAvatar = 20.0;

  /// Perkiraan tinggi bagian teks (padding + overline + judul 2 baris + baris pengunggah).
  /// Dipakai grid untuk menghitung tinggi sel agar kartu tidak terpotong.
  static const tinggiIsi = 124.0;

  /// Sampul kartu; bila [heroTag] ada, sampul terbang ke pratinjau Detail Materi.
  Widget _sampul() {
    final gambar = CoverImage(
      path: materi.cover,
      width: double.infinity,
      height: tinggiSampul,
      radius: 0,
    );
    final tag = heroTag;
    return tag == null ? gambar : Hero(tag: tag, child: gambar);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // P4: Card warna surfaceContainerLow, elevation 0, sudut 16 (dari cardTheme).
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // P6: Stack menumpuk penanda "tersimpan" di pojok kanan atas sampul.
            Stack(
              children: [
                _sampul(),
                // Status dibaca langsung dari DummyData, jadi selalu sama dengan Detail Materi.
                if (DummyData.materiDisimpan(materi.id))
                  Positioned(
                    top: AppSizes.s,
                    right: AppSizes.s,
                    child: Tooltip(
                      message: MateriStrings.tersimpan,
                      // P5: gaya sama seperti ModeBadge (latar surface 92%, sudut 8).
                      child: Container(
                        padding: const EdgeInsets.all(AppSizes.xs),
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(AppSizes.radiusS),
                        ),
                        // Pola ikon simpan yang sama dengan Detail Materi.
                        child: IkonSimpan(
                          disimpan: true,
                          ukuran: AppSizes.iconS,
                          warna: scheme.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.m,
                AppSizes.sm,
                AppSizes.m,
                AppSizes.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mata kuliah lebih penting daripada format, jadi tampil sebagai
                  // overline (gaya sama dengan SirkelCard). Satu baris agar tinggi
                  // kartu tetap sesuai tinggiIsi.
                  Text(
                    materi.mataKuliah.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(color: scheme.primary),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    materi.judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: AppSizes.s),
                  Row(
                    children: [
                      UserAvatar(
                        imagePath: materi.pengunggah.avatar,
                        nama: materi.pengunggah.nama,
                        size: ukuranAvatar,
                      ),
                      const SizedBox(width: AppSizes.s),
                      Expanded(
                        child: Text(
                          materi.pengunggah.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
