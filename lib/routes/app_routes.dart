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
  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    onboarding: (_) => const OnboardingScreen(),
    masuk: (_) => const MasukScreen(),
    daftar: (_) => const DaftarScreen(),
    // 7.4: argumen int (opsional) = tab awal, dipakai MainShell.kembaliKeShell
    // bila halaman tanpa MainShell di bawahnya perlu kembali ke tab tertentu.
    home: (context) => MainShell(
      initialIndex: switch (ModalRoute.of(context)?.settings.arguments) {
        final int tab when tab >= 0 && tab <= MainShell.tabProfil => tab,
        _ => MainShell.tabBeranda,
      },
    ),
    notifikasi: (_) => const NotifikasiScreen(),
    sirkelSaya: (_) => const SirkelSayaScreen(),
    detailSirkel: (_) => const DetailSirkelScreen(),
    buatSirkel: (_) => const BuatSirkelScreen(),
    detailMateri: (_) => const DetailMateriScreen(),
    pembacaMateri: (_) => const PembacaMateriRute(),
    pengajuanMentor: (_) => const PengajuanMentorScreen(),
    denah: (_) => const DenahScreen(),
    simpanan: (_) => const SimpananScreen(),
    pengaturan: (_) => const PengaturanScreen(),
    bantuan: (_) => const BantuanScreen(),
    tentang: (_) => const TentangScreen(),
    ketentuan: (_) => const KetentuanScreen(),
    panduan: (_) => const PanduanScreen(),
  };
}
