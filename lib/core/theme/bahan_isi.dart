import 'package:flutter/material.dart';

import '../../shared/widgets/kaca_buram.dart';
import '../constants/app_sizes.dart';

/// 9-J15: bahan "kaca isi" untuk kartu, tombol, chip, kolom isian, dan daftar
/// bergrup: warna permukaan tembus pandang + tepi cahaya ([BentukKaca]), dibaca
/// widget lewat `context.kacaIsi`.
///
/// Berbeda dari KacaBuram, bahan ini tidak memburamkan apa pun: gambar di
/// baliknya sudah diburamkan sekali oleh LatarHalaman. Karena itu tidak ada
/// BackdropFilter atau saveLayer, dan aman dipakai di setiap item daftar.
///
/// 9-J17: di atas LatarHalaman, kartu & tombol menutupnya dengan alas yang
/// membelokkan latar itu (AlasKaca, kepekatannya [RagamKaca]). Bahan ini
/// menjadi cadangannya, dan bahan untuk semua yang berada di dalam kartu, bar,
/// sheet, dan dialog.
///
/// Kepekatannya dihitung agar teks tetap ≥ 4,5:1 di atas sampul mana pun (diuji
/// di jelajah_test). "Kurangi transparansi" ([solid]): semua lapisan solid dan
/// tanpa tepi cahaya.
@immutable
class BahanIsi extends ThemeExtension<BahanIsi> {
  const BahanIsi({
    required this.kartu,
    required this.bacaan,
    required this.isian,
    required this.utama,
    required this.terang,
    required this.redup,
    required this.gelap,
    required this.solid,
  });

  factory BahanIsi.dari(ColorScheme scheme, {bool solid = false}) {
    final (terang, redup) = TepiCahaya.warna(scheme);
    if (solid) {
      return BahanIsi(
        kartu: scheme.surfaceContainerLow,
        bacaan: scheme.surface,
        isian: scheme.surfaceContainerHigh,
        utama: scheme.primary,
        terang: terang,
        redup: redup,
        gelap: scheme.scrim,
        solid: true,
      );
    }
    final gelap = scheme.brightness == Brightness.dark;
    final kartu = gelap
        ? scheme.surfaceContainerHigh
        : scheme.surfaceContainerLowest;
    return BahanIsi(
      kartu: kartu.withValues(alpha: gelap ? alfaKartuGelap : alfaKartuTerang),
      bacaan: kartu.withValues(alpha: alfaBacaan),
      isian: gelap
          ? scheme.surfaceContainerHighest.withValues(alpha: alfaIsianGelap)
          : scheme.surfaceContainerLowest.withValues(alpha: alfaIsianTerang),
      utama: scheme.primary.withValues(alpha: alfaPekat),
      terang: terang,
      redup: redup,
      gelap: scheme.scrim,
      solid: false,
    );
  }

  static const alfaKartuTerang = 0.60;
  static const alfaKartuGelap = 0.62;
  static const alfaIsianTerang = 0.50;
  static const alfaIsianGelap = 0.45;

  /// Lembar bacaan Pembaca: lebih pekat, karena berisi teks panjang.
  static const alfaBacaan = 0.78;

  /// Kartu & tombol primary, dan kartu berwarna container.
  static const alfaPekat = 0.92;
  static const alfaWarna = 0.80;

  /// Kartu biasa, daftar bergrup, tombol teks & tombol sekunder.
  final Color kartu;

  /// Lembar teks bacaan ([alfaBacaan]).
  final Color bacaan;

  /// Kolom isian, kolom cari, dan chip yang tidak terpilih.
  final Color isian;

  /// Tombol utama dan chip terpilih; isinya onPrimary.
  final Color utama;

  /// Warna tepi cahaya, lihat [PelukisTepiCahaya].
  final Color terang;
  final Color redup;
  final Color gelap;

  /// true = "Kurangi transparansi".
  final bool solid;

  /// Kartu berwarna container ([warna] dari colorScheme/WarnaSirkel).
  Color berwarna(Color warna) =>
      solid ? warna : warna.withValues(alpha: warna.a * alfaWarna);

  /// Kartu berwarna kuat (primary, WarnaSirkel.sorotan) dengan teks on*.
  Color pekat(Color warna) =>
      solid ? warna : warna.withValues(alpha: warna.a * alfaPekat);

  /// Bentuk kartu bersudut [radius]; [garis] mengganti garis tepinya (misalnya
  /// kartu galat).
  OutlinedBorder bentuk([
    double radius = AppSizes.radiusM,
    BorderSide garis = BorderSide.none,
  ]) => bentukSudut(BorderRadius.circular(radius), garis);

  /// Seperti [bentuk], dengan sudut yang tidak sama di setiap pojok.
  OutlinedBorder bentukSudut(
    BorderRadiusGeometry sudut, [
    BorderSide garis = BorderSide.none,
  ]) => solid
      ? RoundedRectangleBorder(borderRadius: sudut, side: garis)
      : BentukKaca(
          side: garis,
          borderRadius: sudut,
          terang: terang,
          redup: redup,
          gelap: gelap,
        );

  /// Bentuk pil atau lingkaran: tombol, chip, kolom cari.
  OutlinedBorder get kapsul => solid
      ? const StadiumBorder()
      : BentukKaca.kapsul(terang: terang, redup: redup, gelap: gelap);

