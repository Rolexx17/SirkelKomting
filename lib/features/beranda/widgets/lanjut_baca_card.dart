import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../data/models/materi.dart';
import '../../../shared/widgets/cover_image.dart';
import '../../../shared/widgets/kartu_kaca.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../beranda_strings.dart';

/// 9-C3 (F4): kartu ringkas "Lanjut baca" di Beranda untuk materi yang
/// terakhir dibuka dan belum selesai: sampul kecil, eyebrow mata kuliah,
/// judul satu baris, bar progres tipis, lalu "Lanjut baca". Ketuk → Pembaca
/// langsung di bagian terakhir.
///
/// Dasar: efek Zeigarnik — tugas yang belum selesai mudah dilanjutkan; jalur
/// tercepat kembali belajar, tanpa streak atau rasa bersalah.
class LanjutBacaCard extends StatelessWidget {
  const LanjutBacaCard({
    super.key,
    required this.materi,
    required this.rasio,
    this.onBuka,
  });

  final Materi materi;

  /// Progres baca 0–1 (MateriProvider.rasioBaca).
  final double rasio;

  /// Kartu diketuk; menerima context kartu ini agar halaman berikutnya bisa
  /// membesar dari letaknya. null = gambar saja (tidak bisa diketuk).
  final ValueChanged<BuildContext>? onBuka;

  /// 9-E8: gambar kartu ini saja, untuk gerak zoom ke Pembaca.
  LanjutBacaCard get gambar => LanjutBacaCard(materi: materi, rasio: rasio);

  static const _ukuranSampul = 56.0;
  static const _radiusSampul = 16.0;
  static const _tinggiBar = 4.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final persen = (rasio * 100).round();
    final buka = onBuka;
    final ketuk = buka == null ? null : () => buka(context);

    return Semantics(
      button: true,
      label: BerandaStrings.semantikLanjutBaca(
        materi.judul,
        materi.mataKuliah,
        persen,
      ),
      excludeSemantics: true,
      onTap: ketuk,
      child: KetukMengecil(
        child: KartuKaca(
          margin: EdgeInsets.zero,
          child: InkWell(
            onTap: ketuk,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: Row(
                children: [
                  CoverImage(
                    path: materi.cover,
                    width: _ukuranSampul,
                    height: _ukuranSampul,
                    radius: _radiusSampul,
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          materi.mataKuliah.toUpperCase(),
                          // 9-C5 (V3): nama & judul boleh dua baris.
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        Text(
                          materi.judul,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(_tinggiBar),
                                child: LinearProgressIndicator(
                                  value: rasio,
                                  minHeight: _tinggiBar,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.s),
                            Flexible(
                              child: Text(
                                BerandaStrings.lanjutBaca,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelLarge?.copyWith(
                                  color: scheme.primary,
                                ),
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
          ),
        ),
      ),
    );
  }
}
