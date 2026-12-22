import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// 9-J6: bahan kaca buram: konten di belakang [child] terlihat samar di bawah
/// lapisan warna permukaan. HANYA untuk bar navigasi bawah dan bar judul yang
/// menempel saat digulir; satu-satunya tempat BackdropFilter di aplikasi.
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
  });

  final Widget? child;
  final bool aktif;

  /// Warna dasar kaca (dari colorScheme); null = surface.
  final Color? warna;

  /// Garis rambut di tepi atas (bar navigasi bawah) atau bawah (bar judul).
  final bool garisAtas;
  final bool garisBawah;

  /// Kekuatan blur (sigma, piksel logis).
  static const kekuatanBlur = 20.0;

  /// Kepekatan lapisan warna: cukup tembus untuk melihat isi di baliknya,
  /// cukup pekat agar ikon & teks bar tetap terbaca. Tema gelap sedikit lebih
  /// pekat karena sampul terang di baliknya lebih mengganggu teks.
  static const alfaTerang = 0.80;
  static const alfaGelap = 0.84;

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
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
