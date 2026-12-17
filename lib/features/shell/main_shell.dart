import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/app_user.dart';
import '../../shared/widgets/app_logo.dart';
import '../../state/auth_provider.dart';
import '../beranda/beranda_screen.dart';
import '../buat_sirkel/buka_buat_sirkel.dart';
import '../jelajah/jelajah_screen.dart';
import '../materi/ruang_materi_screen.dart';
import '../profil/profil_screen.dart';
import '../tur/tur_kunci.dart';
import '../tur/tur_pengenalan.dart';
import 'app_drawer.dart';
import 'shell_strings.dart';

/// Kerangka utama setelah masuk: empat tab (Beranda, Jelajah, Materi, Profil)
/// dengan NavigationBar di ponsel atau NavigationRail di layar lebar.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = tabBeranda});

  /// Tab yang aktif saat MainShell pertama kali dibuka.
  final int initialIndex;

  static const tabBeranda = 0, tabJelajah = 1, tabMateri = 2, tabProfil = 3;

  /// State MainShell terdekat, agar layar anak bisa memindahkan tab, misalnya
  /// `MainShell.maybeOf(context)?.pindahTab(MainShell.tabJelajah)`.
  static MainShellState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<MainShellState>();

  @override
  State<MainShell> createState() => MainShellState();
}

