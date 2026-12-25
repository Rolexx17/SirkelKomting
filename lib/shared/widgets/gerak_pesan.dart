import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kendali_maskot.dart';
import 'maskot_sirkel.dart';

/// 9-C16: letak & ukuran pesan maskot di atas layar, satu sumber untuk tampilan
/// & test: di tengah, di bawah area aman, dan tidak pernah menyentuh tepi layar.
///
/// 9-C21: susunannya [maskot] [teks] [ikon], semuanya di dalam kapsulnya.
abstract final class LetakPesan {
  /// Jarak kapsulnya ke area aman.
  static const jarakAtas = 12.0;

  /// Lebar terbesarnya, dan sisa lebar layar di kiri + kanannya.
  static const lebarMaks = 400.0;
  static const sisaLebar = 24.0;

  /// Sisa di setiap sisi pada puncak pantulannya.
  static const sisaPantul = 2.0;

  /// Diameter maskot, sama dengan di rumahnya; ikon di ujung kanan.
  static const maskot = MaskotSirkel.ukuran;
  static const ikon = 28.0;

  /// Jarak isi: tepi kiri → maskot → teks → ikon → tepi kanan.
  static const tepiKiri = 10.0;
  static const jarakMaskot = AppSizes.s;
  static const jarakIkon = AppSizes.sm;
  static const tepiKanan = AppSizes.m;

  /// Tinggi terkecil kapsulnya, dan ruang di atas & bawah teksnya bila huruf
  /// sistem besar.
  static const tinggiDuaBaris = 64.0;
  static const tinggiSatuBaris = 60.0;
  static const ruangTeks = 10.0;

  static const sudut = AppSizes.radiusMengambang;

  /// Sejauh apa kapsulnya mengikuti jari, dan jarak tarikan yang membukanya
  /// menjadi kartu.
  static const sampingMaks = 12.0;
  static const turunMaks = 70.0;
  static const naikMaks = 40.0;
  static const ambangKartu = 54.0;

  /// Tarikan ke atas & kecepatan lemparan (px/detik) yang menutupnya.
  static const ambangTutup = 12.0;
  static const lemparan = 300.0;

  /// Awal teks dari tepi kiri kapsul.
  static double awalTeks({required bool bermaskot}) =>
      bermaskot ? tepiKiri + maskot + jarakMaskot : tepiKanan;

  /// Ruang di kanan teks.
  static const akhirTeks = jarakIkon + ikon + tepiKanan;

  static double lebarUntuk(Size layar, EdgeInsets aman) => math.max(
    maskot,
    math.min(lebarMaks, layar.width - aman.horizontal - sisaLebar),
  );

  /// Lebar yang tidak boleh dilewati, juga saat memantul & ditekan.
  static double batasPantul(Size layar, EdgeInsets aman) =>
      layar.width - aman.horizontal - sisaPantul * 2;

  static double tengahX(double lebarLayar, EdgeInsets aman) =>
      aman.left + (lebarLayar - aman.horizontal) / 2;

  /// Jarak titik tengah maskot dari tepi kiri kapsul berukuran [lebar] ×
  /// [tinggi]: di tengah selama kapsulnya masih lingkaran, lalu mengikuti tepi
  /// kirinya selama memekar.
  static double pusatMaskot(double lebar, double tinggi) {
    if (tinggi <= 0) return lebar / 2;
    final mekar = ((lebar - tinggi) / tinggi).clamp(0.0, 1.0);
    return math.min(
      lebar / 2,
      lerpDouble(tinggi / 2, tepiKiri + maskot / 2, mekar)!,
    );
  }

  /// Tempat pesan muncul bila rumah maskot tidak terlihat: satu titik di tengah
  /// atas, tepat di tempat kapsulnya.
  static Rect asalAtas(Size layar, EdgeInsets aman) => Rect.fromCenter(
    center: Offset(
      tengahX(layar.width, aman),
      aman.top + jarakAtas + tinggiDuaBaris / 2,
    ),
    width: 0,
    height: 0,
  );
}

/// 9-C21: keadaan pesan pada satu saat. Membuka ([TahapPesan.buka]) selama
/// [AppMotion.pulau]:
///
/// 1. ancang-ancang: maskot memipih ([pipih]);
/// 2. ia melompat ke tengah atas ([pindah]) dengan cincin menggelinding
///    ([putar]); lingkaran kaca hadir di belakangnya ([hadir], [kaca]);
/// 3. cincinnya membuka menjadi bingkai lingkaran itu ([bingkai], 9-R19);
/// 4. kapsulnya memekar ke kiri & kanan ([lebar]) dengan satu pantulan; selagi
///    melebar cepat ia menipis, lalu sedikit lebih tinggi sekali ([tegang]);
/// 5. teksnya datang bergantian dari kiri ([baris]), lalu [ikon] membal masuk
///    dan gambarnya tergores ([gores]).
///
/// Menutup ([TahapPesan.tutup]) selama [AppMotion.pulauTutup] adalah
/// kebalikannya. Pantulan pulangnya milik rumahnya (RumahMaskot).
///
/// 9-J24: bila rumahnya di kapsul judul, maskotnya tidak melompat. Kapsul itu
/// sendiri yang melebar menjadi pesan ([TahapPesan.bukaKapsul], selama
/// [AppMotion.pulauKapsul]) dan menyusut kembali ([TahapPesan.tutupKapsul]).
///
/// Semuanya bisa berangkat dari bentuk apa pun (`dari`): setiap nilai bergerak
/// searah dari sana, tidak pernah melompat atau mundur dulu.
///
/// 9-J25: saat-saatnya ditulis dalam milidetik pada kecepatan dasar; lamanya di
/// layar dikalikan [AppMotion.pengaliMaskot].
///
/// Dasar: Apple HIG Motion (Dynamic Island) — isi yang tumbuh dari sumbernya
/// menjelaskan sendiri dari mana ia datang dan ke mana ia pergi.
@immutable
class TahapPesan {
  const TahapPesan({
    this.pipih = 0,
    this.pindah = 1,
    this.panjang = 0,
    this.hadir = 1,
    this.kaca = 1,
    this.bingkai = 1,
    this.putar = 0,
    this.lebar = 1,
    this.tegang = 0,
    this.baris1 = 1,
    this.baris2 = 1,
    this.ikon = 1,
    this.gores = 1,
    this.mampat = 0,
    this.judul = 0,
    this.bahan = 1,
    this.sisih = 1,
  });

