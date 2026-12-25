import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../core/constants/app_motion.dart';
import '../../features/maskot/pintasan_maskot.dart';
import 'maskot_sirkel.dart' show EfekMaskot, RautMaskot;
import 'reaksi_maskot.dart';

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

  /// 9-R16: true = gerak dikurangi atau pembaca layar aktif, jadi maskotnya
  /// tidak bereaksi dengan sendirinya.
  bool get tenang;

  /// 9-J24: kapsul judul tempat rumah ini berada; null = bukan di kapsul.
  KapsulMaskot? get kapsul;

  /// Maskot baru saja pulang: rumahnya memantul sekali.
  void mendarat();
}

/// 9-J24: kapsul judul berisi rumah maskot (KapsulJudul). Pesannya tumbuh dari
/// kapsul ini dan menyusut kembali ke sana.
abstract interface class KapsulMaskot {
  /// Kotak kacanya di layar; null selama kapsulnya tidak tampil.
  Rect? get kotakKapsul;

  /// Tempat maskotnya, dihitung dari pojok kiri atas kapsul itu.
  Rect get tempatMaskot;

  /// Isinya dengan gaya yang sama dan tempat maskot yang kosong, untuk digambar
  /// di lapisan pesan selama kapsul aslinya kosong.
  Widget get salinan;
}

/// 9-J24: pesan yang sedang tampil, untuk tombol di sekitarnya yang menyingkir
/// (SisihPesan).
abstract interface class PesanTampil {
  /// Memberi tahu setiap kali geraknya maju.
  Listenable get semua;

  /// 0–1: seberapa jauh tombol yang tertutup sudah menyingkir.
  double get sisih;

  /// Tempat pesannya di layar bila sudah terbuka; null = belum disusun.
  Rect? get kotakPenuh;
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

  /// 9-J24: kapsul judul rumah aktifnya; null bila rumahnya di tempat lain atau
  /// tidak terlihat.
  KapsulMaskot? get kapsulRumah {
    final kapsul = kotakRumah == null ? null : rumahAktif?.kapsul;
    return kapsul?.kotakKapsul == null ? null : kapsul;
  }

  /// Dipanggil rumahnya sendiri, juga di tengah build: tidak memberi tahu siapa
  /// pun. Yang sudah aktif tetap di urutannya.
  void aturAktif(TempatMaskot rumah, {required bool aktif}) {
    if (aktif) {
      _rumah.add(rumah);
    } else {
      _rumah.remove(rumah);
    }
    _perbaruiTampilan();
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

  /// 9-J24: pesan yang sedang tampil; null = tidak ada. Diubah lewat [aturPesan].
  final pesan = ValueNotifier<PesanTampil?>(null);

  /// [lama] tidak null = hanya bila yang tampil masih pesan itu. Boleh dipanggil
  /// di tengah build, seperti [_beriTahu].
  void aturPesan(PesanTampil? baru, {PesanTampil? lama}) {
    void atur() {
      if (lama == null || identical(pesan.value, lama)) pesan.value = baru;
    }

    final penjadwal = SchedulerBinding.instance;
    if (penjadwal.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      penjadwal.addPostFrameCallback((_) => atur());
    } else {
      atur();
    }
  }

  /// Aksi ketuk maskot, diisi BannerKabar; null = tidak ada yang menyampaikan
  /// sapaannya.
  VoidCallback? saatDiketuk;

  // ---- 9-J14: sapaan otomatis & kartu ----

  /// Menyampaikan sapaan otomatis dari halaman itu, diisi BannerKabar; false =
  /// sekarang belum boleh.
  bool Function(PintasanMaskot pintasan, SumberPintasan sumber)? saatMenyapa;

  /// 9-R24: menawarkan [PintasanMaskot] sebagai panel yang langsung terbuka,
  /// begitu maskotnya di rumah dan tidak ada pesan lain; diisi BannerKabar.
  ValueChanged<PintasanMaskot>? saatMenawarkan;

  /// Kunci sapaan yang sudah disampaikan selama aplikasi berjalan
  /// ([PintasanMaskot.sapaan]).
  final sudahDisapa = <String>{};

  /// 9-C22: true selama kartu kabar atau panel pintasan terbuka, diisi
  /// BannerKabar. Tombol kembali milik kartu itu dulu, jadi halaman yang
  /// menangani tombol kembalinya sendiri (PopScope) mengabaikannya selama ini.
  bool kartuTerbuka = false;

  /// 9-C30: menutup kartu itu bila sedang terbuka, diisi BannerKabar.
  VoidCallback? tutupKartu;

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
  /// [AppMotion.tidurMaskot] tanpa sentuhan. Badan sebelumnya berhenti.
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
    _perbaruiTampilan();
  }

