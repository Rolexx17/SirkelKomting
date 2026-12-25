import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';

/// 9-J20: kapan maskotnya menyampaikan fakta acak: layarnya sudah didiamkan
/// selama [AppMotion.diamFakta] DAN jedanya sudah lewat. Yang pertama menunggu
/// [AppMotion.jedaFaktaPertama] sejak masuk, berikutnya jeda acak
/// [AppMotion.jedaFakta], dan setelah digeser ke atas
/// [AppMotion.jedaFaktaDigeser].
///
/// Boleh tidaknya diputuskan penyampainya (BannerKabar). Bila sekarang belum
/// boleh, ditanyakan lagi setelah [AppMotion.diamFakta] berikutnya. Hanya Timer
/// sekali-jalan: tidak ada frame yang digambar selama menunggu, dan tidak ada
/// Timer selama aplikasinya tidak di depan atau belum masuk.
///
/// KESELAMATAN TEST: [diizinkan] bawaannya false. Hanya `main.dart` yang
/// menyalakannya (pola yang sama dengan LingkupPintasan.sapaanDiizinkan).
///
/// Dasar: tanpa dark pattern — hiburan kecil di saat kosong, tidak pernah menyela
/// yang sedang dikerjakan, dan makin jarang bila ditolak.
class JadwalFakta with WidgetsBindingObserver {
  JadwalFakta({required this.sampaikan, required this._acak});

  /// Menyampaikan satu fakta; false = sekarang belum boleh.
  final bool Function() sampaikan;
  final Random _acak;

  /// Dinyalakan sekali di main.dart sebelum runApp.
  static bool diizinkan = false;

  /// Sumber acak untuk jeda & urutan faktanya; diganti test.
  static Random Function() pengacak = Random.new;

  Timer? _tungguDiam;
  Timer? _tungguJeda;
  bool _berjalan = false;
  bool _sudahDiam = false;
  bool _jedaLewat = false;

  /// Sudah masuk; dipanggil berulang tidak mengubah apa pun.
  void mulai() {
    if (_berjalan || !diizinkan) return;
    _berjalan = true;
    WidgetsBinding.instance.addObserver(this);
    GestureBinding.instance.pointerRouter.addGlobalRoute(_saatDisentuh);
    _aturJeda(AppMotion.jedaFaktaPertama);
    _hitungDiam();
  }

  /// Keluar dari akun, atau penyampainya dibuang.
  void berhenti() {
    if (!_berjalan) return;
    _berjalan = false;
    WidgetsBinding.instance.removeObserver(this);
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_saatDisentuh);
    _tungguDiam?.cancel();
    _tungguJeda?.cancel();
  }

  /// Faktanya sudah pergi. [digeser] = ditolak dengan digeser ke atas.
  void selesai({bool digeser = false}) {
    if (!_berjalan) return;
    final (sedikit, banyak) = AppMotion.jedaFakta;
    _aturJeda(
      digeser
          ? AppMotion.jedaFaktaDigeser
          : sedikit +
                Duration(
                  seconds: _acak.nextInt((banyak - sedikit).inSeconds + 1),
                ),
    );
    _hitungDiam();
  }

  void _aturJeda(Duration lama) {
    _jedaLewat = false;
    _tungguJeda?.cancel();
    _tungguJeda = Timer(lama, () {
      _jedaLewat = true;
      _coba();
    });
  }

  void _hitungDiam() {
    _sudahDiam = false;
    _tungguDiam?.cancel();
    final keadaan = WidgetsBinding.instance.lifecycleState;
    if (keadaan != null && keadaan != AppLifecycleState.resumed) return;
    _tungguDiam = Timer(AppMotion.diamFakta, () {
      _sudahDiam = true;
      _coba();
    });
  }

  void _coba() {
    if (!_sudahDiam || !_jedaLewat) return;
    if (sampaikan()) {
      // Jeda berikutnya dihitung sejak faktanya pergi ([selesai]).
      _jedaLewat = false;
    } else {
      _hitungDiam();
    }
  }

  void _saatDisentuh(PointerEvent e) {
    if (e is PointerDownEvent ||
        e is PointerUpEvent ||
        e is PointerCancelEvent ||
        e is PointerSignalEvent ||
        e is PointerPanZoomStartEvent) {
      _hitungDiam();
    }
  }

  /// Tidak di depan: tidak ada yang ditunggu. Kembali ke depan: dihitung lagi
  /// dari awal.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _hitungDiam();
}
