import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/kaca_buram.dart';
import '../../../shared/widgets/masuk_bertahap.dart';
import '../../../shared/widgets/tombol_kaca.dart';
import 'auth_brand_panel.dart';

/// Kerangka layar Masuk dan Daftar: [isi] di atas, [bawah] menempel di dasar layar,
/// bisa di-scroll, dan berubah menjadi dua panel di layar lebar.
///
/// 9-R9: form berada di kartu kaca di atas ilustrasi aplikasi yang diburamkan
/// besar (LatarHalaman). 9-R18: kartunya permukaan besar seperti sheet: latarnya
/// terlihat tertekuk di tepinya. [kembali] mengambang di atasnya sebagai
/// [TombolKaca].
///
/// Dasar: identitas aplikasi sudah terasa sebelum masuk,
/// sementara form tetap di permukaan yang tenang.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    this.kembali,
    required this.isi,
    required this.bawah,
  });

  /// Tombol kembali (IconButton); null di halaman pertama.
  final Widget? kembali;
  final Widget isi;
  final Widget bawah;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // P7: ≥ 840 (desktop/tablet besar) ruang kosong di kiri-kanan form diisi
        // panel identitas aplikasi. Di bawah 840 tetap satu kolom seperti di ponsel.
        if (constraints.maxWidth >= Responsive.expandedBreakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: AuthBrandPanel()),
              Expanded(
                child: SafeArea(
                  left: false,
                  child: _AreaForm(kembali: kembali, isi: isi, bawah: bawah),
                ),
              ),
            ],
          );
        }
        return SafeArea(
          child: _AreaForm(kembali: kembali, isi: isi, bawah: bawah),
        );
      },
    );
  }
}

class _AreaForm extends StatelessWidget {
  const _AreaForm({
    required this.kembali,
    required this.isi,
    required this.bawah,
  });

  final Widget? kembali;
  final Widget isi;
  final Widget bawah;

  @override
  Widget build(BuildContext context) {
    // P7: LayoutBuilder memberi tinggi yang tersedia (berkurang saat keyboard muncul).
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              // P7: lebar maksimal 560 dan ditengahkan. minHeight = tinggi layar agar
              // [bawah] tetap di dasar; jika konten lebih tinggi (landscape 800×360
              // atau keyboard terbuka), cukup di-scroll.
              constraints: BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
                minHeight: math.max(
                  0.0,
                  constraints.maxHeight - AppSizes.pagePadding * 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (kembali case final kembali?) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox.square(
                            dimension: kMinInteractiveDimension,
                            child: TombolKaca(child: kembali),
                          ),
                        ),
                        const SizedBox(height: AppSizes.s),
                      ],
                      // 9-R8: form lalu tautan bawah masuk halus sekali. Yang
                      // memudar hanya isinya: kaca di dalam lapisan ber-opasitas
                      // kehilangan blurnya (9-R11).
                      KacaBuram.permukaan(
                        child: ItemMasukBertahap(
                          indeks: 0,
                          child: Material(
                            type: MaterialType.transparency,
                            child: Padding(
                              padding: const EdgeInsets.all(
                                AppSizes.tepiPermukaan,
                              ),
                              child: isi,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ItemMasukBertahap(
                    indeks: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSizes.xl),
                      child: bawah,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
