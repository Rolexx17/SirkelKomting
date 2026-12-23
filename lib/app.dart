import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/perilaku_gulir.dart';
import 'features/notifikasi/widgets/banner_kabar.dart';
import 'features/pengaturan/widgets/gerak_aplikasi.dart';
import 'features/pengaturan/widgets/lingkaran_tema.dart';
import 'routes/app_routes.dart';
import 'routes/pengamat_rute.dart';
import 'shared/widgets/ketuk_tutup_keyboard.dart';
import 'state/pengaturan_provider.dart';
import 'state/provider_aplikasi.dart';

/// Akar aplikasi Sirkel: semua provider global (lihat [ProviderAplikasi]) di
/// atas MaterialApp dengan tema Material 3 dan named routes. Aplikasi dibuka
/// dalam keadaan belum masuk: Splash → Onboarding → Masuk.
class SirkelApp extends StatelessWidget {
  const SirkelApp({super.key});

  /// Bahasa aplikasi: Indonesia, termasuk teks bawaan widget Flutter
  /// (tooltip "Kembali", time picker, tombol dialog).
  static const locale = Locale('id');

  /// Penerjemah teks bawaan widget Material, Widgets, dan Cupertino.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  @override
  Widget build(BuildContext context) {
    return const ProviderAplikasi(child: _AplikasiBertema());
  }
}

/// MaterialApp yang dibangun ulang hanya bila mode tema atau "Kurangi
/// transparansi" di PengaturanProvider berubah.
class _AplikasiBertema extends StatelessWidget {
  const _AplikasiBertema();

  /// 9-C1: Navigator aplikasi, dipakai BannerKabar (berada di atas Navigator)
  /// untuk membuka tujuan saat kabarnya diketuk. 9-C14: pengamatnya memberi
  /// tahu kapan dialog atau sheet terbuka.
  static final _kunciNavigator = GlobalKey<NavigatorState>();
  static final _pengamat = PengamatRute();

  /// Ketuk area kosong di layar mana pun menutup keyboard. 9-C14: maskot & semua
  /// pesannya dipasang di atasnya.
  static final _lapisan = BannerKabar.builder(
    _kunciNavigator,
    pengamat: _pengamat,
    dalam: KetukTutupKeyboard.builder,
  );

  @override
  Widget build(BuildContext context) {
    final modeTema = context.select<PengaturanProvider, ThemeMode>(
      (p) => p.modeTema,
    );
    // 9-J15: kartu, tombol, dan kolom solid tanpa tepi cahaya.
    final solid = context.select<PengaturanProvider, bool>(
      (p) => p.kurangiTransparansi,
    );
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(solid: solid),
      darkTheme: AppTheme.dark(solid: solid),
      themeMode: modeTema,
      // 9-C9: warnanya langsung berganti; geraknya dari LingkaranTema.
      themeAnimationStyle: AnimationStyle.noAnimation,
      // 9-C6: gulir memantul di ujung (semua platform), tanpa glow/stretch.
      scrollBehavior: const PerilakuGulirSirkel(),
      navigatorKey: _kunciNavigator,
      navigatorObservers: [_pengamat],
      // 9-C7: pengaturan Gerak & animasi berlaku untuk semua yang di bawahnya
      // (Navigator, maskot). Builder: context di bawah GerakAplikasi.
      builder: (context, child) => GerakAplikasi(
        // 9-C9: tema baru membesar sebagai lingkaran dari titik sentuh.
        child: LingkaranTema(
          child: Builder(builder: (context) => _lapisan(context, child)),
        ),
      ),
      locale: SirkelApp.locale,
      supportedLocales: const [SirkelApp.locale],
      localizationsDelegates: SirkelApp.localizationsDelegates,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
