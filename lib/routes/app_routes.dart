import 'package:flutter/widgets.dart';

import '../features/auth/daftar_screen.dart';
import '../features/auth/ketentuan_screen.dart';
import '../features/auth/masuk_screen.dart';
import '../features/buat_sirkel/buat_sirkel_screen.dart';
import '../features/materi/detail_materi_screen.dart';
import '../features/materi/pembaca_materi_screen.dart';
import '../features/notifikasi/notifikasi_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/pengaturan/bantuan_screen.dart';
import '../features/pengaturan/panduan_screen.dart';
import '../features/pengaturan/pengaturan_screen.dart';
import '../features/pengaturan/tentang_screen.dart';
import '../features/profil/pengajuan_mentor_screen.dart';
import '../features/profil/simpanan_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/sirkel/denah_screen.dart';
import '../features/sirkel/detail_sirkel_screen.dart';
import '../features/sirkel_saya/sirkel_saya_screen.dart';
import '../features/splash/splash_screen.dart';
import '../shared/widgets/latar_buram.dart';
import 'gambar_latar.dart';

/// Nama route (path) semua layar dan tabel pemetaannya ke widget layar (Bagian 12.5).
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const masuk = '/masuk';
  static const daftar = '/daftar';
  static const home = '/home';
  static const notifikasi = '/notifikasi';
  static const sirkelSaya = '/sirkel-saya';
  static const detailSirkel = '/detail-sirkel';
  static const buatSirkel = '/buat-sirkel';
  static const detailMateri = '/detail-materi';

  /// Pembaca materi; argumen `PembacaMateriArgumen` (id materi + bagian awal).
  static const pembacaMateri = '/pembaca-materi';
  static const pengajuanMentor = '/pengajuan-mentor';

  /// Denah lokasi sesi offline; argumen `DenahArgumen` (lokasi + id sirkel).
  static const denah = '/denah';

  // Drawer (6-C2) dan Simpanan (6-R5).
  static const simpanan = '/simpanan';
  static const pengaturan = '/pengaturan';
  static const bantuan = '/bantuan';
  static const tentang = '/tentang';

  /// Ketentuan penggunaan (7-R1); argumen `KetentuanArgumen` (dari Daftar atau bukan).
  static const ketentuan = '/ketentuan';

  /// Panduan pengguna baru bergambar (7-C2).
  static const panduan = '/panduan';

  // Navigasi dengan argumen: detailSirkel dan detailMateri dibuka dengan
  // `pushNamed(route, arguments: id)`. Id (String) tersimpan di RouteSettings,
  // lalu layar tujuan membacanya lewat `ModalRoute.of(context)?.settings.arguments`.
  // Karena itu cukup tabel `routes` biasa, tanpa onGenerateRoute.
  //
  // 9-J15: setiap halaman dibungkus LatarHalaman di sini, satu-satunya tempat selain
  // MainShell (gambarnya mengikuti tab). Splash berlatar primary penuh.
  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    onboarding: _berlatar(gambarLatarAwal, const OnboardingScreen()),
    masuk: _berlatar(gambarLatarAwal, const MasukScreen()),
    daftar: _berlatar(gambarLatarAwal, const DaftarScreen()),
    // 7.4: argumen int (opsional) = tab awal, dipakai MainShell.kembaliKeShell
    // bila halaman tanpa MainShell di bawahnya perlu kembali ke tab tertentu.
    home: (context) => MainShell(
      initialIndex: switch (ModalRoute.of(context)?.settings.arguments) {
        final int tab when tab >= 0 && tab <= MainShell.tabProfil => tab,
        _ => MainShell.tabBeranda,
      },
    ),
    notifikasi: _berlatar(gambarLatarUmum, const NotifikasiScreen()),
    sirkelSaya: _berlatar(gambarLatarUmum, const SirkelSayaScreen()),
    detailSirkel: _berlatar(gambarLatarSirkel, const DetailSirkelScreen()),
    buatSirkel: _berlatar(gambarLatarUmum, const BuatSirkelScreen()),
    detailMateri: _berlatar(gambarLatarMateri, const DetailMateriScreen()),
    // 9-J17: tanpa cincin, agar halaman bacaan tetap tenang.
    pembacaMateri: _berlatar(
      gambarLatarMateri,
      const PembacaMateriRute(),
      cincin: false,
    ),
    pengajuanMentor: _berlatar(gambarLatarUmum, const PengajuanMentorScreen()),
    denah: _berlatar(gambarLatarUmum, const DenahScreen()),
    simpanan: _berlatar(gambarLatarUmum, const SimpananScreen()),
    pengaturan: _berlatar(gambarLatarUmum, const PengaturanScreen()),
    bantuan: _berlatar(gambarLatarUmum, const BantuanScreen()),
    tentang: _berlatar(gambarLatarUmum, const TentangScreen()),
    ketentuan: _berlatar(gambarLatarUmum, const KetentuanScreen()),
    panduan: _berlatar(gambarLatarUmum, const PanduanScreen()),
  };

  /// Halaman [layar] di atas LatarHalaman bergambar [gambar]. Builder: hanya
  /// latarnya yang dibangun ulang saat gambarnya berganti.
  static WidgetBuilder _berlatar(
    String Function(BuildContext context) gambar,
    Widget layar, {
    bool cincin = true,
  }) =>
      (_) => Builder(
        builder: (context) =>
            LatarHalaman(path: gambar(context), cincin: cincin, child: layar),
      );
}