/// State MainShell. Dibuat publik supaya [pindahTab] bisa dipanggil layar anak.
class MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  // GlobalKey membuat IndexedStack (beserta state setiap tab) dipindahkan, bukan
  // dibuat ulang, saat layout berganti antara NavigationBar dan NavigationRail.
  final _kunciIsi = GlobalKey();

  // Setiap kali nilainya naik, key Jelajah berubah sehingga JelajahScreen dibuat
  // ulang dengan kata kunci baru (bukaJelajah). Data sirkel sendiri sudah
  // diperbarui lewat SirkelProvider.
  int _versiJelajah = 0;

  /// Kata kunci awal SearchBar Jelajah saat Jelajah dibuat ulang.
  String _kataKunciJelajah = '';

  static const _ikon = [
    Icons.home,
    Icons.search,
    Icons.menu_book,
    Icons.person,
  ];
  static const _label = [
    ShellStrings.beranda,
    ShellStrings.jelajah,
    ShellStrings.materi,
    ShellStrings.profil,
  ];

  static const _ukuranLogo = 40.0;

  /// Tinggi minimum rail (menu + logo + FAB + 4 tujuan berlabel). Bila layar
  /// lebih pendek (misalnya landscape 800×360), rail digulir sehingga tidak overflow.
  static const _tinggiMinimumRail = 488.0;

  int get indexAktif => _index;

  @override
  void initState() {
    super.initState();
    // 6-R4: akun yang baru mendaftar langsung mendapat tur pengenalan, dimulai
    // setelah frame pertama MainShell selesai digambar.
    if (context.read<AuthProvider>().akunBaru) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) mulaiTur(context, shell: this);
      });
    }
  }

  /// Key tujuan navigasi yang disorot tur pengenalan (null = tidak disorot).
  static GlobalKey? _kunciTur(int index) => switch (index) {
    MainShell.tabMateri => TurKunci.navMateri,
    MainShell.tabProfil => TurKunci.navProfil,
    _ => null,
  };

  void pindahTab(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  /// Pindah ke tab Jelajah dengan SearchBar berisi [kataKunci], misalnya saat
  /// mata kuliah di carousel Beranda diketuk. Jelajah dibuat ulang agar kata kunci terpakai.
  void bukaJelajah({String kataKunci = ''}) {
    setState(() {
      _kataKunciJelajah = kataKunci;
      _versiJelajah++;
      _index = MainShell.tabJelajah;
    });
  }

  Future<void> _bukaBuatSirkel() async {
    // bukaBuatSirkel memeriksa status mentor; form hanya terbuka untuk mentor.
    final dibuka = await bukaBuatSirkel(context);
    // Kata kunci dikosongkan supaya sirkel yang baru dibuat pasti terlihat.
    if (dibuka && mounted) bukaJelajah();
  }

  @override
  Widget build(BuildContext context) {
    // P6: IndexedStack membangun keempat tab sekali dan hanya menampilkan satu,
    // sehingga posisi scroll dan isian setiap tab tetap terjaga saat berpindah.
    final isi = IndexedStack(
      key: _kunciIsi,
      index: _index,
      children: [
        // Semua tab boleh const: datanya dibaca dari Provider (context.watch),
        // jadi tab ikut diperbarui saat data berubah tanpa perlu dibuat ulang.
        const BerandaScreen(),
        KeyedSubtree(
          key: ValueKey(_versiJelajah),
          child: JelajahScreen(kataKunciAwal: _kataKunciJelajah),
        ),
        const RuangMateriScreen(),
        const ProfilScreen(),
      ],
    );

    // P7: lebar layar dibaca lewat Responsive (MediaQuery.sizeOf).
    // < 600 → NavigationBar di bawah; ≥ 600 → NavigationRail di kiri.
    final ukuran = context.windowSize;
    // P9: Drawer yang sama untuk ponsel (dibuka dari ikon menu Beranda) dan
    // layar lebar (dibuka dari ikon menu di NavigationRail).
    final drawer = AppDrawer(shell: this);
    if (ukuran == WindowSize.compact) {
      return Scaffold(
        drawer: drawer,
        body: isi,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: pindahTab,
          destinations: [
            for (var i = 0; i < _ikon.length; i++)
              NavigationDestination(
                key: _kunciTur(i),
                icon: Icon(_ikon[i]),
                label: _label[i],
              ),
          ],
        ),
      );
    }

    return Scaffold(
      drawer: drawer,
      body: Row(
        children: [
          _rail(tampilLabel: ukuran == WindowSize.expanded),
          const VerticalDivider(width: 1),
          Expanded(child: isi),
        ],
      ),
    );
  }

  Widget _rail({required bool tampilLabel}) {
    // Tombol Buat sirkel hanya untuk mentor yang sudah disetujui (6-C4).
    final mentor = context.select<AuthProvider, bool>(
      (a) => a.statusMentor == StatusMentor.mentor,
    );
    return SafeArea(
      right: false,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: SizedBox(
            height: math.max(constraints.maxHeight, _tinggiMinimumRail),
            child: NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: pindahTab,
              // P7: ≥ 840 label selalu tampil; 600–839 cukup ikon agar hemat ruang.
              labelType: tampilLabel
                  ? NavigationRailLabelType.all
                  : NavigationRailLabelType.none,
              leading: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Builder: context di bawah Scaffold agar openDrawer ditemukan.
                  Builder(
                    builder: (context) => IconButton(
                      tooltip: ShellStrings.menu,
                      icon: const Icon(Icons.menu),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  const SizedBox(height: AppSizes.s),
                  const AppLogo(size: _ukuranLogo),
                  // FAB "Buat sirkel" hanya relevan di tab Jelajah (mockup
                  // 16_tablet) dan hanya untuk mentor.
                  if (mentor && _index == MainShell.tabJelajah) ...[
                    const SizedBox(height: AppSizes.m),
                    FloatingActionButton(
                      elevation: 0,
                      tooltip: ShellStrings.buatSirkel,
                      onPressed: _bukaBuatSirkel,
                      child: const Icon(Icons.add),
                    ),
                  ],
                  const SizedBox(height: AppSizes.s),
                ],
              ),
              destinations: [
                for (var i = 0; i < _ikon.length; i++)
                  NavigationRailDestination(
                    // Ikon Materi diberi key agar bisa disorot tur pengenalan;
                    // ikon terpilih dibuat terpisah supaya key tidak dobel.
                    icon: i == MainShell.tabMateri
                        ? KeyedSubtree(
                            key: TurKunci.navMateriRail,
                            child: Icon(_ikon[i]),
                          )
                        : Icon(_ikon[i]),
                    selectedIcon: Icon(_ikon[i]),
                    // 6.3b: label Materi juga diberi key agar sorotan tur
                    // mencakup seluruh destinasi (ikon + label).
                    label: Text(
                      _label[i],
                      key: i == MainShell.tabMateri
                          ? TurKunci.navMateriRailLabel
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
