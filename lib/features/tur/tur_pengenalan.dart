import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../shared/widgets/bingkai_ilustrasi.dart';
import '../../shared/widgets/gerak_diam.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kendali_maskot.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/kolom_bergoyang.dart';
import '../../shared/widgets/logo_sirkel.dart';
import '../../shared/widgets/maskot_sirkel.dart';
import '../../shared/widgets/page_indicator.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/sembunyikan_maskot.dart';
import '../../shared/widgets/tombol_polos.dart';
import '../../shared/widgets/ukuran_halus.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../shell/main_shell.dart';
import 'tur_kunci.dart';
import 'tur_strings.dart';

/// Memulai tur pengenalan interaktif di atas MainShell.
///
/// Dipanggil otomatis setelah daftar akun (AuthProvider.akunBaru) dan bisa
/// diputar ulang dari menu "Panduan aplikasi". [shell] diisi bila dipanggil
/// dari state MainShell sendiri; selain itu dicari dari [context].
///
/// 9-R12: selama tur info singkat di atas kapsul tab ditiadakan. Penandanya
/// dilepas di `finally`, jadi berlaku untuk semua cara menutup tur (Lewati,
/// Mulai belajar, tombol kembali, atau route-nya dibuang).
Future<void> mulaiTur(BuildContext context, {MainShellState? shell}) async {
  final kerangka = shell ?? MainShell.maybeOf(context);
  if (kerangka == null) return;
  final navigator = Navigator.of(context);
  final cobaKrs = _CobaKrs(context.read<MateriProvider>());
  kerangka.aturTur(berjalan: true);
  try {
    await navigator.push(_RuteTur(kerangka, cobaKrs));
  } finally {
    kerangka.aturTur(berjalan: false);
    if (kerangka.mounted) cobaKrs.pulihkan();
  }
}

/// 9-R15: chip "KRS saya" yang sungguh menyala selama langkahnya, lalu saringan
/// Ruang materi kembali seperti sebelum tur.
class _CobaKrs {
  _CobaKrs(this._materi);

  final MateriProvider _materi;
  ({String? mataKuliah, bool krs})? _sebelum;

  bool get nyala => _sebelum != null;

  void nyalakan() {
    _sebelum ??= (mataKuliah: _materi.filterMataKuliah, krs: _materi.hanyaKrs);
    _materi.aturHanyaKrs(true);
  }

  void pulihkan() {
    final sebelum = _sebelum;
    if (sebelum == null) return;
    _sebelum = null;
    if (sebelum.krs) {
      _materi.aturHanyaKrs(true);
    } else {
      _materi.aturFilter(sebelum.mataKuliah);
    }
  }
}

/// Route transparan berisi lapisan tur. Layar di bawahnya tetap tampil dan
/// tetap bisa berganti tab. 9-R6: tur bisa dilewati (tombol Lewati) dan tombol
/// kembali Android berfungsi (lihat [_TurPengenalanState._tombolKembali]).
class _RuteTur extends PageRouteBuilder<void> {
  _RuteTur(MainShellState shell, _CobaKrs cobaKrs)
    : super(
        opaque: false,
        barrierDismissible: false,
        transitionDuration: AppMotion.sedang,
        reverseTransitionDuration: AppMotion.sedang,
        // 9-C16: maskot di halaman tidak bersaing dengan yang disorot; tempatnya
        // tetap, jadi yang disorot tidak bergeser. 9-R16: selama itu ia berada
        // di kartu turnya ([_MaskotTur]).
        pageBuilder: (context, animasi, animasiKedua) => SembunyikanMaskot(
          child: _TurPengenalan(shell: shell, cobaKrs: cobaKrs),
        ),
        // 9-R11: tanpa FadeTransition, karena kartu kaca di dalam lapisan
        // ber-opasitas kehilangan blurnya. Tirai dan kartunya mengikuti
        // animasi route ini sendiri-sendiri.
        transitionsBuilder: (context, animasi, animasiKedua, child) => child,
      );
}

/// 9-R15: arah panah dari kartu ke tab yang harus diketuk: bar di bawah layar,
/// rail di kiri.
enum _ArahPanah { bawah, kiri }

/// Elemen yang disorot beserta penjelasannya: judul, satu kalimat manfaat,
/// dan (hanya langkah tab) petunjuk aksi "Ketuk tab …".
class _TargetTur {
  const _TargetTur(
    this.kunci,
    this.judul,
    this.isi, {
    this.petunjuk,
    this.tambahan = const [],
    this.sudut,
    this.jarak = AppSizes.s,
    this.panah,
  });

  final GlobalKey kunci;
  final String judul;
  final String isi;

  /// 9-R1: hanya untuk langkah tab ("Ketuk tab Jelajah"); langkah lihat cukup
  /// memakai tombol Lanjut.
  final String? petunjuk;

  /// 9-R1: elemen lain yang digabung ke dalam satu sorotan (kolom cari +
  /// tombol filter; ikon + label destinasi rail). Yang tidak terpasang dilewati.
  final List<GlobalKey> tambahan;

  /// 8-R3: sudut elemen yang disorot (kartu 24, kartu sorotan 28); null =
  /// berbentuk pil (kolom cari, tombol, tab), sehingga lubang sorotan
  /// mengikuti bentuk elemennya.
  final double? sudut;

  /// Jarak lubang sorotan dari tepi elemen.
  final double jarak;

  /// 9-R15: hanya untuk langkah tab.
  final _ArahPanah? panah;
}

/// Satu langkah tur. Target pertama yang sedang terpasang di layar yang dipakai
/// (misalnya kartu sesi bila ada, bila tidak bagian mata kuliah).
///
/// 9-R1: dua jenis langkah.
/// - Langkah LIHAT ([tabTujuan] null): elemen yang aksi aslinya akan
///   meninggalkan tur (kartu, kolom cari, tombol). Kartu memakai tombol Lanjut.
///   Tab tidak berubah. 9-R15: mengetuk sorotannya tidak diam-diam maju: ia
///   menjelaskan bahwa elemennya bisa dicoba setelah tur, atau ([cobaKrs])
///   sungguh melakukan aksinya.
/// - Langkah TAB ([tabTujuan] terisi): destinasi navigasi. Mengetuk tab itu
///   (di dalam sorotan) memang membawa pengguna ke [tabTujuan], tempat langkah
///   berikutnya tampil.
class _LangkahTur {
  const _LangkahTur({
    required this.tab,
    required this.target,
    this.tabTujuan,
    this.cobaKrs = false,
  });

  /// Tab tempat langkah ini tampil (dipakai "Kembali").
  final int tab;
  final List<_TargetTur> target;

  /// Tab yang dibuka saat pengguna mengetuk tab yang disorot; null = langkah lihat.
  final int? tabTujuan;

  /// 9-R15: mengetuk sorotannya menyalakan saringan "KRS saya".
  final bool cobaKrs;

  bool get langkahTab => tabTujuan != null;
}

