import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'gerak_diam.dart';
import 'kaca_buram.dart';

/// 9-J8: gambar nyata (sampul mata kuliah, avatar, ilustrasi) yang diburamkan
/// besar sebagai latar, ditutup lapisan warna permukaan tembus pandang agar
/// teks di atasnya terbaca. Bukan gradasi: warnanya berasal dari gambarnya.
///
/// Kinerja: `ImageFiltered` pada gambar kecil ([lebarCache] piksel), bukan
/// BackdropFilter, dan dibungkus RepaintBoundary, jadi hasil blur dipakai
/// ulang saat halaman digulir.
///
/// "Kurangi transparansi" menggantinya dengan warna [warna] solid.
class LatarBuram extends StatelessWidget {
  const LatarBuram({
    super.key,
    required this.path,
    this.warna,
    this.alfa,
    this.pekat = false,
    this.tepiHalus = false,
  });

  /// Path aset dari `AppAssets`; kosong = latar solid.
  final String path;

  /// Lapisan permukaan di atas gambar; null = surface.
  final Color? warna;

  /// Kepekatan lapisan; null = [alfaTerang] / [alfaGelap] ([alfaPekat] bila
  /// [pekat]).
  final double? alfa;

  /// true = untuk area yang juga memuat teks atau tautan berwarna primary
  /// (kartu identitas Profil, Masuk, Daftar): primary & error ≥ 4,5:1 di atas
  /// gambar apa pun.
  final bool pekat;

  /// true = tepi gambar memudar ke latar halaman (karena blurnya sendiri),
  /// untuk latar yang berakhir di tengah halaman. false = gambar penuh sampai
  /// tepi, untuk latar di dalam kartu atau header.
  final bool tepiHalus;

  /// Lapisan permukaan: onSurface & onSurfaceVariant tetap ≥ 4,5:1 di atas
  /// sampul & avatar paling gelap dan paling terang (diuji di jelajah_test).
  /// 9-J10: 0,74/0,84 → 0,55/0,65 agar gambarnya lebih terasa; selisihnya
  /// ditutup [nada].
  static const alfaTerang = 0.55;
  static const alfaGelap = 0.65;
  static const alfaPekat = 0.65;

  /// 9-J10: nada gambar di bawah lapisan permukaan (lihat [NadaKaca]).
  static NadaKaca nada(Brightness kecerahan, {bool pekat = false}) =>
      kecerahan == Brightness.dark
      ? _nadaGelap
      : pekat
      ? _nadaPekatTerang
      : _nadaTerang;
  static const _nadaTerang = NadaKaca(rentang: 1, kejenuhan: 1);
  static const _nadaPekatTerang = NadaKaca(rentang: 0.36, angkat: 0.64);
  static const _nadaGelap = NadaKaca(rentang: 0.70);

  static const kekuatanBlur = 28.0;

  /// Lebar gambar saat didekode: cukup untuk gambar yang diburamkan.
  static const lebarCache = 96;

  /// Gambar diperbesar sedikit agar tepi buramnya berada di luar area latar.
  static const _skala = 1.25;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dasar = warna ?? scheme.surface;
    if (path.isEmpty || context.kurangiTransparansi) {
      return ColoredBox(color: dasar);
    }
    final kepekatan =
        alfa ??
        (pekat
            ? alfaPekat
            : scheme.brightness == Brightness.dark
            ? alfaGelap
            : alfaTerang);

