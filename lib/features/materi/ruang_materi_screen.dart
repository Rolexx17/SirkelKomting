import 'dart:math' as math;
import 'dart:ui' as ui show ClipOp;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/utils/responsive.dart';
import '../../shared/widgets/alas_kaca.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/materi_card.dart';
import '../../shared/widgets/pegas_terpilih.dart';
import '../../shared/widgets/reaksi_gulir.dart';
import '../../state/materi_provider.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/pintasan_maskot.dart';
import '../shell/main_shell.dart';
import '../sirkel/sirkel_layout.dart';
import '../tur/tur_kunci.dart';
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

class _RuangMateriScreenState extends State<RuangMateriScreen>
    with WidgetsBindingObserver {
  /// Naik setiap kali filter diganti; dipakai sebagai key kartu agar grid baru
  /// masuk bertahap (0 = belum diganti, tanpa animasi).
  int _versiGrid = 0;

  /// Isi kolom DropdownMenu mata kuliah; dikosongkan saat "Semua" atau
  /// "KRS saya" dipilih (hanya satu filter yang aktif).
  final _mataKuliahController = TextEditingController();

  /// Lebar maksimum DropdownMenu di layar lebar (satu baris dengan chip).
  static const _lebarDropdown = 320.0;

  /// Tanpa keyboard: tinggi menu = separuh tinggi layar, dijepit antara dua
  /// nilai ini (perilaku 7.1). [_tinggiMenuMaks] juga batas atas saat keyboard tampil.
  static const _tinggiMenuMin = 96.0;
  static const _tinggiMenuMaks = 280.0;

  /// Tinggi satu entri menu (MenuItemButton, kepadatan standar) dan padding
  /// vertikal panel menu (8 atas + 8 bawah) di Flutter 3.47.
  static const _tinggiEntriMenu = 48.0;
  static const _paddingMenu = 16.0;

  /// 9-J12: jarak menu dari kolomnya (di bawah maupun di atas kolom).
  static const _jarakMenu = AppSizes.xs;

  /// Saat keyboard tampil paling sedikit 2 entri harus terlihat.
  static const _entriMinimal = 2;

  // 7.1b: fokus, controller menu, dan key kolom dropdown dipakai untuk
  // menggulir kolom ke atas dan menghitung ruang menu saat keyboard tampil.
  final _fokusDropdown = FocusNode();
  final _menuDropdown = MenuController();
  final _kunciDropdown = GlobalKey();

  /// Tinggi menu saat keyboard tampil (dihitung setelah layout); null = belum.
  double? _tinggiMenuKeyboard;
  bool _sedangMenyejajarkan = false;

  /// 7-C1: provider yang didengarkan dan filter mata kuliah yang sedang
  /// tampil di DropdownMenu, agar perubahan filter dari luar (kartu "Mata
  /// kuliahmu" di Beranda → MainShell.bukaMateri) ikut mengisi kolom.
  late final MateriProvider _materi;
  String? _filterTampil;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fokusDropdown.addListener(_jadwalkanSejajar);
    // Filter disimpan global di MateriProvider, jadi saat tab dibuka lagi
    // kolom dropdown diisi ulang dengan mata kuliah yang masih aktif.
    _materi = context.read<MateriProvider>()..addListener(_ikutiFilter);
    _filterTampil = _materi.filterMataKuliah;
    _mataKuliahController.text = _filterTampil ?? '';
  }

  /// Filter diganti dari luar layar ini (Ruang Materi tetap terbangun di
  /// IndexedStack): isi DropdownMenu diganti dan grid masuk bertahap.
  /// Dipanggil listener provider, jadi tidak pernah terjadi saat build.
  void _ikutiFilter() {
    final filter = _materi.filterMataKuliah;
    if (filter == _filterTampil || !mounted) return;
    _filterTampil = filter;
    _mataKuliahController.text = filter ?? '';
    setState(() => _versiGrid++);
  }

  @override
  void dispose() {
    _materi.removeListener(_ikutiFilter);
    WidgetsBinding.instance.removeObserver(this);
    _fokusDropdown
      ..removeListener(_jadwalkanSejajar)
      ..dispose();
    _mataKuliahController.dispose();
    super.dispose();
  }

  /// Tinggi keyboard (logical pixel) dibaca dari View, karena Scaffold
  /// menghapus viewInsets dari MediaQuery body.
  double get _tinggiKeyboard {
    final view = View.of(context);
    return view.viewInsets.bottom / view.devicePixelRatio;
  }

  /// Keyboard muncul/hilang/berubah tinggi: hitung ulang ruang menu dan
  /// sejajarkan kolom bila sedang difokuskan.
  @override
  void didChangeMetrics() {
    if (!mounted) return;
    setState(() {});
    _jadwalkanSejajar();
    WidgetsBinding.instance.addPostFrameCallback((_) => _perbaruiTinggiMenu());
  }

  void _jadwalkanSejajar() {
    if (!_fokusDropdown.hasFocus || _sedangMenyejajarkan) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _sejajarkanDropdown());
  }

  /// 7.1b a: saat kolom dropdown difokuskan dan keyboard tampil, kolom berada
  /// di sisi atas area yang terlihat, sehingga ruang di bawahnya cukup untuk
  /// menu. 9-E7: kolom kini menempel di bar judul, jadi yang digulir habis
  /// adalah judul besar di atasnya.
  Future<void> _sejajarkanDropdown() async {
    final konteks = _kunciDropdown.currentContext;
    if (!mounted ||
        konteks == null ||
        _sedangMenyejajarkan ||
        !_fokusDropdown.hasFocus ||
        _tinggiKeyboard <= 0) {
      return;
    }
    final posisi = Scrollable.maybeOf(konteks)?.position;
    final bar = konteks
        .getInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    if (posisi != null && bar != null) {
      final tujuan = math.min(
        bar.maxExtent - bar.minExtent,
        posisi.maxScrollExtent,
      );
      if (posisi.pixels < tujuan) await _gulirKe(posisi, tujuan);
    }
    if (mounted) _perbaruiTinggiMenu();
  }

  Future<void> _gulirKe(ScrollPosition posisi, double tujuan) async {
    final durasi = AppMotion.durasi(context, AppMotion.sedang);
    final menuTerbuka = _menuDropdown.isOpen;
    _sedangMenyejajarkan = true;
    if (durasi == Duration.zero) {
      // animateTo tidak menerima durasi 0.
      posisi.jumpTo(tujuan);
    } else {
      await posisi.animateTo(tujuan, duration: durasi, curve: AppMotion.kurva);
    }
    _sedangMenyejajarkan = false;
    if (!mounted) return;
    // MenuAnchor menutup menu saat halaman di belakangnya bergulir, jadi
    // menu dibuka lagi bila tadi sedang terbuka.
    if (menuTerbuka && !_menuDropdown.isOpen && _fokusDropdown.hasFocus) {
      _menuDropdown.open();
    }
  }

  /// 7.1b b: tinggi menu saat keyboard tampil dihitung dari ruang nyata
  /// antara sisi bawah kolom dan sisi atas keyboard (maks [_tinggiMenuMaks]),
  /// dibulatkan ke bawah per entri agar tidak ada entri yang terpotong. Bila
  /// ruang di bawah kurang dari [_entriMinimal] entri, tinggi diambil dari
  /// ruang di ATAS kolom; menu yang tidak muat di bawah otomatis dibuka ke
  /// atas oleh MenuAnchor (lihat [_dropdown]).
  void _perbaruiTinggiMenu() {
    if (!mounted) return;
    final keyboard = _tinggiKeyboard;
    if (keyboard <= 0) {
      // Keyboard tertutup: kembali ke tinggi tanpa keyboard (lihat _dropdown).
      _tinggiMenuKeyboard = null;
      return;
    }
    final kotak = _kunciDropdown.currentContext?.findRenderObject();
    if (kotak is! RenderBox || !kotak.hasSize) return;

    final view = View.of(context);
    final tinggiEntri = _tinggiEntri(context);
    final minimal = tinggiEntri * _entriMinimal + _paddingMenu;
    final atasKolom = kotak.localToGlobal(Offset.zero).dy;
    final bawahKolom = atasKolom + kotak.size.height;
    final atasKeyboard =
        view.physicalSize.height / view.devicePixelRatio - keyboard;
    final batasAtas = view.padding.top / view.devicePixelRatio;
    final ruangBawah = atasKeyboard - bawahKolom - _jarakMenu;
    final ruang = ruangBawah >= minimal
        ? ruangBawah
        : atasKolom - batasAtas - _jarakMenu;
    final jumlah =
        ((math.min(ruang, _tinggiMenuMaks) - _paddingMenu) / tinggiEntri)
            .floor();
    final tinggi = math.max(_entriMinimal, jumlah) * tinggiEntri + _paddingMenu;
    if (tinggi != _tinggiMenuKeyboard) {
      setState(() => _tinggiMenuKeyboard = tinggi);
    }
  }

  /// Tinggi entri menu mengikuti kepadatan visual tema (desktop lebih rapat).
  static double _tinggiEntri(BuildContext context) =>
      _tinggiEntriMenu + Theme.of(context).visualDensity.baseSizeAdjustment.dy;

  /// Filter global diganti, lalu grid baru masuk bertahap. null = "Semua".
  void _pilih(String? mk) {
    _filterTampil = mk;
    context.read<MateriProvider>().aturFilter(mk);
    if (mk == null) {
      _mataKuliahController.clear();
    }
    setState(() => _versiGrid++);
  }

  void _pilihKrs(bool aktif) {
    _filterTampil = null;
    context.read<MateriProvider>().aturHanyaKrs(aktif);
    _mataKuliahController.clear();
    setState(() => _versiGrid++);
  }

  /// 9-E14: yang dikatakan maskot saat diketuk di Ruang materi.
  PintasanMaskot _pintasan() {
    final bacaan = _materi.materiTerakhirDibaca;
    return pintasanRuangMateri(
      bacaan: bacaan,
      bagian: bacaan == null ? 0 : _materi.bagianTerakhir(bacaan.id),
      materiTersimpan: _materi.tersimpan.length,
    );
  }

  @override
  Widget build(BuildContext context) => LingkupPintasan(
    hitung: _pintasan,
    jalankan: (tujuan) => jalankanTujuan(context, tujuan),
    sesiTerlihat: MainShell.maybeOf(context)?.sesiDiInfo,
    daftarKartu: true,
    child: _halaman(context),
  );

  Widget _halaman(BuildContext context) {
    // Dipantau di sini; isinya dibaca dari _materi di _daftar (builder itu
    // berjalan saat layout).
    context.watch<MateriProvider>();

    // 9-C6: ruang bawah + tinggi bar navigasi kaca (padding bawah MediaQuery),
    // agar kartu terakhir bisa digulir ke atas bar.
    final ruangBawah =
        AppSizes.pagePadding + MediaQuery.paddingOf(context).bottom;

    return SafeArea(
      // Tepi atas diurus SliverJudulBesar, tepi bawah oleh ruangBawah.
      top: false,
      bottom: false,
      // LayoutBuilder: lebar isi menentukan susunan (dan tinggi) filter yang
      // menempel di bar judul.
      child: LayoutBuilder(
        builder: (context, batas) =>
            _daftar(context, batas.maxWidth, ruangBawah),
      ),
    );
  }

  /// P6: CustomScrollView agar judul dan grid tergulir bersama, sedangkan
  /// filter tetap menempel di kepala halaman (9-E7).
  Widget _daftar(BuildContext context, double lebar, double ruangBawah) {
    // Filter: "Semua" menampilkan semuanya, chip lain hanya mata kuliah yang sama.
    final hasil = _materi.terfilter;

    // P7: kolom grid 2 (< 600), 3 (600–839), 4 (≥ 840).
    final kolom = Responsive.columns(
      context,
      compact: 2,
      medium: 3,
      expanded: 4,
    );

    // P7: tinggi sel = sampul + isi kartu dikali skala teks pengguna,
    // supaya kartu tidak overflow ketika ukuran huruf diperbesar
    // (9-E4b: satu sumber di MateriCard.tinggiKartu).
    final tinggiSel = MateriCard.tinggiKartu(context);

    // HP landscape terlalu pendek untuk bar tiga baris: bar ringkas ditiadakan
    // dan filter selalu satu baris (pola sama dengan Jelajah).
    final landscape = landscapeHp(context);
    final lebarIsi = lebar - AppSizes.pagePadding * 2;
    final satuBaris =
        landscape || Responsive.fromWidth(lebarIsi) != WindowSize.compact;

    return CustomScrollView(
      slivers: [
        SliverJudulBesar(
          judul: MateriStrings.judul,
          subjudul: MateriStrings.subjudul,
          halamanTab: true,
          tinggiBar: landscape ? 0 : kToolbarHeight,
          lebarIsi: double.infinity,
          bawah: PreferredSize(
            preferredSize: Size.fromHeight(
              // Tanpa bar ringkas: ruang untuk label kolom di garis tepinya.
              (landscape ? AppSizes.s : 0) +
                  _tinggiFilter(context, satuBaris: satuBaris) +
                  AppSizes.s,
            ),
            child: _buildFilter(
              context,
              // Pilihan dropdown hanya mata kuliah yang punya materi, urut abjad.
              _materi.daftarMataKuliah,
              atas: landscape ? AppSizes.s : 0,
              lebar: lebarIsi,
              satuBaris: satuBaris,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSizes.s)),
        if (hasil.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.pagePadding,
                AppSizes.pagePadding,
                ruangBawah,
              ),
              child: EmptyState(
                ikon: Icons.menu_book_outlined,
                title: MateriStrings.kosongJudul,
                message: _materi.hanyaKrs
                    ? MateriStrings.kosongKrsPesan
                    : MateriStrings.kosongPesan,
                // 7: keadaan kosong selalu punya aksi lanjutan.
                action: KetukMengecil(
                  child: OutlinedButton(
                    onPressed: () => _pilih(null),
                    child: const Text(MateriStrings.lihatSemuaMateri),
                  ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSizes.pagePadding,
              0,
              AppSizes.pagePadding,
              ruangBawah,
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
                final Widget kartu = MasukHalus(
                  // Key berganti setiap filter berubah → kartu masuk ulang
                  // dengan pudar + geser kecil bertahap (sama dengan Jelajah).
                  key: ValueKey((_versiGrid, hasil[i].id)),
                  aktif: _versiGrid > 0,
                  urutan: i,
                  child: MateriCard(
                    materi: hasil[i],
                    menuKonteks: true,
                    parallax: true,
                    // 9-E8: kartu membesar menjadi Detail materi.
                    onBuka: bukaDetailMateri,
                  ),
                );
                // Kartu-kartu awal ikut masuk bertahap saat tab pertama
                // tampil; kartu berikutnya langsung.
                // 9-E9: kartu bereaksi di tepi layar saat digulir.
                return ReaksiGulir(
                  child: _versiGrid == 0 && i < AppMotion.maksBertahap
                      ? ItemMasukBertahap(indeks: i + 1, child: kartu)
                      : kartu,
                );
              }, childCount: hasil.length),
            ),
          ),
      ],
    );
  }

  /// Tinggi satu baris chip dan kolom dropdown, mengikuti skala teks pengguna
  /// (tinggi bagian yang menempel harus diketahui sebelum layout).
  static double _tinggiChip(BuildContext context) => math.max(
    AppSizes.buttonHeight,
    MediaQuery.textScalerOf(context).scale(_tinggiTeksChip) + AppSizes.s * 2,
  );
  static double _tinggiKolom(BuildContext context) => math.max(
    AppSizes.searchBarHeight,
    MediaQuery.textScalerOf(context).scale(_tinggiTeksKolom) + AppSizes.m * 2,
  );
  static const _tinggiTeksChip = 20.0;
  static const _tinggiTeksKolom = 24.0;

  static double _tinggiFilter(BuildContext context, {required bool satuBaris}) {
    final chip = _tinggiChip(context);
    final kolom = _tinggiKolom(context);
    return satuBaris ? math.max(chip, kolom) : chip + AppSizes.s + kolom;
  }

  /// Chip "Semua" dan "KRS saya" + DropdownMenu mata kuliah (7-E3), menempel
  /// di bawah bar ringkas (9-E7). Layar sempit: chip satu baris, dropdown
  /// selebar konten di bawahnya; layar lebar: semuanya satu baris. Hanya satu
  /// filter yang aktif.
  Widget _buildFilter(
    BuildContext context,
    List<String> mataKuliah, {
    required double atas,
    required double lebar,
    required bool satuBaris,
  }) {
    final chip = SizedBox(
      height: _tinggiChip(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 9-E5: ChoiceChip (M3) karena hanya satu yang bisa dipilih.
          PegasTerpilih(
            terpilih: _materi.tanpaFilter,
            child: ChoiceChip(
              label: const Text(MateriStrings.semua),
              selected: _materi.tanpaFilter,
              onSelected: (_) => _pilih(null),
            ),
          ),
          const SizedBox(width: AppSizes.s),
          PegasTerpilih(
            terpilih: _materi.hanyaKrs,
            child: ChoiceChip(
              // 9-R1: disorot tur pengenalan (langkah "KRS saya").
              key: TurKunci.materiKrs,
              label: const Text(MateriStrings.krsSaya),
              selected: _materi.hanyaKrs,
              // Mengetuk lagi saat aktif mengembalikan ke "Semua".
              onSelected: _pilihKrs,
            ),
          ),
        ],
      ),
    );
    Widget kolom(double lebarKolom) => SizedBox(
      height: _tinggiKolom(context),
      child: Align(
        alignment: Alignment.topLeft,
        child: _dropdown(mataKuliah, lebar: lebarKolom),
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        atas,
        AppSizes.pagePadding,
        AppSizes.s,
      ),
      // Satu Flex untuk kedua susunan: chip berkunci tur (GlobalKey) tidak
      // berpindah induk saat layar diputar.
      child: Flex(
        direction: satuBaris ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: satuBaris
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          chip,
          SizedBox(
            width: satuBaris ? AppSizes.m : null,
            height: satuBaris ? null : AppSizes.s,
          ),
          if (satuBaris)
            // Flexible: dropdown memakai sisa lebar, paling lebar 320.
            Flexible(
              child: LayoutBuilder(
                builder: (context, sisa) =>
                    kolom(math.min(_lebarDropdown, sisa.maxWidth)),
              ),
            )
          else
            kolom(lebar),
        ],
      ),
    );
  }

  /// P11 (Menu): DropdownMenu yang bisa diketik untuk mencari mata kuliah
  /// (enableFilter). Kolom bisa difokuskan saat diketuk karena memakai
  /// [_fokusDropdown] sendiri; saat difokuskan dan keyboard tampil, kolom
  /// digulir ke atas dan tinggi menu dihitung dari ruang nyata di atas
  /// keyboard (7.1b). Memilih mata kuliah mematikan "KRS saya".
  Widget _dropdown(List<String> mataKuliah, {required double lebar}) {
    final media = MediaQuery.of(context);
    final view = View.of(context);
    final keyboardTampil = _tinggiKeyboard > 0;
    // Tanpa keyboard: separuh tinggi layar (perilaku 7.1 tetap).
    final tinggiMenu = keyboardTampil
        ? _tinggiMenuKeyboard ??
              _tinggiEntri(context) * _entriMinimal + _paddingMenu
        : (media.size.height / 2)
              .clamp(_tinggiMenuMin, _tinggiMenuMaks)
              .toDouble();

    // 7.1b: Scaffold menghapus viewInsets (keyboard) dari MediaQuery body,
    // padahal menu DropdownMenu (OverlayPortal) mewarisi MediaQuery dari
    // sini. viewInsets & padding asli dari View dikembalikan agar penempatan
    // menu bawaan Flutter (MenuAnchor) tahu letak keyboard: menu tetap di atas
    // keyboard dan dipindah ke atas kolom bila di bawah tidak muat.
    return MediaQuery(
      data: media.copyWith(
        viewInsets: EdgeInsets.fromViewPadding(
          view.viewInsets,
          view.devicePixelRatio,
        ),
        padding: EdgeInsets.fromViewPadding(
          view.padding,
          view.devicePixelRatio,
        ),
      ),
      // 8-E2: kolom dropdown berbentuk pil (perilaku keyboard 7.1b tidak
      // berubah; hanya gaya garis tepi lewat Theme).
      child: Theme(
        key: _kunciDropdown,
        data: _temaPil(Theme.of(context), context.kacaIsi),
        // 9-E16: alas kaca di belakang kolomnya.
        child: AlasBelakang(
          sasaran: SasaranAlas.kolom,
          bentuk: context.kacaIsi.kapsul,
          child: DropdownMenu<String>(
            controller: _mataKuliahController,
            menuController: _menuDropdown,
            // Dengan focusNode sendiri, TextField tetap bisa difokuskan saat
            // diketuk (canRequestFocus bawaan FocusNode = true).
            focusNode: _fokusDropdown,
            width: lebar,
            menuHeight: tinggiMenu,
            alignmentOffset: const Offset(0, _jarakMenu),
            label: const Text(MateriStrings.labelMataKuliah),
            leadingIcon: const Icon(Icons.menu_book_outlined),
            enableFilter: true,
            // Tanpa padding atas: kolom yang sudah disejajarkan ke sisi atas
            // tidak digeser lagi oleh EditableText saat mengetik (geseran
            // halaman menutup menu).
            scrollPadding: const EdgeInsets.fromLTRB(
              AppSizes.pagePadding,
              0,
              AppSizes.pagePadding,
              AppSizes.pagePadding,
            ),
            onSelected: (mk) {
              if (mk != null) _pilih(mk);
            },
            dropdownMenuEntries: [
              for (final mk in mataKuliah)
                DropdownMenuEntry(value: mk, label: mk),
            ],
          ),
        ),
      ),
    );
  }

  /// Tema dengan garis tepi kolom berbentuk pil (sudut setengah tinggi kolom).
  /// 9-C19: garis cahayanya sama dengan kolom cari Jelajah, bukan garis abu-abu;
  /// saat difokuskan tetap garis primary. "Kurangi transparansi": garis outline.
  static ThemeData _temaPil(ThemeData tema, BahanIsi bahan) {
    final scheme = tema.colorScheme;
    final tanpaCahaya = bahan.terang.withValues(alpha: 0);
    _TepiKolomKaca pil(BorderSide garis, Color terang) => _TepiKolomKaca(
      borderRadius: BorderRadius.circular(_radiusPil),
      borderSide: garis,
      terang: terang,
    );
    final biasa = bahan.solid
        ? pil(BorderSide(color: scheme.outline), tanpaCahaya)
        : pil(BorderSide.none, bahan.terang);
    return tema.copyWith(
      inputDecorationTheme: tema.inputDecorationTheme.copyWith(
        border: biasa,
        enabledBorder: biasa,
        focusedBorder: pil(
          BorderSide(color: scheme.primary, width: 2),
          tanpaCahaya,
        ),
      ),
    );
  }

  /// Setengah tinggi kolom (56) → ujung kolom membulat penuh.
  static const _radiusPil = AppSizes.searchBarHeight / 2;
}

