import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';

/// Spinner kecil pengganti label tombol selama proses simulasi (masuk, daftar).
class SpinnerTombol extends StatelessWidget {
  const SpinnerTombol({super.key});

  static const _ketebalan = 2.5;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: AppSizes.l,
      child: CircularProgressIndicator(strokeWidth: _ketebalan),
    );
  }
}