    final gambar = ImageFiltered(
      imageFilter: nada(scheme.brightness, pekat: pekat).saringan(
        kekuatanBlur,
        // decal: di luar gambar = kosong, jadi tepinya memudar halus.
        tepi: tepiHalus ? TileMode.decal : TileMode.clamp,
      ),
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        cacheWidth: lebarCache,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) =>
            ColoredBox(color: scheme.surfaceContainerHighest),
      ),
    );

    return IgnorePointer(
      child: RepaintBoundary(
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                // Ruang kosong di bawah gambar tempat tepinya memudar.
                padding: EdgeInsets.only(
                  bottom: tepiHalus ? kekuatanBlur * 2 : 0,
                ),
                // Diperbesar dari tepi bawah: tepi kiri, kanan, dan atas yang
                // ikut memudar berada di luar area yang terlihat.
                child: Transform.scale(
                  scale: _skala,
                  alignment: tepiHalus
                      ? Alignment.bottomCenter
                      : Alignment.center,
                  child: gambar,
                ),
              ),
              ColoredBox(color: dasar.withValues(alpha: kepekatan)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 9-C8: [LatarBuram] setinggi [tinggi] di belakang bagian atas halaman yang
/// bisa digulir ([child], misalnya CustomScrollView Beranda). Latarnya ikut
/// tergulir ke atas bersama isi, dan tepi bawahnya memudar ke latar halaman.
/// Bar judul di atasnya memakai `tembusDiPuncak`.
class LatarKepala extends StatefulWidget {
  const LatarKepala({
    super.key,
    required this.path,
    required this.tinggi,
    this.hanyut = false,
    required this.child,
  });

  final String path;
  final double tinggi;

  /// 9-C9: true = latarnya hanyut sangat pelan saat halaman diam ([GerakDiam]).
  final bool hanyut;
  final Widget child;

  @override
  State<LatarKepala> createState() => _LatarKepalaState();
}

class _LatarKepalaState extends State<LatarKepala> {
  final _tergulir = ValueNotifier<double>(0);

  /// true dari guliran mulai sampai berhenti (gerak diam dijeda).
  final _digulir = ValueNotifier<bool>(false);

  /// Hanya gulir utama halaman (kedalaman 0), bukan carousel di dalamnya.
  bool _pantauGulir(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      _tergulir.value = n.metrics.pixels.clamp(0.0, widget.tinggi);
      if (n is ScrollStartNotification) _digulir.value = true;
      if (n is ScrollEndNotification) _digulir.value = false;
    }
    return false;
  }

  @override
  void dispose() {
    _tergulir.dispose();
    _digulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latar = LatarBuram(path: widget.path, tepiHalus: true);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: widget.tinggi,
          child: ClipRect(
            child: ValueListenableBuilder<double>(
              valueListenable: _tergulir,
              // Hanya digeser: hasil blur tidak dihitung ulang.
              builder: (context, geser, latar) =>
                  Transform.translate(offset: Offset(0, -geser), child: latar),
              child: widget.hanyut
                  ? GerakDiam(
                      ragam: RagamDiam.hanyut,
                      digulir: _digulir,
                      child: latar,
                    )
                  : latar,
            ),
          ),
        ),
        NotificationListener<ScrollNotification>(
          onNotification: _pantauGulir,
          child: widget.child,
        ),
      ],
    );
  }
}

/// 9-J8: panel kaca di atas gambarnya sendiri: [LatarBuram] + tepi cahaya +
/// [child]. Tampak seperti kaca di atas gambar tanpa biaya BackdropFilter.
/// Dipakai panggung kursi Detail sirkel, kartu identitas Profil, dan
/// pratinjau Buat sirkel.
class PanelKacaGambar extends StatelessWidget {
  const PanelKacaGambar({
    super.key,
    required this.path,
    required this.child,
    this.warna,
    this.pekat = false,
    this.bentuk = bentukKartu,
    this.hanyut = false,
  });

  final String path;
  final Widget child;
  final Color? warna;

  /// Lihat [LatarBuram.pekat].
  final bool pekat;
  final ShapeBorder bentuk;

  /// 9-R10: true = gambarnya hanyut sangat pelan saat layar diam ([GerakDiam]).
  final bool hanyut;

  static const bentukKartu = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusM)),
  );

  @override
  Widget build(BuildContext context) {
    // Umpan balik: gambar latar berganti dengan pudar silang (sampul baru
    // dipilih di Buat sirkel).
    final latar = AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      layoutBuilder: (sekarang, sebelumnya) =>
          Stack(fit: StackFit.expand, children: [...sebelumnya, ?sekarang]),
      child: LatarBuram(
        key: ValueKey(path),
        path: path,
        warna: warna,
        pekat: pekat,
      ),
    );
    return ClipPath(
      clipper: ShapeBorderClipper(shape: bentuk),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: hanyut
                ? GerakDiam(ragam: RagamDiam.hanyut, child: latar)
                : latar,
          ),
          // Lapisan tekan ListTile/InkWell di dalam panel tergambar di sini,
          // di atas gambar.
          Material(type: MaterialType.transparency, child: child),
          Positioned.fill(child: TepiCahaya(bentuk: bentuk)),
        ],
      ),
    );
  }
}
