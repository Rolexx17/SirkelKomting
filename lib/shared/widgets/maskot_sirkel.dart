import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/theme/warna_sirkel.dart';
import 'gerak_diam.dart';
import 'kendali_maskot.dart';
import 'logo_sirkel.dart';

/// 9-R14: raut maskot. 9-R16: delapan raut baru.
enum RautMaskot {
  /// Mata bulat, senyum kecil.
  diam,

  /// Mata melengkung, senyum lebar; cincinnya berputar sekali.
  senang,

  /// Mata bulat, senyum lebar; cincinnya membal.
  kabar,

  /// Mata terpejam.
  tidur,

  /// Satu mata membesar dan kepalanya miring.
  penasaran,

  /// Mata & mulut membulat; cincinnya membal.
  kaget,

  /// Dua potong cincin menutup matanya.
  tutupMata,

  /// Geli: mata melengkung, senyum kecil, pipi berwarna aksen.
  malu,

  /// Alis naik di tengah dan mulut melengkung ke bawah.
  cemas,

  /// Mata bintang; cincinnya berputar sekali.
  bangga,

  /// 9-R16: menutup mata, tetapi satu mata mengintip.
  mengintip,

  /// 9-R16: mata setengah terpejam (jam malam).
  kantuk,
}

/// 9-R16: tanda kecil di sekitar kepala, sekali jalan selama
/// [AppMotion.efekMaskot]. 9-R21: diulang paling banyak [AppMotion.maksEfek] kali;
/// [dengkur] berjalan terus selama tidurnya ([PelukisDengkur]).
enum EfekMaskot { hati, percikan, dengkur, tanya, keringat }

/// 9-R14: bentuk wajah pada satu saat, sehingga raut berpindah halus. Semua
/// nilainya 0–1.
@immutable
class BentukRaut {
  const BentukRaut({
    this.lengkung = 0,
    this.pejam = 0,
    this.senyum = 0,
    this.mataKanan = 0,
    this.miring = 0,
    this.bulat = 0,
    this.tutup = 0,
    this.pipi = 0,
    this.cemas = 0,
    this.bintang = 0,
    this.intip = 0,
  });

  factory BentukRaut.untuk(RautMaskot raut) => switch (raut) {
    RautMaskot.diam => const BentukRaut(senyum: 0.3),
    RautMaskot.senang => const BentukRaut(lengkung: 1, senyum: 1),
    RautMaskot.kabar => const BentukRaut(senyum: 1),
    RautMaskot.tidur => const BentukRaut(pejam: 1, senyum: 0.15),
    RautMaskot.penasaran => const BentukRaut(
      senyum: 0.2,
      mataKanan: 1,
      miring: 1,
    ),
    RautMaskot.kaget => const BentukRaut(bulat: 1),
    RautMaskot.tutupMata => const BentukRaut(senyum: 0.5, tutup: 1),
    RautMaskot.malu => const BentukRaut(lengkung: 1, senyum: 0.5, pipi: 1),
    RautMaskot.cemas => const BentukRaut(senyum: 0.2, cemas: 1),
    RautMaskot.bangga => const BentukRaut(senyum: 0.8, bintang: 1),
    RautMaskot.mengintip => const BentukRaut(senyum: 0.5, tutup: 1, intip: 1),
    RautMaskot.kantuk => const BentukRaut(senyum: 0.2, pejam: 0.5),
  };

  /// Bentuk di antara [a] dan [b] pada [t] (0–1).
  factory BentukRaut.antara(BentukRaut a, BentukRaut b, double t) {
    double di(double dari, double ke) => lerpDouble(dari, ke, t)!;
    return BentukRaut(
      lengkung: di(a.lengkung, b.lengkung),
      pejam: di(a.pejam, b.pejam),
      senyum: di(a.senyum, b.senyum),
      mataKanan: di(a.mataKanan, b.mataKanan),
      miring: di(a.miring, b.miring),
      bulat: di(a.bulat, b.bulat),
      tutup: di(a.tutup, b.tutup),
      pipi: di(a.pipi, b.pipi),
      cemas: di(a.cemas, b.cemas),
      bintang: di(a.bintang, b.bintang),
      intip: di(a.intip, b.intip),
    );
  }

  /// 1 = mata melengkung ke atas (senang).
  final double lengkung;

  /// 1 = mata terpejam.
  final double pejam;

  /// 0 = senyum pendek, 1 = senyum lebar.
  final double senyum;

  /// 1 = mata kanan membesar (penasaran).
  final double mataKanan;

  /// 1 = kepala miring [PelukisMaskot.sudutMiring].
  final double miring;

  /// 1 = mata membesar dan mulut membulat (kaget).
  final double bulat;

  /// 1 = kedua mata tertutup potongan cincin.
  final double tutup;

  /// 1 = pipi berwarna aksen.
  final double pipi;

  /// 1 = beralis cemas dan mulut melengkung ke bawah.
  final double cemas;

  /// 1 = mata bintang.
  final double bintang;

  /// 1 = potongan cincin di mata kanan bergeser, sehingga matanya mengintip.
  final double intip;

  List<double> get _nilai => [
    lengkung,
    pejam,
    senyum,
    mataKanan,
    miring,
    bulat,
    tutup,
    pipi,
    cemas,
    bintang,
    intip,
  ];

  @override
  bool operator ==(Object other) =>
      other is BentukRaut && listEquals(other._nilai, _nilai);

  @override
  int get hashCode => Object.hashAll(_nilai);
}

