import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/notifikasi.dart';
import '../../../state/auth_provider.dart';
import '../../../state/notifikasi_provider.dart';
import '../notifikasi_screen.dart';
import '../notifikasi_strings.dart';

/// 9-C1: banner kabar baru di atas layar (di bawah status bar), dipasang
/// sekali lewat `MaterialApp.builder` di atas Navigator. Menampilkan
/// [NotifikasiProvider.kabarAktif] selama [lamaTampil] lalu antrean maju.
///
/// 9-C8 (gaya "Dynamic Island"): kabar datang sebagai kapsul gelap kecil di
/// tengah atas yang memekar menjadi kartu, lalu menyusut kembali menjadi
/// kapsul dan hilang.
///
/// Dasar: Apple HIG Motion — kontinuitas: kabar tumbuh dari satu titik dan
/// kembali ke titik yang sama, jadi mata tahu dari mana ia datang.
/// Dasar: show don't tell — kabar asinkron (mentor disetujui, pengingat,
/// tambahan terverifikasi) langsung terlihat tanpa harus membuka lonceng;
/// tanpa dark pattern — tidak menghalangi layar dan bisa digeser ke atas.
class BannerKabar extends StatefulWidget {
  const BannerKabar({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  /// Navigator aplikasi: banner berada di atas Navigator, jadi aksi ketuk
  /// memakai key ini (bukan Navigator.of(context)).
  final GlobalKey<NavigatorState> navigatorKey;

  /// Isi aplikasi (Navigator dari MaterialApp.builder).
  final Widget child;

  /// Key kartu banner (dipakai test untuk menemukan banner).
  static const kunciKartu = ValueKey('banner-kabar');

  /// Lama banner tampil sebelum keluar sendiri.
  static const lamaTampil = Duration(seconds: 4);

  /// Lebar maksimal kartu di layar lebar (tengah).
  static const lebarMaks = AppSizes.maxContentWidth;

  /// Bentuk untuk `MaterialApp.builder`, bisa dirangkai dengan builder lain
  /// ([dalam], misalnya KetukTutupKeyboard.builder).
  static TransitionBuilder builder(
    GlobalKey<NavigatorState> navigatorKey, {
    TransitionBuilder? dalam,
  }) => (context, child) {
    final isi = child ?? const SizedBox.shrink();
    return BannerKabar(
      navigatorKey: navigatorKey,
      child: dalam == null ? isi : dalam(context, isi),
    );
  };

  @override
  State<BannerKabar> createState() => _BannerKabarState();
}

class _BannerKabarState extends State<BannerKabar>
    with SingleTickerProviderStateMixin {
  late final NotifikasiProvider _notifikasi;
  late final AnimationController _gerak = AnimationController(vsync: this);

  /// Kabar yang sedang tampil (bisa masih di tengah animasi keluar).
  Notifikasi? _kabar;
  Timer? _timer;

  /// Jarak geser ke atas yang dianggap "tutup" (selain kecepatan lemparan).
  static const _ambangGeser = 24.0;

  /// Batas geser ke atas saat ditarik (kartu tidak ikut ditarik ke bawah).
  static const _geserMaks = 200.0;
  double _geser = 0;

  @override
  void initState() {
    super.initState();
    _notifikasi = context.read<NotifikasiProvider>();
    _notifikasi.addListener(_cekKabar);
    // Antrean yang sudah berisi diperiksa setelah frame pertama (setState
    // tidak boleh dipanggil di initState).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cekKabar();
    });
  }

  @override
  void dispose() {
    // Timer dibatalkan agar tidak menggantung (juga di test).
    _timer?.cancel();
    _notifikasi.removeListener(_cekKabar);
    _gerak.dispose();
    super.dispose();
  }

  Duration get _lamaGerak => AppMotion.durasi(context, AppMotion.pulau);

