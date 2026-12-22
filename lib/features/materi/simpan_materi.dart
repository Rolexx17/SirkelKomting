import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_strings.dart';
import '../../shared/widgets/pulau_aksi.dart';
import '../../state/materi_provider.dart';
import 'materi_strings.dart';

/// Menyimpan materi [id] atau menghapusnya dari simpanan, dengan umpan balik
/// yang sama di Detail materi dan menu konteks MateriCard (9-E7; pola sama
/// dengan toggleSimpanSirkel): getar ringan, lalu pulau aksi (disimpan) atau
/// SnackBar (dihapus). Menghapus bisa diurungkan (9-E2, U4), kembali ke posisinya semula di Simpanan.
void toggleSimpanMateri(BuildContext context, String id) {
  final provider = context.read<MateriProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final posisi = provider.idTersimpan.indexOf(id);
  provider.toggleSimpan(id);
  AppHaptik.ringan();
  messenger.hideCurrentSnackBar();
  // 9-C9: sama dengan toggleSimpanSirkel.
  if (provider.disimpan(id)) {
    PulauAksi.dari(context).tampilkan(MateriStrings.disimpan);
    return;
  }
  messenger.showSnackBar(
    SnackBar(
      content: const Text(MateriStrings.dihapusDariSimpanan),
      action: SnackBarAction(
        label: AppStrings.urungkan,
        // Provider global, jadi tetap aman walau layar sudah ditutup.
        onPressed: () => _urungkanHapus(provider, id, posisi),
      ),
    ),
  );
}

/// 9-E2: mengembalikan [id] ke simpanan pada [posisi] semula (diabaikan bila
/// sudah disimpan lagi, misalnya Urungkan ditekan dua kali).
void _urungkanHapus(MateriProvider provider, String id, int posisi) {
  if (provider.disimpan(id)) return;
  final ids = [...provider.idTersimpan];
  final aman = posisi < 0 || posisi > ids.length ? ids.length : posisi;
  provider.aturTersimpan(ids..insert(aman, id));
}
