import 'package:flutter/widgets.dart';

import 'kendali_maskot.dart';

/// 9-C16: selama [child] terpasang, rumah maskot di halaman tidak dipakai. Untuk
/// yang tidak terbaca dari route-nya sendiri: tur dan Drawer. Dialog, sheet, dan
/// menu titik tiga adalah route, jadi rumahnya tahu sendiri bahwa ia tertutup.
///
/// Tidak mengubah tampilan maupun tata letak [child] dan halamannya.
class SembunyikanMaskot extends StatefulWidget {
  const SembunyikanMaskot({
    super.key,
    this.hanyaMenutupi = false,
    required this.child,
  });

  /// true (Drawer) = maskot di halaman tetap tergambar tetapi diam, dan pesannya
  /// muncul dari tengah atas. false (tur) = tidak ada maskot sama sekali.
  final bool hanyaMenutupi;
  final Widget child;

  @override
  State<SembunyikanMaskot> createState() => _SembunyikanMaskotState();
}

class _SembunyikanMaskotState extends State<SembunyikanMaskot> {
  @override
  void initState() {
    super.initState();
    KendaliMaskot.bersama.halangi(this, hanyaMenutupi: widget.hanyaMenutupi);
  }

  @override
  void dispose() {
    KendaliMaskot.bersama.lepasHalangan(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
