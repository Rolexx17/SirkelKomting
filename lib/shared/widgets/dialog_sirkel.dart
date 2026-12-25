import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'kaca_buram.dart';
import 'masuk_bertahap.dart';
import 'sheet_form.dart' show alfaTirai;
import 'tombol_polos.dart';

/// 9-R7: satu pintu dialog aplikasi (pengganti `showDialog`), dengan gerak ala
/// alert iOS: latar meredup, dialog memudar masuk sambil membesar dari skala
/// [AppMotion.skalaDialog] ke 1 dengan satu pantulan (9-R10), tombol-tombolnya
/// menyusul, lalu ditutup dengan pudar cepat. Langsung tampil bila animasi
/// dimatikan. [lugas] true = tanpa pantulan & lebih cepat, untuk konfirmasi
/// yang tidak perlu dirayakan (Keluar).
///
/// 9-R9: kartunya berbahan kaca (AlertDialog tetap dipakai). 9-J16: bahannya
/// permukaan besar, sama dengan sheet; halaman di belakangnya cukup diredupkan
/// tirai, tidak diburamkan, karena tepi kartunya yang bening memperlihatkan
/// halaman itu tertekuk. Aksi utama (FilledButton) bertulisan tebal ala iOS.
/// "Kurangi transparansi" → dialog solid, di atas tirai yang sama.
///
/// 9-R11: kacanya ([_AlasDialog]) berada DI LUAR pudar isinya. Kekuatannya
/// sendiri yang naik dari 0 sampai penuh selama transisi, jadi kartunya mengabur
/// bertahap, bukan tiba-tiba di akhir (lihat [KacaBuram]).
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
  final tema = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor:
        (DialogTheme.of(context).barrierColor ??
                Theme.of(context).colorScheme.scrim)
            .withValues(alpha: alfaTirai),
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

/// 9-J16: kaca permukaan besar tepat di belakang kartu dialog [child].
///
/// AlertDialog menentukan sendiri ukuran & letak kartunya dan tidak menyediakan
/// tempat untuk bahan lain, jadi kotaknya dibaca setelah setiap frame yang memang
/// digambar (tanpa meminta frame baru) dan kacanya disusun ulang bila berubah.
/// Kotak itu relatif terhadap widget ini, sehingga skala transisinya tidak
/// berpengaruh.
class _AlasDialog extends StatefulWidget {
  const _AlasDialog({required this.hadir, required this.child});

  /// [KacaBuram.kekuatan].
  final double hadir;
  final Widget child;

  @override
  State<_AlasDialog> createState() => _AlasDialogState();
}

class _AlasDialogState extends State<_AlasDialog> {
  Rect? _kotak;

  @override
  void initState() {
    super.initState();
    _pantau();
  }

  void _pantau() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ukur();
      _pantau();
    });
  }

  void _ukur() {
    final akar = context.findRenderObject();
    if (akar == null) return;
    final kartu = RenderBayanganTombol.badan(akar);
    if (kartu == null || !kartu.hasSize) return;
    final kotak = MatrixUtils.transformRect(
      kartu.getTransformTo(akar),
      Offset.zero & kartu.size,
    );
    if (kotak != _kotak) setState(() => _kotak = kotak);
  }

  @override
  Widget build(BuildContext context) {
    final kotak = context.kurangiTransparansi ? null : _kotak;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (kotak == null)
          const SizedBox.shrink()
        else
          Positioned.fromRect(
            rect: kotak,
            child: KacaBuram.permukaan(kekuatan: widget.hadir),
          ),
        widget.child,
      ],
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
    return Theme(
      data: tema.copyWith(
        dialogTheme: solid
            ? null
            // Alfa 0: bahan sebenarnya digambar [_AlasDialog].
            : tema.dialogTheme.copyWith(
                backgroundColor: scheme.surface.withValues(alpha: 0),
                shape: KacaBuram.bentukLembar,
              ),
        filledButtonTheme: FilledButtonThemeData(
          style: tema.filledButtonTheme.style?.copyWith(
            textStyle: WidgetStatePropertyAll(
              tema.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
      child: TombolPolos(child: child),
    );
  }
}

/// Dipanggil setiap frame transisi, jadi arah geraknya dibaca dari status:
/// menutup = hanya memudar (skala tetap 1) dan selesai lebih awal. Yang memudar
/// hanya isinya; kaca kartunya di luar FadeTransition (9-R11).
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
  return ScaleTransition(
    scale: animasi.drive(skala),
    child: _AlasDialog(
      hadir: pudar.transform(animasi.value),
      child: FadeTransition(opacity: animasi.drive(pudar), child: child),
    ),
  );
}