  /// Kemajuan [t] 0–1 menuju [penuh]; [mulai] = kemajuan saat ia berangkat
  /// [dari] bentuk itu.
  factory TahapPesan.buka(double t, {TahapPesan dari = nol, double mulai = 0}) {
    if (t >= 1) return penuh;
    final lamaMs = msDasar(AppMotion.pulau);
    final ms = t * lamaMs;
    double bagian(int awal, int lama, [Curve kurva = Curves.linear]) =>
        _bagian(ms, awal, lama, kurva);
    final sisa = _sisaSela(ms - mulai * lamaMs);
    final melompat = bagian(_awalLompat, 230);
    final lompat = Curves.easeInOutCubic.transform(melompat);
    final lebar = bagian(_awalLebar, 500, const KurvaMembal(pantul));
    final belumPergi = 1 - dari.pindah;
    return TahapPesan(
      pipih:
          (bagian(0, 90, AppMotion.kurva) - bagian(90, 70)) * belumPergi +
          dari.pipih * sisa,
      pindah: _naik(dari.pindah, lompat),
      panjang: _lengkung(melompat) * belumPergi + dari.panjang * sisa,
      hadir: _naik(dari.hadir, bagian(150, 110)),
      kaca: _naik(dari.kaca, bagian(150, 150, AppMotion.kurva)),
      bingkai: _naik(dari.bingkai, bagian(300, 120, AppMotion.kurva)),
      putar: gelinding * (lebar - lompat) * belumPergi + dari.putar * sisa,
      lebar: _naik(dari.lebar, lebar),
      tegang:
          (menebal * _lengkung(bagian(535, 230)) -
                  menipis * _lengkung(bagian(_awalLebar, 190))) *
              (1 - dari.lebar) +
          dari.tegang * sisa,
      baris1: _naik(dari.baris1, bagian(425, 220, AppMotion.kurva)),
      baris2: _naik(dari.baris2, bagian(470, 220, AppMotion.kurva)),
      ikon: _naik(
        dari.ikon,
        bagian(_awalIkon, 360, const KurvaMembal(pantulIkon)),
      ),
      gores: _naik(dari.gores, bagian(560, 240, AppMotion.kurva)),
      mampat: dari.mampat * sisa,
      judul: dari.judul * (1 - bagian(0, 120, AppMotion.kurva)),
      bahan: _naik(dari.bahan, bagian(150, 180, AppMotion.kurva)),
      sisih: _naik(dari.sisih, bagian(300, 180, AppMotion.kurva)),
    );
  }

  /// Kemajuan [t] 0–1: 1 = maskot kembali di rumahnya. [dari] & [mulai] seperti
  /// di [TahapPesan.buka].
  factory TahapPesan.tutup(
    double t, {
    TahapPesan dari = penuh,
    double mulai = 0,
  }) {
    final lamaMs = msDasar(AppMotion.pulauTutup);
    final ms = t * lamaMs;
    double bagian(int awal, int lama, [Curve kurva = Curves.linear]) =>
        _bagian(ms, awal, lama, kurva);
    final sisa = _sisaSela(ms - mulai * lamaMs);
    final melompat = bagian(230, 230);
    final lompat = Curves.easeInOutCubic.transform(melompat);
    final susut = bagian(_awalSusut, 220, Curves.easeInOutCubic);
    return TahapPesan(
      pipih: dari.pipih * sisa,
      pindah: dari.pindah * (1 - lompat),
      panjang: _lengkung(melompat) * dari.pindah + dari.panjang * sisa,
      hadir: dari.hadir * (1 - bagian(270, 110)),
      kaca: dari.kaca * (1 - lompat),
      bingkai: dari.bingkai * (1 - bagian(170, 60, Curves.easeInOutCubic)),
      putar:
          gelinding * susut * (1 - melompat) * dari.lebar + dari.putar * sisa,
      lebar: dari.lebar * (1 - susut),
      tegang: dari.tegang * sisa,
      baris1: dari.baris1 * (1 - bagian(0, 110, AppMotion.kurva)),
      baris2: dari.baris2 * (1 - bagian(0, 90, AppMotion.kurva)),
      ikon: dari.ikon * (1 - bagian(0, 120, AppMotion.kurva)),
      gores: dari.gores,
      mampat: dari.mampat * sisa,
      judul: dari.judul * (1 - bagian(0, 120, AppMotion.kurva)),
      bahan: _naik(dari.bahan, bagian(0, 180, AppMotion.kurva)),
      sisih: dari.sisih * (1 - bagian(150, 180, AppMotion.kurva)),
    );
  }

  /// 9-J24: kapsul judul menjadi pesan: judulnya memudar, lalu ia melebar dengan
  /// satu pantulan sambil meninggi ke bawah, dan maskotnya membesar ke tempatnya.
  /// [t], [dari], dan [mulai] seperti di [TahapPesan.buka].
  factory TahapPesan.bukaKapsul(
    double t, {
    TahapPesan dari = kapsul,
    double mulai = 0,
  }) {
    if (t >= 1) return penuh;
    final lamaMs = msDasar(AppMotion.pulauKapsul);
    final ms = t * lamaMs;
    double bagian(int awal, int lama, [Curve kurva = Curves.linear]) =>
        _bagian(ms, awal, lama, kurva);
    final sisa = _sisaSela(ms - mulai * lamaMs);
    return TahapPesan(
      pipih: dari.pipih * sisa,
      pindah: _naik(dari.pindah, bagian(40, 300, AppMotion.kurva)),
      panjang: dari.panjang * sisa,
      hadir: _naik(dari.hadir, bagian(0, 110)),
      kaca: _naik(dari.kaca, _membal(bagian(40, 430), _pantulTinggi)),
      bingkai: _naik(dari.bingkai, bagian(90, 190, AppMotion.kurva)),
      putar: dari.putar * sisa,
      lebar: _naik(
        dari.lebar,
        _membal(bagian(_awalLebarKapsul, 560), pantulKapsul),
      ),
      tegang: dari.tegang * sisa,
      baris1: _naik(dari.baris1, bagian(200, 230, AppMotion.kurva)),
      baris2: _naik(dari.baris2, bagian(250, 230, AppMotion.kurva)),
      ikon: _naik(
        dari.ikon,
        bagian(_awalIkonKapsul, 360, const KurvaMembal(pantulIkon)),
      ),
      gores: _naik(dari.gores, bagian(400, 240, AppMotion.kurva)),
      mampat: _lengkung(bagian(0, 110)) * dari.judul + dari.mampat * sisa,
      judul: dari.judul * (1 - bagian(0, 120, AppMotion.kurva)),
      bahan: _naik(dari.bahan, bagian(40, 180, AppMotion.kurva)),
      sisih: _naik(dari.sisih, bagian(40, 180, AppMotion.kurva)),
    );
  }

