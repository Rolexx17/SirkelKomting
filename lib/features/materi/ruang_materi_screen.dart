import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/materi.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/materi_card.dart';
import '../../state/materi_provider.dart';
import 'detail_materi_screen.dart';
import 'materi_strings.dart';

/// Tab Materi: daftar materi dalam grid yang bisa disaring per mata kuliah atau
/// "KRS saya" (filter disimpan di MateriProvider). Tanpa Scaffold sendiri karena
/// navigasi dipegang MainShell.
class RuangMateriScreen extends StatefulWidget {
  const RuangMateriScreen({super.key});

  @override
  State<RuangMateriScreen> createState() => _RuangMateriScreenState();
}

class _RuangMateriScreenState extends State<RuangMateriScreen> {
  /// Naik setiap kali chip mata kuliah diganti; dipakai sebagai key kartu agar
  /// grid baru masuk dengan fade (0 = belum diganti, tanpa animasi).
  int _versiGrid = 0;

  /// Banyak chip mata kuliah sebelum "+N lainnya" (sama dengan sheet Filter Jelajah).
  static const _maksChip = 8;

  /// true setelah "+N lainnya" diketuk: semua chip mata kuliah tampil.
  bool _semuaChip = false;

  /// Filter global diganti, lalu grid baru masuk dengan fade.
  void _pilih(String? mk) {
    context.read<MateriProvider>().aturFilter(mk);
    setState(() => _versiGrid++);
  }

  void _pilihKrs(bool aktif) {
    context.read<MateriProvider>().aturHanyaKrs(aktif);
    setState(() => _versiGrid++);
  }

  Future<void> _bukaDetail(Materi materi) async {
    // Id + tag Hero dikirim; Detail Materi mengambil datanya sendiri dari MateriProvider.
    await Navigator.pushNamed(
      context,
      AppRoutes.detailMateri,
      arguments: DetailMateriArgumen(
        materi.id,
        heroTag: MateriCard.tagSampul('ruang', materi.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final materiProvider = context.watch<MateriProvider>();

    // Chip hanya untuk mata kuliah yang punya materi, urut abjad.
    final mataKuliahChip = materiProvider.daftarMataKuliah;

    // Filter: "Semua" menampilkan semuanya, chip lain hanya mata kuliah yang sama.
    final hasil = materiProvider.terfilter;

    // P7: kolom grid 2 (< 600), 3 (600–839), 4 (≥ 840).
    final kolom = Responsive.columns(
      context,
      compact: 2,
      medium: 3,
      expanded: 4,
    );

    // P7: tinggi sel = sampul + isi kartu dikali skala teks pengguna,
    // supaya kartu tidak overflow ketika ukuran huruf diperbesar.
    final skalaTeks =
        MediaQuery.textScalerOf(context).scale(AppSizes.m) / AppSizes.m;
    final tinggiSel =
        MateriCard.tinggiSampul + MateriCard.tinggiIsi * skalaTeks;

    return SafeArea(
      bottom: false,
      // P6: CustomScrollView agar judul, chip, dan grid tergulir bersama
      // (aman di landscape 800×360).
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.pagePadding,
              AppSizes.pagePadding,
              AppSizes.pagePadding,
              AppSizes.m,
            ),
            sliver: SliverToBoxAdapter(child: _buildHeader(context)),
          ),
          SliverToBoxAdapter(child: _buildChips(mataKuliahChip)),
          const SliverToBoxAdapter(child: SizedBox(height: AppSizes.m)),
          if (hasil.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                child: EmptyState(
                  title: MateriStrings.kosongJudul,
                  message: materiProvider.hanyaKrs
                      ? MateriStrings.kosongKrsPesan
                      : MateriStrings.kosongPesan,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                0,
                AppSizes.pagePadding,
                AppSizes.pagePadding,
              ),
              // P6: GridView (versi sliver) dengan jumlah kolom dari Responsive.
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: kolom,
                  mainAxisSpacing: AppSizes.m,
                  crossAxisSpacing: AppSizes.m,
                  mainAxisExtent: tinggiSel,
                ),
                delegate: SliverChildBuilderDelegate((context, i) {
                  final kartu = MateriCard(
                    materi: hasil[i],
                    heroTag: MateriCard.tagSampul('ruang', hasil[i].id),
                    onTap: () => _bukaDetail(hasil[i]),
                  );
                  if (_versiGrid == 0) return kartu;
                  // Umpan balik: grid berganti dengan fade singkat saat chip
                  // mata kuliah diganti (key baru → kartu masuk ulang).
                  return TweenAnimationBuilder<double>(
                    key: ValueKey((_versiGrid, hasil[i].id)),
                    tween: Tween(begin: 0, end: 1),
                    duration: AppMotion.durasi(context, AppMotion.sedang),
                    curve: AppMotion.kurva,
                    builder: (context, t, child) =>
                        Opacity(opacity: t, child: child),
                    child: kartu,
                  );
                }, childCount: hasil.length),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(MateriStrings.judul, style: text.titleLarge),
        const SizedBox(height: AppSizes.xs),
        Text(
          MateriStrings.subjudul,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }

  /// Chip "Semua", "KRS saya", lalu mata kuliah urut abjad. Ringkas seperti sheet
  /// Filter Jelajah: 8 chip mata kuliah pertama + "+N lainnya"; mata kuliah
  /// terpilih di luar 8 pertama tetap ikut tampil. Hanya satu filter aktif.
  Widget _buildChips(List<String> mataKuliah) {
    final materiProvider = context.watch<MateriProvider>();
    final terpilih = materiProvider.filterMataKuliah;
    final bisaDiringkas = mataKuliah.length > _maksChip;
    final tampil = !bisaDiringkas || _semuaChip
        ? mataKuliah
        : [
            ...mataKuliah.take(_maksChip),
            ...mataKuliah.skip(_maksChip).where((mk) => mk == terpilih),
          ];
    final sisa = mataKuliah.length - tampil.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      // Umpan balik: tinggi deretan chip berubah halus saat dibuka/diringkas.
      child: AnimatedSize(
        duration: AppMotion.durasi(context, AppMotion.sedang),
        curve: AppMotion.kurva,
        alignment: Alignment.topLeft,
        // P6: Wrap agar chip turun ke baris berikutnya di layar sempit.
        child: Wrap(
          spacing: AppSizes.s,
          runSpacing: AppSizes.s,
          children: [
            FilterChip(
              label: const Text(MateriStrings.semua),
              selected: materiProvider.tanpaFilter,
              onSelected: (_) => _pilih(null),
            ),
            FilterChip(
              label: const Text(MateriStrings.krsSaya),
              selected: materiProvider.hanyaKrs,
              // Mengetuk lagi saat aktif mengembalikan ke "Semua".
              onSelected: _pilihKrs,
            ),
            for (final mk in tampil)
              FilterChip(
                label: Text(mk),
                selected: terpilih == mk,
                // Mengetuk chip yang sudah aktif mengembalikan ke "Semua".
                onSelected: (pilih) => _pilih(pilih ? mk : null),
              ),
            if (sisa > 0)
              ActionChip(
                label: Text(MateriStrings.chipLainnya(sisa)),
                onPressed: () => setState(() => _semuaChip = true),
              )
            else if (bisaDiringkas)
              ActionChip(
                label: const Text(MateriStrings.lebihSedikit),
                onPressed: () => setState(() => _semuaChip = false),
              ),
          ],
        ),
      ),
    );
  }
}