  void _saatDisentuh(PointerEvent e) {
    if (e is! PointerDownEvent) return;
    final tadiTidur = _tidur;
    final tengah = _badan?.tengahDiLayar;
    if (tengah != null) {
      final arah = e.position - tengah;
      _lirik = arah.distance == 0 ? Offset.zero : arah / arah.distance;
    }
    _bangun();
    _badan?.saatBerubah();
    _batalkanBingung();
    _perbaruiTampilan();
    if (tadiTidur) reaksi(ReaksiMaskot.terbangun);
  }

  void _bangun() {
    _tidur = false;
    _tungguTidur?.cancel();
    _tungguTidur = Timer(AppMotion.tidurMaskot, _tidurkan);
    if (_tungguKedip == null) _jadwalkanKedip();
  }

  void _tidurkan() {
    _tungguKedip?.cancel();
    _tungguKedip = null;
    _tidur = true;
    _lirik = Offset.zero;
    _badan?.saatBerubah();
    _perbaruiTampilan();
  }

  void _jadwalkanKedip() {
    const jeda = AppMotion.jedaKedip;
    _tungguKedip = Timer(jeda[_giliranKedip++ % jeda.length], () {
      _badan?.berkedip();
      _jadwalkanKedip();
      // Jam malam bisa mulai selagi layarnya didiamkan.
      _perbaruiTampilan();
    });
  }

  // ---- 9-R16: reaksi ----

  /// Dinyalakan sekali di main.dart sebelum runApp (pola yang sama dengan
  /// GerakDiam.diizinkan). false (test) = selalu tampilan biasa, tanpa Timer.
  static bool reaksiDiizinkan = false;

  /// Jam sekarang; diganti test.
  static DateTime Function() jam = DateTime.now;

  /// Pukul 22.00–04.59: matanya setengah terpejam saat diam.
  static bool malam(DateTime waktu) => waktu.hour >= 22 || waktu.hour < 5;

  /// Tampilan maskot di rumah yang aktif. Terpisah dari pemberitahuan pengendali
  /// ini, jadi reaksi hanya membangun ulang maskotnya.
  final tampilan = ValueNotifier<TampilanMaskot>(TampilanMaskot.biasa);

  /// Semua rumah yang terpasang, aktif maupun tidak.
  final _terpasang = <TempatMaskot>{};

  ReaksiMaskot? _reaksi;
  Offset _arahReaksi = Offset.zero;
  Timer? _batasReaksi;

  ReaksiMaskot? _ditahan;
  Timer? _tungguTahan;
  int _sisaTahan = 0;

  bool _masihGulir = false;
  Timer? _tungguBingung;

  /// Kolom sandi yang sedang fokus → true bila isinya disembunyikan.
  final _sandi = <Object, bool>{};

  void pasang(TempatMaskot rumah) => _terpasang.add(rumah);

  /// Rumah terakhir dilepas → semua reaksi & Timernya ikut berakhir.
  void lepas(TempatMaskot rumah) {
    _terpasang.remove(rumah);
    if (_terpasang.isNotEmpty) return;
    _batasReaksi?.cancel();
    _batasReaksi = null;
    _reaksi = null;
    _arahReaksi = Offset.zero;
    _lupakanTahanan();
    _batalkanBingung();
    tampilan.value = TampilanMaskot.biasa;
  }

