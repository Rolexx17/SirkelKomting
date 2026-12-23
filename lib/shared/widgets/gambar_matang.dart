import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import 'cincin_latar.dart';
import 'kaca_buram.dart';

/// 9-J15: semua yang menentukan satu latar matang. Record, jadi dua resep yang
/// isinya sama setara dan bisa menjadi kunci simpanan [GambarMatang].
///
/// `warna` & `alfa`: lapisan permukaan di atas gambarnya; `nada`: isi
/// [NadaKaca]; `sigma`: piksel logis; `ukuran`: lihat [GambarMatang.bulatkan].
///
/// 9-J17: `cincin`: null = tanpa cincin; `berpasangan`: juga dibuat versi
/// lembutnya untuk alas kaca (LatarHalaman).
typedef ResepLatar = ({
  String path,
  Brightness tema,
  Color warna,
  double alfa,
  ({double rentang, double angkat, double kejenuhan}) nada,
  double sigma,
  Size ukuran,
  CincinLatar? cincin,
  bool berpasangan,
});

/// 9-J17: hasil matang satu latar. [tajam] = yang tampil di layar; [lembut] =
/// gambar yang sama, diburamkan, untuk bagian tengah alas kaca (null bila
/// resepnya tidak berpasangan).
class PasanganMatang {
  const PasanganMatang(this.tajam, [this.lembut]);

  final ui.Image tajam;
  final ui.Image? lembut;

  PasanganMatang clone() => PasanganMatang(tajam.clone(), lembut?.clone());

  void dispose() {
    tajam.dispose();
    lembut?.dispose();
  }
}

/// 9-J15: latar buram yang "dimatangkan" sekali menjadi gambar kecil: gambar
/// aset + blur + nada + lapisan permukaan, digambar di kanvas 1/[perkecil]
/// ukuran aslinya. Hasilnya pekat, jadi setiap frame cukup menggambar satu
/// gambar, tanpa filter.
///
/// 9-J17: latar halaman dimatangkan menjadi [PasanganMatang]: cincinnya
/// digambar tegas di kanvas seukuran layar (1 px per piksel logis), dan versi
/// lembutnya dibagikan ke kartu di atasnya.
///
/// Mengapa: Impeller tidak menyimpan hasil raster. ImageFiltered selayar penuh
/// dihitung ulang di setiap frame, juga di dalam RepaintBoundary.
class GambarMatang {
  GambarMatang._();

  /// Bawaannya false, sehingga test memakai cara lama (toImage tidak pernah
  /// selesai di waktu tiruan). Hanya `main.dart` yang menyalakannya.
  static bool diizinkan = false;

  /// Paling banyak sekian latar (pasang) disimpan; yang paling lama tidak
  /// dipakai dibuang lebih dulu.
  static const maksTersimpan = 6;

  /// Kanvasnya 1/6 ukuran layar. Blurnya tetap ± 6 piksel kanvas, jadi tidak
  /// ada detail yang hilang.
  static const perkecil = 6.0;

  /// Ukuran dibulatkan ke kelipatan ini (piksel logis), sehingga beda beberapa
  /// piksel tidak mematangkan gambar baru.
  static const kelipatan = 8.0;

  /// Lebar gambar aset saat didekode: cukup untuk gambar yang diburamkan.
  static const lebarAsal = 96;

  /// Gambar diperbesar sedikit agar tepi buramnya berada di luar area latar.
  static const skala = 1.25;

  /// 9-J17: versi lembut: buramnya (sigma, piksel logis) dan kanvasnya 1/4
  /// ukuran layar.
  static const sigmaLembut = 9.0;
  static const perkecilLembut = 4.0;

  /// Urut pemakaian: yang terakhir dipakai paling belakang.
  static final _tersimpan = <ResepLatar, PasanganMatang>{};
  static final _sedang = <ResepLatar, Future<bool>>{};

  /// Untuk test: banyak gambar yang tersimpan & yang pernah dimatangkan.
  static int get jumlahTersimpan => _tersimpan.length;
  static int get jumlahDimatangkan => _jumlahDimatangkan;
  static int _jumlahDimatangkan = 0;

