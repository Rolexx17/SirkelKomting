import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';

/// 9-C21: bahan pesan maskot, sama untuk kapsul & kartunya dan sama dari frame
/// pertama sampai terakhir ([KacaBuram.pesan]).
class KerangkaPesan extends StatelessWidget {
  const KerangkaPesan({
    super.key,
    this.kekuatan = 1,
    this.garisTepi = true,
    required this.child,
  });

  /// Lihat [KacaBuram.kekuatan].
  final double kekuatan;

  /// false selama bingkai maskot (9-R19) menempati tepinya.
  final bool garisTepi;
  final Widget child;

  @override
  Widget build(BuildContext context) => KacaBuram.pesan(
    kekuatan: kekuatan,
    garisTepi: garisTepi,
    // Gaya teks bawaan & riak tombol: lapisannya di atas Navigator.
    child: Material(type: MaterialType.transparency, child: child),
  );
}

/// 9-C21: isi kartu yang terbuka di bawah baris atas kapsulnya: [isi] lalu satu
/// [aksi]. Isi yang lebih tinggi dari layar (HP landscape, huruf besar) bisa
/// digulir, dan aksinya selalu terlihat.
///
/// Widget sendiri, karena panel pintasan maskot (9-J14) memakai kartu yang sama;
/// isinya hanya tombol-tombolnya, jadi tanpa [aksi].
class KartuMaskot extends StatelessWidget {
  const KartuMaskot({super.key, required this.isi, this.aksi});

  final Widget isi;
  final Widget? aksi;

  /// Jarak isinya dari tepi kiri, kanan, dan bawah kartu, dan dari baris atasnya.
  static const tepi = 18.0;
  static const jarakAtas = AppSizes.xs;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(child: SingleChildScrollView(primary: false, child: isi)),
      if (aksi case final aksi?) ...[const SizedBox(height: AppSizes.sm), aksi],
    ],
  );
}
