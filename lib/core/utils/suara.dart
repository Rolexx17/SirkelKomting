import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 9-J22: suara pendek Sirkel; namanya = nama berkas di `assets/suara/`.
enum NadaSuara {
  /// Logo Splash mendarat di rumah maskot di Onboarding.
  muncul('muncul'),

  // 9-J23: pesan maskot, bersama geraknya (BannerKabar). Hanya kabar notifikasi,
  // termasuk lencana, yang bernada.
  lompat('lompat', rangkaian: true),
  buka('buka', rangkaian: true),
  kabar('kabar', rangkaian: true),
  tutup('tutup', rangkaian: true),
  mendarat('mendarat', rangkaian: true),

  /// Gabung sirkel, materi tuntas, sirkel terbit.
  berhasil('berhasil', penting: true),

  /// Bentrok jadwal, galat form, sandi salah.
  peringatan('peringatan', penting: true),

  // 9-R25: cerita Splash, urut waktunya.
  pembukaRuas1('pembuka_ruas1', rangkaian: true),
  pembukaRuas2('pembuka_ruas2', rangkaian: true),
  pembukaRuas3('pembuka_ruas3', rangkaian: true),
  pembukaMaskot('pembuka_maskot', rangkaian: true),
  pembukaTeman1('pembuka_teman1', rangkaian: true),
  pembukaTeman2('pembuka_teman2', rangkaian: true),
  pembukaTeman3('pembuka_teman3', rangkaian: true),
  pembukaLengkap('pembuka_lengkap', rangkaian: true),
  pembukaTerbang('pembuka_terbang', rangkaian: true);

  const NadaSuara(this.berkas, {this.penting = false, this.rangkaian = false});

  final String berkas;

  /// true = tetap berbunyi selama pembaca layar aktif.
  final bool penting;

  /// true = bagian dari rangkaian gerak (cerita Splash, pesan maskot) yang
  /// jaraknya sudah diatur geraknya. Tidak dibatasi [Suara.jarak], dan tidak
  /// membatasi yang lain: 9-J23: peringatan & momen berhasil tidak tertahan
  /// olehnya.
  final bool rangkaian;

  String get aset => '${Suara.folder}$berkas.wav';
}

/// 9-J22: SATU PINTU semua suara aplikasi, lewat satu [MethodChannel] ke SoundPool
/// di MainActivity.kt (tanpa paket). Berkasnya dimuat di sana sejak aplikasi
/// dibuka, di latar belakang; yang belum selesai dimuat tidak berbunyi.
///
/// DIAM, tanpa galat, bila salah satu benar:
/// - sakelar "Suara" di Pengaturan mati ([nyala]);
/// - aplikasi tidak di depan, atau platformnya bukan Android;
/// - pembaca layar aktif, kecuali yang [NadaSuara.penting];
/// - kurang dari [jarak] sejak suara sebelumnya, di luar yang
///   [NadaSuara.rangkaian];
/// - HP dalam mode senyap atau getar (diperiksa MainActivity.kt).
///
/// KESELAMATAN TEST: [diizinkan] bawaannya false, jadi kanalnya tidak dipanggil.
/// Hanya `main.dart` yang menyalakannya (pola yang sama dengan
/// GerakDiam.diizinkan).
///
/// Dasar: umpan balik multisensori yang hemat — suara hanya menandai kejadian yang
/// memang perlu diketahui, dan tidak pernah menjadi satu-satunya tandanya.
abstract final class Suara {
  static const folder = 'assets/suara/';

  @visibleForTesting
  static const kanal = MethodChannel('sirkel/suara');

  /// Dinyalakan sekali di main.dart sebelum runApp.
  static bool diizinkan = false;

  /// Sakelar "Suara"; diatur PengaturanProvider.
  static bool nyala = true;

  /// Jarak terpendek antara dua suara. Yang datang lebih cepat dilewati, bukan
  /// diantrekan: suara yang terlambat tidak lagi menandai apa pun.
  static const jarak = Duration(milliseconds: 150);

  /// Jam sekarang; diganti test.
  static DateTime Function() jam = DateTime.now;

  static DateTime? _terakhir;

  /// Untuk test: suara dari test sebelumnya tidak ikut dihitung.
  @visibleForTesting
  static void lupakan() => _terakhir = null;

  static bool get _bisa {
    if (!diizinkan ||
        !nyala ||
        kIsWeb ||
        defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    final keadaan = WidgetsBinding.instance.lifecycleState;
    return keadaan == null || keadaan == AppLifecycleState.resumed;
  }

  static bool get _pembacaLayar => WidgetsBinding
      .instance
      .platformDispatcher
      .accessibilityFeatures
      .accessibleNavigation;

  static void putar(NadaSuara nada) {
    if (!_bisa || (_pembacaLayar && !nada.penting)) return;
    if (!nada.rangkaian) {
      final sekarang = jam();
      final lalu = _terakhir;
      if (lalu != null) {
        final selisih = sekarang.difference(lalu);
        // Negatif = jam HP dimundurkan: jangan diam sampai jamnya terkejar.
        if (!selisih.isNegative && selisih < jarak) return;
      }
      _terakhir = sekarang;
    }
    _kirim(nada.berkas);
  }

  /// Tidak ditunggu siapa pun, dan kegagalannya tidak pernah sampai ke layar.
  static Future<void> _kirim(String berkas) async {
    try {
      await kanal.invokeMethod<void>('putar', berkas);
    } on PlatformException {
      // Suaranya tidak bisa diputar di HP ini.
    } on MissingPluginException {
      // Tidak ada penerimanya (cuplikan widget, mesin yang baru ditutup).
    }
  }
}
