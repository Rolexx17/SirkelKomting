import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/pulau_aksi.dart';
import '../../shared/widgets/sheet_form.dart';
import '../../shared/widgets/teks_galat.dart';
import '../../state/sirkel_provider.dart';
import 'sirkel_strings.dart';

/// Membuka sheet "Laporkan sirkel": pilih alasan, keterangan opsional, lalu kirim.
/// Mengembalikan true bila laporan terkirim.
Future<bool?> showLaporanSheet(BuildContext context, String sirkelId) {
  // Aman keyboard: kolom keterangan tetap terlihat di atas keyboard (6-J2).
  return showSheetForm<bool>(
    context,
    builder: (_) => _LaporanSheet(sirkelId: sirkelId),
  );
}

class _LaporanSheet extends StatefulWidget {
  const _LaporanSheet({required this.sirkelId});

  final String sirkelId;

  @override
  State<_LaporanSheet> createState() => _LaporanSheetState();
}

class _LaporanSheetState extends State<_LaporanSheet> {
  final _komentar = TextEditingController();
  String? _alasan;

  /// 9-J5 (V1): true setelah "Kirim laporan" ditekan tanpa alasan.
  bool _sudahKirim = false;

  static const _maksKomentar = 200;

  @override
  void dispose() {
    _komentar.dispose();
    super.dispose();
  }

  void _kirim() {
    final alasan = _alasan;
    if (alasan == null) {
      setState(() => _sudahKirim = true);
      gulirKeGalatPertama(context);
      return;
    }
    // Lewat provider: laporan disimpan dan notifikasi "laporan diterima" ditambah.
    context.read<SirkelProvider>().laporkan(
      sirkelId: widget.sirkelId,
      alasan: alasan,
      komentar: _komentar.text,
    );
    final pulau = PulauAksi.dari(context);
    Navigator.of(context).pop(true);
    pulau.tampilkan(SirkelStrings.laporanTerkirim);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SheetFormBody(
      builder: (context, padat) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(SirkelStrings.laporkan, style: text.titleLarge),
          // Saat sempit (landscape + keyboard) kalimat penjelasan disembunyikan.
          // Slot tetap ada agar urutan anak Column (dan fokus kolom) tidak bergeser.
          padat
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: AppSizes.xs),
                  child: Text(
                    SirkelStrings.laporkanPesan,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
          // Slot tetap (padat atau tidak) agar urutan anak Column tidak bergeser.
          _alasan == null && _sudahKirim
              ? const TeksGalat(SirkelStrings.alasanLaporanWajib)
              : const SizedBox.shrink(),
          const SizedBox(height: AppSizes.s),
          // RadioGroup (Flutter ≥ 3.35) memegang pilihan; RadioListTile cukup value.
          // 8-J3: pilihan alasan dalam kartu bergrup dengan pemisah.
          KartuKaca(
            child: RadioGroup<String>(
              groupValue: _alasan,
              onChanged: (a) => setState(() => _alasan = a),
              child: Column(
                children: [
                  for (final (i, a) in DummyData.alasanLaporan.indexed) ...[
                    if (i > 0)
                      Divider(
                        indent: AppSizes.m,
                        endIndent: AppSizes.m,
                        color: scheme.surfaceContainerHighest,
                      ),
                    KetukMengecil(
                      child: RadioListTile<String>(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.s,
                        ),
                        value: a,
                        title: Text(a),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.m),
          // 6-J5: kolom isian seragam (AppTextField: outlined, ikon awalan,
          // label, penghitung karakter).
          AppTextField(
            label: SirkelStrings.komentarOpsional,
            icon: Icons.notes,
            controller: _komentar,
            maxLength: _maksKomentar,
            minLines: 2,
            maxLines: 4,
          ),
          const SizedBox(height: AppSizes.m),
          KetukMengecil(
            child: FilledButton(
              onPressed: _kirim,
              child: const Text(SirkelStrings.kirimLaporan),
            ),
          ),
        ],
      ),
    );
  }
}
