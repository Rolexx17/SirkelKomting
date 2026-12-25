import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/kaca_buram.dart';
import '../../../shared/widgets/masuk_bertahap.dart';
import '../../../shared/widgets/tombol_kaca.dart';
import 'auth_brand_panel.dart';

/// Kerangka layar Masuk dan Daftar: kartu form di tengah layar, bisa digulir, dan
/// berubah menjadi dua panel di layar lebar.
///
/// 9-R9: form berada di kartu kaca di atas ilustrasi aplikasi yang diburamkan
/// besar (LatarHalaman). 9-R18: kartunya permukaan besar seperti sheet: latarnya
/// terlihat tertekuk di tepinya. [kembali] mengambang di atasnya sebagai
/// [TombolKaca].
///
/// 9-R22: semuanya di dalam kartunya, tanpa bagian yang menempel di dasar layar.
/// Kartunya di tengah secara vertikal bila muat; saat keyboard terbuka atau
/// isinya lebih tinggi dari layar ia di atas.
///
/// Dasar: identitas aplikasi sudah terasa sebelum masuk,
/// sementara form tetap di permukaan yang tenang.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({super.key, this.kembali, required this.isi});

  /// Tombol kembali (IconButton); null di halaman pertama.
  final Widget? kembali;
  final Widget isi;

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
                  child: _AreaForm(kembali: kembali, isi: isi),
                ),
              ),
            ],
          );
        }
        return SafeArea(
          child: _AreaForm(kembali: kembali, isi: isi),
        );
      },
    );
  }
}

class _AreaForm extends StatelessWidget {
  const _AreaForm({required this.kembali, required this.isi});

  final Widget? kembali;
  final Widget isi;

  @override
  Widget build(BuildContext context) {
    // P7: LayoutBuilder memberi tinggi yang tersedia (berkurang saat keyboard
    // muncul).
    return LayoutBuilder(
      builder: (context, constraints) {
        // Scaffold sudah memakai viewInsets untuk mengecilkan body-nya, jadi
        // keyboard dibaca dari layarnya.
        final keyboard = View.of(context).viewInsets.bottom > 0;
        final kembali = this.kembali;
        final atas = kembali == null
            ? 0.0
            : kMinInteractiveDimension + AppSizes.s;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              // P7: lebar maksimal 560 dan ditengahkan.
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (kembali != null) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox.square(
                        dimension: kMinInteractiveDimension,
                        child: TombolKaca(child: kembali),
                      ),
                    ),
                    const SizedBox(height: AppSizes.s),
                  ],
                  // Setinggi sisa layar, sehingga kartunya bisa di tengah. Isi
                  // yang lebih tinggi (landscape, huruf besar) cukup digulir.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(
                        0.0,
                        constraints.maxHeight - AppSizes.pagePadding * 2 - atas,
                      ),
                    ),
                    child: AnimatedAlign(
                      alignment: keyboard
                          ? Alignment.topCenter
                          : Alignment.center,
                      duration: AppMotion.durasi(context, AppMotion.pendek),
                      curve: AppMotion.kurva,
                      child: SizedBox(width: double.infinity, child: _kartu()),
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

  /// 9-R8: form masuk halus sekali. Yang memudar hanya isinya: kaca di dalam
  /// lapisan ber-opasitas kehilangan blurnya (9-R11).
  Widget _kartu() => KacaBuram.permukaan(
    child: ItemMasukBertahap(
      indeks: 0,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.tepiPermukaan),
          child: isi,
        ),
      ),
    ),
  );
}