  static Size bulatkan(Size ukuran) {
    double sisi(double s) => math.max(1, (s / kelipatan).round()) * kelipatan;
    return Size(sisi(ukuran.width), sisi(ukuran.height));
  }

  /// Gambar matang untuk [resep], atau null bila belum ada.
  ///
  /// Yang dikembalikan salinan pegangan (clone) milik pemanggil, yang wajib
  /// men-dispose-nya. Karena itu gambar yang sudah dibuang dari simpanan baru
  /// benar-benar dilepas setelah tidak ada lagi yang menampilkannya.
  static PasanganMatang? ambil(ResepLatar resep) {
    final gambar = _tersimpan.remove(resep);
    if (gambar == null) return null;
    _tersimpan[resep] = gambar;
    return gambar.clone();
  }

  /// Mematangkan [resep] bila belum ada; permintaan yang sama berbagi satu
  /// proses. false = gagal (pemanggil memakai cara lama).
  static Future<bool> siapkan(
    ResepLatar resep,
    ImageConfiguration konfigurasi,
  ) {
    if (_tersimpan.containsKey(resep)) return Future.value(true);
    return _sedang[resep] ??= _matangkan(resep, konfigurasi).whenComplete(() {
      // Bukan `=>`: whenComplete akan menunggu Future yang dikembalikan remove.
      _sedang.remove(resep);
    });
  }

  @visibleForTesting
  static void kosongkan() {
    for (final gambar in _tersimpan.values) {
      gambar.dispose();
    }
    _tersimpan.clear();
  }

  static Future<bool> _matangkan(
    ResepLatar resep,
    ImageConfiguration konfigurasi,
  ) async {
    ui.Image? asal;
    try {
      asal = await _muat(resep.path, konfigurasi);
      _simpan(resep, await _pasangan(resep, asal));
      return true;
    } on Object catch (galat) {
      debugPrint('Latar tidak bisa dimatangkan: $galat');
      return false;
    } finally {
      asal?.dispose();
    }
  }

  static void _simpan(ResepLatar resep, PasanganMatang gambar) {
    _jumlahDimatangkan++;
    _tersimpan[resep] = gambar;
    while (_tersimpan.length > maksTersimpan) {
      _tersimpan.remove(_tersimpan.keys.first)?.dispose();
    }
  }

  /// Gambar aset [path] selebar [lebarAsal], lewat ImageCache Flutter.
  static Future<ui.Image> _muat(String path, ImageConfiguration konfigurasi) {
    final hasil = Completer<ui.Image>();
    final aliran = ResizeImage(
      AssetImage(path),
      width: lebarAsal,
    ).resolve(konfigurasi);
    late final ImageStreamListener pendengar;
    pendengar = ImageStreamListener(
      (info, _) {
        if (!hasil.isCompleted) hasil.complete(info.image.clone());
        info.dispose();
        aliran.removeListener(pendengar);
      },
      onError: (galat, jejak) {
        if (!hasil.isCompleted) hasil.completeError(galat, jejak);
        aliran.removeListener(pendengar);
      },
    );
    aliran.addListener(pendengar);
    return hasil.future;
  }

  static Future<PasanganMatang> _pasangan(
    ResepLatar resep,
    ui.Image asal,
  ) async {
    final dasar = await _gambar(resep, asal);
    if (!resep.berpasangan) return PasanganMatang(dasar);
    ui.Image? tajam;
    try {
      tajam = await _tajam(resep, dasar);
      return PasanganMatang(tajam, await _lembut(resep, tajam));
    } on Object {
      tajam?.dispose();
      rethrow;
    } finally {
      dasar.dispose();
    }
  }

  /// Latar yang tampil: [dasar] seukuran layar, lalu cincinnya di atasnya.
  /// Tanpa cincin tidak ada tepi tegas, jadi [dasar] sudah cukup.
  static Future<ui.Image> _tajam(ResepLatar resep, ui.Image dasar) async {
    final cincin = resep.cincin;
    if (cincin == null) return dasar.clone();
    return _rekam(resep.ukuran, (canvas, kotak) {
      _penuhi(canvas, kotak, dasar, resep.warna);
      PelukisCincinLatar.lukis(canvas, kotak.size, cincin);
    });
  }

