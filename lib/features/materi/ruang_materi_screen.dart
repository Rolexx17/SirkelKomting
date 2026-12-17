import 'dart:math' as math;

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

/// Tab Materi: daftar materi dalam grid yang bisa disaring per mata kuliah
/// (DropdownMenu yang bisa diketik, 7-E3) atau "KRS saya" (filter disimpan di
/// MateriProvider). Tanpa Scaffold sendiri karena navigasi dipegang MainShell.
class RuangMateriScreen extends StatefulWidget {
  const RuangMateriScreen({super.key});

  @override
  State<RuangMateriScreen> createState() => _RuangMateriScreenState();
}

class _RuangMateriScreenState extends State<RuangMateriScreen> {
  /// Naik setiap kali filter diganti; dipakai sebagai key kartu agar grid baru
  /// masuk dengan fade (0 = belum diganti, tanpa animasi).
  int _versiGrid = 0;

  /// Isi kolom DropdownMenu mata kuliah; dikosongkan saat "Semua" atau
  /// "KRS saya" dipilih (hanya satu filter yang aktif).
  final _mataKuliahController = TextEditingController();

  /// Lebar maksimum DropdownMenu di layar lebar (satu baris dengan chip).
  static const _lebarDropdown = 320.0;

  /// Batas tinggi menu dropdown: separuh tinggi layar di atas keyboard,
  /// dijepit antara dua nilai ini agar rapi di HP landscape 932×430.
  static const _tinggiMenuMin = 96.0;
  static const _tinggiMenuMaks = 280.0;

  @override
  void initState() {
    super.initState();
    // Filter disimpan global di MateriProvider, jadi saat tab dibuka lagi
    // kolom dropdown diisi ulang dengan mata kuliah yang masih aktif.
    _mataKuliahController.text =
        context.read<MateriProvider>().filterMataKuliah ?? '';
  }

  @override
  void dispose() {
    _mataKuliahController.dispose();
    super.dispose();
  }

  /// Filter global diganti, lalu grid baru masuk dengan fade. null = "Semua".
  void _pilih(String? mk) {
    context.read<MateriProvider>().aturFilter(mk);
    if (mk == null) {
      _mataKuliahController.clear();
    }
    setState(() => _versiGrid++);
  }

  void _pilihKrs(bool aktif) {
    context.read<MateriProvider>().aturHanyaKrs(aktif);
    _mataKuliahController.clear();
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

    // Pilihan dropdown hanya mata kuliah yang punya materi, urut abjad.
    final mataKuliah = materiProvider.daftarMataKuliah;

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
          SliverToBoxAdapter(child: _buildFilter(mataKuliah)),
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
                  // 7: keadaan kosong selalu punya aksi lanjutan.
                  action: OutlinedButton(
                    onPressed: () => _pilih(null),
                    child: const Text(MateriStrings.lihatSemuaMateri),
                  ),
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

  /// Chip "Semua" dan "KRS saya" + DropdownMenu mata kuliah (7-E3). Layar
  /// sempit: chip satu baris, dropdown selebar konten di bawahnya; layar lebar:
  /// semuanya satu baris. Hanya satu filter yang aktif.
  Widget _buildFilter(List<String> mataKuliah) {
    final materiProvider = context.watch<MateriProvider>();
    final chip = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilterChip(
          label: const Text(MateriStrings.semua),
          selected: materiProvider.tanpaFilter,
          onSelected: (_) => _pilih(null),
        ),
        const SizedBox(width: AppSizes.s),
        FilterChip(
          label: const Text(MateriStrings.krsSaya),
          selected: materiProvider.hanyaKrs,
          // Mengetuk lagi saat aktif mengembalikan ke "Semua".
          onSelected: _pilihKrs,
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (Responsive.fromWidth(constraints.maxWidth) ==
              WindowSize.compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                chip,
                const SizedBox(height: AppSizes.sm),
                _dropdown(mataKuliah, lebar: constraints.maxWidth),
              ],
            );
          }
          return Row(
            children: [
              chip,
              const SizedBox(width: AppSizes.m),
              // Flexible: dropdown memakai sisa lebar, paling lebar 320.
              Flexible(
                child: LayoutBuilder(
                  builder: (context, sisa) => _dropdown(
                    mataKuliah,
                    lebar: math.min(_lebarDropdown, sisa.maxWidth),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// P11 (Menu): DropdownMenu yang bisa diketik untuk mencari mata kuliah
  /// (enableFilter + requestFocusOnTap). Memilih mata kuliah mematikan "KRS saya".
  Widget _dropdown(List<String> mataKuliah, {required double lebar}) {
    final media = MediaQuery.of(context);
    final tinggiTersedia = media.size.height - media.viewInsets.bottom;
    final tinggiMenu = (tinggiTersedia / 2)
        .clamp(_tinggiMenuMin, _tinggiMenuMaks)
        .toDouble();

    return DropdownMenu<String>(
      controller: _mataKuliahController,
      width: lebar,
      menuHeight: tinggiMenu,
      label: const Text(MateriStrings.labelMataKuliah),
      leadingIcon: const Icon(Icons.menu_book_outlined),
      enableFilter: true,
      requestFocusOnTap: true,
      onSelected: (mk) {
        if (mk != null) _pilih(mk);
      },
      dropdownMenuEntries: [
        for (final mk in mataKuliah) DropdownMenuEntry(value: mk, label: mk),
      ],
    );
  }
}
