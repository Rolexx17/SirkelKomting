import 'package:flutter/material.dart';

import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kaca_cair.dart';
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
/// di jelajah_test). "Kurangi transparansi" ([solid]): semua lapisan solid,
/// tanpa tepi cahaya & bayangan.
@immutable
class BahanIsi extends ThemeExtension<BahanIsi> {
  const BahanIsi({
    required this.kartu,
    required this.bacaan,
    required this.isian,
    required this.utama,
    required this.terang,
    required this.kilau,
    required this.terangUtama,
    required this.kilauUtama,
    required this.solid,
  });

  factory BahanIsi.dari(ColorScheme scheme, {bool solid = false}) {
    final (terang, kilau) = CahayaKaca.warna(scheme.brightness);
    final (terangUtama, kilauUtama) = CahayaKaca.warna(
      scheme.brightness,
      utama: true,
    );
    if (solid) {
      return BahanIsi(
        kartu: scheme.surfaceContainerLow,
        bacaan: scheme.surface,
        isian: scheme.surfaceContainerHigh,
        utama: scheme.primary,
        terang: terang,
        kilau: kilau,
        terangUtama: terangUtama,
        kilauUtama: kilauUtama,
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
      kilau: kilau,
      terangUtama: terangUtama,
      kilauUtama: kilauUtama,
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

  /// Warna garis tepi & kilaunya, lihat [CahayaKaca.warna].
  final Color terang;
  final Color kilau;

  /// Sama, untuk kaca berwarna primary & sorotan.
  final Color terangUtama;
  final Color kilauUtama;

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
      : BentukKaca(side: garis, borderRadius: sudut, terang: terang);

  /// Bentuk pil atau lingkaran: tombol, chip, kolom cari.
  OutlinedBorder get kapsul =>
      solid ? const StadiumBorder() : BentukKaca.kapsul(terang: terang);

  /// 9-J18: [bentuk] & [kapsul] untuk kaca berwarna primary atau sorotan: garis
  /// putihnya lebih redup.
  OutlinedBorder bentukUtama(double radius) => solid
      ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))
      : BentukKaca(
          borderRadius: BorderRadius.circular(radius),
          terang: terangUtama,
        );
  OutlinedBorder get kapsulUtama =>
      solid ? const StadiumBorder() : BentukKaca.kapsul(terang: terangUtama);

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
    Color? kilau,
    Color? terangUtama,
    Color? kilauUtama,
    bool? solid,
  }) => BahanIsi(
    kartu: kartu ?? this.kartu,
    bacaan: bacaan ?? this.bacaan,
    isian: isian ?? this.isian,
    utama: utama ?? this.utama,
    terang: terang ?? this.terang,
    kilau: kilau ?? this.kilau,
    terangUtama: terangUtama ?? this.terangUtama,
    kilauUtama: kilauUtama ?? this.kilauUtama,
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
      kilau: Color.lerp(kilau, other.kilau, t)!,
      terangUtama: Color.lerp(terangUtama, other.terangUtama, t)!,
      kilauUtama: Color.lerp(kilauUtama, other.kilauUtama, t)!,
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
      other.kilau == kilau &&
      other.terangUtama == terangUtama &&
      other.kilauUtama == kilauUtama &&
      other.solid == solid;

  @override
  int get hashCode => Object.hash(
    kartu,
    bacaan,
    isian,
    utama,
    terang,
    kilau,
    terangUtama,
    kilauUtama,
    solid,
  );
}

/// 9-J17: kepekatan warna isi di atas latar yang dibelokkan (AlasKaca), sebagai
/// (tengah, tepi): tepinya lebih bening sehingga tekukannya terlihat, tengahnya
/// pekat agar teksnya terbaca.
///
/// 9-J18: tepinya jauh lebih dekat ke tengahnya daripada sebelumnya, dan naiknya
/// perlahan (KacaIsi.kepekatan): selisih besar terlihat sebagai pita pucat di
/// sekeliling kartu. Teks ≥ 4,5:1 di tengah dan juga 12 px dari tepi, tempat teks
/// mulai, di atas sampul & busur cincin mana pun (diuji di jelajah_test).
enum RagamKaca {
  kartu(terang: (0.62, 0.34), gelap: (0.54, 0.30)),

  /// Kartu & tombol primary, isinya onPrimary/onSorotan.
  utama(terang: (0.93, 0.84), gelap: (0.90, 0.80)),

  /// Kartu berwarna container, isinya pasangan on*-nya.
  warna(terang: (0.66, 0.48), gelap: (0.66, 0.48)),

  /// Tombol garis, tombol teks, dan pil: sempit, jadi tepinya lebih pekat.
  sekunder(terang: (0.66, 0.50), gelap: (0.66, 0.50)),

  /// Wadah tab & tombol ikon: rata, tanpa peralihan.
  isian(terang: (0.50, 0.50), gelap: (0.50, 0.50)),

  /// Lembar teks panjang (Pembaca).
  bacaan(terang: (0.80, 0.60), gelap: (0.80, 0.60));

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
