import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// Efek tekan untuk kartu yang bisa diketuk (8-J1): saat jari menekan, [child]
/// mengecil ke [AppMotion.skalaTekan] lalu kembali ke ukuran semula saat
/// dilepas atau dibatalkan (misalnya karena menggulir).
///
/// Memakai [Listener] (bukan GestureDetector), sehingga tidak ikut berebut
/// gesture: InkWell/onTap di dalam [child] tetap menerima ketukan seperti
/// biasa. Durasi 0 bila animasi dimatikan.
class KetukMengecil extends StatefulWidget {
  const KetukMengecil({super.key, required this.child, this.enabled = true});

  final Widget child;

  /// false = tanpa efek (misalnya kartu nonaktif).
  final bool enabled;

  @override
  State<KetukMengecil> createState() => _KetukMengecilState();
}

class _KetukMengecilState extends State<KetukMengecil> {
  bool _ditekan = false;

  void _atur(bool ditekan) {
    if (_ditekan == ditekan) return;
    setState(() => _ditekan = ditekan);
  }

  @override
  void didUpdateWidget(KetukMengecil oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Efek dimatikan saat sedang ditekan: kembali ke ukuran normal.
    if (!widget.enabled) _ditekan = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    // Dasar: aesthetic–usability — umpan balik sentuh yang halus membuat
    // kartu terasa "hidup" dan mudah dipakai, tanpa mengubah perilakunya.
    return Listener(
      onPointerDown: (_) => _atur(true),
      onPointerUp: (_) => _atur(false),
      onPointerCancel: (_) => _atur(false),
      child: AnimatedScale(
        scale: _ditekan ? AppMotion.skalaTekan : 1,
        duration: AppMotion.durasi(context, AppMotion.pendek),
        curve: AppMotion.kurva,
        child: widget.child,
      ),
    );
  }
}
