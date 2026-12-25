import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';

/// 9-C30: menggulir halaman tab ke puncak saat tab yang sedang terbuka diketuk.
///
/// Dasar: Apple HIG (Tab bars) — mengetuk tab yang aktif kembali ke awal
/// halamannya; konsistensi dengan aplikasi yang biasa dipakai (Nielsen 4).
abstract final class KeAtas {
  /// Yang lebih jauh dari sekian tinggi layar langsung ke jarak ini dulu, jadi
  /// kartu di antaranya tidak perlu dibangun.
  static const layarTerjauh = 2.0;

  /// Lama terpendek, terhadap [AppMotion.keAtas].
  static const _porsiTerpendek = 0.5;

  /// true = halaman di dalam [tab] mulai menggulir; false bila sudah di puncak.
  /// Disentuh selagi menggulir, ia berhenti di sana. Animasi mati → langsung.
  static bool gulir(BuildContext tab) {
    final posisi = _posisi(tab);
    if (posisi == null || !posisi.hasPixels || !posisi.hasContentDimensions) {
      return false;
    }
    final puncak = posisi.minScrollExtent;
    if (posisi.pixels <= puncak) return false;
    if (AppMotion.durasi(tab, AppMotion.keAtas) == Duration.zero) {
      posisi.jumpTo(puncak);
      return true;
    }
    final terjauh = posisi.viewportDimension * layarTerjauh;
    if (posisi.pixels - puncak > terjauh) posisi.jumpTo(puncak + terjauh);
    final porsi = terjauh <= 0 ? 1.0 : (posisi.pixels - puncak) / terjauh;
    posisi.animateTo(
      puncak,
      duration: AppMotion.keAtas * math.max(_porsiTerpendek, porsi),
      curve: AppMotion.kurvaMelambat,
    );
    return true;
  }

  /// Guliran tegak pertama di dalam [tab]: halamannya sendiri.
  static ScrollPosition? _posisi(BuildContext tab) {
    ScrollPosition? hasil;
    void cari(Element elemen) {
      if (hasil != null) return;
      if (elemen case StatefulElement(state: final ScrollableState gulir)
          when gulir.position.axis == Axis.vertical) {
        hasil = gulir.position;
        return;
      }
      elemen.visitChildElements(cari);
    }

    tab.visitChildElements(cari);
    return hasil;
  }
}
