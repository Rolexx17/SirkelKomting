import 'package:flutter/material.dart';

import '../../shared/widgets/kartu_kaca.dart';
import '../constants/app_sizes.dart';
import 'bahan_isi.dart';
import 'transisi_halaman.dart';
import 'warna_sirkel.dart';

/// Tema Material 3 aplikasi Sirkel: semua warna diturunkan dari satu seed color,
/// ditambah [WarnaSirkel] (warna aksen dari logo) sebagai ThemeExtension.
///
/// 8-J1 (gaya clean-playful): tanpa gradasi dan tanpa elevation;
/// daya tarik dari blok warna, tipografi ExtraBold, sudut 24–28, dan bentuk pil.
///
/// 9-J15: kartu, tombol, chip, kolom isian, dan pesan singkat berbahan "kaca isi"
/// ([BahanIsi]) di atas LatarHalaman. Parameter `solid` (Kurangi transparansi)
/// mengembalikan semuanya ke lapisan solid tanpa cahaya tepi & bayangan.
///
/// 9-E16: alas kaca semua tombol dipasang di sini lewat `backgroundBuilder`
/// ([AlasTombol]).
class AppTheme {
  AppTheme._();

  static const seedColor = Color(0xFF4355B9);

  /// Warna resmi SDG 4. Hanya untuk kotak angka "4" di Splash.
  static const sdg4Red = Color(0xFFC5192D);

  /// Angka "4" di atas [sdg4Red] (putih, sesuai label resmi SDG).
  static const onSdg4Red = Color(0xFFFFFFFF);
  static const fontFamily = 'PlusJakartaSans';