/// 9-R1: sorotan satu destinasi tab di NavigationBar ([kunciBar]) atau
/// NavigationRail (ikon [kunciRail] + label [kunciRailLabel], label hanya
/// tampil ≥ 840). 9-R15: lubang di bar tepat sebesar pil tabnya (sudut 24),
/// sehingga selalu utuh di dalam layar; panahnya menunjuk ke letak tab.
List<_TargetTur> _targetTab(
  GlobalKey kunciBar,
  GlobalKey kunciRail,
  GlobalKey kunciRailLabel, {
  required String judul,
  required String isi,
  required String petunjuk,
}) => [
  _TargetTur(
    kunciBar,
    judul,
    isi,
    petunjuk: petunjuk,
    sudut: AppSizes.radiusM,
    jarak: 0,
    panah: _ArahPanah.bawah,
  ),
  _TargetTur(
    kunciRail,
    judul,
    isi,
    petunjuk: petunjuk,
    tambahan: [kunciRailLabel],
    panah: _ArahPanah.kiri,
  ),
];

/// 9-R1: delapan langkah yang jujur. "Ketuk …" hanya untuk tab navigasi
/// (mengetuknya memang membawa ke langkah berikutnya); elemen lain menjadi
/// langkah lihat dengan tombol Lanjut. Tab tidak pernah berpindah tanpa
/// ketukan pengguna di tab itu (kecuali "Kembali" ke tab langkah sebelumnya).
List<_LangkahTur> get _daftarLangkah => [
  // 1) Beranda · sesi terdekat (bila tidak ada: Mata kuliahmu) — lihat.
  _LangkahTur(
    tab: MainShell.tabBeranda,
    target: [
      _TargetTur(
        TurKunci.berandaSesi,
        TurStrings.sesiJudul,
        TurStrings.sesiIsi,
        sudut: AppSizes.radiusSorotan,
      ),
      _TargetTur(
        TurKunci.berandaMataKuliah,
        TurStrings.mataKuliahJudul,
        TurStrings.mataKuliahIsi,
        sudut: AppSizes.radiusM,
      ),
    ],
  ),
  // 2) Beranda · tab Jelajah — tab.
  _LangkahTur(
    tab: MainShell.tabBeranda,
    tabTujuan: MainShell.tabJelajah,
    target: _targetTab(
      TurKunci.navJelajah,
      TurKunci.navJelajahRail,
      TurKunci.navJelajahRailLabel,
      judul: TurStrings.jelajahJudul,
      isi: TurStrings.jelajahIsi,
      petunjuk: TurStrings.jelajahPetunjuk,
    ),
  ),
  // 3) Jelajah · kolom cari + tombol filter (satu sorotan) — lihat.
  _LangkahTur(
    tab: MainShell.tabJelajah,
    target: [
      _TargetTur(
        TurKunci.cariJelajah,
        TurStrings.cariJudul,
        TurStrings.cariIsi,
        tambahan: [TurKunci.filterJelajah],
      ),
    ],
  ),
  // 4) Jelajah · kartu sirkel — lihat.
  _LangkahTur(
    tab: MainShell.tabJelajah,
    target: [
      _TargetTur(
        TurKunci.kartuSirkel,
        TurStrings.kartuJudul,
        TurStrings.kartuIsi,
        sudut: AppSizes.radiusM,
      ),
    ],
  ),
  // 5) Jelajah · tab Materi — tab.
  _LangkahTur(
    tab: MainShell.tabJelajah,
    tabTujuan: MainShell.tabMateri,
    target: _targetTab(
      TurKunci.navMateri,
      TurKunci.navMateriRail,
      TurKunci.navMateriRailLabel,
      judul: TurStrings.materiJudul,
      isi: TurStrings.materiIsi,
      petunjuk: TurStrings.materiPetunjuk,
    ),
  ),
  // 6) Materi · chip "KRS saya" (selalu dirender di baris filter) — lihat.
  // 9.1b: tanpa cadangan kartu materi pertama; GlobalKey di kartu grid ikut
  // berpindah induk saat filter berganti (pembungkus berkunci versi grid).
  // 9-R15: mengetuknya sungguh menyalakan saringannya.
  _LangkahTur(
    tab: MainShell.tabMateri,
    cobaKrs: true,
    target: [
      _TargetTur(TurKunci.materiKrs, TurStrings.krsJudul, TurStrings.krsIsi),
    ],
  ),
  // 7) Materi · tab Profil — tab.
  _LangkahTur(
    tab: MainShell.tabMateri,
    tabTujuan: MainShell.tabProfil,
    target: _targetTab(
      TurKunci.navProfil,
      TurKunci.navProfilRail,
      TurKunci.navProfilRailLabel,
      judul: TurStrings.profilJudul,
      isi: TurStrings.profilIsi,
      petunjuk: TurStrings.profilPetunjuk,
    ),
  ),
  // 8) Profil · kartu Jadi mentor (peserta) / kartu status mentor (mentor) — lihat.
  _LangkahTur(
    tab: MainShell.tabProfil,
    target: [
      _TargetTur(
        TurKunci.kartuJadiMentor,
        TurStrings.mentorJudul,
        TurStrings.mentorIsi,
        sudut: AppSizes.radiusSorotan,
      ),
      _TargetTur(
        TurKunci.kartuStatusMentor,
        TurStrings.statusMentorJudul,
        TurStrings.statusMentorIsi,
        sudut: AppSizes.radiusSorotan,
      ),
      // Pengajuan masih ditinjau (tanpa kedua kartu): sorot tab Profil saja.
      _TargetTur(
        TurKunci.navProfil,
        TurStrings.profilJudul,
        TurStrings.profilIsi,
        sudut: AppSizes.radiusM,
        jarak: 0,
      ),
      _TargetTur(
        TurKunci.navProfilRail,
        TurStrings.profilJudul,
        TurStrings.profilIsi,
        tambahan: [TurKunci.navProfilRailLabel],
      ),
    ],
  ),
];

/// Bagian tur: kartu sambutan → 8 langkah bersorot → kartu ringkasan.
enum _Fase { sambutan, langkah, ringkasan }

/// Lapisan tur: tirai gelap dengan lubang sorotan + kartu penjelasan singkat.
/// 9-R1: langkah lihat maju lewat tombol Lanjut; langkah tab maju saat tab yang
/// disorot diketuk (tombol Lanjut hanya muncul bila elemennya tidak tampil).
/// 9-R15: yang disorot melakukan hal yang sebenarnya, atau menjelaskan kenapa
/// belum. Mundur lewat tombol Kembali mulai
/// langkah 2 (7-R2). 9-R6: tombol Lewati di kartu sambutan dan setiap langkah.
/// Dasar: kendali & kebebasan pengguna (heuristik Nielsen 3).
class _TurPengenalan extends StatefulWidget {
  const _TurPengenalan({required this.shell, required this.cobaKrs});

  final MainShellState shell;
  final _CobaKrs cobaKrs;

  @override
  State<_TurPengenalan> createState() => _TurPengenalanState();
}

