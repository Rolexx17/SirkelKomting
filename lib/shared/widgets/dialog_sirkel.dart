import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/pengaturan_provider.dart';
import 'kaca_buram.dart';
import 'masuk_bertahap.dart';
import 'sheet_form.dart' show alfaTirai;

/// 9-R7: satu pintu dialog aplikasi (pengganti `showDialog`), dengan gerak ala
/// alert iOS: latar meredup, dialog memudar masuk sambil membesar dari skala
/// [AppMotion.skalaDialog] ke 1 dengan satu pantulan (9-R10), tombol-tombolnya
/// menyusul, lalu ditutup dengan pudar cepat. Langsung tampil bila animasi
/// dimatikan. [lugas] true = tanpa pantulan & lebih cepat, untuk konfirmasi
/// yang tidak perlu dirayakan (Keluar).
///
/// 9-R9: kartunya berbahan kaca: halaman di belakangnya diburamkan sekali,
/// lalu dialog tembus pandang bertepi cahaya digambar di atasnya (AlertDialog
/// tetap dipakai). Aksi utama (FilledButton) bertulisan tebal ala iOS.
/// "Kurangi transparansi" → dialog solid tanpa blur, di atas tirai biasa.
///
/// 9-R11: latar buram & tirainya ([_LatarKaca]) berada DI LUAR pudar kartu.
/// Kekuatannya sendiri yang naik dari 0 sampai penuh selama transisi, jadi
/// halaman mengabur bertahap, bukan tiba-tiba di akhir (lihat [KacaBuram]).
///
/// Dasar: Apple HIG Motion — gerak singkat yang memusatkan perhatian ke
/// keputusan yang diminta, lalu diam.
///
/// Perilaku lain sama dengan `showDialog`: tema dari [context] pemanggil,
/// aman area sistem, ketuk di luar menutup dialog bila [barrierDismissible]
/// (hasil null), dan hasil `Navigator.pop` dikembalikan. Isi [builder] tetap
/// AlertDialog `scrollable: true` (aturan 7.5, lihat sheet_form.dart).
Future<T?> tampilkanDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool lugas = false,
}) {
  // Dibaca sekali saat dibuka (di luar build, jadi tanpa context.select).
  final solid =
      context.read<PengaturanProvider?>()?.kurangiTransparansi ?? false;
  final tema = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    // Dengan kaca, tirainya digambar _LatarKaca agar seirama dengan blurnya.
    // Alfa 0: penghalang bawaan hanya menangkap ketukan di luar dialog.
    barrierColor:
        (DialogTheme.of(context).barrierColor ??
                Theme.of(context).colorScheme.scrim)
            .withValues(alpha: solid ? alfaTirai : 0),
    transitionDuration: AppMotion.durasi(
      context,
      lugas ? AppMotion.dialogLugas : AppMotion.dialog,
    ),
    pageBuilder: (_, _, _) => tema.wrap(
      _TemaDialog(
        child: SafeArea(
          child: Builder(
            builder: (context) {
              final isi = builder(context);
              return lugas ? isi : _tombolMenyusul(isi);
            },
          ),
        ),
      ),
    ),
    transitionBuilder: (_, animasi, _, child) =>
        _transisi(animasi, child, lugas: lugas),
  );
}

/// 9-R10: AlertDialog yang sama, dengan setiap tombol aksinya masuk bertahap
/// setelah kartunya. Dialog lain dikembalikan apa adanya.
Widget _tombolMenyusul(Widget dialog) {
  if (dialog is! AlertDialog) return dialog;
  final aksi = dialog.actions;
  if (aksi == null || aksi.isEmpty) return dialog;
  return AlertDialog(
    key: dialog.key,
    icon: dialog.icon,
    iconColor: dialog.iconColor,
    title: dialog.title,
    content: dialog.content,
    shape: dialog.shape,
    scrollable: dialog.scrollable,
    actions: [
      for (final (i, a) in aksi.indexed)
        ItemMasukBertahap(indeks: i + 1, child: a),
    ],
  );
}