  /// 9-J24: pesan menyusut kembali menjadi kapsul judul. [t] 1 = sama dengan
  /// kapsul yang asli ([kapsul]).
  factory TahapPesan.tutupKapsul(
    double t, {
    TahapPesan dari = penuh,
    double mulai = 0,
  }) {
    final lamaMs = msDasar(AppMotion.pulauKapsulTutup);
    final ms = t * lamaMs;
    double bagian(int awal, int lama, [Curve kurva = Curves.linear]) =>
        _bagian(ms, awal, lama, kurva);
    final sisa = _sisaSela(ms - mulai * lamaMs);
    final susut = 1 - bagian(60, 230, Curves.easeInOutCubic);
    return TahapPesan(
      pipih: dari.pipih * sisa,
      pindah: dari.pindah * susut,
      panjang: dari.panjang * sisa,
      hadir: _naik(dari.hadir, bagian(0, 110)),
      kaca: dari.kaca * susut,
      bingkai: dari.bingkai * (1 - bagian(130, 150, Curves.easeInOutCubic)),
      putar: dari.putar * sisa,
      lebar:
          dari.lebar *
          (1 - _membal(bagian(_awalSusutKapsul, 420), _pantulSusut)),
      tegang: dari.tegang * sisa,
      baris1: dari.baris1 * (1 - bagian(0, 110, AppMotion.kurva)),
      baris2: dari.baris2 * (1 - bagian(0, 90, AppMotion.kurva)),
      ikon: dari.ikon * (1 - bagian(0, 120, AppMotion.kurva)),
      gores: dari.gores,
      mampat: dari.mampat * sisa,
      judul: _naik(dari.judul, bagian(230, 180, AppMotion.kurva)),
      bahan: dari.bahan * (1 - bagian(230, 180, AppMotion.kurva)),
      sisih: dari.sisih * (1 - bagian(180, 200, AppMotion.kurva)),
    );
  }

  static const penuh = TahapPesan();

  /// 9-J24: kapsul judul yang diam.
  static const kapsul = TahapPesan(
    pindah: 0,
    kaca: 0,
    bingkai: 0,
    lebar: 0,
    baris1: 0,
    baris2: 0,
    ikon: 0,
    gores: 0,
    judul: 1,
    bahan: 0,
    sisih: 0,
  );
  static const nol = TahapPesan(
    pindah: 0,
    hadir: 0,
    kaca: 0,
    bingkai: 0,
    lebar: 0,
    baris1: 0,
    baris2: 0,
    ikon: 0,
    gores: 0,
    sisih: 0,
  );

  /// Lonjakan lebar kapsul & ikonnya, terhadap ukuran penuhnya. 9-J24: dari
  /// kapsul judul lonjakan lebar, tinggi, dan susutannya terhadap jaraknya.
  static const pantul = 0.075;
  static const pantulIkon = 0.165;
  static const pantulKapsul = 0.07;
  static const _pantulTinggi = 0.05;
  static const _pantulSusut = 0.06;

  /// 9-J24: ancang-ancang kapsul judul: lebarnya menyempit dan tepinya turun
  /// sejauh ini (px).
  static const sempitMampat = 6.0;
  static const turunMampat = 1.0;

  /// Sejauh apa tingginya menipis selagi melebar cepat, lalu menebal sekali.
  static const menipis = 0.12;
  static const menebal = 0.06;

  /// Cincin menggelinding sejauh ini (radian) selama melompat.
  static const gelinding = 2.2;

  /// Maskot memipih menjadi 1,12 × 0,86 dan memanjang searah geraknya.
  static const lebarPipih = 0.12;
  static const tinggiPipih = 0.14;
  static const tambahPanjang = 0.16;
  static const kurangTebal = 0.10;

  /// 9-J23: satu sumber untuk gerak & suaranya: saat (ms) maskotnya mulai
  /// melompat, kapsulnya mulai melebar, dan ikonnya mulai muncul; lalu, selama
  /// menutup, saat kapsulnya mulai menyusut.
  static const _awalLompat = 80, _awalLebar = 345, _awalIkon = 480;
  static const _awalSusut = 50;
  static final mulaiLompat = _awalLompat / msDasar(AppMotion.pulau);
  static final mulaiLebar = _awalLebar / msDasar(AppMotion.pulau);
  static final mulaiIkon = _awalIkon / msDasar(AppMotion.pulau);
  static final mulaiSusut = _awalSusut / msDasar(AppMotion.pulauTutup);

  /// 9-J24: saat yang sama bila pesannya dari kapsul judul.
  static const _awalLebarKapsul = 60, _awalIkonKapsul = 320;
  static const _awalSusutKapsul = 50;
  static final mulaiLebarKapsul =
      _awalLebarKapsul / msDasar(AppMotion.pulauKapsul);
  static final mulaiIkonKapsul =
      _awalIkonKapsul / msDasar(AppMotion.pulauKapsul);
  static final mulaiSusutKapsul =
      _awalSusutKapsul / msDasar(AppMotion.pulauKapsulTutup);

  /// Kemajuan membuka saat maskotnya sudah sampai dan kapsulnya mulai memekar;
  /// saat kacanya mulai hadir; dan kemajuan menutup saat maskotnya berangkat
  /// pulang.
  static final mulaiMekar = 300 / msDasar(AppMotion.pulau);
  static final mulaiKaca = 150 / msDasar(AppMotion.pulau);
  static final mulaiPulang = 230 / msDasar(AppMotion.pulauTutup);

  /// Matanya berpindah dari teks ke depan pada kemajuan ini.
  static final selesaiMelirik = 720 / msDasar(AppMotion.pulau);

  /// 9-J24: dari kapsul judul: rautnya berganti, kartunya mulai mekar, maskotnya
  /// sampai di tempatnya, dan matanya kembali ke depan.
  static final gantiRautKapsul = 90 / msDasar(AppMotion.pulauKapsul);
  static final mulaiKartuKapsul = 120 / msDasar(AppMotion.pulauKapsul);
  static final dudukKapsul = 340 / msDasar(AppMotion.pulauKapsul);
  static final selesaiMelirikKapsul = 560 / msDasar(AppMotion.pulauKapsul);

