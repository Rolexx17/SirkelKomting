import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';

/// 9-C17: dialog proses singkat: cincin berputar dengan [teks] di tengah
/// bawahnya, dalam kartu selebar isinya. Dibuka lewat `tampilkanDialog`;
/// pemanggilnya yang menutup dan mengatur boleh tidaknya tombol kembali.
///
/// Dasar: simetri — hanya ada satu hal untuk dilihat, jadi letaknya di tengah.
class DialogProses extends StatelessWidget {
  const DialogProses({super.key, required this.teks});

  final String teks;

  static const ukuranCincin = 40.0;
  static const lebarMin = 220.0;

  @override
  Widget build(BuildContext context) {
    // P12: CircularProgressIndicator.
    return AlertDialog(
      scrollable: true,
      constraints: const BoxConstraints(minWidth: lebarMin),
      // Jaraknya dari Padding di bawah: AlertDialog mengecilkan jarak atasnya
      // sendiri saat huruf sistem besar, sehingga atas & bawah tidak sama.
      contentPadding: EdgeInsets.zero,
      content: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: ukuranCincin,
              child: CircularProgressIndicator(),
            ),
            const SizedBox(height: AppSizes.m),
            Text(
              teks,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