class _TurPengenalanState extends State<_TurPengenalan>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final _langkah = _daftarLangkah;
  int _ke = 0;
  _Fase _fase = _Fase.sambutan;

  /// Kotak sorotan di koordinat lapisan ini; null = elemen tidak ditemukan.
  Rect? _sorotan;
  _TargetTur? _target;

  /// 9-R20: true setelah elemen langkah ini digulir ke atas untuk memberi ruang
  /// kartunya; cukup sekali per langkah.
  bool _dinaikkan = false;

  /// 9-R15: true setelah sorotan langkah lihat diketuk: kartunya menjelaskan
  /// bahwa elemen itu bisa dicoba setelah tur.
  bool _belumBisa = false;

  /// Tombol Lanjut setiap langkah, bergoyang saat sorotannya diketuk. Satu kunci
  /// per langkah: kartu lama & baru tidak pernah berebut kunci yang sama.
  late final _goyangLanjut = [
    for (final _ in _langkah) GlobalKey<KolomBergoyangState>(),
  ];

  /// 9-R15: sorotan membesar sejauh ini (px) lalu membal kembali saat diketuk.
  late final AnimationController _membal = AnimationController.unbounded(
    vsync: this,
  );
  static const _puncakMembal = 6.0;

  /// 7-R2: denyut garis tepi sorotan, 2 kali per langkah lalu diam. 9-R15: di
  /// langkah tab berdenyut terus bersama panahnya sampai tabnya diketuk (di test
  /// tetap 2 kali, lihat GerakDiam.diizinkan). 0 = diam.
  late final AnimationController _denyut = AnimationController(vsync: this);

  /// Lama satu denyut (2 × [AppMotion.panjang]); dua denyut per langkah.
  /// 8-R4: diturunkan dari AppMotion, tanpa angka durasi sendiri.
  static final _lamaSatuDenyut = AppMotion.panjang * 2;

  /// 9-R18: letak kartu, dibaca tirainya.
  final _letakKartu = _LetakKartu();
  static const _jumlahDenyut = 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Tab Beranda dibuka di belakang kartu sambutan. Pindah tab (setState
    // MainShell) tidak boleh terjadi saat build route ini, jadi setelah frame
    // pertama.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.shell.pindahTab(MainShell.tabBeranda);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _membal.dispose();
    _denyut.dispose();
    _letakKartu.dispose();
    super.dispose();
  }

  // Ukuran layar berubah (rotasi, jendela) → posisi sorotan dihitung ulang.
  @override
  void didChangeMetrics() {
    if (_fase != _Fase.langkah) return;
    _dinaikkan = false;
    _jadwalkanUkur();
  }

  /// "Mulai tur" di kartu sambutan.
  void _mulai() {
    setState(() {
      _fase = _Fase.langkah;
      _masukLangkah(0);
    });
  }

  /// 9-R1: masuk ke langkah [ke] TANPA memindah tab. Langkah berikutnya
  /// selalu tampil di layar yang sedang dilihat; tab hanya berubah karena
  /// pengguna mengetuk tab (langkah tab) atau menekan Kembali.
  void _masukLangkah(int ke) {
    widget.cobaKrs.pulihkan();
    _belumBisa = false;
    _dinaikkan = false;
    _membal.value = 0;
    _ke = ke;
    _jadwalkanUkur(gulir: true);
  }

  /// "Kembali": langkah sebelumnya beserta tab tempat langkah itu tampil.
  void _mundur() {
    if (_ke == 0) return;
    final ke = _ke - 1;
    widget.shell.pindahTab(_langkah[ke].tab);
    setState(() => _masukLangkah(ke));
  }

  /// Target pertama langkah ini yang sedang terpasang di layar.
  _TargetTur? _targetTerpasang() {
    for (final t in _langkah[_ke].target) {
      final ro = t.kunci.currentContext?.findRenderObject();
      if (ro is RenderBox && ro.attached && ro.hasSize) return t;
    }
    return null;
  }

  /// Mengukur posisi elemen setelah frame selesai digambar (tab sudah
  /// berpindah). [gulir] = langkah baru: gulir elemen ke tengah layar lebih
  /// dulu, lalu sorotan berdenyut.
  void _jadwalkanUkur({bool gulir = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final konteks = _targetTerpasang()?.kunci.currentContext;
      if (gulir && konteks != null) {
        Scrollable.ensureVisible(konteks, alignment: 0.5);
      }
      _ukur();
      // Sekali lagi setelah guliran diterapkan pada frame berikutnya.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _ukur();
        if (gulir) _mulaiDenyut();
        // Dan setelah kartu untuk target itu disusun.
        WidgetsBinding.instance
          ..addPostFrameCallback((_) => _naikkanBilaPerlu())
          ..scheduleFrame();
      });
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// 9-R20: kartunya hanya muat di dasar layar: elemennya digulir ke atas, tepat
  /// di bawah bar yang menempel, agar yang tersisa di atas kartu sebanyak
  /// mungkin. Setelah itu letaknya dihitung ulang dan bisa saja sudah cukup.
  void _naikkanBilaPerlu() {
    if (!mounted || _dinaikkan || _fase != _Fase.langkah) return;
    final konteks = _target?.kunci.currentContext;
    final lapisan = context.findRenderObject();
    final kartu = _letakKartu.ukuran;
    final sorotan = _sorotan;
    if (konteks == null ||
        kartu == null ||
        sorotan == null ||
        lapisan is! RenderBox) {
      return;
    }
    final susunan = _PosisiKartu.susun(
      layar: lapisan.size,
      kartu: kartu,
      sorotan: sorotan,
      panah: _target?.panah,
      aman: MediaQuery.paddingOf(context),
    );
    if (!susunan.diDasar) return;
    _dinaikkan = true;
    Scrollable.ensureVisible(konteks);
    _jadwalkanUkur();
  }

  /// Dua denyut lalu berhenti, atau terus di langkah tab (9-R15); tanpa denyut
  /// bila animasi dimatikan.
  void _mulaiDenyut() {
    final lama = AppMotion.durasi(context, _lamaSatuDenyut * _jumlahDenyut);
    if (lama == Duration.zero || _sorotan == null) {
      _denyut.value = 0;
      return;
    }
    _denyut.duration = lama;
    if (_langkah[_ke].langkahTab && GerakDiam.diizinkan) {
      _denyut
        ..value = 0
        ..repeat();
    } else {
      _denyut.forward(from: 0);
    }
  }

  /// Kotak [kunci] di koordinat lapisan ini; null bila tidak terpasang.
  Rect? _kotakDari(GlobalKey? kunci, RenderBox lapisan) {
    final ro = kunci?.currentContext?.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return null;
    // Label rail yang disembunyikan tetap terpasang dengan ukuran nol.
    if (ro.size.isEmpty) return null;
    final kiriAtas = lapisan.globalToLocal(ro.localToGlobal(Offset.zero));
    return kiriAtas & ro.size;
  }

  void _ukur() {
    if (_fase != _Fase.langkah) return;
    final target = _targetTerpasang();
    final lapisan = context.findRenderObject();
    Rect? kotak;
    if (lapisan is RenderBox && lapisan.hasSize) {
      kotak = _kotakDari(target?.kunci, lapisan);
      // 9-R1: elemen tambahan digabung ke satu sorotan (kolom cari + filter;
      // ikon + label destinasi rail, label hanya tampil ≥ 840).
      for (final kunci in target?.tambahan ?? const <GlobalKey>[]) {
        final lain = _kotakDari(kunci, lapisan);
        if (kotak != null && lain != null) kotak = kotak.expandToInclude(lain);
      }
      kotak = kotak?.inflate(target?.jarak ?? 0);
      // 9-R15: lubang & garisnya selalu utuh di dalam layar.
      final layar = (Offset.zero & lapisan.size).deflate(
        _PelukisSorotan.ruangGaris,
      );
      if (kotak != null && kotak.overlaps(layar)) {
        kotak = kotak.intersect(layar);
      }
    }
    if (kotak != _sorotan || target != _target) {
      setState(() {
        _sorotan = kotak;
        _target = target;
      });
    }
  }

  /// Ketukan di dalam lubang sorotan. Langkah tab: sama dengan mengetuk tab itu.
  /// 9-R15: langkah "KRS saya" menyalakan saringannya; langkah lihat lainnya
  /// menjelaskan kenapa belum bisa dan menunjuk tombol Lanjut.
  ///
  /// Dasar: kejujuran antarmuka — sesuatu yang disorot mengundang ketukan, jadi
  /// ketukannya harus menghasilkan hal yang sebenarnya atau penjelasan.
  void _ketuk(TapUpDetails detail) {
    if (_fase != _Fase.langkah) return;
    // 9-R20: hanya bagian yang terlihat.
    final kotak = _letakKartu.potong(_sorotan);
    if (kotak == null || !kotak.contains(detail.localPosition)) return;
    final langkah = _langkah[_ke];
    if (langkah.langkahTab) {
      _maju();
      return;
    }
    AppHaptik.ringan();
    _membalkanSorotan();
    if (langkah.cobaKrs) {
      widget.cobaKrs.nyalakan();
      setState(() {});
      return;
    }
    setState(() => _belumBisa = true);
    _goyangLanjut[_ke].currentState?.goyang();
  }

  void _membalkanSorotan() {
    if (AppMotion.durasi(context, AppMotion.lamaMembal) == Duration.zero) {
      _jadwalkanUkur();
      return;
    }
    _membal
        .animateWith(AppMotion.membal(awal: 0, akhir: 0, puncak: _puncakMembal))
        .whenComplete(() {
          // Chip yang baru menyala melebar (bercentang): ukur lagi.
          if (mounted) _ukur();
        });
  }

  void _maju() {
    // Hanya langkah tab yang memindah tab: pengguna mengetuk tab tujuan.
    final tab = _langkah[_ke].tabTujuan;
    if (tab != null) widget.shell.pindahTab(tab);
    if (_ke == _langkah.length - 1) {
      // Langkah terakhir → kartu ringkasan (tirai penuh tanpa sorotan).
      _denyut.value = 0;
      _membal.value = 0;
      setState(() {
        _fase = _Fase.ringkasan;
        _sorotan = null;
        _target = null;
      });
      return;
    }
    setState(() => _masukLangkah(_ke + 1));
  }

  /// "Mulai belajar" di kartu ringkasan: tur ditutup, akunBaru = false.
  void _selesai() {
    widget.cobaKrs.pulihkan();
    context.read<AuthProvider>().selesaiTur();
    widget.shell.pindahTab(MainShell.tabBeranda);
    Navigator.of(context).pop();
  }

  /// 9-R6: "Lewati" — tur selesai seperti di akhir (tanpa kartu ringkasan),
  /// lalu SnackBar memberi tahu tempat membuka tur lagi.
  void _lewati() {
    final messenger = ScaffoldMessenger.of(context);
    _selesai();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(TurStrings.turDilewati)));
  }

  /// 9-R6: tombol kembali Android. Langkah 2 dan seterusnya = Kembali; kartu
  /// sambutan & langkah 1 = Lewati; kartu ringkasan = Mulai belajar.
  void _tombolKembali() {
    switch (_fase) {
      case _Fase.langkah when _ke > 0:
        _mundur();
      case _Fase.sambutan || _Fase.langkah:
        _lewati();
      case _Fase.ringkasan:
        _selesai();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorotan = _fase == _Fase.langkah ? _sorotan : null;

    return PopScope(
      // Tombol kembali Android ditangani tur sendiri (9-R6).
      canPop: false,
      onPopInvokedWithResult: (sudahKeluar, _) {
        // 9-C22: kartu kabar yang terbuka ditutup lebih dulu.
        if (sudahKeluar || KendaliMaskot.bersama.kartuTerbuka) return;
        _tombolKembali();
      },
      child: GestureDetector(
        // opaque: semua ketukan ditangkap lapisan ini, layar di bawah tidak tersentuh.
        behavior: HitTestBehavior.opaque,
        // 9-R17: untuk pembaca layar yang bisa diketuk hanya area sorotannya.
        excludeFromSemantics: true,
        onTapUp: _ketuk,
        // Sorotan belum terukur (frame pertama) atau elemen tidak tampil: lapisan
        // dibangun langsung tanpa lubang. RectTween mewajibkan end non-null,
        // jadi animasi hanya dipakai bila sorotan ada.
        child: sorotan == null
            ? _lapisan(context, null)
            : TweenAnimationBuilder<Rect?>(
                // Key berganti saat sorotan muncul pertama kali agar lubang
                // tidak "tumbuh" dari pojok layar; perpindahan antar langkah
                // tetap dianimasikan.
                key: const ValueKey('sorotan'),
                tween: RectTween(end: sorotan),
                // 9-R8: melambat halus menuju elemen berikutnya.
                duration: AppMotion.durasi(context, AppMotion.panjang),
                curve: AppMotion.kurvaMelambat,
                builder: (context, lubang, _) => _lapisan(context, lubang),
              ),
      ),
    );
  }

  /// Tirai dengan lubang di [lubang] (null = tanpa lubang) + kartu fase aktif.
  Widget _lapisan(BuildContext context, Rect? lubang) {
    final scheme = Theme.of(context).colorScheme;
    // 8-R3: sudut lubang = sudut elemen + jarak sorotan (bentuknya sejajar
    // dengan elemen); elemen pil → setengah sisi terpendek lubang.
    final target = _target ?? _langkah[_ke].target.first;
    final sudutElemen = target.sudut;
    final pil = lubang == null ? 0.0 : lubang.shortestSide / 2;
    final sudut = sudutElemen == null
        ? pil
        : math.min(sudutElemen + target.jarak, pil);
    final panah = lubang == null ? null : target.panah;
    final petunjuk = _langkah[_ke].langkahTab ? target.petunjuk : null;

    final rute = _animasiRute(context);
    final aksen = context.warna.aksen;

    return Stack(
      children: [
        Positioned.fill(
          // Hanya tirai yang digambar ulang selama denyut berjalan.
          child: AnimatedBuilder(
            animation: Listenable.merge([_denyut, _membal, rute]),
            builder: (context, _) => CustomPaint(
              painter: _PelukisSorotan(
                sorotan: lubang,
                membal: _membal.value,
                tirai: scheme.scrim.withValues(alpha: _alfaTirai * rute.value),
                // 8-R3: garis sorotan kuning aksen logo, terang di atas tirai
                // gelap di kedua tema (Dasar: Von Restorff).
                garis: aksen.withValues(alpha: aksen.a * rute.value),
                sudut: sudut + math.max(0, _membal.value),
                denyut: _nilaiDenyut(_denyut.value),
                kartu: _letakKartu,
              ),
            ),
          ),
        ),
        if (lubang != null && panah != null)
          _PanahTur(arah: panah, lubang: lubang, denyut: _denyut, hadir: rute),
        // 9-R17: pembaca layar mendapat tab yang disorot sebagai tombol. Ketukan
        // jari tetap ditangani lapisan ini ([_ketuk]).
        if (lubang != null && petunjuk != null)
          Positioned.fromRect(
            rect: lubang,
            child: Semantics(
              container: true,
              button: true,
              label: petunjuk,
              onTap: _maju,
              child: const SizedBox.expand(),
            ),
          ),
        Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _PosisiKartu(
              sorotan: lubang,
              panah: panah,
              aman: MediaQuery.paddingOf(context),
              letak: _letakKartu,
            ),
            // Key baru setiap fase/langkah: kartunya masuk lagi.
            child: KeyedSubtree(key: ValueKey((_fase, _ke)), child: _kartu()),
          ),
        ),
      ],
    );
  }

  /// Kepekatan tirai di sekeliling sorotan. 9-R15: 0,72 → 0,80.
  static const _alfaTirai = 0.80;

  /// Progres controller 0→1 menjadi [_jumlahDenyut] gelombang 0→1→0.
  static double _nilaiDenyut(double t) =>
      (1 - math.cos(2 * math.pi * _jumlahDenyut * t)) / 2;

  Widget _kartu() {
    switch (_fase) {
      case _Fase.sambutan:
        return _KartuSambutan(
          letak: _letakKartu,
          onMulai: _mulai,
          onLewati: _lewati,
        );
      case _Fase.ringkasan:
        return _KartuRingkasan(letak: _letakKartu, onSelesai: _selesai);
      case _Fase.langkah:
        final target = _target ?? _langkah[_ke].target.first;
        final krsNyala = _langkah[_ke].cobaKrs && widget.cobaKrs.nyala;
        return _KartuTur(
          letak: _letakKartu,
          ke: _ke,
          total: _langkah.length,
          judul: krsNyala ? TurStrings.krsNyalaJudul : target.judul,
          isi: krsNyala ? TurStrings.krsNyalaIsi : target.isi,
          belumBisa: _belumBisa,
          kunciLanjut: _goyangLanjut[_ke],
          petunjuk: target.petunjuk,
          denyut: _denyut,
          langkahTab: _langkah[_ke].langkahTab,
          sorotan: _sorotan,
          onLewati: _lewati,
          onLanjut: _maju,
          onKembali: _ke > 0 ? _mundur : null,
        );
    }
  }
}

