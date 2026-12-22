import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/binding_sirkel.dart';
import '../../../state/pengaturan_provider.dart';

/// 9-C7: menerapkan pengaturan "Gerak & animasi" ke seluruh aplikasi. Dipasang
/// di MaterialApp.builder, di atas Navigator.
///
/// Semua gerak aplikasi (AppMotion.durasi, TransisiHalamanSirkel, UkuranHalus)
/// membaca `MediaQuery.disableAnimations`, jadi cukup nilai itu yang ditimpa:
/// Selalu tampil → false, Kurangi → true, Ikuti sistem → nilai HP.
/// [BindingSirkel] menimpa nilai yang sama untuk AnimationController.
///
/// Susunan widget sama di ketiga mode, sehingga Navigator tidak dibuat ulang
/// saat pengaturan diganti.
///
/// Dasar: aksesibilitas (WCAG 2.3.3) — gerak bisa dimatikan pengguna yang
/// mudah pusing, tanpa kehilangan fungsi apa pun.
class GerakAplikasi extends StatelessWidget {
  const GerakAplikasi({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mode = context.select<PengaturanProvider, ModeGerak>(
      (p) => p.modeGerak,
    );
    final timpa = switch (mode) {
      ModeGerak.selaluTampil => false,
      ModeGerak.kurangi => true,
      ModeGerak.ikutiSistem => null,
    };
    BindingSirkel.timpaAnimasiMati = timpa;
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(disableAnimations: timpa ?? media.disableAnimations),
      child: child,
    );
  }
}
