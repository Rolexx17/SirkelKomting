import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/materi.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/ikon_simpan.dart';
import '../../shared/widgets/materi_card.dart';
import '../../state/materi_provider.dart';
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
/// dibaca dari MateriProvider.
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
    // Status simpan disimpan di MateriProvider, jadi tetap sama saat layar dibuka lagi.
    final materiProvider = context.read<MateriProvider>()
      ..toggleSimpan(materi.id);
    final tersimpan = materiProvider.disimpan(materi.id);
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

  /// Membuka Pembaca di [bagian] (dari Daftar isi) atau di bagian terakhir
  /// yang dibaca (tombol Mulai/Lanjut baca).
  void _buka(Materi materi, {int? bagian}) {
    // Route biasa (bukan named route) karena AppRoutes milik anggota lain.
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PembacaMateriScreen(materi: materi, bagianAwal: bagian),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Navigasi dengan argumen: id dikirim RuangMateriScreen lewat pushNamed.
    final arg = ModalRoute.of(context)?.settings.arguments;
    final id =
        widget.materiId ??
        switch (arg) {
          final String teks => teks,
          final DetailMateriArgumen a => a.materiId,
          _ => null,
        };
    final materiProvider = context.watch<MateriProvider>();
    final materi = id == null ? null : materiProvider.cari(id);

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

    final tersimpan = materiProvider.disimpan(materi.id);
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
          ? _TataLetakLandscape(
              materi: materi,
              heroTag: heroTag,
              onBukaBagian: (i) => _buka(materi, bagian: i),
            )
          : _TataLetakTegak(
              materi: materi,
              heroTag: heroTag,
              onBukaBagian: (i) => _buka(materi, bagian: i),
            ),
      bottomNavigationBar: _BarBawah(
        tersimpan: tersimpan,
        // Progres baca dari MateriProvider menentukan label tombol utama.
        labelBuka: materiProvider.pernahDibuka(materi.id)
            ? MateriStrings.lanjutBaca(
                materiProvider.bagianTerakhir(materi.id) + 1,
              )
            : MateriStrings.mulaiBaca,
        onSimpan: () => _toggleSimpan(materi),
        onBuka: () => _buka(materi),
      ),
    );
  }
}

/// Ponsel tegak, tablet, dan desktop: satu kolom maksimal 560 px di tengah.
class _TataLetakTegak extends StatelessWidget {
  const _TataLetakTegak({
    required this.materi,
    required this.heroTag,
    required this.onBukaBagian,
  });

  final Materi materi;
  final Object heroTag;
  final ValueChanged<int> onBukaBagian;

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
                _Info(materi: materi, onBukaBagian: onBukaBagian),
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
  const _TataLetakLandscape({
    required this.materi,
    required this.heroTag,
    required this.onBukaBagian,
  });

  final Materi materi;
  final Object heroTag;
  final ValueChanged<int> onBukaBagian;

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
              child: _Info(materi: materi, onBukaBagian: onBukaBagian),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hierarki: MATA KULIAH → judul → satu baris info (semester, format, halaman,
/// waktu baca) → daftar isi dari bagian asli. Materi disediakan aplikasi, jadi
/// tanpa kartu pengunggah.
class _Info extends StatelessWidget {
  const _Info({required this.materi, required this.onBukaBagian});

  final Materi materi;

  /// Mengetuk baris daftar isi membuka Pembaca langsung di bagian itu.
  final ValueChanged<int> onBukaBagian;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final materiProvider = context.watch<MateriProvider>();
    final dibuka = materiProvider.pernahDibuka(materi.id);
    final terakhir = materiProvider.bagianTerakhir(materi.id);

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
          MateriStrings.infoMateri(
            materiProvider.semester(materi),
            materi.format,
            materi.halaman,
            materi.menitBaca,
          ),
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSizes.xl),
        Text(MateriStrings.daftarIsi, style: text.titleMedium),
        const SizedBox(height: AppSizes.xs),
        for (final (i, bagian) in materi.bagian.indexed)
          _BarisDaftarIsi(
            nomor: i + 1,
            judul: bagian.judul,
            rentang: materi.rentangHalaman(i),
            // Bagian sebelum yang terakhir dibuka dianggap sudah dibaca.
            sudahDibaca: dibuka && i < terakhir,
            terakhirDibaca: dibuka && i == terakhir,
            onTap: () => onBukaBagian(i),
          ),
      ],
    );
  }
}

