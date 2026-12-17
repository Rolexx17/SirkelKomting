import 'package:flutter/material.dart';

/// Mengetuk area kosong di mana pun menutup keyboard (melepas fokus kolom isian).
///
/// Dipasang sekali di `MaterialApp.builder` sehingga berlaku untuk semua layar,
/// dialog, dan sheet. Ketukan pada tombol, chip, kartu, atau kolom isian tetap
/// dimenangkan widget itu sendiri (gesture arena memilih detektor terdalam),
/// dan gerakan menggulir dimenangkan scrollable, jadi keduanya tidak terganggu.
class KetukTutupKeyboard extends StatelessWidget {
  const KetukTutupKeyboard({super.key, required this.child});

  final Widget child;

  /// Bentuk yang cocok untuk `MaterialApp(builder: KetukTutupKeyboard.builder)`.
  static Widget builder(BuildContext context, Widget? child) =>
      KetukTutupKeyboard(child: child ?? const SizedBox.shrink());

  /// Melepas fokus hanya bila yang sedang fokus adalah kolom teks.
  static void tutup() {
    final fokus = FocusManager.instance.primaryFocus;
    final kolomTeks =
        fokus?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
    if (kolomTeks) fokus!.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    // translucent: area kosong (tanpa widget yang bisa diketuk) tetap terdeteksi.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: tutup,
      child: child,
    );
  }
}
