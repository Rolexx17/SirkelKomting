import 'dart:math' as math;

import 'package:flutter/cupertino.dart'
    show CupertinoSliverRefreshControl, RefreshIndicatorMode;
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import 'kendali_maskot.dart';
import 'logo_sirkel.dart';
import 'reaksi_maskot.dart';

/// 9-J7: tarik-untuk-segarkan gaya iOS. Letakkan tepat di bawah
/// SliverJudulBesar (dengan `bisaDisegarkan: true`): celah berisi indikator
/// terbuka di bawah bar judul selama ditarik, lalu menutup setelah selesai.
///
/// [onSegarkan] membaca ulang data di memori (simulasi, tanpa server), lalu
/// indikator bertahan [AppMotion.segarkan] agar terasa bekerja (langsung
/// selesai bila gerak dikurangi). Getar saat tarikan cukup jauh sudah
/// dilakukan CupertinoSliverRefreshControl, jadi tidak ditambah AppHaptik.
///
/// 9-C9: indikatornya cincin logo Sirkel ([CincinTarik]). 9-R16: maskot melihat
/// ke sana, lalu senang setelah selesai.
///
/// Dasar: Apple HIG — manipulasi langsung: isi ditarik dengan jari dan
/// menjawab saat itu juga.
class SliverTarikSegarkan extends StatelessWidget {
  const SliverTarikSegarkan({super.key, required this.onSegarkan});

  final VoidCallback onSegarkan;

  /// Dari maskot di kanan judul ke indikator di tengah bawahnya.
  static const _arahIndikator = Offset(-2, 1);

  @override
  Widget build(BuildContext context) {
    return CupertinoSliverRefreshControl(
      builder: (context, mode, tarikan, jarakPemicu, _) => CincinTarik(
        porsi: (tarikan / jarakPemicu).clamp(0.0, 1.0),
        // Sudah cukup jauh, sedang menyegarkan, atau baru selesai.
        terpicu:
            mode == RefreshIndicatorMode.armed ||
            mode == RefreshIndicatorMode.refresh ||
            mode == RefreshIndicatorMode.done,
      ),
      onRefresh: () async {
        final jeda = AppMotion.durasi(context, AppMotion.segarkan);
        final maskot = KendaliMaskot.bersama
          ..reaksi(ReaksiMaskot.segarkan, arah: _arahIndikator);
        onSegarkan();
        await Future<void>.delayed(jeda);
        maskot.reaksi(ReaksiMaskot.segar);
      },
    );
  }
}

/// 9-C9: cincin logo Sirkel yang ketiga ruasnya terisi berurutan sesuai
/// jauhnya tarikan ([porsi] 0–1). Begitu [terpicu], cincinnya utuh, membal
/// sekali, dan berputar satu putaran selama menyegarkan, lalu diam.
class CincinTarik extends StatelessWidget {
  const CincinTarik({super.key, required this.porsi, required this.terpicu});

  final double porsi;
  final bool terpicu;

  static const ukuran = 28.0;
  static const _skalaTarik = 0.8;

  /// Isi ruas ke-[i] (0–2) pada [porsi] tarikan.
  static double isiRuas(int i, double porsi) => (porsi * 3 - i).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final isi = terpicu ? 1.0 : porsi;
    // Letaknya tetap di atas celah; celah yang masih sempit tidak
    // menggepengkannya.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: AppSizes.m,
          left: 0,
          right: 0,
          child: Center(
            child: Opacity(
              opacity: math.min(1, isi * 2),
              child: AnimatedScale(
                scale: terpicu ? 1 : _skalaTarik,
                duration: AppMotion.durasi(context, AppMotion.lamaMembal),
                curve: AppMotion.kurvaMembal,
                child: AnimatedRotation(
                  turns: terpicu ? 1 : 0,
                  duration: AppMotion.durasi(context, AppMotion.segarkan),
                  curve: AppMotion.kurva,
                  child: CustomPaint(
                    size: const Size.square(ukuran),
                    painter: PelukisLogoSirkel(
                      warnaRuas: [scheme.primary, warna.lembut, warna.aksen],
                      warnaTitik: warna.aksen,
                      progresRuas: [
                        for (var i = 0; i < 3; i++) isiRuas(i, isi),
                      ],
                      skalaTitik: isi,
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
