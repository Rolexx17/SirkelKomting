import 'dart:ui' show ImageFilter, TileMode;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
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
    this.tepiHalus = false,
  });

  /// Path aset dari `AppAssets`; kosong = latar solid.
  final String path;

  /// Lapisan permukaan di atas gambar; null = surface.
  final Color? warna;

  /// Kepekatan lapisan; null = [alfaTerang] / [alfaGelap].
  final double? alfa;

  /// true = tepi gambar memudar ke latar halaman (karena blurnya sendiri),
  /// untuk latar yang berakhir di tengah halaman. false = gambar penuh sampai
  /// tepi, untuk latar di dalam kartu atau header.
  final bool tepiHalus;

  /// Lapisan permukaan: onSurface & onSurfaceVariant tetap ≥ 4,5:1 di atas
  /// sampul & avatar paling gelap dan paling terang (diuji di jelajah_test).
  static const alfaTerang = 0.74;
  static const alfaGelap = 0.84;

  /// Untuk area yang juga memuat teks atau tautan berwarna primary (kartu
  /// identitas Profil, Masuk, Daftar): primary ≥ 4,5:1 di atas gambar apa pun.
  static const alfaPekat = 0.88;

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
        alfa ?? (scheme.brightness == Brightness.dark ? alfaGelap : alfaTerang);

    final gambar = ImageFiltered(
      imageFilter: ImageFilter.blur(
        sigmaX: kekuatanBlur,
        sigmaY: kekuatanBlur,
        // decal: di luar gambar = kosong, jadi tepinya memudar halus.
        tileMode: tepiHalus ? TileMode.decal : TileMode.clamp,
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
    required this.child,
  });

  final String path;
  final double tinggi;
  final Widget child;

  @override
  State<LatarKepala> createState() => _LatarKepalaState();
}

class _LatarKepalaState extends State<LatarKepala> {
  final _tergulir = ValueNotifier<double>(0);

  /// Hanya gulir utama halaman (kedalaman 0), bukan carousel di dalamnya.
  bool _pantauGulir(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      _tergulir.value = n.metrics.pixels.clamp(0.0, widget.tinggi);
    }
    return false;
  }

  @override
  void dispose() {
    _tergulir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              child: LatarBuram(path: widget.path, tepiHalus: true),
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
    this.alfa,
    this.bentuk = bentukKartu,
  });

  final String path;
  final Widget child;
  final Color? warna;
  final double? alfa;
  final ShapeBorder bentuk;

  static const bentukKartu = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusM)),
  );

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: ShapeBorderClipper(shape: bentuk),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            // Umpan balik: gambar latar berganti dengan pudar silang (sampul
            // baru dipilih di Buat sirkel).
            child: AnimatedSwitcher(
              duration: AppMotion.durasi(context, AppMotion.sedang),
              layoutBuilder: (sekarang, sebelumnya) => Stack(
                fit: StackFit.expand,
                children: [...sebelumnya, ?sekarang],
              ),
              child: LatarBuram(
                key: ValueKey(path),
                path: path,
                warna: warna,
                alfa: alfa,
              ),
            ),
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