  /// 9-J25: lama [gerak] pada kecepatan dasar (ms): satuan semua saat di atas.
  static double msDasar(Duration gerak) =>
      gerak.inMicroseconds /
      Duration.microsecondsPerMillisecond /
      AppMotion.pengaliMaskot;

  /// 0–1: maskot sedang memipih.
  final double pipih;

  /// 0 = di rumahnya, 1 = di tempatnya di pesan.
  final double pindah;

  /// 0–1: maskot sedang memanjang searah lompatannya.
  final double panjang;

  /// Seberapa jauh kacanya sudah hadir (KacaBuram.kekuatan).
  final double hadir;

  /// 0 = lingkaran kacanya sebesar maskot (9-J24: atau setinggi kapsul judul),
  /// 1 = setinggi pesannya.
  final double kaca;

  /// 0 = cincin di maskotnya, 1 = bingkai di tepi kapsul (9-R19).
  final double bingkai;

  /// Putaran cincin (radian).
  final double putar;

  /// 0 = lingkaran (9-J24: atau selebar kapsul judul), 1 = selebar isinya;
  /// melewati ujungnya sekali.
  final double lebar;

  /// Perubahan tinggi kapsul terhadap tingginya (negatif = menipis).
  final double tegang;

  /// Kemunculan baris inti & baris tentang.
  final double baris1;
  final double baris2;

  /// Skala ikon, dan seberapa jauh gambarnya tergores.
  final double ikon;
  final double gores;

  /// 9-J24: 0–1 selama kapsul judulnya mengambil ancang-ancang.
  final double mampat;

  /// 9-J24: kemunculan teks judul di kapsulnya.
  final double judul;

  /// 9-J24: 0 = bahannya kapsul judul, 1 = bahan pesan.
  final double bahan;

  /// 9-J24: seberapa jauh tombol yang tertutup pesan ini menyingkir.
  final double sisih;

  /// Kemunculan baris ke-[urutan].
  double baris(int urutan) => urutan == 0 ? baris1 : baris2;

  static double _bagian(double ms, int awal, int lama, Curve kurva) =>
      kurva.transform(((ms - awal) / lama).clamp(0.0, 1.0));

  /// [KurvaMembal] yang sisa ayunannya dihabiskan di ujungnya: di kapsul judul
  /// ±0,3% dari jaraknya masih terlihat sebagai geseran setengah piksel.
  static double _membal(double t, double pantul) {
    final sisa = 1 - KurvaMembal(pantul).transform(t);
    final habis = ((t - _mulaiHabis) / (1 - _mulaiHabis)).clamp(0.0, 1.0);
    return 1 - sisa * (1 - Curves.easeInOutCubic.transform(habis));
  }

  static const _mulaiHabis = 0.8;

  /// Dari [lama] menuju 1 sejauh [baru].
  static double _naik(double lama, double baru) => 1 - (1 - lama) * (1 - baru);

  static double _lengkung(double t) => math.sin(math.pi * t);

  /// Sisa bentuk sesaat (pipih, panjang, tegang) dari gerak yang disela.
  static double _sisaSela(double ms) => 1 - (ms / 150).clamp(0.0, 1.0);
}

/// 9-C21: letak kapsul & maskotnya pada satu saat (koordinat lapisan pesan), dan
/// diameter maskotnya ([sisi]).
@immutable
class BentukPesan {
  const BentukPesan({
    this.kapsul = Rect.zero,
    this.maskot = Offset.zero,
    this.sisi = LetakPesan.maskot,
  });

  final Rect kapsul;
  final Offset maskot;
  final double sisi;

  @override
  bool operator ==(Object other) =>
      other is BentukPesan &&
      other.kapsul == kapsul &&
      other.maskot == maskot &&
      other.sisi == sisi;

  @override
  int get hashCode => Object.hash(kapsul, maskot, sisi);
}

/// 9-J23: saat-saat gerak pesan yang punya suara, urut waktunya: tiga selama
/// membuka, dua selama menutup ([sampai] = maskotnya di tempat pulangnya). 9-J24:
/// tanpa [lompat] & [sampai] bila pesannya dari kapsul judul, karena maskotnya
/// tidak melompat.
enum SaatPesan { lompat, melebar, ikon, menyusut, sampai }

/// 9-J24: kapsul judul tempat sebuah pesan berangkat atau pulang.
@immutable
class AsalKapsul {
  const AsalKapsul({
    required this.pemilik,
    required this.kotak,
    required this.maskot,
    required this.judul,
  });

  /// Kapsul rumah yang aktif saat ini; null bila rumahnya di tempat lain.
  static AsalKapsul? kini() {
    final kapsul = KendaliMaskot.bersama.kapsulRumah;
    final kotak = kapsul?.kotakKapsul;
    if (kapsul == null || kotak == null) return null;
    return AsalKapsul(
      pemilik: kapsul,
      kotak: kotak,
      maskot: kapsul.tempatMaskot,
      judul: kapsul.salinan,
    );
  }

  final KapsulMaskot pemilik;

  /// Kotak kacanya di layar.
  final Rect kotak;

  /// [KapsulMaskot.tempatMaskot].
  final Rect maskot;

  /// [KapsulMaskot.salinan].
  final Widget judul;

  /// Kapsul yang sama setelah halamannya bergeser: kotaknya saja yang baru.
  AsalKapsul diGeser(Rect kotak) =>
      AsalKapsul(pemilik: pemilik, kotak: kotak, maskot: maskot, judul: judul);
}

/// 9-J24: ukuran & letak pesan yang diteruskan bila tempat pulangnya berganti
/// bentuk (kapsul judul ↔ rumah lain) di tengah geraknya.
enum UkurPesan { lebar, tinggi, tengah, atas, maskot, sisi }

/// 9-C21: penggerak satu pesan maskot: membuka, menutup, berganti isi, mekar
/// menjadi kartu, dan disentuh jari. Setiap gerak bisa disela: yang baru
/// berangkat dari bentuk & kecepatan saat itu, bukan dari awal.
class GerakPesan implements PesanTampil {
  GerakPesan(TickerProvider vsync, {this.saatTertutup, this.saatLewat})
    : mekar = AnimationController(vsync: vsync),
      ganti = AnimationController(vsync: vsync, value: 1),
      tekan = AnimationController.unbounded(vsync: vsync),
      tarik = AnimationController.unbounded(vsync: vsync),
      samping = AnimationController.unbounded(vsync: vsync),
      geli = AnimationController(
        vsync: vsync,
        duration: AppMotion.geli,
        value: 1,
      ),
      kartu = AnimationController.unbounded(vsync: vsync) {
    mekar
      ..addListener(_saatMekar)
      ..addStatusListener(_saatStatus);
  }

