import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/masuk_bertahap.dart';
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

/// Halaman Ketentuan penggunaan (7-R1): poin singkat bernomor (8-R3). Dari Daftar ada
/// BarAksiBawah "Saya mengerti" (kembali dengan hasil true); dari tempat lain
/// (misalnya Tentang) cukup tombol kembali di bar judul.
class KetentuanScreen extends StatelessWidget {
  const KetentuanScreen({super.key});

  /// Key kartu bergrup berisi semua poin (dipakai test).
  static const kunciKartuPoin = ValueKey('kartu-poin-ketentuan');

  /// Diameter lingkaran nomor poin.
  static const _ukuranNomor = 32.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // P9: argumen route dibaca dari RouteSettings (pola yang sama dengan Detail).
    final argumen = ModalRoute.of(context)?.settings.arguments;
    final dariDaftar = argumen is KetentuanArgumen && argumen.dariDaftar;

    return Scaffold(
      // 9-R8: isi tergulir di belakang bar "Saya mengerti" berbahan kaca.
      extendBody: true,
      // 9-R8: judul besar ala iOS; poin-poin masuk bertahap di bawahnya.
      body: CustomScrollView(
        slivers: [
          const SliverJudulBesar(judul: AuthStrings.ketentuanJudul),
          SliverIsiHalaman(
            children: [
              Text(
                AuthStrings.ketentuanPengantar,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.s),
              // 8-R3: semua poin dalam satu kartu bergrup (sudut 24) dengan
              // pemisah warna permukaan; nomor poin dalam lingkaran
              // primaryContainer.
              KartuKaca(
                key: KetentuanScreen.kunciKartuPoin,
                child: Column(
                  children: [
                    for (final (i, (judul, isi))
                        in AuthStrings.poinKetentuan.indexed) ...[
                      if (i > 0)
                        Divider(
                          indent: AppSizes.m,
                          endIndent: AppSizes.m,
                          color: scheme.surfaceContainerHigh,
                        ),
                      ItemMasukBertahap(
                        indeks: i,
                        child: ListTile(
                          leading: Container(
                            width: _ukuranNomor,
                            height: _ukuranNomor,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: text.labelLarge?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          title: Text(
                            judul,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(isi),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: dariDaftar
          ? BarAksiBawah(
              child: KetukMengecil(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(AuthStrings.sayaMengerti),
                ),
              ),
            )
          : null,
    );
  }
}
