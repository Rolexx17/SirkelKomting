import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';
import '../../features/maskot/pintasan_maskot.dart';

/// 9-C16: tempat maskot tinggal di sebuah halaman (RumahMaskot).
abstract interface class TempatMaskot {
  /// Kotaknya di layar; null bila tidak terlihat (tergulir, atau halamannya
  /// tertutup).
  Rect? kotakTerlihat();

  /// Warna ruas cincinnya di sini; null = warna bawaan.
  List<Color>? get warnaRuas;

  /// 9-J14: pintasan halamannya; null = halaman ini hanya disapa.
  SumberPintasan? get sumberPintasan;

  /// Nama route halamannya, untuk sapaan yang sesuai layarnya.
  String? get namaLayar;

  /// Maskot baru saja pulang: rumahnya memantul sekali.
  void mendarat();
}

/// 9-C16: badan maskot yang sedang hidup di layar (MaskotSirkel).
abstract interface class BadanMaskot {
  /// Titik tengahnya di layar; null bila belum disusun.
  Offset? get tengahDiLayar;

  /// Tidur atau arah liriknya berubah.
  void saatBerubah();
  void berkedip();
}

/// 9-C16: pengendali bersama semua maskot. Setiap halaman punya rumahnya sendiri,
/// tetapi maskotnya terasa satu makhluk, karena yang di sini hanya ada satu:
///
/// - rumah aktif ([kotakRumah]): milik halaman teratas & tab yang tampil. Rumah
///   lain diam: tanpa kedip, tanpa Timer, dan pesan tidak keluar dari sana;
/// - keluar atau di rumah ([diLuar]): selama ia menyampaikan pesan, tidak ada
///   maskot kedua di halaman;
/// - tidur, kedip, dan arah lirik. Timernya hanya berjalan selama ada badan yang
///   hidup ([hidupkan]), jadi tidak pernah tertinggal.
///
/// Dasar: rasa terhubung (Self-Determination Theory) — teman yang sama menemani
/// di semua halaman, bukan gambar yang berulang.
class KendaliMaskot extends ChangeNotifier {
  KendaliMaskot._();

  static final bersama = KendaliMaskot._();

  // ---- Rumah ----

  /// Rumah yang mengaku aktif, urut masuknya. Berupa kumpulan, bukan satu
  /// penunjuk: saat berpindah halaman atau tab, rumah lama dan baru memperbarui
  /// dirinya bergantian di frame yang sama, dan rumah lama yang pamit tidak
  /// boleh ikut menghapus rumah yang baru.
  final _rumah = <TempatMaskot>{};

  TempatMaskot? get rumahAktif => _rumah.isEmpty ? null : _rumah.last;

  /// Kotak rumah aktif di layar; null bila tidak ada yang terlihat.
  Rect? get kotakRumah => terhalang ? null : rumahAktif?.kotakTerlihat();

  /// Dipanggil rumahnya sendiri, juga di tengah build: tidak memberi tahu siapa
  /// pun. Yang sudah aktif tetap di urutannya.
  void aturAktif(TempatMaskot rumah, {required bool aktif}) {
    if (aktif) {
      _rumah.add(rumah);
    } else {
      _rumah.remove(rumah);
    }
  }

  // ---- Halangan (SembunyikanMaskot) ----

  /// Pemilik halangan → true bila rumahnya hanya tertutup (Drawer), false bila
  /// tidak digambar sama sekali (tur).
  final _halangan = <Object, bool>{};

  /// true = rumah di halaman sedang tertutup atau disembunyikan.
  bool get terhalang => _halangan.isNotEmpty;

  /// true = tidak ada maskot di halaman maupun di pesan.
  bool get tersembunyi => _halangan.containsValue(false);

  void halangi(Object pemilik, {required bool hanyaMenutupi}) {
    if (_halangan[pemilik] == hanyaMenutupi) return;
    _halangan[pemilik] = hanyaMenutupi;
    _beriTahu();
  }

  void lepasHalangan(Object pemilik) {
    if (_halangan.remove(pemilik) != null) _beriTahu();
  }

  // ---- Keluar menyampaikan pesan ----

  Object? _pembawaPesan;