  /// 9-J12: bentuk semua menu (menu titik tiga, chip bermenu, dropdown).
  /// Satu-satunya tempat bentuk menu ditulis; layar hanya merujuk ke sini.
  static const bentukMenu = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusM)),
  );

  /// 9-J12: ruang di atas & bawah isi menu.
  static const jarakMenu = EdgeInsets.symmetric(vertical: AppSizes.s);

  static ThemeData light({bool solid = false}) {
    // P4: fromSeed menurunkan seluruh peran warna (primary, container, surface, dst.)
    // dari satu warna dasar, sehingga widget cukup membaca colorScheme.
    final scheme = ColorScheme.fromSeed(seedColor: seedColor);
    return _build(
      scheme,
      WarnaSirkel.terang(scheme),
      BahanIsi.dari(scheme, solid: solid),
    );
  }

  /// Tema gelap: seed yang sama dengan brightness gelap, tema komponen sama
  /// dengan [light]. Karena widget hanya membaca colorScheme, semua layar ikut
  /// berganti warna tanpa perubahan di widget.
  static ThemeData dark({bool solid = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return _build(
      scheme,
      WarnaSirkel.gelap(scheme),
      BahanIsi.dari(scheme, solid: solid),
    );
  }

  static ThemeData _build(ColorScheme scheme, WarnaSirkel warna, BahanIsi isi) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
    );
    final tt = _textTheme(base.textTheme);
    // 9-J12: gaya menu MenuAnchor & DropdownMenu. Semua nilainya bisa
    // dibandingkan dengan == (pelajaran 8.1c).
    final gayaMenu = MenuStyle(
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
      shape: const WidgetStatePropertyAll(bentukMenu),
      padding: const WidgetStatePropertyAll(jarakMenu),
      visualDensity: VisualDensity.standard,
    );
    final mati = scheme.onSurface.withValues(alpha: _alfaLatarMati);
    final onMati = scheme.onSurface.withValues(alpha: _alfaIsiMati);
    // 9-J15: latar halaman digambar LatarHalaman di belakang Scaffold.
    final tembus = scheme.surface.withValues(alpha: 0);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      textTheme: tt,
      // 8-J1: warna tambahan dari logo, dibaca widget lewat `context.warna`.
      extensions: <ThemeExtension<dynamic>>[warna, isi],
      scaffoldBackgroundColor: tembus,
      // 9-J6: transisi halaman gaya iOS di semua platform.
      pageTransitionsTheme: temaTransisiHalaman,
      // 9-J6: tanpa riak Material. Tanda "sedang ditekan" adalah lapisan warna
      // yang muncul-hilang halus: highlightColor untuk InkWell, ListTile,
      // chip, FAB, dan rail; overlayColor (lihat [_lapisanTekan]) untuk tombol,
      // tab, dan bar navigasi. Kartu juga mengecil lewat KetukMengecil.
      splashFactory: NoSplash.splashFactory,
      highlightColor: scheme.onSurface.withValues(alpha: _alfaTekan),
      appBarTheme: AppBarThemeData(
        backgroundColor: tembus,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: tt.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: const Size(AppSizes.xxl * 2, AppSizes.buttonHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
              shape: isi.kapsulUtama,
              textStyle: tt.labelLarge,
              backgroundBuilder: isi.solid ? null : AlasTombol.utama,
            ).copyWith(
              backgroundColor: WidgetStateProperty<Color?>.fromMap({
                WidgetState.disabled: mati,
                WidgetState.any: isi.utama,
              }),
              // Tombol berisi warna meredup saat ditekan (scrim), sehingga tetap
              // terlihat di varian primary maupun tonal, terang maupun gelap.
              overlayColor: _lapisanTekan(scheme.scrim, alfa: _alfaTekanIsi),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSizes.xxl * 2, AppSizes.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
          shape: isi.kapsul,
          // Tepi cahaya [BentukKaca] menggantikan garis tepinya.
          backgroundColor: isi.solid ? null : isi.kartu,
          side: isi.solid ? BorderSide(color: scheme.outline) : BorderSide.none,
          textStyle: tt.labelLarge,
          backgroundBuilder: isi.solid ? null : AlasTombol.sekunder,
        ).copyWith(overlayColor: _lapisanTekan(scheme.primary)),
      ),
      textButtonTheme: TextButtonThemeData(
        // 9-J15: teks primary langsung di atas latar bergambar hanya ±3,3:1, jadi
        // tombol teks menjadi pil kaca setinggi 36; area ketuknya tetap 48.
        style:
            TextButton.styleFrom(
              minimumSize: const Size(
                AppSizes.buttonHeight,
                AppSizes.tinggiPil,
              ),
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: isi.kapsul,
              textStyle: tt.labelLarge,
              backgroundBuilder: isi.solid ? null : AlasTombol.sekunder,
            ).copyWith(
              backgroundColor: isi.solid
                  ? null
                  : WidgetStateProperty<Color?>.fromMap({
                      WidgetState.disabled: isi.isian,
                      WidgetState.any: isi.kartu,
                    }),
              overlayColor: _lapisanTekan(scheme.primary),
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(overlayColor: _lapisanTekan(scheme.onSurface)),
      ),
      // Input tetap outlined berikon awalan; sudut 16 (lebih lembut dari 8).
      // 9-J15: berlatar kaca isi; garis tepinya tetap outline agar batas kolomnya
      // jelas (WCAG 1.4.11).
      inputDecorationTheme: InputDecorationThemeData(
        filled: !isi.solid,
        fillColor: isi.isian,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusInput),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusInput),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusInput),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.m,
          vertical: AppSizes.m,
        ),
      ),
      // Chip berbentuk pil seperti tombol. 9-J15: yang tidak terpilih = kaca
      // kolom isian; yang terpilih = primary.
      chipTheme: ChipThemeData(
        shape: isi.kapsul,
        side: isi.solid
            ? BorderSide(color: scheme.outlineVariant)
            : BorderSide.none,
        backgroundColor: isi.isian,
        selectedColor: isi.utama,
        secondarySelectedColor: isi.utama,
        disabledColor: mati,
        checkmarkColor: scheme.onPrimary,
        labelStyle: tt.labelLarge?.copyWith(
          color: WarnaLabelChip(
            biasa: scheme.onSurfaceVariant,
            terpilih: scheme.onPrimary,
            mati: onMati,
          ),
        ),
        secondaryLabelStyle: tt.labelLarge?.copyWith(color: scheme.onPrimary),
      ),
      cardTheme: CardThemeData(
        color: isi.kartu,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: isi.bentuk(),
      ),
      // Indikator tab terpilih = pil primaryContainer (9-C20) dengan ikon terisi &
      // label tebal onPrimaryContainer, sehingga posisi pengguna terlihat jelas
      // tanpa bergantung pada warnanya (8-J1).
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        overlayColor: _lapisanTekan(scheme.onSurface),
        // 8.1c: fromMap (bukan resolveWith) agar bisa dibandingkan dengan ==.
        // resolveWith membungkus closure baru setiap AppTheme dibuat, sehingga
        // dua tema yang sama dianggap berbeda dan animasi tema berjalan.
        iconTheme: WidgetStateProperty<IconThemeData?>.fromMap({
          WidgetState.selected: IconThemeData(color: scheme.onPrimaryContainer),
          // 9-J13: di atas kaca cair hanya onSurface yang cukup kontras.
          WidgetState.any: IconThemeData(color: scheme.onSurface),
        }),
        labelTextStyle: WidgetStateProperty<TextStyle?>.fromMap({
          WidgetState.selected: tt.labelMedium?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
          WidgetState.any: tt.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: tt.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w800,
        ),
        unselectedLabelTextStyle: tt.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      // Kolom cari berbentuk pil.
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(isi.kapsul),
        backgroundColor: WidgetStatePropertyAll(isi.isian),
        constraints: const BoxConstraints(minHeight: AppSizes.searchBarHeight),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: AppSizes.m),
        ),
        hintStyle: WidgetStatePropertyAll(
          tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
      // Dasar: Von Restorff — FAB (Buat sirkel) adalah aksi utama yang jarang,
      // jadi memakai kuning aksen logo agar menonjol dari elemen indigo lain.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: warna.aksen,
        foregroundColor: warna.onAksen,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const StadiumBorder(),
        extendedTextStyle: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        // Garis tipisnya sekaligus pemisah antar-segmen.
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(isi.kapsul),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: isi.solid ? scheme.outline : scheme.outlineVariant,
            ),
          ),
          backgroundColor: WidgetStateProperty<Color?>.fromMap({
            WidgetState.disabled: mati,
            WidgetState.selected: isi.utama,
            WidgetState.any: isi.isian,
          }),
          foregroundColor: WidgetStateProperty<Color?>.fromMap({
            WidgetState.disabled: onMati,
            WidgetState.selected: scheme.onPrimary,
            WidgetState.any: scheme.onSurface,
          }),
        ),
      ),
      // TabBar pil: indikator tab terpilih berupa pil primaryContainer.
      tabBarTheme: TabBarThemeData(
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        overlayColor: _lapisanTekan(scheme.onSurface),
        labelColor: scheme.onPrimaryContainer,
        unselectedLabelColor: scheme.onSurfaceVariant,
        labelStyle: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        unselectedLabelStyle: tt.titleSmall,
        indicator: ShapeDecoration(
          color: isi.berwarna(scheme.primaryContainer),
          shape: isi.kapsul,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.radiusXL),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        ),
      ),
      // 9-J12: semua menu radius 24, tanpa bayangan, bergaris tepi tipis.
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: bentukMenu.copyWith(
          side: BorderSide(color: scheme.outlineVariant),
        ),
        menuPadding: jarakMenu,
      ),
      menuTheme: MenuThemeData(style: gayaMenu),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: gayaMenu,
        // Tanpa ini DropdownMenu memakai kolom tanpa isi, walau tema kolomnya
        // berisi. Garis tepinya tetap dari inputDecorationTheme.
        inputDecorationTheme: InputDecorationThemeData(
          filled: !isi.solid,
          fillColor: isi.isian,
          border: const OutlineInputBorder(),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: isi.pekat(scheme.inverseSurface),
        shape: isi.bentuk(AppSizes.radiusInput),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: isi.hiasan(
          warna: isi.pekat(scheme.inverseSurface),
          bentuk: isi.bentuk(AppSizes.radiusS),
        ),
        textStyle: tt.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }

  /// 9-J6: kepekatan lapisan saat elemen ditekan (tombol berisi warna sedikit
  /// lebih pekat), disorot kursor, dan difokuskan keyboard.
  /// 9-J7: sedikit lebih kuat (0,12 → 0,16 dan 0,18 → 0,24) agar terlihat
  /// walau ketukannya cepat.
  static const _alfaTekan = 0.16;
  static const _alfaTekanIsi = 0.24;
  static const _alfaKursor = 0.08;
  static const _alfaFokus = 0.10;

  /// Tombol, chip, dan segmen nonaktif (nilai Material 3).
  static const _alfaLatarMati = 0.12;
  static const _alfaIsiMati = 0.38;

  /// Lapisan umpan balik tekan ala iOS (pengganti riak). fromMap, bukan
  /// resolveWith, agar tema yang dibuat ulang tetap setara (pelajaran 8.1c).
  static WidgetStateProperty<Color?> _lapisanTekan(
    Color warna, {
    double alfa = _alfaTekan,
  }) => WidgetStateProperty<Color?>.fromMap({
    WidgetState.pressed: warna.withValues(alpha: alfa),
    WidgetState.hovered: warna.withValues(alpha: _alfaKursor),
    WidgetState.focused: warna.withValues(alpha: _alfaFokus),
  });

  /// Jarak huruf judul: −2% dari ukuran huruf (judul ExtraBold lebih rapat).
  static double _rapat(double ukuran) => ukuran * -0.02;

  /// 9-J7: judul besar & headline −2,6% (makin besar huruf, makin rapat, ala
  /// tipografi iOS).
  static double _rapatBesar(double ukuran) => ukuran * -0.026;

  /// 9-J7: semua digit selebar sama, sehingga angka statistik yang berhitung
  /// dan jadwal yang berganti tidak menggeser teks di sampingnya.
  static const _angkaTabular = [FontFeature.tabularFigures()];

  // Skala tipografi Plus Jakarta Sans (8-J1): judul ExtraBold (w800) dengan
  // jarak huruf −2%, label kecil kapital (eyebrow MATA KULIAH) w700 renggang.
  static TextTheme _textTheme(TextTheme t) {
    return t.copyWith(
      displaySmall: t.displaySmall?.copyWith(
        fontSize: 36,
        height: 40 / 36,
        fontWeight: FontWeight.w800,
        letterSpacing: _rapatBesar(36),
        fontFeatures: _angkaTabular,
      ),
      headlineMedium: t.headlineMedium?.copyWith(
        fontSize: 28,
        height: 34 / 28,
        fontWeight: FontWeight.w800,
        letterSpacing: _rapatBesar(28),
        fontFeatures: _angkaTabular,
      ),
      headlineSmall: t.headlineSmall?.copyWith(
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w800,
        letterSpacing: _rapatBesar(24),
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w800,
        letterSpacing: _rapat(22),
      ),
      titleMedium: t.titleMedium?.copyWith(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w700,
        letterSpacing: _rapat(16),
      ),
      titleSmall: t.titleSmall?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: t.bodyMedium?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: t.bodySmall?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: t.labelLarge?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: t.labelMedium?.copyWith(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        fontFeatures: _angkaTabular,
      ),
      labelSmall: t.labelSmall?.copyWith(
        fontSize: 11,
        height: 16 / 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
  }
}
