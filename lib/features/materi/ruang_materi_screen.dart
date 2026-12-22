import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/materi.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/materi_card.dart';
import '../../state/materi_provider.dart';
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
  /// masuk dengan fade (0 = belum diganti, tanpa animasi).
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
  /// IndexedStack): isi DropdownMenu diganti dan grid masuk dengan fade.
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

  /// 7.1b a: saat kolom dropdown difokuskan dan keyboard tampil, halaman
  /// digulir agar kolom berada di sisi atas area yang terlihat, sehingga ruang
  /// di bawahnya cukup untuk menu.
  Future<void> _sejajarkanDropdown() async {
    final konteks = _kunciDropdown.currentContext;
    if (!mounted ||
        konteks == null ||
        _sedangMenyejajarkan ||
        !_fokusDropdown.hasFocus ||
        _tinggiKeyboard <= 0) {
      return;
    }
    final menuTerbuka = _menuDropdown.isOpen;
    _sedangMenyejajarkan = true;
    await Scrollable.ensureVisible(
      konteks,
      alignment: 0,
      duration: AppMotion.durasi(context, AppMotion.sedang),
      curve: AppMotion.kurva,
    );
    _sedangMenyejajarkan = false;
    if (!mounted) return;
    // MenuAnchor menutup menu saat halaman di belakangnya bergulir, jadi
    // menu dibuka lagi bila tadi sedang terbuka.
    if (menuTerbuka && !_menuDropdown.isOpen && _fokusDropdown.hasFocus) {
      _menuDropdown.open();
    }
    _perbaruiTinggiMenu();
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
    final ruangBawah = atasKeyboard - bawahKolom;
    final ruang = ruangBawah >= minimal ? ruangBawah : atasKolom - batasAtas;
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

  /// Filter global diganti, lalu grid baru masuk dengan fade. null = "Semua".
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
    // supaya kartu tidak overflow ketika ukuran huruf diperbesar
    // (9-E4b: satu sumber di MateriCard.tinggiKartu).
    final tinggiSel = MateriCard.tinggiKartu(context);

    // 9-C6: ruang bawah + tinggi bar navigasi kaca (padding bawah MediaQuery),
    // agar kartu terakhir bisa digulir ke atas bar.
    final ruangBawah =
        AppSizes.pagePadding + MediaQuery.paddingOf(context).bottom;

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
            // 8-E2: isi pertama tampil bertahap (judul → filter → kartu awal).
            sliver: SliverToBoxAdapter(
              child: ItemMasukBertahap(indeks: 0, child: _buildHeader(context)),
            ),
          ),
          SliverToBoxAdapter(
            child: ItemMasukBertahap(
              indeks: 1,
              child: _buildFilter(mataKuliah),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSizes.m)),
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
                  final kartu = MateriCard(
                    materi: hasil[i],
                    heroTag: MateriCard.tagSampul('ruang', hasil[i].id),
                    onTap: () => _bukaDetail(hasil[i]),
                  );
                  if (_versiGrid == 0) {
                    // Kartu-kartu awal ikut masuk bertahap saat tab pertama
                    // tampil; kartu berikutnya langsung.
                    return i < AppMotion.maksBertahap
                        ? ItemMasukBertahap(indeks: i + 2, child: kartu)
                        : kartu;
                  }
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
        Text(
          MateriStrings.judul,
          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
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
        // 9-E5: ChoiceChip (M3) karena hanya satu yang bisa dipilih.
        ChoiceChip(
          label: const Text(MateriStrings.semua),
          selected: materiProvider.tanpaFilter,
          onSelected: (_) => _pilih(null),
        ),
        const SizedBox(width: AppSizes.s),
        ChoiceChip(
          // 9-R1: disorot tur pengenalan (langkah "KRS saya").
          key: TurKunci.materiKrs,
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
      child: KeyedSubtree(
        key: _kunciDropdown,
        // 8-E2: kolom dropdown berbentuk pil (perilaku keyboard 7.1b tidak
        // berubah; hanya gaya garis tepi lewat Theme).
        child: Theme(
          data: _temaPil(Theme.of(context)),
          child: DropdownMenu<String>(
            controller: _mataKuliahController,
            menuController: _menuDropdown,
            // Dengan focusNode sendiri, TextField tetap bisa difokuskan saat
            // diketuk (canRequestFocus bawaan FocusNode = true).
            focusNode: _fokusDropdown,
            width: lebar,
            menuHeight: tinggiMenu,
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

  /// Tema dengan garis tepi kolom berbentuk pil (sudut setengah tinggi
  /// kolom), warna garis sama dengan tema aplikasi.
  static ThemeData _temaPil(ThemeData tema) {
    OutlineInputBorder pil(Color warna, double tebal) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(_radiusPil),
      borderSide: BorderSide(color: warna, width: tebal),
    );
    final scheme = tema.colorScheme;
    return tema.copyWith(
      inputDecorationTheme: tema.inputDecorationTheme.copyWith(
        border: pil(scheme.outline, 1),
        enabledBorder: pil(scheme.outline, 1),
        focusedBorder: pil(scheme.primary, 2),
      ),
    );
  }

  /// Setengah tinggi kolom (56) → ujung kolom membulat penuh.
  static const _radiusPil = AppSizes.searchBarHeight / 2;
}
