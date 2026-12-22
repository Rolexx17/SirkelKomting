import 'package:flutter/cupertino.dart' show CupertinoSliverRefreshControl;
import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';

/// 9-J7: tarik-untuk-segarkan gaya iOS. Letakkan tepat di bawah
/// SliverJudulBesar (dengan `bisaDisegarkan: true`): celah berisi indikator
/// terbuka di bawah bar judul selama ditarik, lalu menutup setelah selesai.
///
/// [onSegarkan] membaca ulang data di memori (simulasi, tanpa server), lalu
/// indikator bertahan [AppMotion.segarkan] agar terasa bekerja (langsung
/// selesai bila gerak dikurangi). Getar saat tarikan cukup jauh sudah
/// dilakukan CupertinoSliverRefreshControl, jadi tidak ditambah AppHaptik.
///
/// Dasar: Apple HIG — manipulasi langsung: isi ditarik dengan jari dan
/// menjawab saat itu juga.
class SliverTarikSegarkan extends StatelessWidget {
  const SliverTarikSegarkan({super.key, required this.onSegarkan});

  final VoidCallback onSegarkan;

  @override
  Widget build(BuildContext context) {
    return CupertinoSliverRefreshControl(
      onRefresh: () async {
        final jeda = AppMotion.durasi(context, AppMotion.segarkan);
        onSegarkan();
        await Future<void>.delayed(jeda);
      },
    );
  }
}
