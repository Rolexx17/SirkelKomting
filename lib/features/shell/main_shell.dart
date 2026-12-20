import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../beranda/beranda_screen.dart';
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

  /// MainShell yang sedang terpasang (yang terakhir dibuat); null bila tidak
  /// ada. Dipakai halaman di luar pohon MainShell, misalnya Panduan pengguna
  /// (7-C2), untuk kembali ke tab tertentu lewat "Coba sekarang".
  static MainShellState? get terpasang => MainShellState._terpasang;

  /// 7.4: dari halaman route di atas MainShell (Notifikasi, Simpanan, Sirkel
  /// Saya, Detail, Panduan), tutup halaman-halaman itu lalu jalankan [aksi]
  /// pada MainShell, misalnya `(shell) => shell.bukaJelajah()`.
  /// Bila MainShell tidak terpasang (halaman dibuka langsung): kembali satu
  /// halaman bila bisa; bila tidak bisa, halaman diganti MainShell di tab
  /// [tabCadangan] (null = tetap di halaman ini).
  static void kembaliKeShell(
    BuildContext context,
    void Function(MainShellState shell) aksi, {
    int? tabCadangan,
  }) {
    final navigator = Navigator.of(context);
    final shell = terpasang;
    if (shell == null || !shell.mounted) {
      if (navigator.canPop()) {
        navigator.pop();
      } else if (tabCadangan != null) {
        navigator.pushReplacementNamed(AppRoutes.home, arguments: tabCadangan);
      }
      return;
    }
    final ruteShell = ModalRoute.of(shell.context);
    navigator.popUntil((rute) => rute == ruteShell || rute.isFirst);
    aksi(shell);
  }

  @override
  State<MainShell> createState() => MainShellState();
}

