import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';

/// Isi layar yang muncul bertahap saat pertama tampil (8-J1): setiap anak
/// memudar masuk sambil naik 20 px dan mendarat dengan satu pantulan (9-J9),
/// berjeda [AppMotion.jedaBertahap] per indeks. Anak ke-[AppMotion.maksBertahap]
/// dan seterusnya tanpa jeda tambahan.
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

  /// 9-J8: true = juga membesar ([AppMotion.skalaMasuk] → 1), untuk kartu di
  /// atas latar gambar (Beranda).
  final bool berskala;
  final Widget child;

  /// Jarak geser awal (px) dari bawah. 9-J9: 12 → 20.
  static const geser = 20.0;

  @override
  State<ItemMasukBertahap> createState() => _ItemMasukBertahapState();
}

class _ItemMasukBertahapState extends State<ItemMasukBertahap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(vsync: this);

  /// Opasitas memakai kurva biasa; geser & skala memakai pegas (melewati 1).
  late Animation<double> _pudar = _kontrol;
  late Animation<double> _gerak = _kontrol;
  final _kurva = <CurvedAnimation>[];
  bool _dimulai = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery (animasi dimatikan atau tidak) baru bisa dibaca di sini,
    // bukan di initState. _dimulai menjaga animasi hanya berjalan sekali.
    if (_dimulai) return;
    _dimulai = true;
    if (AppMotion.durasi(context, AppMotion.lamaMembal) == Duration.zero) {
      _kontrol.value = 1;
      return;
    }
    // Jeda dibuat lewat Interval di satu controller (bukan Timer), sehingga
    // pumpAndSettle di test menunggu sampai selesai dan tidak ada Timer
    // menggantung.
    final urutan = math.min(widget.indeks, AppMotion.maksBertahap);
    final jeda = AppMotion.jedaBertahap * urutan;
    final total = jeda + AppMotion.lamaMembal;
    _kontrol.duration = total;
    double porsi(Duration d) => d.inMicroseconds / total.inMicroseconds;
    CurvedAnimation kurva(double akhir, Curve bentuk) {
      final hasil = CurvedAnimation(
        parent: _kontrol,
        curve: Interval(porsi(jeda), akhir, curve: bentuk),
      );
      _kurva.add(hasil);
      return hasil;
    }

    _pudar = kurva(porsi(jeda + AppMotion.sedang), AppMotion.kurva);
    _gerak = kurva(1, AppMotion.kurvaMembal);
    _kontrol.forward();
  }

  @override
  void dispose() {
    for (final k in _kurva) {
      k.dispose();
    }
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _pudar,
      child: AnimatedBuilder(
        animation: _gerak,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, ItemMasukBertahap.geser * (1 - _gerak.value)),
          child: widget.berskala
              ? Transform.scale(
                  scale:
                      AppMotion.skalaMasuk +
                      (1 - AppMotion.skalaMasuk) * _gerak.value,
                  child: child,
                )
              : child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// 9-J9: isi bottom sheet (dan halaman pendek) yang disusun sebagai satu
/// [Column]: setiap anaknya masuk bertahap seperti [MasukBertahap], dengan
/// susunan Column yang sama persis. Jarak kosong (SizedBox tanpa isi) tidak
/// dihitung sebagai urutan. Bila [isi] bukan Column, atau berisi
/// Flexible/Expanded/Spacer, seluruhnya masuk sebagai satu bagian.
///
/// Setiap anak dikenali dari jenis & urutannya, bukan dari letaknya. Jadi bila
/// ada anak yang muncul atau hilang (galat, kalimat penjelasan), kolom teks di
/// bawahnya tidak dibuat ulang dan tidak kehilangan fokus atau keyboard.
Widget bertahapkan(Widget isi) {
  if (isi is MasukBertahap || isi is ItemMasukBertahap) return isi;
  if (isi is! Column || isi.children.any((a) => a is Flexible || a is Spacer)) {
    return ItemMasukBertahap(indeks: 0, child: isi);
  }
  return Column(
    key: isi.key,
    mainAxisAlignment: isi.mainAxisAlignment,
    mainAxisSize: isi.mainAxisSize,
    crossAxisAlignment: isi.crossAxisAlignment,
    spacing: isi.spacing,
    children: bertahapkanAnak(isi.children),
  );
}

/// Anak-anak yang masuk bertahap dengan aturan [bertahapkan], untuk susunan
/// selain Column (ListView di DraggableScrollableSheet Profil mentor).
List<Widget> bertahapkanAnak(List<Widget> anakAsli) {
  var urutan = 0;
  final keBerapa = <Type, int>{};
  final anakAnak = <Widget>[];
  for (final anak in anakAsli) {
    if (anak is ItemMasukBertahap || anak is MasukBertahap) {
      anakAnak.add(anak);
      continue;
    }
    final jenis = anak.runtimeType;
    final ke = keBerapa.update(jenis, (n) => n + 1, ifAbsent: () => 0);
    final jarak = anak is SizedBox && anak.child == null;
    anakAnak.add(
      ItemMasukBertahap(
        key: ValueKey(anak.key ?? (jenis, ke)),
        indeks: urutan,
        child: anak,
      ),
    );
    if (!jarak) urutan++;
  }
  return anakAnak;
}

/// 9-J7: kartu hasil (Jelajah, Ruang materi) yang masuk dengan pudar + naik
/// dari bawah + membesar (9-J9: dengan satu pantulan) saat daftar berganti
/// karena pilihan pengguna. Beri key baru setiap hasil berganti. Kartu-kartu
/// teratas masuk bertahap menurut [urutan]; kartu di bawahnya tanpa jeda agar
/// menggulir tidak terasa lambat.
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
    final total = AppMotion.lamaMembal + jeda;
    double porsi(Duration d) => d.inMicroseconds / total.inMicroseconds;
    final pudar = Interval(
      porsi(jeda),
      porsi(jeda + AppMotion.sedang),
      curve: AppMotion.kurva,
    );
    final gerak = Interval(porsi(jeda), 1, curve: AppMotion.kurvaMembal);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, total),
      builder: (context, t, child) {
        final g = gerak.transform(t);
        return Opacity(
          opacity: pudar.transform(t),
          child: Transform.translate(
            offset: Offset(0, AppMotion.geserIsi * (1 - g)),
            child: Transform.scale(
              scale: AppMotion.skalaMasuk + (1 - AppMotion.skalaMasuk) * g,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
