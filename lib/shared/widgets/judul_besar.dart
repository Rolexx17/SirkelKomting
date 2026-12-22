import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'ketuk_mengecil.dart';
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
    this.kepala,
    this.judulRingkas,
    this.lebarIsi = AppSizes.maxContentWidth,
    this.halamanTab = false,
    this.bisaDisegarkan = false,
    this.paksaKaca = false,
    this.tinggiBar = kToolbarHeight,
    this.varianKaca = VarianKaca.tebal,
    this.tembusDiPuncak = false,
  });

  final String judul;
  final String? subjudul;

  /// null = tombol kembali bawaan (bertooltip) bila halaman bisa ditutup.
  final Widget? leading;
  final List<Widget>? actions;

  /// Bagian yang ikut menempel di bawah judul, misalnya TabBar, atau kolom
  /// cari + chip (Jelajah, Ruang materi).
  final PreferredSizeWidget? bawah;

  /// 9-C7: pengganti judul besar + subjudul (sapaan Beranda); null = teks
  /// [judul] biasa.
  final KepalaBesar? kepala;

  /// 9-C7: pengganti teks judul di bar ringkas (Beranda: avatar kecil +
  /// "Beranda"); null = teks [judul].
  final Widget? judulRingkas;

  /// P7: lebar isi halaman, agar judul sejajar dengannya; double.infinity =
  /// selebar layar (Beranda, Jelajah, Ruang materi yang berisi grid).
  final double lebarIsi;

  /// 9-J7: true = isi tab MainShell: tanpa tombol kembali/menu bawaan AppBar
  /// (Drawer yang terbuka tidak boleh memunculkan tombol kembali).
  final bool halamanTab;

  /// 9-J7: true bila halaman memakai SliverTarikSegarkan tepat di bawah judul:
  /// tarikan membuka celah untuk indikatornya, bukan memanjangkan bar.
  final bool bisaDisegarkan;

  /// 9-J7: tinggi bar ringkas. 0 = tanpa bar ringkas: judul besar tergulir
  /// habis dan hanya [bawah] yang menempel. Dipakai tab Jelajah & Materi di HP
  /// landscape, yang tingginya terlalu pendek untuk bar dua baris (nama tab
  /// tetap terlihat di rail).
  final double tinggiBar;

  /// 9-J7: kaca aktif walau judul belum lewat batasnya (NestedScrollView:
  /// isi tab sudah tergulir di belakang bar).
  final bool paksaKaca;

  /// 9-J8: ketebalan kaca bar setelah digulir (tipis untuk bar yang juga
  /// memuat kolom cari & chip).
  final VarianKaca varianKaca;

  /// 9-C8: true = di puncak bar tanpa latar sama sekali, sehingga gambar buram
  /// di belakang halaman (Beranda, Profil) terlihat; kaca muncul saat digulir.
  final bool tembusDiPuncak;

  /// Penanda judul besar & judul kecil di bar ringkas (dipakai test).
  static const kunciJudulBesar = ValueKey('judul-besar');
  static const kunciJudulKecil = ValueKey('judul-kecil');

  /// Pembesaran judul saat ditarik melewati atas: [pembesaranMaks] tercapai
  /// pada tarikan [tarikanPenuh] piksel.
  static const pembesaranMaks = 0.05;
  static const tarikanPenuh = 160.0;

  /// 9-C7: tinggi [teks] bergaya [gaya] bila dibungkus selebar [lebar] dan
  /// paling banyak [maksBaris] baris, mengikuti skala teks pengguna. Untuk
  /// menghitung [KepalaBesar.tinggi].
  static double ukurTeks(
    BuildContext context,
    String teks,
    TextStyle? gaya,
    double lebar, {
    int? maksBaris,
  }) =>
      _UkuranJudul.dari(context)
          .ukur(teks, gaya ?? const TextStyle(), lebar, maksBaris: maksBaris);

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
    // 9-J9: tombol kembali bawaan AppBar, dibungkus agar ikut membal.
    final kembali =
        widget.leading ??
        (!widget.halamanTab &&
                (ModalRoute.of(context)?.impliesAppBarDismissal ?? false)
            ? const KetukMengecil(child: BackButton())
            : null);
    return SliverLayoutBuilder(
      builder: (context, batas) {
        final lebar = batas.crossAxisExtent;
        final tersimpan = _barTersimpan;
        if (tersimpan != null && _lebarTersimpan == lebar) return tersimpan;
        _lebarTersimpan = lebar;
        return _barTersimpan = _bar(ukuran, lebar, kembali);
      },
    );
  }

  Widget _bar(_UkuranJudul ukuran, double lebar, Widget? kembali) {
    // P7: judul sejajar dengan isi yang dibatasi 560 px di layar lebar.
    final tepi =
        math.max(0.0, (lebar - widget.lebarIsi) / 2) + AppSizes.pagePadding;
    final padding = EdgeInsets.only(
      left: math.max(tepi, ukuran.aman.left + AppSizes.pagePadding),
      right: math.max(tepi, ukuran.aman.right + AppSizes.pagePadding),
    );
    final lebarTeks = math.max(0.0, lebar - padding.horizontal);
    final kepala = widget.kepala;
    final subjudul = kepala == null ? widget.subjudul : null;
    final tinggiJudul = kepala == null
        ? ukuran.ukur(widget.judul, ukuran.gayaBesar, lebarTeks)
        : kepala.tinggi(lebarTeks);
    final tinggiSubjudul = subjudul == null
        ? 0.0
        : AppSizes.xs + ukuran.ukur(subjudul, ukuran.gayaSubjudul, lebarTeks);
    final tinggiBawah = widget.bawah?.preferredSize.height ?? 0;

    return SliverAppBar(
      pinned: true,
      stretch: !widget.bisaDisegarkan,
      forceElevated: widget.paksaKaca,
      automaticallyImplyLeading: !widget.halamanTab,
      centerTitle: true,
      leading: kembali,
      actions: widget.actions,
      bottom: widget.bawah,
      toolbarHeight: widget.tinggiBar,
      expandedHeight:
          widget.tinggiBar +
          tinggiJudul +
          tinggiSubjudul +
          _KepalaJudul.jarakBawah +
          tinggiBawah,
      // Alfa 0 (bukan Colors.transparent) agar ikon status bar tetap mengikuti
      // terang-gelapnya surface; latar sebenarnya digambar KacaBuram.
      backgroundColor: ukuran.latar.withValues(alpha: 0),
      title: widget.tinggiBar == 0
          ? null
          : _JudulKecil(
              judul: widget.judul,
              pengganti: widget.judulRingkas,
              gaya: ukuran.gayaKecil,
              // Muncul saat sebagian besar judul besar sudah di balik bar.
              batas:
                  tinggiSubjudul +
                  _KepalaJudul.jarakBawah +
                  tinggiJudul * _porsiJudulTersisa,
            ),
      flexibleSpace: _KepalaJudul(
        judul: widget.judul,
        kepala: kepala?.isi,
        subjudul: subjudul,
        gayaJudul: ukuran.gayaBesar,
        gayaSubjudul: ukuran.gayaSubjudul,
        padding: padding,
        tinggiBawah: tinggiBawah,
        varianKaca: widget.varianKaca,
        tembusDiPuncak: widget.tembusDiPuncak,
      ),
    );
  }

  /// Porsi tinggi judul besar yang masih terlihat saat judul kecil muncul.
  static const _porsiJudulTersisa = 0.25;
}

