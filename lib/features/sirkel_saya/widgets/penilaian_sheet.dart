import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../data/dummy/dummy_data.dart';
import '../../../data/models/sesi.dart';
import '../sirkel_saya_strings.dart';

/// Membuka sheet penilaian mentor untuk [sesi] yang sudah selesai:
/// 5 bintang (wajib) dan komentar opsional. Mengembalikan true bila terkirim.
Future<bool?> showPenilaianSheet(BuildContext context, {required Sesi sesi}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    builder: (_) => _PenilaianSheet(sesi: sesi),
  );
}

class _PenilaianSheet extends StatefulWidget {
  const _PenilaianSheet({required this.sesi});

  final Sesi sesi;

  @override
  State<_PenilaianSheet> createState() => _PenilaianSheetState();
}

class _PenilaianSheetState extends State<_PenilaianSheet> {
  final _komentar = TextEditingController();

  /// 0 = belum memilih bintang (tombol Kirim nonaktif).
  int _bintang = 0;

  static const _jumlahBintang = 5;
  static const _maksKomentar = 200;
  static const _ukuranBintang = 40.0;

  @override
  void dispose() {
    _komentar.dispose();
    super.dispose();
  }

  void _kirim() {
    DummyData.beriPenilaian(
      sesi: widget.sesi,
      bintang: _bintang,
      komentar: _komentar.text,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(SirkelSayaStrings.terimaKasihPenilaian)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sirkel = DummyData.cariSirkel(widget.sesi.sirkelId);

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
          Text(SirkelSayaStrings.beriNilaiJudul, style: text.titleLarge),
          if (sirkel != null)
            Text(
              '${sirkel.mataKuliah} · ${sirkel.mentor.nama}',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          const SizedBox(height: AppSizes.m),
          // Bintang 1–5: semua bintang sampai yang diketuk ikut terisi.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= _jumlahBintang; i++)
                IconButton(
                  iconSize: _ukuranBintang,
                  tooltip: SirkelSayaStrings.labelBintang(i),
                  onPressed: () => setState(() => _bintang = i),
                  icon: Icon(
                    i <= _bintang ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: i <= _bintang ? scheme.tertiary : scheme.outline,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.m),
          TextField(
            controller: _komentar,
            maxLength: _maksKomentar,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: SirkelSayaStrings.komentarOpsional,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSizes.m),
          FilledButton(
            onPressed: _bintang == 0 ? null : _kirim,
            child: const Text(SirkelSayaStrings.kirim),
          ),
        ],
      ),
    );
  }
}