  final VoidCallback? saatTertutup;

  /// 9-J23: [SaatPesan] yang dilewati di satu frame, dipanggil di frame itu.
  final void Function(List<SaatPesan> lewat)? saatLewat;

  /// Yang belum dilewati di gerak yang sedang berjalan, dengan kemajuannya.
  List<(SaatPesan, double)> _menunggu = const [];

  /// 0–1 di sepanjang gerak yang sedang berjalan, membuka maupun menutup.
  final AnimationController mekar;

  /// 0–1: isi lama berganti isi baru; 1 = tidak sedang berganti.
  final AnimationController ganti;

  /// 0–1: ditekan jari.
  final AnimationController tekan;

  /// Tarikan jari (px), negatif = ke atas; dan geserannya ke samping.
  final AnimationController tarik;
  final AnimationController samping;

  /// 0 = kapsul, 1 = kartu.
  final AnimationController kartu;

  /// 9-R16: 0–1 selama maskotnya geli; 1 = tidak.
  final AnimationController geli;

  @override
  late final Listenable semua = Listenable.merge([
    mekar,
    ganti,
    tekan,
    tarik,
    samping,
    kartu,
    geli,
  ]);

  /// Letak kapsulnya, diisi setiap kali ia disusun, jadi bingkainya (9-R19)
  /// digambar dari letak di frame yang sama.
  final bentuk = ValueNotifier<BentukPesan>(const BentukPesan());

  /// Ukuran penuh isi (tanpa pantulan) & tinggi barisnya saat ini; diisi saat
  /// kapsulnya disusun.
  Size penuh = Size.zero;
  double tinggiBaris = 0;

  /// Lebar layar tempatnya disusun.
  double lebarLayar = 0;

  /// Diameter maskot pada [tahap]: dari sebesar rumahnya ke sebesar di kapsul.
  double sisiMaskot(TahapPesan tahap) => sambung(
    UkurPesan.sisi,
    lerpDouble(
      _kapsul?.maskot.width ?? asal.shortestSide,
      LetakPesan.maskot,
      tahap.pindah,
    )!,
  );

  /// 9-J24: lama gerak membuka & menutup, dari kapsul judul atau rumah lain.
  static Duration lamaBuka({required bool kapsul}) =>
      kapsul ? AppMotion.pulauKapsul : AppMotion.pulau;
  static Duration lamaTutup({required bool kapsul, bool dilempar = false}) =>
      switch ((kapsul, dilempar)) {
        (true, true) => AppMotion.pulauKapsulLempar,
        (true, false) => AppMotion.pulauKapsulTutup,
        (false, true) => AppMotion.pulauLempar,
        (false, false) => AppMotion.pulauTutup,
      };

  /// 9-J24: kapsul judul tempatnya berangkat atau pulang; null = maskotnya
  /// melompat dari rumah lain.
  AsalKapsul? get kapsul => _kapsul;
  AsalKapsul? _kapsul;

  /// Kapsul yang judulnya terakhir digambar: tetap ada sampai judul itu selesai
  /// memudar, juga bila tempat pulangnya sudah berganti.
  AsalKapsul? get berjudul => _berjudul;
  AsalKapsul? _berjudul;

  /// true = pesan yang baru tertutup menjadi kapsul judul lagi, jadi rumahnya
  /// tidak memantul.
  bool get pulangKeKapsul => _pulangKeKapsul;
  bool _pulangKeKapsul = false;

  /// true = [buka] berikutnya tumbuh dari kapsul judul, bila diberi [asal].
  /// Pesan yang berbalik arah memakai bentuk pulangnya.
  bool akanDariKapsul(AsalKapsul? asal) =>
      (_tampil && _menutup ? _kapsul : asal) != null;

  void _aturKapsul(AsalKapsul? baru) {
    _kapsul = baru;
    if (baru != null) _berjudul = baru;
  }

  /// Jarak pesan yang terbuka dari area aman: dari kapsul judul tepi atasnya
  /// tetap di tepi atas kapsul itu.
  double get jarakAtas => _jarakAtas;
  double _jarakAtas = LetakPesan.jarakAtas;

  /// Diisi saat pesannya disusun.
  @override
  Rect? kotakPenuh;

  @override
  double get sisih => _tampil ? tahap.sisih : 0;

  /// 9-J24: selisih bentuk terakhir dengan bentuk baru saat tempat pulangnya
  /// berganti bentuk; habis dalam [_lamaSambung] ms (kecepatan dasar).
  Map<UkurPesan, double>? _bentukSela;
  final _selisih = <UkurPesan, double>{};
  final _terakhir = <UkurPesan, double>{};
  static const _lamaSambung = 220;

  /// [nilai] hasil hitungan gerak yang sekarang, disambung dari bentuk sebelumnya
  /// bila gerak ini menyela gerak yang bentuknya lain.
  double sambung(UkurPesan ukur, double nilai) {
    final sela = _bentukSela?[ukur];
    if (sela == null) return _terakhir[ukur] = nilai;
    final selisih = _selisih.putIfAbsent(ukur, () => sela - nilai);
    return _terakhir[ukur] = nilai + selisih * sisaSambung;
  }

  /// Porsi selisih itu yang masih tersisa (0–1).
  double get sisaSambung {
    if (_bentukSela == null || mekar.isCompleted) return 0;
    final lama = TahapPesan.msDasar(mekar.duration ?? Duration.zero);
    final maju = (mekar.value - _mulai) * lama / _lamaSambung;
    return 1 - AppMotion.kurva.transform(maju.clamp(0.0, 1.0));
  }

  /// Ukuran penuh saat isinya mulai berganti.
  Size isiLama = Size.zero;

  /// true = mode Kurangi: langsung ke keadaan akhir.
  bool langsung = false;

  /// Ditekan sebesar ini.
  static const tambahTekan = 0.03;
  double get skala => 1 + tambahTekan * math.max(0, tekan.value);

  /// Letak jari di layar; null = tidak disentuh.
  Offset? _jari;
  Offset _jariAwal = Offset.zero;
  double _tarikAwal = 0;
  double _sampingAwal = 0;

