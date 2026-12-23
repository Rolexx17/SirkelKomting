import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';

/// Bar aksi tetap di bawah halaman (Detail Sirkel, Detail Materi, Pembaca, Buat
/// Sirkel, Pengajuan mentor, Ketentuan, Panduan) dengan susunan seragam. [child]
/// selebar bar, jadi satu tombol tunggal otomatis melebar penuh.
///
/// 9-C18: kapsul kaca yang mengambang, sejauh kapsul tab dari tepi layar
/// ([jarakTepi], [jarakBawah]). Bahannya permukaan besar, sama dengan sheet,
/// karena di atasnya ada teks onSurfaceVariant dan label berwarna error. Isi
/// halaman terlihat di bawah dan di sekelilingnya: Scaffold memakai
/// `extendBody: true` dan isinya diberi ruang bawah setinggi bar ini
/// (SliverSafeArea, atau `MediaQuery.paddingOf` dari context di DALAM body).
class BarAksiBawah extends StatelessWidget {
  const BarAksiBawah({
    super.key,
    required this.child,
    this.lebarMaks = AppSizes.maxContentWidth,
  });

  final Widget child;

  /// P7: lebar maksimum bar di layar lebar (bawaan sama dengan konten).
  final double lebarMaks;

  /// Sama dengan kapsul tab MainShell.
  static const jarakTepi = AppSizes.m;
  static const jarakBawah = AppSizes.s;

  /// Jarak isi dari tepi kapsul.
  static const jarakIsi = AppSizes.sm;

  /// Sepusat dengan tombol pil 48 di dalamnya: 24 + [jarakIsi].
  static const _bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(
      Radius.circular(AppSizes.buttonHeight / 2 + jarakIsi),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: jarakBawah),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: jarakTepi),
        // heightFactor 1: tinggi bar mengikuti isinya, bukan setinggi layar.
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: lebarMaks),
            child: KacaBuram.permukaan(
              bentuk: _bentuk,
              child: Padding(
                padding: const EdgeInsets.all(jarakIsi),
                child: SizedBox(width: double.infinity, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
