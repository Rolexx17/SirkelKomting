import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/pegas_terpilih.dart';
import 'jelajah_strings.dart';

/// 9-J5: menu pilihan tunggal bertombol radio (P11: MenuAnchor +
/// RadioMenuButton). [pembuka] membangun tombol/chip yang membuka menu.
/// Dipakai chip "Mode" & "Waktu" ([ChipMenu]) dan tombol urutan Jelajah.
/// 9-J8: menunya berlatar kaca; daftar di belakangnya terlihat buram.
class MenuPilihan extends StatelessWidget {
  const MenuPilihan({
    super.key,
    required this.pilihan,
    required this.terpilih,
    required this.onPilih,
    required this.pembuka,
  });

  /// Label setiap pilihan, urut tampil.
  final List<String> pilihan;

  /// Indeks pilihan yang sedang aktif.
  final int terpilih;
  final ValueChanged<int> onPilih;

  /// Membangun pembuka menu; `ketuk` membuka atau menutup menu.
  final Widget Function(BuildContext context, VoidCallback ketuk) pembuka;

  static const _bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusInput)),
  );

  @override
  Widget build(BuildContext context) {
    final latar = Theme.of(context).colorScheme.surface;
    return MenuAnchor(
      // Alfa 0 & tanpa padding: latar dan jaraknya digambar KacaBuram.
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(latar.withValues(alpha: 0)),
        elevation: const WidgetStatePropertyAll(0),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: const WidgetStatePropertyAll(_bentuk),
      ),
      menuChildren: [
        KacaBuram.tebal(
          varian: VarianKaca.lembar,
          bentuk: _bentuk,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, label) in pilihan.indexed)
                  KetukMengecil(
                    child: RadioMenuButton<int>(
                      value: i,
                      groupValue: terpilih,
                      onChanged: (_) => onPilih(i),
                      child: Text(label),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      builder: (context, menu, _) =>
          pembuka(context, () => menu.isOpen ? menu.close() : menu.open()),
    );
  }
}

/// 9-J5: chip bermenu. Bergaya FilterChip dengan panah di kanan; label = nilai
/// yang aktif, atau [nama] saat nilainya bawaan (pilihan pertama).
///
/// Dasar: kesesuaian kontrol — pilihan yang saling meniadakan (Mode, Waktu)
/// memakai tombol radio dalam menu, bukan beberapa chip yang tampak bisa aktif
/// bersamaan.
class ChipMenu extends StatelessWidget {
  const ChipMenu({
    super.key,
    required this.nama,
    required this.ikon,
    required this.pilihan,
    required this.terpilih,
    required this.onPilih,
  });

  /// Nama saringan, misalnya "Mode".
  final String nama;
  final IconData ikon;

  /// Pilihan pertama = nilai bawaan (tidak menyaring).
  final List<String> pilihan;
  final int terpilih;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context) {
    final aktif = terpilih > 0;
    final keterangan = JelajahStrings.namaNilai(nama, pilihan[terpilih]);
    return MenuPilihan(
      pilihan: pilihan,
      terpilih: terpilih,
      onPilih: onPilih,
      pembuka: (context, ketuk) => PegasTerpilih(
        terpilih: aktif,
        child: FilterChip(
          avatar: Icon(ikon),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Pembaca layar: "Mode: Online", bukan hanya "Online".
              Text(
                aktif ? pilihan[terpilih] : nama,
                semanticsLabel: keterangan,
              ),
              const SizedBox(width: AppSizes.xs),
              const _Panah(),
            ],
          ),
          tooltip: keterangan,
          selected: aktif,
          onSelected: (_) => ketuk(),
        ),
      ),
    );
  }
}

/// Panah penanda menu, sewarna teks chip (ikut berubah saat chip terpilih).
class _Panah extends StatelessWidget {
  const _Panah();

  static const _ukuran = 18.0;

  @override
  Widget build(BuildContext context) => Icon(
    Icons.arrow_drop_down,
    size: _ukuran,
    color: DefaultTextStyle.of(context).style.color,
  );
}
