import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxParentData, RenderShiftedBox;

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'masuk_bertahap.dart';
import 'tombol_polos.dart';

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
// - 9-J8: semua sheet berlatar kaca (9-J16: KacaBuram.permukaan): halaman di
//   belakangnya terlihat buram. Pegangannya digambar di sini ([PeganganSheet])
//   agar kacanya sampai ke tepi atas sheet.
// - 9-J16: sheet mengambang: berjarak [AppSizes.jarakMengambang] dari tepi layar
//   (atau keyboard) dan bersudut 32 di keempat sisi. Yang setinggi layar menempel
//   ke tepinya ([_TataLembar]). Isinya berjarak [AppSizes.tepiPermukaan] dari
//   tepi kaca, dan tombol teksnya tanpa pil ([TombolPolos]).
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
    // 9-J16: bentuk & potongannya dari kacanya sendiri, yang lebih kecil dari
    // sheet ini; memotong di sini akan memotong bayangannya.
    clipBehavior: Clip.none,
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
///
/// 9-J16: lembarnya mengambang ([_TataLembar]), juga di atas keyboard. Karena
/// ruang keyboard & jaraknya sudah disediakan di sini, keduanya dikurangi dari
/// MediaQuery isinya.
class _LembarKaca extends StatefulWidget {
  const _LembarKaca({required this.child});

  final Widget child;

  @override
  State<_LembarKaca> createState() => _LembarKacaState();
}

class _LembarKacaState extends State<_LembarKaca> {
  /// true = setinggi layar: menempel ke tepi, sudut bawahnya siku.
  bool _penuh = false;

  /// Tinggi keyboard & ukuran layar saat [_penuh] terakhir dinilai.
  (double, Size)? _ruang;

  static const _sudut = Radius.circular(AppSizes.radiusMengambang);
  static const _mengambang = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(_sudut),
  );
  static const _menempel = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: _sudut),
  );

  /// Ruangnya berubah (keyboard, rotasi): dinilai ulang dari mengambang.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruang = (
      MediaQuery.viewInsetsOf(context).bottom,
      MediaQuery.sizeOf(context),
    );
    if (ruang != _ruang) _penuh = false;
    _ruang = ruang;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final jarak = _penuh ? 0.0 : AppSizes.jarakMengambang;
    return _TataLembar(
      keyboard: keyboard,
      penuh: _penuh,
      saatPenuh: (penuh) {
        if (mounted && penuh != _penuh) setState(() => _penuh = penuh);
      },
      child: KacaBuram.permukaan(
        bentuk: _penuh ? _menempel : _mengambang,
        child: MediaQuery(
          data: media.copyWith(
            viewInsets: media.viewInsets.copyWith(bottom: 0),
            padding: media.padding.copyWith(
              bottom: math.max(0.0, media.padding.bottom - jarak),
            ),
          ),
          child: _RuangKeyboard(
            tinggi: keyboard,
            child: TombolPolos(
              child: ListTileTheme.merge(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.tepiPermukaan,
                ),
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    const PeganganSheet(),
                    Padding(
                      padding: const EdgeInsets.only(top: PeganganSheet.tinggi),
                      child: widget.child,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 9-J16: tinggi keyboard yang sudah dihindari [_LembarKaca], untuk
/// [SheetFormBody.padatDari].
class _RuangKeyboard extends InheritedWidget {
  const _RuangKeyboard({required this.tinggi, required super.child});

  final double tinggi;

  static double dari(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RuangKeyboard>()?.tinggi ?? 0;

  @override
  bool updateShouldNotify(_RuangKeyboard lama) => lama.tinggi != tinggi;
}

/// 9-J16: menaruh lembar sheet berjarak [AppSizes.jarakMengambang] dari tepi
/// kiri, kanan, dan bawah (di atas [keyboard]), atau menempel ke tepi bila
/// [penuh]. Lembarnya selalu selebar ruangnya, sesempit apa pun isinya.
///
/// [child] disusun tepat SEKALI per tata letak. Dulu ia dicoba mengambang lalu
/// disusun ulang menempel: UkuranHalus di dalamnya menerima dua lebar bergantian,
/// sehingga animasinya tidak pernah selesai. Karena itu perubahan [penuh] diminta
/// lewat [saatPenuh] setelah frame ini, dan kedua syaratnya berjauhan
/// ([_RenderTataLembar.batasLepas]) agar tidak berbolak-balik.
class _TataLembar extends SingleChildRenderObjectWidget {
  const _TataLembar({
    required this.keyboard,
    required this.penuh,
    required this.saatPenuh,
    required super.child,
  });

  final double keyboard;
  final bool penuh;
  final ValueChanged<bool> saatPenuh;

  @override
  _RenderTataLembar createRenderObject(BuildContext context) =>
      _RenderTataLembar(keyboard, penuh, saatPenuh);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTataLembar renderObject,
  ) => renderObject
    ..atur(keyboard: keyboard, penuh: penuh)
    ..saatPenuh = saatPenuh;
}

class _RenderTataLembar extends RenderShiftedBox {
  _RenderTataLembar(this._keyboard, this._penuh, this.saatPenuh) : super(null);

  ValueChanged<bool> saatPenuh;
  double _keyboard;
  bool _penuh;

  /// Keadaan yang diminta setelah frame ini; null = tidak ada.
  bool? _minta;

  /// Lembar yang menempel baru mengambang lagi bila isinya lebih pendek dari
  /// porsi ini dari ruangnya.
  static const batasLepas = 0.75;

  void atur({required double keyboard, required bool penuh}) {
    if (keyboard == _keyboard && penuh == _penuh) return;
    _keyboard = keyboard;
    _penuh = penuh;
    markNeedsLayout();
  }

  EdgeInsets get _tepi {
    const jarak = AppSizes.jarakMengambang;
    return _penuh
        ? EdgeInsets.only(bottom: _keyboard)
        : EdgeInsets.fromLTRB(jarak, 0, jarak, _keyboard + jarak);
  }

  BoxConstraints _batasLembar(BoxConstraints batas) {
    final dalam = batas.deflate(_tepi);
    return dalam.tighten(width: dalam.maxWidth);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final lembar = child;
    if (lembar == null) return constraints.smallest;
    return constraints.constrain(
      _tepi.inflateSize(lembar.getDryLayout(_batasLembar(constraints))),
    );
  }

  @override
  void performLayout() {
    final lembar = child;
    if (lembar == null) {
      size = constraints.smallest;
      return;
    }
    final batas = _batasLembar(constraints);
    lembar.layout(batas, parentUsesSize: true);
    size = constraints.constrain(_tepi.inflateSize(lembar.size));
    (lembar.parentData! as BoxParentData).offset = _tepi.topLeft;

    final tinggi = lembar.size.height;
    final penuh = _penuh
        ? tinggi >= batas.maxHeight * batasLepas
        : tinggi >= batas.maxHeight - 0.5;
    final terjadwal = _minta != null;
    _minta = penuh == _penuh ? null : penuh;
    if (terjadwal || _minta == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final minta = _minta;
      _minta = null;
      if (attached && minta != null) saatPenuh(minta);
    });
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

/// Isi sheet form yang bisa digulir, sehingga kolom yang difokuskan selalu
/// terlihat di atas keyboard dan tombol utama tetap bisa dicapai. 9-J16: ruang
/// setinggi keyboard disediakan lembarnya ([_LembarKaca]); padding di sini hanya
/// bila dipakai di luar sheet.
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
        _RuangKeyboard.dari(context) -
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
          AppSizes.tepiPermukaan,
          0,
          AppSizes.tepiPermukaan,
          AppSizes.tepiPermukaan,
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