/// Animasi buka/tutup route tur (1 bila tidak berada di dalam route).
Animation<double> _animasiRute(BuildContext context) =>
    ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;

/// 9-R18: letak kartu tur di lapisannya, dari yang menyusunnya ([_PosisiKartu])
/// dan yang menggerakkannya ([_BingkaiKartu]) ke tirainya ([_PelukisSorotan]).
/// Pendengarnya hanya penggambaran ulang tirai, jadi boleh berubah di tengah
/// build & tata letak.
///
/// 9-R20: juga batas lubang sorotannya, yang ikut dihitung saat kartunya disusun,
/// jadi keduanya selalu dari frame yang sama.
class _LetakKartu extends ChangeNotifier {
  Rect? _kotak;
  Rect? _ruangLubang;
  double _skala = 1;
  double _hadir = 0;

  /// Seberapa jauh kaca kartunya sudah hadir (0–1).
  double get hadir => _hadir;

  /// Ukuran kartunya; null sebelum disusun.
  Size? get ukuran => _kotak?.size;

  /// [ruangLubang]: null = lubangnya tidak perlu dipotong.
  void susun(Rect kotak, {Rect? ruangLubang}) {
    if (kotak == _kotak && ruangLubang == _ruangLubang) return;
    _kotak = kotak;
    _ruangLubang = ruangLubang;
    notifyListeners();
  }

