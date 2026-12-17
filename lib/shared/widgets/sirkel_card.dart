import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../features/sirkel/sirkel_strings.dart';
import '../../features/sirkel/sirkel_waktu.dart';
import '../../state/sirkel_provider.dart';
import 'avatar_stack.dart';
import 'cover_image.dart';
import 'ikon_simpan.dart';
import 'mode_badge.dart';
import 'user_avatar.dart';

/// Kartu ringkasan satu sirkel. Dipakai di Beranda, Jelajah, Sirkel Saya, dan Simpanan.
class SirkelCard extends StatelessWidget {
  const SirkelCard({
    super.key,
    required this.sirkel,
    this.onTap,
    this.compact = false,
    this.heroTag,
    this.penandaSampul,
    this.labelJadwal,
    this.labelPeran,
  });

  final Sirkel sirkel;
  final VoidCallback? onTap;

  /// true = sampul lebih pendek (96 px), dipakai di grid layar lebar.
  final bool compact;

  /// Tag Hero sampul (lihat [tagSampul]); null = tanpa Hero (misalnya pratinjau).
  final Object? heroTag;

  /// Teks di sampul netral bila `sirkel.cover` masih kosong (pratinjau Buat
  /// Sirkel sebelum sampul/mata kuliah dipilih).
  final String? penandaSampul;

  /// Pengganti teks tanggal & jam (pratinjau Buat Sirkel sebelum tanggal/jam
  /// dipilih); null = tanggal sesi sirkel, misalnya "Kam, 24 Des · 19.00".
  final String? labelJadwal;

  /// Label peran di samping ModeBadge, misalnya "Kamu mentor" (Sirkel Saya);
  /// null = tanpa label.
  final String? labelPeran;

  /// Tag Hero unik per konteks layar, supaya sirkel yang sama di dua bagian
  /// (misalnya Beranda dan Jelajah dalam satu shell) tidak bentrok.
  static String tagSampul(String konteks, String sirkelId) =>
      'sampul-$konteks-$sirkelId';

  /// Banyak avatar anggota yang ditampilkan; sisanya ditulis "+N".
  static const _maksAvatar = 3;

  /// Porsi lebar maksimum kelompok [anggota + sisa kursi] di baris bawah, agar
  /// teks jadwal di kirinya tetap terbaca di kartu sempit (grid 3 kolom, 320 px).
  static const _porsiKanan = 0.6;

  /// Sampul kartu. Umpan balik: cross-fade saat sampul diganti (pratinjau Buat
  /// Sirkel). Bila [SirkelCard.heroTag] ada, sampul terbang ke header Detail.
  Widget _sampul(BuildContext context) {
    final tinggi = compact ? AppSizes.coverCardCompact : AppSizes.coverCard;
    final gambar = AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      child: sirkel.cover.isEmpty
          ? _SampulNetral(
              key: const ValueKey('sampul-netral'),
              tinggi: tinggi,
              teks: penandaSampul,
            )
          : CoverImage(
              key: ValueKey(sirkel.cover),
              path: sirkel.cover,
              width: double.infinity,
              height: tinggi,
              radius: 0,
            ),
    );
    final tag = heroTag;
    return tag == null ? gambar : Hero(tag: tag, child: gambar);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Label status seragam: sesi selesai → "Selesai" (onSurfaceVariant), sedang
    // berjalan → "Sedang berlangsung" (tertiary), selain itu kursi: "Penuh" /
    // sisa ≤ 2 berwarna error, sisa lainnya onSurface.
    final tahap = labelJadwal == null
        ? tahapSesi(sirkel, DateTime.now())
        : TahapSesi.mendatang;
    final kursiSedikit = sirkel.sisaKursi <= 2;
    final (teksKursi, warnaKursi) = switch (tahap) {
      TahapSesi.selesai => (SirkelStrings.selesai, warnaTahap(scheme, tahap)),
      TahapSesi.berlangsung => (
        SirkelStrings.sedangBerlangsung,
        warnaTahap(scheme, tahap),
      ),
      TahapSesi.mendatang => (
        sirkel.penuh
            ? SirkelStrings.penuh
            : SirkelStrings.sisaKursi(sirkel.sisaKursi),
        kursiSedikit ? scheme.error : scheme.onSurface,
      ),
    };
    final fotoAnggota = sirkel.anggota
        .take(_maksAvatar)
        .map((a) => a.avatar)
        .toList();

