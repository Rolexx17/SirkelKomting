import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

import '../../../core/constants/app_motion.dart';

/// 9-C9: ganti tema dengan lingkaran tema baru yang membesar dari titik sentuh.
///
/// Dipasang sekali di atas seluruh aplikasi (lib/app.dart). [ganti] memotret
/// layar lama, mengubah tema, lalu menaruh potret itu di atas layar baru dengan
/// lubang bulat yang membesar sampai potretnya habis ([AppMotion.gantiTema]).
/// Potretnya dibuang setelah selesai dan tidak pernah menahan sentuhan.
///
/// Gerak dikurangi, layar belum tergambar, atau widget ini tidak terpasang
/// (test layar tunggal) → tema langsung berganti.
class LingkaranTema extends StatefulWidget {
  const LingkaranTema({super.key, required this.child});

  final Widget child;

  /// Menjalankan [ubah] (yang mengganti tema) dengan gerak lingkaran.
  static void ganti(BuildContext context, VoidCallback ubah) {
    final lapisan = context.findAncestorStateOfType<LingkaranTemaState>();
    if (lapisan == null) {
      ubah();
    } else {
      lapisan._ganti(ubah);
    }
  }

  @override
  State<LingkaranTema> createState() => LingkaranTemaState();
}

class LingkaranTemaState extends State<LingkaranTema>
    with SingleTickerProviderStateMixin {
  final _kunciLayar = GlobalKey();
  late final AnimationController _kontrol;
  late final CurvedAnimation _kurva;

  /// Potret layar bertema lama; null = tidak sedang berganti.
  ui.Image? _potret;

  /// Titik sentuh terakhir; null = belum ada (papan ketik, pembaca layar).
  Offset? _sentuh;
  Offset _pusat = Offset.zero;

  /// true selama lingkaran membesar.
  bool get berjalan => _potret != null;

  @override
  void initState() {
    super.initState();
    _kontrol = AnimationController(vsync: this, duration: AppMotion.gantiTema)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) setState(_buangPotret);
      });
    _kurva = CurvedAnimation(parent: _kontrol, curve: AppMotion.kurvaMelambat);
  }

  void _buangPotret() {
    _potret?.dispose();
    _potret = null;
  }

  void _ganti(VoidCallback ubah) {
    final layar = _kunciLayar.currentContext?.findRenderObject();
    if (AppMotion.durasi(context, AppMotion.gantiTema) == Duration.zero ||
        layar is! RenderRepaintBoundary ||
        !layar.hasSize ||
        layar.size.isEmpty ||
        _belumTergambar(layar)) {
      ubah();
      return;
    }
    final potret = layar.toImageSync(
      pixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    setState(() {
      _buangPotret();
      _potret = potret;
      _pusat = _sentuh ?? layar.size.center(Offset.zero);
    });
    ubah();
    _kontrol.forward(from: 0);
  }

  /// `debugNeedsPaint` hanya ada di mode debug; di mode rilis potret memakai
  /// gambar layar terakhir.
  static bool _belumTergambar(RenderRepaintBoundary layar) {
    var belum = false;
    assert(() {
      belum = layar.debugNeedsPaint;
      return true;
    }());
    return belum;
  }

  @override
  void dispose() {
    _kurva.dispose();
    _kontrol.dispose();
    _potret?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final potret = _potret;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _sentuh = e.localPosition,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(key: _kunciLayar, child: widget.child),
          if (potret != null)
            IgnorePointer(
              child: CustomPaint(
                painter: _PelukisPotret(
                  potret: potret,
                  pusat: _pusat,
                  kemajuan: _kurva,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Potret layar lama dengan lubang bulat dari [pusat] yang membesar sesuai
/// [kemajuan] sampai sudut terjauh.
class _PelukisPotret extends CustomPainter {
  _PelukisPotret({
    required this.potret,
    required this.pusat,
    required this.kemajuan,
  }) : super(repaint: kemajuan);

  final ui.Image potret;
  final Offset pusat;
  final Animation<double> kemajuan;

  @override
  void paint(Canvas canvas, Size size) {
    final jauh = Offset(
      math.max(pusat.dx, size.width - pusat.dx),
      math.max(pusat.dy, size.height - pusat.dy),
    ).distance;
    final layar = Offset.zero & size;
    canvas
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(layar)
          ..addOval(
            Rect.fromCircle(center: pusat, radius: jauh * kemajuan.value),
          ),
      )
      ..drawImageRect(
        potret,
        Offset.zero & Size(potret.width.toDouble(), potret.height.toDouble()),
        layar,
        Paint(),
      );
  }

  @override
  bool shouldRepaint(_PelukisPotret lama) =>
      lama.potret != potret || lama.pusat != pusat;
}
