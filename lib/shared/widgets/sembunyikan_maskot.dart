import 'package:flutter/widgets.dart';

/// 9-C14: selama [child] terpasang, maskot di dinding kanan menghilang. Dipakai
/// untuk yang bukan route sendiri, sehingga tidak terlihat PengamatRute: menu
/// MenuAnchor, dropdown, Drawer, tur, dan Splash. Tidak mengubah tampilan
/// maupun tata letak [child].
class SembunyikanMaskot extends StatefulWidget {
  const SembunyikanMaskot({super.key, this.saat, required this.child});

  /// Syaratnya, dibaca BannerKabar setelah setiap frame yang digambar (mis.
  /// menu dropdown terbuka); null = selama terpasang.
  final ValueGetter<bool>? saat;
  final Widget child;

  /// true bila ada satu saja yang sedang meminta maskot menghilang.
  static bool get aktif => _SembunyikanMaskotState._terpasang.any(
    (s) => s.widget.saat?.call() ?? true,
  );

  @override
  State<SembunyikanMaskot> createState() => _SembunyikanMaskotState();
}

class _SembunyikanMaskotState extends State<SembunyikanMaskot> {
  static final _terpasang = <_SembunyikanMaskotState>{};

  @override
  void initState() {
    super.initState();
    _terpasang.add(this);
  }

  @override
  void dispose() {
    _terpasang.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
