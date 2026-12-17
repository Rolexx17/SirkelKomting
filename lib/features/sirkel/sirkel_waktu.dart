import 'package:flutter/material.dart';

import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import 'sirkel_strings.dart';

/// Tahap waktu sebuah sesi sirkel terhadap saat ini.
enum TahapSesi { mendatang, berlangsung, selesai }

/// Tahap sesi [sirkel] pada [sekarang].
TahapSesi tahapSesi(Sirkel sirkel, DateTime sekarang) {
  if (sirkel.sudahSelesai(sekarang)) return TahapSesi.selesai;
  if (sirkel.sedangBerlangsung(sekarang)) return TahapSesi.berlangsung;
  return TahapSesi.mendatang;
}

/// Keterangan waktu relatif di Detail Sirkel: "Sudah selesai",
/// "Sedang berlangsung", "Hari ini", "Besok", atau "3 hari lagi".
String keteranganWaktu(Sirkel sirkel, DateTime sekarang) {
  switch (tahapSesi(sirkel, sekarang)) {
    case TahapSesi.selesai:
      return SirkelStrings.sudahSelesai;
    case TahapSesi.berlangsung:
      return SirkelStrings.sedangBerlangsung;
    case TahapSesi.mendatang:
      final hari = jumlahHariMenuju(sirkel.waktuMulai, sekarang);
      if (hari <= 0) return SirkelStrings.hariIni;
      if (hari == 1) return SirkelStrings.besok;
      return SirkelStrings.hariLagi(hari);
  }
}

/// Warna label status yang seragam di semua layar: Selesai → onSurfaceVariant,
/// Sedang berlangsung → tertiary, Penuh → error.
Color warnaTahap(ColorScheme scheme, TahapSesi tahap) => switch (tahap) {
  TahapSesi.selesai => scheme.onSurfaceVariant,
  TahapSesi.berlangsung => scheme.tertiary,
  TahapSesi.mendatang => scheme.onSurfaceVariant,
};

/// Jadwal lengkap Detail Sirkel, misalnya "Kamis, 24 Desember 2026 · 19.00–20.30".
String jadwalPanjang(Sirkel sirkel) => SirkelStrings.jadwalLengkap(
  formatTanggalPanjang(sirkel.waktuMulai),
  formatRentangJam(sirkel.waktuMulai, sirkel.waktuSelesai),
);

/// Jadwal ringkas dengan rentang jam, misalnya "Kam, 24 Des · 19.00–20.30".
String jadwalRingkas(Sirkel sirkel) => SirkelStrings.jadwalLengkap(
  formatTanggalSingkat(sirkel.waktuMulai),
  formatRentangJam(sirkel.waktuMulai, sirkel.waktuSelesai),
);