  static Future<ui.Image> _lembut(ResepLatar resep, ui.Image tajam) =>
      _rekam(resep.ukuran / perkecilLembut, (canvas, kotak) {
        canvas
          ..drawRect(kotak, Paint()..color = resep.warna.withValues(alpha: 1))
          ..saveLayer(
            kotak,
            Paint()
              ..imageFilter = ui.ImageFilter.blur(
                sigmaX: sigmaLembut / perkecilLembut,
                sigmaY: sigmaLembut / perkecilLembut,
                tileMode: TileMode.clamp,
              ),
          );
        _penuhi(canvas, kotak, tajam, resep.warna);
        canvas.restore();
      });

  /// [gambar] memenuhi [kotak] di atas [warna] yang pekat.
  static void _penuhi(Canvas canvas, Rect kotak, ui.Image gambar, Color warna) {
    canvas
      ..drawRect(kotak, Paint()..color = warna.withValues(alpha: 1))
      ..drawImageRect(
        gambar,
        Rect.fromLTWH(0, 0, gambar.width.toDouble(), gambar.height.toDouble()),
        kotak,
        Paint()..filterQuality = FilterQuality.medium,
      );
  }

  static Future<ui.Image> _rekam(
    Size ukuran,
    void Function(Canvas canvas, Rect kotak) lukis,
  ) async {
    final lebar = math.max(1, ukuran.width.round());
    final tinggi = math.max(1, ukuran.height.round());
    final perekam = ui.PictureRecorder();
    lukis(
      Canvas(perekam),
      Rect.fromLTWH(0, 0, lebar.toDouble(), tinggi.toDouble()),
    );
    final rekaman = perekam.endRecording();
    try {
      return await rekaman.toImage(lebar, tinggi);
    } finally {
      rekaman.dispose();
    }
  }

  /// Urutan & rumusnya sama dengan cara lama di LatarBuram, hanya di kanvas
  /// yang lebih kecil, sehingga perhitungan kontrasnya tetap berlaku.
  static Future<ui.Image> _gambar(ResepLatar resep, ui.Image asal) async {
    final lebar = math.max(1, (resep.ukuran.width / perkecil).round());
    final tinggi = math.max(1, (resep.ukuran.height / perkecil).round());
    final kotak = Rect.fromLTWH(0, 0, lebar.toDouble(), tinggi.toDouble());
    final besar = Rect.fromCenter(
      center: kotak.center,
      width: kotak.width * skala,
      height: kotak.height * skala,
    );
    // Tepinya tepat di batas piksel: tepi yang setengah tembus akan ikut
    // terbawa blur ke dalam gambar.
    final tujuan = Rect.fromLTRB(
      besar.left.floorToDouble(),
      besar.top.floorToDouble(),
      besar.right.ceilToDouble(),
      besar.bottom.ceilToDouble(),
    );
    final isi = Size(asal.width.toDouble(), asal.height.toDouble());
    final sumber = Alignment.center.inscribe(
      applyBoxFit(BoxFit.cover, isi, tujuan.size).source,
      Offset.zero & isi,
    );
    final nada = NadaKaca(
      rentang: resep.nada.rentang,
      angkat: resep.nada.angkat,
      kejenuhan: resep.nada.kejenuhan,
    );

    final perekam = ui.PictureRecorder();
    Canvas(perekam)
      ..drawRect(kotak, Paint()..color = resep.warna.withValues(alpha: 1))
      // Sekali saat dimatangkan, bukan di setiap frame.
      ..saveLayer(
        tujuan,
        Paint()
          ..imageFilter = nada.saringan(
            resep.sigma * skala / perkecil,
            tepi: TileMode.clamp,
          ),
      )
      ..drawImageRect(
        asal,
        sumber,
        tujuan,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore()
      ..drawRect(
        kotak,
        Paint()..color = resep.warna.withValues(alpha: resep.alfa),
      );
    final rekaman = perekam.endRecording();
    try {
      return await rekaman.toImage(lebar, tinggi);
    } finally {
      rekaman.dispose();
    }
  }
}

/// 9-J15: menampilkan [GambarMatang] untuk [resep]. Yang sudah tersimpan tampil
/// langsung; selain itu warna permukaan polos dulu, lalu gambarnya muncul
/// selama [AppMotion.latarMuncul]. [cadangan] dipakai bila gagal.
class TampilanMatang extends StatefulWidget {
  const TampilanMatang({
    super.key,
    required this.resep,
    required this.cadangan,
    this.saatSiap,
  });

