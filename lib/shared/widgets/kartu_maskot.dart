import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';

/// 9-C21: bahan pesan maskot, sama untuk kapsul & kartunya dan sama dari frame
/// pertama sampai terakhir ([KacaBuram.pesan]). 9-J24: yang tumbuh dari kapsul
/// judul berangkat dari bahan kapsul itu dan kembali ke sana ([bahan]).
class KerangkaPesan extends StatelessWidget {
  const KerangkaPesan({
    super.key,
    this.kekuatan = 1,
    this.bahan = 1,
    this.garisTepi = true,
    required this.child,
  });

  /// Lihat [KacaBuram.kekuatan].
  final double kekuatan;

  /// 0 = kaca kapsul judul (KapsulJudul), 1 = kaca pesan. Di antaranya kacanya
  /// bergantian lewat kekuatannya, jadi tidak pernah berkedip.
  final double bahan;

  /// false selama bingkai maskot (9-R19) menempati tepinya.
  final bool garisTepi;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bahan = this.bahan.clamp(0.0, 1.0);
    // P6: Stack. Ukurannya dari pesannya, kaca kapsulnya mengisi di baliknya.
    return Stack(
      fit: StackFit.passthrough,
      children: [
        if (bahan < 1)
          Positioned.fill(
            child: KacaBuram.tipis(
              bentuk: bahan < 0.5
                  ? const StadiumBorder()
                  : KacaBuram.bentukPesan,
              cair: true,
              kekuatan: kekuatan * (1 - bahan),
              tenang: false,
            ),
          ),
        KacaBuram.pesan(
          kekuatan: kekuatan * bahan,
          garisTepi: garisTepi,
          // Gaya teks bawaan & riak tombol: lapisannya di atas Navigator.
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ],
    );
  }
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
