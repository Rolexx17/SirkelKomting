import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import 'bar_mengambang.dart';
import 'jalur_status.dart';
import 'masuk_bertahap.dart';
import 'rumah_maskot.dart';

/// 9-C6: judul halaman gaya iOS untuk CustomScrollView (pengganti AppBar).
///
/// - Di puncak: bar ringkas kosong (tombol kembali & aksi saja) dan judul
///   besar rata kiri + [subjudul] di bawahnya.
/// - Digulir (9-C18): barnya tidak berlatar, jadi isi terlihat sampai ke tepi
///   atas layar. Judul besar menghilang selagi tergulir ke balik tombol, lalu
///   judul ringkasnya membal keluar di kapsul kaca di tengah ([KapsulJudul]) dan
///   tombolnya menjadi kaca ([TombolBar]). Isi yang lewat di baliknya larut ke
///   dalam latar halaman ([JalurStatus]).
/// - Dengan [bawah] (9-C19): kepalanya menyatu dengan halaman. Isi larut sebelum
///   sampai ke kolom cari, filter, atau TabBar yang menempel, jadi tidak ada panel
///   di belakangnya. 9-C29: judul ringkas & tombolnya tetap kapsul dan kaca yang
///   sama dengan halaman lain, tepat di atas kolom itu.
/// - Ditarik melewati atas (pantul): judul besar membesar tipis, maks 5%.
/// - 9-C16: maskot tinggal di kanan baris judul besar ([RumahMaskot]). Selagi
///   judulnya lewat ia mengecil, lalu pindah ke kiri judul ringkas. 9-C28: tidak
///   di tab yang maskotnya tinggal di rail ([MaskotDiRail]).
///
/// Dasar: Apple HIG — kontinuitas ruang: pengguna selalu tahu sedang di
/// halaman mana, dan isi mendapat ruang penuh saat digulir.
///
/// Letakkan sebagai sliver PERTAMA. Judul tetap header bagi pembaca layar, dan
/// selalu hanya satu yang dibacakan: judul besar atau kapsulnya.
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
  });

  final String judul;
  final String? subjudul;

  /// null = tombol kembali bawaan (bertooltip) bila halaman bisa ditutup. Tombol
  /// di sini & di [actions] dibungkus [TombolBar].
  final Widget? leading;
  final List<Widget>? actions;

  /// Bagian yang ikut menempel di bawah judul, misalnya TabBar, atau kolom
  /// cari + chip (Jelajah, Ruang materi).
  final PreferredSizeWidget? bawah;

  /// 9-C7: pengganti judul besar + subjudul (sapaan Beranda); null = teks
  /// [judul] biasa.
  final KepalaBesar? kepala;

  /// 9-C7: pengganti teks judul di bar ringkas (Beranda tanpa maskot: avatar
  /// kecil + "Beranda"); null = teks [judul].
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

  /// 9-J7: jalur digambar walau judul belum lewat batasnya (NestedScrollView: isi
  /// tab sudah tergulir di belakang bar). Judul besarnya tetap di depan jalur itu.
  final bool paksaKaca;

  /// Jarak di atas & di bawah [bawah] ke bagian bar lainnya.
  static const sisipBawah = AppSizes.xs;

  /// Penanda judul besar & judul kecil di bar ringkas (dipakai test).
  static const kunciJudulBesar = ValueKey('judul-besar');
  static const kunciJudulKecil = ValueKey('judul-kecil');

  /// Penanda [bawah] yang menempel (dipakai test).
  static const kunciBawah = ValueKey('judul-bawah');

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

  /// 9-C18: kapan judul besar dianggap lewat; dibaca semua bagian bar.
  final _ambang = AmbangBar();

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
    final maskot = context.maskotDiJudul;
    // 9-J9: tombol kembali bawaan AppBar, dibungkus agar ikut membal.
    // 9-C18: menjadi kaca saat digulir.
    final kembali =
        widget.leading ??
        (!widget.halamanTab &&
                (ModalRoute.of(context)?.impliesAppBarDismissal ?? false)
            ? const TombolBar(child: BackButton())
            : null);
    return SliverLayoutBuilder(
      builder: (context, batas) {
        final lebar = batas.crossAxisExtent;
        final tersimpan = _barTersimpan;
        if (tersimpan != null && _lebarTersimpan == lebar) return tersimpan;
        _lebarTersimpan = lebar;
        return _barTersimpan = _bar(ukuran, lebar, kembali, maskot: maskot);
      },
    );
  }

  Widget _bar(
    _UkuranJudul ukuran,
    double lebar,
    Widget? kembali, {
    required bool maskot,
  }) {
    // P7: judul sejajar dengan isi yang dibatasi 560 px di layar lebar.
    final tepi =
        math.max(0.0, (lebar - widget.lebarIsi) / 2) + AppSizes.pagePadding;
    final padding = EdgeInsets.only(
      left: math.max(tepi, ukuran.aman.left + AppSizes.pagePadding),
      right: math.max(tepi, ukuran.aman.right + AppSizes.pagePadding),
    );
    // 9-C16: teksnya berhenti sebelum maskot.
    final ruangMaskot = maskot ? RumahMaskot.besar + AppSizes.sm : 0.0;
    final lebarTeks = math.max(0.0, lebar - padding.horizontal - ruangMaskot);
    final kepala = widget.kepala;
    final subjudul = kepala == null ? widget.subjudul : null;
    final tinggiJudul = kepala == null
        ? ukuran.ukur(widget.judul, ukuran.gayaBesar, lebarTeks)
        : kepala.tinggi(lebarTeks);
    final tinggiSubjudul = subjudul == null
        ? 0.0
        : AppSizes.xs + ukuran.ukur(subjudul, ukuran.gayaSubjudul, lebarTeks);
    // Judul satu baris tanpa subjudul sedikit lebih pendek daripada maskotnya.
    final ruangBawah = math.max(
      _KepalaJudul.jarakBawah,
      maskot ? RumahMaskot.besar - tinggiJudul - tinggiSubjudul : 0.0,
    );
    final bawah = widget.bawah;
    final menempel = bawah == null
        ? null
        : PreferredSize(
            preferredSize: Size.fromHeight(
              bawah.preferredSize.height + SliverJudulBesar.sisipBawah * 2,
            ),
            child: Padding(
              key: SliverJudulBesar.kunciBawah,
              padding: const EdgeInsets.symmetric(
                vertical: SliverJudulBesar.sisipBawah,
              ),
              child: bawah,
            ),
          );
    final tinggiBawah = menempel?.preferredSize.height ?? 0;
    final dasar = tinggiSubjudul + ruangBawah;
    _ambang.atur(
      muncul: dasar + tinggiJudul * _porsiMuncul,
      hilang: dasar + tinggiJudul * _porsiHilang,
    );

    final bar = SliverAppBar(
      pinned: true,
      stretch: !widget.bisaDisegarkan,
      forceElevated: widget.paksaKaca,
      automaticallyImplyLeading: !widget.halamanTab,
      centerTitle: true,
      leading: kembali,
      actions: widget.actions,
      // 9-C18: jarak kapsul judul ke tombol di sampingnya; bayangan tombol &
      // kapsulnya tidak dipotong di tepi bar.
      titleSpacing: AppSizes.s,
      clipBehavior: Clip.none,
      bottom: menempel,
      toolbarHeight: widget.tinggiBar,
      expandedHeight:
          widget.tinggiBar +
          tinggiJudul +
          tinggiSubjudul +
          ruangBawah +
          tinggiBawah,
      // Alfa 0 (bukan Colors.transparent) agar ikon status bar tetap mengikuti
      // terang-gelapnya surface.
      backgroundColor: ukuran.latar.withValues(alpha: 0),
      title: widget.tinggiBar == 0
          ? null
          : _JudulKecil(
              judul: widget.judul,
              pengganti: widget.judulRingkas,
              gaya: ukuran.gayaKecil,
            ),
      flexibleSpace: _KepalaJudul(
        judul: widget.judul,
        kepala: kepala?.isi,
        subjudul: subjudul,
        gayaJudul: ukuran.gayaBesar,
        gayaSubjudul: ukuran.gayaSubjudul,
        padding: padding,
        ruangMaskot: ruangMaskot,
        ruangBawah: ruangBawah,
        tinggiJudul: tinggiJudul,
        tinggiBawah: tinggiBawah,
        berbar: widget.tinggiBar > 0,
        menyatu: menempel != null,
      ),
    );
    return LingkupBar(ambang: _ambang, child: bar);
  }

  /// Porsi tinggi judul besar yang masih di bawah bar saat judul ringkas muncul,
  /// dan saat ia hilang lagi (9-C18: berbeda, lihat [AmbangBar]).
  static const _porsiMuncul = 0.25;
  static const _porsiHilang = 0.6;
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

