import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/notifikasi_provider.dart';
import 'kaca_buram.dart';
import 'penghalang_bawah.dart';

/// 9-C9: pulau aksi — konfirmasi sukses satu baris yang memekar sebentar
/// (±[AppMotion.pulauAksi]). 9-C10: berupa kapsul kaca di BAWAH layar, tepat di
/// atas kapsul tab, bar aksi bawah, atau keyboard ([DiAtasPenghalang]).
///
/// Dipakai HANYA untuk konfirmasi sukses tanpa tombol: disimpan, tautan
/// disalin, laporan & penilaian terkirim, profil/sandi/Mata kuliahmu
/// diperbarui, perubahan disimpan. Yang punya aksi (Urungkan), galat, dan hasil
/// besar (sirkel terbit, dibatalkan, akun dibuat) tetap SnackBar.
///
/// Tidak masuk daftar notifikasi dan tidak menambah badge. Kabar notifikasi
/// didahulukan; pulau aksi menunggu, dan yang terbaru mengganti yang lama.
/// Tempatnya sama dengan SnackBar, jadi SnackBar yang masih tampil ditutup
/// (sebaliknya diatur BannerKabar).
///
/// Ambil sebelum halaman ditutup, seperti ScaffoldMessenger:
/// `final pulau = PulauAksi.dari(context); … pulau.tampilkan(teks);`
class PulauAksi {
  const PulauAksi._(this._notifikasi, this._lapisan, this._messenger);

  factory PulauAksi.dari(BuildContext context) => PulauAksi._(
    context.read<NotifikasiProvider?>(),
    Overlay.maybeOf(context, rootOverlay: true),
    ScaffoldMessenger.maybeOf(context),
  );

  final NotifikasiProvider? _notifikasi;
  final OverlayState? _lapisan;
  final ScaffoldMessengerState? _messenger;

  /// Pulau terakhir di Overlay (layar tanpa BannerKabar).
  static OverlayEntry? _lepas;

  void tampilkan(String teks) {
    final messenger = _messenger;
    if (messenger != null && messenger.mounted) {
      messenger.removeCurrentSnackBar();
    }
    final notifikasi = _notifikasi;
    if (notifikasi != null && notifikasi.pulauTerpasang) {
      notifikasi.tampilkanAksi(teks);
      return;
    }
    // Layar yang dipasang tanpa BannerKabar (cuplikan, test): pulau yang sama
    // di Overlay Navigator, tanpa antrean.
    final lapisan = _lapisan;
    if (lapisan == null || !lapisan.mounted) return;
    _hapus(_lepas);
    late final OverlayEntry entri;
    entri = OverlayEntry(
      builder: (_) => _PulauLepas(teks: teks, saatSelesai: () => _hapus(entri)),
    );
    _lepas = entri;
    lapisan.insert(entri);
  }

  static void _hapus(OverlayEntry? entri) {
    if (entri == null || !identical(entri, _lepas)) return;
    _lepas = null;
    if (entri.mounted) entri.remove();
  }
}

/// 9-C10: meletakkan [child] di tengah bawah layar, di atas yang tertinggi dari
/// keyboard, area sistem, dan [PenghalangBawah] yang sedang terlihat. Letaknya
/// ikut bila penghalangnya berubah (halaman berganti, keyboard menutup). Tidak
/// menerima sentuhan, jadi tidak pernah menghalangi apa pun.
class DiAtasPenghalang extends StatefulWidget {
  const DiAtasPenghalang({super.key, required this.child});

  final Widget child;

  @override
  State<DiAtasPenghalang> createState() => _DiAtasPenghalangState();
}

