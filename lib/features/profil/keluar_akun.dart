import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../routes/app_routes.dart';
import '../../shared/widgets/dialog_sirkel.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../state/auth_provider.dart';
import 'profil_strings.dart';

/// P14: AlertDialog konfirmasi keluar akun, dipakai Profil dan Drawer.
/// "Keluar" berwarna error. Bila dikonfirmasi: kembali ke halaman Masuk
/// (seluruh riwayat navigasi dihapus) lalu AuthProvider.keluar().
/// Mengembalikan true bila pengguna benar-benar keluar.
Future<bool> konfirmasiKeluarAkun(BuildContext context) async {
  const ukuranIkon = 56.0;
  final scheme = Theme.of(context).colorScheme;
  final ya = await tampilkanDialog<bool>(
    context,
    // 9-R10: konfirmasi keluar tetap lugas & cepat, tanpa pantulan.
    lugas: true,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      // 8-R3: ikon dalam lingkaran errorContainer (aksi mengakhiri sesi).
      icon: Container(
        width: ukuranIkon,
        height: ukuranIkon,
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.logout, color: scheme.onErrorContainer),
      ),
      title: const Text(ProfilStrings.keluarJudul),
      content: const Text(ProfilStrings.keluarIsi),
      actions: [
        KetukMengecil(
          child: TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(ProfilStrings.batal),
          ),
        ),
        // Aksi yang mengakhiri sesi diberi warna error (M3).
        KetukMengecil(
          child: TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(ProfilStrings.keluar),
          ),
        ),
      ],
    ),
  );
  // Ditutup dengan mengetuk di luar dialog → null, dianggap batal.
  if (ya != true || !context.mounted) return false;
  final auth = context.read<AuthProvider>();
  // pushNamedAndRemoveUntil menghapus seluruh riwayat, jadi tombol kembali di
  // Masuk tidak bisa membuka layar sebelumnya lagi setelah keluar.
  Navigator.of(context)
      .pushNamedAndRemoveUntil(AppRoutes.masuk, (route) => false);
  auth.keluar();
  return true;
}
