import 'package:flutter/widgets.dart';

/// GlobalKey elemen yang disorot tur pengenalan. Dipasang di layar terkait
/// (Beranda, Jelajah, Ruang materi, MainShell, Profil); posisi elemen dibaca
/// lewat RenderBox.
class TurKunci {
  TurKunci._();

  // Beranda
  static final berandaSesi = GlobalKey(debugLabel: 'tur-beranda-sesi');
  static final berandaMataKuliah = GlobalKey(debugLabel: 'tur-beranda-mk');

  // Jelajah
  static final cariJelajah = GlobalKey(debugLabel: 'tur-cari-jelajah');
  static final filterJelajah = GlobalKey(debugLabel: 'tur-filter-jelajah');
  static final kartuSirkel = GlobalKey(debugLabel: 'tur-kartu-sirkel');

  // 9-R1: Ruang materi (chip "KRS saya", selalu tampil di baris filter)
  static final materiKrs = GlobalKey(debugLabel: 'tur-materi-krs');

  // Navigasi MainShell (NavigationBar di ponsel, ikon NavigationRail di layar lebar)
  static final navMateri = GlobalKey(debugLabel: 'tur-nav-materi');
  static final navMateriRail = GlobalKey(debugLabel: 'tur-nav-materi-rail');

  /// Label "Materi" di NavigationRail (≥ 840); digabung dengan ikonnya agar
  /// sorotan mencakup seluruh destinasi.
  static final navMateriRailLabel = GlobalKey(
    debugLabel: 'tur-nav-materi-rail-label',
  );
  static final navProfil = GlobalKey(debugLabel: 'tur-nav-profil');

  // 9-R1: destinasi Jelajah (bar & rail) dan Profil (rail) untuk langkah tab.
  static final navJelajah = GlobalKey(debugLabel: 'tur-nav-jelajah');
  static final navJelajahRail = GlobalKey(debugLabel: 'tur-nav-jelajah-rail');
  static final navJelajahRailLabel = GlobalKey(
    debugLabel: 'tur-nav-jelajah-rail-label',
  );
  static final navProfilRail = GlobalKey(debugLabel: 'tur-nav-profil-rail');
  static final navProfilRailLabel = GlobalKey(
    debugLabel: 'tur-nav-profil-rail-label',
  );

  // Profil
  static final jadiMentor = GlobalKey(debugLabel: 'tur-jadi-mentor');

  // 9-R1: seluruh kartu ajakan Jadi mentor (peserta) & kartu status mentor.
  static final kartuJadiMentor = GlobalKey(debugLabel: 'tur-kartu-jadi-mentor');
  static final kartuStatusMentor = GlobalKey(
    debugLabel: 'tur-kartu-status-mentor',
  );
}
