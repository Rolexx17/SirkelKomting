import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../state/sirkel_provider.dart';
import 'sirkel_strings.dart';

/// Membuka sheet "Laporkan sirkel": pilih alasan, keterangan opsional, lalu kirim.
/// Mengembalikan true bila laporan terkirim.
Future<bool?> showLaporanSheet(BuildContext context, String sirkelId) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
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

  static const _maksKomentar = 200;

  @override
  void dispose() {
    _komentar.dispose();
    super.dispose();
  }

  void _kirim() {
    // Lewat provider: laporan disimpan dan notifikasi "laporan diterima" ditambah.
    context.read<SirkelProvider>().laporkan(
      sirkelId: widget.sirkelId,
      alasan: _alasan!,
      komentar: _komentar.text,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(SirkelStrings.laporanTerkirim)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        AppSizes.pagePadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(SirkelStrings.laporkan, style: text.titleLarge),
          const SizedBox(height: AppSizes.xs),
          Text(
            SirkelStrings.laporkanPesan,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.s),
          // RadioGroup (Flutter ≥ 3.35) memegang pilihan; RadioListTile cukup value.
          RadioGroup<String>(
            groupValue: _alasan,
            onChanged: (a) => setState(() => _alasan = a),
            child: Column(
              children: [
                for (final a in DummyData.alasanLaporan)
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    value: a,
                    title: Text(a),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.s),
          TextField(
            controller: _komentar,
            maxLength: _maksKomentar,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: SirkelStrings.komentarOpsional,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSizes.m),
          FilledButton(
            // Aktif setelah alasan dipilih.
            onPressed: _alasan == null ? null : _kirim,
            child: const Text(SirkelStrings.kirimLaporan),
          ),
        ],
      ),
    );
  }
}