/// 9-C19: tepi kolom isian dari garis cahaya kaca isi ([BentukKaca]), seperti
/// kolom cari. [borderSide] tetap bisa dipakai (garis fokus), dan keduanya
/// berganti dengan pudar. Celah untuk label yang naik ke garis tepi tetap ada.
class _TepiKolomKaca extends OutlineInputBorder {
  const _TepiKolomKaca({
    super.borderSide,
    super.borderRadius,
    super.gapPadding,
    required this.terang,
  });

  final Color terang;

  @override
  _TepiKolomKaca copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => _TepiKolomKaca(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
    terang: terang,
  );

  @override
  _TepiKolomKaca scale(double t) => _TepiKolomKaca(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
    gapPadding: gapPadding * t,
    terang: terang,
  );

  static _TepiKolomKaca _antara(_TepiKolomKaca a, _TepiKolomKaca b, double t) =>
      _TepiKolomKaca(
        borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
        borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
        gapPadding: b.gapPadding,
        terang: Color.lerp(a.terang, b.terang, t)!,
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is _TepiKolomKaca ? _antara(a, this, t) : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is _TepiKolomKaca ? _antara(this, b, t) : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    if (terang.a > 0) {
      canvas.save();
      if (gapStart != null && gapExtent > 0 && gapPercentage > 0) {
        // Celah yang sama dengan OutlineInputBorder.
        final lebar = (gapExtent + gapPadding * 2) * gapPercentage;
        final awal = textDirection == TextDirection.rtl
            ? gapStart + gapPadding - lebar
            : gapStart - gapPadding;
        canvas.clipRect(
          Rect.fromLTWH(
            rect.left + math.max(0, awal),
            rect.top - AppSizes.xs,
            lebar,
            AppSizes.s,
          ),
          clipOp: ui.ClipOp.difference,
        );
      }
      BentukKaca(
        borderRadius: borderRadius,
        terang: terang,
      ).paint(canvas, rect, textDirection: textDirection);
      canvas.restore();
    }
    if (borderSide.style == BorderStyle.none) return;
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }

  @override
  bool operator ==(Object other) =>
      super == other && other is _TepiKolomKaca && other.terang == terang;

  @override
  int get hashCode => Object.hash(super.hashCode, terang);
}
