import 'package:flutter/rendering.dart' show BoxHitTestResult, RenderProxyBox;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'kendali_maskot.dart';

/// 9-J24: tombol di bar yang memberi tempat bagi pesan maskot: selama pesannya
/// menutupi tempatnya, ia memudar, mengecil sampai [skala], dan bergeser [geser]
/// px ke tepi layar; saat pesannya menutup, ia kembali. Yang tidak tertutup diam.
///
/// Selama menyingkir ia tidak bisa diketuk, tetapi tetap ada bagi pembaca layar.
/// Memudarnya milik [builder], karena kaca hadir lewat kekuatannya, bukan
/// opasitas (9-R11).
///
/// Dasar: Apple HIG (Dynamic Island) — yang di sekitarnya menyingkir, jadi dua
/// permukaan tidak pernah bertumpuk.
class SisihPesan extends StatefulWidget {
  const SisihPesan({super.key, required this.builder});

  /// `sisih` 0–1: 1 = sepenuhnya menyingkir.
  final Widget Function(BuildContext context, double sisih) builder;

  static const skala = 0.7;
  static const geser = 14.0;

  @override
  State<SisihPesan> createState() => _SisihPesanState();
}

class _SisihPesanState extends State<SisihPesan> {
  static final _kendali = KendaliMaskot.bersama;

  PesanTampil? _pesan;
  double _sisih = 0;

  /// -1 = ke tepi kiri layar, 1 = ke kanan.
  double _arah = 1;

  @override
  void initState() {
    super.initState();
    _kendali.pesan.addListener(_saatPesanBerganti);
    _pesan = _kendali.pesan.value?..semua.addListener(_perbarui);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Letaknya baru diketahui setelah disusun, juga setelah HP diputar.
    MediaQuery.maybeSizeOf(context);
    if (_pesan != null) _setelahFrame();
  }

  @override
  void dispose() {
    _kendali.pesan.removeListener(_saatPesanBerganti);
    _pesan?.semua.removeListener(_perbarui);
    super.dispose();
  }

  void _saatPesanBerganti() {
    _pesan?.semua.removeListener(_perbarui);
    _pesan = _kendali.pesan.value?..semua.addListener(_perbarui);
    _perbarui();
  }

  void _setelahFrame() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _perbarui();
  });

  void _perbarui() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      _setelahFrame();
      return;
    }
    final sisih = _pesan?.sisih ?? 0;
    final penuh = _pesan?.kotakPenuh;
    final kotak = sisih > 0 && penuh != null ? _kotak : null;
    final tertutup = kotak != null && penuh != null && kotak.overlaps(penuh);
    final baru = tertutup ? sisih.clamp(0.0, 1.0) : 0.0;
    final arah = tertutup
        ? (kotak.center.dx < penuh.center.dx ? -1.0 : 1.0)
        : _arah;
    if (baru == _sisih && arah == _arah) return;
    setState(() {
      _sisih = baru;
      _arah = arah;
    });
  }

  /// Tempatnya di layar bila tidak menyingkir.
  Rect? get _kotak {
    final kotak = context.findRenderObject();
    return kotak is RenderBox && kotak.attached && kotak.hasSize
        ? MatrixUtils.transformRect(
            kotak.getTransformTo(null),
            Offset.zero & kotak.size,
          )
        : null;
  }

  @override
  Widget build(BuildContext context) => _TolakKetuk(
    aktif: _sisih > 0,
    child: Transform.translate(
      offset: Offset(_arah * SisihPesan.geser * _sisih, 0),
      child: Transform.scale(
        scale: 1 - (1 - SisihPesan.skala) * _sisih,
        child: widget.builder(context, _sisih),
      ),
    ),
  );
}

/// Seperti IgnorePointer, tetapi tindakan pembaca layarnya tetap bekerja.
class _TolakKetuk extends SingleChildRenderObjectWidget {
  const _TolakKetuk({required this.aktif, required Widget super.child});

  final bool aktif;

  @override
  _RenderTolakKetuk createRenderObject(BuildContext context) =>
      _RenderTolakKetuk(aktif);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTolakKetuk renderObject,
  ) => renderObject.aktif = aktif;
}

class _RenderTolakKetuk extends RenderProxyBox {
  _RenderTolakKetuk(this.aktif);

  bool aktif;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !aktif && super.hitTest(result, position: position);
}
