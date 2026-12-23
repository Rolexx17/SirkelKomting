import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/ulasan.dart';
import '../../shared/widgets/angka_berjalan.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/sheet_form.dart';
import '../../shared/widgets/ubin_stat.dart';
import '../../shared/widgets/ukuran_halus.dart';
import '../../shared/widgets/user_avatar.dart';
import 'sirkel_strings.dart';

/// Membuka sheet profil mentor (dari kartu mentor di Detail Sirkel): identitas,
/// mata kuliah terverifikasi + nilai (chip ringkas), sesi dipandu, rating, dan
/// ulasan peserta.
///
/// 8-J3: avatar dalam cincin rating ÷ 5 (aksen) bila sudah ada ulasan, label
/// Terverifikasi aksenContainer, 3 ubin angka dari data yang sudah ada, dan
/// ulasan dalam kartu bergrup.
Future<void> showProfilMentorSheet(BuildContext context, AppUser mentor) {
  return showSheetIsi<void>(
    context,
    builder: (_) => _ProfilMentorSheet(mentor: mentor),
  );
}

/// Key avatar kepala profil mentor (8-J3, dipakai test).
const kunciAvatarMentor = ValueKey('avatar-profil-mentor');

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
    final warna = context.warna;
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
          AppSizes.tepiPermukaan,
          0,
          AppSizes.tepiPermukaan,
          AppSizes.tepiPermukaan,
        ),
        children: bertahapkanAnak([
          // Dasar: identitas dari logo + show, don't tell — cincin hanya untuk
          // progres nyata: rating ÷ 5. Belum ada ulasan → tanpa cincin (bukan
          // cincin kosong yang terkesan buruk).
          Center(
            child: UserAvatar(
              key: kunciAvatarMentor,
              imagePath: mentor.avatar,
              nama: mentor.nama,
              size: rating == null ? AppSizes.avatarL : _ukuranAvatarCincin,
              cincin: rating == null
                  ? null
                  : CincinAvatar(
                      nilai: rating / _ratingMaks,
                      tebal: _tebalCincin,
                      jarak: _jarakCincin,
                      warna: warna.aksen,
                      warnaLatar: scheme.surfaceContainerHigh,
                      semanticsLabel: SirkelStrings.semantikRating(
                        SirkelStrings.angkaRating(rating),
                      ),
                    ),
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
          const SizedBox(height: AppSizes.s),
          // Rating + label Terverifikasi (pil aksenContainer, sama dengan
          // kartu mentor Detail Sirkel).
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSizes.s,
            runSpacing: AppSizes.xs,
            children: [
              if (rating != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: AppSizes.l,
                      color: scheme.tertiary,
                    ),
                    const SizedBox(width: AppSizes.xs),
                    Text(
                      SirkelStrings.angkaRating(rating),
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              if (mataKuliah.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.s,
                    vertical: AppSizes.xs,
                  ),
                  decoration: ShapeDecoration(
                    color: warna.aksenContainer,
                    shape: const StadiumBorder(),
                  ),
                  child: LabelStatus(
                    JenisStatus.terverifikasi,
                    warna: warna.onAksenContainer,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.l),
          // 8-J3: 3 ubin angka dari data yang sudah ada (Dasar: Self-
          // Determination Theory — kompetensi mentor terlihat dari angka nyata).
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: UbinStat(
                    rapat: true,
                    label: SirkelStrings.sesiDipandu,
                    nilai: AngkaBerjalan(DummyData.sesiDipandu(mentor.id)),
                    warnaLatar: scheme.primaryContainer,
                    warnaTeks: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: UbinStat(
                    rapat: true,
                    label: SirkelStrings.jamMembimbing,
                    nilai: AngkaBerjalan(DummyData.jamMembimbing(mentor.id)),
                    warnaLatar: warna.aksenContainer,
                    warnaTeks: warna.onAksenContainer,
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: UbinStat(
                    rapat: true,
                    label: SirkelStrings.ulasan,
                    nilai: AngkaBerjalan(ulasan.length),
                    warnaLatar: warna.lembutContainer,
                    warnaTeks: warna.onLembutContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.l),
          Text(SirkelStrings.mataKuliahTerverifikasi, style: text.titleMedium),
          const SizedBox(height: AppSizes.s),
          // Chip ringkas agar bagian Ulasan sudah terlihat di tinggi awal sheet.
          // Umpan balik: mengetuk "+N lainnya" memanjangkan daftar dengan halus.
          UkuranHalus(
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
            // 8-J3: ulasan dalam kartu bergrup dengan pemisah.
            KartuKaca(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, u) in ulasan.indexed) ...[
                      if (i > 0)
                        Divider(
                          height: AppSizes.l,
                          color: scheme.surfaceContainerHigh,
                        ),
                      _ItemUlasan(ulasan: u),
                    ],
                  ],
                ),
              ),
            ),
        ]),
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
          KetukMengecil(
            child: ActionChip(
              label: Text(SirkelStrings.chipLainnya(sisa)),
              onPressed: () => setState(() => _semuaMataKuliah = true),
            ),
          ),
      ],
    );
  }

  static const _tinggiAwal = 0.7;
  static const _ratingMaks = 5;

  /// Avatar 96 di dalam cincin rating (tebal 5, jarak 3).
  static const _tebalCincin = 5.0;
  static const _jarakCincin = 3.0;
  static const _ukuranAvatarCincin =
      AppSizes.avatarL + (_tebalCincin + _jarakCincin) * 2;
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
