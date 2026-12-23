import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import 'alas_kaca.dart';
import 'kaca_buram.dart';
import 'kata_utuh.dart';
import 'ketuk_mengecil.dart';

/// Ubin bento angka (8-C1): label kecil (maks 2 baris agar tidak terpotong di
/// ukuran huruf HP sungguhan, 9-C5 V3; 9-E18: mengecil sedikit bila satu katanya
/// lebih lebar daripada ubin, [KataUtuh]), nilai besar ExtraBold, keterangan
/// opsional, dan [child] opsional di bawahnya (mis. bar progres). Dipakai
/// Beranda, Profil, dan sheet Materi tuntas (8.2).
///
/// Dasar: Self-Determination Theory (rasa kompeten) + show, don't tell —
/// progres nyata pengguna tampil sebagai angka besar yang langsung terbaca.
class UbinStat extends StatelessWidget {
  const UbinStat({
    super.key,
    required this.label,
    required this.nilai,
    this.keterangan,
    this.warnaLatar,
    this.warnaTeks,
    this.besar = false,
    this.rapat = false,
    this.onTap,
    this.child,
  }) : assert(nilai is String || nilai is Widget);

  final String label;

  /// Nilai utama: String (ditulis dengan gaya angka besar) atau Widget
  /// (mis. Text.rich "3 / 5").
  final Object nilai;

  /// Keterangan kecil di bawah nilai.
  final String? keterangan;

  /// Warna ubin (WarnaSirkel/colorScheme), dijadikan kaca isi berwarna; null =
  /// kaca kartu biasa.
  final Color? warnaLatar;

  /// Warna semua teks; null = onSurface. Harus berkontras ≥ 4,5 terhadap
  /// [warnaLatar] (pakai pasangan on* yang sesuai).
  final Color? warnaTeks;

  /// true = nilai displaySmall (36), false = headlineMedium (28).
  final bool besar;

  /// 9-J16: jarak kiri-kanan isinya 12, bukan 16: tiga ubin berjajar di sheet
  /// selebar HP, yang isinya lebih menjorok daripada halaman.
  final bool rapat;

  /// Ubin bisa diketuk (efek tekan + semantics tombol) bila tidak null.
  final VoidCallback? onTap;

  /// Isi tambahan di bawah keterangan.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final bahan = context.kacaIsi;
    final warna = warnaLatar;
    final latar = warna == null ? bahan.kartu : bahan.berwarna(warna);
    final teks = warnaTeks ?? scheme.onSurface;
    final gayaNilai = (besar ? text.displaySmall : text.headlineMedium)
        ?.copyWith(color: teks, fontWeight: FontWeight.w800);
    final ket = keterangan;
    final tambahan = child;

    final teksUbin = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: rapat ? AppSizes.sm : AppSizes.m,
        vertical: AppSizes.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          KataUtuh(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(
                color: teks,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          DefaultTextStyle.merge(
            style: gayaNilai,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: switch (nilai) {
              final String s => Text(s),
              final Widget w => w,
              _ => const SizedBox.shrink(),
            },
          ),
          if (ket != null) ...[
            const SizedBox(height: AppSizes.xs),
            Text(
              ket,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: teks),
            ),
          ],
          if (tambahan != null) ...[
            const SizedBox(height: AppSizes.s),
            tambahan,
          ],
        ],
      ),
    );

    // 9-E15: kaca isi; tepi cahayanya digambar bentuknya sendiri.
    final bentuk = bahan.bentuk();
    // 9-J18: bayangannya di luar potongan ubinnya.
    Widget ubin(Widget isi) => BayanganKaca(
      bentuk: bentuk,
      child: Material(
        color: latar,
        shape: bentuk,
        clipBehavior: Clip.antiAlias,
        child: isi,
      ),
    );
    // 9-E16: alasnya membelokkan latar halaman.
    Widget beralas(Widget isi) => AlasKaca(
      ragam: warna == null ? RagamKaca.kartu : RagamKaca.warna,
      warna: latar,
      bentuk: bentuk,
      bertinta: true,
      child: isi,
    );
    final ketuk = onTap;
    if (ketuk == null) {
      return ubin(beralas(teksUbin));
    }
    return Semantics(
      button: true,
      child: KetukMengecil(
        child: ubin(beralas(InkWell(onTap: ketuk, child: teksUbin))),
      ),
    );
  }
}