  final ResepLatar resep;
  final Widget cadangan;

  /// 9-J17: dipanggil setiap gambar untuk [resep] mulai tampil, dengan pegangan
  /// yang menjadi milik penerimanya (wajib di-dispose). Bisa dipanggil di
  /// tengah build atau layout, jadi penerimanya tidak boleh membangun ulang
  /// widget.
  final void Function(ResepLatar resep, PasanganMatang gambar)? saatSiap;

  @override
  State<TampilanMatang> createState() => _TampilanMatangState();
}

class _TampilanMatangState extends State<TampilanMatang>
    with SingleTickerProviderStateMixin {
  late final AnimationController _muncul;

  /// Pegangan milik widget ini, dan resep gambarnya.
  PasanganMatang? _gambar;
  ResepLatar? _resepGambar;

  bool _memuat = false;
  bool _gagal = false;

  @override
  void initState() {
    super.initState();
    _muncul = AnimationController(vsync: this, duration: AppMotion.latarMuncul);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _perbarui();
  }

  @override
  void didUpdateWidget(TampilanMatang oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resep == widget.resep) return;
    _gagal = false;
    _perbarui();
  }

  @override
  void dispose() {
    _gambar?.dispose();
    _muncul.dispose();
    super.dispose();
  }

  void _pasang(ResepLatar? resep, PasanganMatang? gambar) {
    _gambar?.dispose();
    _gambar = gambar;
    _resepGambar = resep;
    if (resep != null && gambar != null) {
      widget.saatSiap?.call(resep, gambar.clone());
    }
  }

  /// Menyamakan gambar dengan resep widget saat ini.
  void _perbarui() {
    final resep = widget.resep;
    if (_gagal || _resepGambar == resep) return;
    final siap = GambarMatang.ambil(resep);
    if (siap != null) {
      _pasang(resep, siap);
      _muncul.value = 1;
      return;
    }
    // Bila hanya ukurannya yang berubah, gambar lama tetap tampil (diregangkan)
    // sampai penggantinya siap, agar tidak berkedip.
    final lama = _resepGambar;
    if (lama != null && !_hanyaBedaUkuran(lama, resep)) _pasang(null, null);
    // Satu proses per widget: selama ukurannya terus berubah, yang di antaranya
    // dilewati.
    if (!_memuat) unawaited(_matangkan(resep));
  }

  static bool _hanyaBedaUkuran(ResepLatar a, ResepLatar b) =>
      a.path == b.path &&
      a.tema == b.tema &&
      a.warna == b.warna &&
      a.alfa == b.alfa &&
      a.nada == b.nada;

  Future<void> _matangkan(ResepLatar resep) async {
    _memuat = true;
    final berhasil = await GambarMatang.siapkan(
      resep,
      createLocalImageConfiguration(context),
    );
    if (!mounted) return;
    _memuat = false;
    if (resep != widget.resep) {
      setState(_perbarui);
      return;
    }
    final siap = berhasil ? GambarMatang.ambil(resep) : null;
    final bersambung = _gambar != null;
    setState(() {
      _gagal = siap == null;
      _pasang(siap == null ? null : resep, siap);
    });
    if (siap == null || bersambung) return;
    // Umpan balik: latar muncul halus, sekali.
    if (AppMotion.durasi(context, AppMotion.latarMuncul) == Duration.zero) {
      _muncul.value = 1;
    } else {
      unawaited(_muncul.forward(from: 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_gagal) return widget.cadangan;
    final gambar = _gambar;
    return ColoredBox(
      color: widget.resep.warna,
      child: gambar == null
          ? const SizedBox.expand()
          : RawImage(
              image: gambar.tajam,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              opacity: _muncul,
            ),
    );
  }
}
