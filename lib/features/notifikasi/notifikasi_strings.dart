import 'notifikasi_screen.dart';

/// Teks statis layar Notifikasi.
class NotifikasiStrings {
  NotifikasiStrings._();

  static const judul = 'Notifikasi';
  static const tandaiSemuaDibaca = 'Tandai semua dibaca';
  // 8-C3: teks santai di keadaan kosong.
  static const kosongJudul = 'Belum ada kabar baru';
  static const kosongPesan =
      'Nanti kabar dari sirkel dan sesimu muncul di sini.';
  static const jelajahiSirkel = 'Jelajahi sirkel';

  static const geserDibaca = 'Tandai sudah dibaca';

  // 9-C1: kabar baru yang disampaikan maskot
  static String labelBanner(String teks) => 'Kabar baru: $teks';

  // 9-C21: kartu kabar yang ditarik ke bawah: tombolnya menurut tujuannya, dan
  // nama aksinya bagi pembaca layar
  static const lihatSirkel = 'Lihat sirkel';
  static const bukaProfil = 'Buka Profil';
  static const bukaNotifikasi = 'Buka Notifikasi';
  static const bacaLengkap = 'Baca kabar lengkap';

  // 9-C16: maskot di judul halaman & sapaannya saat diketuk
  static const maskot = 'Maskot Sirkel';
  static const sapaanMaskot = 'Hai, aku teman belajarmu di Sirkel';
  static const semuaSudahDibaca = 'Semua kabar sudah kamu baca';
  static String kabarBelumDibaca(int n) => '$n kabar belum dibaca';

  // Filter kategori
  static const kategoriKosongJudul = 'Kategori ini masih sepi';
  static const kategoriKosongPesan = 'Coba lihat kabar di kategori lain, yuk.';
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
