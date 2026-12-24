import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// 9-J22: suara pendek Sirkel; namanya = nama berkas di `assets/suara/`.
enum NadaSuara {
  /// Panel, sapaan, fakta acak, dan konfirmasi tanpa hati.
  muncul('muncul'),

  /// Kabar notifikasi, termasuk lencana.
  kabar('kabar'),

  /// Konfirmasi "disimpan" (dengan hati).
  simpan('simpan'),

  /// Gabung sirkel, materi tuntas, sirkel terbit.
  berhasil('berhasil', penting: true),

  /// Bentrok jadwal, galat form, sandi salah.
  peringatan('peringatan', penting: true),

  /// Pesannya menutup dan tidak langsung diganti pesan lain.
  pulang('pulang'),

  // 9-R25: cerita Splash, urut waktunya.
  pembukaRuas1('pembuka_ruas1', pembuka: true),
  pembukaRuas2('pembuka_ruas2', pembuka: true),
  pembukaRuas3('pembuka_ruas3', pembuka: true),
  pembukaMaskot('pembuka_maskot', pembuka: true),
  pembukaTeman1('pembuka_teman1', pembuka: true),
  pembukaTeman2('pembuka_teman2', pembuka: true),
  pembukaTeman3('pembuka_teman3', pembuka: true),
  pembukaLengkap('pembuka_lengkap', pembuka: true),
  pembukaTerbang('pembuka_terbang', pembuka: true);

  const NadaSuara(this.berkas, {this.penting = false, this.pembuka = false});

  final String berkas;

  /// true = tetap berbunyi selama pembaca layar aktif.
  final bool penting;

  /// true = bagian cerita Splash: jaraknya sudah diatur ceritanya, jadi tidak
  /// ikut dibatasi [Suara.jarak].
  final bool pembuka;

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
/// - kurang dari [jarak] sejak suara sebelumnya (satu kejadian = satu suara);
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
    final sekarang = jam();
    final lalu = _terakhir;
    if (!nada.pembuka && lalu != null) {
      final selisih = sekarang.difference(lalu);
      // Negatif = jam HP dimundurkan: jangan diam sampai jamnya terkejar.
      if (!selisih.isNegative && selisih < jarak) return;
    }
    _terakhir = sekarang;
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