class _DiAtasPenghalangState extends State<DiAtasPenghalang> {
  double _ruang = 0;
  double _tinggiLayar = 0;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(_pantau);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tinggiLayar = MediaQuery.sizeOf(context).height;
    _ruang = PenghalangBawah.ruang(_tinggiLayar);
  }

  /// Diperiksa setelah setiap frame yang memang digambar; tidak meminta frame
  /// baru, jadi tidak ada kerja saat layar diam.
  void _pantau(Duration _) {
    if (!mounted) return;
    final ruang = PenghalangBawah.ruang(_tinggiLayar);
    if ((ruang - _ruang).abs() > 0.5) setState(() => _ruang = ruang);
    SchedulerBinding.instance.addPostFrameCallback(_pantau);
  }

  @override
  Widget build(BuildContext context) {
    final aman = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final dasar = math.max(math.max(aman.bottom, keyboard), _ruang);
    return Align(
      alignment: Alignment.bottomCenter,
      child: IgnorePointer(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            aman.left + AppSizes.m,
            aman.top,
            aman.right + AppSizes.m,
            dasar + AppSizes.s,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Isi pulau aksi: centang + satu kalimat, selebar isinya.
class IsiPulauAksi extends StatelessWidget {
  const IsiPulauAksi(this.teks, {super.key, required this.gerak});

  final String teks;

  /// Gerak pulaunya; ikon membal terakhir ([IkonPulau]).
  final Animation<double> gerak;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _tinggi),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.m,
            vertical: AppSizes.s,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IkonPulau(
                gerak: gerak,
                child: Icon(
                  Icons.check_circle,
                  size: AppSizes.l,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: AppSizes.s),
              Flexible(
                child: Text(
                  teks,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: scheme.onSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _tinggi = 40.0;
}

/// 9-C10: kapsul kaca yang memekar pendek dari bawah menjadi [child] sesuai
/// [gerak] (0–1), lalu menyusut kembali ke bawah.
///
/// - membuka: kacanya hadir lewat [KacaBuram.kekuatan] (bukan opasitas, 9-R11)
///   sambil naik; LEBAR dan TINGGI memekar dengan pegas masing-masing, lebar
///   lebih dulu, tinggi menyusul ±[AppMotion.jedaTinggiPulau]; isinya masuk
///   (0,9 → 1 + pudar) setelah bentuknya hampir penuh, dan ikonnya membal
///   terakhir;
/// - menutup (dimainkan mundur): isi hilang dulu, bentuk menyusut ke bawah.
///
/// Yang dianimasikan bentuknya, bukan skala teksnya, jadi teks tidak pernah
/// gepeng.
class KapsulAksi extends StatelessWidget {
  const KapsulAksi({super.key, required this.gerak, required this.child});

  final Animation<double> gerak;
  final Widget child;

  /// Ukuran awal kapsul terhadap ukuran penuhnya.
  static const _porsiLebar = 0.55;
  static const _porsiTinggi = 0.55;

  static const _hadir = Interval(0, 0.3, curve: AppMotion.kurva);
  static const _lebar = Interval(0, 0.8, curve: KurvaMembal(0.08));
  static final _tinggi = Interval(
    AppMotion.jedaTinggiPulau.inMicroseconds / AppMotion.pulau.inMicroseconds,
    0.92,
    curve: const KurvaMembal(0.12),
  );
  static const _pudarIsi = Interval(0.26, 0.5, curve: AppMotion.kurva);
  static const _skalaIsi = Interval(0.26, 0.7, curve: AppMotion.kurva);

  /// Menutup: tanpa pantulan, dan isinya hilang sebelum bentuknya menyusut.
  static const _susut = Interval(0, 0.6, curve: AppMotion.kurva);
  static const _pudarTutup = Interval(0.55, 0.9);
  static const _skalaIsiAwal = 0.9;

  /// Kapsul datang dari & kembali ke sejauh ini di bawah tempatnya.
  static const _naik = 16.0;

  static const _bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusXL)),
  );

  /// Lebar & tinggi kapsul terhadap ukuran penuhnya pada progres [t]; melewati
  /// 1 sekali saat membuka.
  static (double lebar, double tinggi) ukuranPada(
    double t, {
    bool menutup = false,
  }) {
    double porsi(double awal, double mekar) => awal + (1 - awal) * mekar;
    final lebar = menutup ? _susut : _lebar;
    final tinggi = menutup ? _susut : _tinggi;
    return (
      math.max(0, porsi(_porsiLebar, lebar.transform(t))),
      math.max(0, porsi(_porsiTinggi, tinggi.transform(t))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: gerak,
      builder: (context, isi) {
        final t = gerak.value;
        final menutup = gerak.status == AnimationStatus.reverse;
        final hadir = _hadir.transform(t);
        final (lebar, tinggi) = ukuranPada(t, menutup: menutup);
        return Transform.translate(
          offset: Offset(0, _naik * (1 - hadir)),
          // Layoutnya paling besar seukuran isinya; lonjakannya digambar
          // melewati tepinya.
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomSingleChildLayout(
                  delegate: _LatarLebih(
                    lebar: math.max(1, lebar),
                    tinggi: math.max(1, tinggi),
                  ),
                  child: KacaBuram.tebal(
                    bentuk: _bentuk,
                    kekuatan: hadir,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              ClipPath(
                clipper: const ShapeBorderClipper(shape: _bentuk),
                child: Align(
                  widthFactor: math.min(1, lebar),
                  heightFactor: math.min(1, tinggi),
                  // Yang memudar hanya isinya, bukan kacanya.
                  child: Opacity(
                    opacity: (menutup ? _pudarTutup : _pudarIsi).transform(t),
                    child: Transform.scale(
                      scale: menutup
                          ? 1
                          : _skalaIsiAwal +
                                (1 - _skalaIsiAwal) * _skalaIsi.transform(t),
                      child: isi,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: child,
    );
  }
}

/// Memperbesar latar di luar kotaknya: ke kiri-kanan sama rata, dan ke atas.
class _LatarLebih extends SingleChildLayoutDelegate {
  const _LatarLebih({required this.lebar, required this.tinggi});

  final double lebar;
  final double tinggi;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints batas) =>
      BoxConstraints.tight(
        Size(batas.maxWidth * lebar, batas.maxHeight * tinggi),
      );

  @override
  Offset getPositionForChild(Size ukuran, Size anak) =>
      Offset((ukuran.width - anak.width) / 2, ukuran.height - anak.height);

  @override
  bool shouldRelayout(_LatarLebih lama) =>
      lama.lebar != lebar || lama.tinggi != tinggi;
}

/// 9-C9: ikon di dalam pulau yang membal paling akhir, setelah isinya tampil.
class IkonPulau extends StatelessWidget {
  const IkonPulau({super.key, required this.gerak, required this.child});

  final Animation<double> gerak;
  final Widget child;

  static const _membal = Interval(0.55, 1, curve: KurvaMembal(0.3));
  static const _skalaAwal = 0.6;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: gerak,
    builder: (context, ikon) => Transform.scale(
      scale: gerak.status == AnimationStatus.reverse
          ? 1
          : _skalaAwal + (1 - _skalaAwal) * _membal.transform(gerak.value),
      child: ikon,
    ),
    child: child,
  );
}

/// Pulau aksi yang berdiri sendiri di Overlay (lihat [PulauAksi.tampilkan]).
class _PulauLepas extends StatefulWidget {
  const _PulauLepas({required this.teks, required this.saatSelesai});

  final String teks;
  final VoidCallback saatSelesai;

  @override
  State<_PulauLepas> createState() => _PulauLepasState();
}

class _PulauLepasState extends State<_PulauLepas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _gerak = AnimationController(vsync: this);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    _gerak
      ..duration = AppMotion.durasi(context, AppMotion.pulau)
      ..forward();
    _timer = Timer(AppMotion.pulauAksi, _tutup);
  }

  Future<void> _tutup() async {
    await _gerak.reverse();
    if (mounted) widget.saatSelesai();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _gerak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DiAtasPenghalang(
    child: KapsulAksi(
      gerak: _gerak,
      child: IsiPulauAksi(widget.teks, gerak: _gerak),
    ),
  );
}
