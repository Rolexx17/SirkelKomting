import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/models/sirkel.dart';
import '../../features/sirkel/sirkel_strings.dart';

/// Label kecil mode belajar (ikon + "Online"/"Offline") di atas sampul atau di Detail.
///
/// 8-J2: versi berlatar berbentuk pil (StadiumBorder) dan bisa memuat
/// [lokasi] singkat di belakang mode, misalnya "Online · Google Meet".
class ModeBadge extends StatelessWidget {
  const ModeBadge({
    super.key,
    required this.mode,
    this.polos = false,
    this.lokasi,
  });

  final ModeBelajar mode;

  /// true = tanpa latar & padding (baris info Detail Sirkel), supaya rata kiri
  /// dengan judul dan sewarna teks level di sampingnya.
  final bool polos;

  /// Lokasi singkat setelah mode (hanya versi berlatar); null = mode saja.
  /// Terpotong elipsis bila ruangnya sempit.
  final String? lokasi;

  /// Opasitas latar pil di atas sampul: sampul masih sedikit terlihat, teks
  /// tetap terbaca.
  static const _opasitasLatar = 0.92;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final online = mode == ModeBelajar.online;
    final warna = polos ? scheme.onSurfaceVariant : scheme.onSurface;
    final gaya =
        (polos
                ? Theme.of(context).textTheme.labelLarge
                : Theme.of(context).textTheme.labelMedium)
            ?.copyWith(color: warna);
    final tempat = polos ? null : lokasi;
    final namaMode = online ? SirkelStrings.online : SirkelStrings.offline;
    final teks = Text(
      tempat == null ? namaMode : SirkelStrings.modeLokasi(namaMode, tempat),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: gaya,
    );
    final isi = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          online ? Icons.videocam : Icons.place,
          size: AppSizes.iconS,
          color: warna,
        ),
        const SizedBox(width: AppSizes.xs),
        // Versi berlatar (sampul SirkelCard, induk berlebar terbatas): teks
        // Flexible sehingga terpotong elipsis bila sempit (8.2b). Versi polos
        // (baris info Detail) selebar isinya, aman di Row mana pun.
        if (polos) teks else Flexible(child: teks),
      ],
    );
    if (polos) return isi;

    // P5: Container berhias berbentuk pil dengan latar surface transparan.
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s,
        vertical: AppSizes.xs,
      ),
      decoration: ShapeDecoration(
        color: scheme.surface.withValues(alpha: _opasitasLatar),
        shape: const StadiumBorder(),
      ),
      child: isi,
    );
  }
}
