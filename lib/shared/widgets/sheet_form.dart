import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'masuk_bertahap.dart';

// 7.5: ATURAN SHEET & DIALOG (berlaku untuk semua layar)
// - Setiap bottom sheet: isScrollControlled + useSafeArea + showDragHandle +
//   lebar maks AppSizes.sheetMaxWidth, dan SELURUH isinya bisa digulir.
//   Tanpa isScrollControlled tinggi sheet dibatasi ±9/16 layar, sehingga di
//   HP landscape (Pixel 8 ±915×412 dengan status bar & nav bar) isi terpotong.
// - Sheet berisi kolom teks → [showSheetForm] + [SheetFormBody] (aman keyboard).
// - Sheet pilihan/info tanpa kolom teks → [showSheetPilihan].
// - 9-J7: sheet yang mengatur gulirnya sendiri (tombol tetap di bawah,
//   DraggableScrollableSheet, daftar berjudul tetap) → [showSheetIsi].
// - Ketiganya lewat satu pintu [_bukaSheet]; showModalBottomSheet hanya di
//   file ini (dijaga test aturan kode).
// - 9-J8: semua sheet berlatar kaca (KacaBuram varian lembar): halaman di
//   belakangnya terlihat buram. Pegangannya digambar di sini ([PeganganSheet])
//   agar kacanya sampai ke tepi atas sheet.
// - 9-J9: isi sheet masuk bertahap dengan satu pantulan ([bertahapkan]).
//   Lembarnya sendiri tidak dipantulkan: bila naik melewati posisi akhirnya,
//   celah di bawah sheet akan terlihat.
// - Setiap AlertDialog memakai `scrollable: true` agar teks panjang atau
//   ukuran huruf besar tidak overflow di HP landscape.
// - Uji render memakai ukuran & padding sistem HP nyata: 360×800 dan 915×412
//   dengan padding atas/bawah 24, ditambah 768×1024 dan 1280×800.

/// Aturan bersama semua bottom sheet: boleh setinggi layar
/// (isScrollControlled), di bawah status bar (useSafeArea), ada pegangan
/// untuk digeser, lebar maks [AppSizes.sheetMaxWidth], bahan kaca, dan gerak
/// masuk/keluar yang sama.
Future<T?> _bukaSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Pegangan digambar [_LembarKaca], di atas kacanya.
    showDragHandle: false,
    // Alfa 0: latar sebenarnya digambar KacaBuram.
    backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0),
    clipBehavior: Clip.antiAlias,
    // Tirai lebih tipis dari bawaan (54%): halaman di balik kaca tetap
    // terlihat, dan kacanya sendiri sudah memisahkan sheet dari halaman.
    barrierColor: Theme.of(context).colorScheme.scrim
        .withValues(alpha: alfaTirai),
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    // 9-J6: masuk melambat ala iOS, keluar lebih cepat.
    sheetAnimationStyle: AppMotion.gayaSheet(context),
    builder: (sheetContext) => _LembarKaca(child: Builder(builder: builder)),
  );
}

/// 9-J8: kepekatan tirai di belakang sheet & dialog kaca.
const alfaTirai = 0.32;

/// 9-J8: isi sheet di atas kaca: pegangan di atas, lalu [child]. Susunan &
/// jaraknya sama dengan drag handle bawaan (48 px).
class _LembarKaca extends StatelessWidget {
  const _LembarKaca({required this.child});

  final Widget child;

  static const _bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(AppSizes.radiusXL),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return KacaBuram.tebal(
      varian: VarianKaca.lembar,
      bentuk: _bentuk,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          const PeganganSheet(),
          Padding(
            padding: const EdgeInsets.only(top: PeganganSheet.tinggi),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// 9-J8: pegangan di atas sheet. Pembaca layar mengenalinya sebagai tombol
/// tutup, sama dengan drag handle bawaan Flutter.
class PeganganSheet extends StatelessWidget {
  const PeganganSheet({super.key});

  static const tinggi = kMinInteractiveDimension;
  static const _ukuran = Size(36, 5);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      onTap: () => Navigator.of(context).maybePop(),
      child: SizedBox.square(
        dimension: tinggi,
        child: Center(
          child: Container(
            width: _ukuran.width,
            height: _ukuran.height,
            decoration: ShapeDecoration(
              color: Theme.of(context).colorScheme.outline,
              shape: const StadiumBorder(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Membuka bottom sheet berisi form yang aman keyboard (aturan [_bukaSheet]).
/// Isi sheet sebaiknya dibungkus [SheetFormBody].
Future<T?> showSheetForm<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => _bukaSheet<T>(context, builder);

/// 9-J7: membuka bottom sheet yang isinya mengatur gulir & SafeArea sendiri,
/// misalnya Filter (tombol tetap di bawah), Anggota (judul tetap di atas), dan
/// Profil mentor (DraggableScrollableSheet). Aturan [_bukaSheet] tetap sama.
Future<T?> showSheetIsi<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => _bukaSheet<T>(context, builder);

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
        child: bertahapkan(builder(context, padatDari(context))),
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
  return _bukaSheet<T>(
    context,
    (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Builder(builder: (context) => bertahapkan(builder(context))),
      ),
    ),
  );
}
