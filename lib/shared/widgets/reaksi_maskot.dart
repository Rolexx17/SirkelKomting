import 'package:flutter/widgets.dart';

import 'maskot_sirkel.dart' show EfekMaskot, RautMaskot;

/// 9-R16: reaksi kecil maskot di rumahnya terhadap yang dilakukan pengguna,
/// selama `AppMotion.reaksi`, lalu ia kembali diam sendiri. Dimulai lewat satu
/// pintu: `KendaliMaskot.bersama.reaksi(…)`.
///
/// Dasar: umpan balik sekilas (Apple HIG) — menemani, tidak pernah menahan
/// sentuhan atau menunda aksinya.
enum ReaksiMaskot {
  /// Matanya mengikuti arah gulir.
  gulir(RautMaskot.diam),

  /// Menoleh ke tab yang baru dibuka.
  pindahTab(RautMaskot.diam),

  /// Melihat ke indikator tarik-segarkan, lalu senang setelah selesai.
  segarkan(RautMaskot.diam),
  segar(RautMaskot.senang),

  /// Melirik ke kolom cari yang sedang diketik.
  cari(RautMaskot.penasaran),

  /// Daftar kartu sudah digulir, lalu didiamkan.
  bingung(RautMaskot.penasaran, efek: EfekMaskot.tanya),

  /// Disentuh selagi tidur.
  terbangun(RautMaskot.kaget),

  /// Ditekan lama.
  kaget(RautMaskot.kaget, pasif: false),

  /// Isian form atau sandi yang salah.
  cemas(
    RautMaskot.cemas,
    efek: EfekMaskot.keringat,
    pasif: false,
    penting: true,
  ),

  /// Gabung, materi tuntas, sirkel terbit.
  bangga(
    RautMaskot.bangga,
    efek: EfekMaskot.percikan,
    pasif: false,
    penting: true,
    ditahan: true,
  );

  const ReaksiMaskot(
    this.raut, {
    this.efek,
    this.pasif = true,
    this.penting = false,
    this.ditahan = false,
  });

  /// [RautMaskot.diam] = raut diamnya sendiri, hanya matanya yang bergerak.
  final RautMaskot raut;
  final EfekMaskot? efek;

  /// true = hanya menemani: tidak ada di mode Kurangi & dengan pembaca layar.
  final bool pasif;

  /// true = menyela reaksi lain dan mata yang sedang ditutup.
  final bool penting;

  /// true = bila rumahnya sedang tertutup, ditunggu selama
  /// `AppMotion.tahanReaksi`. Yang lain langsung dibuang: menyampaikannya
  /// terlambat justru membingungkan (cemas setelah isiannya dibetulkan).
  final bool ditahan;

  /// true = [baru] boleh meneruskan reaksi ini sebelum waktunya habis: yang sama
  /// (mengetik terus, menggulir terus), atau lanjutannya.
  bool diteruskan(ReaksiMaskot baru) =>
      (baru == this && baru.pasif) || (this == segarkan && baru == segar);
}

/// 9-R16: tampilan maskot di rumahnya pada satu saat.
@immutable
class TampilanMaskot {
  const TampilanMaskot({
    this.raut = RautMaskot.diam,
    this.efek,
    this.lirik = Offset.zero,
  });

  static const biasa = TampilanMaskot();

  final RautMaskot raut;
  final EfekMaskot? efek;

  /// Arah mata (vektor satuan); Offset.zero = ke sentuhan terakhir.
  final Offset lirik;

  @override
  bool operator ==(Object other) =>
      other is TampilanMaskot &&
      other.raut == raut &&
      other.efek == efek &&
      other.lirik == lirik;

  @override
  int get hashCode => Object.hash(raut, efek, lirik);

  @override
  String toString() => 'TampilanMaskot(${raut.name}, ${efek?.name}, $lirik)';
}