  /// Dipanggil setiap NotifikasiProvider berubah: kabar aktif baru → tampil.
  void _cekKabar() {
    // Provider bisa memberi tahu di tengah fase build: tunda ke akhir frame.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _cekKabar();
      });
      return;
    }
    final kabar = _notifikasi.kabarAktif;
    if (kabar?.id == _kabar?.id) return;
    _timer?.cancel();
    _timer = null;
    setState(() {
      _kabar = kabar;
      _geser = 0;
    });
    if (kabar == null) {
      _gerak.value = 0;
      return;
    }
    // 9-R2 (U5): lencana baru dirayakan dengan getar sekali TEPAT saat
    // kabarnya terlihat (setelah dialog gabung ditutup), sehingga tidak
    // dobel dengan getar gabung (peak–end rule).
    if (kabar.jenis == JenisNotifikasi.lencana) AppHaptik.berhasil();
    // Animasi mati → durasi 0: langsung berupa kartu, tetap tampil 4 detik.
    _gerak.duration = _lamaGerak;
    _gerak.forward(from: 0);
    _timer = Timer(BannerKabar.lamaTampil, _tutup);
  }

  /// Menyusut menjadi kapsul lalu hilang, kemudian antrean maju.
  Future<void> _tutup() async {
    _timer?.cancel();
    _timer = null;
    final id = _kabar?.id;
    if (id == null) return;
    _gerak.duration = _lamaGerak;
    await _gerak.reverse();
    if (!mounted || _kabar?.id != id) return;
    _notifikasi.tutupKabar();
  }

  /// Ketuk = aksi yang sama dengan mengetuk item di layar Notifikasi.
  void _ketuk(Notifikasi kabar) {
    final navigator = widget.navigatorKey.currentState;
    _timer?.cancel();
    _timer = null;
    _notifikasi.tutupKabar();
    if (navigator == null) return;
    ketukNotifikasi(navigator, _notifikasi, kabar, dariLayarNotifikasi: false);
  }

  void _geserAkhir(DragEndDetails detail) {
    final lempar = (detail.primaryVelocity ?? 0) < 0;
    if (lempar || _geser < -_ambangGeser) {
      _tutup();
    } else {
      setState(() => _geser = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final masuk = context.select<AuthProvider, bool>((a) => a.sudahMasuk);
    final kabar = _kabar;
    return Stack(
      children: [
        widget.child,
        if (masuk && kabar != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.m,
                  vertical: AppSizes.s,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: BannerKabar.lebarMaks,
                    ),
                    child: Transform.translate(
                      offset: Offset(0, _geser.clamp(-_geserMaks, 0.0)),
                      child: GestureDetector(
                        onVerticalDragUpdate: (d) =>
                            setState(() => _geser += d.delta.dy),
                        onVerticalDragEnd: _geserAkhir,
                        child: PulauKabar(
                          key: BannerKabar.kunciKartu,
                          gerak: _gerak,
                          child: _KartuKabar(
                            kabar: kabar,
                            onTap: () => _ketuk(kabar),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 9-C8: kapsul gelap yang memekar menjadi kartu sesuai [gerak] (0–1):
/// kapsul muncul (0 – [_akhirMuncul]), lalu lebar, tinggi, dan sudutnya
/// bertumbuh ke ukuran [child] dengan pegas, dan isinya memudar masuk.
/// Dimainkan mundur saat menutup.
///
/// Warnanya inverseSurface di kedua tema, sehingga selalu berlawanan dengan
/// layar di belakangnya; teksnya onInverseSurface.
class PulauKabar extends StatelessWidget {
  const PulauKabar({super.key, required this.gerak, required this.child});

  final Animation<double> gerak;
  final Widget child;

  /// Ukuran kapsul terhadap ukuran kartunya.
  static const _porsiLebar = 0.30;
  static const _porsiTinggi = 0.42;

  static const _akhirMuncul = 0.2;
  static const _muncul = Interval(0, _akhirMuncul, curve: AppMotion.kurva);
  static const _mekar = Interval(_akhirMuncul, 1, curve: AppMotion.kurvaPegas);
  static const _pudarIsi = Interval(0.45, 0.85, curve: AppMotion.kurva);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: gerak,
      builder: (context, isi) {
        final t = gerak.value;
        final muncul = _muncul.transform(t);
        final mekar = _mekar.transform(t);
        double porsi(double awal) => math.max(0, awal + (1 - awal) * mekar);
        return Opacity(
          opacity: muncul,
          child: Transform.scale(
            scale: 0.6 + 0.4 * muncul,
            child: ClipRRect(
              // Kapsul (sudut sangat besar) → kartu bersudut 28.
              borderRadius: BorderRadius.circular(AppSizes.radiusXL),
              child: ColoredBox(
                color: scheme.inverseSurface,
                child: Align(
                  widthFactor: porsi(_porsiLebar),
                  heightFactor: porsi(_porsiTinggi),
                  child: Opacity(opacity: _pudarIsi.transform(t), child: isi),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Isi banner: ikon kategori dalam lingkaran tonal, teks kabar (maks 2 baris,
/// penanda ** ditebalkan seperti di layar Notifikasi), dan "Baru saja".
class _KartuKabar extends StatelessWidget {
  const _KartuKabar({required this.kabar, required this.onTap});

  final Notifikasi kabar;
  final VoidCallback onTap;

  static const _ukuranIkon = 40.0;
  static const _opasitasWaktu = 0.8;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final teksPolos = kabar.teks.replaceAll(NotifikasiStrings.penandaTebal, '');

    // Pembaca layar langsung membacakan kabar (liveRegion) beserta teks lengkap.
    return Semantics(
      container: true,
      liveRegion: true,
      button: true,
      label: NotifikasiStrings.labelBanner(teksPolos),
      onTap: onTap,
      excludeSemantics: true,
      // Sistem desain: tanpa bayangan; banner dipisahkan dari isi layar oleh
      // warna gelapnya (PulauKabar), yang juga memotong sudutnya.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            // Target ketuk ≥ 48.
            constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: Row(
                children: [
                  IkonNotifikasi(kabar.jenis, ukuran: _ukuranIkon),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onInverseSurface,
                            ),
                            children: NotifikasiScreen.uraiTebal(
                              kabar.teks,
                              const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          NotifikasiStrings.baruSaja,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onInverseSurface.withValues(
                              alpha: _opasitasWaktu,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
