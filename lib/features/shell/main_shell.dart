import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import '../../routes/gambar_latar.dart';
import '../../shared/widgets/isi_dari_bawah.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kaca_cair.dart';
import '../../shared/widgets/kendali_maskot.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/latar_buram.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../../shared/widgets/pil_meleleh.dart';
import '../../shared/widgets/reaksi_maskot.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/sembunyikan_maskot.dart';
import '../../shared/widgets/snack_bar_urungkan.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../beranda/beranda_screen.dart';
import '../jelajah/jelajah_screen.dart';
import '../maskot/pintasan_maskot.dart';
import '../materi/pembaca_materi_screen.dart';
import '../materi/ruang_materi_screen.dart';
import '../profil/profil_screen.dart';
import '../profil/widgets/semua_lencana_sheet.dart';
import '../sirkel_saya/widgets/sesi_sheet.dart';
import '../tur/tur_kunci.dart';
import '../tur/tur_pengenalan.dart';
import 'app_drawer.dart';
import 'info_singkat.dart';
import 'kapsul_info.dart';
import 'ke_atas.dart';
import 'rumah_rail.dart';
import 'shell_strings.dart';
import 'tetesan_tab.dart';

/// Kerangka utama setelah masuk: empat tab (Beranda, Jelajah, Materi, Profil)
/// dengan NavigationBar di ponsel atau NavigationRail di layar lebar.
///
/// 9-C8 ("Liquid Glass"): NavigationBar & NavigationRail tetap komponen
/// Material-nya, tetapi berada di dalam kapsul kaca yang mengambang, dengan
/// satu pil penanda yang meluncur "meleleh" ke tab yang dipilih. Di ponsel
/// kapsulnya mengecil (ikon saja) saat isi digulir ke bawah. 9-C18: di ponsel
/// pil itu berlensa selama berpindah atau diseret ([TetesanTab]).
///
/// 9-C11: di ponsel, satu info singkat ([PemantauInfo], [KapsulInfo]) tampil
/// tepat di atas kapsul itu. Kabar notifikasi baru datang dari maskot, di atas
/// layar (BannerKabar, 9-C16).
///
/// 9-C28: di layar ber-rail maskotnya tinggal di rail ([RumahRail]), satu untuk
/// keempat tab.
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
class MainShellState extends State<MainShell> with TickerProviderStateMixin {
  late int _index = widget.initialIndex;

  /// 9-C6: kemunculan isi tab (fade-through): 0 = baru berganti, 1 = diam.
  late final AnimationController _masukTab = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _pudarTab = CurvedAnimation(
    parent: _masukTab,
    curve: AppMotion.kurvaMelambat,
  );
  late final Animation<double> _skalaTab = Tween<double>(
    begin: AppMotion.skalaTab,
    end: 1,
  ).animate(_pudarTab);

  /// 9-C8: 0 = kapsul navigasi penuh, 1 = ramping (ikon saja).
  late final AnimationController _kapsul = AnimationController(
    vsync: this,
    duration: AppMotion.kapsul,
  );
  bool _kapsulRamping = false;

  /// true selama guliran berasal dari jari pengguna (bukan lompatan program,
  /// misalnya tur yang menggulir elemen ke tengah layar).
  bool _diseret = false;

  /// Jarak gulir searah sejak arah terakhir berganti (positif = ke bawah).
  double _jarakSearah = 0;

  /// Tinggi kapsul ramping (ikon saja), jaraknya dari tepi layar, dan
  /// pengecilan lebar di setiap sisi saat ramping. Tinggi penuhnya: lihat
  /// [_tinggiPenuh].
  static const _tinggiRamping = 52.0;
  static const _jarakKapsul = AppSizes.m;
  static const _susutSisi = 28.0;

  /// Jarak ikon ke label di NavigationBar.
  static const _jarakLabel = 4.0;

