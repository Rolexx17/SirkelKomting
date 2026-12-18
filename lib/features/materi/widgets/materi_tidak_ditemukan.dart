import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../shell/main_shell.dart';
import '../materi_strings.dart';

/// Halaman "Materi tidak ditemukan" untuk Detail Materi dan Pembaca (7-E4):
/// AppBar berjudul + EmptyState dengan aksi "Kembali ke Ruang Materi".
class MateriTidakDitemukan extends StatelessWidget {
  const MateriTidakDitemukan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(MateriStrings.judulDetail)),
      // Bisa digulir agar aksi tetap terjangkau di HP landscape 915×412
      // (Pixel 8).
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: EmptyState(
            title: MateriStrings.tidakDitemukan,
            message: MateriStrings.tidakDitemukanPesan,
            // Menutup Detail/Pembaca lalu kembali ke tab Materi (filter tetap);
            // tanpa MainShell di bawahnya: kembali satu halaman atau diganti
            // MainShell di tab Materi.
            action: OutlinedButton(
              onPressed: () => MainShell.kembaliKeShell(
                context,
                (shell) => shell.pindahTab(MainShell.tabMateri),
                tabCadangan: MainShell.tabMateri,
              ),
              child: const Text(MateriStrings.kembaliKeRuangMateri),
            ),
          ),
        ),
      ),
    );
  }
}