  bool _tampil = false;
  bool _menutup = false;
  bool _kartuTerbuka = false;

  /// 9-J14: kartunya mekar begitu maskotnya sampai di tengah atas.
  bool _tungguKartu = false;

  /// Bentuk saat gerak sebelumnya disela, dan kemajuan saat yang baru mulai.
  TahapPesan? _sela;
  double _mulai = 0;

  Rect _asal = Rect.zero;
  Rect? _asalSela;

  /// Kemajuan saat [_asal] mulai didekati dari [_asalSela].
  double _mulaiAsal = 0;

  bool get menutup => _menutup;
  bool get kartuTerbuka => _kartuTerbuka;
  bool get disentuh => _jari != null;

  /// Tempat maskot berangkat & pulang (koordinat layar). Tujuan yang berganti
  /// selagi ia di udara didekati bertahap.
  Rect get asal {
    final sela = _asalSela;
    if (sela == null) return _asal;
    // Selalu sampai sebelum geraknya selesai.
    final porsi = math.min(_leburAsal, 1 - _mulaiAsal);
    if (porsi <= 0) return _asal;
    final maju = ((mekar.value - _mulaiAsal) / porsi).clamp(0.0, 1.0);
    return Rect.lerp(sela, _asal, maju)!;
  }

  set asal(Rect baru) => _asal = baru;

  /// 9-C28: tujuannya berpindah selagi maskotnya di udara (HP diputar):
  /// didekati bertahap dari yang sekarang, bukan melompat.
  void alihkanAsal(Rect baru) {
    _asalSela = asal;
    _mulaiAsal = mekar.value;
    _asal = baru;
  }

  static const _leburAsal = 0.35;

  TahapPesan get tahap => switch ((_menutup, _kapsul == null)) {
    (true, true) => TahapPesan.tutup(
      mekar.value,
      dari: _sela ?? TahapPesan.penuh,
      mulai: _mulai,
    ),
    (true, false) => TahapPesan.tutupKapsul(
      mekar.value,
      dari: _sela ?? TahapPesan.penuh,
      mulai: _mulai,
    ),
    (false, true) => TahapPesan.buka(
      mekar.value,
      dari: _sela ?? TahapPesan.nol,
      mulai: _mulai,
    ),
    (false, false) => TahapPesan.bukaKapsul(
      mekar.value,
      dari: _sela ?? TahapPesan.kapsul,
      mulai: _mulai,
    ),
  };

  /// Kemajuan membuka saat maskotnya sudah duduk, dan saat matanya kembali ke
  /// depan.
  double get _saatDuduk =>
      _kapsul == null ? TahapPesan.mulaiMekar : TahapPesan.dudukKapsul;
  double get _saatMelirik => _kapsul == null
      ? TahapPesan.selesaiMelirik
      : TahapPesan.selesaiMelirikKapsul;

  /// Putaran cincin atau bingkainya (radian): menggelinding, dan satu putaran
  /// setiap kali isinya berganti.
  double get putar =>
      tahap.putar +
      (ganti.isCompleted
          ? 0
          : 2 * math.pi * Curves.easeInOutCubic.transform(ganti.value)) +
      (geli.isCompleted || langsung
          ? 0
          : 2 * math.pi * _putarGeli.transform(geli.value));

  /// Rautnya geli dulu, baru cincinnya berputar.
  static const _putarGeli = Interval(0.4, 1, curve: Curves.easeInOutCubic);

  void gelikan() {
    if (!_menutup && !geli.isAnimating) geli.forward(from: 0);
  }

  /// Waktu tampil paling sedikit setelah jarinya dilepas. 9-J25: maskot yang
  /// geli sempat selesai berputar dulu.
  Duration get sisaDilepas => geli.isAnimating
      ? AppMotion.sisaPesan + AppMotion.selisihMaskot(AppMotion.geli)
      : AppMotion.sisaPesan;

  /// 9-R16: true = [titik] (koordinat layar) di wajah maskotnya, yang sudah
  /// sampai di kapsulnya.
  bool diWajah(Offset titik) =>
      mekar.value >= _saatDuduk &&
      (titik - bentuk.value.maskot).distance <= LetakPesan.maskot / 2;

  static const _tengahGanti = 0.5;

  /// true = maskotnya sudah duduk di pesan yang isinya tidak sedang berganti.
  bool get sudahSampai =>
      !_menutup &&
      mekar.value >= _saatMelirik &&
      (ganti.isCompleted || ganti.value > _tengahGanti);

  /// Arah mata maskot: ke lompatannya, ke teksnya, lalu ke depan; atau ke jari
  /// yang menyentuhnya.
  Offset get lirik {
    final jari = _jari;
    if (jari != null) return _arah(jari - bentuk.value.maskot);
    if (mekar.isCompleted) return Offset.zero;
    if (_kapsul != null) {
      // 9-J24: ia tidak melompat, jadi matanya hanya ke teksnya.
      return !_menutup && mekar.value < _saatMelirik
          ? const Offset(1, 0)
          : Offset.zero;
    }
    final tujuan = bentuk.value.kapsul.center - asal.center;
    if (_menutup) return tahap.pindah < 1 ? _arah(-tujuan) : Offset.zero;
    return mekar.value < TahapPesan.mulaiMekar
        ? _arah(tujuan)
        : mekar.value < TahapPesan.selesaiMelirik
        ? const Offset(1, 0)
        : Offset.zero;
  }

  static Offset _arah(Offset o) =>
      o.distance < 1 ? Offset.zero : o / o.distance;

  /// Raut maskot untuk pesan beraut [raut]: antusias selama melompat, terkejut
  /// saat ditekan, geli saat wajahnya diketuk beruntun, dan kembali diam saat
  /// pulang.
  RautMaskot rautUntuk(RautMaskot raut) => _menutup
      ? RautMaskot.diam
      : !geli.isCompleted
      ? RautMaskot.malu
      : disentuh
      ? RautMaskot.kaget
      : _kapsul != null
      ? (mekar.value < TahapPesan.gantiRautKapsul ? RautMaskot.diam : raut)
      : mekar.value < TahapPesan.mulaiMekar
      ? RautMaskot.kabar
      : raut;

