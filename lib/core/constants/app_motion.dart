import 'package:flutter/widgets.dart';

/// Pola gerak bersama (design system): semua animasi umpan balik di aplikasi
/// mengambil durasi dan kurva dari sini agar terasa seragam.
///
/// Animasi hanya menyertai aksi pengguna (memilih, menyimpan, bergabung,
/// mengetik, menekan kartu) atau kemunculan isi layar (masuk bertahap, cincin
/// progres terisi, konfeti sekali). Semuanya selalu berhenti sendiri (tidak ada
/// animasi berulang tanpa henti) dan menjadi 0 ms bila pengguna mematikan
/// animasi (lihat [durasi]).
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

  // ---- 8-J1: pola gerak clean-playful ----

  /// Jeda antar-item saat isi layar masuk bertahap (MasukBertahap).
  static const jedaBertahap = Duration(milliseconds: 40);

  /// Item ke-[maksBertahap] dan seterusnya tampil tanpa jeda tambahan, agar
  /// daftar panjang tidak terasa lambat.
  static const maksBertahap = 6;

  /// Skala kartu saat ditekan (KetukMengecil).
  static const skalaTekan = 0.97;

  /// Cincin progres terisi dari 0 ke nilainya (CincinProgres).
  static const cincin = Duration(milliseconds: 900);

  /// Konfeti sekali meledak (gabung berhasil, materi tuntas).
  static const konfeti = Duration(milliseconds: 700);

  /// Kurva pegas: ikon simpan, kursi mendarat, centang.
  static const kurvaPegas = Curves.easeOutBack;

  /// [durasi] apa adanya, atau [Duration.zero] bila pengguna mengaktifkan
  /// "kurangi gerak" (MediaQuery.disableAnimations) — aksesibilitas.
  static Duration durasi(BuildContext context, Duration durasi) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : durasi;
}
