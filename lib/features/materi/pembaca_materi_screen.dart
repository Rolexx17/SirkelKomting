import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/materi.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../state/materi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../shell/main_shell.dart';
import 'materi_strings.dart';
import 'widgets/isi_bagian_materi.dart';
import 'widgets/materi_tidak_ditemukan.dart';
import 'widgets/materi_tuntas_sheet.dart';

/// Argumen route `/pembaca-materi`: id materi dan bagian yang langsung dibuka.
class PembacaMateriArgumen {
  const PembacaMateriArgumen(this.materiId, {this.bagianAwal});

  final String materiId;

  /// null = bagian terakhir yang dibaca.
  final int? bagianAwal;
}

/// Membuka Pembaca lewat named route [AppRoutes.pembacaMateri] (6-E5), di
/// [bagianAwal] (dari Daftar isi) atau di bagian terakhir yang dibaca.
Future<void> bukaPembacaMateri(
  BuildContext context,
  String materiId, {
  int? bagianAwal,
}) {
  return Navigator.of(context).pushNamed(
    AppRoutes.pembacaMateri,
    arguments: PembacaMateriArgumen(materiId, bagianAwal: bagianAwal),
  );
}

/// Halaman route `/pembaca-materi`: membaca [PembacaMateriArgumen] dari
/// `ModalRoute.settings.arguments`, mencari materinya di MateriProvider, lalu
/// menampilkan [PembacaMateriScreen] (atau EmptyState bila tidak ditemukan).
class PembacaMateriRute extends StatelessWidget {
  const PembacaMateriRute({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = switch (ModalRoute.of(context)?.settings.arguments) {
      final PembacaMateriArgumen a => a,
      _ => null,
    };
    final materi = context.select<MateriProvider, Materi?>(
      (p) => arg == null ? null : p.cari(arg.materiId),
    );
    if (arg == null || materi == null) return const MateriTidakDitemukan();
    return PembacaMateriScreen(materi: materi, bagianAwal: arg.bagianAwal);
  }
}

/// Pembaca materi: satu "kertas" berisi konten asli per bagian yang digeser
/// dengan PageView, plus deretan thumbnail bagian memakai CarouselView
/// Material 3. Dibuka di bagian terakhir yang dibaca (progres baca di
/// MateriProvider) atau di [bagianAwal] bila diisi (dari Daftar isi).
class PembacaMateriScreen extends StatefulWidget {
  const PembacaMateriScreen({super.key, required this.materi, this.bagianAwal});

  final Materi materi;

  /// Indeks bagian yang langsung dibuka; null = bagian terakhir dibaca.
  final int? bagianAwal;

  /// Tinggi deretan thumbnail pada skala teks 1.
  static const tinggiCarouselDasar = 80.0;

  /// Tinggi isi thumbnail pada skala teks 1 (80 − padding carousel 2×4 −
  /// padding thumbnail 2×8 = 56): label 1 baris + judul maks 2 baris.
  static const tinggiIsiThumbnail = 56.0;

  /// 9-E4 (A1): tinggi deretan thumbnail untuk [skala] teks. Padding tetap,
  /// isi (teks) mengikuti skala; pada skala 1 hasilnya [tinggiCarouselDasar].
  static double tinggiCarousel(TextScaler skala) =>
      tinggiCarouselDasar -
      tinggiIsiThumbnail +
      skala.scale(tinggiIsiThumbnail);

  @override
  State<PembacaMateriScreen> createState() => _PembacaMateriScreenState();
}

class _PembacaMateriScreenState extends State<PembacaMateriScreen> {
  late final PageController _halamanController;
  late final CarouselController _carouselController;
  late int _bagian;

  static const _lebarThumbnail = 140.0;
  static const _tinggiBilah = 3.0;

  /// 8-E2: sudut thumbnail carousel & tebal bingkai thumbnail aktif.
  static const _radiusThumbnail = AppSizes.radiusInput;

  Materi get _materi => widget.materi;
  int get _jumlah => _materi.jumlahBagian;
  bool get _bagianTerakhir => _bagian == _jumlah - 1;

  /// Judul bagian ke-[i]; bila materi tanpa bagian, pakai judul materi.
  String _judulBagian(int i) =>
      i < _materi.bagian.length ? _materi.bagian[i].judul : _materi.judul;