  /// true selama maskot berada di pesannya (atau terbang dari Splash).
  bool get diLuar => _pembawaPesan != null;

  void keluar(Object pembawa) {
    if (identical(_pembawaPesan, pembawa)) return;
    _pembawaPesan = pembawa;
    _beriTahu();
  }

  /// [memantul]: rumah aktifnya memantul sekali saat ia mendarat.
  void pulang(Object pembawa, {bool memantul = false}) {
    if (!identical(_pembawaPesan, pembawa)) return;
    _pembawaPesan = null;
    if (memantul) rumahAktif?.mendarat();
    _beriTahu();
  }

  /// Aksi ketuk maskot, diisi BannerKabar; null = tidak ada yang menyampaikan
  /// sapaannya.
  VoidCallback? saatDiketuk;

  // ---- 9-J14: sapaan otomatis & kartu ----

  /// Menyampaikan sapaan otomatis dari halaman itu, diisi BannerKabar; false =
  /// sekarang belum boleh.
  bool Function(PintasanMaskot pintasan, SumberPintasan sumber)? saatMenyapa;

  /// Kunci sapaan yang sudah disampaikan selama aplikasi berjalan
  /// ([PintasanMaskot.sapaan]).
  final sudahDisapa = <String>{};

  /// 9-C22: true selama kartu kabar atau panel pintasan terbuka, diisi
  /// BannerKabar. Tombol kembali milik kartu itu dulu, jadi halaman yang
  /// menangani tombol kembalinya sendiri (PopScope) mengabaikannya selama ini.
  bool kartuTerbuka = false;

  /// Bisa dipanggil di tengah build (initState & dispose): pendengarnya diberi
  /// tahu setelah frame itu.
  void _beriTahu() {
    final penjadwal = SchedulerBinding.instance;
    if (penjadwal.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      penjadwal.addPostFrameCallback((_) => notifyListeners());
    } else {
      notifyListeners();
    }
  }

  // ---- Hidup saat diam: kedip, lirik, tidur ----

  BadanMaskot? _badan;
  Timer? _tungguKedip;
  Timer? _tungguTidur;
  int _giliranKedip = 0;
  bool _tidur = false;
  Offset _lirik = Offset.zero;

  bool get tidur => _tidur;

  /// Arah sentuhan terakhir dari maskot (vektor satuan).
  Offset get lirik => _lirik;

  /// [badan] mulai berkedip, melirik ke sentuhan, dan tidur setelah
  /// [AppMotion.batasDiam] tanpa sentuhan. Badan sebelumnya berhenti.
  void hidupkan(BadanMaskot badan) {
    if (_badan == null) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_saatDisentuh);
    }
    _badan = badan;
    _bangun();
  }

  void diamkan(BadanMaskot badan) {
    // Badan di halaman baru bisa hidup sebelum yang lama berhenti.
    if (!identical(_badan, badan)) return;
    _badan = null;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_saatDisentuh);
    _tungguKedip?.cancel();
    _tungguTidur?.cancel();
    _tungguKedip = null;
    _tungguTidur = null;
    _giliranKedip = 0;
    _tidur = false;
    _lirik = Offset.zero;
  }

  void _saatDisentuh(PointerEvent e) {
    if (e is! PointerDownEvent) return;
    final tengah = _badan?.tengahDiLayar;
    if (tengah != null) {
      final arah = e.position - tengah;
      _lirik = arah.distance == 0 ? Offset.zero : arah / arah.distance;
    }
    _bangun();
    _badan?.saatBerubah();
  }

  void _bangun() {
    _tidur = false;
    _tungguTidur?.cancel();
    _tungguTidur = Timer(AppMotion.batasDiam, _tidurkan);
    if (_tungguKedip == null) _jadwalkanKedip();
  }

  void _tidurkan() {
    _tungguKedip?.cancel();
    _tungguKedip = null;
    _tidur = true;
    _lirik = Offset.zero;
    _badan?.saatBerubah();
  }

  void _jadwalkanKedip() {
    const jeda = AppMotion.jedaKedip;
    _tungguKedip = Timer(jeda[_giliranKedip++ % jeda.length], () {
      _badan?.berkedip();
      _jadwalkanKedip();
    });
  }
}
