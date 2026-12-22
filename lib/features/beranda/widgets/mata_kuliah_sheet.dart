import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/masuk_bertahap.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../state/auth_provider.dart';
import '../../jelajah/aksi_mata_kuliah.dart';
import '../beranda_strings.dart';

/// Pilihan di sheet mata kuliah; dijalankan Beranda setelah sheet ditutup.
sealed class PilihanMataKuliah {
  const PilihanMataKuliah();
}

/// "Lihat sirkel (N)": Jelajah dengan filter mata kuliah.
class LihatSirkel extends PilihanMataKuliah {
  const LihatSirkel();
}

/// "Lihat materi": tab Materi dengan mata kuliah itu terpilih.
class LihatMateri extends PilihanMataKuliah {
  const LihatMateri();
}

/// "Jelajahi sirkel lain": Jelajah tanpa filter.
class JelajahiSirkelLain extends PilihanMataKuliah {
  const JelajahiSirkelLain();
}

/// Aksi tambahan sesuai peran (Jadi mentor / Tambah mata kuliah / Buat sirkel).
class AksiPeran extends PilihanMataKuliah {
  const AksiPeran(this.aksi);

  final AksiMataKuliah aksi;
}

/// 7-C1: sheet kartu "Mata kuliahmu". Berisi "Lihat sirkel (N)" dan "Lihat
/// materi"; tile berjumlah 0 nonaktif. Bila keduanya 0: pesan singkat, aksi
/// utama "Jelajahi sirkel lain", dan aksi tambahan sesuai peran (helper yang
/// sama dengan EmptyState Jelajah). Mengembalikan pilihan pengguna; null bila
/// sheet ditutup.
Future<PilihanMataKuliah?> showMataKuliahSheet(
  BuildContext context, {
  required String mataKuliah,
  required int jumlahSirkel,
  required int jumlahMateri,
}) {
  return showSheetIsi<PilihanMataKuliah>(
    context,
    builder: (_) => _MataKuliahSheet(
      mataKuliah: mataKuliah,
      jumlahSirkel: jumlahSirkel,
      jumlahMateri: jumlahMateri,
    ),
  );
}

class _MataKuliahSheet extends StatelessWidget {
  const _MataKuliahSheet({
    required this.mataKuliah,
    required this.jumlahSirkel,
    required this.jumlahMateri,
  });

  final String mataKuliah;
  final int jumlahSirkel;
  final int jumlahMateri;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final kosong = jumlahSirkel == 0 && jumlahMateri == 0;
    void pilih(PilihanMataKuliah p) => Navigator.of(context).pop(p);

    final aksi = kosong
        ? aksiMataKuliah(context.read<AuthProvider>(), mataKuliah)
        : null;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.l,
          0,
          AppSizes.l,
          AppSizes.l,
        ),
        child: bertahapkan(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(mataKuliah, style: text.titleLarge),
              const SizedBox(height: AppSizes.s),
              if (kosong) ...[
                Text(
                  BerandaStrings.mataKuliahKosongPesan,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                // Tanpa jalan buntu: aksi utama OutlinedButton, tambahan TextButton.
                KetukMengecil(
                  child: OutlinedButton(
                    onPressed: () => pilih(const JelajahiSirkelLain()),
                    child: const Text(BerandaStrings.jelajahiSirkelLain),
                  ),
                ),
                if (aksi != null) ...[
                  const SizedBox(height: AppSizes.xs),
                  KetukMengecil(
                    child: TextButton(
                      onPressed: () => pilih(AksiPeran(aksi)),
                      child: Text(labelAksiMataKuliah(aksi)),
                    ),
                  ),
                ],
              ] else ...[
                // 8-C2: dua pilihan dalam satu kartu bergrup (sudut 24), ikon
                // dalam lingkaran tonal.
                Material(
                  color: scheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      KetukMengecil(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.m,
                          ),
                          leading: const _IkonTonal(Icons.groups_outlined),
                          title: Text(BerandaStrings.lihatSirkel(jumlahSirkel)),
                          subtitle: jumlahSirkel == 0
                              ? const Text(BerandaStrings.belumAdaSirkel)
                              : null,
                          trailing: const Icon(Icons.chevron_right),
                          enabled: jumlahSirkel > 0,
                          onTap: () => pilih(const LihatSirkel()),
                        ),
                      ),
                      Divider(
                        height: 1,
                        indent: AppSizes.m,
                        endIndent: AppSizes.m,
                        color: scheme.surfaceContainerHigh,
                      ),
                      KetukMengecil(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.m,
                          ),
                          leading: const _IkonTonal(Icons.menu_book_outlined),
                          title: const Text(BerandaStrings.lihatMateri),
                          subtitle: jumlahMateri == 0
                              ? const Text(BerandaStrings.belumAdaMateri)
                              : null,
                          trailing: const Icon(Icons.chevron_right),
                          enabled: jumlahMateri > 0,
                          onTap: () => pilih(const LihatMateri()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikon pilihan sheet di dalam lingkaran primaryContainer (8-C2).
class _IkonTonal extends StatelessWidget {
  const _IkonTonal(this.ikon);

  final IconData ikon;

  static const _ukuran = 40.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: _ukuran,
      height: _ukuran,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(ikon, color: scheme.onPrimaryContainer),
    );
  }
}
