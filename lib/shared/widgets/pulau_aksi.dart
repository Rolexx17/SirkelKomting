import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/notifikasi_provider.dart';

/// 9-C9: pulau aksi — konfirmasi sukses satu baris yang memekar sebentar
/// (±[AppMotion.pulauAksi]) di atas layar, di pulau yang sama dengan kabar baru
/// (BannerKabar).
///
/// Dipakai HANYA untuk konfirmasi sukses tanpa tombol: disimpan, tautan
/// disalin, laporan & penilaian terkirim, profil/sandi/Mata kuliahmu
/// diperbarui, perubahan disimpan. Yang punya aksi (Urungkan), galat, dan hasil
/// besar (sirkel terbit, dibatalkan, akun dibuat) tetap SnackBar.
///
/// Tidak masuk daftar notifikasi dan tidak menambah badge. Kabar notifikasi
/// didahulukan; pulau aksi menunggu, dan yang terbaru mengganti yang lama.
///
/// Ambil sebelum halaman ditutup, seperti ScaffoldMessenger:
/// `final pulau = PulauAksi.dari(context); … pulau.tampilkan(teks);`
class PulauAksi {
  const PulauAksi._(this._notifikasi, this._lapisan);

  factory PulauAksi.dari(BuildContext context) => PulauAksi._(
    context.read<NotifikasiProvider?>(),
    Overlay.maybeOf(context, rootOverlay: true),
  );

  final NotifikasiProvider? _notifikasi;
  final OverlayState? _lapisan;

  /// Pulau terakhir di Overlay (layar tanpa BannerKabar).
  static OverlayEntry? _lepas;

  void tampilkan(String teks) {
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
                  color: scheme.inversePrimary,
                ),
              ),
              const SizedBox(width: AppSizes.s),
              Flexible(
                child: Text(
                  teks,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: scheme.onInverseSurface),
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

/// 9-C8: kapsul gelap yang memekar menjadi [child] sesuai [gerak] (0–1).
///
/// 9-C9 (seperti di iPhone):
/// - membuka: kapsul muncul (0 – [titikKapsul]); LEBAR dan TINGGI memekar
///   dengan pegas masing-masing, lebar lebih dulu, tinggi menyusul
///   ±[AppMotion.jedaTinggiPulau]; isi masuk (0,9 → 1 + pudar) setelah bentuknya
///   hampir penuh, dan ikonnya membal terakhir;
/// - menutup (dimainkan mundur): isi hilang dulu, bentuk menyusut menjadi
///   kapsul, lalu kapsulnya pergi ke atas.
///
/// Yang dianimasikan bentuknya, bukan skala teksnya, jadi teks tidak pernah
/// gepeng. Warnanya inverseSurface di kedua tema, sehingga selalu berlawanan
/// dengan layar di belakangnya; teksnya onInverseSurface.
class PulauKabar extends StatelessWidget {
  const PulauKabar({
    super.key,
    required this.gerak,
    this.regang = 0,
    required this.child,
  });

  final Animation<double> gerak;

  /// Tambahan tinggi (px) saat ditarik ke bawah.
  final double regang;
  final Widget child;

  /// Progres saat pulau berupa kapsul utuh; berganti isi terjadi di sini.
  static const titikKapsul = 0.14;

  /// Ukuran kapsul terhadap ukuran kartunya.
  static const _porsiLebar = 0.30;
  static const _porsiTinggi = 0.42;

  static const _muncul = Interval(0, titikKapsul, curve: AppMotion.kurva);
  static const _lebar = Interval(titikKapsul, 0.86, curve: KurvaMembal(0.08));
  static final _tinggi = Interval(
    titikKapsul +
        AppMotion.jedaTinggiPulau.inMicroseconds /
            AppMotion.pulau.inMicroseconds,
    0.96,
    curve: const KurvaMembal(0.12),
  );
  static const _pudarIsi = Interval(0.42, 0.66, curve: AppMotion.kurva);
  static const _skalaIsi = Interval(0.42, 0.8, curve: AppMotion.kurva);

  /// Menutup: tanpa pantulan, dan isinya hilang sebelum bentuknya menyusut.
  static const _susut = Interval(titikKapsul, 0.66, curve: AppMotion.kurva);
  static const _pudarTutup = Interval(0.62, 0.9);
  static const _skalaIsiAwal = 0.9;
  static const _naikKeluar = 24.0;

  /// Lebar & tinggi pulau terhadap kartunya pada progres [t]; melewati 1 sekali
  /// saat membuka.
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
    final warna = Theme.of(context).colorScheme.inverseSurface;
    // Kapsul (sudut lebih besar dari tingginya) → kartu bersudut 28.
    final sudut = BorderRadius.circular(AppSizes.radiusXL);
    return AnimatedBuilder(
      animation: gerak,
      builder: (context, isi) {
        final t = gerak.value;
        final menutup = gerak.status == AnimationStatus.reverse;
        final muncul = _muncul.transform(t);
        final (lebar, tinggi) = ukuranPada(t, menutup: menutup);
        return Opacity(
          opacity: muncul,
          child: Transform.translate(
            offset: Offset(0, menutup ? -_naikKeluar * (1 - muncul) : 0),
            child: Transform.scale(
              scale: 0.6 + 0.4 * muncul,
              child: _Bentuk(
                lebar: lebar,
                tinggi: tinggi,
                regang: regang,
                sudut: sudut,
                warna: warna,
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
          ),
        );
      },
      child: child,
    );
  }
}

/// Latar pulau + isinya. Layoutnya paling besar seukuran isinya; lonjakan dan
/// regangan digambar melewati tepinya, sehingga pantulannya terlihat walau
/// kartunya sudah selebar layar.
class _Bentuk extends StatelessWidget {
  const _Bentuk({
    required this.lebar,
    required this.tinggi,
    required this.regang,
    required this.sudut,
    required this.warna,
    required this.child,
  });

  final double lebar;
  final double tinggi;
  final double regang;
  final BorderRadius sudut;
  final Color warna;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _LatarLebih(
              lebar: math.max(1, lebar),
              tinggi: math.max(1, tinggi),
              regang: regang,
            ),
            child: ClipRRect(
              borderRadius: sudut,
              child: ColoredBox(color: warna, child: const SizedBox.expand()),
            ),
          ),
        ),
        ClipRRect(
          borderRadius: sudut,
          child: Align(
            widthFactor: math.min(1, lebar),
            heightFactor: math.min(1, tinggi),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// Memperbesar latar di luar kotaknya: ke kiri-kanan sama rata, dan ke bawah.
class _LatarLebih extends SingleChildLayoutDelegate {
  const _LatarLebih({
    required this.lebar,
    required this.tinggi,
    required this.regang,
  });

  final double lebar;
  final double tinggi;
  final double regang;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints batas) =>
      BoxConstraints.tight(
        Size(
          batas.maxWidth * lebar,
          math.max(0, batas.maxHeight * tinggi + regang),
        ),
      );

  @override
  Offset getPositionForChild(Size ukuran, Size anak) =>
      Offset((ukuran.width - anak.width) / 2, 0);

  @override
  bool shouldRelayout(_LatarLebih lama) =>
      lama.lebar != lebar || lama.tinggi != tinggi || lama.regang != regang;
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
/// Tidak menerima sentuhan, jadi tidak pernah menghalangi apa pun.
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
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: IgnorePointer(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.m,
              vertical: AppSizes.s,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: PulauKabar(
                gerak: _gerak,
                child: IsiPulauAksi(widget.teks, gerak: _gerak),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
