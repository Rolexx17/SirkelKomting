import 'package:flutter/widgets.dart';

/// 9-C7: binding aplikasi yang bisa menimpa pengaturan animasi sistem.
///
/// Menimpa `MediaQuery.disableAnimations` saja tidak cukup: setiap
/// AnimationController membaca `SemanticsBinding.disableAnimations` langsung
/// dari sistem, lalu memotong durasinya menjadi 5% bila animasi HP dimatikan.
/// Akibatnya mode "Selalu tampil" tetap terlihat tanpa gerak. Di sini nilai
/// itu mengikuti [timpaAnimasiMati] yang diatur `GerakAplikasi`.
///
/// Di test Flutter memasang bindingnya sendiri, jadi kelas ini tidak dipakai.
class BindingSirkel extends WidgetsFlutterBinding {
  /// true = animasi dimatikan, false = selalu berjalan, null = ikuti sistem.
  static bool? timpaAnimasiMati;

  @override
  bool get disableAnimations => timpaAnimasiMati ?? super.disableAnimations;
}
