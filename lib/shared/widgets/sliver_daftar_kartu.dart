import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';

/// 9-J5: daftar kartu sliver untuk Jelajah dan Simpanan.
/// - 1 kolom (HP potret): tinggi setiap kartu mengikuti isinya, tanpa ruang
///   kosong di bawah isi.
/// - ≥ 2 kolom: semua kartu setinggi [tinggiSel], sehingga baris rata.
///
/// Kedua susunan memakai struktur widget yang sama (baris berisi [kolom] kartu),
/// jadi induk kartu tetap stabil saat jumlah kolom berubah (rotasi layar).
/// Kartu pertama Jelajah memuat GlobalKey tur; menggantinya dari SliverList ke
/// SliverGrid akan memindahkan kunci itu ke induk lain dalam satu frame.
class SliverDaftarKartu extends StatelessWidget {
  const SliverDaftarKartu({
    super.key,
    required this.kolom,
    required this.tinggiSel,
    required this.jumlah,
    required this.bangun,
  });

  final int kolom;

  /// Tinggi kartu bila [kolom] ≥ 2 (diabaikan di 1 kolom).
  final double tinggiSel;
  final int jumlah;
  final IndexedWidgetBuilder bangun;

  @override
  Widget build(BuildContext context) {
    final baris = (jumlah / kolom).ceil();
    final satuKolom = kolom == 1;
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, b) {
        final awal = b * kolom;
        return Padding(
          padding: EdgeInsets.only(bottom: b < baris - 1 ? AppSizes.m : 0),
          child: SizedBox(
            height: satuKolom ? null : tinggiSel,
            child: Row(
              crossAxisAlignment: satuKolom
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.stretch,
              spacing: AppSizes.m,
              children: [
                for (var i = awal; i < awal + kolom; i++)
                  Expanded(
                    child: i < jumlah
                        ? bangun(context, i)
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
        );
      }, childCount: baris),
    );
  }
}
