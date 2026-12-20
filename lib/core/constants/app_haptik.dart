import 'package:flutter/services.dart';

/// 9-J2: umpan balik sentuhan (getar halus) bersama, lapisan tipis di atas
/// [HapticFeedback] bawaan Flutter (tanpa paket tambahan).
///
/// Dasar: peak–end rule & umpan balik multisensori — momen puncak (gabung
/// berhasil, materi tuntas, lencana baru, sirkel terbit, penilaian terkirim)
/// terasa lewat sentuhan, bukan hanya terlihat. Aturan pakai: satu panggilan
/// per aksi pengguna, tidak pernah berulang atau bergetar terus-menerus.
class AppHaptik {
  AppHaptik._();

  /// Pilihan kecil: chip, simpan/hapus simpanan, bintang penilaian.
  static Future<void> ringan() => HapticFeedback.selectionClick();

  /// Momen puncak: gabung berhasil, materi tuntas, lencana baru, sirkel
  /// terbit, penilaian terkirim.
  static Future<void> berhasil() => HapticFeedback.mediumImpact();
}