    // InkWell di dalam Card: efek ripple tergambar di permukaan Card dan ikut
    // terpotong sudut 16 karena Card memakai clipBehavior antiAlias (tema).
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // P6: Stack menumpuk ModeBadge di kiri atas dan penanda simpan
            // di kanan atas sampul.
            Stack(
              children: [
                _sampul(context),
                Positioned(
                  left: AppSizes.sm,
                  top: AppSizes.sm,
                  child: Row(
                    children: [
                      // Umpan balik: badge berganti saat mode diganti (pratinjau Buat Sirkel).
                      AnimatedSwitcher(
                        duration: AppMotion.durasi(context, AppMotion.pendek),
                        child: ModeBadge(
                          key: ValueKey(sirkel.mode),
                          mode: sirkel.mode,
                        ),
                      ),
                      if (labelPeran case final peran?) ...[
                        const SizedBox(width: AppSizes.xs),
                        _LabelPeran(teks: peran),
                      ],
                    ],
                  ),
                ),
                // Status simpan dibaca dari SirkelProvider, jadi sama di semua layar.
                if (context.select<SirkelProvider, bool>(
                  (p) => p.disimpan(sirkel.id),
                ))
                  const Positioned(
                    right: AppSizes.sm,
                    top: AppSizes.sm,
                    child: _TandaSimpan(),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.m,
                AppSizes.sm,
                AppSizes.m,
                AppSizes.m,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sirkel.mataKuliah.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(color: scheme.primary),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    sirkel.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: AppSizes.s),
                  Row(
                    children: [
                      UserAvatar(
                        imagePath: sirkel.mentor.avatar,
                        nama: sirkel.mentor.nama,
                        size: AppSizes.avatarS,
                      ),
                      const SizedBox(width: AppSizes.s),
                      // Hierarki baku: cukup avatar + nama mentor, tanpa kata "Mentor".
                      Expanded(
                        child: Text(
                          sirkel.mentor.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.s),
                  // P7: LayoutBuilder membaca lebar kartu. Kelompok anggota + sisa
                  // kursi dibatasi 60% lebar dan mengecil (FittedBox) bila kurang,
                  // sehingga baris ini tidak overflow di kartu sempit.
                  LayoutBuilder(
                    builder: (context, constraints) => Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: AppSizes.iconS,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSizes.xs),
                        Expanded(
                          child: Text(
                            labelJadwal ??
                                formatTanggalJamSingkat(sirkel.waktuMulai),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium,
                          ),
                        ),
                        const SizedBox(width: AppSizes.s),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * _porsiKanan,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Maksimal 3 foto + "+N", jadi jumlah foto tidak
                                // terbaca sebagai jumlah kursi.
                                AvatarStack(
                                  images: fotoAnggota,
                                  size: AppSizes.avatarS,
                                  extra:
                                      sirkel.anggota.length -
                                      fotoAnggota.length,
                                ),
                                const SizedBox(width: AppSizes.s),
                                Text(
                                  teksKursi,
                                  style: text.labelMedium?.copyWith(
                                    color: warnaKursi,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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

/// Sampul netral (belum ada gambar): latar surfaceContainerHighest + ikon
/// gambar + teks penanda, agar tidak terkesan sudah memilih mata kuliah tertentu.
class _SampulNetral extends StatelessWidget {
  const _SampulNetral({super.key, required this.tinggi, this.teks});

  final double tinggi;
  final String? teks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final penanda = teks;
    return Container(
      width: double.infinity,
      height: tinggi,
      color: scheme.surfaceContainerHighest,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            color: scheme.onSurfaceVariant,
          ),
          if (penanda != null) ...[
            const SizedBox(height: AppSizes.xs),
            Text(
              penanda,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// Ikon bookmark kecil bergaya sama dengan ModeBadge (latar surface 92%, sudut 8).
class _TandaSimpan extends StatelessWidget {
  const _TandaSimpan();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // P5: Container berhias sama seperti ModeBadge agar serasi.
    return Container(
      padding: const EdgeInsets.all(AppSizes.xs),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      // Pola ikon simpan yang sama dengan Detail Sirkel/Materi.
      child: IkonSimpan(
        disimpan: true,
        ukuran: AppSizes.iconS,
        warna: scheme.primary,
        labelSemantik: SirkelStrings.tandaDisimpan,
      ),
    );
  }
}

/// Label peran kecil di atas sampul (latar primaryContainer, sudut 8).
class _LabelPeran extends StatelessWidget {
  const _LabelPeran({required this.teks});

  final String teks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Text(
        teks,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: scheme.onPrimaryContainer),
      ),
    );
  }
}