  @override
  void initState() {
    super.initState();
    final awal =
        widget.bagianAwal ??
        context.read<MateriProvider>().bagianTerakhir(_materi.id);
    _bagian = awal.clamp(0, _jumlah - 1);
    _halamanController = PageController(initialPage: _bagian);
    _carouselController = CarouselController(initialItem: _bagian);
    // Pembukaan dicatat setelah frame pertama (tidak boleh memicu
    // notifyListeners saat build), sehingga Detail Materi menampilkan
    // "Lanjut baca" walau pengguna belum menggeser bagian.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MateriProvider>().catatBagian(_materi.id, _bagian);
      }
    });
  }

  @override
  void dispose() {
    _halamanController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  /// 8-E4: durasi geser halaman & thumbnail dari AppMotion (0 bila animasi
  /// dimatikan).
  Duration get _durasiGeser => AppMotion.durasi(context, AppMotion.sedang);

  void _keBagian(int i) {
    final durasi = _durasiGeser;
    // animateToPage tidak menerima durasi 0 → langsung lompat.
    if (durasi == Duration.zero) {
      _halamanController.jumpToPage(i);
      return;
    }
    _halamanController.animateToPage(
      i,
      duration: durasi,
      curve: AppMotion.kurva,
    );
  }

  /// 7-E3: "Selesai" di bagian terakhir mencatat bagian itu dan menandai
  /// materi selesai dibaca (perubahan state sama seperti sebelumnya).
  ///
  /// 8-E2: umpan balik SnackBar diganti sheet perayaan "Materi tuntas!" di
  /// atas Pembaca. Pilihan sheet:
  /// - `Cari sirkel <mata kuliah>` (atau "Jelajahi sirkel" bila mata kuliah
  ///   itu belum punya sirkel mendatang): sheet & Pembaca ditutup, lalu tab
  ///   Jelajah dibuka lewat [MainShell.kembaliKeShell];
  /// - "Kembali ke materi" atau sheet digeser tutup: Pembaca ditutup, kembali
  ///   ke Detail Materi.
  Future<void> _selesai() async {
    context.read<MateriProvider>()
      ..catatBagian(_materi.id, _bagian)
      ..tandaiSelesai(_materi.id);
    final mataKuliah = _materi.mataKuliah;
    final adaSirkel = context.read<SirkelProvider>().mendatang().any(
      (s) => s.mataKuliah == mataKuliah,
    );
    final pilihan = await showMateriTuntasSheet(
      context,
      materi: _materi,
      adaSirkel: adaSirkel,
    );
    if (!mounted) return;
    if (pilihan == PilihanMateriTuntas.cariSirkel) {
      MainShell.kembaliKeShell(
        context,
        (shell) => shell.bukaJelajah(mataKuliah: adaSirkel ? mataKuliah : null),
        tabCadangan: MainShell.tabJelajah,
      );
    } else {
      Navigator.pop(context);
    }
  }

  void _saatBagianBerubah(int i) {
    setState(() => _bagian = i);
    // Progres baca disimpan global agar materi dibuka lagi di bagian ini.
    context.read<MateriProvider>().catatBagian(_materi.id, i);
    // Thumbnail ikut bergeser ke bagian aktif. hasClients dicek karena carousel
    // disembunyikan di HP landscape (controller-nya tidak terpasang).
    if (_carouselController.hasClients) {
      final durasi = _durasiGeser;
      if (durasi == Duration.zero) {
        // animateToItem tidak menerima durasi 0: lompat ke posisi item
        // (lebar item tetap [_lebarThumbnail]), dibatasi rentang gulir.
        final posisi = _carouselController.position;
        _carouselController.jumpTo(
          (i * _lebarThumbnail).clamp(
            posisi.minScrollExtent,
            posisi.maxScrollExtent,
          ),
        );
      } else {
        _carouselController.animateToItem(
          i,
          duration: durasi,
          curve: AppMotion.kurva,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final rentang = _materi.rentangHalaman(_bagian);

    // P7 (orientasi): di HP landscape tinggi layar sempit, jadi deretan thumbnail
    // disembunyikan agar kertas tetap terbaca.
    final landscapeHp =
        MediaQuery.orientationOf(context) == Orientation.landscape &&
        MediaQuery.sizeOf(context).height < AppSizes.tinggiMaksHpLandscape;

    return Scaffold(
      backgroundColor: scheme.surfaceContainer,
      appBar: AppBar(
        backgroundColor: scheme.surfaceContainer,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_materi.judul, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              MateriStrings.subjudulPembaca(
                _bagian + 1,
                _jumlah,
                rentang.awal,
                rentang.akhir,
              ),
              // 7.4b: satu baris agar judul + subjudul selalu muat di toolbar.
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        // Bilah progres bacaan di bawah AppBar.
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(_tinggiBilah),
          // Umpan balik: bilah terisi halus ke bagian baru saat pindah bagian.
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: (_bagian + 1) / _jumlah),
            duration: AppMotion.durasi(context, AppMotion.sedang),
            curve: AppMotion.kurva,
            builder: (context, progres, _) => LinearProgressIndicator(
              value: progres,
              minHeight: _tinggiBilah,
              color: scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            // P6: PageView menggeser satu bagian penuh setiap kali.
            child: PageView.builder(
              controller: _halamanController,
              itemCount: _jumlah,
              onPageChanged: _saatBagianBerubah,
              itemBuilder: (context, i) =>
                  _HalamanKertas(materi: _materi, indeks: i),
            ),
          ),
          if (!landscapeHp && _jumlah > 1)
            SizedBox(
              // 9-E4 (A1): bagian isi thumbnail ikut skala teks pengguna agar
              // label + judul 2 baris tidak terpotong saat font sistem besar
              // (pola sama dengan carousel Mata kuliahmu di Beranda).
              height: PembacaMateriScreen.tinggiCarousel(
                MediaQuery.textScalerOf(context),
              ),
              // P6: CarouselView (Material 3) berisi thumbnail bagian; ketuk untuk lompat.
              child: CarouselView(
                controller: _carouselController,
                itemExtent: _lebarThumbnail,
                padding: const EdgeInsets.all(AppSizes.xs),
                // 8-E2: thumbnail bersudut 16.
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(_radiusThumbnail),
                  ),
                ),
                onTap: _keBagian,
                children: [
                  for (var i = 0; i < _jumlah; i++)
                    _Thumbnail(
                      label: MateriStrings.labelBagian(i + 1),
                      judul: _judulBagian(i),
                      aktif: i == _bagian,
                    ),
                ],
              ),
            ),
        ],
      ),
      // 6-E5: bar aksi bawah bersama (latar surfaceContainer sama dengan latar
      // pembaca).
      bottomNavigationBar: BarAksiBawah(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                // Tombol nonaktif (null) di bagian pertama.
                onPressed: _bagian > 0 ? () => _keBagian(_bagian - 1) : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text(MateriStrings.sebelumnya),
              ),
            ),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: FilledButton(
                // Di bagian terakhir tombol menjadi "Selesai": menandai materi
                // selesai dibaca lalu menutup pembaca.
                onPressed: _bagianTerakhir
                    ? _selesai
                    : () => _keBagian(_bagian + 1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        _bagianTerakhir
                            ? MateriStrings.selesai
                            : MateriStrings.berikutnya,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSizes.s),
                    Icon(_bagianTerakhir ? Icons.check : Icons.chevron_right),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu thumbnail di carousel: label bagian + judul poin (maks. 2 baris).
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.label,
    required this.judul,
    required this.aktif,
  });

  final String label;
  final String judul;
  final bool aktif;

  static const _radius = AppSizes.radiusInput;
  static const _tebalBingkai = 2.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warnaTeks = aktif
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    // 8-E2: thumbnail aktif berbingkai primary (bingkai di dalam sudut 16
    // carousel). Padding dikurangi tebal bingkai agar tinggi isi tetap 56.
    return Container(
      decoration: BoxDecoration(
        color: aktif ? scheme.primaryContainer : scheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(_radius)),
        border: Border.all(
          color: aktif ? scheme.primary : scheme.surface,
          width: _tebalBingkai,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.sm - _tebalBingkai,
          vertical: AppSizes.s - _tebalBingkai,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 7.4b: label satu baris. Item tepi CarouselView menyempit saat
            // digeser; tanpa batas ini "Bagian N" terlipat beberapa baris dan
            // melebihi tinggi isi thumbnail (80 − 2×4 − 2×8 = 56 px pada skala
            // teks 1; ikut skala sejak 9-E4). Judul Flexible mengisi sisa
            // tinggi (maks 2 baris).
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(color: warnaTeks),
            ),
            Flexible(
              child: Text(
                judul,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: warnaTeks),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu halaman "kertas": isi asli satu bagian (judul, paragraf, rumus,
/// contoh soal, kode, tabel) yang bisa digulir; bagian terakhir ditutup
/// ringkasan materi.
class _HalamanKertas extends StatelessWidget {
  const _HalamanKertas({required this.materi, required this.indeks});

  final Materi materi;
  final int indeks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bagian = materi.bagian;
    final terakhir = indeks == materi.jumlahBagian - 1;

    // P7: kertas maksimal 560 px (±65 karakter per baris, nyaman dibaca) dan
    // isinya digulir sendiri sehingga aman di potret maupun landscape.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.l),
            decoration: BoxDecoration(
              color: scheme.surface,
              // 8-E2: kertas bersudut 16 (selaras kartu, tetap terasa kertas).
              borderRadius: BorderRadius.circular(AppSizes.radiusInput),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: indeks < bagian.length
                ? IsiBagianMateri(
                    bagian: bagian[indeks],
                    ringkasan: terakhir ? materi.ringkasan : const [],
                  )
                : Text(
                    materi.judul,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
          ),
        ),
      ),
    );
  }
}
