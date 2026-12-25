import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/suara.dart';
import 'kendali_maskot.dart';
import 'reaksi_maskot.dart';

// 9.5 (V1): ATURAN TOMBOL KIRIM (berlaku untuk semua form)
// - Tombol kirim/ajukan/buat tidak dinonaktifkan karena isian kurang. Saat
//   ditekan, SEMUA galat tampil sekaligus di tempatnya (errorText kolom atau
//   [TeksGalat] di bawah bagian/centang/bintang), lalu layar digulir ke galat
//   pertama ([gulirKeGalatPertama]). Galat hilang begitu bagian itu diperbaiki.
// - Boleh nonaktif: sedang memproses, batas navigasi/stepper, tidak ada yang
//   bisa dilakukan, dan tombol status Detail Sirkel.
// Dasar: pencegahan & pemulihan galat yang jelas (heuristik Nielsen 5 & 9) —
// pengguna langsung tahu apa yang kurang, bukan menebak tombol abu-abu.

/// 9.5 (V1): teks galat untuk bagian yang bukan kolom teks (chip hari, unggahan,
/// centang, bintang, daftar pilihan). Diumumkan pembaca layar (liveRegion).
class TeksGalat extends StatelessWidget {
  const TeksGalat(this.teks, {super.key, this.rata});

  final String teks;

  /// Perataan teks; null = mengikuti arah baca.
  final TextAlign? rata;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSizes.xs),
        child: Text(
          teks,
          textAlign: rata,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

/// Posisi galat setelah digulir: ±20% dari atas area gulir, agar judul
/// bagiannya ikut terlihat.
const _posisiGalat = 0.2;

/// 9.5 (V1): menggulir ke galat pertama (urutan tampil) di dalam [akar] setelah
/// frame berikutnya. Yang dianggap galat: kolom dengan errorText dan
/// [TeksGalat]. Tidak melakukan apa pun bila tidak ada galat. 9-R16: maskot di
/// halaman itu ikut cemas. 9-J22: dan peringatannya berbunyi sekali, juga untuk
/// sandi yang salah dan jadwal bentrok di form.
void gulirKeGalatPertama(BuildContext akar) {
  WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      if (!akar.mounted) return;
      final galat = _galatPertama(akar);
      if (galat == null) return;
      gulirKeBagian(galat);
      KendaliMaskot.bersama.reaksi(ReaksiMaskot.cemas);
      Suara.putar(NadaSuara.peringatan);
    })
    ..ensureVisualUpdate();
}

/// 9-E14: menggulir ke [bagian] sebuah form, di letak yang sama dengan galat.
void gulirKeBagian(BuildContext bagian) => Scrollable.ensureVisible(
  bagian,
  alignment: _posisiGalat,
  duration: AppMotion.durasi(bagian, AppMotion.sedang),
  curve: AppMotion.kurva,
);

Element? _galatPertama(BuildContext akar) {
  Element? hasil;
  void cari(Element elemen) {
    if (hasil != null) return;
    final widget = elemen.widget;
    if (widget is TeksGalat ||
        (widget is InputDecorator && widget.decoration.errorText != null)) {
      hasil = elemen;
      return;
    }
    elemen.visitChildren(cari);
  }

  akar.visitChildElements(cari);
  return hasil;
}
