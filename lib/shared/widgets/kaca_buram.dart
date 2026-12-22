import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-J6: bahan kaca buram: konten di belakang [child] terlihat samar di bawah
/// lapisan warna permukaan. HANYA untuk bar: navigasi (bawah & rail), judul
/// yang menempel saat digulir, dan aksi bawah (BarAksiBawah); satu-satunya
/// tempat BackdropFilter di aplikasi.
///
/// Dasar: Apple HIG — kedalaman lewat bahan tembus pandang: pengguna tahu
/// masih ada isi di balik bar, tanpa bayangan.
///
/// [aktif] false = latar solid tanpa blur dan tanpa garis (bar judul sebelum
/// halaman digulir). Susunan widget tidak berubah saat [aktif] berganti,
/// sehingga state [child] tetap terjaga.
class KacaBuram extends StatelessWidget {
  const KacaBuram({
    super.key,
    this.child,
    this.aktif = true,
    this.warna,
    this.garisAtas = false,
    this.garisBawah = false,
    this.garisKanan = false,
  });

  final Widget? child;
  final bool aktif;

  /// Warna dasar kaca (dari colorScheme); null = surface.
  final Color? warna;

  /// Garis rambut di tepi atas (bar navigasi & bar aksi bawah), bawah (bar
  /// judul), atau kanan (rail layar lebar).
  final bool garisAtas;
  final bool garisBawah;
  final bool garisKanan;

  /// Kekuatan blur (sigma, piksel logis).
  static const kekuatanBlur = 20.0;

  /// Kepekatan lapisan warna: cukup tembus untuk melihat isi di baliknya,
  /// cukup pekat agar ikon & teks bar tetap terbaca. Tema gelap sedikit lebih
  /// pekat karena sampul terang di baliknya lebih mengganggu teks.
  ///
  /// 9-J7: diturunkan (0,80 → 0,72 dan 0,84 → 0,76) agar isi di baliknya
  /// jelas terlihat samar. Kontras teks bar tetap ≥ 4,5:1 di atas sampul
  /// paling gelap/terang dan kartu sorotan (diuji di jelajah_test).
  static const alfaTerang = 0.72;
  static const alfaGelap = 0.76;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dasar = warna ?? scheme.surface;
    final alfa = scheme.brightness == Brightness.dark ? alfaGelap : alfaTerang;
    // Lebar 0 = garis rambut: satu piksel fisik di layar mana pun.
    final garis = BorderSide(color: scheme.outlineVariant, width: 0);

    return ClipRect(
      child: BackdropFilter(
        enabled: aktif,
        filter: ImageFilter.blur(sigmaX: kekuatanBlur, sigmaY: kekuatanBlur),
        child: AnimatedContainer(
          duration: AppMotion.durasi(context, AppMotion.pendek),
          curve: AppMotion.kurva,
          color: aktif ? dasar.withValues(alpha: alfa) : dasar,
          // foregroundDecoration: garis tidak menambah ukuran bar.
          foregroundDecoration: BoxDecoration(
            border: Border(
              top: aktif && garisAtas ? garis : BorderSide.none,
              bottom: aktif && garisBawah ? garis : BorderSide.none,
              right: aktif && garisKanan ? garis : BorderSide.none,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
