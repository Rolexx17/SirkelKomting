import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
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
  return showModalBottomSheet<PilihanMataKuliah>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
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
        child: Column(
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
              OutlinedButton(
                onPressed: () => pilih(const JelajahiSirkelLain()),
                child: const Text(BerandaStrings.jelajahiSirkelLain),
              ),
              if (aksi != null) ...[
                const SizedBox(height: AppSizes.xs),
                TextButton(
                  onPressed: () => pilih(AksiPeran(aksi)),
                  child: Text(labelAksiMataKuliah(aksi)),
                ),
              ],
            ] else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.groups_outlined),
                title: Text(BerandaStrings.lihatSirkel(jumlahSirkel)),
                subtitle: jumlahSirkel == 0
                    ? const Text(BerandaStrings.belumAdaSirkel)
                    : null,
                trailing: const Icon(Icons.chevron_right),
                enabled: jumlahSirkel > 0,
                onTap: () => pilih(const LihatSirkel()),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.menu_book_outlined),
                title: const Text(BerandaStrings.lihatMateri),
                subtitle: jumlahMateri == 0
                    ? const Text(BerandaStrings.belumAdaMateri)
                    : null,
                trailing: const Icon(Icons.chevron_right),
                enabled: jumlahMateri > 0,
                onTap: () => pilih(const LihatMateri()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