/// 9-J7: halaman berjudul besar dengan TabBar yang menempel di bawah bar
/// (Sirkel saya, Simpanan). Judul besar tergulir bersama isi tab mana pun,
/// sedangkan TabBar tetap di tempatnya ([TabTersegmen]), dan isi tab larut di
/// bawahnya (9-C19).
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

/// Judul besar yang tergulir ke balik tombol, dan jalur di belakang semuanya.
class _KepalaJudul extends StatelessWidget {
  const _KepalaJudul({
    required this.judul,
    required this.kepala,
    required this.subjudul,
    required this.gayaJudul,
    required this.gayaSubjudul,
    required this.padding,
    required this.ruangMaskot,
    required this.ruangBawah,
    required this.tinggiJudul,
    required this.tinggiBawah,
    required this.berbar,
    required this.menyatu,
  });

  final String judul;

  /// Pengganti judul & subjudul ([SliverJudulBesar.kepala]).
  final Widget? kepala;
  final String? subjudul;
  final TextStyle gayaJudul;
  final TextStyle gayaSubjudul;
  final EdgeInsets padding;

  /// Lebar di kanan teks untuk maskot; 0 = tanpa maskot.
  final double ruangMaskot;

  /// Ruang di bawah judul besar (sebelum isi halaman), paling sedikit
  /// [jarakBawah].
  final double ruangBawah;
  final double tinggiJudul;
  final double tinggiBawah;

