import 'notifikasi_screen.dart';

/// Teks statis layar Notifikasi.
class NotifikasiStrings {
  NotifikasiStrings._();

  static const judul = 'Notifikasi';
  static const tandaiSemuaDibaca = 'Tandai semua dibaca';
  static const kosongJudul = 'Belum ada notifikasi';
  static const kosongPesan = 'Kabar dari sirkelmu akan muncul di sini.';
  static const jelajahiSirkel = 'Jelajahi sirkel';

  static const geserDibaca = 'Tandai sudah dibaca';

  // Filter kategori
  static const kategoriKosongJudul = 'Tidak ada notifikasi';
  static const kategoriKosongPesan = 'Belum ada kabar di kategori ini.';
  static const lihatSemuaNotifikasi = 'Lihat semua notifikasi';

  /// Nama chip kategori; jumlah belum dibaca tampil sebagai Badge terpisah.
  static String labelKategori(KategoriNotifikasi k) => switch (k) {
    KategoriNotifikasi.semua => 'Semua',
    KategoriNotifikasi.sesi => 'Sesi',
    KategoriNotifikasi.sirkel => 'Sirkel',
    KategoriNotifikasi.akun => 'Akun',
  };

  /// Penanda bagian tebal di teks data notifikasi, misalnya
  /// "Lencana baru: **Rajin Hadir**.".
  static const penandaTebal = '**';
}