/// Satu baris daftar isi: nomor (atau centang bila sudah dibaca), judul bagian,
/// rentang halaman. Bagian yang terakhir dibaca diberi keterangan kecil.
class _BarisDaftarIsi extends StatelessWidget {
  const _BarisDaftarIsi({
    required this.nomor,
    required this.judul,
    required this.rentang,
    required this.sudahDibaca,
    required this.terakhirDibaca,
    required this.onTap,
  });

  final int nomor;
  final String judul;
  final ({int awal, int akhir}) rentang;
  final bool sudahDibaca;
  final bool terakhirDibaca;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sekunder = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: AppSizes.xl,
              // Umpan balik: nomor berganti centang dengan fade saat bagian
              // sudah dilewati di Pembaca.
              child: AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.pendek),
                child: sudahDibaca
                    ? Icon(
                        Icons.check,
                        key: const ValueKey('dibaca'),
                        size: AppSizes.iconS + AppSizes.xs,
                        color: scheme.primary,
                      )
                    : Text(
                        '$nomor.',
                        key: const ValueKey('nomor'),
                        style: text.bodyLarge,
                      ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: text.bodyLarge),
                  if (terakhirDibaca)
                    Text(
                      MateriStrings.terakhirDibaca,
                      style: text.labelSmall?.copyWith(color: scheme.primary),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.s),
            Text(
              MateriStrings.rentang(rentang.awal, rentang.akhir),
              style: sekunder,
            ),
          ],
        ),
      ),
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
                  child: _Kertas(
                    judul: materi.judul,
                    cuplikan: materi.bagian.isEmpty
                        ? ''
                        : materi.bagian.first.paragraf.first,
                  ),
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
  const _Kertas({required this.judul, required this.cuplikan});

  final String judul;

  /// Awal paragraf pertama materi, ditulis kecil sebagai isi "kertas".
  final String cuplikan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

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
            style: text.titleSmall,
          ),
          const SizedBox(height: AppSizes.xs),
          // P7: Expanded memberi sisa tinggi kertas; teks yang tidak muat memudar
          // (fade) sehingga kertas tidak pernah overflow di pratinjau landscape.
          Expanded(
            child: Text(
              cuplikan,
              overflow: TextOverflow.fade,
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar bawah tetap: tombol Simpan (ikon, outlined) + tombol utama
/// "Mulai baca" / "Lanjut baca (Bagian N)" (filled, selebar sisa ruang).
class _BarBawah extends StatelessWidget {
  const _BarBawah({
    required this.tersimpan,
    required this.labelBuka,
    required this.onSimpan,
    required this.onBuka,
  });

  final bool tersimpan;
  final String labelBuka;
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
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              // P6: Row; tombol Simpan cukup ikon agar label tombol utama yang
              // lebih panjang ("Lanjut baca (Bagian 2)") tetap satu baris.
              child: Row(
                children: [
                  IconButton.outlined(
                    tooltip: tersimpan
                        ? MateriStrings.tooltipBatalSimpan
                        : MateriStrings.tooltipSimpan,
                    onPressed: onSimpan,
                    icon: IkonSimpan(disimpan: tersimpan),
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(AppSizes.buttonHeight),
                    ),
                  ),
                  const SizedBox(width: AppSizes.m),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onBuka,
                      icon: const Icon(Icons.menu_book_outlined),
                      // Umpan balik: label berganti dengan fade saat progres
                      // berubah (Mulai baca → Lanjut baca).
                      label: AnimatedSwitcher(
                        duration: AppMotion.durasi(context, AppMotion.pendek),
                        child: Text(
                          labelBuka,
                          key: ValueKey(labelBuka),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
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
