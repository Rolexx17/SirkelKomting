import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'masuk_bertahap.dart';

/// 9-C6: judul halaman gaya iOS untuk CustomScrollView (pengganti AppBar).
///
/// - Di puncak: bar ringkas kosong (tombol kembali & aksi saja) dan judul
///   besar rata kiri + [subjudul] di bawahnya.
/// - Digulir: judul besar masuk ke balik bar ringkas, lalu judul kecil muncul
///   di tengah bar (pudar + naik sedikit) dan latarnya menjadi [KacaBuram]
///   bergaris rambut bawah begitu isi berada di belakangnya.
/// - Ditarik melewati atas (pantul): judul besar membesar tipis, maks 5%.
///
/// Dasar: Apple HIG — kontinuitas ruang: pengguna selalu tahu sedang di
/// halaman mana, dan isi mendapat ruang penuh saat digulir.
///
/// Letakkan sebagai sliver PERTAMA. Judul tetap header bagi pembaca layar dan
/// hanya satu judul yang ada setelah gerak selesai.
class SliverJudulBesar extends StatefulWidget {
  const SliverJudulBesar({
    super.key,
    required this.judul,
    this.subjudul,
    this.leading,
    this.actions,
    this.bawah,
  });

  final String judul;
  final String? subjudul;

  /// null = tombol kembali bawaan (bertooltip) bila halaman bisa ditutup.
  final Widget? leading;
  final List<Widget>? actions;

  /// Bagian yang ikut menempel di bawah judul, misalnya TabBar.
  final PreferredSizeWidget? bawah;

  /// Penanda judul besar & judul kecil di bar ringkas (dipakai test).
  static const kunciJudulBesar = ValueKey('judul-besar');
  static const kunciJudulKecil = ValueKey('judul-kecil');

  /// Pembesaran judul saat ditarik melewati atas: [pembesaranMaks] tercapai
  /// pada tarikan [tarikanPenuh] piksel.
  static const pembesaranMaks = 0.05;
  static const tarikanPenuh = 160.0;

  @override
  State<SliverJudulBesar> createState() => _SliverJudulBesarState();
}

class _SliverJudulBesarState extends State<SliverJudulBesar> {
  // SliverLayoutBuilder memanggil builder setiap kali posisi gulir berubah.
  // Hasilnya disimpan per lebar, sehingga teks hanya diukur ulang bila lebar,
  // isi, atau tema berubah.
  double? _lebarTersimpan;
  Widget? _barTersimpan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _barTersimpan = null;
  }

  @override
  void didUpdateWidget(SliverJudulBesar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _barTersimpan = null;
  }

  @override
  Widget build(BuildContext context) {
    // Dibaca di sini agar perubahan tema, skala teks, dan padding layar
    // membangun ulang bar (builder di bawah berjalan saat layout).
    final ukuran = _UkuranJudul.dari(context);
    return SliverLayoutBuilder(
      builder: (context, batas) {
        final lebar = batas.crossAxisExtent;
        final tersimpan = _barTersimpan;
        if (tersimpan != null && _lebarTersimpan == lebar) return tersimpan;
        _lebarTersimpan = lebar;
        return _barTersimpan = _bar(ukuran, lebar);
      },
    );
  }

  Widget _bar(_UkuranJudul ukuran, double lebar) {
    // P7: judul sejajar dengan isi yang dibatasi 560 px di layar lebar.
    final tepi =
        math.max(0.0, (lebar - AppSizes.maxContentWidth) / 2) +
        AppSizes.pagePadding;
    final padding = EdgeInsets.only(
      left: math.max(tepi, ukuran.aman.left + AppSizes.pagePadding),
      right: math.max(tepi, ukuran.aman.right + AppSizes.pagePadding),
    );
    final lebarTeks = math.max(0.0, lebar - padding.horizontal);
    final subjudul = widget.subjudul;
    final tinggiJudul = ukuran.ukur(widget.judul, ukuran.gayaBesar, lebarTeks);
    final tinggiSubjudul = subjudul == null
        ? 0.0
        : AppSizes.xs + ukuran.ukur(subjudul, ukuran.gayaSubjudul, lebarTeks);
    final tinggiBawah = widget.bawah?.preferredSize.height ?? 0;

    return SliverAppBar(
      pinned: true,
      stretch: true,
      centerTitle: true,
      leading: widget.leading,
      actions: widget.actions,
      bottom: widget.bawah,
      expandedHeight:
          kToolbarHeight +
          tinggiJudul +
          tinggiSubjudul +
          _KepalaJudul.jarakBawah +
          tinggiBawah,
      // Alfa 0 (bukan Colors.transparent) agar ikon status bar tetap mengikuti
      // terang-gelapnya surface; latar sebenarnya digambar KacaBuram.
      backgroundColor: ukuran.latar.withValues(alpha: 0),
      title: _JudulKecil(
        judul: widget.judul,
        gaya: ukuran.gayaKecil,
        // Muncul saat sebagian besar judul besar sudah di balik bar.
        batas:
            tinggiSubjudul +
            _KepalaJudul.jarakBawah +
            tinggiJudul * _porsiJudulTersisa,
      ),
      flexibleSpace: _KepalaJudul(
        judul: widget.judul,
        subjudul: subjudul,
        gayaJudul: ukuran.gayaBesar,
        gayaSubjudul: ukuran.gayaSubjudul,
        padding: padding,
        tinggiBawah: tinggiBawah,
      ),
    );
  }

  /// Porsi tinggi judul besar yang masih terlihat saat judul kecil muncul.
  static const _porsiJudulTersisa = 0.25;
}