/// 9-C7: isi judul besar buatan sendiri untuk [SliverJudulBesar.kepala]. Tinggi
/// SliverAppBar harus diketahui sebelum layout, jadi [tinggi] dihitung dari
/// lebar yang tersedia (lihat [SliverJudulBesar.ukurTeks]).
class KepalaBesar {
  const KepalaBesar({required this.tinggi, required this.isi});

  final double Function(double lebar) tinggi;
  final Widget isi;
}

/// 9-J7: halaman singkat berjudul besar dengan satu isi di tengah (data tidak
/// ditemukan, keadaan kosong satu halaman penuh). Isi bisa digulir di HP
/// landscape.
class HalamanJudulBesar extends StatelessWidget {
  const HalamanJudulBesar({
    super.key,
    required this.judul,
    required this.child,
    this.actions,
  });

  final String judul;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverJudulBesar(judul: judul, actions: actions),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.pagePadding),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 9-J7: halaman berjudul besar dengan TabBar yang menempel di bar kaca
/// (Sirkel saya, Simpanan). Judul besar tergulir bersama isi tab mana pun,
/// sedangkan TabBar tetap di tempatnya.
///
/// Pasang di bawah TabController (misalnya DefaultTabController). Setiap isi
/// [tab] berupa daftar sliver; posisi gulir masing-masing tab terjaga.
class HalamanTabJudulBesar extends StatelessWidget {
  const HalamanTabJudulBesar({
    super.key,
    required this.judul,
    required this.tabBar,
    required this.tab,
    this.actions,
    this.bisaDigeser = true,
  });

  final String judul;
  final PreferredSizeWidget tabBar;
  final List<Widget>? actions;

  /// Sliver isi setiap tab, urut tab.
  final List<List<Widget>> tab;