  /// Latar kaca isi untuk Container yang bukan Card.
  ShapeDecoration hiasan({Color? warna, OutlinedBorder? bentuk}) =>
      ShapeDecoration(color: warna ?? kartu, shape: bentuk ?? this.bentuk());

  @override
  BahanIsi copyWith({
    Color? kartu,
    Color? bacaan,
    Color? isian,
    Color? utama,
    Color? terang,
    Color? redup,
    Color? gelap,
    bool? solid,
  }) => BahanIsi(
    kartu: kartu ?? this.kartu,
    bacaan: bacaan ?? this.bacaan,
    isian: isian ?? this.isian,
    utama: utama ?? this.utama,
    terang: terang ?? this.terang,
    redup: redup ?? this.redup,
    gelap: gelap ?? this.gelap,
    solid: solid ?? this.solid,
  );

  @override
  BahanIsi lerp(covariant ThemeExtension<BahanIsi>? other, double t) {
    if (other is! BahanIsi) return this;
    return BahanIsi(
      kartu: Color.lerp(kartu, other.kartu, t)!,
      bacaan: Color.lerp(bacaan, other.bacaan, t)!,
      isian: Color.lerp(isian, other.isian, t)!,
      utama: Color.lerp(utama, other.utama, t)!,
      terang: Color.lerp(terang, other.terang, t)!,
      redup: Color.lerp(redup, other.redup, t)!,
      gelap: Color.lerp(gelap, other.gelap, t)!,
      solid: t < 0.5 ? solid : other.solid,
    );
  }

  // 8.1c: tema yang dibuat ulang harus setara (lihat WarnaSirkel).
  @override
  bool operator ==(Object other) =>
      other is BahanIsi &&
      other.kartu == kartu &&
      other.bacaan == bacaan &&
      other.isian == isian &&
      other.utama == utama &&
      other.terang == terang &&
      other.redup == redup &&
      other.gelap == gelap &&
      other.solid == solid;

  @override
  int get hashCode =>
      Object.hash(kartu, bacaan, isian, utama, terang, redup, gelap, solid);
}

/// 9-J17: kepekatan warna isi di atas latar yang dibelokkan (AlasKaca), sebagai
/// (tengah, tepi): tepinya bening sehingga tekukannya terlihat, tengahnya pekat
/// agar teksnya terbaca.
///
/// Teks ≥ 4,5:1 di tengah dan juga 12 px dari tepi, tempat teks mulai, di atas
/// sampul & busur cincin mana pun (diuji di jelajah_test). Yang belum cukup
/// dinaikkan di TENGAH, bukan di tepinya: kartu terang 0,50 → 0,59 dan tombol
/// primary terang 0,86 → 0,93.
enum RagamKaca {
  kartu(terang: (0.59, 0.16), gelap: (0.52, 0.16)),

  /// Kartu & tombol primary, isinya onPrimary/onSorotan.
  utama(terang: (0.93, 0.60), gelap: (0.86, 0.60)),

  /// Kartu berwarna container, isinya pasangan on*-nya.
  warna(terang: (0.62, 0.34), gelap: (0.62, 0.34)),

  /// Tombol garis, tombol teks, dan pil: sempit, jadi tepinya lebih pekat.
  sekunder(terang: (0.60, 0.45), gelap: (0.60, 0.45)),

  /// Wadah tab & tombol ikon: rata, tanpa peralihan. Tidak untuk teks primary.
  isian(terang: (0.45, 0.45), gelap: (0.45, 0.45)),

  /// Lembar teks panjang (Pembaca).
  bacaan(terang: (0.78, 0.40), gelap: (0.78, 0.40));

  const RagamKaca({required this.terang, required this.gelap});

  /// (tengah, tepi) di tema terang & gelap.
  final (double, double) terang;
  final (double, double) gelap;
}

/// Akses singkat: `context.kacaIsi.kartu`.
extension BahanIsiContext on BuildContext {
  /// Bahan kaca isi dari tema aktif; tema tanpa ekstensi ini (cuplikan widget
  /// di test) memakai bahan dari colorScheme-nya.
  BahanIsi get kacaIsi {
    final tema = Theme.of(this);
    return tema.extension<BahanIsi>() ?? BahanIsi.dari(tema.colorScheme);
  }
}

/// Warna label chip: [terpilih] di atas latar primary, [mati] saat nonaktif,
/// selain itu [biasa]. Kelas sendiri (bukan WidgetStateColor.resolveWith) agar
/// dua tema yang isinya sama tetap setara (8.1c).
@immutable
class WarnaLabelChip extends WidgetStateColor {
  WarnaLabelChip({
    required this.biasa,
    required this.terpilih,
    required this.mati,
  }) : super(biasa.toARGB32());

  final Color biasa;
  final Color terpilih;
  final Color mati;

  @override
  Color resolve(Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? mati
      : states.contains(WidgetState.selected)
      ? terpilih
      : biasa;

  @override
  bool operator ==(Object other) =>
      other is WarnaLabelChip &&
      other.biasa == biasa &&
      other.terpilih == terpilih &&
      other.mati == mati;

  @override
  int get hashCode => Object.hash(biasa, terpilih, mati);
}
