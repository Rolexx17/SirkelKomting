import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// Isi layar yang muncul bertahap saat pertama tampil (8-J1): setiap anak
/// memudar masuk sambil bergeser 12 px dari bawah, berjeda
/// [AppMotion.jedaBertahap] per indeks. Anak ke-[AppMotion.maksBertahap] dan
/// seterusnya tanpa jeda tambahan.
///
/// Animasi hanya berjalan sekali (rebuild tidak mengulangnya), berhenti
/// sendiri, dan langsung selesai bila animasi dimatikan. Untuk daftar lazy
/// (ListView.builder) bungkus setiap item dengan [ItemMasukBertahap].
class MasukBertahap extends StatelessWidget {
  /// Anak-anak tetap, disusun dalam Column/Row sesuai [sumbu].
  const MasukBertahap({
    super.key,
    required List<Widget> this.children,
    this.sumbu = Axis.vertical,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisSize = MainAxisSize.min,
    this.berskala = false,
  }) : itemCount = null,
       itemBuilder = null;

  /// Anak-anak dari [itemBuilder] sebanyak [itemCount].
  const MasukBertahap.builder({
    super.key,
    required int this.itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
    this.sumbu = Axis.vertical,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisSize = MainAxisSize.min,
    this.berskala = false,
  }) : children = null;

  final List<Widget>? children;
  final int? itemCount;
  final IndexedWidgetBuilder? itemBuilder;

  /// Arah susunan anak. Arah geser masuk selalu dari bawah.
  final Axis sumbu;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  /// 9-J8: lihat [ItemMasukBertahap.berskala].
  final bool berskala;

  @override
  Widget build(BuildContext context) {
    final daftar =
        children ??
        [for (var i = 0; i < itemCount!; i++) itemBuilder!(context, i)];
    return Flex(
      direction: sumbu,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: [
        for (var i = 0; i < daftar.length; i++)
          ItemMasukBertahap(indeks: i, berskala: berskala, child: daftar[i]),
      ],
    );
  }
}

/// Satu item yang masuk bertahap pada urutan [indeks]. Dipakai [MasukBertahap]
/// dan bisa dipakai langsung di ListView.builder.
class ItemMasukBertahap extends StatefulWidget {
  const ItemMasukBertahap({
    super.key,
    required this.indeks,
    this.berskala = false,
    required this.child,
  });

  final int indeks;

  /// 9-J8: true = juga membesar tipis ([AppMotion.skalaMasuk] → 1), untuk
  /// kartu di atas latar gambar (Beranda).
  final bool berskala;
  final Widget child;

  /// Jarak geser awal (px) dari bawah.
  static const geser = 12.0;

  @override
  State<ItemMasukBertahap> createState() => _ItemMasukBertahapState();
}

class _ItemMasukBertahapState extends State<ItemMasukBertahap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(vsync: this);
  late Animation<double> _nilai = _kontrol;
  CurvedAnimation? _kurva;
  bool _dimulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery (animasi dimatikan atau tidak) baru bisa dibaca di sini,
    // bukan di initState. _dimulai menjaga animasi hanya berjalan sekali.
    if (_dimulai) return;
    _dimulai = true;
    final durasi = AppMotion.durasi(context, AppMotion.sedang);
    if (durasi == Duration.zero) {
      _kontrol.value = 1;
      return;
    }
    // Jeda dibuat lewat Interval di satu controller (bukan Timer), sehingga
    // pumpAndSettle di test menunggu sampai selesai dan tidak ada Timer
    // menggantung.
    final urutan = math.min(widget.indeks, AppMotion.maksBertahap);
    final jeda = AppMotion.jedaBertahap * urutan;
    final total = jeda + durasi;
    _kontrol.duration = total;
    _nilai = _kurva = CurvedAnimation(
      parent: _kontrol,
      curve: Interval(
        jeda.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.kurva,
      ),
    );
    _kontrol.forward();
  }

  @override
  void dispose() {
    _kurva?.dispose();
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _nilai,
      child: AnimatedBuilder(
        animation: _nilai,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, ItemMasukBertahap.geser * (1 - _nilai.value)),
          child: widget.berskala
              ? Transform.scale(
                  scale:
                      AppMotion.skalaMasuk +
                      (1 - AppMotion.skalaMasuk) * _nilai.value,
                  child: child,
                )
              : child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// 9-J7: kartu hasil (Jelajah, Ruang materi) yang masuk dengan pudar + geser
/// kecil dari bawah (9-J8: + membesar 0,98 → 1) saat daftar berganti karena
/// pilihan pengguna. Beri key baru
/// setiap hasil berganti. Kartu-kartu teratas masuk bertahap menurut [urutan];
/// kartu di bawahnya tanpa jeda agar menggulir tidak terasa lambat.
/// [aktif] false (layar baru dibuka) = tampil langsung.
class MasukHalus extends StatelessWidget {
  const MasukHalus({
    super.key,
    required this.aktif,
    required this.urutan,
    required this.child,
  });

  final bool aktif;
  final int urutan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!aktif) return child;
    // Umpan balik: hasil baru memudar masuk saat kata kunci/filter/urutan berubah.
    final jeda = urutan < AppMotion.maksBertahap
        ? AppMotion.jedaBertahap * urutan
        : Duration.zero;
    final total = AppMotion.sedang + jeda;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, total),
      curve: Interval(
        jeda.inMicroseconds / total.inMicroseconds,
        1,
        curve: AppMotion.kurva,
      ),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, AppMotion.geserIsi * (1 - t)),
          child: Transform.scale(
            scale: AppMotion.skalaMasuk + (1 - AppMotion.skalaMasuk) * t,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}
