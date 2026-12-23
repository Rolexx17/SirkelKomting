import 'dart:math' as math;
import 'dart:ui'
    as ui
    show FragmentProgram, FragmentShader, Image, PictureRecorder;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'gambar_matang.dart';
import 'kaca_cair.dart';

/// 9-J17: "kaca isi" yang membelokkan latarnya (`shaders/kaca_isi.frag`), untuk
/// kartu dan tombol. Rumus optiknya sama dengan [KacaCair], tetapi yang
/// dibelokkan bukan isi layar, melainkan gambar latar halaman yang sudah matang
/// (GambarMatang). Karena itu cukup satu persegi ber-shader per kartu: tanpa
/// BackdropFilter, tanpa saveLayer, dan tanpa batas jumlah.
///
/// Berkas ini memuat shadernya, memeriksa arah gambarnya, dan mengisi nilainya.
/// Yang memasangnya: AlasKaca.
abstract final class KacaIsi {
  static const aset = 'shaders/kaca_isi.frag';

  /// Bawaannya false: di test semua kartu & tombol memakai cadangannya
  /// (BahanIsi) dengan susunan widget yang sama seperti tanpa lensa. Hanya
  /// `main.dart` yang menyalakannya, sebelum runApp.
  static bool diizinkan = false;

  /// Alat bantu di HP: tepi alas diwarnai menurut arah gambarnya: hijau = apa
  /// adanya, biru = dibalik, merah = alasnya berada di luar latar. Dinyalakan
  /// bersama pemeriksa kaca cair: `--dart-define=KACA_PERIKSA=true`.
  static bool periksa = const bool.fromEnvironment('KACA_PERIKSA');

  /// Lebar tepi yang melengkung; pada alas kecil paling lebar [porsiTepi] dari
  /// setengah sisi terpendeknya. 9-J18: lebih lebar & geserannya lebih pendek,
  /// sehingga tekukannya landai.
  static const lebarTepi = 28.0;
  static const porsiTepi = 0.95;

  /// Geseran gambar terjauh, tepat di tepi, untuk tepi selebar [lebarTepi].
  static const geseranTerjauh = 30.0;

  /// Isi kartu mencapai kepekatan penuhnya sejauh ini dari tepi.
  static const kedalaman = 22.0;

  /// Bentuk naiknya kepekatan isi (PANGKAT_ISI di shader).
  static const pangkatIsi = 0.62;

  /// Lebar tepi, geseran terjauh, dan kedalaman isi untuk alas seukuran [alas].
  static ({double tepi, double geser, double dalam}) optik(Size alas) {
    final setengah = alas.shortestSide / 2;
    final tepi = math.min(lebarTepi, porsiTepi * setengah);
    return (
      tepi: tepi,
      geser: geseranTerjauh * tepi / lebarTepi,
      dalam: math.min(kedalaman, setengah),
    );
  }

  /// Geseran gambar sejauh [dalam] px dari tepi alas seukuran [alas]: rumus yang
  /// sama dengan shadernya.
  @visibleForTesting
  static double geseran(double dalam, Size alas) {
    final (:tepi, :geser, dalam: _) = optik(alas);
    final t = (1 - dalam / tepi).clamp(0.0, 1.0);
    return t * t * t * geser;
  }

  /// Kepekatan isi sejauh [dalam] px dari tepi alas seukuran [alas], antara
  /// [tepi] dan [tengah]: rumus yang sama dengan shadernya.
  @visibleForTesting
  static double kepekatan(
    double dalam,
    Size alas, {
    required double tengah,
    required double tepi,
  }) {
    final penuh = optik(alas).dalam;
    final t = math.pow((dalam / penuh).clamp(0.0, 1.0), pangkatIsi).toDouble();
    return tepi + (tengah - tepi) * t * t * t * (t * (6 * t - 15) + 10);
  }

  static ui.FragmentProgram? _program;

  /// true setelah shadernya siap dan lulus uji arah.
  static ValueListenable<bool> get siap => _siap;
  static final _siap = ValueNotifier<bool>(false);

  /// Hasil uji arah: gambar buatan toImage terbaca terbalik di mesin ini.
  static bool get terbalik => _terbalik;
  static bool _terbalik = false;

  /// Dipanggil sekali di main.dart tanpa ditunggu; layar pertama tidak
  /// tertahan.
  static Future<void> muat() async {
    if (_siap.value) return;
    try {
      final program = await ui.FragmentProgram.fromAsset(aset);
      _terbalik = await _ujiArah(program);
      _program = program;
      _siap.value = true;
    } on Object catch (galat) {
      // Cadangannya tetap dipakai.
      debugPrint('Kaca isi tidak tersedia: $galat');
    }
  }

  @visibleForTesting
  static void lupakan() {
    _siap.value = false;
    _program = null;
    _terbalik = false;
  }

  /// Shader baru untuk satu alas; null sebelum [siap]. Pemakainya yang
  /// men-dispose.
  static ui.FragmentShader? buat() => _program?.fragmentShader();

