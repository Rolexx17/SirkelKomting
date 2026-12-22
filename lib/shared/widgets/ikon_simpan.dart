import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'isi_dari_bawah.dart';

/// Ikon bookmark beranimasi (pola gerak bersama 5-J6), dipakai Detail Sirkel
/// dan Detail Materi. Saat [disimpan] berubah karena pengguna menekan simpan:
/// ikon membal sekali, dan (9-J9) isinya mengisi dari bawah ke atas; saat
/// dihapus isinya turun lagi.
class IkonSimpan extends StatefulWidget {
  const IkonSimpan({
    super.key,
    required this.disimpan,
    this.warna,
    this.ukuran,
    this.labelSemantik,
  });

  final bool disimpan;

  /// Warna ikon; null = warna bawaan IconTheme (misalnya dari IconButton).
  final Color? warna;

  /// Ukuran ikon; null = ukuran bawaan IconTheme.
  final double? ukuran;

  /// Label pembaca layar bila ikon berdiri sendiri (bukan di dalam tombol bertooltip).
  final String? labelSemantik;

  @override
  State<IkonSimpan> createState() => _IkonSimpanState();
}

class _IkonSimpanState extends State<IkonSimpan> {
  bool _membesar = false;

  static const _skalaDenyut = 1.25;

  @override
  void didUpdateWidget(IkonSimpan lama) {
    super.didUpdateWidget(lama);
    // Status simpan berubah → denyut sekali.
    if (lama.disimpan != widget.disimpan) _membesar = true;
  }

  @override
  Widget build(BuildContext context) {
    final durasi = AppMotion.durasi(context, AppMotion.panjang);
    // Animasi dimatikan: tanpa denyut sama sekali (skala tetap 1), sehingga
    // onEnd tidak terpanggil di tengah pembaruan widget.
    if (durasi == Duration.zero) _membesar = false;
    Widget ikon(IconData data) => Icon(
      data,
      color: widget.warna,
      size: widget.ukuran,
      semanticLabel: widget.labelSemantik,
    );
    // Umpan balik: ikon membesar lalu kembali saat simpan diubah. 8-J3: kurva
    // pegas (memantul sedikit) dan sedikit lebih lama agar terasa.
    return AnimatedScale(
      scale: _membesar ? _skalaDenyut : 1,
      duration: durasi,
      curve: AppMotion.kurvaPegas,
      onEnd: () {
        if (_membesar && mounted) setState(() => _membesar = false);
      },
      child: IsiDariBawah(
        terisi: widget.disimpan,
        kosong: ikon(Icons.bookmark_border),
        isi: ikon(Icons.bookmark),
      ),
    );
  }
}
