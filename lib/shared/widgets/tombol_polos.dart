import 'package:flutter/material.dart';

/// 9-J16: tombol teks di dalam [child] tanpa pil kaca. Dipasang di permukaan
/// besar (sheet, dialog, kartu tur): permukaannya sendiri sudah kaca yang pekat,
/// jadi teks primary terbaca tanpa kaca kedua. Area ketuknya tetap 48.
///
/// Dasar: satu lapis kaca per tempat (Apple HIG, Liquid Glass) — kaca di atas
/// kaca mengaburkan mana yang mengambang.
class TombolPolos extends StatelessWidget {
  const TombolPolos({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Theme(
      data: tema.copyWith(
        textButtonTheme: TextButtonThemeData(
          style: tema.textButtonTheme.style?.copyWith(
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            shape: const WidgetStatePropertyAll(StadiumBorder()),
          ),
        ),
      ),
      child: child,
    );
  }
}
