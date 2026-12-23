import 'package:flutter/material.dart';

/// 9-C7: gerak & animasi aplikasi.
/// - [selaluTampil] (bawaan): animasi berjalan walau animasi sistem HP mati;
/// - [ikutiSistem]: mengikuti pengaturan animasi HP;
/// - [kurangi]: tanpa geser, pantul, dan perbesaran.
enum ModeGerak { selaluTampil, ikutiSistem, kurangi }

/// Pengaturan aplikasi: mode tema, gerak & animasi, transparansi, info singkat,
/// maskot, notifikasi, dan waktu pengingat sesi.
class PengaturanProvider extends ChangeNotifier {
  /// Dipanggil dengan nama publiknya: `PengaturanProvider(modeGerak: …)`.
  PengaturanProvider({this._modeGerak = ModeGerak.selaluTampil});

  static const pengingatMinimal = 5;
  static const pengingatMaksimal = 60;
  static const pengingatBawaan = 15;

  ThemeMode _modeTema = ThemeMode.light;
  ModeGerak _modeGerak;
  bool _kurangiTransparansi = false;
  bool _infoSingkat = true;
  bool _maskot = true;
  bool _sapaanMaskot = true;
  bool _notifikasiAktif = true;
  int _pengingatMenit = pengingatBawaan;

  /// Terang / gelap / ikuti sistem; dipakai `MaterialApp.themeMode`.
  ThemeMode get modeTema => _modeTema;

  /// Diterapkan ke seluruh aplikasi oleh `GerakAplikasi`.
  ModeGerak get modeGerak => _modeGerak;

  /// 9-C8: true = semua bahan kaca menjadi solid, tanpa blur (seperti "Reduce
  /// Transparency" di iOS). Dibaca KacaBuram & LatarBuram.
  bool get kurangiTransparansi => _kurangiTransparansi;

  /// 9-C11: info singkat di atas kapsul tab. Menyalakannya lagi juga
  /// mengembalikan info yang pernah disembunyikan (MainShell).
  bool get infoSingkat => _infoSingkat;

  /// 9-R14: maskot di judul setiap halaman (9-C16). false = tidak ada maskot;
  /// pesannya (kabar & konfirmasi singkat) tetap muncul di atas layar.
  bool get maskot => _maskot;

  /// 9-J14: maskot boleh menyapa tanpa diketuk. Hanya berlaku selama [maskot]
  /// menyala; pilihannya tetap tersimpan saat maskotnya dimatikan.
  bool get sapaanMaskot => _sapaanMaskot;
  bool get notifikasiAktif => _notifikasiAktif;

  /// Menit sebelum sesi dimulai untuk mengingatkan (5–60).
  int get pengingatMenit => _pengingatMenit;

  void aturModeTema(ThemeMode mode) {
    if (mode == _modeTema) return;
    _modeTema = mode;
    notifyListeners();
  }

  void aturModeGerak(ModeGerak mode) {
    if (mode == _modeGerak) return;
    _modeGerak = mode;
    notifyListeners();
  }

  void aturKurangiTransparansi(bool kurangi) {
    if (kurangi == _kurangiTransparansi) return;
    _kurangiTransparansi = kurangi;
    notifyListeners();
  }

  void aturInfoSingkat(bool aktif) {
    if (aktif == _infoSingkat) return;
    _infoSingkat = aktif;
    notifyListeners();
  }

  void aturMaskot(bool tampil) {
    if (tampil == _maskot) return;
    _maskot = tampil;
    notifyListeners();
  }

  void aturSapaanMaskot(bool aktif) {
    if (aktif == _sapaanMaskot) return;
    _sapaanMaskot = aktif;
    notifyListeners();
  }

  void aturNotifikasiAktif(bool aktif) {
    if (aktif == _notifikasiAktif) return;
    _notifikasiAktif = aktif;
    notifyListeners();
  }

  /// Nilai di luar 5–60 dipotong ke batas terdekat.
  void aturPengingatMenit(int menit) {
    final nilai = menit.clamp(pengingatMinimal, pengingatMaksimal);
    if (nilai == _pengingatMenit) return;
    _pengingatMenit = nilai;
    notifyListeners();
  }
}
