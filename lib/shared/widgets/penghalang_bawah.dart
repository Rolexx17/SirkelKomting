import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 9-C10: menandai [child] sebagai elemen di dasar layar yang tidak boleh
/// tertutup konfirmasi singkat (PulauAksi): kapsul tab, bar aksi bawah, bar
/// Pembaca, dan FAB. Tidak mengubah tampilan maupun tata letak [child].
class PenghalangBawah extends StatefulWidget {
  const PenghalangBawah({super.key, required this.child});

  final Widget child;

  /// Jarak dari dasar layar setinggi [tinggiLayar] sampai puncak penghalang
  /// tertinggi yang sedang terlihat; 0 bila tidak ada. Jangan dipanggil saat
  /// layout.
  static double ruang(double tinggiLayar) {
    var hasil = 0.0;
    for (final p in _PenghalangBawahState._terpasang) {
      final puncak = p._puncak();
      if (puncak != null) hasil = math.max(hasil, tinggiLayar - puncak);
    }
    return hasil;
  }

  /// 9-C11: banyak penghalang yang sedang terlihat.
  static int get jumlahTerlihat =>
      _PenghalangBawahState._terpasang.where((p) => p._puncak() != null).length;

  @override
  State<PenghalangBawah> createState() => _PenghalangBawahState();
}

class _PenghalangBawahState extends State<PenghalangBawah> {
  static final _terpasang = <_PenghalangBawahState>{};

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
    // Tab IndexedStack yang tidak tampil tetap terpasang.
    _terlihat = Visibility.of(context);
  }

  @override
  void dispose() {
    _terpasang.remove(this);
    super.dispose();
  }

  /// Tepi atas [PenghalangBawah.child] di layar; null bila tidak terlihat
  /// (tab lain, atau tertutup halaman lain).
  double? _puncak() {
    if (!mounted || !_terlihat || !(_rute?.isCurrent ?? true)) return null;
    final kotak = context.findRenderObject();
    if (kotak is! RenderBox || !kotak.attached || !kotak.hasSize) return null;
    if (kotak.size.isEmpty) return null;
    return kotak.localToGlobal(Offset.zero).dy;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