  /// false = pindah tab hanya lewat TabBar (geser mendatar dipakai isinya).
  final bool bisaDigeser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // P6: NestedScrollView menyambung guliran judul dengan guliran isi tab.
      body: NestedScrollView(
        headerSliverBuilder: (context, tergulir) => [
          // Tinggi bar yang menempel dititipkan ke setiap tab (injector di
          // bawah), sehingga isi mulai tepat di bawah bar lalu tergulir di
          // belakang kacanya.
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            sliver: SliverJudulBesar(
              judul: judul,
              actions: actions,
              bawah: tabBar,
              paksaKaca: tergulir,
            ),
          ),
        ],
        body: TabBarView(
          physics: bisaDigeser ? null : const NeverScrollableScrollPhysics(),
          children: [
            for (final (i, isi) in tab.indexed)
              // Builder: context di bawah NestedScrollView.
              Builder(
                builder: (context) => CustomScrollView(
                  key: PageStorageKey('$judul-$i'),
                  slivers: [
                    SliverOverlapInjector(
                      handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                        context,
                      ),
                    ),
                    ...isi,
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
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
  double ukur(String teks, TextStyle gaya, double lebar, {int? maksBaris}) {
    final pelukis = TextPainter(
      text: TextSpan(text: teks, style: gaya),
      textDirection: arah,
      textScaler: skala,
      maxLines: maksBaris,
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
    required this.kepala,
    required this.subjudul,
    required this.gayaJudul,
    required this.gayaSubjudul,
    required this.padding,
    required this.tinggiBawah,
    required this.varianKaca,
    required this.tembusDiPuncak,
  });

  final String judul;

  /// Pengganti judul & subjudul ([SliverJudulBesar.kepala]).
  final Widget? kepala;
  final String? subjudul;
  final TextStyle gayaJudul;
  final TextStyle gayaSubjudul;
  final EdgeInsets padding;
  final double tinggiBawah;
  final VarianKaca varianKaca;
  final bool tembusDiPuncak;

  /// Ruang di bawah judul besar (sebelum isi halaman).
  static const jarakBawah = AppSizes.s;

  @override
  Widget build(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
    final sub = subjudul;
    final isiKepala = kepala;
    // 9-J7: halaman yang bisa disegarkan tidak memanjangkan bar saat ditarik,
    // jadi tarikannya dibaca dari posisi gulir.
    final posisi = Scrollable.maybeOf(context)?.position;
    double skalaUntuk(double tarikan) =>
        1 +
        SliverJudulBesar.pembesaranMaks *
            math.min(1, math.max(0, tarikan) / SliverJudulBesar.tarikanPenuh);
    return LayoutBuilder(
      builder: (context, batas) {
        // Daerah judul besar = di antara bar ringkas dan [bawah].
        final tinggiDaerah = batas.maxHeight - ukuran.minExtent;
        final tarikanBar = batas.maxHeight - ukuran.maxExtent;
        Widget denganTarikan(Widget child) => posisi == null
            ? Transform.scale(
                scale: skalaUntuk(tarikanBar),
                alignment: Alignment.bottomLeft,
                child: child,
              )
            : AnimatedBuilder(
                animation: posisi,
                builder: (context, child) => Transform.scale(
                  scale: skalaUntuk(
                    math.max(tarikanBar, posisi.hasPixels ? -posisi.pixels : 0),
                  ),
                  alignment: Alignment.bottomLeft,
                  child: child,
                ),
                child: child,
              );
        return Stack(
          children: [
            Positioned.fill(
              child: KacaBuram(
                aktif: ukuran.isScrolledUnder ?? false,
                varian: varianKaca,
                warnaDiam: tembusDiPuncak
                    ? Theme.of(context).colorScheme.surface.withValues(alpha: 0)
                    : null,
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
                    child: denganTarikan(
                      Padding(
                        padding: padding.copyWith(bottom: jarakBawah),
                        child:
                            isiKepala ??
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Semantics(
                                  header: true,
                                  // Nama halaman bagi pembaca layar saat
                                  // dibuka.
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
    required this.pengganti,
    required this.gaya,
    required this.batas,
  });

  final String judul;

  /// Pengganti teks judul ([SliverJudulBesar.judulRingkas]).
  final Widget? pengganti;
  final TextStyle gaya;
  final double batas;

  /// Jarak naik saat muncul, terhadap tinggi teksnya.
  static const _geser = Offset(0, 0.4);

  @override
  Widget build(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
    final tampil = ukuran.currentExtent - ukuran.minExtent <= batas;
    final khusus = pengganti;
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
          ? khusus == null
                ? Text(
                    judul,
                    key: SliverJudulBesar.kunciJudulKecil,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: gaya,
                  )
                : KeyedSubtree(
                    key: SliverJudulBesar.kunciJudulKecil,
                    child: khusus,
                  )
          : const SizedBox.shrink(),
    );
  }
}
