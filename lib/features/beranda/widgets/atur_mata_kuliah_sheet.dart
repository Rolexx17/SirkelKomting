import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/teks_galat.dart';
import '../beranda_strings.dart';

/// Membuka bottom sheet "Atur mata kuliah". Mengembalikan pilihan baru (urut
/// sesuai [semua]) saat "Simpan" ditekan, atau null bila sheet ditutup begitu saja.
Future<List<String>?> showAturMataKuliahSheet(
  BuildContext context, {
  required List<String> semua,
  required List<String> terpilih,
}) {
  // 7-C5 (7.5b): showSheetPilihan = isScrollControlled + useSafeArea + drag
  // handle + lebar maks; seluruh isi bisa digulir.
  return showSheetPilihan<List<String>>(
    context,
    builder: (_) => _AturMataKuliahSheet(semua: semua, terpilih: terpilih),
  );
}

class _AturMataKuliahSheet extends StatefulWidget {
  const _AturMataKuliahSheet({required this.semua, required this.terpilih});

  final List<String> semua;
  final List<String> terpilih;

  @override
  State<_AturMataKuliahSheet> createState() => _AturMataKuliahSheetState();
}

class _AturMataKuliahSheetState extends State<_AturMataKuliahSheet> {
  late final Set<String> _pilihan = widget.terpilih.toSet();

  /// 9-C5 (V1): true setelah "Simpan" ditekan tanpa pilihan.
  bool _sudahKirim = false;

  void _ubah(String mataKuliah, bool pilih) {
    setState(() {
      if (pilih) {
        _pilihan.add(mataKuliah);
      } else {
        _pilihan.remove(mataKuliah);
      }
    });
  }

  /// 9-C5 (V1): tanpa pilihan → galat di bawah chip, sheet tetap terbuka.
  void _simpan() {
    if (_pilihan.isEmpty) {
      setState(() => _sudahKirim = true);
      gulirKeGalatPertama(context);
      return;
    }
    Navigator.of(context).pop([
      for (final mk in widget.semua)
        if (_pilihan.contains(mk)) mk,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // Gulir & SafeArea bawah disediakan showSheetPilihan.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.tepiPermukaan,
        0,
        AppSizes.tepiPermukaan,
        AppSizes.tepiPermukaan,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(BerandaStrings.aturJudul, style: text.titleLarge),
          const SizedBox(height: AppSizes.xs),
          Text(
            BerandaStrings.aturPesan,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.m),
          // P6: Wrap memindahkan chip ke baris baru bila tidak muat.
          Wrap(
            spacing: AppSizes.s,
            runSpacing: AppSizes.s,
            children: [
              for (final mk in widget.semua)
                KetukMengecil(
                  child: FilterChip(
                    label: Text(mk),
                    selected: _pilihan.contains(mk),
                    onSelected: (pilih) => _ubah(mk, pilih),
                  ),
                ),
            ],
          ),
          if (_sudahKirim && _pilihan.isEmpty)
            const TeksGalat(BerandaStrings.aturWajib),
          const SizedBox(height: AppSizes.xl),
          KetukMengecil(
            child: FilledButton(
              onPressed: _simpan,
              child: const Text(BerandaStrings.simpan),
            ),
          ),
        ],
      ),
    );
  }
}