  /// 9-R20: bagian [sorotan] yang tidak tertutup kartu; null bila tidak ada.
  Rect? potong(Rect? sorotan) {
    final ruang = _ruangLubang;
    if (sorotan == null || ruang == null) return sorotan;
    final sisa = sorotan.intersect(ruang);
    return sisa.isEmpty ? null : sisa;
  }

  void gerakkan({required double skala, required double hadir}) {
    if (skala == _skala && hadir == _hadir) return;
    _skala = skala;
    _hadir = hadir;
    notifyListeners();
  }

  /// Bentuk kaca kartunya saat ini; null sebelum disusun.
  RRect? get bentuk {
    final kotak = _kotak;
    if (kotak == null) return null;
    return RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: kotak.center,
        width: kotak.width * _skala,
        height: kotak.height * _skala,
      ),
      Radius.circular(AppSizes.radiusSorotan * _skala),
    );
  }
}

/// Bingkai kartu tur: kaca bersudut 28 (9-R9; sudutnya sama dengan kartu
/// sorotan & dialog, 8-R3), sejak 9-R18 permukaan besar seperti sheet. Isinya
/// bisa digulir bila layar sangat pendek (HP landscape).
///
/// 9-R8: muncul dengan pegas (membesar tipis melewati ukurannya lalu kembali),
/// sekali setiap fase atau langkah berganti. 9-R11: yang memudar hanya isinya;
/// kacanya hadir lewat [KacaBuram.kekuatan], juga saat tur dibuka & ditutup.
class _BingkaiKartu extends StatelessWidget {
  const _BingkaiKartu({required this.letak, required this.child});

  final _LetakKartu letak;
  final Widget child;

  static const _skalaAwal = 0.92;
  static const _pudar = Interval(0, 0.5, curve: AppMotion.kurva);

  @override
  Widget build(BuildContext context) {
    final rute = _animasiRute(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, AppMotion.lamaMembal),
      builder: (context, t, isi) => AnimatedBuilder(
        animation: rute,
        builder: (context, isi) {
          final hadir = _pudar.transform(t) * rute.value;
          final skala =
              _skalaAwal +
              (1 - _skalaAwal) * AppMotion.kurvaMembal.transform(t);
          letak.gerakkan(skala: skala, hadir: hadir);
          return Transform.scale(
            scale: skala,
            child: KacaBuram.permukaan(
              kekuatan: hadir,
              // Kacanya mengental setelah kartunya berhenti membal.
              tenang: t == 1,
              child: Opacity(opacity: hadir, child: isi),
            ),
          );
        },
        child: isi,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.tepiPermukaan),
          child: TombolPolos(child: child),
        ),
      ),
    );
  }
}

/// 7-R2: kartu sambutan sebelum langkah 1 (tanpa sorotan): ilustrasi, judul,
/// apa itu Sirkel, dan tombol "Mulai tur" (9-R6: di samping "Lewati").
class _KartuSambutan extends StatelessWidget {
  const _KartuSambutan({
    required this.letak,
    required this.onMulai,
    required this.onLewati,
  });

  final _LetakKartu letak;
  final VoidCallback onMulai;
  final VoidCallback onLewati;

  /// Tinggi ilustrasi di potret; di layar pendek dikecilkan.
  static const _tinggiIlustrasi = 140.0;
  static const _ukuranLogo = 28.0;
  static const _tinggiIlustrasiPendek = 72.0;
  static const _batasLayarPendek = 560.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pendek = MediaQuery.sizeOf(context).height < _batasLayarPendek;
    final tinggi = pendek ? _tinggiIlustrasiPendek : _tinggiIlustrasi;

