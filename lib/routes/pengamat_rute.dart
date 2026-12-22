import 'package:flutter/widgets.dart';

/// 9-C14: mencatat tumpukan route Navigator aplikasi, untuk maskot yang berada
/// di atas Navigator: ia menghilang selama dialog, sheet, atau menu terbuka.
/// Dipasang lewat `MaterialApp.navigatorObservers`; satu Navigator, satu
/// pengamat.
class PengamatRute extends NavigatorObserver {
  final _tumpukan = <Route<dynamic>>[];

  /// Route paling atas; null sebelum ada halaman.
  Route<dynamic>? get teratas => _tumpukan.isEmpty ? null : _tumpukan.last;

  /// true bila yang paling atas menumpang di atas halaman: dialog, bottom sheet,
  /// menu titik tiga, atau menu konteks.
  bool get adaPopup => teratas is PopupRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // Halaman pertama sebuah Navigator baru: sisa Navigator lama dibuang.
    if (previousRoute == null) _tumpukan.clear();
    _tumpukan.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _tumpukan.remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _tumpukan.remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final letak = oldRoute == null ? -1 : _tumpukan.indexOf(oldRoute);
    if (letak >= 0) _tumpukan.removeAt(letak);
    if (newRoute == null) return;
    _tumpukan.insert(letak >= 0 ? letak : _tumpukan.length, newRoute);
  }
}
