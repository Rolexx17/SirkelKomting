import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';

// 7.5: ATURAN SHEET & DIALOG (berlaku untuk semua layar)
// - Setiap bottom sheet: isScrollControlled + useSafeArea + showDragHandle +
//   lebar maks AppSizes.sheetMaxWidth, dan SELURUH isinya bisa digulir.
//   Tanpa isScrollControlled tinggi sheet dibatasi ±9/16 layar, sehingga di
//   HP landscape (Pixel 8 ±915×412 dengan status bar & nav bar) isi terpotong.
// - Sheet berisi kolom teks → [showSheetForm] + [SheetFormBody] (aman keyboard).
// - Sheet pilihan/info tanpa kolom teks → [showSheetPilihan].
// - Setiap AlertDialog memakai `scrollable: true` agar teks panjang atau
//   ukuran huruf besar tidak overflow di HP landscape.
// - Uji render memakai ukuran & padding sistem HP nyata: 360×800 dan 915×412
//   dengan padding atas/bawah 24, ditambah 768×1024 dan 1280×800.

/// Membuka bottom sheet berisi form yang aman keyboard: boleh setinggi layar
/// (isScrollControlled), di bawah status bar (useSafeArea), ada drag handle,
/// dan lebarnya dibatasi [AppSizes.sheetMaxWidth] di layar lebar.
/// Isi sheet sebaiknya dibungkus [SheetFormBody].
Future<T?> showSheetForm<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    // 9-J6: masuk melambat ala iOS, keluar lebih cepat.
    sheetAnimationStyle: AppMotion.gayaSheet(context),
    builder: builder,
  );
}

/// Pembangun isi sheet; [padat] true bila tinggi di atas keyboard sempit
/// (misalnya HP landscape dengan keyboard terbuka), sehingga teks sekunder
/// seperti kalimat penjelasan bisa disembunyikan.
typedef SheetFormBuilder = Widget Function(BuildContext context, bool padat);

/// Isi sheet form: diberi ruang bawah setinggi keyboard dan bisa digulir,
/// sehingga kolom yang difokuskan selalu terlihat di atas keyboard dan tombol
/// utama tetap bisa dicapai dengan menggulir.
class SheetFormBody extends StatelessWidget {
  const SheetFormBody({super.key, required this.builder});

  final SheetFormBuilder builder;

  /// Tinggi tersisa di atas keyboard di bawah nilai ini dianggap padat.
  static const batasPadat = 360.0;

  /// true bila tinggi layar dikurangi keyboard (dan status bar) < [batasPadat].
  static bool padatDari(BuildContext context) {
    final tersisa =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom -
        MediaQuery.paddingOf(context).top;
    return tersisa < batasPadat;
  }

  @override
  Widget build(BuildContext context) {
    // P7: viewInsets.bottom = tinggi keyboard; isi sheet didorong ke atasnya.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          0,
          AppSizes.pagePadding,
          AppSizes.pagePadding,
        ),
        child: builder(context, padatDari(context)),
      ),
    );
  }
}

/// 7-J5: membuka bottom sheet non-form (daftar pilihan, info singkat) dengan
/// aturan yang sama seperti [showSheetForm]: boleh setinggi layar
/// (isScrollControlled), di bawah status bar (useSafeArea), ada drag handle,
/// dan lebar maks [AppSizes.sheetMaxWidth]. Isi dari [builder] dibungkus
/// [SingleChildScrollView] + [SafeArea] bawah, sehingga tetap utuh di HP
/// landscape: tinggi sheet mengikuti isi dan sisanya bisa digulir.
/// [builder] cukup mengembalikan Column `mainAxisSize: MainAxisSize.min`
/// beserta padding-nya sendiri; jangan membungkusnya scroll lagi.
///
/// Pakai [showSheetForm] bila sheet berisi kolom teks (perlu ruang keyboard).
Future<T?> showSheetPilihan<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    // 9-J6: masuk melambat ala iOS, keluar lebih cepat.
    sheetAnimationStyle: AppMotion.gayaSheet(context),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(child: Builder(builder: builder)),
    ),
  );
}
