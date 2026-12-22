import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_strings.dart';
import '../../shared/widgets/pulau_aksi.dart';
import '../../state/sirkel_provider.dart';
import 'sirkel_strings.dart';

/// Menyimpan sirkel [id] atau menghapusnya dari simpanan, dengan umpan balik
/// yang sama di Detail Sirkel dan menu konteks SirkelCard (9-J7): getar ringan,
/// lalu pulau aksi (disimpan) atau SnackBar ber-Urungkan (dihapus). Menghapus bisa diurungkan (9-J2; tanpa dark pattern: aksi
/// merugikan mudah dibatalkan), kembali ke posisinya semula di Simpanan.
void toggleSimpanSirkel(BuildContext context, String id) {
  final provider = context.read<SirkelProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final posisi = provider.idTersimpan.indexOf(id);
  provider.toggleSimpan(id);
  AppHaptik.ringan();
  messenger.hideCurrentSnackBar();
  // 9-C9: berhasil tanpa aksi lanjutan → pulau aksi; yang bisa diurungkan
  // tetap SnackBar (P14).
  if (provider.disimpan(id)) {
    PulauAksi.dari(context).tampilkan(SirkelStrings.disimpan);
    return;
  }
  messenger.showSnackBar(
    SnackBar(
      content: const Text(SirkelStrings.dihapusDariSimpanan),
      action: SnackBarAction(
        label: AppStrings.urungkan,
        // Provider global, jadi tetap aman walau layar sudah ditutup.
        onPressed: () => _urungkanHapus(provider, id, posisi),
      ),
    ),
  );
}

/// 9-J2: mengembalikan [id] ke simpanan pada [posisi] semula (diabaikan bila
/// sudah disimpan lagi, misalnya Urungkan ditekan dua kali).
void _urungkanHapus(SirkelProvider provider, String id, int posisi) {
  if (provider.disimpan(id)) return;
  final ids = [...provider.idTersimpan];
  final aman = posisi < 0 || posisi > ids.length ? ids.length : posisi;
  provider.aturTersimpan(ids..insert(aman, id));
}
