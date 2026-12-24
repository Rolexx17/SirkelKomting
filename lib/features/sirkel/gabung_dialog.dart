import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/suara.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/dialog_sirkel.dart';
import '../../shared/widgets/kendali_maskot.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/konfeti.dart';
import '../../shared/widgets/reaksi_maskot.dart';
import '../../state/auth_provider.dart';
import 'ajak_teman.dart';
import 'sirkel_strings.dart';
import 'sirkel_waktu.dart';
import 'widgets/lingkaran_kursi.dart';

/// Menampilkan dialog "Kamu resmi gabung!" setelah pengguna bergabung ke [sirkel].
Future<void> showGabungDialog(BuildContext context, Sirkel sirkel) {
  // 9-J2: getar sekali di momen puncak gabung, bersamaan dengan konfeti
  // (peak–end rule, umpan balik multisensori).
  AppHaptik.berhasil();
  Suara.putar(NadaSuara.berhasil);
  // 9-R16: maskotnya bangga, terlihat bila dialognya segera ditutup.
  KendaliMaskot.bersama.reaksi(ReaksiMaskot.bangga);
  return tampilkanDialog<void>(
    context,
    builder: (_) => _GabungDialog(sirkel: sirkel),
  );
}

/// 8-J2: ilustrasi PNG diganti [LingkaranKursi] — kursi pengguna "mendarat"
/// di lingkaran dengan bingkai aksen, dan konfeti meledak sekali di
/// belakangnya.
///
/// Dasar: peak–end rule — gabung sirkel adalah salah satu dari dua momen
/// puncak aplikasi, jadi dibuat paling berkesan tetapi tetap singkat dan
/// tanpa menghalangi langkah berikutnya ("Lihat jadwal").
class _GabungDialog extends StatelessWidget {
  const _GabungDialog({required this.sirkel});

  final Sirkel sirkel;

  /// Di landscape, tinggi lingkaran paling besar 40% tinggi layar.
  static const _porsiTinggiIlustrasi = 0.4;

  /// Diameter lingkaran kursi di layar potret.
  static const _ukuranLingkaran = AppSizes.gabungLingkaran;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final online = sirkel.mode == ModeBelajar.online;
    // P7: layar landscape (lebar > tinggi) justru lebih lebar, jadi lingkaran
    // ditaruh di samping teks, bukan disembunyikan. Potret tetap bertumpuk.
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final rata = landscape ? TextAlign.start : TextAlign.center;

    // Kursi pengguna yang baru gabung disorot (mendarat + bingkai aksen).
    final idPengguna = context.read<AuthProvider>().pengguna?.id;
    final indeks = sirkel.anggota.indexWhere((a) => a.id == idPengguna);

    final judul = Text(
      SirkelStrings.gabungJudul,
      textAlign: rata,
      style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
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
    // Aksi utama lebar penuh, aksi kedua TextButton di bawahnya.
    final tombol = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KetukMengecil(
          child: FilledButton(
            onPressed: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.pushNamed(AppRoutes.sirkelSaya);
            },
            child: const Text(SirkelStrings.lihatJadwal),
          ),
        ),
        const SizedBox(height: AppSizes.xs),
        // 9-J3: ajak teman langsung dari momen gabung (dialog tetap terbuka).
        KetukMengecil(
          child: TextButton.icon(
            onPressed: () => salinTautanSirkel(context, sirkel.id),
            icon: const Icon(Icons.share_outlined),
            label: const Text(SirkelStrings.ajakTeman),
          ),
        ),
        KetukMengecil(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(SirkelStrings.nanti),
          ),
        ),
      ],
    );

    Widget lingkaran(double ukuran) => _LingkaranGabung(
      sirkel: sirkel,
      ukuran: ukuran,
      sorotIndeks: indeks < 0 ? null : indeks,
    );

    final Widget isiDialog;
    if (landscape) {
      final ukuran = math.min(
        _ukuranLingkaran,
        MediaQuery.sizeOf(context).height * _porsiTinggiIlustrasi,
      );
      // P6: Row dua bagian, lingkaran di kiri dan teks + tombol di kanan.
      isiDialog = Row(
        children: [
          lingkaran(ukuran),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: lingkaran(_ukuranLingkaran)),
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

/// Lingkaran kursi dialog Gabung dengan konfeti sekali di belakangnya.
class _LingkaranGabung extends StatelessWidget {
  const _LingkaranGabung({
    required this.sirkel,
    required this.ukuran,
    required this.sorotIndeks,
  });

  final Sirkel sirkel;
  final double ukuran;
  final int? sorotIndeks;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: ukuran,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: Konfeti()),
          LingkaranKursi(
            kuota: sirkel.kuota,
            anggota: sirkel.anggota,
            ukuran: ukuran,
            sorotIndeks: sorotIndeks,
          ),
        ],
      ),
    );
  }
}
