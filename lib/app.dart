import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';

/// Akar aplikasi Sirkel: MaterialApp dengan tema Material 3 dan named routes.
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
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: const [locale],
      localizationsDelegates: localizationsDelegates,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
    );
  }
}
