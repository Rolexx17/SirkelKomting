import 'package:flutter/widgets.dart';

/// Pola gerak bersama (design system): semua animasi umpan balik di aplikasi
/// mengambil durasi dan kurva dari sini agar terasa seragam.
///
/// Animasi hanya menyertai perubahan yang dilakukan pengguna (memilih, menyimpan,
/// bergabung, mengetik, berpindah tanggal), bukan dekorasi yang berjalan sendiri.
class AppMotion {
  AppMotion._();

  /// Perubahan kecil: ikon, angka, label.
  static const pendek = Duration(milliseconds: 150);

  /// Perubahan isi: daftar berganti, kartu muncul, bar progres.
  static const sedang = Duration(milliseconds: 250);

  /// Perpindahan besar: pil tanggal, slide minggu, ilustrasi dialog.
  static const panjang = Duration(milliseconds: 350);

  /// Kurva Material 3 untuk elemen yang masuk/berubah.
  static const kurva = Curves.easeOutCubic;

  /// [durasi] apa adanya, atau [Duration.zero] bila pengguna mengaktifkan
  /// "kurangi gerak" (MediaQuery.disableAnimations) — aksesibilitas.
  static Duration durasi(BuildContext context, Duration durasi) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
          ? Duration.zero
          : durasi;
}
