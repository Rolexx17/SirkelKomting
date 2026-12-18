import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import 'auth_strings.dart';

/// Argumen route Ketentuan penggunaan. [dariDaftar] true = dibuka dari
/// Daftar, sehingga halaman menampilkan tombol "Saya mengerti".
class KetentuanArgumen {
  const KetentuanArgumen({this.dariDaftar = false});

  final bool dariDaftar;
}

/// Membuka Ketentuan dari Daftar; true bila pengguna mengetuk "Saya mengerti".
Future<bool> bukaKetentuanDariDaftar(BuildContext context) async {
  // pushNamed TANPA parameter tipe: tabel `routes` selalu membuat
  // MaterialPageRoute<dynamic>, jadi pushNamed<bool> akan gagal saat cast.
  final hasil = await Navigator.of(context).pushNamed(
    AppRoutes.ketentuan,
    arguments: const KetentuanArgumen(dariDaftar: true),
  );
  return hasil == true;
}

/// Halaman Ketentuan penggunaan (7-R1): poin singkat berikon. Dari Daftar ada
/// BarAksiBawah "Saya mengerti" (kembali dengan hasil true); dari tempat lain
/// (misalnya Tentang) cukup tombol kembali di AppBar.
class KetentuanScreen extends StatelessWidget {
  const KetentuanScreen({super.key});

  /// Ikon tiap poin, urutannya sama dengan [AuthStrings.poinKetentuan].
  static const _ikon = [
    Icons.school_outlined,
    Icons.badge_outlined,
    Icons.volunteer_activism_outlined,
    Icons.handshake_outlined,
    Icons.location_on_outlined,
    Icons.flag_outlined,
    Icons.lock_outline,
    Icons.block,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // P9: argumen route dibaca dari RouteSettings (pola yang sama dengan Detail).
    final argumen = ModalRoute.of(context)?.settings.arguments;
    final dariDaftar = argumen is KetentuanArgumen && argumen.dariDaftar;

    return Scaffold(
      appBar: AppBar(title: const Text(AuthStrings.ketentuanJudul)),
      body: SafeArea(
        top: false,
        // Bila ada BarAksiBawah, area aman bawah sudah diurus bar itu.
        bottom: !dariDaftar,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              children: [
                Text(
                  AuthStrings.ketentuanPengantar,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.s),
                for (final (i, (judul, isi))
                    in AuthStrings.poinKetentuan.indexed)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(_ikon[i], color: scheme.primary),
                    title: Text(judul),
                    subtitle: Text(isi),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: dariDaftar
          ? BarAksiBawah(
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(AuthStrings.sayaMengerti),
              ),
            )
          : null,
    );
  }
}