  /// true = ada bar ringkas berisi tombol di atas judul besarnya.
  final bool berbar;

  /// 9-C19: true = ada kolom cari, filter, atau TabBar yang menempel, jadi isi
  /// larut sebelum sampai ke tepi bawahnya.
  final bool menyatu;

  static const jarakBawah = AppSizes.s;

  /// 9-C18: teks setinggi [tinggi] yang sudah masuk [masuk] px ke balik tombol
  /// mulai menghilang setelah [_awalPudar], dan habis saat [_porsiHabis] tinggi-
  /// nya sudah masuk: tepat saat judul ringkasnya muncul.
  static double _pudar(double masuk, double tinggi) => tinggi <= 0
      ? 1
      : (1 -
                (masuk - _awalPudar) /
                    math.max(1, tinggi * _porsiHabis - _awalPudar))
            .clamp(0.0, 1.0);
  static const _awalPudar = 6.0;
  static const _porsiHabis = 1 - _SliverJudulBesarState._porsiMuncul;

  @override
  Widget build(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
    final sub = subjudul;
    final isiKepala = kepala;
    final aman = MediaQuery.paddingOf(context);
    final lewat = LingkupBar.judulLewat(context);
    final tergulir = LingkupBar.tergulir(context);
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
        // Sejauh ini isinya sudah masuk ke balik tombol.
        final masuk = ukuran.maxExtent - ukuran.minExtent - tinggiDaerah;
        return Stack(
          // Jalurnya memudar sampai di bawah tepi bar.
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: JalurStatus(
                tampil: tergulir,
                penuh: menyatu
                    ? batas.maxHeight - aman.top
                    : JalurStatus.penuhBar,
                pudar: JalurStatus.pudarBar,
              ),
            ),
            // Judul besar dilepas begitu seluruhnya di balik tombol, dan tidak
            // dibacakan selama judul ringkasnya tampil.
            if (tinggiDaerah > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: tinggiBawah,
                height: tinggiDaerah,
                child: ExcludeSemantics(
                  excluding: lewat,
                  // Tidak dipotong: teksnya menghilang sebelum sampai ke jam.
                  child: OverflowBox(
                    alignment: Alignment.bottomLeft,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: denganTarikan(
                      // P6: Stack. Teksnya menentukan ukuran, maskot di kanannya.
                      Stack(
                        fit: StackFit.passthrough,
                        clipBehavior: Clip.none,
                        children: [
                          _teks(isiKepala, sub, masuk, ukuran),
                          if (ruangMaskot > 0)
                            Positioned(
                              top: math.max(
                                0.0,
                                (tinggiJudul - RumahMaskot.besar) / 2,
                              ),
                              right: padding.right,
                              child: _maskot(
                                masuk,
                                dihuni: !lewat,
                                tombolKaca: tergulir,
                              ),
                            ),
                        ],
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

  /// Rumah maskot yang ikut mengecil & menghilang bersama judulnya.
  Widget _maskot(
    double masuk, {
    required bool dihuni,
    required bool tombolKaca,
  }) {
    final maju = tinggiJudul <= 0
        ? 0.0
        : (masuk / (tinggiJudul * _porsiHabis)).clamp(0.0, 1.0);
    final skala = lerpDouble(1, RumahMaskot.kecil / RumahMaskot.besar, maju)!;
    // 9-R21: "z"-nya boleh naik ke area sentuh kosong tombol di atasnya, tetapi
    // tidak sampai ke ikonnya, juga selagi judulnya tergulir ke sana.
    final keBar =
        math.max(0.0, (tinggiJudul - RumahMaskot.besar) / 2) +
        RumahMaskot.besar * (1 - skala) / 2 -
        masuk;
    return Opacity(
      opacity: _pudar(masuk, tinggiJudul),
      child: Transform.scale(
        scale: skala,
        child: RumahMaskot(
          tampil: dihuni,
          ruangTanda: berbar && !tombolKaca
              ? ((keBar + _ruangTanda) / skala).clamp(0.0, _ruangTanda)
              : null,
        ),
      ),
    );
  }

  /// Dari tepi bawah bar ke ikon tombolnya (24 px, di tengah), dikurangi sela
  /// 2 px.
  static const _ruangTanda = (kToolbarHeight - 24) / 2 - 2;

  /// Judul besar + subjudul, atau penggantinya.
  Widget _teks(
    Widget? isiKepala,
    String? sub,
    double masuk,
    FlexibleSpaceBarSettings ukuran,
  ) {
    return Padding(
      padding: padding.copyWith(
        right: padding.right + ruangMaskot,
        bottom: ruangBawah,
      ),
      child: isiKepala != null
          ? Opacity(opacity: _pudar(masuk, tinggiJudul), child: isiKepala)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: _pudar(masuk, tinggiJudul),
                  child: Semantics(
                    header: true,
                    // Nama halaman bagi pembaca layar saat dibuka.
                    namesRoute: true,
                    child: Text(
                      judul,
                      key: SliverJudulBesar.kunciJudulBesar,
                      style: gayaJudul,
                    ),
                  ),
                ),
                if (sub != null) ...[
                  const SizedBox(height: AppSizes.xs),
                  Opacity(
                    opacity: _pudar(
                      masuk - tinggiJudul - AppSizes.xs,
                      ukuran.maxExtent -
                          ukuran.minExtent -
                          tinggiJudul -
                          AppSizes.xs -
                          ruangBawah,
                    ),
                    child: Text(sub, style: gayaSubjudul),
                  ),
                ],
              ],
            ),
    );
  }
}

/// Judul ringkas di kapsul kaca di tengah bar, setelah judul besarnya lewat.
class _JudulKecil extends StatelessWidget {
  const _JudulKecil({
    required this.judul,
    required this.pengganti,
    required this.gaya,
  });

  final String judul;

  /// Pengganti teks judul ([SliverJudulBesar.judulRingkas]).
  final Widget? pengganti;
  final TextStyle gaya;

  @override
  Widget build(BuildContext context) {
    final khusus = pengganti;
    final lewat = LingkupBar.judulLewat(context);
    return KapsulJudul(
      tampil: lewat,
      awalan: context.maskotDiJudul
          ? RumahMaskot(ukuran: RumahMaskot.kecil, tampil: lewat)
          : null,
      child: khusus == null
          ? Text(
              judul,
              key: SliverJudulBesar.kunciJudulKecil,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: gaya,
            )
          : KeyedSubtree(key: SliverJudulBesar.kunciJudulKecil, child: khusus),
    );
  }
}
