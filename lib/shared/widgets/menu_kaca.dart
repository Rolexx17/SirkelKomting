import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/app_theme.dart';
import 'kaca_buram.dart';
import 'sembunyikan_maskot.dart';

/// 9-J12: bahan kaca bersama untuk isi menu: chip bermenu & urutan Jelajah
/// (MenuAnchor) dan menu titik tiga Detail sirkel (PopupMenuButton, lewat
/// [IsiMenuKaca]). Bentuk & jaraknya dari [AppTheme]; maskot menyingkir selama
/// menu ini terbuka.
///
/// 9-J16: bahannya permukaan besar, sama dengan sheet: di tengahnya warna error
/// kembali terbaca, jadi aksi yang merusak berwarna error dan berhuruf tebal
/// ([tebal]). Selain itu teks, ikon, dan tombol radionya onSurface. Tanpa
/// bayangan, karena panel menu dipotong tepat di tepinya.
class PanelMenuKaca extends StatelessWidget {
  const PanelMenuKaca({super.key, this.kekuatan = 1, required this.children});

  /// Lihat [KacaBuram.kekuatan].
  final double kekuatan;
  final List<Widget> children;

  /// Gaya MenuAnchor yang isinya [PanelMenuKaca]: tembus pandang & tanpa
  /// padding, karena latar, garis tepi, dan jaraknya digambar panel ini.
  static const gayaMenu = MenuStyle(
    backgroundColor: WidgetStatePropertyAll(Colors.transparent),
    side: WidgetStatePropertyAll(BorderSide.none),
    padding: WidgetStatePropertyAll(EdgeInsets.zero),
  );

  /// Gaya baris yang ditonjolkan: pilihan aktif & aksi yang merusak.
  static const tebal = TextStyle(fontWeight: FontWeight.w800);

  /// Jarak isi baris dari tepi kiri & kanan menu, juga untuk PopupMenuItem.
  static const jarakBaris = EdgeInsets.symmetric(
    horizontal: AppSizes.tepiPermukaan,
  );

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = tema.colorScheme.onSurface;
    final semua = WidgetStatePropertyAll(warna);
    return SembunyikanMaskot(
      child: KacaBuram.permukaan(
        bentuk: AppTheme.bentukMenu,
        bayangan: false,
        kekuatan: kekuatan,
        child: Theme(
          data: tema.copyWith(
            radioTheme: RadioThemeData(fillColor: semua),
            menuButtonTheme: MenuButtonThemeData(
              style: ButtonStyle(
                foregroundColor: semua,
                iconColor: semua,
                padding: const WidgetStatePropertyAll(jarakBaris),
              ),
            ),
            listTileTheme: tema.listTileTheme.copyWith(
              iconColor: warna,
              textColor: warna,
            ),
          ),
          child: Padding(
            padding: AppTheme.jarakMenu,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// 9-J12: seluruh isi PopupMenuButton dalam satu [PanelMenuKaca]. [children]
/// tetap PopupMenuItem, jadi mengetuknya menutup menu seperti biasa.
///
/// Pasang bersama `popUpAnimationStyle: AnimationStyle.noAnimation`: gerak
/// bawaan memudarkan menunya dengan opasitas, sehingga kacanya kehilangan blur
/// (9-R11). Di sini kacanya hadir lewat [KacaBuram.kekuatan].
class IsiMenuKaca extends PopupMenuEntry<void> {
  const IsiMenuKaca({super.key, required this.children});

  final List<PopupMenuEntry<void>> children;

  @override
  double get height =>
      children.fold(AppTheme.jarakMenu.vertical, (t, anak) => t + anak.height);

  @override
  bool represents(void value) => false;

  @override
  State<IsiMenuKaca> createState() => _IsiMenuKacaState();
}

class _IsiMenuKacaState extends State<IsiMenuKaca> {
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.durasi(context, AppMotion.pendek),
    curve: AppMotion.kurva,
    builder: (context, hadir, _) =>
        PanelMenuKaca(kekuatan: hadir, children: widget.children),
  );
}
