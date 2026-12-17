import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/auth_provider.dart';
import '../shell/main_shell.dart';
import 'tur_kunci.dart';
import 'tur_strings.dart';

/// Memulai tur pengenalan interaktif di atas MainShell.
///
/// Dipanggil otomatis setelah daftar akun (AuthProvider.akunBaru) dan bisa
/// diputar ulang dari menu "Panduan aplikasi". [shell] diisi bila dipanggil
/// dari state MainShell sendiri; selain itu dicari dari [context].
Future<void> mulaiTur(BuildContext context, {MainShellState? shell}) async {
  final kerangka = shell ?? MainShell.maybeOf(context);
  if (kerangka == null) return;
  await Navigator.of(context).push(_RuteTur(kerangka));
}

/// Route transparan berisi lapisan tur. Layar di bawahnya tetap tampil dan
/// tetap bisa berganti tab; tombol kembali dimatikan (tur tidak bisa dilewati).
class _RuteTur extends PageRouteBuilder<void> {
  _RuteTur(MainShellState shell)
    : super(
        opaque: false,
        barrierDismissible: false,
        transitionDuration: AppMotion.sedang,
        reverseTransitionDuration: AppMotion.sedang,
        pageBuilder: (context, animasi, animasiKedua) =>
            _TurPengenalan(shell: shell),
        transitionsBuilder: (context, animasi, animasiKedua, child) =>
            FadeTransition(opacity: animasi, child: child),
      );
}

/// Elemen yang disorot beserta penjelasannya.
class _TargetTur {
  const _TargetTur(this.kunci, this.judul, this.isi);

  final GlobalKey kunci;
  final String judul;
  final String isi;
}

/// Satu langkah tur. Target pertama yang sedang terpasang di layar yang dipakai
/// (misalnya kartu sesi bila ada, bila tidak bagian mata kuliah).
class _LangkahTur {
  const _LangkahTur({required this.target, this.tab, this.tabSaatDiketuk});

  final List<_TargetTur> target;

  /// Tab yang dibuka otomatis saat langkah dimulai.
  final int? tab;

  /// Tab yang dibuka saat sorotan diketuk (misalnya mengetuk tab Materi).
  final int? tabSaatDiketuk;
}

/// Enam langkah fitur utama: sesi di Beranda, cari, filter, kartu sirkel,
/// tab Materi, dan Jadi mentor di Profil.
List<_LangkahTur> get _daftarLangkah => [
  _LangkahTur(
    tab: MainShell.tabBeranda,
    target: [
      _TargetTur(
        TurKunci.berandaSesi,
        TurStrings.sesiJudul,
        TurStrings.sesiIsi,
      ),
      _TargetTur(
        TurKunci.berandaMataKuliah,
        TurStrings.mataKuliahJudul,
        TurStrings.mataKuliahIsi,
      ),
    ],
  ),
  _LangkahTur(
    tab: MainShell.tabJelajah,
    target: [
      _TargetTur(
        TurKunci.cariJelajah,
        TurStrings.cariJudul,
        TurStrings.cariIsi,
      ),
    ],
  ),
  _LangkahTur(
    tab: MainShell.tabJelajah,
    target: [
      _TargetTur(
        TurKunci.filterJelajah,
        TurStrings.filterJudul,
        TurStrings.filterIsi,
      ),
    ],
  ),
  _LangkahTur(
    tab: MainShell.tabJelajah,
    target: [
      _TargetTur(
        TurKunci.kartuSirkel,
        TurStrings.kartuJudul,
        TurStrings.kartuIsi,
      ),
    ],
  ),
  _LangkahTur(
    tabSaatDiketuk: MainShell.tabMateri,
    target: [
      _TargetTur(
        TurKunci.navMateri,
        TurStrings.materiJudul,
        TurStrings.materiIsi,
      ),
      _TargetTur(
        TurKunci.navMateriRail,
        TurStrings.materiJudul,
        TurStrings.materiIsi,
      ),
    ],
  ),
  _LangkahTur(
    tab: MainShell.tabProfil,
    target: [
      _TargetTur(
        TurKunci.jadiMentor,
        TurStrings.mentorJudul,
        TurStrings.mentorIsi,
      ),
      _TargetTur(
        TurKunci.navProfil,
        TurStrings.profilJudul,
        TurStrings.profilIsi,
      ),
    ],
  ),
];

/// Lapisan tur: tirai gelap dengan lubang sorotan + kartu penjelasan singkat.
/// Tidak ada tombol Lewati; pengguna maju dengan mengetuk elemen yang disorot
/// (atau tombol Lanjut bila elemennya tidak sedang tampil).
class _TurPengenalan extends StatefulWidget {
  const _TurPengenalan({required this.shell});

  final MainShellState shell;

  @override
  State<_TurPengenalan> createState() => _TurPengenalanState();
}

