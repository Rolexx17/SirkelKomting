import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/ulasan.dart';
import '../../shared/widgets/user_avatar.dart';
import 'sirkel_strings.dart';

/// Membuka sheet profil mentor (dari kartu mentor di Detail Sirkel): identitas,
/// mata kuliah terverifikasi + nilai (chip ringkas), sesi dipandu, rating, dan
/// ulasan peserta.
Future<void> showProfilMentorSheet(BuildContext context, AppUser mentor) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    builder: (_) => _ProfilMentorSheet(mentor: mentor),
  );
}

class _ProfilMentorSheet extends StatefulWidget {
  const _ProfilMentorSheet({required this.mentor});

  final AppUser mentor;

  @override
  State<_ProfilMentorSheet> createState() => _ProfilMentorSheetState();
}

class _ProfilMentorSheetState extends State<_ProfilMentorSheet> {
  /// Chip mata kuliah yang tampil sebelum "+N lainnya" diketuk.
  static const maksChipAwal = 4;

  /// true setelah chip "+N lainnya" diketuk (semua mata kuliah tampil).
  bool _semuaMataKuliah = false;

  AppUser get mentor => widget.mentor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final mataKuliah = DummyData.mataKuliahTerverifikasi(mentor.id);
    final rating = DummyData.ratingMentor(mentor.id);
    final ulasan = DummyData.ulasanMentor(mentor.id);

    // DraggableScrollableSheet: sheet bisa ditarik lebih tinggi bila ulasan banyak.
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: _tinggiAwal,
      maxChildSize: 1,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          0,
          AppSizes.pagePadding,
          AppSizes.pagePadding,
        ),
        children: [
          Center(
            child: UserAvatar(
              imagePath: mentor.avatar,
              nama: mentor.nama,
              size: AppSizes.avatarL,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            mentor.nama,
            textAlign: TextAlign.center,
            style: text.titleLarge,
          ),
          Text(
            SirkelStrings.prodiAngkatan(mentor.prodi, mentor.angkatan),
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.l),
          Row(
            children: [
              _Angka(
                nilai: '${DummyData.sesiDipandu(mentor.id)}',
                label: SirkelStrings.sesiDipandu,
              ),
              _Angka(
                nilai: rating == null
                    ? SirkelStrings.tandaKosong
                    : SirkelStrings.angkaRating(rating),
                label: SirkelStrings.rating,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.l),
          Text(SirkelStrings.mataKuliahTerverifikasi, style: text.titleMedium),
          const SizedBox(height: AppSizes.s),
          // Chip ringkas agar bagian Ulasan sudah terlihat di tinggi awal sheet.
          // Umpan balik: mengetuk "+N lainnya" memanjangkan daftar dengan halus.
          AnimatedSize(
            duration: AppMotion.durasi(context, AppMotion.sedang),
            curve: AppMotion.kurva,
            alignment: Alignment.topCenter,
            child: _chipMataKuliah(mataKuliah, scheme),
          ),
          const SizedBox(height: AppSizes.l),
          Text(SirkelStrings.ulasan, style: text.titleMedium),
          const SizedBox(height: AppSizes.s),
          if (ulasan.isEmpty)
            Text(
              SirkelStrings.belumAdaUlasan,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            for (final (i, u) in ulasan.indexed) ...[
              if (i > 0) const Divider(height: AppSizes.l),
              _ItemUlasan(ulasan: u),
            ],
        ],
      ),
    );
  }

  /// Chip "Nama MK · A". Bila lebih dari [maksChipAwal], hanya 4 pertama +
  /// chip "+N lainnya" sampai chip itu diketuk.
  Widget _chipMataKuliah(List<String> mataKuliah, ColorScheme scheme) {
    final tampil = _semuaMataKuliah
        ? mataKuliah
        : mataKuliah.take(maksChipAwal).toList();
    final sisa = mataKuliah.length - tampil.length;

    return Wrap(
      spacing: AppSizes.s,
      runSpacing: AppSizes.s,
      children: [
        for (final mk in tampil)
          Chip(
            avatar: Icon(
              Icons.verified,
              size: AppSizes.iconS,
              color: scheme.primary,
            ),
            label: Text(
              SirkelStrings.mataKuliahNilai(
                mk,
                DummyData.nilaiMataKuliah(mentor.id, mk) ??
                    SirkelStrings.tandaKosong,
              ),
            ),
          ),
        if (sisa > 0)
          ActionChip(
            label: Text(SirkelStrings.chipLainnya(sisa)),
            onPressed: () => setState(() => _semuaMataKuliah = true),
          ),
      ],
    );
  }

  static const _tinggiAwal = 0.7;
}

/// Angka besar + label kecil, dibagi rata dengan Expanded.
class _Angka extends StatelessWidget {
  const _Angka({required this.nilai, required this.label});

  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(nilai, style: text.headlineSmall),
          Text(
            label,
            style: text.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu ulasan: bintang, waktu, komentar (bila ada), dan nama penulis.
class _ItemUlasan extends StatelessWidget {
  const _ItemUlasan({required this.ulasan});

  final Ulasan ulasan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label: SirkelStrings.bintang(ulasan.bintang),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 1; i <= _maksBintang; i++)
                      Icon(
                        i <= ulasan.bintang
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: AppSizes.iconS,
                        color: scheme.tertiary,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSizes.s),
            Text(
              ulasan.waktu,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        if (ulasan.komentar.isNotEmpty) ...[
          const SizedBox(height: AppSizes.xs),
          Text(ulasan.komentar, style: text.bodyMedium),
        ],
        const SizedBox(height: AppSizes.xs),
        Text(
          ulasan.namaPenulis,
          style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  static const _maksBintang = 5;
}