  /// Muncul dari [dari] selama [lama] (nol = langsung penuh). Tanpa maskot
  /// ([bermaskot] false) tidak ada lompatannya. Sedang menutup → berbalik arah
  /// dari bentuk saat itu. 9-J14: [kartu] = langsung menjadi kartu dalam gerak
  /// yang sama. 9-J24: [kapsul] tidak null = tumbuh dari kapsul judul itu, dan
  /// pesannya berjarak [jarakAtas] dari area aman; [lama]-nya dari [lamaBuka].
  void buka(
    Rect dari,
    Duration lama, {
    bool bermaskot = true,
    bool kartu = false,
    AsalKapsul? kapsul,
    double jarakAtas = LetakPesan.jarakAtas,
  }) {
    final sela = _tampil && _menutup ? tahap : null;
    if (sela == null) {
      _asal = dari;
      _asalSela = null;
      _berjudul = null;
      _aturKapsul(kapsul);
      _jarakAtas = jarakAtas;
      _bentukSela = null;
      _terakhir.clear();
      kotakPenuh = null;
      _mulai = bermaskot || kapsul != null ? 0 : TahapPesan.mulaiKaca;
      for (final gerak in [tekan, tarik, samping, this.kartu]) {
        gerak.value = 0;
      }
    } else {
      // Titik berangkatnya dihitung sebelum [_mulai] berganti.
      _teruskanBentuk(sela, _kapsul);
      _mulai = _kapsul == null && sela.pindah >= 1 ? TahapPesan.mulaiMekar : 0;
    }
    _mulaiAsal = _mulai;
    _sela = sela;
    _tampil = true;
    _menutup = false;
    _kartuTerbuka = _tungguKartu = kartu;
    final diKapsul = _kapsul != null;
    _tunggu([
      if (bermaskot && !diKapsul) (SaatPesan.lompat, TahapPesan.mulaiLompat),
      // Berbalik arah sebelum sempat menyusut: tidak ada yang melebar.
      if ((sela?.lebar ?? 0) < 1)
        (
          SaatPesan.melebar,
          diKapsul ? TahapPesan.mulaiLebarKapsul : TahapPesan.mulaiLebar,
        ),
      (
        SaatPesan.ikon,
        diKapsul ? TahapPesan.mulaiIkonKapsul : TahapPesan.mulaiIkon,
      ),
    ]);
    mekar
      ..duration = lama
      ..forward(from: _mulai);
  }

  /// Pulang ke [ke] selama [lama], dari bentuk apa pun saat itu. 9-J24: [kapsul]
  /// tidak null = menyusut menjadi kapsul judul itu.
  void tutup(Rect ke, Duration lama, {AsalKapsul? kapsul}) {
    if (!_tampil || _menutup) return;
    final sela = _berbelok(ke, kapsul);
    _menutup = true;
    _kartuTerbuka = _tungguKartu = false;
    geli.value = 1;
    lepas();
    _pegas(kartu, AppMotion.pegasKartu, 0);
    // Ditutup sebelum melebar atau melompat: tidak ada yang menyusut atau
    // pulang.
    _tungguPulang(menyusut: sela.lebar > 0, sampai: sela.pindah > 0);
    mekar
      ..duration = lama
      ..forward(from: _mulai);
  }

  /// 9-J24: tempat pulangnya berganti selagi ia pulang (digulir, pindah halaman,
  /// HP diputar): menutup lagi dari bentuk saat itu, tanpa lompatan.
  void alihkanPulang(Rect ke, Duration lama, {AsalKapsul? kapsul}) {
    if (!_tampil || !_menutup) return;
    final menyusut = _menunggu.any((s) => s.$1 == SaatPesan.menyusut);
    final sela = _berbelok(ke, kapsul);
    _tungguPulang(menyusut: menyusut, sampai: sela.pindah > 0);
    mekar
      ..duration = lama
      ..forward(from: _mulai);
  }

  /// Kapsul judul tujuannya bergeser bersama halamannya.
  void geserKapsul(Rect rumah, Rect kotak) {
    _asal = rumah;
    _aturKapsul(_kapsul?.diGeser(kotak));
  }

  /// Menyiapkan jalan pulang ke [ke]; memberi bentuk saat ini.
  TahapPesan _berbelok(Rect ke, AsalKapsul? kapsul) {
    final sela = tahap;
    _teruskanBentuk(sela, kapsul);
    _asal = ke;
    _aturKapsul(kapsul);
    _sela = sela;
    // Belum memekar: maskotnya langsung berbalik.
    _mulai = _mulaiAsal = kapsul == null && sela.lebar <= 0 && sela.bingkai <= 0
        ? TahapPesan.mulaiPulang
        : 0;
    return sela;
  }

  /// Gerak yang baru, menuju atau dari [kapsul], berangkat dari bentuk saat ini:
  /// titik asalnya didekati bertahap, atau seluruh bentuknya disambung
  /// ([sambung]) bila ada kapsul judul di salah satu ujungnya.
  void _teruskanBentuk(TahapPesan sela, AsalKapsul? kapsul) {
    if (_kapsul == null && kapsul == null && _bentukSela == null) {
      _asalSela = sela.pindah < 1 ? asal : null;
      return;
    }
    _asalSela = null;
    _bentukSela = {..._terakhir};
    _selisih.clear();
  }

  void _tungguPulang({required bool menyusut, required bool sampai}) {
    final diKapsul = _kapsul != null;
    _tunggu([
      if (menyusut)
        (
          SaatPesan.menyusut,
          diKapsul ? TahapPesan.mulaiSusutKapsul : TahapPesan.mulaiSusut,
        ),
      if (sampai && !diKapsul) (SaatPesan.sampai, 1.0),
    ]);
  }

  /// Isi kapsulnya berganti tanpa menutup. [kartuTetap] (9-J20): kartunya tetap
  /// terbuka, dan isinya ikut berganti di sana. 9-J23: ikon yang belum muncul
  /// milik isi yang lama, jadi saatnya tidak lagi ditunggu.
  void gantiIsi(Duration lama, {bool kartuTetap = false}) {
    isiLama = penuh;
    _menunggu = [
      for (final saat in _menunggu)
        if (saat.$1 != SaatPesan.ikon) saat,
    ];
    if (!kartuTetap) ciutkanKartu();
    ganti
      ..duration = lama
      ..forward(from: 0);
  }

  // ---- Jari ----

  void sentuh(Offset jari) {
    _jari = jari;
    _jariAwal = jari;
    _tarikAwal = tarik.value;
    _sampingAwal = samping.value;
    tarik.stop();
    samping.stop();
    _pegas(tekan, AppMotion.pegasTekan, 1);
  }