/// 9-R16: letak bagian wajah untuk cincin berdiameter 1 yang berpusat di titik
/// (0, 0).
///
/// Kotak pembatas mata + mulut ([kotak]) selalu berpusat tepat di sana, apa pun
/// rautnya: letaknya dihitung dari ukuran bagian-bagiannya, bukan ditulis tetap.
@immutable
class SusunanWajah {
  const SusunanWajah._({
    required this.mataKiri,
    required this.mataKanan,
    required this.jariKiri,
    required this.jariKanan,
    required this.mulut,
    required this.lebarMulut,
    required this.dalamMulut,
    required this.kotak,
  });

  factory SusunanWajah.dari(BentukRaut raut) {
    final dasar = _jariMata * (1 + 0.25 * raut.bulat);
    final kiri = dasar * (1 - 0.1 * raut.mataKanan);
    final kanan = dasar * (1 + 0.38 * raut.mataKanan);
    final (lebarKiri, tinggiKiri) = _setengahMata(raut, kiri);
    final (lebarKanan, tinggiKanan) = _setengahMata(raut, kanan);

    final lebar =
        lerpDouble(0.06, 0.135, raut.senyum)! *
        (1 - 0.25 * raut.cemas) *
        (1 - raut.bulat);
    final dalam =
        lerpDouble(0.028, 0.085, raut.senyum)! *
        (1 - 2 * raut.cemas) *
        (1 - raut.bulat);
    const tebal = tebalGaris / 2;
    final bundar = jariMulut.height * raut.bulat;
    final atasMulut = _yMulut + math.min(math.min(0.0, dalam) - tebal, -bundar);
    final bawahMulut = _yMulut + math.max(math.max(0.0, dalam) + tebal, bundar);

    // Kotaknya dihitung setelah kepalanya miring, lalu geserannya dikembalikan
    // ke letak sebelum miring.
    final miring = PelukisMaskot.sudutMiring * raut.miring;
    Rect kotakDi(Offset pusat, double setengahLebar, double setengahTinggi) =>
        Rect.fromCenter(
          center: _putar(pusat, miring),
          width: setengahLebar * 2,
          height: setengahTinggi * 2,
        );
    final kotak = kotakDi(const Offset(-_xMata, _yMata), lebarKiri, tinggiKiri)
        .expandToInclude(
          kotakDi(const Offset(_xMata, _yMata), lebarKanan, tinggiKanan),
        )
        .expandToInclude(
          kotakDi(
            Offset(0, (atasMulut + bawahMulut) / 2),
            math.max(lebar + tebal, jariMulut.width * raut.bulat),
            (bawahMulut - atasMulut) / 2,
          ),
        );
    final geser = _putar(-kotak.center, -miring);
    return SusunanWajah._(
      mataKiri: const Offset(-_xMata, _yMata) + geser,
      mataKanan: const Offset(_xMata, _yMata) + geser,
      jariKiri: kiri,
      jariKanan: kanan,
      mulut: const Offset(0, _yMulut) + geser,
      lebarMulut: lebar,
      dalamMulut: dalam,
      kotak: kotak.shift(-kotak.center),
    );
  }

  static Offset _putar(Offset titik, double sudut) => sudut == 0
      ? titik
      : Offset(
          titik.dx * math.cos(sudut) - titik.dy * math.sin(sudut),
          titik.dx * math.sin(sudut) + titik.dy * math.cos(sudut),
        );

  static const _jariMata = 0.064;
  static const _xMata = 0.15;
  static const _yMata = -0.07;
  static const _yMulut = 0.085;

  /// Tebal garis mata yang melengkung, mulut, dan alis.
  static const tebalGaris = 0.045;

  /// Setengah lebar & tinggi mulut yang membulat.
  static const jariMulut = Size(0.052, 0.062);

  /// Mata yang melengkung atau terpejam digambar sebagai garis sejauh ini dari
  /// titik tengahnya (terhadap jari-jari mata).
  static const lebarGarisMata = 1.5;

  /// Bintang lebih besar daripada mata bulat, dan diturunkan [turunBintang]
  /// jari-jarinya agar kotaknya sepusat dengan matanya: ujung atasnya lebih jauh
  /// dari pusat daripada kedua kakinya.
  static const besarBintang = 1.8;
  static const turunBintang = 0.0955;

  final Offset mataKiri;
  final Offset mataKanan;
  final double jariKiri;
  final double jariKanan;
  final Offset mulut;

  /// Setengah lebar mulut, dan dalam lengkungnya (negatif = ke atas).
  final double lebarMulut;
  final double dalamMulut;
  final Rect kotak;

  /// Seberapa jauh mata berubah dari bulat menjadi garis (0–1).
  static double tertutup(BentukRaut raut, [double kedip = 0]) =>
      math.max(math.max(raut.pejam, kedip), math.min(1.0, raut.lengkung * 2));

  /// Dalam lekuk garis mata berjari-jari [jari]: negatif = melengkung ke atas
  /// (senang), positif = ke bawah (terpejam).
  static double lekuk(BentukRaut raut, double jari, [double kedip = 0]) =>
      raut.lengkung > 0
      ? -jari * 3 * raut.lengkung
      : jari * 1.4 * math.max(raut.pejam, kedip);

