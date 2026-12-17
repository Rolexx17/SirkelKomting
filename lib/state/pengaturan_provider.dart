import 'package:flutter/material.dart';

/// Pengaturan aplikasi: mode tema, notifikasi, dan waktu pengingat sesi.
class PengaturanProvider extends ChangeNotifier {
  static const pengingatMinimal = 5;
  static const pengingatMaksimal = 60;
  static const pengingatBawaan = 15;

  ThemeMode _modeTema = ThemeMode.light;
  bool _notifikasiAktif = true;
  int _pengingatMenit = pengingatBawaan;

  /// Terang / gelap / ikuti sistem; dipakai `MaterialApp.themeMode`.
  ThemeMode get modeTema => _modeTema;
  bool get notifikasiAktif => _notifikasiAktif;

  /// Menit sebelum sesi dimulai untuk mengingatkan (5–60).
  int get pengingatMenit => _pengingatMenit;

  void aturModeTema(ThemeMode mode) {
    if (mode == _modeTema) return;
    _modeTema = mode;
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
