import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// 9-C24: seluruh area di luar kartu maskot yang terbuka, di atas halamannya.
///
/// - KETUKAN hanya menutup kartunya ([saatDiketuk]). Halaman di bawahnya tidak
///   menerima sentuhan itu sama sekali: tidak ada tombol yang mengecil, tidak ada
///   menu tekan-lama.
/// - GESERAN (> [kTouchSlop]) menutup kartunya ([saatDigeser]) dan, dalam sentuhan
///   yang sama, menggulir halamannya. Roda mouse & trackpad juga.
///
/// Sampai geserannya dikenali, sentuhannya ditahan di sini. Setelah itu ia
/// diputar ulang ke halaman sebagai sentuhan baru yang langsung sudah bergeser,
/// jadi pengenal ketukan & tekan-lama di sana menolaknya sendiri dan hanya
/// Scrollable yang mengikutinya.
///
/// Dasar: kendali di tangan pengguna (Nielsen 3) — kartu yang datang sendiri tidak
/// menahan yang sedang ia lakukan, tetapi ketukannya tidak pernah salah sasaran.
class LuarKartu extends LeafRenderObjectWidget {
  const LuarKartu({
    super.key,
    required this.saatDiketuk,
    required this.saatDigeser,
  });

  final VoidCallback saatDiketuk;

  /// Dipanggil sebelum geserannya diteruskan; kartunya harus mulai menutup di
  /// sini.
  final VoidCallback saatDigeser;

  @override
  RenderLuarKartu createRenderObject(BuildContext context) =>
      RenderLuarKartu(saatDiketuk: saatDiketuk, saatDigeser: saatDigeser);

  @override
  void updateRenderObject(BuildContext context, RenderLuarKartu renderObject) =>
      renderObject
        ..saatDiketuk = saatDiketuk
        ..saatDigeser = saatDigeser;
}

class RenderLuarKartu extends RenderBox {
  RenderLuarKartu({required this.saatDiketuk, required this.saatDigeser});

  VoidCallback saatDiketuk;
  VoidCallback saatDigeser;

  /// true sejak geserannya diteruskan: kartunya menutup, dan area ini tidak lagi
  /// berada di antara jari & halamannya, juga sebelum frame berikutnya.
  bool _tembus = false;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.biggest;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (_tembus || !size.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }

  @override
  void handleEvent(PointerEvent event, covariant BoxHitTestEntry entry) {
    assert(debugHandleEvent(event, entry));
    final asli = event.original ?? event;
    switch (asli) {
      case PointerDownEvent() || PointerPanZoomStartEvent():
        _Sentuhan(this, asli);
      case PointerScrollEvent():
        _lepaskan();
        GestureBinding.instance.handlePointerEvent(asli);
    }
  }

  void _lepaskan() {
    if (_tembus) return;
    _tembus = true;
    saatDigeser();
  }
}

/// Satu sentuhan di luar kartu, sejak jari menempel sampai lepas. Mendengarkan
/// langsung dari PointerRouter, jadi tetap mengikuti jarinya setelah areanya
/// dilepas dari layar.
class _Sentuhan {
  _Sentuhan(this._luar, this._awal) {
    GestureBinding.instance.pointerRouter.addRoute(_awal.pointer, _terima);
  }

  final RenderLuarKartu _luar;

  /// PointerDownEvent, atau PointerPanZoomStartEvent dari trackpad.
  final PointerEvent _awal;

  /// Nomor sentuhan tiruannya di halaman; null = belum bergeser.
  int? _tiruan;

  /// Jauh di atas nomor sentuhan dari mesin Flutter.
  static int _nomor = 1 << 30;

  void _terima(PointerEvent e) {
    switch (e) {
      case PointerMoveEvent():
        _ikuti(e, e.position - _awal.position);
      case PointerPanZoomUpdateEvent():
        _ikuti(e, e.pan);
      case PointerUpEvent() || PointerPanZoomEndEvent() || PointerCancelEvent():
        GestureBinding.instance.pointerRouter.removeRoute(
          _awal.pointer,
          _terima,
        );
        if (_tiruan case final nomor?) {
          _kirim(_salin(e, nomor));
        } else if (e is PointerUpEvent) {
          _luar.saatDiketuk();
        }
    }
  }

  /// [geser] = jarak dari titik awalnya.
  void _ikuti(PointerEvent e, Offset geser) {
    if (_tiruan case final nomor?) {
      _kirim(_salin(e, nomor));
      return;
    }
    // Untuk semua jenis penunjuk: di bawah jarak ini halaman masih bisa
    // menganggapnya ketukan.
    if (geser.distance <= kTouchSlop) return;
    final nomor = _tiruan = _nomor++;
    _luar._lepaskan();
    _kirim(_salin(_awal, nomor));
    // Yang pertama membawa seluruh geserannya, termasuk yang ditahan.
    _kirim(_salin(e, nomor, geser: geser));
  }

  static void _kirim(PointerEvent e) =>
      GestureBinding.instance.handlePointerEvent(e);

  /// Kejadian yang sama dengan nomor sentuhan [nomor]. Untuk trackpad disusun
  /// ulang, karena copyWith miliknya tidak membawa nomor itu.
  static PointerEvent _salin(PointerEvent e, int nomor, {Offset? geser}) =>
      switch (e) {
        PointerPanZoomStartEvent() => PointerPanZoomStartEvent(
          viewId: e.viewId,
          timeStamp: e.timeStamp,
          device: e.device,
          pointer: nomor,
          position: e.position,
          embedderId: e.embedderId,
        ),
        PointerPanZoomUpdateEvent() => PointerPanZoomUpdateEvent(
          viewId: e.viewId,
          timeStamp: e.timeStamp,
          device: e.device,
          pointer: nomor,
          position: e.position,
          embedderId: e.embedderId,
          pan: e.pan,
          panDelta: geser ?? e.panDelta,
          scale: e.scale,
          rotation: e.rotation,
        ),
        PointerPanZoomEndEvent() => PointerPanZoomEndEvent(
          viewId: e.viewId,
          timeStamp: e.timeStamp,
          device: e.device,
          pointer: nomor,
          position: e.position,
          embedderId: e.embedderId,
        ),
        _ => e.copyWith(pointer: nomor, delta: geser),
      };
}
