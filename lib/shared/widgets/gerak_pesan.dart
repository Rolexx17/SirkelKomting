import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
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
/// Keduanya bisa berangkat dari bentuk apa pun (`dari`): setiap nilai bergerak
/// searah dari sana, tidak pernah melompat atau mundur dulu.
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
  });

  /// Kemajuan [t] 0–1 menuju [penuh]; [mulai] = kemajuan saat ia berangkat
  /// [dari] bentuk itu.
  factory TahapPesan.buka(double t, {TahapPesan dari = nol, double mulai = 0}) {
    if (t >= 1) return penuh;
    final lamaMs = AppMotion.pulau.inMilliseconds;
    final ms = t * lamaMs;
    double bagian(int awal, int lama, [Curve kurva = Curves.linear]) =>
        _bagian(ms, awal, lama, kurva);
    double naik(double lama, double baru) => 1 - (1 - lama) * (1 - baru);
    final sisa = _sisaSela(ms - mulai * lamaMs);
    final melompat = bagian(_awalLompat, 230);
    final lompat = Curves.easeInOutCubic.transform(melompat);
    final lebar = bagian(_awalLebar, 500, const KurvaMembal(pantul));
    final belumPergi = 1 - dari.pindah;
    return TahapPesan(
      pipih:
          (bagian(0, 90, AppMotion.kurva) - bagian(90, 70)) * belumPergi +
          dari.pipih * sisa,
      pindah: naik(dari.pindah, lompat),
      panjang: _lengkung(melompat) * belumPergi + dari.panjang * sisa,
      hadir: naik(dari.hadir, bagian(150, 110)),
      kaca: naik(dari.kaca, bagian(150, 150, AppMotion.kurva)),
      bingkai: naik(dari.bingkai, bagian(300, 120, AppMotion.kurva)),
      putar: gelinding * (lebar - lompat) * belumPergi + dari.putar * sisa,
      lebar: naik(dari.lebar, lebar),
      tegang:
          (menebal * _lengkung(bagian(535, 230)) -
                  menipis * _lengkung(bagian(_awalLebar, 190))) *
              (1 - dari.lebar) +
          dari.tegang * sisa,
      baris1: naik(dari.baris1, bagian(425, 220, AppMotion.kurva)),
      baris2: naik(dari.baris2, bagian(470, 220, AppMotion.kurva)),
      ikon: naik(
        dari.ikon,
        bagian(_awalIkon, 360, const KurvaMembal(pantulIkon)),
      ),
      gores: naik(dari.gores, bagian(560, 240, AppMotion.kurva)),
    );
  }

  /// Kemajuan [t] 0–1: 1 = maskot kembali di rumahnya. [dari] & [mulai] seperti
  /// di [TahapPesan.buka].
  factory TahapPesan.tutup(
    double t, {
    TahapPesan dari = penuh,
    double mulai = 0,
  }) {
    final lamaMs = AppMotion.pulauTutup.inMilliseconds;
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
    );
  }

  static const penuh = TahapPesan();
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
  );

  /// Lonjakan lebar kapsul & ikonnya, terhadap ukuran penuhnya.
  static const pantul = 0.075;
  static const pantulIkon = 0.165;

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
  static final mulaiLompat = _awalLompat / AppMotion.pulau.inMilliseconds;
  static final mulaiLebar = _awalLebar / AppMotion.pulau.inMilliseconds;
  static final mulaiIkon = _awalIkon / AppMotion.pulau.inMilliseconds;
  static final mulaiSusut = _awalSusut / AppMotion.pulauTutup.inMilliseconds;

  /// Kemajuan membuka saat maskotnya sudah sampai dan kapsulnya mulai memekar;
  /// saat kacanya mulai hadir; dan kemajuan menutup saat maskotnya berangkat
  /// pulang.
  static final mulaiMekar = 300 / AppMotion.pulau.inMilliseconds;
  static final mulaiKaca = 150 / AppMotion.pulau.inMilliseconds;
  static final mulaiPulang = 230 / AppMotion.pulauTutup.inMilliseconds;

  /// Matanya berpindah dari teks ke depan pada kemajuan ini.
  static final selesaiMelirik = 720 / AppMotion.pulau.inMilliseconds;

  /// 0–1: maskot sedang memipih.
  final double pipih;

  /// 0 = di rumahnya, 1 = di tengah atas.
  final double pindah;

  /// 0–1: maskot sedang memanjang searah lompatannya.
  final double panjang;

  /// Seberapa jauh kacanya sudah hadir (KacaBuram.kekuatan).
  final double hadir;

  /// 0 = lingkaran kacanya sebesar maskot, 1 = setinggi kapsul.
  final double kaca;

  /// 0 = cincin di maskotnya, 1 = bingkai di tepi kapsul (9-R19).
  final double bingkai;

  /// Putaran cincin (radian).
  final double putar;

  /// 0 = lingkaran, 1 = selebar isinya; melewati 1 sekali saat membuka.
  final double lebar;

  /// Perubahan tinggi kapsul terhadap tingginya (negatif = menipis).
  final double tegang;

  /// Kemunculan baris inti & baris tentang.
  final double baris1;
  final double baris2;

  /// Skala ikon, dan seberapa jauh gambarnya tergores.
  final double ikon;
  final double gores;

  /// Kemunculan baris ke-[urutan].
  double baris(int urutan) => urutan == 0 ? baris1 : baris2;

  static double _bagian(double ms, int awal, int lama, Curve kurva) =>
      kurva.transform(((ms - awal) / lama).clamp(0.0, 1.0));

  static double _lengkung(double t) => math.sin(math.pi * t);

  /// Sisa bentuk sesaat (pipih, panjang, tegang) dari gerak yang disela.
  static double _sisaSela(double ms) => 1 - (ms / 150).clamp(0.0, 1.0);
}