/// 9-C6: isi halaman statis di bawah [SliverJudulBesar]: dibatasi 560 px dan
/// ditengahkan (P7), aman dari area sistem, dan masuk bertahap.
class SliverIsiHalaman extends StatelessWidget {
  const SliverIsiHalaman({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SliverSafeArea(
      top: false,
      sliver: SliverToBoxAdapter(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.s,
                AppSizes.pagePadding,
                AppSizes.pagePadding,
              ),
              child: MasukBertahap(children: children),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gaya teks & pengukur tinggi judul dari tema dan MediaQuery saat ini.
class _UkuranJudul {
  const _UkuranJudul({
    required this.gayaBesar,
    required this.gayaKecil,
    required this.gayaSubjudul,
    required this.latar,
    required this.skala,
    required this.arah,
    required this.aman,
  });

  factory _UkuranJudul.dari(BuildContext context) {
    final tema = Theme.of(context);
    final scheme = tema.colorScheme;
    final text = tema.textTheme;
    // Pengaturan sistem "teks tebal" ikut diukur (Text menerapkannya sendiri).
    final tebal = MediaQuery.boldTextOf(context)
        ? const TextStyle(fontWeight: FontWeight.bold)
        : null;
    TextStyle gaya(TextStyle? dasar, Color warna) =>
        (dasar ?? const TextStyle()).copyWith(color: warna).merge(tebal);
    return _UkuranJudul(
      gayaBesar: gaya(text.headlineMedium, scheme.onSurface),
      gayaKecil: gaya(text.titleMedium, scheme.onSurface),
      gayaSubjudul: gaya(text.bodyMedium, scheme.onSurfaceVariant),
      latar: scheme.surface,
      skala: MediaQuery.textScalerOf(context),
      arah: Directionality.of(context),
      aman: MediaQuery.paddingOf(context),
    );
  }

  final TextStyle gayaBesar;
  final TextStyle gayaKecil;
  final TextStyle gayaSubjudul;
  final Color latar;
  final TextScaler skala;
  final TextDirection arah;
  final EdgeInsets aman;

  /// Tinggi [teks] bila dibungkus selebar [lebar] (judul panjang atau huruf
  /// besar boleh beberapa baris, tidak dipotong).
  double ukur(String teks, TextStyle gaya, double lebar) {
    final pelukis = TextPainter(
      text: TextSpan(text: teks, style: gaya),
      textDirection: arah,
      textScaler: skala,
    )..layout(maxWidth: lebar);
    final tinggi = pelukis.height.ceilToDouble();
    pelukis.dispose();
    return tinggi;
  }
}

/// Latar kaca + judul besar yang tergulir ke balik bar ringkas.
class _KepalaJudul extends StatelessWidget {
  const _KepalaJudul({
    required this.judul,
    required this.subjudul,
    required this.gayaJudul,
    required this.gayaSubjudul,
    required this.padding,
    required this.tinggiBawah,
  });

  final String judul;
  final String? subjudul;
  final TextStyle gayaJudul;
  final TextStyle gayaSubjudul;
  final EdgeInsets padding;
  final double tinggiBawah;

  /// Ruang di bawah judul besar (sebelum isi halaman).
  static const jarakBawah = AppSizes.s;

  @override
  Widget build(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
    final sub = subjudul;
    return LayoutBuilder(
      builder: (context, batas) {
        // Daerah judul besar = di antara bar ringkas dan [bawah].
        final tinggiDaerah = batas.maxHeight - ukuran.minExtent;
        final tarikan = math.max(0.0, batas.maxHeight - ukuran.maxExtent);
        final skala =
            1 +
            SliverJudulBesar.pembesaranMaks *
                math.min(1, tarikan / SliverJudulBesar.tarikanPenuh);
        return Stack(
          children: [
            Positioned.fill(
              child: KacaBuram(
                aktif: ukuran.isScrolledUnder ?? false,
                garisBawah: true,
              ),
            ),
            // Judul besar dilepas begitu seluruhnya di balik bar, sehingga
            // pembaca layar hanya menemukan satu judul.
            if (tinggiDaerah > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: tinggiBawah,
                height: tinggiDaerah,
                // Dipotong di tepi bawah bar ringkas: judul masuk ke baliknya.
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.bottomLeft,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: Transform.scale(
                      scale: skala,
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: padding.copyWith(bottom: jarakBawah),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              header: true,
                              // Nama halaman bagi pembaca layar saat dibuka.
                              namesRoute: true,
                              child: Text(
                                judul,
                                key: SliverJudulBesar.kunciJudulBesar,
                                style: gayaJudul,
                              ),
                            ),
                            if (sub != null) ...[
                              const SizedBox(height: AppSizes.xs),
                              Text(sub, style: gayaSubjudul),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Judul kecil di tengah bar ringkas: tampil bila sisa judul besar yang
/// terlihat ≤ [batas].
class _JudulKecil extends StatelessWidget {
  const _JudulKecil({
    required this.judul,
    required this.gaya,
    required this.batas,
  });

  final String judul;
  final TextStyle gaya;
  final double batas;

  /// Jarak naik saat muncul, terhadap tinggi teksnya.
  static const _geser = Offset(0, 0.4);

  @override
  Widget build(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
    final tampil = ukuran.currentExtent - ukuran.minExtent <= batas;
    return AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.pendek),
      switchInCurve: AppMotion.kurva,
      switchOutCurve: AppMotion.kurva,
      transitionBuilder: (child, animasi) => FadeTransition(
        opacity: animasi,
        child: SlideTransition(
          position: Tween(begin: _geser, end: Offset.zero).animate(animasi),
          child: child,
        ),
      ),
      child: tampil
          ? Text(
              judul,
              key: SliverJudulBesar.kunciJudulKecil,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: gaya,
            )
          : const SizedBox.shrink(),
    );
  }
}
