/// Teks statis kerangka navigasi (NavigationBar, NavigationRail, Drawer).
class ShellStrings {
  ShellStrings._();

  static const beranda = 'Beranda';
  static const jelajah = 'Jelajah';
  static const materi = 'Materi';
  static const profil = 'Profil';
  static const buatSirkel = 'Buat sirkel';
  static const menu = 'Menu';

  // Drawer
  static const sirkelSaya = 'Sirkel saya';
  static const simpanan = 'Simpanan';
  static const pengaturan = 'Pengaturan';
  static const panduan = 'Panduan aplikasi';
  static const bantuan = 'Bantuan & FAQ';
  static const tentang = 'Tentang Sirkel';
  static const keluar = 'Keluar';
  static String prodiAngkatan(String prodi, String angkatan) =>
      '$prodi · $angkatan';
}
