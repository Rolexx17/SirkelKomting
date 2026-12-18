import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../routes/app_routes.dart';
import '../../state/auth_provider.dart';
import 'profil_strings.dart';

/// P14: AlertDialog konfirmasi keluar akun, dipakai Profil dan Drawer.
/// "Keluar" berwarna error. Bila dikonfirmasi: kembali ke halaman Masuk
/// (seluruh riwayat navigasi dihapus) lalu AuthProvider.keluar().
/// Mengembalikan true bila pengguna benar-benar keluar.
Future<bool> konfirmasiKeluarAkun(BuildContext context) async {
  final scheme = Theme.of(context).colorScheme;
  final ya = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.logout),
      title: const Text(ProfilStrings.keluarJudul),
      content: const Text(ProfilStrings.keluarIsi),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text(ProfilStrings.batal),
        ),
        // Aksi yang mengakhiri sesi diberi warna error (M3).
        TextButton(
          style: TextButton.styleFrom(foregroundColor: scheme.error),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text(ProfilStrings.keluar),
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
