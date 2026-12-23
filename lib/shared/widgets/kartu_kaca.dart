import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import 'alas_kaca.dart';
import 'kaca_isi.dart';

/// 9-E16: kartu aplikasi: Card Material (P4) yang alasnya membelokkan latar
/// halaman ([AlasKaca]). Dipakai sebagai pengganti Card di semua layar.
///
/// Latar & tepi cahaya Card tetap digambar Card itu sendiri, jadi tanpa lensa
/// (di sheet, di dalam kartu lain, "Kurangi transparansi") kartunya sama dengan
/// sebelumnya. Isinya berjarak paling sedikit 12 dari tepi, karena tepinya
/// bening.
///
/// Dasar: Apple HIG (Liquid Glass) — bentuk yang menekuk di tepi menunjukkan
/// kartu itu lapisan di atas latarnya, tanpa bayangan.
class KartuKaca extends StatelessWidget {
  const KartuKaca({
    super.key,
    this.ragam = RagamKaca.kartu,
    this.color,
    this.shape,
    this.margin,
    required this.child,
  });

  final RagamKaca ragam;

  /// Dari `context.kacaIsi`; null = warna CardTheme.
  final Color? color;

  /// null = bentuk CardTheme (sudut 24).
  final ShapeBorder? shape;
  final EdgeInsetsGeometry? margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bahan = context.kacaIsi;
    final tema = CardTheme.of(context);
    return Card(
      color: color,
      shape: shape,
      margin: margin,
      child: AlasKaca(
        ragam: ragam,
        warna: color ?? tema.color ?? bahan.kartu,
        bentuk: shape ?? tema.shape ?? bahan.bentuk(),
        bertinta: true,
        // Baris bertiga baris teks (ListTile) juga berjarak 12, bukan 8.
        child: ListTileTheme.merge(
          minVerticalPadding: AppSizes.sm,
          child: child,
        ),
      ),
    );
  }
}

/// 9-E16: Container berhiasan kaca isi ([BahanIsi.hiasan]) dengan alas yang
/// sama seperti [KartuKaca]: kartu sorotan, lembar bacaan, pil, dan wadah tab.
class WadahKaca extends StatelessWidget {
  const WadahKaca({
    super.key,
    this.ragam = RagamKaca.kartu,
    this.warna,
    this.bentuk,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  final RagamKaca ragam;

  /// Dari `context.kacaIsi`; null = [BahanIsi.kartu].
  final Color? warna;

  /// null = persegi bersudut 24.
  final OutlinedBorder? bentuk;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bahan = context.kacaIsi;
    final bentuknya = bentuk ?? bahan.bentuk();
    // P5: Container berhias. Padding-nya di dalam alas, agar alasnya selebar
    // hiasannya.
    return Container(
      decoration: bahan.hiasan(warna: warna, bentuk: bentuknya),
      child: AlasKaca(
        ragam: ragam,
        warna: warna ?? bahan.kartu,
        bentuk: bentuknya,
        gambarTepi: true,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// 9-E16: alas kaca tombol, dipasang sekali di AppTheme lewat
/// `ButtonStyle.backgroundBuilder` sehingga berlaku untuk semua tombol.
///
/// Fungsi statis (bukan closure): dua tema yang dibuat dengan nilai yang sama
/// harus tetap setara (pelajaran 8.1c).
abstract final class AlasTombol {
  /// FilledButton.
  static Widget utama(
    BuildContext context,
    Set<WidgetState> keadaan,
    Widget? child,
  ) => _alas(
    context,
    keadaan,
    child,
    ragam: RagamKaca.utama,
    warna: context.kacaIsi.utama,
    gaya: FilledButtonTheme.of(context).style,
  );

  /// OutlinedButton & TextButton.
  static Widget sekunder(
    BuildContext context,
    Set<WidgetState> keadaan,
    Widget? child,
  ) => _alas(
    context,
    keadaan,
    child,
    ragam: RagamKaca.sekunder,
    warna: context.kacaIsi.kartu,
    gaya: OutlinedButtonTheme.of(context).style,
  );

  /// IconButton berlatar kaca isian (lonceng, filter Jelajah).
  static Widget ikon(
    BuildContext context,
    Set<WidgetState> keadaan,
    Widget? child,
  ) => _alas(
    context,
    keadaan,
    child,
    ragam: RagamKaca.isian,
    warna: context.kacaIsi.isian,
    gaya: IconButtonTheme.of(context).style,
  );

  /// TombolProses: tombol utama yang [bentuk]-nya sedang menyusut. [sibuk]:
  /// tombolnya tidak bisa ditekan, tetapi tampil aktif.
  static ButtonLayerBuilder proses(
    OutlinedBorder bentuk, {
    bool sibuk = false,
  }) =>
      (context, keadaan, child) => _alas(
        context,
        keadaan,
        child,
        ragam: RagamKaca.utama,
        warna: context.kacaIsi.utama,
        gaya: FilledButtonTheme.of(context).style,
        bentuk: bentuk,
        sibuk: sibuk,
      );

  static Widget _alas(
    BuildContext context,
    Set<WidgetState> keadaan,
    Widget? child, {
    required RagamKaca ragam,
    required Color warna,
    required ButtonStyle? gaya,
    OutlinedBorder? bentuk,
    bool sibuk = false,
  }) {
    final isi = child ?? const SizedBox.shrink();
    if (!KacaIsi.diizinkan) return isi;
    // SnackBar punya latarnya sendiri di atas halaman.
    if (context.findAncestorWidgetOfExactType<SnackBar>() != null) return isi;
    return AlasKaca(
      ragam: ragam,
      warna: warna,
      bentuk: bentuk ?? context.kacaIsi.kapsul,
      aktif: sibuk || !keadaan.contains(WidgetState.disabled),
      gambarTepi: true,
      // Lapisan tekan bawaan tombol tergambar di balik alas ini.
      lapisan:
          gaya?.overlayColor?.resolve(keadaan) ?? warna.withValues(alpha: 0),
      child: isi,
    );
  }
}