  /// Mengikuti jari seperti karet: makin jauh ditarik makin berat.
  void seret(Offset jari) {
    if (_jari == null) return;
    _jari = jari;
    final geser = jari - _jariAwal;
    double karet(double jarak, double maks, double lunak) =>
        maks * (1 - math.exp(-jarak.abs() / lunak)) * jarak.sign;
    tarik.value =
        (_tarikAwal +
                (geser.dy > 0
                    ? karet(geser.dy, LetakPesan.turunMaks, 90)
                    : karet(geser.dy, LetakPesan.naikMaks, 60)))
            .clamp(-LetakPesan.naikMaks, LetakPesan.turunMaks);
    samping.value = (_sampingAwal + karet(geser.dx, LetakPesan.sampingMaks, 60))
        .clamp(-LetakPesan.sampingMaks, LetakPesan.sampingMaks);
  }

  /// Sejauh apa jarinya sudah turun sejak menyentuh (px).
  double get turunJari => (_jari ?? _jariAwal).dy - _jariAwal.dy;

  /// Jarak jarinya dari tempat ia mulai menyentuh (px).
  double get geserJari => ((_jari ?? _jariAwal) - _jariAwal).distance;

  void lepas() {
    _jari = null;
    _jariAwal = Offset.zero;
    _pegas(tekan, AppMotion.pegasTekan, 0);
    _pegas(tarik, AppMotion.pegasTarik, 0, px: true);
    _pegas(samping, AppMotion.pegasSamping, 0, px: true);
  }

  void mekarkanKartu() {
    if (_menutup || _kartuTerbuka) return;
    _kartuTerbuka = true;
    _pegas(kartu, AppMotion.pegasKartu, 1);
  }

  /// 9-J23: yang ditunggu gerak ini; yang sudah lewat saat ia berangkat
  /// ([_mulai]) tidak ikut.
  void _tunggu(List<(SaatPesan, double)> semua) => _menunggu = [
    for (final saat in semua)
      if (saat.$2 > _mulai) saat,
  ];

  void _umumkanSaat() {
    final lewat = [
      for (final (saat, kemajuan) in _menunggu)
        if (mekar.value >= kemajuan) saat,
    ];
    if (lewat.isEmpty) return;
    _menunggu = _menunggu.sublist(lewat.length);
    saatLewat?.call(lewat);
  }

  void _saatMekar() {
    _umumkanSaat();
    final mulai = _kapsul == null
        ? TahapPesan.mulaiMekar
        : TahapPesan.mulaiKartuKapsul;
    if (!_tungguKartu || mekar.value < mulai) return;
    _tungguKartu = false;
    _pegas(kartu, AppMotion.pegasKartu, 1);
  }

  void ciutkanKartu() {
    _kartuTerbuka = _tungguKartu = false;
    _pegas(kartu, AppMotion.pegasKartu, 0);
  }

  /// Berpegas dari nilai & kecepatan [gerak] saat ini ke [ke].
  void _pegas(
    AnimationController gerak,
    SpringDescription pegas,
    double ke, {
    bool px = false,
  }) {
    if (langsung) {
      gerak.value = ke;
      return;
    }
    if (gerak.value == ke && !gerak.isAnimating) return;
    gerak.animateWith(
      SpringSimulation(
        pegas,
        gerak.value,
        ke,
        gerak.velocity,
        snapToEnd: true,
        tolerance: px
            ? const Tolerance(distance: 0.1, velocity: 1)
            : const Tolerance(distance: 0.002, velocity: 0.02),
      ),
    );
  }

  void _saatStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _sela = null;
    _asalSela = null;
    _bentukSela = null;
    if (!_menutup) return;
    _tampil = false;
    _pulangKeKapsul = _kapsul != null;
    _kapsul = _berjudul = null;
    kotakPenuh = null;
    for (final gerak in [tekan, tarik, samping, kartu]) {
      gerak.value = 0;
    }
    saatTertutup?.call();
  }

  void dispose() {
    for (final gerak in [mekar, ganti, tekan, tarik, samping, kartu, geli]) {
      gerak.dispose();
    }
    bentuk.dispose();
  }
}

/// 9-C21: yang menahan waktu tampil sebuah pesan.
enum PenahanWaktu { jari, kartu, pembacaLayar }

/// 9-C21: waktu tampil pesan yang bisa dihentikan & dilanjutkan. Sisanya dihitung
/// per [AppMotion.langkahWaktu] dengan Timer sekali-jalan, jadi tidak ada frame
/// yang digambar selama pesannya diam, dan tidak ada Timer selama ditahan.
class WaktuPesan {
  WaktuPesan(this.saatHabis);

  final VoidCallback saatHabis;

  final _penahan = <PenahanWaktu>{};
  Timer? _timer;
  Duration? _sisa;

  /// Waktu yang tersisa; null = tidak ada pesan yang ditunggu.
  Duration? get sisa => _sisa;
  bool get berjalan => _timer != null;

  /// Pesan baru tampil selama [lama].
  void mulai(Duration lama) {
    _penahan.remove(PenahanWaktu.kartu);
    _sisa = lama;
    _jalankan();
  }

  void tahan(PenahanWaktu alasan) {
    _penahan.add(alasan);
    _timer?.cancel();
    _timer = null;
  }

  /// [minimal] = sisa waktu paling sedikit setelah dilanjutkan.
  void lanjutkan(PenahanWaktu alasan, {Duration minimal = Duration.zero}) {
    if (!_penahan.remove(alasan)) return;
    final sisa = _sisa;
    if (sisa != null && sisa < minimal) _sisa = minimal;
    _jalankan();
  }

  void batal() {
    _timer?.cancel();
    _timer = null;
    _sisa = null;
    _penahan
      ..remove(PenahanWaktu.jari)
      ..remove(PenahanWaktu.kartu);
  }

  void _jalankan() {
    _timer?.cancel();
    _timer = null;
    final sisa = _sisa;
    if (sisa == null || _penahan.isNotEmpty) return;
    final langkah = sisa < AppMotion.langkahWaktu
        ? sisa
        : AppMotion.langkahWaktu;
    _timer = Timer(langkah, () {
      final baru = sisa - langkah;
      _timer = null;
      if (baru > Duration.zero) {
        _sisa = baru;
        _jalankan();
      } else {
        _sisa = null;
        saatHabis();
      }
    });
  }
}