  /// Setengah lebar & tinggi mata berjari-jari [jari], berpusat di letaknya.
  static (double, double) _setengahMata(BentukRaut raut, double jari) {
    const tebal = tebalGaris / 2;
    final garis = tertutup(raut);
    final besar = jari * lerpDouble(1, besarBintang, raut.bintang)!;
    final lebar = besar * lerpDouble(1, 0.951, raut.bintang)!;
    final tinggi = besar * lerpDouble(1, 0.9045, raut.bintang)!;
    // Sampai setengah tertutup matanya masih bulatan yang memipih; setelah itu
    // baru menjadi garis.
    final setinggi = garis <= 0.5
        ? tinggi * (1 - garis)
        : lerpDouble(
            tinggi / 2,
            lekuk(raut, jari).abs() / 4 + tebal,
            garis * 2 - 1,
          )!;
    return (lerpDouble(lebar, jari * lebarGarisMata + tebal, garis)!, setinggi);
  }
}

/// 9-R14: maskot Sirkel, yaitu cincin logo (geometri [PelukisLogoSirkel],
/// ruasnya lebih tipis) dengan wajah di tempat titik tengahnya. Digambar dari
/// kode, jadi tajam di semua ukuran dan mengikuti warna tema.
///
/// 9-R16: wajahnya tepat di tengah cincin ([SusunanWajah]) dan sedikit lebih
/// besar, sehingga terbaca di 28 px.
class PelukisMaskot extends CustomPainter {
  const PelukisMaskot({
    required this.warnaRuas,
    required this.warnaTitik,
    required this.warnaAlas,
    required this.warnaWajah,
    this.wujud = 1,
    this.alas = 1,
    this.raut = const BentukRaut(senyum: 0.3),
    this.kedip = 0,
    this.lirik = Offset.zero,
    this.putar = 0,
    this.skalaCincin = 1,
    this.lepas = 0,
  });

  /// Warna 3 ruas, urutannya sama dengan [LogoSirkel.warnaRuas].
  final List<Color> warnaRuas;

  /// Warna titik logo; berubah menjadi [warnaWajah] sesuai [wujud]. Juga warna
  /// pipinya.
  final Color warnaTitik;
  final Color warnaAlas;
  final Color warnaWajah;

  /// 0 = persis logo (satu titik di tengah), 1 = maskot (dua mata + senyum).
  final double wujud;

  /// 0 = alas wajah hanya di dalam cincin (Splash), 1 = sampai tepi luar
  /// cincin, sehingga isi layar tidak mengintip lewat celah ruasnya.
  final double alas;
  final BentukRaut raut;

  /// 0–1: mata menutup sebentar. Terpisah dari [raut], jadi wajahnya tidak ikut
  /// bergeser.
  final double kedip;

  /// Arah lirikan (panjang paling jauh 1).
  final Offset lirik;

  /// Putaran cincin (radian) & skalanya; wajahnya tetap tegak.
  final double putar;
  final double skalaCincin;

  /// 9-R19: 0 = cincinnya utuh; > 0 = cincinnya sudah menjadi bingkai kapsul
  /// pesan (digambar BingkaiMaskot): alasnya menghilang dan wajahnya membesar
  /// sampai [besarLepas].
  final double lepas;
  static const besarLepas = 1.2;

  static const rasioTebal = 0.14;

  /// Geseran pupil terjauh terhadap diameter.
  static const rasioLirik = 0.03;

  /// Kepala miring saat penasaran.
  static const sudutMiring = 8 * math.pi / 180;

  /// Potongan cincin yang menutup mata: tebalnya, setengah panjangnya, dan
  /// lengkungnya; berangkat dari cincin di sudut [_sudutTangan] di bawah garis
  /// mendatar.
  static const _tebalTangan = 0.135;
  static const _panjangTangan = 0.056;
  static const _lengkungTangan = 0.012;
  static const _sudutTangan = -20 * math.pi / 180;

  /// Saat mengintip, potongan kanannya mundur sejauh ini ke arah cincin.
  static const _mundurIntip = 0.72;
  static const _miringAwalTangan = 70 * math.pi / 180;
  static const _miringAkhirTangan = 12 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final d = math.min(size.width, size.height);
    if (d <= 0) return;
    final w = wujud.clamp(0.0, 1.0);
    final tebal = d * lerpDouble(PelukisLogoSirkel.rasioTebal, rasioTebal, w)!;
    final pusat = size.center(Offset.zero);
    canvas
      ..save()
      ..translate(pusat.dx, pusat.dy)
      ..rotate(sudutMiring * raut.miring * w);

    if (w > 0) {
      canvas.drawCircle(
        Offset.zero,
        lerpDouble(d / 2 - tebal, d / 2 - 0.5, alas.clamp(0.0, 1.0))!,
        Paint()
          ..color = warnaAlas.withValues(alpha: warnaAlas.a * w * (1 - lepas)),
      );
    }