  /// SATU PINTU semua reaksi maskot. Matanya ke [sasaran] (titik di layar) atau
  /// ke [arah].
  ///
  /// Paling banyak satu reaksi per [AppMotion.reaksi], kecuali yang penting.
  /// Hanya bila rumahnya terlihat dan maskotnya tidak sedang di pesan. Baru
  /// diputuskan setelah frame berikutnya, karena aksi yang sama sering membuka
  /// halaman atau dialog; aksinya sendiri tidak menunggu apa pun.
  void reaksi(ReaksiMaskot baru, {Offset? sasaran, Offset arah = Offset.zero}) {
    if (!reaksiDiizinkan) return;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) => _terima(baru, sasaran, arah))
      ..ensureVisualUpdate();
  }

  /// Titik tengah [konteks] di layar, untuk `sasaran`; null bila belum disusun.
  static Offset? titikTengah(BuildContext? konteks) {
    final kotak = konteks?.findRenderObject();
    return kotak is RenderBox && kotak.attached && kotak.hasSize
        ? kotak.localToGlobal(kotak.size.center(Offset.zero))
        : null;
  }

  void _terima(ReaksiMaskot baru, Offset? sasaran, Offset arah) {
    if (!reaksiDiizinkan || _terpasang.isEmpty) return;
    final kotak = diLuar ? null : kotakRumah;
    if (kotak == null) {
      if (baru.ditahan) _tahan(baru);
      return;
    }
    if (!_boleh(baru)) return;
    final jarak = sasaran == null ? arah : sasaran - kotak.center;
    _mulai(baru, jarak.distance == 0 ? Offset.zero : jarak / jarak.distance);
  }

  bool _boleh(ReaksiMaskot baru) {
    if (baru.pasif && (rumahAktif?.tenang ?? true)) return false;
    final kini = _reaksi;
    return kini == null ||
        (baru.penting && !kini.penting) ||
        kini.diteruskan(baru);
  }

  void _mulai(ReaksiMaskot baru, Offset arah) {
    _reaksi = baru;
    _arahReaksi = arah;
    _masihGulir = false;
    _batasReaksi?.cancel();
    _batasReaksi = Timer(AppMotion.reaksi, _selesai);
    _perbaruiTampilan();
  }

  void _selesai() {
    // Masih menggulir ke arah yang sama: matanya tetap mengikuti.
    if (_reaksi == ReaksiMaskot.gulir && _masihGulir) {
      _masihGulir = false;
      _batasReaksi = Timer(AppMotion.reaksi, _selesai);
      return;
    }
    _batasReaksi = null;
    _reaksi = null;
    _arahReaksi = Offset.zero;
    _perbaruiTampilan();
  }

  /// Hanya satu (yang terbaru) yang ditunggu, paling lama
  /// [AppMotion.tahanReaksi].
  void _tahan(ReaksiMaskot baru) {
    _ditahan = baru;
    _sisaTahan =
        AppMotion.tahanReaksi.inMilliseconds ~/
        AppMotion.langkahTahan.inMilliseconds;
    _tungguTahan?.cancel();
    _tungguTahan = Timer(AppMotion.langkahTahan, _cobaTahanan);
  }

  void _cobaTahanan() {
    final reaksi = _ditahan;
    if (reaksi == null) return;
    if (!diLuar && kotakRumah != null) {
      _lupakanTahanan();
      if (_boleh(reaksi)) _mulai(reaksi, Offset.zero);
    } else if (--_sisaTahan <= 0) {
      _lupakanTahanan();
    } else {
      _tungguTahan = Timer(AppMotion.langkahTahan, _cobaTahanan);
    }
  }

  void _lupakanTahanan() {
    _tungguTahan?.cancel();
    _tungguTahan = null;
    _ditahan = null;
  }

  void _batalkanBingung() {
    _tungguBingung?.cancel();
    _tungguBingung = null;
  }

  /// Satu pendengar untuk gulir di semua halaman (dipasang BannerKabar). Selalu
  /// meneruskan pemberitahuannya.
  bool pantauGulir(ScrollNotification n) {
    if (!reaksiDiizinkan || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollUpdateNotification) {
      _masihGulir = true;
    } else if (n is UserScrollNotification) {
      _batalkanBingung();
      _masihGulir = false;
      switch (n.direction) {
        case ScrollDirection.reverse:
          reaksi(ReaksiMaskot.gulir, arah: const Offset(0, 1));
        case ScrollDirection.forward:
          reaksi(ReaksiMaskot.gulir, arah: const Offset(0, -1));
        case ScrollDirection.idle:
          if (_diDaftarKartu) {
            _tungguBingung = Timer(AppMotion.jedaBingung, () {
              _tungguBingung = null;
              if (_diDaftarKartu) reaksi(ReaksiMaskot.bingung);
            });
          }
      }
    }
    return false;
  }

  bool get _diDaftarKartu => rumahAktif?.sumberPintasan?.daftarKartu ?? false;

  /// Kolom sandi [pemilik]: selama fokus & [tersembunyi] maskot menutup mata,
  /// selama fokus & ditampilkan ia mengintip; null = tidak fokus lagi. Yang
  /// diterima hanya keadaannya, tidak pernah isinya.
  void aturSandi(Object pemilik, {required bool? tersembunyi}) {
    if (tersembunyi == null) {
      if (_sandi.remove(pemilik) == null) return;
    } else {
      if (!reaksiDiizinkan) return;
      _sandi[pemilik] = tersembunyi;
    }
    _perbaruiTampilan();
  }

  TampilanMaskot _hitungTampilan() {
    if (!reaksiDiizinkan) return TampilanMaskot.biasa;
    final tenang = rumahAktif?.tenang ?? true;
    final dasar = !tenang && malam(jam()) ? RautMaskot.kantuk : RautMaskot.diam;
    final sandi = tenang ? null : _sandi.values.lastOrNull;
    final kini = _reaksi;
    if (kini != null && (kini.penting || sandi == null)) {
      return TampilanMaskot(
        raut: kini.raut == RautMaskot.diam ? dasar : kini.raut,
        efek: kini.efek,
        lirik: _arahReaksi,
      );
    }
    if (sandi != null) {
      return TampilanMaskot(
        raut: sandi ? RautMaskot.tutupMata : RautMaskot.mengintip,
      );
    }
    return TampilanMaskot(
      raut: dasar,
      efek: _tidur ? EfekMaskot.dengkur : null,
    );
  }

  /// Bisa dipanggil di tengah build, seperti [_beriTahu].
  void _perbaruiTampilan() {
    if (!reaksiDiizinkan && tampilan.value == TampilanMaskot.biasa) return;
    final penjadwal = SchedulerBinding.instance;
    if (penjadwal.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      penjadwal.addPostFrameCallback((_) => tampilan.value = _hitungTampilan());
    } else {
      tampilan.value = _hitungTampilan();
    }
  }
}