/// 9-C21: letak kapsul & maskotnya pada satu saat (koordinat lapisan pesan).
@immutable
class BentukPesan {
  const BentukPesan({this.kapsul = Rect.zero, this.maskot = Offset.zero});

  final Rect kapsul;
  final Offset maskot;

  @override
  bool operator ==(Object other) =>
      other is BentukPesan && other.kapsul == kapsul && other.maskot == maskot;

  @override
  int get hashCode => Object.hash(kapsul, maskot);
}

/// 9-J23: saat-saat gerak pesan yang punya suara, urut waktunya: tiga selama
/// membuka, dua selama menutup ([sampai] = maskotnya di tempat pulangnya).
enum SaatPesan { lompat, melebar, ikon, menyusut, sampai }

/// 9-C21: penggerak satu pesan maskot: membuka, menutup, berganti isi, mekar
/// menjadi kartu, dan disentuh jari. Setiap gerak bisa disela: yang baru
/// berangkat dari bentuk & kecepatan saat itu, bukan dari awal.
class GerakPesan {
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
  double sisiMaskot(TahapPesan tahap) =>
      lerpDouble(asal.shortestSide, LetakPesan.maskot, tahap.pindah)!;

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

  TahapPesan get tahap => _menutup
      ? TahapPesan.tutup(
          mekar.value,
          dari: _sela ?? TahapPesan.penuh,
          mulai: _mulai,
        )
      : TahapPesan.buka(
          mekar.value,
          dari: _sela ?? TahapPesan.nol,
          mulai: _mulai,
        );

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

  /// 9-R16: true = [titik] (koordinat layar) di wajah maskotnya, yang sudah
  /// sampai di kapsulnya.
  bool diWajah(Offset titik) =>
      mekar.value >= TahapPesan.mulaiMekar &&
      (titik - bentuk.value.maskot).distance <= LetakPesan.maskot / 2;

  static const _tengahGanti = 0.5;

  /// true = maskotnya sudah duduk di pesan yang isinya tidak sedang berganti.
  bool get sudahSampai =>
      !_menutup &&
      mekar.value >= TahapPesan.selesaiMelirik &&
      (ganti.isCompleted || ganti.value > _tengahGanti);

  /// Arah mata maskot: ke lompatannya, ke teksnya, lalu ke depan; atau ke jari
  /// yang menyentuhnya.
  Offset get lirik {
    final jari = _jari;
    if (jari != null) return _arah(jari - bentuk.value.maskot);
    if (mekar.isCompleted) return Offset.zero;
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
      : mekar.value < TahapPesan.mulaiMekar
      ? RautMaskot.kabar
      : raut;

  /// Muncul dari [dari] selama [lama] (nol = langsung penuh). Tanpa maskot
  /// ([bermaskot] false) tidak ada lompatannya. Sedang menutup → berbalik arah
  /// dari bentuk saat itu. 9-J14: [kartu] = langsung menjadi kartu dalam gerak
  /// yang sama.
  void buka(
    Rect dari,
    Duration lama, {
    bool bermaskot = true,
    bool kartu = false,
  }) {
    final sela = _tampil && _menutup ? tahap : null;
    if (sela == null) {
      _asal = dari;
      _asalSela = null;
      _mulai = bermaskot ? 0 : TahapPesan.mulaiKaca;
      for (final gerak in [tekan, tarik, samping, this.kartu]) {
        gerak.value = 0;
      }
    } else {
      // Titik berangkatnya dihitung sebelum [_mulai] berganti.
      _asalSela = sela.pindah < 1 ? asal : null;
      _mulai = sela.pindah >= 1 ? TahapPesan.mulaiMekar : 0;
    }
    _mulaiAsal = _mulai;
    _sela = sela;
    _tampil = true;
    _menutup = false;
    _kartuTerbuka = _tungguKartu = kartu;
    _tunggu([
      if (bermaskot) (SaatPesan.lompat, TahapPesan.mulaiLompat),
      // Berbalik arah sebelum sempat menyusut: tidak ada yang melebar.
      if ((sela?.lebar ?? 0) < 1) (SaatPesan.melebar, TahapPesan.mulaiLebar),
      (SaatPesan.ikon, TahapPesan.mulaiIkon),
    ]);
    mekar
      ..duration = lama
      ..forward(from: _mulai);
  }

  /// Pulang ke [ke] selama [lama], dari bentuk apa pun saat itu.
  void tutup(Rect ke, Duration lama) {
    if (!_tampil || _menutup) return;
    final sela = tahap;
    _asalSela = sela.pindah < 1 ? asal : null;
    _asal = ke;
    _sela = sela;
    // Belum memekar: maskotnya langsung berbalik.
    _mulai = _mulaiAsal = sela.lebar <= 0 && sela.bingkai <= 0
        ? TahapPesan.mulaiPulang
        : 0;
    _menutup = true;
    _kartuTerbuka = _tungguKartu = false;
    geli.value = 1;
    lepas();
    _pegas(kartu, AppMotion.pegasKartu, 0);
    _tunggu([
      // Ditutup sebelum melebar atau melompat: tidak ada yang menyusut atau
      // pulang.
      if (sela.lebar > 0) (SaatPesan.menyusut, TahapPesan.mulaiSusut),
      if (sela.pindah > 0) (SaatPesan.sampai, 1.0),
    ]);
    mekar
      ..duration = lama
      ..forward(from: _mulai);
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
    if (!_tungguKartu || mekar.value < TahapPesan.mulaiMekar) return;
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
    if (!_menutup) return;
    _tampil = false;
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