class _TurPengenalanState extends State<_TurPengenalan>
    with WidgetsBindingObserver {
  final _langkah = _daftarLangkah;
  int _ke = 0;

  /// Kotak sorotan di koordinat lapisan ini; null = elemen tidak ditemukan.
  Rect? _sorotan;
  _TargetTur? _target;

  /// Jarak lubang sorotan dari tepi elemen.
  static const _jarakSorotan = AppSizes.s;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Pindah tab (setState MainShell) tidak boleh terjadi saat build route ini,
    // jadi langkah pertama dimulai setelah frame pertama.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _masukLangkah(0);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Ukuran layar berubah (rotasi, jendela) → posisi sorotan dihitung ulang.
  @override
  void didChangeMetrics() => _jadwalkanUkur();

  void _masukLangkah(int ke) {
    _ke = ke;
    final tab = _langkah[ke].tab;
    if (tab != null) widget.shell.pindahTab(tab);
    _jadwalkanUkur(gulir: true);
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
  /// berpindah). [gulir] = gulir elemen ke tengah layar lebih dulu.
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
        if (mounted) _ukur();
      });
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  /// Kotak [kunci] di koordinat lapisan ini; null bila tidak terpasang.
  Rect? _kotakDari(GlobalKey? kunci, RenderBox lapisan) {
    final ro = kunci?.currentContext?.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return null;
    final kiriAtas = lapisan.globalToLocal(ro.localToGlobal(Offset.zero));
    return kiriAtas & ro.size;
  }

  void _ukur() {
    final target = _targetTerpasang();
    final lapisan = context.findRenderObject();
    Rect? kotak;
    if (lapisan is RenderBox && lapisan.hasSize) {
      kotak = _kotakDari(target?.kunci, lapisan);
      // Destinasi Materi di rail: ikon + label (label hanya tampil ≥ 840).
      if (kotak != null && target?.kunci == TurKunci.navMateriRail) {
        final label = _kotakDari(TurKunci.navMateriRailLabel, lapisan);
        if (label != null) kotak = kotak.expandToInclude(label);
      }
      kotak = kotak?.inflate(_jarakSorotan);
    }
    if (kotak != _sorotan || target != _target) {
      setState(() {
        _sorotan = kotak;
        _target = target;
      });
    }
  }

  /// Ketukan di dalam lubang sorotan = mengetuk elemennya → langkah berikutnya.
  void _ketuk(TapUpDetails detail) {
    final kotak = _sorotan;
    if (kotak != null && kotak.contains(detail.localPosition)) _maju();
  }

  void _maju() {
    final tab = _langkah[_ke].tabSaatDiketuk;
    if (tab != null) widget.shell.pindahTab(tab);
    if (_ke == _langkah.length - 1) {
      _selesai();
      return;
    }
    setState(() => _masukLangkah(_ke + 1));
  }

  void _selesai() {
    context.read<AuthProvider>().selesaiTur();
    widget.shell.pindahTab(MainShell.tabBeranda);
    // Messenger diambil sebelum route tur ditutup; SnackBar tampil di MainShell.
    final messenger = ScaffoldMessenger.of(widget.shell.context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(TurStrings.siapBelajar)));
  }

  @override
  Widget build(BuildContext context) {
    final sorotan = _sorotan;

    return PopScope(
      // Tombol kembali Android tidak menutup tur.
      canPop: false,
      child: GestureDetector(
        // opaque: semua ketukan ditangkap lapisan ini, layar di bawah tidak tersentuh.
        behavior: HitTestBehavior.opaque,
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
                duration: AppMotion.durasi(context, AppMotion.sedang),
                curve: AppMotion.kurva,
                builder: (context, lubang, _) => _lapisan(context, lubang),
              ),
      ),
    );
  }

  /// Tirai dengan lubang di [lubang] (null = tanpa lubang) + kartu penjelasan.
  Widget _lapisan(BuildContext context, Rect? lubang) {
    final scheme = Theme.of(context).colorScheme;
    final target = _target ?? _langkah[_ke].target.first;
    final terang = Theme.of(context).brightness == Brightness.light;

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _PelukisSorotan(
              lubang: lubang,
              tirai: scheme.scrim.withValues(alpha: 0.72),
              garis: terang ? scheme.inversePrimary : scheme.primary,
            ),
          ),
        ),
        Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _PosisiKartu(
              sorotan: lubang,
              aman: MediaQuery.paddingOf(context),
            ),
            child: _KartuTur(
              langkah: TurStrings.langkah(_ke + 1, _langkah.length),
              judul: target.judul,
              isi: target.isi,
              adaSorotan: _sorotan != null,
              terakhir: _ke == _langkah.length - 1,
              onLanjut: _maju,
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu penjelasan: indikator langkah, judul, satu kalimat, dan petunjuk ketuk.
class _KartuTur extends StatelessWidget {
  const _KartuTur({
    required this.langkah,
    required this.judul,
    required this.isi,
    required this.adaSorotan,
    required this.terakhir,
    required this.onLanjut,
  });

  final String langkah;
  final String judul;
  final String isi;
  final bool adaSorotan;
  final bool terakhir;
  final VoidCallback onLanjut;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(AppSizes.radiusL),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        // Umpan balik: isi kartu berganti dengan fade setiap pindah langkah.
        child: AnimatedSwitcher(
          duration: AppMotion.durasi(context, AppMotion.pendek),
          child: Column(
            key: ValueKey(langkah),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                langkah,
                style: text.labelMedium?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: AppSizes.xs),
              Text(judul, style: text.titleMedium),
              const SizedBox(height: AppSizes.xs),
              Text(
                isi,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              if (adaSorotan)
                Row(
                  children: [
                    Icon(
                      Icons.touch_app,
                      size: AppSizes.iconS,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: AppSizes.xs),
                    Flexible(
                      child: Text(
                        TurStrings.ketukSorotan,
                        style: text.labelLarge?.copyWith(color: scheme.primary),
                      ),
                    ),
                  ],
                )
              else
                // Elemen tidak sedang tampil (misalnya daftar kosong): maju
                // lewat tombol agar tur tetap bisa diselesaikan.
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: onLanjut,
                    child: Text(
                      terakhir ? TurStrings.selesai : TurStrings.lanjut,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Menggambar tirai gelap selayar penuh dengan lubang bersudut membulat di
/// [lubang] (Path.combine difference) dan garis tepi tipis di sekelilingnya.
class _PelukisSorotan extends CustomPainter {
  _PelukisSorotan({
    required this.lubang,
    required this.tirai,
    required this.garis,
  });

  final Rect? lubang;
  final Color tirai;
  final Color garis;

  static const _tebalGaris = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final layar = Path()..addRect(Offset.zero & size);
    final kotak = lubang;
    if (kotak == null) {
      canvas.drawPath(layar, Paint()..color = tirai);
      return;
    }
    final bulat = RRect.fromRectAndRadius(
      kotak,
      const Radius.circular(AppSizes.radiusM),
    );
    canvas.drawPath(
      Path.combine(PathOperation.difference, layar, Path()..addRRect(bulat)),
      Paint()..color = tirai,
    );
    canvas.drawRRect(
      bulat,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _tebalGaris
        ..color = garis,
    );
  }

  @override
  bool shouldRepaint(covariant _PelukisSorotan oldDelegate) =>
      oldDelegate.lubang != lubang ||
      oldDelegate.tirai != tirai ||
      oldDelegate.garis != garis;
}

/// Menaruh kartu di bawah sorotan bila muat, lalu di atasnya, lalu di sisi
/// kanan/kiri (HP landscape), dan terakhir di dasar layar. Ukuran kartu yang
/// sebenarnya dipakai, jadi kartu tidak pernah menutupi elemen yang disorot
/// selama masih ada ruang.
class _PosisiKartu extends SingleChildLayoutDelegate {
  _PosisiKartu({required this.sorotan, required this.aman});

  final Rect? sorotan;

  /// Padding aman (status bar, notch) dari MediaQuery.
  final EdgeInsets aman;

  static const _jarak = AppSizes.m;
  static const _lebarMaks = 360.0;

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

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final anak = childSize;
    final atasAman = aman.top + _jarak;
    final bawahAman = size.height - aman.bottom - _jarak;
    double x(double tengah) => _batasi(
      tengah - anak.width / 2,
      _jarak,
      size.width - anak.width - _jarak,
    );

    final kotak = sorotan;
    if (kotak == null) {
      return Offset(x(size.width / 2), (size.height - anak.height) / 2);
    }
    if (bawahAman - kotak.bottom - _jarak >= anak.height) {
      return Offset(x(kotak.center.dx), kotak.bottom + _jarak);
    }
    if (kotak.top - _jarak - atasAman >= anak.height) {
      return Offset(x(kotak.center.dx), kotak.top - _jarak - anak.height);
    }
    final y = _batasi(
      kotak.center.dy - anak.height / 2,
      atasAman,
      bawahAman - anak.height,
    );
    if (size.width - kotak.right - _jarak * 2 >= anak.width) {
      return Offset(kotak.right + _jarak, y);
    }
    if (kotak.left - _jarak * 2 >= anak.width) {
      return Offset(kotak.left - _jarak - anak.width, y);
    }
    return Offset(x(size.width / 2), bawahAman - anak.height);
  }

  @override
  bool shouldRelayout(covariant _PosisiKartu oldDelegate) =>
      oldDelegate.sorotan != sorotan || oldDelegate.aman != aman;
}
