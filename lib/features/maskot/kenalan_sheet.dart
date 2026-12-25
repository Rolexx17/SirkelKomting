import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/maskot_sirkel.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/sheet_form.dart';
import 'maskot_strings.dart';

/// 9-C23: sheet "Kenalan dengan maskot": empat cara memakainya, masing-masing
/// bisa diketuk agar maskotnya memperagakan.
///
/// Dasar: learning by doing — gesturnya diajarkan sekali di tempat yang dicari
/// sendiri, bukan lewat petunjuk yang menyela.
Future<void> showKenalanMaskot(BuildContext context) =>
    showSheetIsi<void>(context, builder: (_) => const KenalanMaskot());

/// Baris yang membuka [showKenalanMaskot], di Bantuan & FAQ (9-C27: tidak lagi
/// di Pengaturan). Tetap ada selama maskotnya dimatikan.
class BarisKenalanMaskot extends StatelessWidget {
  const BarisKenalanMaskot({super.key, this.warnaIkon});

  /// null = warna ikon ListTile.
  final Color? warnaIkon;

  @override
  Widget build(BuildContext context) => KetukMengecil(
    child: ListTile(
      leading: Icon(Icons.touch_app_outlined, color: warnaIkon),
      title: const Text(MaskotStrings.kenalan),
      subtitle: const Text(MaskotStrings.kenalanSub),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showKenalanMaskot(context),
    ),
  );
}

/// Satu cara memakai maskot dan peragaannya, dari raut & tanda yang sudah ada.
enum CaraMaskot {
  ketuk(
    MaskotStrings.kenalanKetuk,
    Icons.touch_app_outlined,
    RautMaskot.senang,
    EfekMaskot.hati,
    Offset.zero,
  ),
  kabar(
    MaskotStrings.kenalanKabar,
    Icons.notifications_none,
    RautMaskot.kabar,
    EfekMaskot.percikan,
    Offset.zero,
  ),
  tarik(
    MaskotStrings.kenalanTarik,
    Icons.swipe_down_outlined,
    RautMaskot.penasaran,
    EfekMaskot.tanya,
    Offset(0, 1),
  ),
  geser(
    MaskotStrings.kenalanGeser,
    Icons.swipe_up_outlined,
    RautMaskot.kaget,
    null,
    Offset(0, -1),
  );

  const CaraMaskot(this.teks, this.ikon, this.raut, this.efek, this.lirik);

  /// Judul & penjelasannya.
  final (String, String) teks;
  final IconData ikon;
  final RautMaskot raut;
  final EfekMaskot? efek;
  final Offset lirik;
}

/// Isi sheetnya. Maskotnya digambar langsung, karena rumahnya di halaman
/// tertutup sheet ini.
class KenalanMaskot extends StatefulWidget {
  const KenalanMaskot({super.key});

  static const _ukuran = 96.0;
  static const _ukuranPendek = 72.0;

  /// Di bawah tinggi ini (HP landscape) maskotnya lebih kecil.
  static const _layarPendek = 560.0;

  @override
  State<KenalanMaskot> createState() => _KenalanMaskotState();
}

class _KenalanMaskotState extends State<KenalanMaskot> {
  /// Yang sedang diperagakan; null = diam.
  CaraMaskot? _cara;
  Timer? _selesai;

  @override
  void dispose() {
    _selesai?.cancel();
    super.dispose();
  }

  void _peragakan(CaraMaskot cara) {
    AppHaptik.ringan();
    _selesai?.cancel();
    _selesai = Timer(AppMotion.reaksi, () => setState(() => _cara = null));
    setState(() => _cara = cara);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final cara = _cara;
    final pendek =
        MediaQuery.sizeOf(context).height < KenalanMaskot._layarPendek;
    return SingleChildScrollView(
      // Ruang di atasnya untuk tanda yang naik dari kepala maskot.
      padding: const EdgeInsets.fromLTRB(
        AppSizes.tepiPermukaan,
        AppSizes.xxl,
        AppSizes.tepiPermukaan,
        AppSizes.tepiPermukaan,
      ),
      child: bertahapkan(
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ExcludeSemantics(
                child: SizedBox.square(
                  dimension: pendek
                      ? KenalanMaskot._ukuranPendek
                      : KenalanMaskot._ukuran,
                  child: MaskotSirkel(
                    raut: cara?.raut ?? RautMaskot.diam,
                    efek: cara?.efek,
                    lirik: cara?.lirik ?? Offset.zero,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.m),
            Text(
              MaskotStrings.kenalan,
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSizes.s),
            for (final c in CaraMaskot.values)
              KetukMengecil(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(c.ikon, color: scheme.primary),
                  title: Text(c.teks.$1),
                  subtitle: Text(c.teks.$2),
                  onTap: () => _peragakan(c),
                ),
              ),
            const SizedBox(height: AppSizes.s),
            Text(
              context.maskotNyala
                  ? MaskotStrings.kenalanPenutup
                  : MaskotStrings.kenalanMati,
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