  /// Satu-satunya uji arah y. Gambar uji (merah di atas, biru di bawah) dibuat
  /// lewat jalan yang sama dengan latar matang, lalu dibaca shader ini. Bila
  /// atasnya terbaca biru, mesinnya membalik gambar dan shader membalikkannya
  /// lagi. Warna lain berarti shadernya tidak bisa dipercaya.
  static Future<bool> _ujiArah(ui.FragmentProgram program) async {
    const lebar = 4, tinggi = 8;
    // Tidak digambar dari titik asal, sehingga koordinat lokal shader ikut
    // teruji.
    const geser = 2;
    const kotak = Rect.fromLTWH(0, 0, 4, 8);
    const merah = Color.from(alpha: 1, red: 1, green: 0, blue: 0);
    const biru = Color.from(alpha: 1, red: 0, green: 0, blue: 1);
    final uji = await _rekam(lebar, tinggi, (canvas) {
      canvas
        ..drawRect(const Rect.fromLTWH(0, 0, 4, 4), Paint()..color = merah)
        ..drawRect(const Rect.fromLTWH(0, 4, 4, 4), Paint()..color = biru);
    });
    final shader = program.fragmentShader();
    ui.Image? hasil;
    try {
      _isiNilai(shader, [
        kotak.width, kotak.height, //
        for (var i = 0; i < _banyakNilai - 3; i++) 0,
        _modeUjiArah,
      ]);
      shader
        ..setImageSampler(0, uji)
        ..setImageSampler(1, uji);
      hasil = await _rekam(lebar + geser, tinggi, (canvas) {
        canvas
          ..translate(geser.toDouble(), 0)
          ..drawRect(kotak, Paint()..shader = shader);
      });
      final data = await hasil.toByteData();
      final piksel = data!.buffer.asUint8List();
      final atas = _warnaUji(piksel, (lebar + geser) + geser + 1);
      final bawah = _warnaUji(piksel, (lebar + geser) * 6 + geser + 1);
      if (atas == null || bawah == null || atas == bawah) {
        throw StateError('uji arah gagal');
      }
      return atas == _WarnaUji.biru;
    } finally {
      hasil?.dispose();
      shader.dispose();
      uji.dispose();
    }
  }

  static _WarnaUji? _warnaUji(Uint8List piksel, int ke) {
    final merah = piksel[ke * 4];
    final biru = piksel[ke * 4 + 2];
    if (merah > 200 && biru < 60) return _WarnaUji.merah;
    if (biru > 200 && merah < 60) return _WarnaUji.biru;
    return null;
  }

  static Future<ui.Image> _rekam(
    int lebar,
    int tinggi,
    void Function(Canvas canvas) lukis,
  ) async {
    final perekam = ui.PictureRecorder();
    lukis(Canvas(perekam));
    final rekaman = perekam.endRecording();
    try {
      return await rekaman.toImage(lebar, tinggi);
    } finally {
      rekaman.dispose();
    }
  }

  /// Banyak nilai float di shader, dan nilai terakhirnya untuk uji arah.
  static const _banyakNilai = 40;
  static const _modeUjiArah = 2.0;

  static void _isiNilai(ui.FragmentShader shader, List<double> nilai) {
    assert(nilai.length == _banyakNilai);
    for (final (i, n) in nilai.indexed) {
      shader.setFloat(i, n);
    }
  }

  /// Mengisi [shader] untuk alas seukuran [alas] yang di atas latar berukuran
  /// [latar] menempati [letak] (sudah termasuk geseran latarnya).
  ///
  /// [tengah] & [diTepi]: kepekatan [isi]; [belok]: 1 = penuh, lebih dari 1 =
  /// ditekan; [lapisan]: warna tekan di atas semuanya; [hadir]: 0–1, untuk
  /// memudar dari cadangannya; [terang] & [kilau]: lihat [CahayaKaca.warna];
  /// [gambarTepi] false = garis tepinya digambar BentukKaca milik kartunya.
  static void isi(
    ui.FragmentShader shader, {
    required PasanganMatang gambar,
    required Size alas,
    required Rect letak,
    required Size latar,
    required BorderRadius sudut,
    required Color isi,
    required double tengah,
    required double diTepi,
    required Color terang,
    required Color kilau,
    required bool gambarTepi,
    required double belok,
    required Color lapisan,
    required double hadir,
  }) {
    final (:tepi, :geser, :dalam) = optik(alas);
    _isiNilai(shader, [
      alas.width, alas.height, //
      letak.left, letak.top, letak.width, letak.height, //
      latar.width, latar.height, //
      sudut.topLeft.x, sudut.topRight.x, //
      sudut.bottomRight.x, sudut.bottomLeft.x, //
      isi.r, isi.g, isi.b, tengah, //
      tepi, geser * belok, dalam, diTepi, //
      terang.r, terang.g, terang.b, terang.a, //
      CahayaKaca.arah.dx, CahayaKaca.arah.dy, //
      CahayaKaca.dasar, CahayaKaca.balik, //
      CahayaKaca.letakGaris, CahayaKaca.lebarGaris, //
      CahayaKaca.lebarKilau, kilau.a, //
      lapisan.r, lapisan.g, lapisan.b, lapisan.a, //
      hadir, gambarTepi ? 1 : 0, _terbalik ? 1 : 0, periksa ? 1 : 0,
    ]);
    shader
      ..setImageSampler(0, gambar.tajam, filterQuality: FilterQuality.low)
      ..setImageSampler(
        1,
        gambar.lembut ?? gambar.tajam,
        filterQuality: FilterQuality.low,
      );
  }
}

/// Warna yang dikenali uji arah.
enum _WarnaUji { merah, biru }
