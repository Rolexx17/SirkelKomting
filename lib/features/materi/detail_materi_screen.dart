import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/materi.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/ikon_simpan.dart';
import '../../shared/widgets/materi_card.dart';
import '../../shared/widgets/user_avatar.dart';
import 'materi_strings.dart';
import 'pembaca_materi_screen.dart';

/// Argumen route Detail Materi bila sampul kartu asal perlu terbang (Hero).
/// Pemanggil lain cukup mengirim id (String).
class DetailMateriArgumen {
  const DetailMateriArgumen(this.materiId, {required this.heroTag});

  final String materiId;

  /// Sama dengan [MateriCard.heroTag] kartu yang diketuk.
  final Object heroTag;
}

/// Layar Detail Materi. Id materi dikirim lewat argumen route `/detail-materi`
/// (String atau [DetailMateriArgumen]), atau lewat [materiId], lalu datanya
/// diambil dengan `DummyData.cariMateri`.
class DetailMateriScreen extends StatefulWidget {
  const DetailMateriScreen({super.key, this.materiId});

  /// Opsional; bila null, id dibaca dari `ModalRoute.settings.arguments`.
  final String? materiId;

  @override
  State<DetailMateriScreen> createState() => _DetailMateriScreenState();
}

class _DetailMateriScreenState extends State<DetailMateriScreen> {
  /// Batas tinggi layar untuk menganggap perangkat sebagai HP landscape.
  static const _batasTinggiHp = 600.0;

  void _toggleSimpan(Materi materi) {
    // Status simpan disimpan di DummyData, jadi tetap sama saat layar dibuka lagi.
    DummyData.toggleSimpanMateri(materi.id);
    setState(() {});
    final tersimpan = DummyData.materiDisimpan(materi.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            tersimpan
                ? MateriStrings.disimpan
                : MateriStrings.dihapusDariSimpanan,
          ),
        ),
      );
  }

  void _buka(Materi materi) {
    // Route biasa (bukan named route) karena AppRoutes milik anggota lain.
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PembacaMateriScreen(materi: materi),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Navigasi dengan argumen: id dikirim RuangMateriScreen lewat pushNamed.
    final arg = ModalRoute.of(context)?.settings.arguments;
    final id = widget.materiId ??
        switch (arg) {
          final String teks => teks,
          final DetailMateriArgumen a => a.materiId,
          _ => null,
        };
    final materi = id == null ? null : DummyData.cariMateri(id);

    if (materi == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(MateriStrings.judulDetail)),
        body: const Padding(
          padding: EdgeInsets.all(AppSizes.pagePadding),
          child: EmptyState(
            title: MateriStrings.tidakDitemukan,
            message: MateriStrings.tidakDitemukanPesan,
          ),
        ),
      );
    }

    final tersimpan = DummyData.materiDisimpan(materi.id);
    // Tag Hero dari kartu asal, atau tag "detail" bila dibuka tanpa kartu.
    final heroTag = arg is DetailMateriArgumen
        ? arg.heroTag
        : MateriCard.tagSampul('detail', materi.id);

    // P7 (orientasi): HP diputar ke landscape → pratinjau di kiri, info di kanan,
    // supaya pratinjau 200 px tidak menutupi lebih dari separuh layar.
    final landscapeHp =
        MediaQuery.orientationOf(context) == Orientation.landscape &&
            MediaQuery.sizeOf(context).height < _batasTinggiHp;

    return Scaffold(
      appBar: AppBar(
        // Judul halaman konsisten dengan layar lain yang punya AppBar.
        title: const Text(MateriStrings.judulDetail),
        actions: [
          IconButton(
            tooltip: tersimpan
                ? MateriStrings.tooltipBatalSimpan
                : MateriStrings.tooltipSimpan,
            // Pola gerak sama dengan bookmark Detail Sirkel.
            icon: IkonSimpan(disimpan: tersimpan),
            onPressed: () => _toggleSimpan(materi),
          ),
        ],
      ),
      body: landscapeHp
          ? _TataLetakLandscape(materi: materi, heroTag: heroTag)
          : _TataLetakTegak(materi: materi, heroTag: heroTag),
      bottomNavigationBar: _BarBawah(
        tersimpan: tersimpan,
        onSimpan: () => _toggleSimpan(materi),
        onBuka: () => _buka(materi),
      ),
    );
  }
}

/// Ponsel tegak, tablet, dan desktop: satu kolom maksimal 560 px di tengah.
class _TataLetakTegak extends StatelessWidget {
  const _TataLetakTegak({required this.materi, required this.heroTag});

  final Materi materi;
  final Object heroTag;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      // P7: konten dibatasi 560 px dan ditengahkan di layar lebar.
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.pagePadding,
              AppSizes.s,
              AppSizes.pagePadding,
              AppSizes.pagePadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Pratinjau(
                  materi: materi,
                  tinggi: _Pratinjau.tinggiNormal,
                  heroTag: heroTag,
                ),
                const SizedBox(height: AppSizes.xl),
                _Info(materi: materi),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// HP landscape: pratinjau tetap di kiri (±40%), informasi di kanan bisa di-scroll.
class _TataLetakLandscape extends StatelessWidget {
  const _TataLetakLandscape({required this.materi, required this.heroTag});

  final Materi materi;
  final Object heroTag;