    if (lepas <= 0) _lukisCincin(canvas, d, tebal);
    canvas.scale(lerpDouble(1, besarLepas, lepas)!);
    _lukisWajah(canvas, d, w);
    canvas.restore();
  }

  void _lukisCincin(Canvas canvas, double d, double tebal) {
    canvas
      ..save()
      ..rotate(putar)
      ..scale(skalaCincin);
    final kotak = Rect.fromCircle(center: Offset.zero, radius: (d - tebal) / 2);
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
        kotak,
        PelukisLogoSirkel.awalRuas + PelukisLogoSirkel.langkahRuas * i,
        PelukisLogoSirkel.sapuanRuas,
        false,
        _garis(warnaRuas[i % warnaRuas.length], tebal),
      );
    }
    canvas.restore();
  }

  static Paint _garis(Color warna, double tebal) => Paint()
    ..color = warna
    ..style = PaintingStyle.stroke
    ..strokeWidth = tebal
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _lukisWajah(Canvas canvas, double d, double w) {
    final wajah = SusunanWajah.dari(raut);
    final warna = Color.lerp(warnaTitik, warnaWajah, w)!;
    final isi = Paint()..color = warna;
    final garis = _garis(warna, d * SusunanWajah.tebalGaris);
    final geser = lirik * (d * rasioLirik * w);

    // Senyumnya muncul setelah kedua mata berpisah.
    final muncul = ((w - 0.5) * 2).clamp(0.0, 1.0);
    if (raut.pipi > 0 && muncul > 0) {
      final pipi = Paint()
        ..color = warnaTitik.withValues(alpha: warnaTitik.a * raut.pipi);
      for (final sisi in const [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(sisi * 0.225, wajah.mulut.dy - 0.002) * d,
            width: d * 0.11 * muncul,
            height: d * 0.075 * muncul,
          ),
          pipi,
        );
      }
    }

    // Dua mata berangkat dari titik logo yang sama lalu berpisah.
    for (final (letak, jariMata) in [
      (wajah.mataKiri, wajah.jariKiri),
      (wajah.mataKanan, wajah.jariKanan),
    ]) {
      final mata = letak * (d * w) + geser;
      final jari = d * lerpDouble(PelukisLogoSirkel.rasioTitik, jariMata, w)!;
      _lukisMata(canvas, mata, jari, isi, garis);
      if (raut.cemas > 0 && muncul > 0) {
        final sisi = letak.dx.sign;
        final panjang = d * 0.05 * raut.cemas * muncul;
        final alis = mata + Offset(0, -jari - d * 0.055);
        canvas.drawLine(
          alis + Offset(-sisi * panjang, -panjang * 0.45),
          alis + Offset(sisi * panjang, panjang * 0.45),
          _garis(warna, d * SusunanWajah.tebalGaris * 0.8),
        );
      }
    }

    if (muncul > 0) {
      final mulut = wajah.mulut * d + geser * 0.5;
      final lebar = d * wajah.lebarMulut * muncul;
      if (lebar > 0) {
        canvas.drawPath(
          Path()
            ..moveTo(mulut.dx - lebar, mulut.dy)
            ..quadraticBezierTo(
              mulut.dx,
              mulut.dy + d * wajah.dalamMulut * 2 * muncul,
              mulut.dx + lebar,
              mulut.dy,
            ),
          garis,
        );
      }
      if (raut.bulat > 0) {
        canvas.drawOval(
          Rect.fromCenter(
            center: mulut,
            width: d * SusunanWajah.jariMulut.width * 2 * raut.bulat * muncul,
            height: d * SusunanWajah.jariMulut.height * 2 * raut.bulat * muncul,
          ),
          isi,
        );
      }
    }
    if (raut.tutup > 0) _lukisTangan(canvas, d, wajah);
  }

  void _lukisMata(
    Canvas canvas,
    Offset mata,
    double jari,
    Paint isi,
    Paint garis,
  ) {
    final tertutup = SusunanWajah.tertutup(raut, kedip);
    if (tertutup < 0.85) {
      if (raut.bintang > 0) {
        canvas.drawPath(_bintang(mata, jari, 1 - tertutup), isi);
      } else {
        canvas.drawOval(
          Rect.fromCenter(
            center: mata,
            width: jari * 2,
            height: jari * 2 * (1 - tertutup),
          ),
          isi,
        );
      }
    }
    if (tertutup > 0.5) {
      final lekuk = SusunanWajah.lekuk(raut, jari, kedip);
      final dasar = mata.translate(0, -lekuk / 4);
      final lebar = jari * SusunanWajah.lebarGarisMata;
      canvas.drawPath(
        Path()
          ..moveTo(dasar.dx - lebar, dasar.dy)
          ..quadraticBezierTo(
            dasar.dx,
            dasar.dy + lekuk,
            dasar.dx + lebar,
            dasar.dy,
          ),
        garis,
      );
    }
  }

  /// Bintang lima; pada [BentukRaut.bintang] mendekati 0 nyaris lingkaran, jadi
  /// matanya berubah bentuk tanpa berkedip.
  Path _bintang(Offset pusat, double jari, double tinggi) {
    final b = raut.bintang;
    final luar = jari * lerpDouble(1, SusunanWajah.besarBintang, b)!;
    final dalam = luar * lerpDouble(1, 0.48, b)!;
    final turun = luar * SusunanWajah.turunBintang * b;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? luar : dalam;
      final sudut = -math.pi / 2 + i * math.pi / 5;
      final x = pusat.dx + r * math.cos(sudut);
      final y = pusat.dy + (r * math.sin(sudut) + turun) * tinggi;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }

  /// Dua potong cincin yang meluncur dari cincinnya sendiri ke depan mata. Saat
  /// berangkat warnanya sama dengan ruas di bawahnya, jadi tampak terlepas dari
  /// sana.
  void _lukisTangan(Canvas canvas, double d, SusunanWajah wajah) {
    final tutup = raut.tutup.clamp(0.0, 1.0);
    for (final (sisi, mata, ruas, t) in [
      (-1.0, wajah.mataKiri, 2, tutup),
      (1.0, wajah.mataKanan, 0, tutup * (1 - _mundurIntip * raut.intip)),
    ]) {
      const jari = (1 - rasioTebal) / 2;
      final awal = Offset(
        sisi * jari * math.cos(_sudutTangan),
        jari * math.sin(_sudutTangan),
      );
      final letak = Offset.lerp(awal, mata, t)! * d;
      canvas
        ..save()
        ..translate(letak.dx, letak.dy)
        ..rotate(sisi * lerpDouble(_miringAwalTangan, _miringAkhirTangan, t)!)
        ..drawPath(
          Path()
            ..moveTo(-d * _panjangTangan, d * _lengkungTangan / 2)
            ..quadraticBezierTo(
              0,
              -d * _lengkungTangan * 1.5,
              d * _panjangTangan,
              d * _lengkungTangan / 2,
            ),
          _garis(warnaRuas[ruas % warnaRuas.length], d * _tebalTangan),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(PelukisMaskot lama) =>
      lama.wujud != wujud ||
      lama.alas != alas ||
      lama.raut != raut ||
      lama.kedip != kedip ||
      lama.lirik != lirik ||
      lama.putar != putar ||
      lama.skalaCincin != skalaCincin ||
      lama.lepas != lepas ||
      lama.warnaTitik != warnaTitik ||
      lama.warnaAlas != warnaAlas ||
      lama.warnaWajah != warnaWajah ||
      !listEquals(lama.warnaRuas, warnaRuas);
}

/// 9-R16: [EfekMaskot] pada [kemajuan] 0–1 (0 dan 1 = tidak menggambar).
///
/// Bergerak di atas kepala dan tidak pernah melewati sisi kiri & kanan
/// kotaknya, jadi teks di samping maskot tidak pernah tertutup. 9-R21: naiknya
/// juga tidak lebih dari [batasAtas], jadi tombol di atas judulnya tidak
/// tersentuh, dan di kapsul judul tandanya tetap di dalam kapsulnya.
class PelukisEfek extends CustomPainter {
  const PelukisEfek({
    required this.jenis,
    required this.kemajuan,
    required this.warna,
  });

  final EfekMaskot jenis;
  final double kemajuan;
  final Color warna;

  /// Sejauh apa tanda boleh naik dari kotaknya, terhadap diameternya: 8 px di
  /// rumah 44 px, yaitu jarak judul besar ke tombol di atasnya.
  static const batasAtas = 8 / 44;

  /// Warna setiap tanda dari tema.
  static Color warnaUntuk(BuildContext context, EfekMaskot jenis) {
    final scheme = Theme.of(context).colorScheme;
    return switch (jenis) {
      EfekMaskot.hati => context.warna.lembut,
      EfekMaskot.percikan => context.warna.aksen,
      EfekMaskot.dengkur => scheme.onSurfaceVariant,
      EfekMaskot.tanya || EfekMaskot.keringat => scheme.primary,
    };
  }

  static const _tebal = 0.05;

  @override
  void paint(Canvas canvas, Size size) {
    final t = kemajuan;
    if (t <= 0 || t >= 1) return;
    final d = size.shortestSide;
    final pudar = t < 0.2 ? t / 0.2 : 1 - ((t - 0.55) / 0.45).clamp(0.0, 1.0);
    final naik = AppMotion.kurva.transform(t);
    final warnaKini = warna.withValues(alpha: warna.a * pudar);
    final isi = Paint()..color = warnaKini;
    final garis = PelukisMaskot._garis(warnaKini, d * _tebal);
    canvas
      ..save()
      ..translate((size.width - d) / 2, (size.height - d) / 2);
    switch (jenis) {
      case EfekMaskot.percikan:
        // Lima garis pendek yang memancar dari sisi atas cincin.
        final dalam = d * (0.54 + 0.03 * naik);
        final luar = dalam + d * 0.09 * math.sin(math.pi * t);
        for (final derajat in const [-130, -110, -90, -70, -50]) {
          final arah = Offset.fromDirection(derajat * math.pi / 180);
          final pusat = Offset(d / 2, d / 2);
          canvas.drawLine(pusat + arah * dalam, pusat + arah * luar, garis);
        }
      case EfekMaskot.keringat:
        // Setetes yang turun di pelipis, di luar cincinnya: ruas di sana sewarna
        // dengannya.
        final ujung = Offset(d * 0.93, d * lerpDouble(-0.1, 0.04, naik)!);
        canvas.drawPath(
          Path()
            ..moveTo(ujung.dx, ujung.dy)
            ..quadraticBezierTo(
              ujung.dx + d * 0.1,
              ujung.dy + d * 0.15,
              ujung.dx,
              ujung.dy + d * 0.16,
            )
            ..quadraticBezierTo(
              ujung.dx - d * 0.1,
              ujung.dy + d * 0.15,
              ujung.dx,
              ujung.dy,
            ),
          isi,
        );
      case EfekMaskot.hati || EfekMaskot.tanya:
        canvas
          ..translate(d * 0.82, d * lerpDouble(0.1, -0.04, naik)!)
          ..scale(d * lerpDouble(0.7, 1, naik)!);
        // Satuan: diameter maskot.
        final tipis = PelukisMaskot._garis(warnaKini, _tebal);
        switch (jenis) {
          case EfekMaskot.hati:
            canvas.drawPath(
              Path()
                ..moveTo(0, 0.09)
                ..cubicTo(-0.16, -0.02, -0.08, -0.12, 0, -0.045)
                ..cubicTo(0.08, -0.12, 0.16, -0.02, 0, 0.09),
              isi,
            );
          case EfekMaskot.tanya:
            canvas
              ..drawPath(
                Path()
                  ..moveTo(-0.055, -0.06)
                  ..cubicTo(-0.05, -0.14, 0.07, -0.13, 0.055, -0.05)
                  ..cubicTo(0.05, -0.01, 0, -0.01, 0, 0.035),
                tipis,
              )
              ..drawCircle(const Offset(0, 0.105), _tebal * 0.65, isi);
          case EfekMaskot.percikan || EfekMaskot.keringat || EfekMaskot.dengkur:
            break;
        }
      // Digambar PelukisDengkur.
      case EfekMaskot.dengkur:
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PelukisEfek lama) =>
      lama.jenis != jenis || lama.kemajuan != kemajuan || lama.warna != warna;
}

/// 9-R21: "z" selama maskotnya tidur, pada [putaran] 0–1.
///
/// Dua z yang berangkat bergantian dengan jarak setengah putaran: muncul kecil di
/// atas cincin, naik ke kanan sambil membesar dan makin miring, lalu memudar.
/// Setiap z hidup tepat satu putaran, jadi gambar di 0 dan 1 sama persis dan
/// selalu ada yang terlihat.
class PelukisDengkur extends CustomPainter {
  const PelukisDengkur({
    required this.putaran,
    required this.warna,
    this.ruang = MaskotSirkel.ruangTandaBawaan,
  });

  final double putaran;
  final Color warna;

  /// Sejauh apa z boleh naik di atas kotak maskotnya (px). Ukuran z-nya tetap;
  /// yang menyesuaikan jalannya: makin sempit, makin mendatar ke kanan.
  final double ruang;

  static const _banyak = 2;

  /// Satu z terbesar, terhadap diameternya, di maskot kecil (28 px: ±7 px, muat
  /// di kapsul judul) dan besar (44 px: ±9 px).
  static const _kecil = 28.0;
  static const _skalaKecil = 44 / _kecil;
  static const _skalaBesar = 54 / MaskotSirkel.ukuran;

  /// Titik tengahnya saat berangkat, dan jarak mendatarnya saat hilang; tingginya
  /// saat hilang mengikuti [ruang].
  static const _awal = Offset(0.68, -0.045);
  static const _kananKecil = 1.11;
  static const _kananBesar = 1.06;

  /// Bentuk hurufnya: setengah lebar & setengah tingginya, dan setengah tinggi
  /// seluruhnya saat paling miring, termasuk garisnya.
  static const _lebar = 0.05;
  static const _tinggi = 0.055;
  static const _setengah = 0.0905;

  static const _tumbuh = 0.5;
  static const _miringAwal = -4 * math.pi / 180;
  static const _miringAkhir = 14 * math.pi / 180;

  /// Porsi hidupnya untuk muncul, saat ia mulai memudar, dan saat ia sudah
  /// sebesar-besarnya.
  static const _muncul = 0.2;
  static const _memudar = 0.6;
  static const _penuh = 0.7;

  /// Umur (0–1) & kepekatan z ke-[i] pada [putaran].
  static (double, double) z(int i, double putaran) {
    final umur = (putaran + i / _banyak) % 1;
    final kuat = umur < _muncul
        ? umur / _muncul
        : 1 - ((umur - _memudar) / (1 - _memudar)).clamp(0.0, 1.0);
    return (umur, kuat);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final besar = ((d - _kecil) / (MaskotSirkel.ukuran - _kecil)).clamp(
      0.0,
      1.0,
    );
    final penuh = d * lerpDouble(_skalaKecil, _skalaBesar, besar)!;
    final awal = _awal * d;
    final akhir = Offset(
      d * lerpDouble(_kananKecil, _kananBesar, besar)!,
      penuh * _setengah - ruang,
    );
    canvas
      ..save()
      ..translate((size.width - d) / 2, (size.height - d) / 2);
    for (var i = 0; i < _banyak; i++) {
      final (umur, kuat) = z(i, putaran);
      if (kuat <= 0) continue;
      final letak = Offset.lerp(awal, akhir, umur)!;
      canvas
        ..save()
        ..translate(letak.dx, letak.dy)
        ..rotate(lerpDouble(_miringAwal, _miringAkhir, umur)!)
        ..scale(penuh * lerpDouble(_tumbuh, 1, math.min(1, umur / _penuh))!)
        ..drawPath(
          Path()
            ..moveTo(-_lebar, -_tinggi)
            ..lineTo(_lebar, -_tinggi)
            ..lineTo(-_lebar, _tinggi)
            ..lineTo(_lebar, _tinggi),
          PelukisMaskot._garis(
            warna.withValues(alpha: warna.a * kuat),
            PelukisEfek._tebal,
          ),
        )
        ..restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PelukisDengkur lama) =>
      lama.putaran != putaran || lama.warna != warna || lama.ruang != ruang;
}

/// 9-R14: maskot Sirkel yang hidup: rautnya berpindah halus, dan selama [hidup]
/// ia berkedip sekali setiap 4–6 detik serta melirik ke sentuhan terakhir.
/// Mengisi ukuran yang diberikan induknya (bawaan [ukuran]).
///
/// 9-C16: kedip, lirik, dan tidurnya dari [KendaliMaskot], yang hanya melayani
/// satu badan. Kedipannya dari Timer sekali-jalan, bukan ticker yang berjalan
/// terus. Setelah [AppMotion.tidurMaskot] tanpa sentuhan ia TIDUR: tidak ada
/// Timer kedip sampai layar disentuh; yang bergerak hanya "z"-nya (9-R21), lewat
/// [GerakDiam] dengan semua syarat berhentinya. Semua itu juga
/// mati (raut dan pesannya tetap berjalan) bila [GerakDiam.diizinkan] false
/// (test), gerak dikurangi, pembaca layar aktif, atau aplikasi tidak di depan.
///
/// Dasar: Apple HIG Motion — gerak latar halus & jarang; rasa terhubung
/// (Self-Determination Theory): kabar datang dari satu teman yang dikenali.
class MaskotSirkel extends StatefulWidget {
  const MaskotSirkel({
    super.key,
    this.raut = RautMaskot.diam,
    this.rautAwal,
    this.efek,
    this.lirik = Offset.zero,
    this.hidup = false,
    this.wujud = 1,
    this.alas = 1,
    this.lepas = 0,
    this.gulir = 0,
    this.ruangTanda = ruangTandaBawaan,
    this.warnaRuas,
    this.kecepatanDasar = false,
  });

  final RautMaskot raut;

  /// Raut tempat ia berangkat saat pertama tampil; null = langsung [raut].
  final RautMaskot? rautAwal;

  /// 9-R16: tanda di sekitar kepala, mulai diputar saat pertama tampil dan setiap
  /// kali berganti (9-R21: paling banyak [AppMotion.maksEfek] kali selama tetap
  /// diisi); null = tanpa tanda. [EfekMaskot.dengkur] hanya tampil selama tidur.
  final EfekMaskot? efek;

  /// Arah lirikan tetap (ke arah pesannya); Offset.zero = ke sentuhan terakhir.
  final Offset lirik;

  /// true = boleh berkedip, melirik, dan tidur.
  final bool hidup;

  /// Lihat [PelukisMaskot.wujud] & [PelukisMaskot.alas] (terbang dari Splash).
  final double wujud;
  final double alas;

  /// Lihat [PelukisMaskot.lepas], dan putaran cincinnya selama menggelinding
  /// (radian).
  final double lepas;
  final double gulir;

  /// Lihat [PelukisDengkur.ruang].
  final double ruangTanda;

  /// null = warna logo di atas permukaan (primary, lembut, aksen).
  final List<Color>? warnaRuas;

  /// 9-J25: true = tanpa [AppMotion.pengaliMaskot]; untuk Splash, yang urutannya
  /// sudah diatur sendiri.
  final bool kecepatanDasar;

  static const ukuran = 44.0;

  /// Tepat sampai lingkaran kaca tombol di bar atasnya.
  static const ruangTandaBawaan = 6.0;

  /// Warna ruas maskot di atas permukaan.
  static List<Color> warnaBawaan(BuildContext context) => [
    Theme.of(context).colorScheme.primary,
    context.warna.lembut,
    context.warna.aksen,
  ];

  @override
  State<MaskotSirkel> createState() => MaskotSirkelState();
}

/// Publik agar test bisa memeriksa [rautKini].
class MaskotSirkelState extends State<MaskotSirkel>
    with TickerProviderStateMixin, WidgetsBindingObserver
    implements BadanMaskot {
  static final _kendali = KendaliMaskot.bersama;

  late final AnimationController _gerakRaut;
  late final AnimationController _gerakLirik;
  late final AnimationController _gerakCincin;
  late final AnimationController _gerakEfek;
  late final AnimationController _kedip;

  late BentukRaut _dari = BentukRaut.untuk(widget.rautAwal ?? widget.raut);
  late BentukRaut _ke = _dari;
  late Offset _lirikDari = widget.lirik;
  late Offset _lirikKe = widget.lirik;

  /// true = cincin berputar (senang, bangga), false = membal (kabar, kaget).
  bool _berputar = false;

  bool _dimulai = false;
  bool _hidup = false;
  bool _depan = true;

  /// Raut yang sedang dituju, termasuk tidur.
  RautMaskot get rautKini =>
      _hidup && _kendali.tidur && _sedangDiam ? RautMaskot.tidur : widget.raut;

  bool get _sedangDiam =>
      widget.raut == RautMaskot.diam || widget.raut == RautMaskot.kantuk;

  @override
  void initState() {
    super.initState();
    _gerakRaut = AnimationController(vsync: this, value: 1);
    _gerakLirik = AnimationController(vsync: this, value: 1);
    _gerakCincin = AnimationController(
      vsync: this,
      duration: _lama(AppMotion.cincinMaskot),
      value: 1,
    );
    _gerakEfek = AnimationController(
      vsync: this,
      duration: _langkahEfek * AppMotion.maksEfek - AppMotion.jedaEfek,
      value: 1,
    );
    _kedip = AnimationController(vsync: this, duration: AppMotion.kedip);
    final keadaan = WidgetsBinding.instance.lifecycleState;
    _depan = keadaan == null || keadaan == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aturHidup();
    if (_dimulai) return;
    // MediaQuery (gerak dikurangi atau tidak) baru bisa dibaca di sini.
    _dimulai = true;
    if (widget.rautAwal != null && widget.rautAwal != widget.raut) {
      _aturRaut();
      _gerakkanCincin();
    }
    _putarEfek();
  }

  @override
  void didUpdateWidget(MaskotSirkel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _aturHidup();
    if (oldWidget.raut != widget.raut) {
      _aturRaut();
      _gerakkanCincin();
    }
    if (oldWidget.lirik != widget.lirik) _aturLirik();
    if (oldWidget.efek != widget.efek) _putarEfek();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _depan = state == AppLifecycleState.resumed;
    if (mounted) _aturHidup();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_hidup) _kendali.diamkan(this);
    _gerakRaut.dispose();
    _gerakLirik.dispose();
    _gerakCincin.dispose();
    _gerakEfek.dispose();
    _kedip.dispose();
    super.dispose();
  }

  bool get _gerakBoleh =>
      AppMotion.durasi(context, AppMotion.sedang) != Duration.zero;

  // ---- Raut, lirikan, cincin, dan tanda ----

  static double _halus(double t) => AppMotion.kurva.transform(t);

  Duration _lama(Duration gerak) =>
      widget.kecepatanDasar ? gerak - AppMotion.selisihMaskot(gerak) : gerak;

  void _aturRaut() {
    final ke = BentukRaut.untuk(rautKini);
    if (ke == _ke) return;
    _dari = BentukRaut.antara(_dari, _ke, _halus(_gerakRaut.value));
    _ke = ke;
    _jalankan(_gerakRaut, _lama(AppMotion.rautMaskot));
  }

  void _aturLirik() {
    final ke = widget.lirik != Offset.zero
        ? widget.lirik
        : _hidup
        ? _kendali.lirik
        : Offset.zero;
    if (ke == _lirikKe) return;
    _lirikDari = Offset.lerp(_lirikDari, _lirikKe, _halus(_gerakLirik.value))!;
    _lirikKe = ke;
    _jalankan(_gerakLirik, _lama(AppMotion.lirikMaskot));
  }

  void _jalankan(AnimationController kontrol, Duration lama) {
    final durasi = AppMotion.durasi(context, lama);
    if (durasi == Duration.zero) {
      kontrol.value = 1;
      return;
    }
    kontrol
      ..duration = durasi
      ..forward(from: 0);
  }

  /// Raut yang bersemangat menggerakkan cincinnya sekali.
  void _gerakkanCincin() {
    if (!_gerakBoleh) return;
    switch (widget.raut) {
      case RautMaskot.senang || RautMaskot.bangga:
        _berputar = true;
      case RautMaskot.kabar || RautMaskot.kaget:
        _berputar = false;
      case RautMaskot.diam ||
          RautMaskot.tidur ||
          RautMaskot.penasaran ||
          RautMaskot.tutupMata ||
          RautMaskot.malu ||
          RautMaskot.cemas ||
          RautMaskot.mengintip ||
          RautMaskot.kantuk:
        return;
    }
    _gerakCincin.forward(from: 0);
  }

  /// Satu kali jalan & jedanya.
  static final _langkahEfek = AppMotion.efekMaskot + AppMotion.jedaEfek;

  void _putarEfek() {
    final efek = widget.efek;
    if (efek == null || efek == EfekMaskot.dengkur || !_gerakBoleh) {
      _gerakEfek.value = 1;
    } else {
      _gerakEfek.forward(from: 0);
    }
  }

  /// Kemajuan tandanya (0–1) di pengulangan yang sedang berjalan; 1 = tidak ada.
  double get _kemajuanEfek {
    if (_gerakEfek.isCompleted) return 1;
    final lewat = _gerakEfek.duration! * _gerakEfek.value;
    final langkah = _langkahEfek.inMicroseconds;
    return math.min(
      1,
      lewat.inMicroseconds % langkah / AppMotion.efekMaskot.inMicroseconds,
    );
  }

  // ---- Hidup saat diam (KendaliMaskot) ----

  void _aturHidup() {
    final boleh =
        widget.hidup &&
        GerakDiam.diizinkan &&
        _depan &&
        _gerakBoleh &&
        !(MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    if (boleh == _hidup) return;
    _hidup = boleh;
    if (boleh) {
      _kendali.hidupkan(this);
    } else {
      _kendali.diamkan(this);
    }
    saatBerubah();
  }

  @override
  Offset? get tengahDiLayar {
    final kotak = context.findRenderObject();
    return kotak is RenderBox && kotak.attached && kotak.hasSize
        ? kotak.localToGlobal(kotak.size.center(Offset.zero))
        : null;
  }

  @override
  void saatBerubah() {
    _aturRaut();
    _aturLirik();
  }

  @override
  void berkedip() {
    if (_sedangDiam && !_kendali.tidur) _kedip.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ruas = widget.warnaRuas ?? MaskotSirkel.warnaBawaan(context);
    final efek = widget.efek;
    final maskot = RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _gerakRaut,
          _gerakLirik,
          _gerakCincin,
          _gerakEfek,
          _kedip,
        ]),
        builder: (context, _) {
          final c = _gerakCincin.value;
          final k = _kedip.value;
          final e = _kemajuanEfek;
          return CustomPaint(
            size: const Size.square(MaskotSirkel.ukuran),
            foregroundPainter: efek == null || e >= 1
                ? null
                : PelukisEfek(
                    jenis: efek,
                    kemajuan: e,
                    warna: PelukisEfek.warnaUntuk(context, efek),
                  ),
            painter: PelukisMaskot(
              warnaRuas: ruas,
              warnaTitik: context.warna.aksen,
              warnaAlas: scheme.surface,
              warnaWajah: scheme.onSurface,
              wujud: widget.wujud,
              alas: widget.alas,
              raut: BentukRaut.antara(_dari, _ke, _halus(_gerakRaut.value)),
              kedip: k < 1 ? math.sin(math.pi * k) : 0,
              lirik: Offset.lerp(
                _lirikDari,
                _lirikKe,
                _halus(_gerakLirik.value),
              )!,
              lepas: widget.lepas,
              putar:
                  widget.gulir +
                  (_berputar && c < 1
                      ? 2 * math.pi * AppMotion.kurvaMembalTipis.transform(c)
                      : 0),
              skalaCincin: _berputar || c == 1
                  ? 1
                  : 1 + 0.12 * math.sin(2 * math.pi * c) * (1 - c),
            ),
          );
        },
      ),
    );
    final warnaDengkur = PelukisEfek.warnaUntuk(context, EfekMaskot.dengkur);
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        maskot,
        if (efek == EfekMaskot.dengkur && rautKini == RautMaskot.tidur)
          Positioned.fill(
            child: GerakDiam.bangun(
              ragam: RagamDiam.mendengkur,
              builder: (context, putaran) => CustomPaint(
                painter: PelukisDengkur(
                  putaran: putaran,
                  warna: warnaDengkur,
                  ruang: widget.ruangTanda,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
