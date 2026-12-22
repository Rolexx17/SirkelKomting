import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import 'ketuk_mengecil.dart';
import 'teks_galat.dart';

/// 9.5 (V1): baris centang yang wajib disetujui (ketentuan di Daftar,
/// persetujuan data dan syarat & ketentuan di pengajuan mentor). Bila [galat]
/// tidak null, pesannya tampil merah di bawah centang dan ikut dibaca pembaca
/// layar sebagai petunjuk centang.
class CentangWajib extends StatelessWidget {
  const CentangWajib({
    super.key,
    required this.nilai,
    required this.judul,
    required this.onChanged,
    this.galat,
  });

  final bool nilai;

  /// Kalimat persetujuan (Text, atau Text.rich bila memuat tautan).
  final Widget judul;
  final ValueChanged<bool> onChanged;
  final String? galat;

  @override
  Widget build(BuildContext context) {
    final pesan = galat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Material transparan agar efek ketuk terlihat di atas latar kartu.
        Material(
          type: MaterialType.transparency,
          child: KetukMengecil(
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              value: nilai,
              isError: pesan != null,
              title: Semantics(hint: pesan, child: judul),
              onChanged: (v) => onChanged(v ?? false),
            ),
          ),
        ),
        if (pesan != null) TeksGalat(pesan),
      ],
    );
  }
}
