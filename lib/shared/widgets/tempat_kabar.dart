import 'package:flutter/material.dart';

/// 9-C11: menandai [child] (kapsul tab MainShell) sebagai tempat kabar
/// notifikasi boleh muncul dari bawah. BannerKabar berada di atas Navigator,
/// jadi ia mencari tempat lewat [tersedia], bukan lewat context. Tidak mengubah
/// tampilan maupun tata letak [child].
class TempatKabar extends StatefulWidget {
  const TempatKabar({
    super.key,
    required this.siap,
    required this.saatDipakai,
    required this.child,
  });

  /// Syarat tambahan dari pemiliknya, misalnya drawer sedang tertutup.
  final ValueGetter<bool> siap;

  /// Dipanggil saat kabar mulai (true) dan selesai (false) tampil di sini.
  final ValueChanged<bool> saatDipakai;
  final Widget child;

  /// Jarak kabar (dan info singkat) ke tepi atas [child].
  static const jarak = 6.0;

  /// Tempat yang sedang terlihat; null bila tidak ada. Jangan dipanggil saat
  /// layout.
  static TempatKabarState? get tersedia =>
      TempatKabarState._terpasang.where((t) => t.kotak() != null).firstOrNull;

  @override
  State<TempatKabar> createState() => TempatKabarState();
}

/// Publik agar BannerKabar bisa memegang tempat yang sudah dipilihnya.
class TempatKabarState extends State<TempatKabar> {
  static final _terpasang = <TempatKabarState>{};

  ModalRoute<dynamic>? _rute;
  bool _terlihat = true;

  @override
  void initState() {
    super.initState();
    _terpasang.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rute = ModalRoute.of(context);
    _terlihat = Visibility.of(context);
  }

  @override
  void dispose() {
    _terpasang.remove(this);
    super.dispose();
  }

  /// Kotak [TempatKabar.child] di layar; null bila tidak terlihat, tertutup
  /// halaman lain, atau halamannya masih bergeser karena halaman di atasnya
  /// baru ditutup.
  Rect? kotak() {
    if (!mounted || !_terlihat || !widget.siap()) return null;
    final rute = _rute;
    if (rute != null &&
        (!rute.isCurrent || !(rute.secondaryAnimation?.isDismissed ?? true))) {
      return null;
    }
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return null;
    return ro.localToGlobal(Offset.zero) & ro.size;
  }

  void aturDipakai(bool dipakai) {
    if (mounted) widget.saatDipakai(dipakai);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
