/// Teks statis kerangka navigasi (NavigationBar, NavigationRail, Drawer).
class ShellStrings {
  ShellStrings._();

  static const beranda = 'Beranda';
  static const jelajah = 'Jelajah';
  static const materi = 'Materi';
  static const profil = 'Profil';
  static const menu = 'Menu';

  // 9-C11: info singkat di atas kapsul tab.
  /// Tooltip & label pembaca layar, contoh "Limit & Turunan, Besok, 19.00".
  static String infoSingkat(String judul, String keterangan) =>
      '$judul, $keterangan';
  static const sembunyikan = 'Sembunyikan';

  // Drawer
  static const sirkelSaya = 'Sirkel saya';
  static const simpanan = 'Simpanan';
  static const pengaturan = 'Pengaturan';
  static const panduan = 'Panduan aplikasi';
  static const turInteraktif = 'Tur interaktif';
  static const turInteraktifSub = 'Sorotan langsung di layar aplikasi';
  static const panduanBergambar = 'Panduan bergambar';
  static const panduanBergambarSub = 'Lima langkah singkat dengan contoh';
  static const bantuan = 'Bantuan & FAQ';
  static const tentang = 'Tentang Sirkel';
  static const keluar = 'Keluar';

  /// 8-C3: kepala Drawer, contoh "Sistem Informasi · Semester 1" (sama dengan
  /// Profil; semester 9–14 "Tingkat akhir").
  static String prodiSemester(String prodi, String semester) =>
      '$prodi · $semester';
}
