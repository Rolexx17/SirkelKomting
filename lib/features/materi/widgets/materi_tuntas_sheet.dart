import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/warna_sirkel.dart';
import '../../../core/utils/suara.dart';
import '../../../data/models/materi.dart';
import '../../../shared/widgets/angka_berjalan.dart';
import '../../../shared/widgets/cincin_progres.dart';
import '../../../shared/widgets/kendali_maskot.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/konfeti.dart';
import '../../../shared/widgets/reaksi_maskot.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/ubin_stat.dart';
import '../../../state/materi_provider.dart';
import '../materi_strings.dart';

/// Pilihan di sheet Materi tuntas. null (sheet digeser tutup atau "Kembali ke
/// materi") = kembali ke Detail Materi.
enum PilihanMateriTuntas { cariSirkel }

/// 8-E2: membuka sheet perayaan "Materi tuntas!" di atas Pembaca setelah
/// "Selesai" di bagian terakhir. [adaSirkel] = mata kuliah [materi] punya
/// sirkel mendatang (tombol `Cari sirkel <mata kuliah>`); bila tidak, tombol
/// menjadi "Jelajahi sirkel" tanpa filter.
Future<PilihanMateriTuntas?> showMateriTuntasSheet(
  BuildContext context, {
  required Materi materi,
  required bool adaSirkel,
}) {
  // 9-E2: getar sekali saat sheet perayaan tampil (peak–end rule).
  AppHaptik.berhasil();
  Suara.putar(NadaSuara.berhasil);
  // 9-R16: maskotnya bangga, terlihat bila sheetnya segera ditutup.
  KendaliMaskot.bersama.reaksi(ReaksiMaskot.bangga);
  return showSheetPilihan<PilihanMateriTuntas>(
    context,
    builder: (_) => MateriTuntasSheet(materi: materi, adaSirkel: adaSirkel),
  );
}

/// Isi sheet Materi tuntas: konfeti + cincin penuh bercentang, judul,
/// ajakan belajar bareng, 3 ubin angka, lalu aksi lanjutan.
///
/// Dasar: peak–end rule — tuntas membaca materi adalah salah satu dari dua
/// momen puncak, jadi dibuat berkesan (konfeti sekali, centang pegas) dan
/// diakhiri ajakan yang berguna (cari teman sirkel mata kuliah yang sama),
/// bukan sekadar notifikasi singkat. Tanpa streak atau hitungan palsu: semua
/// angka dari data materi dan MateriProvider.
class MateriTuntasSheet extends StatelessWidget {
  const MateriTuntasSheet({
    super.key,
    required this.materi,
    required this.adaSirkel,
  });

  final Materi materi;
  final bool adaSirkel;

  /// Ruang konfeti di sekeliling cincin.
  static const _ukuranPerayaan = 128.0;
  static const _ukuranCincin = 96.0;
  static const _tebalCincin = 8.0;
  static const _ukuranCentang = 48.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    // Total materi tuntas sudah termasuk materi ini (ditandai sebelum sheet
    // dibuka).
    final totalTuntas = context.watch<MateriProvider>().jumlahSelesaiDibaca;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.tepiPermukaan,
        0,
        AppSizes.tepiPermukaan,
        AppSizes.tepiPermukaan,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox.square(
              dimension: _ukuranPerayaan,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // 9-E9: konfeti menyusul setelah cincin mendarat (membal).
                  Positioned.fill(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: AppMotion.durasi(context, AppMotion.panjang),
                      builder: (context, t, _) => Konfeti(aktif: t == 1),
                    ),
                  ),
                  CincinProgres(
                    nilai: 1,
                    ukuran: _ukuranCincin,
                    tebal: _tebalCincin,
                    warna: warna.aksen,
                    membal: true,
                    semanticsLabel: MateriStrings.tuntasJudul,
                    child: const _CentangPegas(ukuran: _ukuranCentang),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.m),
          Text(
            MateriStrings.tuntasJudul,
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            MateriStrings.tuntasPesan(materi.mataKuliah),
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.l),
          // Tiga ubin bento setinggi sama.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: UbinStat(
                    rapat: true,
                    label: MateriStrings.ubinBagian,
                    // 9-E7: angka berhitung sekali saat sheet tampil.
                    nilai: AngkaBerjalan(materi.jumlahBagian),
                    warnaLatar: scheme.primaryContainer,
                    warnaTeks: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: UbinStat(
                    rapat: true,
                    label: MateriStrings.ubinMenitBaca,
                    nilai: AngkaBerjalan(materi.menitBaca),
                    warnaLatar: warna.aksenContainer,
                    warnaTeks: warna.onAksenContainer,
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: UbinStat(
                    rapat: true,
                    label: MateriStrings.ubinTotalTuntas,
                    nilai: AngkaBerjalan(totalTuntas),
                    warnaLatar: warna.lembutContainer,
                    warnaTeks: warna.onLembutContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.l),
          KetukMengecil(
            child: FilledButton(
              onPressed: () =>
                  Navigator.of(context).pop(PilihanMateriTuntas.cariSirkel),
              child: Text(
                adaSirkel
                    ? MateriStrings.cariSirkelMk(materi.mataKuliah)
                    : MateriStrings.jelajahiSirkel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          KetukMengecil(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(MateriStrings.kembaliKeMateri),
            ),
          ),
        ],
      ),
    );
  }
}

/// Centang di tengah cincin yang muncul dengan kurva pegas
/// ([AppMotion.kurvaPegas]) sekali saat sheet tampil; langsung utuh bila
/// animasi dimatikan.
class _CentangPegas extends StatelessWidget {
  const _CentangPegas({required this.ukuran});

  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, AppMotion.panjang),
      curve: AppMotion.kurvaPegas,
      builder: (context, t, child) => Transform.scale(scale: t, child: child),
      child: Icon(Icons.check_rounded, size: ukuran, color: scheme.primary),
    );
  }
}