/// State MainShell. Dibuat publik supaya [pindahTab] bisa dipanggil layar anak.
class MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;

  // GlobalKey membuat IndexedStack (beserta state setiap tab) dipindahkan, bukan
  // dibuat ulang, saat layout berganti antara NavigationBar dan NavigationRail.
  final _kunciIsi = GlobalKey();

  /// 9-C1: Scaffold MainShell (ponsel & layar lebar), untuk menutup drawer
  /// lewat tombol kembali.
  final _kunciScaffold = GlobalKey<ScaffoldState>();

  // Setiap kali nilainya naik, key Jelajah berubah sehingga JelajahScreen dibuat
  // ulang dengan kata kunci/mata kuliah baru (bukaJelajah). Data sirkel sendiri
  // sudah diperbarui lewat SirkelProvider.
  int _versiJelajah = 0;

  /// Kata kunci awal SearchBar Jelajah saat Jelajah dibuat ulang.
  String _kataKunciJelajah = '';

  /// Filter mata kuliah awal Jelajah (InputChip, 7-J2); null = tanpa filter.
  String? _mataKuliahJelajah;

  // 8-C1: ikon outlined saat tidak terpilih, ikon terisi saat terpilih,
  // sehingga tab aktif terbaca dari bentuknya, bukan hanya warnanya.
  static const _ikon = [
    Icons.home_outlined,
    Icons.explore_outlined,
    Icons.menu_book_outlined,
    Icons.person_outline,
  ];
  static const _ikonTerpilih = [
    Icons.home,
    Icons.explore,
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

  /// Tinggi minimum rail (menu + logo + 4 tujuan berlabel, dengan ruang
  /// cadangan). Bila layar lebih pendek (misalnya landscape 800×360), rail
  /// digulir sehingga tidak overflow. Sejak 7-J1 tombol Buat sirkel tidak lagi
  /// di rail, tetapi FAB di Jelajah.
  static const _tinggiMinimumRail = 488.0;

  int get indexAktif => _index;

  static MainShellState? _terpasang;

  @override
  void initState() {
    super.initState();
    _terpasang = this;
    // 6-R4: akun yang baru mendaftar langsung mendapat tur pengenalan, dimulai
    // setelah frame pertama MainShell selesai digambar.
    if (context.read<AuthProvider>().akunBaru) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) mulaiTur(context, shell: this);
      });
    }
  }

  /// Key tujuan navigasi yang disorot tur pengenalan (null = tidak disorot).
  /// 9-R1: Jelajah ikut disorot (langkah "Ketuk tab Jelajah").
  static GlobalKey? _kunciTur(int index) => switch (index) {
    MainShell.tabJelajah => TurKunci.navJelajah,
    MainShell.tabMateri => TurKunci.navMateri,
    MainShell.tabProfil => TurKunci.navProfil,
    _ => null,
  };

  /// 9-R1: key ikon & label destinasi rail yang disorot tur (Jelajah, Materi,
  /// Profil); null = tidak disorot.
  static (GlobalKey, GlobalKey)? _kunciTurRail(int index) => switch (index) {
    MainShell.tabJelajah => (
      TurKunci.navJelajahRail,
      TurKunci.navJelajahRailLabel,
    ),
    MainShell.tabMateri => (
      TurKunci.navMateriRail,
      TurKunci.navMateriRailLabel,
    ),
    MainShell.tabProfil => (
      TurKunci.navProfilRail,
      TurKunci.navProfilRailLabel,
    ),
    _ => null,
  };

  @override
  void dispose() {
    if (identical(_terpasang, this)) _terpasang = null;
    super.dispose();
  }

  void pindahTab(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  /// Pindah ke tab Jelajah dengan SearchBar berisi [kataKunci] dan/atau filter
  /// [mataKuliah] (InputChip), misalnya saat kartu "Mata kuliahmu" di Beranda
  /// diketuk (7-J2). Jelajah dibuat ulang agar isian awalnya terpakai.
  void bukaJelajah({String kataKunci = '', String? mataKuliah}) {
    setState(() {
      _kataKunciJelajah = kataKunci;
      _mataKuliahJelajah = mataKuliah;
      _versiJelajah++;
      _index = MainShell.tabJelajah;
    });
  }

  /// 7-C1: pindah ke tab Materi dengan filter [mataKuliah] di MateriProvider
  /// (null = semua materi). Ruang Materi mengikuti filter itu walau sudah
  /// terbangun di IndexedStack: DropdownMenu terisi, "KRS saya" mati.
  void bukaMateri({String? mataKuliah}) {
    context.read<MateriProvider>().aturFilter(mataKuliah);
    pindahTab(MainShell.tabMateri);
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
          child: JelajahScreen(
            kataKunciAwal: _kataKunciJelajah,
            mataKuliahAwal: _mataKuliahJelajah,
          ),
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
      return _denganTombolKembali(
        Scaffold(
          key: _kunciScaffold,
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
                  selectedIcon: IkonNavTerpilih(_ikonTerpilih[i]),
                  label: _label[i],
                ),
            ],
          ),
        ),
      );
    }

    return _denganTombolKembali(
      Scaffold(
        key: _kunciScaffold,
        drawer: drawer,
        body: Row(
          children: [
            _rail(tampilLabel: ukuran == WindowSize.expanded),
            const VerticalDivider(width: 1),
            Expanded(child: isi),
          ],
        ),
      ),
    );
  }

  /// 9-C1: tombol kembali Android. Dari tab selain Beranda → pindah ke
  /// Beranda; di Beranda → perilaku sistem (keluar aplikasi). Drawer yang
  /// terbuka selalu ditutup lebih dulu.
  Widget _denganTombolKembali(Widget isi) => PopScope(
    canPop: _index == MainShell.tabBeranda,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      final scaffold = _kunciScaffold.currentState;
      if (scaffold != null && scaffold.isDrawerOpen) {
        scaffold.closeDrawer();
        return;
      }
      pindahTab(MainShell.tabBeranda);
    },
    child: isi,
  );

  Widget _rail({required bool tampilLabel}) {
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
                  // 8-C4: logo digambar dari kode (sama dengan Splash & Drawer).
                  const LogoSirkel(ukuran: _ukuranLogo),
                  const SizedBox(height: AppSizes.s),
                ],
              ),
              destinations: [
                for (var i = 0; i < _ikon.length; i++)
                  NavigationRailDestination(
                    // Ikon Jelajah/Materi/Profil diberi key agar bisa disorot
                    // tur pengenalan (9-R1); ikon terpilih dibuat terpisah
                    // supaya key tidak dobel.
                    icon: switch (_kunciTurRail(i)) {
                      (final ikon, _) => KeyedSubtree(
                        key: ikon,
                        child: Icon(_ikon[i]),
                      ),
                      null => Icon(_ikon[i]),
                    },
                    selectedIcon: IkonNavTerpilih(_ikonTerpilih[i]),
                    // 6.3b: label juga diberi key agar sorotan tur mencakup
                    // seluruh destinasi (ikon + label).
                    label: Text(_label[i], key: _kunciTurRail(i)?.$2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 8-C1: ikon tab terpilih yang muncul dengan skala singkat (0,8 → 1, kurva
/// pegas). NavigationBar/Rail menukar widget `icon` ↔ `selectedIcon` saat tab
/// berganti, jadi ikon ini dibuat baru setiap kali tab dipilih dan animasinya
/// berjalan sekali lalu berhenti (0 ms bila animasi dimatikan).
class IkonNavTerpilih extends StatelessWidget {
  const IkonNavTerpilih(this.ikon, {super.key});

  final IconData ikon;

  static const _skalaAwal = 0.8;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: _skalaAwal, end: 1),
      duration: AppMotion.durasi(context, AppMotion.panjang),
      curve: AppMotion.kurvaPegas,
      builder: (context, skala, child) =>
          Transform.scale(scale: skala, child: child),
      child: Icon(ikon),
    );
  }
}