/// 9-J10: kepekatan bahan dialog kaca, satu sumber untuk tampilan & test
/// kontrasnya.
abstract final class KacaDialog {
  /// Tirai di atas halaman yang sudah diburamkan. Di tema terang lebih tipis
  /// dari [alfaTirai], karena kartu dialog yang bening menumpang di atasnya.
  static double tirai(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? alfaTirai : 0.18;

  /// Kartu dialog. Di tema terang sedikit di atas kaca lembar, karena halaman
  /// di belakangnya juga ditutup tirai.
  static double kartu(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? KacaBuram.alfaLembar : 0.55;

  /// Nada halaman di belakang dialog.
  static NadaKaca nada(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? NadaKaca.gelap : NadaKaca.dialogTerang;
}

/// 9-R11: halaman di belakang dialog: blur, nada, dan tirainya muncul bersama
/// mengikuti [animasi], dengan kurva yang sama dengan tirai bawaan. Saat
/// ditutup diputar balik: penuh → 0. Tidak ada bila transparansi dikurangi.
class _LatarKaca extends StatelessWidget {
  const _LatarKaca({required this.animasi});

  final Animation<double> animasi;

  @override
  Widget build(BuildContext context) {
    if (context.kurangiTransparansi) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    // Ketukan di luar dialog tetap sampai ke penghalang (menutup dialog).
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animasi,
        builder: (context, _) => KacaBuram.latar(
          warna: scheme.scrim,
          alfa: KacaDialog.tirai(scheme.brightness),
          nada: KacaDialog.nada(scheme.brightness),
          kekuatan: Curves.ease.transform(animasi.value),
        ),
      ),
    );
  }
}

/// 9-R9: tema dialog kaca untuk [child].
class _TemaDialog extends StatelessWidget {
  const _TemaDialog({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final scheme = tema.colorScheme;
    final solid = context.kurangiTransparansi;
    final (terang, redup) = TepiCahaya.warna(scheme);
    final kepekatan = KacaDialog.kartu(scheme.brightness);
    return Theme(
      data: tema.copyWith(
        dialogTheme: solid
            ? null
            : tema.dialogTheme.copyWith(
                backgroundColor: scheme.surface.withValues(alpha: kepekatan),
                shape: BentukKaca(
                  borderRadius: BorderRadius.circular(AppSizes.radiusXL),
                  terang: terang,
                  redup: redup,
                  gelap: scheme.scrim,
                ),
              ),
        // Tombol teks di dalam dialog tetap tanpa pil: kartunya sendiri kaca.
        textButtonTheme: TextButtonThemeData(
          style: tema.textButtonTheme.style?.copyWith(
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            shape: const WidgetStatePropertyAll(StadiumBorder()),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: tema.filledButtonTheme.style?.copyWith(
            textStyle: WidgetStatePropertyAll(
              tema.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Dipanggil setiap frame transisi, jadi arah geraknya dibaca dari status:
/// menutup = hanya memudar (skala tetap 1) dan selesai lebih awal. Yang memudar
/// hanya kartunya; latar kacanya di luar FadeTransition (9-R11).
Widget _transisi(
  Animation<double> animasi,
  Widget child, {
  required bool lugas,
}) {
  final menutup = animasi.status == AnimationStatus.reverse;
  final pudar = CurveTween(
    curve: menutup && !lugas
        ? AppMotion.kurvaDialogKeluar
        : AppMotion.kurvaMelambat,
  );
  final skala =
      Tween<double>(
        begin: menutup
            ? 1
            : lugas
            ? AppMotion.skalaMasuk
            : AppMotion.skalaDialog,
        end: 1,
      ).chain(
        CurveTween(
          curve: lugas ? AppMotion.kurvaMelambat : AppMotion.kurvaDialog,
        ),
      );
  return Stack(
    fit: StackFit.expand,
    children: [
      _LatarKaca(animasi: animasi),
      FadeTransition(
        opacity: animasi.drive(pudar),
        child: ScaleTransition(scale: animasi.drive(skala), child: child),
      ),
    ],
  );
}