  /// 9-C13: kapsul bersudut 28 dan pil bersudut 24: sepusat, karena jarak
  /// keduanya 4. Sisi bawah pil jadi mendatar tepat di bawah label.
  static const _bentukKapsul = KacaBuram.bentukLembar;
  static const _bentukPil = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusM)),
  );
  static const _jarakPil = EdgeInsets.symmetric(
    horizontal: 2,
    vertical: AppSizes.xs,
  );

  /// 9-C10: tinggi satu baris label tab pada skala 1.
  static const _tinggiLabel = 16.0;

  /// 9-C13: label tab membesar sampai [_skalaLabelMaks] saja. Di 360 px
  /// "Beranda" pada skala 1,3 selebar 64 px, sedangkan pilnya 78 px: di atas
  /// batas ini sudut teksnya pasti kurang dari 4 px dari sudut pil.
  /// NavigationBar sendiri membatasi pembesarannya di [_skalaBar].
  static const _skalaLabelMaks = 1.15;
  static const _skalaBar = 1.3;

  /// Ruang di bawah & di atas label agar setiap sudut teksnya ≥ 4 px dari garis
  /// tepi pil: di skala 1, dan tambahannya di [_skalaLabelMaks].
  static const _ruangLabel = 6.0;
  static const _ruangLabelBesar = 5.0;

  /// Skala teks pengguna untuk label tab: 1 sampai [_skalaLabelMaks].
  static double _skalaLabel(BuildContext context) =>
      (MediaQuery.textScalerOf(context).scale(_tinggiLabel) / _tinggiLabel)
          .clamp(1.0, _skalaLabelMaks);

  /// Pengali ukuran huruf label agar hasilnya tidak melewati [_skalaLabelMaks].
  static double _kecilkanLabel(BuildContext context) {
    final skala =
        MediaQuery.textScalerOf(context).scale(_tinggiLabel) / _tinggiLabel;
    return math.min(1, _skalaLabelMaks / math.min(skala, _skalaBar));
  }

  /// Tinggi satu baris label (dibulatkan ke atas).
  static double _barisLabel(BuildContext context) =>
      (_tinggiLabel * _skalaLabel(context)).ceilToDouble();

  /// Tinggi kapsul penuh: ikon, satu baris label, dan ruangnya.
  static double _tinggiPenuh(BuildContext context) {
    final lebih = (_skalaLabel(context) - 1) / (_skalaLabelMaks - 1);
    return _tinggiRamping +
        _barisLabel(context) +
        _ruangLabel +
        _ruangLabelBesar * lebih;
  }

  /// Jarak gulir sebelum kapsul mengecil / kembali, dan rentang gulir minimum.
  static const _jarakMengecil = 24.0;
  static const _jarakKembali = 12.0;
  static const _rentangMinimum = 160.0;

  /// 9-C11: kunci info yang disembunyikan pengguna selama MainShell terpasang.
  final _infoDisembunyikan = <String>{};

  /// 9-R12: true selama tur berjalan (diatur mulaiTur).
  bool _turBerjalan = false;

  /// Ukuran pil di rail = indikator NavigationRail Material 3.
  static const _pilRail = Size(56, 32);

  /// 9-C9: letak pil saat jari menyeretnya di atas kapsul (null = tidak).
  final _seretPil = ValueNotifier<double?>(null);

  /// 9-C18: tab terdekat dari jari selama menyeret, untuk getarnya.
  int? _tabSeret;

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

  /// 9-E14: chip "KRS saya" menyala saat Jelajah dibuat ulang.
  bool _krsJelajah = false;

  /// 9-J14: info singkat yang sedang tampil di atas kapsul tab.
  InfoSingkat? _infoTampil;

  /// 9-J14: true bila info singkat sudah menampilkan sesi [sirkelId], atau
  /// pengguna menyembunyikannya (sembunyikan = tidak mau diingatkan lagi).
  bool sesiDiInfo(String sirkelId) =>
      (_infoTampil?.jenis == JenisInfo.sesi && _infoTampil?.id == sirkelId) ||
      _infoDisembunyikan.contains('${JenisInfo.sesi.name}-$sirkelId');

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

  /// 9-C28: pintasan setiap tab, untuk maskot di rail.
  final _pintasanTab = [for (final _ in _label) PenampungPintasan()];

  /// 9-C30: isi setiap tab, untuk menemukan gulirannya.
  final _kunciTab = [
    for (final label in _label) GlobalKey(debugLabel: 'tab-$label'),
  ];

  /// 9-C28: true selama rail yang memegang rumah maskot; diputuskan di
  /// [_kerangka].
  bool _maskotDiRail = false;

  /// 9-C8: ikon setiap tujuan rail, diukur untuk meletakkan pil penanda.
  final _kunciIkonRail = [
    for (final label in _label) GlobalKey(debugLabel: 'ikon-rail-$label'),
  ];

  /// 9-C10: ukuran bagian rail, untuk memilih susunan yang muat tanpa digulir
  /// (lihat [_rail]).
  static const _tinggiMenu = 48.0;
  static const _tinggiMenuPendek = 44.0;
  static const _tinggiTujuan = 44.0;
  static const _jarakTujuan = 4.0;
  static const _jarakTujuanBerlabel = 12.0;

  /// 9-R11: selubung isi tab selama berganti (dipakai test).
  static const kunciSelubung = ValueKey('selubung-tab');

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
        if (mounted) _turAkunBaru();
      });
    }
  }

  /// 9-R24: setelah turnya ditutup, dengan cara apa pun, maskotnya menawarkan
  /// avatar. Hanya di sini, jadi tur yang diputar ulang dari Menu tidak
  /// menawarkannya lagi.
  Future<void> _turAkunBaru() async {
    await mulaiTur(context, shell: this);
    if (!mounted || context.read<AuthProvider>().akunBaru) return;
    KendaliMaskot.bersama.saatMenawarkan?.call(pintasanPilihAvatar);
  }

  /// 9-R12: dipanggil mulaiTur saat tur dimulai dan ditutup. Selama tur tidak
  /// ada info singkat, sehingga yang disorot hanya tab & isi layarnya.
  void aturTur({required bool berjalan}) {
    if (!mounted || berjalan == _turBerjalan) return;
    setState(() => _turBerjalan = berjalan);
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

  /// 9-J11: tepi kaca cair tidak membelok selama Drawer terbuka.
  void _saatDrawer(bool terbuka) => KacaCair.terhalang.value = terbuka;

  @override
  void dispose() {
    if (identical(_terpasang, this)) _terpasang = null;
    // Setelah frame ini: pendengarnya tidak boleh dibangun ulang di tengah
    // pelepasan.
    if (KacaCair.terhalang.value) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => KacaCair.terhalang.value = false,
      );
    }
    _seretPil.dispose();
    _kapsul.dispose();
    _pudarTab.dispose();
    _masukTab.dispose();
    super.dispose();
  }

  /// 9-C8: mengecilkan/mengembalikan kapsul navigasi. Tidak pernah mengecil
  /// bila gerak dikurangi atau pembaca layar aktif. Langsung ke ukuran akhir
  /// bila MainShell tertutup route lain (tur mengukur letak tab saat itu).
  void _aturKapsul({required bool ramping}) {
    final lama = AppMotion.durasi(context, AppMotion.kapsul);
    final boleh =
        lama != Duration.zero &&
        !(MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    final tujuan = ramping && boleh;
    if (tujuan == _kapsulRamping) return;
    _kapsulRamping = tujuan;
    final terlihat = ModalRoute.of(context)?.isCurrent ?? true;
    if (!boleh || !terlihat) {
      _kapsul.value = tujuan ? 1 : 0;
      return;
    }
    _kapsul.animateTo(tujuan ? 1 : 0, curve: AppMotion.kurvaMelambat);
  }

  /// Digulir ke bawah → kapsul mengecil; ke atas sedikit atau sampai puncak →
  /// penuh lagi. Dasar: isi menjadi fokus, navigasi kembali begitu dicari.
  bool _pantauGulir(ScrollNotification n) {
    final posisi = n.metrics;
    if (posisi.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification) {
      _diseret = n.dragDetails != null;
      _jarakSearah = 0;
      return false;
    }
    if (n is! ScrollUpdateNotification || !_diseret) return false;
    if (posisi.pixels <= posisi.minScrollExtent + AppSizes.s ||
        posisi.maxScrollExtent - posisi.minScrollExtent < _rentangMinimum) {
      _jarakSearah = 0;
      _aturKapsul(ramping: false);
      return false;
    }
    // Pantulan di ujung bawah bukan guliran ke atas.
    if (posisi.pixels >= posisi.maxScrollExtent) return false;
    final geser = n.scrollDelta ?? 0;
    if (geser == 0) return false;
    _jarakSearah = _jarakSearah.sign == geser.sign
        ? _jarakSearah + geser
        : geser;
    if (_jarakSearah >= _jarakMengecil) {
      _aturKapsul(ramping: true);
    } else if (_jarakSearah <= -_jarakKembali) {
      _aturKapsul(ramping: false);
    }
    return false;
  }

  void pindahTab(int index) {
    _aturKapsul(ramping: false);
    if (index == _index) return;
    // 9-E10: Urungkan milik tab sebelumnya tidak ikut terbawa.
    tutupSnackBarUrungkan(context);
    setState(() => _index = index);
    _putarMasukTab();
    // 9-R16: maskot di tab baru menoleh ke arah tab itu.
    KendaliMaskot.bersama.reaksi(
      ReaksiMaskot.pindahTab,
      sasaran: _letakTab(index),
    );
  }

  /// Perkiraan letak tab ke-[index] di layar: di bar bawah, atau di rail kiri
  /// (setelah ikon menu).
  Offset _letakTab(int index) {
    // 9-C28: dari rail, ia menoleh lurus ke ikon di bawahnya.
    if (_maskotDiRail) {
      final ikon = KendaliMaskot.titikTengah(
        _kunciIkonRail[index].currentContext,
      );
      if (ikon != null) return ikon;
    }
    final layar = MediaQuery.sizeOf(context);
    return context.windowSize == WindowSize.compact
        ? Offset(layar.width * (index + 0.5) / _ikon.length, layar.height)
        : Offset(0, layar.height * (index + 1.5) / (_ikon.length + 1));
  }

  /// 9-C6: ketukan pengguna di bar/rail: getar ringan sekali per pergantian
  /// tab. 9-C30: tab yang sedang terbuka menggulir halamannya ke puncak; saringan
  /// & isiannya tetap. Pembaca layar memakai tindakan yang sama.
  void _ketukTab(int index) {
    if (index == _index) {
      _keAtas();
      return;
    }
    AppHaptik.ringan();
    pindahTab(index);
  }

  void _keAtas() {
    final tab = _kunciTab[_index].currentContext;
    if (tab == null) return;
    KendaliMaskot.bersama.tutupKartu?.call();
    if (!KeAtas.gulir(tab)) return;
    AppHaptik.ringan();
    _aturKapsul(ramping: false);
  }

  /// 9-C9: jari menahan & menyeret di atas kapsul (selebar [lebar]) → tetesannya
  /// mengikuti jari, lalu mendarat di tab terdekat (ala iOS 26). Ketukan biasa
  /// tetap ditangani NavigationBar. 9-C18: getar ringan setiap melewati satu tab.
  void _seretKe(double x, double lebar) {
    if (lebar <= 0) return;
    final letak = (x / lebar * _ikon.length - 0.5).clamp(
      0.0,
      _ikon.length - 1.0,
    );
    final tab = letak.round();
    if (tab != (_tabSeret ?? _index)) AppHaptik.ringan();
    _tabSeret = tab;
    _seretPil.value = letak;
  }

  void _seretLepas({bool batal = false}) {
    _tabSeret = null;
    final letak = _seretPil.value;
    if (letak == null) return;
    _seretPil.value = null;
    final tab = letak.round();
    // Getarnya sudah saat tab itu dicapai.
    if (!batal && tab != _index) pindahTab(tab);
  }

  /// 9-C11: info singkat diketuk → hal yang diringkasnya.
  Future<void> _ketukInfo(InfoSingkat info) async {
    switch (info.jenis) {
      case JenisInfo.berlangsung:
        final sirkel = context.read<SirkelProvider>().cari(info.id);
        if (sirkel == null) return;
        await showSesiSheet(context, sirkel: sirkel, sesi: sirkel.sesi);
      case JenisInfo.pengajuan:
        if (_index != MainShell.tabProfil) _ketukTab(MainShell.tabProfil);
      case JenisInfo.sesi:
        await Navigator.of(context)
            .pushNamed(AppRoutes.detailSirkel, arguments: info.id);
      case JenisInfo.bacaan:
        await bukaPembacaMateri(context, info.id);
      case JenisInfo.lencana:
        await jalankanAksiLencana(context, info.id);
    }
  }

  /// 9-C6: isi tab baru muncul sambil membesar 0,98 → 1. IndexedStack
  /// tidak dibangun ulang, jadi posisi gulir & isian tab tetap terjaga.
  /// Dasar: Apple HIG Motion — gerak singkat yang menandai isi berganti.
  ///
  /// Langsung tampil bila animasi dimatikan, atau bila MainShell sedang
  /// tertutup route lain (tur): tur mengukur posisi elemen pada frame yang
  /// sama, jadi isi tab harus sudah berada di posisi akhirnya.
  void _putarMasukTab() {
    final lama = AppMotion.durasi(context, AppMotion.sedang);
    final terlihat = ModalRoute.of(context)?.isCurrent ?? true;
    if (lama == Duration.zero || !terlihat) {
      _masukTab.value = 1;
      return;
    }
    _masukTab
      ..duration = lama
      ..forward(from: 0);
  }

  /// Pindah ke tab Jelajah dengan SearchBar berisi [kataKunci] dan/atau filter
  /// [mataKuliah] (InputChip), misalnya saat kartu "Mata kuliahmu" di Beranda
  /// diketuk (7-J2). 9-E14: [hanyaKrs] = chip "KRS saya" menyala. Jelajah dibuat
  /// ulang agar isian awalnya terpakai.
  void bukaJelajah({
    String kataKunci = '',
    String? mataKuliah,
    bool hanyaKrs = false,
  }) {
    final berganti = _index != MainShell.tabJelajah;
    _aturKapsul(ramping: false);
    if (berganti) tutupSnackBarUrungkan(context);
    setState(() {
      _kataKunciJelajah = kataKunci;
      _mataKuliahJelajah = mataKuliah;
      _krsJelajah = hanyaKrs;
      _versiJelajah++;
      _index = MainShell.tabJelajah;
    });
    if (berganti) _putarMasukTab();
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
    final kerangka = _kerangka(context);
    // 9-J15: satu latar untuk keempat tab, mengikuti tab yang tampil: Beranda =
    // sampul sesi terdekat, tab lain = sampul mata kuliah pertama. Builder:
    // hanya latarnya yang dibangun ulang saat gambarnya berganti.
    return Builder(
      builder: (context) => LatarHalaman(
        path: _index == MainShell.tabBeranda
            ? gambarLatarBeranda(context)
            : gambarLatarUmum(context),
        kunci: _index,
        child: kerangka,
      ),
    );
  }

  Widget _kerangka(BuildContext context) {
    // P7: lebar layar dibaca lewat Responsive (MediaQuery.sizeOf).
    // < 600 → NavigationBar di bawah; ≥ 600 → NavigationRail di kiri.
    final ukuran = context.windowSize;
    final rail = ukuran == WindowSize.compact ? null : _susunanRail(context);
    // 9-C28: SATU keputusan untuk rail & judul keempat tab, di build yang sama.
    final diRail = _maskotDiRail =
        (rail?.adaLogo ?? false) && context.maskotNyala;

    // P6: IndexedStack membangun keempat tab sekali dan hanya menampilkan satu,
    // sehingga posisi scroll dan isian setiap tab tetap terjaga saat berpindah.
    final tumpukan = IndexedStack(
      key: _kunciIsi,
      index: _index,
      children: [
        // Semua tab boleh const: datanya dibaca dari Provider (context.watch),
        // jadi tab ikut diperbarui saat data berubah tanpa perlu dibuat ulang.
        for (final (i, tab) in [
          const BerandaScreen(),
          KeyedSubtree(
            key: ValueKey(_versiJelajah),
            child: JelajahScreen(
              kataKunciAwal: _kataKunciJelajah,
              mataKuliahAwal: _mataKuliahJelajah,
              krsAwal: _krsJelajah,
            ),
          ),
          const RuangMateriScreen(),
          const ProfilScreen(),
        ].indexed)
          WadahPintasan(
            key: _kunciTab[i],
            penampung: _pintasanTab[i],
            child: tab,
          ),
      ],
    );
    // 9-R11: isinya tidak dipudarkan dengan FadeTransition, karena bar & FAB
    // kaca di dalamnya kehilangan blur selama gerak. Selubung sewarna latar
    // yang menghilang memberi kesan yang sama.
    final latar = Theme.of(context).colorScheme.surface;
    final isi = Stack(
      fit: StackFit.expand,
      children: [
        ScaleTransition(
          scale: _skalaTab,
          child: MaskotDiRail(dipegang: diRail, child: tumpukan),
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _pudarTab,
            builder: (context, _) => _pudarTab.value >= 1
                ? const SizedBox.shrink()
                : ColoredBox(
                    key: kunciSelubung,
                    color: latar.withValues(alpha: 1 - _pudarTab.value),
                  ),
          ),
        ),
      ],
    );

    // P9: Drawer yang sama untuk ponsel (dibuka dari ikon menu Beranda) dan
    // layar lebar (dibuka dari ikon menu di NavigationRail).
    // 9-C8: grup kaca sendiri, karena drawer menumpuk di atas kaca lain.
    // 9-C16: rumah maskot di halaman tertutup selama drawer terbuka.
    final drawer = SembunyikanMaskot(
      hanyaMenutupi: true,
      child: GrupKaca(child: AppDrawer(shell: this)),
    );
    if (rail == null) {
      return _denganTombolKembali(
        Scaffold(
          key: _kunciScaffold,
          drawer: drawer,
          onDrawerChanged: _saatDrawer,
          // 9-C6: isi tab tergulir di BELAKANG kapsul kaca. Tinggi kapsul
          // masuk ke MediaQuery.paddingOf(context).bottom di dalam body, yang
          // dipakai setiap tab sebagai ruang bawah agar item terakhir bisa
          // digulir sampai di atasnya.
          extendBody: true,
          body: NotificationListener<ScrollNotification>(
            onNotification: _pantauGulir,
            child: isi,
          ),
          bottomNavigationBar: _dasarLayar(),
        ),
      );
    }

    // Rail tidak punya info singkat.
    _infoTampil = null;

    // 9-C8: rail di dalam kapsul kaca vertikal yang mengambang. Isi tab hanya
    // tergulir vertikal di sampingnya, jadi tidak ada yang lewat di baliknya.
    return _denganTombolKembali(
      Scaffold(
        key: _kunciScaffold,
        drawer: drawer,
        onDrawerChanged: _saatDrawer,
        // 9-C10: rail tidak memendek saat keyboard terbuka; hanya isi tab di
        // sampingnya yang menghindari keyboard.
        resizeToAvoidBottomInset: false,
        body: Row(
          children: [
            SafeArea(
              right: false,
              maintainBottomViewPadding: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.s,
                  AppSizes.s,
                  0,
                  AppSizes.s,
                ),
                child: KacaBuram.tebal(
                  warna: Theme.of(context).colorScheme.surfaceContainer,
                  child: _rail(rail),
                ),
              ),
            ),
            Expanded(
              child: Builder(
                builder: (context) {
                  final media = MediaQuery.of(context);
                  return Padding(
                    padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
                    child: MediaQuery(
                      // Takik di sisi kiri sudah dihindari rail.
                      data: media
                          .removeViewInsets(removeBottom: true)
                          .removePadding(removeLeft: true),
                      child: isi,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 9-C11: dasar layar ponsel: info singkat (bila ada) di atas kapsul tab.
  ///
  /// Keduanya di dalam satu tinggi, jadi SnackBar, FAB, dan ruang bawah isi tab
  /// ikut dengan sendirinya.
  /// Tinggi itu hanya berubah saat info muncul atau hilang; melebur saat
  /// digulir terjadi di dalamnya. Area kosongnya tidak menangkap sentuhan.
  ///
  /// 9.11b: tingginya langsung ke ukuran akhir, tanpa gerak. Tinggi ini masuk
  /// ke MediaQuery padding yang dibaca keempat tab, jadi menganimasikannya
  /// membangun ulang keempatnya di setiap frame. Yang bertahap hanya kapsul
  /// infonya.
  Widget _dasarLayar() {
    final tinggiTab = _tinggiPenuh(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSizes.s),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _jarakKapsul),
        child: PemantauInfo(
          tab: _index,
          aktif: !_turBerjalan,
          disembunyikan: _infoDisembunyikan,
          builder: (context, info, hadir, adaRuang) {
            // 9-J14: dibaca sapaan otomatis; yang sedang memudar tidak dihitung.
            _infoTampil = adaRuang ? info : null;
            return LayoutBuilder(
              builder: (context, batas) => Stack(
                clipBehavior: Clip.none,
                children: [
                  // Penentu tinggi.
                  SizedBox(
                    width: double.infinity,
                    height: tinggiTab + (adaRuang ? KapsulInfo.ruang : 0),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: tinggiTab,
                    child: _kapsulBawah(hadirInfo: hadir),
                  ),
                  if (info != null)
                    AnimatedBuilder(
                      animation: _kapsul,
                      builder: (context, _) {
                        final letak = KapsulInfo.letak(
                          _kapsul.value,
                          lebar: batas.maxWidth,
                          tinggiTab: tinggiTab,
                        );
                        return Positioned(
                          left: letak.left,
                          bottom: -letak.bottom,
                          width: letak.width,
                          height: letak.height,
                          child: KapsulInfo(
                            info: info,
                            hadir: hadir,
                            ramping: _kapsul.value,
                            lebarPenuh: batas.maxWidth,
                            onKetuk: () => _ketukInfo(info),
                            onSembunyikan: () => setState(
                              () => _infoDisembunyikan.add(info.kunci),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// 9-C8: kapsul kaca di atas tepi bawah layar berisi NavigationBar. Ruangnya
  /// tetap setinggi kapsul penuh; hanya kapsul di dalamnya yang mengecil,
  /// sehingga isi tab tidak disusun ulang setiap frame. 9-C10: tingginya ikut
  /// skala teks, jadi label selalu utuh di dalam pil; ruang bawah isi tab & FAB
  /// ikut karena dihitung dari tinggi ini.
  ///
  /// 9-C11: [hadirInfo] 0–1 = seberapa jauh info singkat tampil. Dengan info,
  /// kapsul yang ramping rapat ke kiri dan menyisakan ruang di kanan untuk
  /// lingkaran info; tanpa info ia mengecil sama rata seperti biasa.
  Widget _kapsulBawah({required double hadirInfo}) {
    final scheme = Theme.of(context).colorScheme;
    final temaBar = NavigationBarTheme.of(context);
    final gayaLabel = temaBar.labelTextStyle;
    final kecilkan = _kecilkanLabel(context);
    TextStyle? label(Set<WidgetState> status, Color warna, double pudar) {
      final gaya = gayaLabel?.resolve(status);
      if (gaya == null) return null;
      return gaya.copyWith(
        color: warna.withValues(alpha: pudar),
        letterSpacing: 0,
        fontSize: (gaya.fontSize ?? 12) * kecilkan,
      );
    }

    final baris = _barisLabel(context);
    final tinggiPenuh = _tinggiPenuh(context);
    // Ikon turun sejauh ini saat labelnya hilang, agar tetap di tengah kapsul.
    final geserIkon = (_jarakLabel + baris) / 2;

    // Isi kapsul setinggi [tinggi]; labelnya sepekat [pudar], dan semuanya turun
    // sejauh [turun].
    Widget navigasi(
      BuildContext context,
      KeadaanTetesan tetesan, {
      required double tinggi,
      required double pudar,
      required double turun,
    }) {
      // 9-C20: warna ikon & label tab ke-[i], sepekat warna penanda di baliknya;
      // sama untuk tab yang ditinggalkan & yang dituju, jadi tidak melompat saat
      // tab terpilih berganti.
      Color warna(int i) => Color.lerp(
        scheme.onSurface,
        scheme.onPrimaryContainer,
        tetesan.tertutup(i),
      )!;
      return Transform.translate(
        offset: Offset(0, turun),
        // P9: NavigationBar Material 3; latar & indikatornya digambar kapsul
        // kaca dan penanda di sekelilingnya.
        child: LayoutBuilder(
          builder: (context, batas) => GestureDetector(
            excludeFromSemantics: true,
            onHorizontalDragUpdate: (d) =>
                _seretKe(d.localPosition.dx, batas.maxWidth),
            onHorizontalDragEnd: (_) => _seretLepas(),
            onHorizontalDragCancel: () => _seretLepas(batal: true),
            // Sentuhan yang diambil alih sistem di tengah seretan diteruskan
            // detektor sebagai "selesai", jadi dibatalkan di sini lebih dulu.
            child: Listener(
              onPointerCancel: (_) => _seretLepas(batal: true),
              child: NavigationBar(
                height: tinggi,
                backgroundColor: Colors.transparent,
                indicatorColor: Colors.transparent,
                selectedIndex: _index,
                onDestinationSelected: _ketukTab,
                destinations: [
                  for (var i = 0; i < _ikon.length; i++)
                    NavigationBarTheme(
                      data: temaBar.copyWith(
                        iconTheme: WidgetStatePropertyAll(
                          IconThemeData(color: warna(i)),
                        ),
                        labelTextStyle: WidgetStateProperty<TextStyle?>.fromMap(
                          {
                            WidgetState.selected: label(
                              const {WidgetState.selected},
                              warna(i),
                              pudar,
                            ),
                            WidgetState.any: label(const {}, warna(i), pudar),
                          },
                        ),
                      ),
                      child: NavigationDestination(
                        key: _kunciTur(i),
                        // 9-C18: membesar di balik lensanya.
                        icon: Transform.scale(
                          scale: tetesan.skala(i),
                          child: Icon(_ikon[i]),
                        ),
                        selectedIcon: Transform.scale(
                          scale: tetesan.skala(i),
                          child: IkonNavTerpilih(
                            _ikonTerpilih[i],
                            garis: _ikon[i],
                          ),
                        ),
                        label: _label[i],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _kapsul,
      builder: (context, _) {
        final t = _kapsul.value;
        final tinggi = tinggiPenuh - (tinggiPenuh - _tinggiRamping) * t;
        // Label hilang di paruh pertama pengecilan. Ia tetap ada di pohon
        // widget, jadi pembaca layar & tur tidak kehilangan tab.
        final pudar = (1 - t * 2).clamp(0.0, 1.0);
        final kiri = _susutSisi * t * (1 - hadirInfo);
        final kanan =
            _susutSisi * t * (1 - hadirInfo) +
            KapsulInfo.ruangLingkaran * KapsulInfo.menyempit(t) * hadirInfo;
        return Padding(
          padding: EdgeInsets.fromLTRB(kiri, tinggiPenuh - tinggi, kanan, 0),
          // 9-J13: kaca cair; ikon & label di luar pil hanya onSurface. 9-J21: isi
          // di baliknya diburamkan sampai tidak terbaca.
          child: KacaBuram.tipis(
            warna: scheme.surfaceContainer,
            bentuk: _bentukKapsul,
            cair: true,
            navigasi: true,
            sorotSentuh: true,
            child: TetesanTab(
              jumlah: _ikon.length,
              indeks: _index,
              seret: _seretPil,
              warna: scheme.primaryContainer,
              bentukPil: _bentukPil,
              jarak: _jarakPil,
              isi: (context, tetesan) => navigasi(
                context,
                tetesan,
                tinggi: tinggi,
                pudar: pudar,
                turun: geserIkon * t,
              ),
            ),
          ),
        );
      },
    );
  }

  /// 9-C1: tombol kembali Android. Dari tab selain Beranda → pindah ke
  /// Beranda; di Beranda → perilaku sistem (keluar aplikasi). Drawer yang
  /// terbuka selalu ditutup lebih dulu.
  Widget _denganTombolKembali(Widget isi) => PopScope(
    canPop: _index == MainShell.tabBeranda,
    onPopInvokedWithResult: (didPop, _) {
      // 9-C22: kartu maskot yang terbuka ditutup lebih dulu, bukan pindah tab.
      if (didPop || KendaliMaskot.bersama.kartuTerbuka) return;
      final scaffold = _kunciScaffold.currentState;
      if (scaffold != null && scaffold.isDrawerOpen) {
        scaffold.closeDrawer();
        return;
      }
      pindahTab(MainShell.tabBeranda);
    },
    // 9-C8: tombol & kapsul judul, FAB, dan kapsul navigasi berbagi satu
    // pemburaman.
    child: GrupKaca(child: isi),
  );

  /// 9-C10: rail tidak pernah digulir; menu dan keempat tujuan selalu terlihat
  /// penuh. Yang tidak muat dikurangi berurutan: label, jarak antartujuan,
  /// logo, lalu tinggi tombol menu. Isinya ditengahkan vertikal.
  ///
  /// Dasar: Apple HIG & Material — navigasi utama harus selalu terlihat;
  /// tujuan yang harus digulir dulu mudah dikira tidak ada.
  ///
  /// 9-C28: dihitung dari MediaQuery sebelum disusun, karena judul keempat tab
  /// juga perlu tahu apakah tempat logonya ada.
  _SusunanRail _susunanRail(BuildContext context) {
    // Sama dengan SafeArea & jarak kapsulnya di [_kerangka].
    final tinggi =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).top -
        MediaQuery.viewPaddingOf(context).bottom -
        AppSizes.s * 2;
    final baris = MediaQuery.textScalerOf(context)
        .scale(_tinggiLabel)
        .ceilToDouble();
    // NavigationRail menambah jarak s di atas isinya dan di bawah [leading].
    double perlu(double menu, double tujuan) =>
        AppSizes.s + menu + AppSizes.s + tujuan * _ikon.length;
    final berlabel =
        context.isExpanded &&
        tinggi >=
            RumahRail.tinggi +
                perlu(
                  _tinggiMenu,
                  _pilRail.height + _jarakLabel + baris + _jarakTujuanBerlabel,
                );
    return (
      tinggi: math.max(tinggi, perlu(_tinggiMenuPendek, _tinggiTujuan)),
      berlabel: berlabel,
      adaLogo:
          berlabel ||
          tinggi >= RumahRail.tinggi + perlu(_tinggiMenu, _tinggiTujuan),
      renggang:
          !berlabel &&
          tinggi >=
              RumahRail.tinggi +
                  perlu(_tinggiMenu, _tinggiTujuan + _jarakTujuan * 2),
      menuPenuh: tinggi >= perlu(_tinggiMenu, _tinggiTujuan),
    );
  }

  Widget _rail(_SusunanRail susunan) {
    final scheme = Theme.of(context).colorScheme;
    // Seperti TetesanTab: mode Kurangi & Kurangi transparansi = solid.
    final solid =
        context.kurangiTransparansi ||
        AppMotion.durasi(context, AppMotion.meleleh) == Duration.zero;
    // Lebih pendek dari susunan terkecil (jendela sangat kecil): seluruh isinya
    // mengecil, bukan terpotong.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        height: susunan.tinggi,
        // 9-C8: penanda yang sama dengan tab bawah (9-C20: tanpa lensa),
        // meluncur vertikal.
        child: PilTerukur(
          kunci: _kunciIkonRail,
          indeks: _index,
          ukuranPil: _pilRail,
          warna: scheme.primaryContainer.withValues(
            alpha: solid ? 1 : KeadaanTetesan.pekat,
          ),
          bentuk: solid ? const StadiumBorder() : context.kacaIsi.kapsul,
          child: NavigationRail(
            // Latar & indikatornya dari KacaBuram dan PilTerukur.
            backgroundColor: Colors.transparent,
            indicatorColor: Colors.transparent,
            selectedIndex: _index,
            onDestinationSelected: _ketukTab,
            // P7: ≥ 840 label selalu tampil bila muat; 600–839 cukup ikon agar
            // hemat ruang.
            labelType: susunan.berlabel
                ? NavigationRailLabelType.all
                : NavigationRailLabelType.none,
            leadingAtTop: false,
            groupAlignment: 0,
            leading: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Builder: context di bawah Scaffold agar openDrawer ditemukan.
                Builder(
                  builder: (context) => SizedBox.square(
                    dimension: susunan.menuPenuh
                        ? _tinggiMenu
                        : _tinggiMenuPendek,
                    child: KetukMengecil(
                      child: IconButton(
                        tooltip: ShellStrings.menu,
                        icon: const Icon(Icons.menu),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                  ),
                ),
                // 9-C28: rumah maskot; dimatikan → logonya. 8-C4: logo digambar
                // dari kode (sama dengan Splash & Drawer).
                if (_maskotDiRail)
                  RumahRail(sumber: () => _pintasanTab[_index].sumber)
                else if (susunan.adaLogo)
                  const Padding(
                    padding: EdgeInsets.only(top: RumahRail.jarakAtas),
                    child: LogoSirkel(ukuran: RumahRail.ukuran),
                  ),
              ],
            ),
            destinations: [
              for (var i = 0; i < _ikon.length; i++)
                NavigationRailDestination(
                  padding: susunan.renggang
                      ? const EdgeInsets.symmetric(vertical: _jarakTujuan)
                      : null,
                  // Rail hanya memasang salah satu dari icon/selectedIcon, di
                  // tempat yang sama, jadi keduanya boleh memakai kunci pengukur
                  // yang sama.
                  // Ikon Jelajah/Materi/Profil diberi key agar bisa disorot tur
                  // pengenalan (9-R1); ikon terpilih dibuat terpisah supaya key
                  // tur tidak dobel.
                  icon: KeyedSubtree(
                    key: _kunciIkonRail[i],
                    child: switch (_kunciTurRail(i)) {
                      (final ikon, _) => KeyedSubtree(
                        key: ikon,
                        child: Icon(_ikon[i]),
                      ),
                      null => Icon(_ikon[i]),
                    },
                  ),
                  selectedIcon: KeyedSubtree(
                    key: _kunciIkonRail[i],
                    child: IkonNavTerpilih(_ikonTerpilih[i], garis: _ikon[i]),
                  ),
                  // 6.3b: label juga diberi key agar sorotan tur mencakup
                  // seluruh destinasi (ikon + label).
                  label: Text(_label[i], key: _kunciTurRail(i)?.$2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 9-C10: bagian rail yang muat di layar ini (lihat [MainShellState]).
typedef _SusunanRail = ({
  double tinggi,
  bool berlabel,
  bool adaLogo,
  bool renggang,
  bool menuPenuh,
});

/// 8-C1: ikon tab terpilih yang muncul dengan skala singkat (0,8 → 1).
/// NavigationBar/Rail menukar widget `icon` ↔ `selectedIcon` saat tab
/// berganti, jadi ikon ini dibuat baru setiap kali tab dipilih dan animasinya
/// berjalan sekali lalu berhenti.
/// 9-C9: isinya mengisi ikon garis dari bawah sambil membal sekali
/// ([AppMotion.membal]); langsung diam di ukuran penuh bila animasi dimatikan.
class IkonNavTerpilih extends StatefulWidget {
  const IkonNavTerpilih(this.ikon, {super.key, required this.garis});

  /// Ikon terisi (terpilih) dan versi garisnya (tidak terpilih).
  final IconData ikon;
  final IconData garis;

  static const _skalaAwal = 0.8;

  @override
  State<IkonNavTerpilih> createState() => _IkonNavTerpilihState();
}

class _IkonNavTerpilihState extends State<IkonNavTerpilih>
    with SingleTickerProviderStateMixin {
  // unbounded: pegas melewati 1 sebentar.
  late final AnimationController _skala = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  bool _dimulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dimulai) return;
    _dimulai = true;
    if (AppMotion.durasi(context, AppMotion.lamaMembal) == Duration.zero) {
      return;
    }
    _skala
      ..value = IkonNavTerpilih._skalaAwal
      ..animateWith(
        AppMotion.membal(
          awal: IkonNavTerpilih._skalaAwal,
          puncak: AppMotion.puncakPil,
        ),
      );
  }

  @override
  void dispose() {
    _skala.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _skala,
    child: IsiDariBawah(
      terisi: true,
      dariKosong: true,
      kosong: Icon(widget.garis),
      isi: Icon(widget.ikon),
    ),
  );
}