    return _BingkaiKartu(
      letak: letak,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: BingkaiIlustrasi(
              ringkas: pendek,
              child: Image.asset(
                AppAssets.onboarding1,
                height: tinggi,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.groups_outlined,
                  size: tinggi,
                  color: scheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.m),
          // 8-R3: LogoSirkel kecil di depan judul (identitas dari logo). 9-R16:
          // maskotnya, bila dinyalakan.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (context.maskotNyala)
                _MaskotTur(
                  raut: RautMaskot.senang,
                  ukuran: pendek ? MaskotSirkel.ukuran : _MaskotTur.besar,
                )
              else
                const LogoSirkel(ukuran: _ukuranLogo),
              const SizedBox(width: AppSizes.s),
              Flexible(
                child: Text(
                  TurStrings.sambutanJudul,
                  textAlign: TextAlign.center,
                  style: text.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            TurStrings.sambutanIsi,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.m),
          Row(
            children: [
              KetukMengecil(
                child: TextButton(
                  onPressed: onLewati,
                  child: const Text(TurStrings.lewati),
                ),
              ),
              const SizedBox(width: AppSizes.s),
              Expanded(
                child: KetukMengecil(
                  child: FilledButton(
                    onPressed: onMulai,
                    child: const Text(TurStrings.mulaiTur),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 7-R2: kartu penutup berisi 3 poin berikon dan tombol "Mulai belajar".
class _KartuRingkasan extends StatelessWidget {
  const _KartuRingkasan({required this.letak, required this.onSelesai});

  final _LetakKartu letak;
  final VoidCallback onSelesai;

  static const _ukuranLogo = 28.0;

  /// Ikon "Cari" = explore, sama dengan tab Jelajah (8-R3).
  static const _poin = [
    (Icons.explore_outlined, TurStrings.ringkasanCari),
    (Icons.event_available_outlined, TurStrings.ringkasanJadwal),
    (Icons.menu_book_outlined, TurStrings.ringkasanMateri),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final maskot = context.maskotNyala;

    return _BingkaiKartu(
      letak: letak,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 8-R3: LogoSirkel kecil di depan judul penutup; 9-R16: maskotnya.
          Row(
            children: [
              if (maskot)
                const _MaskotTur(
                  raut: RautMaskot.bangga,
                  efek: EfekMaskot.percikan,
                  ukuran: _MaskotTur.besar,
                )
              else
                const LogoSirkel(ukuran: _ukuranLogo),
              const SizedBox(width: AppSizes.s),
              Expanded(
                child: Text(TurStrings.ringkasanJudul, style: text.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          // 9-R16: maskotnya memperkenalkan diri.
          if (maskot) ...[
            Text(
              TurStrings.perkenalanMaskot,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSizes.s),
          ],
          for (final (ikon, teks) in _poin)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
              child: Row(
                children: [
                  Icon(ikon, size: AppSizes.l, color: scheme.primary),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(child: Text(teks, style: text.bodyLarge)),
                ],
              ),
            ),
          const SizedBox(height: AppSizes.m),
          KetukMengecil(
            child: FilledButton(
              onPressed: onSelesai,
              child: const Text(TurStrings.mulaiBelajar),
            ),
          ),
        ],
      ),
    );
  }
}

/// 9-R15: panah kuning di antara kartu dan tab yang harus diketuk, memantul ke
/// arah tab bersama denyut sorotannya.
///
/// Dasar: satu ajakan yang tidak bisa terlewat; arah lebih cepat terbaca daripada
/// kata "di bawah".
class _PanahTur extends StatelessWidget {
  const _PanahTur({
    required this.arah,
    required this.lubang,
    required this.denyut,
    required this.hadir,
  });

  final _ArahPanah arah;
  final Rect lubang;
  final Animation<double> denyut;
  final Animation<double> hadir;

  static const _ukuran = 40.0;
  static const _celah = AppSizes.xs;
  static const _pantul = 10.0;

  /// Ruang yang disediakan kartu untuk panah.
  static const ruang = _ukuran + _celah + _pantul;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna.aksen;
    return AnimatedBuilder(
      animation: Listenable.merge([denyut, hadir]),
      builder: (context, _) {
        final jauh =
            _celah +
            _pantul * (1 - _TurPengenalanState._nilaiDenyut(denyut.value));
        final (kiri, atas, ikon) = switch (arah) {
          _ArahPanah.bawah => (
            lubang.center.dx - _ukuran / 2,
            lubang.top - jauh - _ukuran,
            Icons.arrow_downward_rounded,
          ),
          _ArahPanah.kiri => (
            lubang.right + jauh,
            lubang.center.dy - _ukuran / 2,
            Icons.arrow_back_rounded,
          ),
        };
        return Positioned(
          left: kiri,
          top: atas,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Icon(
                ikon,
                size: _ukuran,
                color: warna.withValues(alpha: warna.a * hadir.value),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Kartu langkah: indikator titik, judul, satu kalimat manfaat, lalu tombolnya.
/// Lewati di kiri dan Kembali di kanan dibuat kecil & redup (9-R15), sehingga
/// hanya satu yang menonjol: Lanjut di langkah lihat, atau [_PerintahTab] di
/// langkah tab. Lanjut juga tampil di langkah tab bila elemennya tidak tampil.
class _KartuTur extends StatelessWidget {
  const _KartuTur({
    required this.letak,
    required this.ke,
    required this.total,
    required this.judul,
    required this.isi,
    required this.belumBisa,
    required this.kunciLanjut,
    required this.petunjuk,
    required this.denyut,
    required this.langkahTab,
    required this.sorotan,
    required this.onLewati,
    required this.onLanjut,
    required this.onKembali,
  });

  final _LetakKartu letak;
  final int ke;
  final int total;
  final String judul;
  final String isi;

  /// true = tampilkan [TurStrings.setelahTur].
  final bool belumBisa;
  final Key kunciLanjut;
  final String? petunjuk;
  final Animation<double> denyut;
  final bool langkahTab;

  /// Kotak yang disorot; null = elemennya tidak tampil.
  final Rect? sorotan;
  final VoidCallback onLewati;
  final VoidCallback onLanjut;

  /// null di langkah 1 (tombol Kembali tidak tampil).
  final VoidCallback? onKembali;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final adaSorotan = sorotan != null;
    // 9-R1: petunjuk hanya untuk langkah tab yang tabnya tampil; selain itu
    // pengguna maju lewat tombol Lanjut.
    final teksPetunjuk = langkahTab && adaSorotan ? petunjuk : null;
    final tampilLanjut = !langkahTab || !adaSorotan;
    final maskot = context.maskotNyala;

    // Tombol sekunder: kecil & redup, area ketuknya tetap 48.
    final redup = TextButton.styleFrom(
      foregroundColor: scheme.onSurfaceVariant,
      textStyle: text.labelMedium,
      minimumSize: const Size(AppSizes.buttonHeight, AppSizes.xxl),
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
    );

    final isiKartu = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Indikator titik (pengganti teks "2/6"), dengan label pembaca layar.
        PageIndicator(
          count: total,
          currentIndex: ke,
          semanticsLabel: TurStrings.langkah(ke + 1, total),
        ),
        const SizedBox(height: AppSizes.sm),
        // Umpan balik: penjelasannya berganti dengan pudar silang (KRS saya).
        AnimatedSwitcher(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          layoutBuilder: (sekarang, sebelumnya) =>
              Stack(children: [...sebelumnya, ?sekarang]),
          child: Column(
            key: ValueKey(judul),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                // 9-R16: tempat maskot di sudut kanan atas.
                padding: EdgeInsets.only(
                  right: maskot ? MaskotSirkel.ukuran + AppSizes.s : 0,
                ),
                child: Text(judul, style: text.titleMedium),
              ),
              const SizedBox(height: AppSizes.xs),
              Text(
                isi,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        UkuranHalus(
          alignment: Alignment.topLeft,
          child: belumBisa
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSizes.s),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      TurStrings.setelahTur,
                      style: text.labelLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        // 9-R15: ajakan utama langkah tab. 9-R17: perintah, bukan tombol.
        if (teksPetunjuk != null) ...[
          const SizedBox(height: AppSizes.m),
          _PerintahTab(teks: teksPetunjuk, denyut: denyut),
        ],
        const SizedBox(height: AppSizes.sm),
        SizedBox(
          width: double.infinity,
          // Wrap: huruf sangat besar → Lewati turun ke baris sendiri di
          // bawah, bukan overflow.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            verticalDirection: VerticalDirection.up,
            children: [
              KetukMengecil(
                child: TextButton(
                  style: redup,
                  onPressed: onLewati,
                  child: const Text(TurStrings.lewati),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onKembali case final kembali?)
                    KetukMengecil(
                      child: TextButton(
                        style: redup,
                        onPressed: kembali,
                        child: const Text(TurStrings.kembali),
                      ),
                    ),
                  // Langkah lihat, atau elemen langkah tab tidak sedang
                  // tampil: maju lewat tombol Lanjut (FilledButton pil).
                  if (tampilLanjut) ...[
                    const SizedBox(width: AppSizes.s),
                    KolomBergoyang(
                      key: kunciLanjut,
                      simpangan: KolomBergoyang.simpanganKecil,
                      child: KetukMengecil(
                        child: FilledButton(
                          onPressed: onLanjut,
                          child: const Text(TurStrings.lanjut),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
    return _BingkaiKartu(
      letak: letak,
      // P6: Stack. Setinggi isinya: maskotnya menempati ruang kosong di kanan
      // titik indikator & judul.
      child: maskot
          ? Stack(
              children: [
                isiKartu,
                Positioned(
                  top: 0,
                  right: 0,
                  child: _MaskotTur(
                    raut: langkahTab ? RautMaskot.kabar : RautMaskot.penasaran,
                    sorotan: sorotan,
                    letak: letak,
                  ),
                ),
              ],
            )
          : isiKartu,
    );
  }
}

/// 9-R16: maskot yang memandu tur, di kartunya: rautnya mengikuti langkahnya dan
/// matanya ke yang disorot. Maskot di halaman tetap disembunyikan, jadi hanya ada
/// satu; bila maskotnya dimatikan, kartunya memakai [LogoSirkel].
///
/// Dasar: joint attention — orang mengikuti arah pandang wajah, jadi matanya ikut
/// menunjuk ke elemen yang dijelaskan.
class _MaskotTur extends StatefulWidget {
  const _MaskotTur({
    required this.raut,
    this.efek,
    this.sorotan,
    this.letak,
    this.ukuran = MaskotSirkel.ukuran,
  });

  final RautMaskot raut;
  final EfekMaskot? efek;

  /// Yang dilirik (koordinat layar); null = melihat ke depan.
  final Rect? sorotan;

  /// 9-R20: yang dilirik bagian [sorotan] yang terlihat di samping kartunya.
  final _LetakKartu? letak;
  final double ukuran;

  /// Di kartu sambutan & ringkasan.
  static const besar = 56.0;

  @override
  State<_MaskotTur> createState() => _MaskotTurState();
}

class _MaskotTurState extends State<_MaskotTur> {
  Offset _lirik = Offset.zero;

  /// Perubahan arah yang lebih kecil dari ini diabaikan.
  static const _ambang = 0.05;

  @override
  void initState() {
    super.initState();
    _ukurNanti();
  }

  // Kartunya bergeser bersama sorotannya, jadi arahnya diukur lagi setiap kali.
  @override
  void didUpdateWidget(_MaskotTur oldWidget) {
    super.didUpdateWidget(oldWidget);
    _ukurNanti();
  }

  void _ukurNanti() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final sorotan = widget.sorotan;
    final letak = widget.letak;
    final tujuan = (letak == null ? sorotan : letak.potong(sorotan))?.center;
    final tengah = KendaliMaskot.titikTengah(context);
    final arah = tujuan == null || tengah == null
        ? Offset.zero
        : tujuan - tengah;
    final lirik = arah.distance == 0 ? Offset.zero : arah / arah.distance;
    if ((lirik - _lirik).distance < _ambang) return;
    setState(() => _lirik = lirik);
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: widget.ukuran,
      child: MaskotSirkel(
        raut: widget.raut,
        rautAwal: RautMaskot.diam,
        efek: widget.efek,
        lirik: _lirik,
      ),
    ),
  );
}

/// 9-R17: perintah "Ketuk tab …": jari kecil yang menekan seirama denyut sorotan
/// dan teks tebal berwarna primary, tanpa latar, bingkai, atau aksi. Pembaca
/// layar membacanya di tab yang disorot, jadi tidak diulang di sini.
///
/// Dasar: signifier (Norman) — yang tampak seperti tombol akan diketuk, padahal
/// yang diajarkan adalah letak tabnya.
class _PerintahTab extends StatelessWidget {
  const _PerintahTab({required this.teks, required this.denyut});

  final String teks;
  final Animation<double> denyut;

  /// Seberapa jauh jarinya mengecil saat menekan.
  static const _tekan = 0.18;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: Row(
        children: [
          AnimatedBuilder(
            animation: denyut,
            builder: (context, jari) => Transform.scale(
              scale:
                  1 - _tekan * _TurPengenalanState._nilaiDenyut(denyut.value),
              child: jari,
            ),
            child: Icon(Icons.touch_app, size: AppSizes.l, color: warna),
          ),
          const SizedBox(width: AppSizes.s),
          Expanded(
            child: Text(
              teks,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: warna, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menggambar tirai gelap selayar penuh dengan lubang bersudut membulat di
/// [lubang] (Path.combine difference) dan garis tepi tipis di sekelilingnya.
///
/// 9-R18: juga berlubang di balik [kartu], karena tepi kacanya bening: yang
/// terlihat di sana halamannya, bukan tirainya. Selama kartunya belum hadir penuh
/// lubang itu tertutup sebanyak yang belum hadir.
class _PelukisSorotan extends CustomPainter {
  _PelukisSorotan({
    required this.sorotan,
    this.membal = 0,
    required this.tirai,
    required this.garis,
    this.sudut = AppSizes.radiusM,
    this.denyut = 0,
    required this.kartu,
  }) : super(repaint: kartu);

  /// Kotak elemen yang disorot, sebelum dipotong; dan pembesarannya saat
  /// diketuk (px).
  final Rect? sorotan;
  final double membal;
  final Color tirai;
  final Color garis;

  /// Sudut lubang (8-R3): mengikuti bentuk elemen yang disorot.
  final double sudut;

  /// 0–1: kekuatan denyut garis tepi (7-R2). 0 = garis biasa.
  final double denyut;
  final _LetakKartu kartu;

  /// 9-R20: lubang yang digambar: hanya yang tidak tertutup [kartu].
  Rect? get lubang => kartu.potong(sorotan)?.inflate(membal);

  static const _tebalGaris = 2.0;

  /// Tambahan tebal dan jarak cincin luar saat denyut di puncaknya.
  static const _tambahDenyut = 4.0;

  /// Ruang di luar lubang yang dipakai garis tepinya saat denyut di puncaknya.
  static const ruangGaris = _tebalGaris + _tambahDenyut;

  @override
  void paint(Canvas canvas, Size size) {
    var layar = Path()..addRect(Offset.zero & size);
    if (kartu.bentuk case final bentuk? when kartu.hadir > 0) {
      layar = Path.combine(
        PathOperation.difference,
        layar,
        Path()..addRRect(bentuk),
      );
      if (kartu.hadir < 1) {
        canvas.drawRRect(
          bentuk,
          Paint()..color = tirai.withValues(alpha: tirai.a * (1 - kartu.hadir)),
        );
      }
    }
    final kotak = lubang;
    if (kotak == null) {
      canvas.drawPath(layar, Paint()..color = tirai);
      return;
    }
    final bulat = RRect.fromRectAndRadius(
      kotak,
      Radius.circular(math.min(sudut, kotak.shortestSide / 2)),
    );
    canvas.drawPath(
      Path.combine(PathOperation.difference, layar, Path()..addRRect(bulat)),
      Paint()..color = tirai,
    );
    canvas.drawRRect(
      bulat,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _tebalGaris + _tambahDenyut / 2 * denyut
        ..color = garis,
    );
    // Cincin luar yang membesar & memudar mengikuti denyut.
    if (denyut > 0) {
      canvas.drawRRect(
        bulat.inflate(_tambahDenyut * denyut),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _tebalGaris
          ..color = garis.withValues(alpha: 0.6 * denyut),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PelukisSorotan oldDelegate) =>
      oldDelegate.sorotan != sorotan ||
      oldDelegate.membal != membal ||
      oldDelegate.tirai != tirai ||
      oldDelegate.garis != garis ||
      oldDelegate.sudut != sudut ||
      oldDelegate.denyut != denyut ||
      oldDelegate.kartu != kartu;
}

/// Menaruh kartu di bawah sorotan bila muat, lalu di atasnya, lalu di sisi
/// kanan/kiri. Ukuran kartu yang sebenarnya dipakai.
///
/// 9-R20: tidak muat di keempatnya (elemen lebar & tinggi di layar pendek) →
/// kartunya merapat ke kanan, atau ke dasar layar bila yang tersisa di kirinya
/// terlalu sempit, dan lubang sorotannya dipotong sebelum kartu.
///
/// Dasar: kedekatan (Gestalt) — sorotan & penjelasannya harus terlihat bersamaan,
/// jadi yang dikorbankan bagian elemennya, bukan garis penandanya.
class _PosisiKartu extends SingleChildLayoutDelegate {
  _PosisiKartu({
    required this.sorotan,
    required this.panah,
    required this.aman,
    required this.letak,
  });

  final Rect? sorotan;

  /// 9-R15: panah di antara kartu & sorotan; null = tanpa panah.
  final _ArahPanah? panah;

  /// Padding aman (status bar, notch) dari MediaQuery.
  final EdgeInsets aman;

  /// Diberi tahu letak kartunya setiap kali disusun.
  final _LetakKartu letak;

  static const _jarak = AppSizes.m;

  /// 9-R18: 360 → 368, sebanyak bertambahnya padding kartunya.
  static const _lebarMaks = 368.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final lebar = (constraints.maxWidth - _jarak * 2).clamp(0.0, _lebarMaks);
    return BoxConstraints(
      maxWidth: lebar,
      maxHeight: (constraints.maxHeight - _jarak * 2).clamp(
        0.0,
        double.infinity,
      ),
    );
  }

  /// clamp yang aman bila batas atas < batas bawah.
  static double _batasi(double nilai, double bawah, double atas) =>
      atas < bawah ? bawah : nilai.clamp(bawah, atas);

  /// 9-R20: sorotan yang tersisa di kiri kartu paling sedikit selebar ini.
  static const _sisaMinimal = 160.0;

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final susunan = susun(
      layar: size,
      kartu: childSize,
      sorotan: sorotan,
      panah: panah,
      aman: aman,
    );
    letak.susun(susunan.letak & childSize, ruangLubang: susunan.ruangLubang);
    return susunan.letak;
  }

  /// Letak kartu, tempat lubangnya boleh digambar (null = seluruhnya), dan
  /// apakah kartunya terpaksa di dasar layar.
  static ({Offset letak, Rect? ruangLubang, bool diDasar}) susun({
    required Size layar,
    required Size kartu,
    required Rect? sorotan,
    required _ArahPanah? panah,
    required EdgeInsets aman,
  }) {
    final cukup = _yangCukup(layar, kartu, sorotan, panah, aman);
    if (cukup != null || sorotan == null) {
      return (letak: cukup ?? Offset.zero, ruangLubang: null, diDasar: false);
    }
    final atas = aman.top + _jarak;
    final bawah = layar.height - aman.bottom - _jarak - kartu.height;
    final dasar = Offset(
      _batasi(
        (layar.width - kartu.width) / 2,
        _jarak,
        layar.width - kartu.width - _jarak,
      ),
      bawah,
    );
    // Tab tidak pernah dipotong: seluruhnya harus bisa diketuk.
    if (panah != null) {
      return (letak: dasar, ruangLubang: null, diDasar: false);
    }
    final kiri = layar.width - aman.right - _jarak - kartu.width;
    final sisa = math.min(sorotan.right, kiri - _jarak) - sorotan.left;
    if (sisa >= math.min(_sisaMinimal, sorotan.width)) {
      return (
        letak: Offset(kiri, _batasi((atas + bawah) / 2, atas, bawah)),
        ruangLubang: Rect.fromLTRB(0, 0, kiri - _jarak, layar.height),
        diDasar: false,
      );
    }
    return (
      letak: dasar,
      ruangLubang: Rect.fromLTRB(0, 0, layar.width, bawah - _jarak),
      diDasar: true,
    );
  }

  /// Letak yang tidak menyentuh [kotak]; null bila tidak ada.
  static Offset? _yangCukup(
    Size size,
    Size anak,
    Rect? kotak,
    _ArahPanah? panah,
    EdgeInsets aman,
  ) {
    final atasAman = aman.top + _jarak;
    final bawahAman = size.height - aman.bottom - _jarak;
    // Jarak kartu ke sorotan di sisi panahnya.
    final keKartu = panah == null ? _jarak : _PanahTur.ruang + _jarak / 2;
    double x(double tengah) => _batasi(
      tengah - anak.width / 2,
      _jarak,
      size.width - anak.width - _jarak,
    );

    if (kotak == null) {
      return Offset(x(size.width / 2), (size.height - anak.height) / 2);
    }
    final y = _batasi(
      kotak.center.dy - anak.height / 2,
      atasAman,
      bawahAman - anak.height,
    );
    // Tab di rail: kartunya di samping kanan, panah di antaranya.
    if (panah == _ArahPanah.kiri &&
        size.width - kotak.right - keKartu - _jarak >= anak.width) {
      return Offset(kotak.right + keKartu, y);
    }
    if (bawahAman - kotak.bottom - _jarak >= anak.height) {
      return Offset(x(kotak.center.dx), kotak.bottom + _jarak);
    }
    final diAtas = kotak.top - keKartu;
    if (diAtas - atasAman >= anak.height) {
      return Offset(x(kotak.center.dx), diAtas - anak.height);
    }
    if (size.width - kotak.right - _jarak * 2 >= anak.width) {
      return Offset(kotak.right + _jarak, y);
    }
    if (kotak.left - _jarak * 2 >= anak.width) {
      return Offset(kotak.left - _jarak - anak.width, y);
    }
    return null;
  }

  @override
  bool shouldRelayout(covariant _PosisiKartu oldDelegate) =>
      oldDelegate.sorotan != sorotan ||
      oldDelegate.panah != panah ||
      oldDelegate.aman != aman ||
      oldDelegate.letak != letak;
}