  static const _tinggiMin = 120.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        AppSizes.s,
        AppSizes.pagePadding,
        0,
      ),
      // P6: Row dua bagian; Expanded flex 2:3 ≈ 40% : 60%.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            // P7: LayoutBuilder membaca sisa tinggi agar pratinjau tidak melebihi layar.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tinggi = (constraints.maxHeight - AppSizes.m)
                    .clamp(_tinggiMin, _Pratinjau.tinggiNormal)
                    .toDouble();
                return Align(
                  alignment: Alignment.topCenter,
                  child: _Pratinjau(
                    materi: materi,
                    tinggi: tinggi,
                    heroTag: heroTag,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: AppSizes.xl),
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppSizes.pagePadding),
              child: _Info(materi: materi),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hierarki: MATA KULIAH → judul → satu baris info (format, halaman, waktu) →
/// kartu pengunggah → isi materi bernomor.
class _Info extends StatelessWidget {
  const _Info({required this.materi});

  final Materi materi;

  static const _ukuranAvatar = 40.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pengunggah = materi.pengunggah;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          materi.mataKuliah.toUpperCase(),
          style: text.labelMedium?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: AppSizes.xs),
        Text(materi.judul, style: text.titleLarge),
        const SizedBox(height: AppSizes.s),
        // Teks biasa (bukan chip) agar tidak tampak seperti tombol.
        Text(
          MateriStrings.infoMateri(materi.format, materi.halaman, materi.waktu),
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSizes.l),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.m),
            child: Row(
              children: [
                UserAvatar(
                  imagePath: pengunggah.avatar,
                  nama: pengunggah.nama,
                  size: _ukuranAvatar,
                ),
                const SizedBox(width: AppSizes.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pengunggah.nama, style: text.titleSmall),
                      // "dibagikan …" sudah ada di baris info, jadi di sini prodi.
                      Text(
                        MateriStrings.prodiAngkatan(
                          pengunggah.prodi,
                          pengunggah.angkatan,
                        ),
                        style: text.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.xl),
        Text(MateriStrings.isiMateri, style: text.titleMedium),
        const SizedBox(height: AppSizes.s),
        // Daftar bernomor: nomor diberi lebar tetap agar teks sejajar rapi.
        for (final (i, poin) in materi.isi.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: AppSizes.xl,
                  child: Text('${i + 1}.', style: text.bodyLarge),
                ),
                Expanded(child: Text(poin, style: text.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Pratinjau: sampul di belakang dan "kertas" miring di depannya.
class _Pratinjau extends StatelessWidget {
  const _Pratinjau({
    required this.materi,
    required this.tinggi,
    required this.heroTag,
  });

  final Materi materi;
  final double tinggi;
  final Object heroTag;

  static const tinggiNormal = 200.0;
  static const _radius = 20.0;

  // Transform.rotate memakai radian: −3° × π / 180 ≈ −0,052 rad (miring ke kiri).
  static const _sudut = -3 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    // P5 & P6: ClipRRect memotong sudut, Stack menumpuk kertas di atas sampul.
    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      child: SizedBox(
        height: tinggi,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Sampul kartu yang diketuk terbang ke sini (Hero).
            Hero(
              tag: heroTag,
              child: CoverImage(path: materi.cover, radius: 0),
            ),
            // P5: Align menurunkan kertas sedikit; FractionallySizedBox membuat
            // ukurannya mengikuti kotak sehingga tetap proporsional.
            Align(
              alignment: const Alignment(0, 0.6),
              child: FractionallySizedBox(
                widthFactor: 0.42,
                heightFactor: 0.84,
                child: Transform.rotate(
                  angle: _sudut,
                  child: _Kertas(judul: materi.judul),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Kertas extends StatelessWidget {
  const _Kertas({required this.judul});

  final String judul;

  // Panjang relatif garis-garis "tulisan" di kertas.
  static const _garis = [1.0, 1.0, 0.6, 1.0, 0.55];
  static const _tinggiBaris = AppSizes.s * 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.m),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.12),
            blurRadius: AppSizes.s,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          // P7: jumlah garis menyesuaikan sisa tinggi kertas (pratinjau bisa lebih
          // pendek di landscape), sehingga isi kertas tidak pernah overflow.
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final muat = (constraints.maxHeight / _tinggiBaris).floor();
                final jumlah = math.max(0, math.min(_garis.length, muat));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final lebar in _garis.take(jumlah)) ...[
                      const SizedBox(height: AppSizes.s),
                      FractionallySizedBox(
                        widthFactor: lebar,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: AppSizes.s,
                          decoration: BoxDecoration(
                            color: scheme.outlineVariant,
                            borderRadius: BorderRadius.circular(AppSizes.xs),
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar bawah tetap: Simpan/Tersimpan (outlined) + Buka materi (filled).
class _BarBawah extends StatelessWidget {
  const _BarBawah({
    required this.tersimpan,
    required this.onSimpan,
    required this.onBuka,
  });

  final bool tersimpan;
  final VoidCallback onSimpan;
  final VoidCallback onBuka;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.pagePadding,
            vertical: AppSizes.m,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
              // P6: Row dengan Expanded berbanding 3:4 seperti mockup.
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: OutlinedButton.icon(
                      onPressed: onSimpan,
                      icon: IkonSimpan(disimpan: tersimpan),
                      // Umpan balik: label Simpan ↔ Tersimpan berganti dengan fade.
                      label: AnimatedSwitcher(
                        duration: AppMotion.durasi(context, AppMotion.pendek),
                        child: Text(
                          tersimpan
                              ? MateriStrings.tersimpan
                              : MateriStrings.simpan,
                          key: ValueKey(tersimpan),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.m),
                  Expanded(
                    flex: 4,
                    child: FilledButton.icon(
                      onPressed: onBuka,
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text(MateriStrings.bukaMateri),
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
