import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';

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
