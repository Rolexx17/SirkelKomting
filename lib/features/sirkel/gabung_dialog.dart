import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bingkai_ilustrasi.dart';
import 'sirkel_strings.dart';
import 'sirkel_waktu.dart';

/// Menampilkan dialog "Kamu resmi gabung!" setelah pengguna bergabung ke [sirkel].
Future<void> showGabungDialog(BuildContext context, Sirkel sirkel) {
  return showDialog<void>(
    context: context,
    builder: (_) => _GabungDialog(sirkel: sirkel),
  );
}

class _GabungDialog extends StatelessWidget {
  const _GabungDialog({required this.sirkel});

  final Sirkel sirkel;

  /// Di landscape, tinggi ilustrasi paling besar 40% tinggi layar.
  static const _porsiTinggiIlustrasi = 0.4;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final online = sirkel.mode == ModeBelajar.online;
    // P7: layar landscape (lebar > tinggi) justru lebih lebar, jadi ilustrasi
    // ditaruh di samping teks, bukan disembunyikan. Potret tetap bertumpuk.
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final rata = landscape ? TextAlign.start : TextAlign.center;

    final judul = Text(
      SirkelStrings.gabungJudul,
      textAlign: rata,
      style: text.headlineSmall,
    );
    // P3: Text.rich untuk menebalkan waktu sesi di tengah kalimat.
    final isi = Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: SirkelStrings.sesiPada),
          TextSpan(
            text: jadwalRingkas(sirkel),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          TextSpan(
            text: online
                ? SirkelStrings.infoOnline(sirkel.lokasi)
                : SirkelStrings.infoOffline(sirkel.lokasi),
          ),
        ],
      ),
      textAlign: rata,
      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
    );
    // OverflowBar: tombol berdampingan bila muat, dan otomatis turun
    // bertumpuk di layar sempit atau saat ukuran huruf diperbesar.
    final tombol = OverflowBar(
      alignment: MainAxisAlignment.end,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: AppSizes.s,
      overflowSpacing: AppSizes.s,
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(SirkelStrings.nanti),
        ),
        FilledButton(
          onPressed: () {
            final nav = Navigator.of(context);
            nav.pop();
            nav.pushNamed(AppRoutes.sirkelSaya);
          },
          child: const Text(SirkelStrings.lihatJadwal),
        ),
      ],
    );

    final Widget isiDialog;
    if (landscape) {
      // Ukuran ilustrasi mengikuti tinggi layar, rasio aslinya (180 : 146) tetap.
      final tinggi = math.min(
        AppSizes.gabungIlustrasiH,
        MediaQuery.sizeOf(context).height * _porsiTinggiIlustrasi,
      );
      final lebar =
          tinggi * AppSizes.gabungIlustrasiW / AppSizes.gabungIlustrasiH;
      // P6: Row dua bagian, ilustrasi di kiri dan teks + tombol di kanan.
      isiDialog = Row(
        children: [
          _Ilustrasi(lebar: lebar, tinggi: tinggi),
          const SizedBox(width: AppSizes.xl),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                judul,
                const SizedBox(height: AppSizes.s),
                isi,
                const SizedBox(height: AppSizes.l),
                tombol,
              ],
            ),
          ),
        ],
      );
    } else {
      isiDialog = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Ilustrasi(
            lebar: AppSizes.gabungIlustrasiW,
            tinggi: AppSizes.gabungIlustrasiH,
          ),
          const SizedBox(height: AppSizes.l),
          judul,
          const SizedBox(height: AppSizes.s),
          isi,
          const SizedBox(height: AppSizes.xl),
          tombol,
        ],
      );
    }

    return Dialog(
      // P7: lebar dialog dibatasi agar tidak terlalu melebar di landscape.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
        // Scroll hanya pengaman bila ukuran huruf diperbesar.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: isiDialog,
        ),
      ),
    );
  }
}

/// Ilustrasi kecil dialog Gabung (gambar onboarding 1).
class _Ilustrasi extends StatelessWidget {
  const _Ilustrasi({required this.lebar, required this.tinggi});

  final double lebar;
  final double tinggi;

  static const _skalaAwal = 0.8;

  @override
  Widget build(BuildContext context) {
    // Umpan balik: ilustrasi membesar halus (0,8 → 1) + fade saat berhasil bergabung.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, AppMotion.panjang),
      curve: AppMotion.kurva,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(
          scale: _skalaAwal + (1 - _skalaAwal) * t,
          child: child,
        ),
      ),
      // Di tema gelap ilustrasi diberi bingkai agar tidak terlalu kontras.
      child: BingkaiIlustrasi(
        ringkas: true,
        child: Image.asset(
          AppAssets.onboarding1,
          width: lebar,
          height: tinggi,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
