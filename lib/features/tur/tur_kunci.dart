import 'package:flutter/widgets.dart';

/// GlobalKey elemen yang disorot tur pengenalan. Dipasang di layar terkait
/// (Beranda, Jelajah, MainShell, Profil); posisi elemen dibaca lewat RenderBox.
class TurKunci {
  TurKunci._();

  // Beranda
  static final berandaSesi = GlobalKey(debugLabel: 'tur-beranda-sesi');
  static final berandaMataKuliah = GlobalKey(debugLabel: 'tur-beranda-mk');

  // Jelajah
  static final cariJelajah = GlobalKey(debugLabel: 'tur-cari-jelajah');
  static final filterJelajah = GlobalKey(debugLabel: 'tur-filter-jelajah');
  static final kartuSirkel = GlobalKey(debugLabel: 'tur-kartu-sirkel');

  // Navigasi MainShell (NavigationBar di ponsel, ikon NavigationRail di layar lebar)
  static final navMateri = GlobalKey(debugLabel: 'tur-nav-materi');
  static final navMateriRail = GlobalKey(debugLabel: 'tur-nav-materi-rail');

  /// Label "Materi" di NavigationRail (≥ 840); digabung dengan ikonnya agar
  /// sorotan mencakup seluruh destinasi.
  static final navMateriRailLabel = GlobalKey(
    debugLabel: 'tur-nav-materi-rail-label',
  );
  static final navProfil = GlobalKey(debugLabel: 'tur-nav-profil');

  // Profil
  static final jadiMentor = GlobalKey(debugLabel: 'tur-jadi-mentor');
}
