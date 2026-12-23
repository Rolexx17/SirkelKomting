import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxParentData, RenderShiftedBox;

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';

/// 9-C16: letak pesan maskot di atas layar, satu sumber untuk tampilan & test:
/// di tengah, di bawah area aman, dan tidak pernah menyentuh tepi layar.
abstract final class LetakPesan {
  /// Jarak kapsulnya ke area aman; maskot yang sedikit keluar dari tepinya
  /// tetap di bawah status bar.
  static const jarakAtas = 12.0;

  /// Lebar terbesarnya, dan sisa lebar layar di kiri + kanannya.
  static const lebarMaks = 400.0;
  static const sisaLebar = 24.0;

  /// Sisa di setiap sisi pada puncak pantulannya.
  static const sisaPantul = 2.0;

  /// Diameter maskot saat duduk di kapsul, dan sejauh apa ia keluar dari tepi
  /// atas & kirinya.
  static const maskot = 48.0;
  static const tonjol = 6.0;

  /// Tinggi terkecil kapsulnya: dua kali sudutnya.
  static const tinggiMin = AppSizes.radiusXL * 2;

  static double lebarUntuk(Size layar, EdgeInsets aman) => math.max(
    maskot,
    math.min(lebarMaks, layar.width - aman.horizontal - sisaLebar),
  );

  /// Lebar yang tidak boleh dilewati, juga saat memantul.
  static double batasPantul(Size layar, EdgeInsets aman) =>
      layar.width - aman.horizontal - sisaPantul * 2;

  static double tengahX(double lebarLayar, EdgeInsets aman) =>
      aman.left + (lebarLayar - aman.horizontal) / 2;

  /// Tempat pesan muncul bila rumah maskot tidak terlihat: satu titik di tengah
  /// atas, tepat di tempat kapsulnya.
  static Rect asalAtas(Size layar, EdgeInsets aman) => Rect.fromCenter(
    center: Offset(
      tengahX(layar.width, aman),
      aman.top + jarakAtas + tinggiMin / 2,
    ),
    width: 0,
    height: 0,
  );
}

/// 9-C16: keadaan pesan pada satu saat. Membuka ([TahapPesan.buka]) selama
/// [AppMotion.pulau]:
///
/// 1. ancang-ancang 90 ms: maskot memipih ([pipih]);
/// 2. ia melompat ([pindah]) sambil memanjang searah geraknya ([panjang]), dan
///    kapsul menetes darinya: [lebar] memantul [pantulLebar], [tinggi] menyusul
///    [AppMotion.jedaTinggiPulau] dan memantul [pantulTinggi];
/// 3. ia mendarat (1,08 → 0,96 → 1), lalu kedua [baris] teks naik bergantian.
///
/// Menutup ([TahapPesan.tutup]) selama [AppMotion.pulauTutup]: teks hilang,
/// kapsul menyusut menjadi maskot yang melompat pulang. Pantulan pulangnya milik
/// rumahnya (RumahMaskot).
///
/// Yang memantul bentuk & skala, bukan opasitas.
///
/// Dasar: Apple HIG Motion (Dynamic Island) — isi yang tumbuh dari sumbernya
/// menjelaskan sendiri dari mana ia datang dan ke mana ia pergi.
@immutable
class TahapPesan {
  const TahapPesan({
    this.pipih = 0,
    this.pindah = 1,
    this.panjang = 0,
    this.lebar = 1,
    this.tinggi = 1,
    this.hadir = 1,
    this.mendarat = 1,
    this.baris1 = 1,
    this.baris2 = 1,
  });

  /// Kemajuan [t] 0–1: 0 = maskot di rumahnya, 1 = [penuh].
  factory TahapPesan.buka(double t) {
    if (t >= 1) return penuh;
    double bagian(int awal, int lama, [Curve kurva = Curves.linear]) =>
        _bagian(t * AppMotion.pulau.inMilliseconds, awal, lama, kurva);
    final lompat = bagian(_ancang, _lompat);
    final jeda = AppMotion.jedaTinggiPulau.inMilliseconds;
    return TahapPesan(
      pipih: bagian(0, _ancang, AppMotion.kurva) - bagian(_ancang, 60),
      pindah: Curves.easeInOutCubic.transform(lompat),
      panjang: math.sin(math.pi * lompat),
      lebar: bagian(120, 580, const KurvaMembal(pantulLebar)),
      tinggi: bagian(120 + jeda, 580 - jeda, const KurvaMembal(pantulTinggi)),
      hadir: bagian(110, 140, AppMotion.kurva),
      mendarat: _pendaratan(bagian(_ancang + _lompat, 370)),
      baris1: bagian(360, 180, AppMotion.kurva),
      baris2: bagian(360 + _jedaBaris, 180, AppMotion.kurva),
    );
  }

  /// Kemajuan [t] 0–1: 0 = [penuh], 1 = maskot kembali di rumahnya.
  factory TahapPesan.tutup(double t) {
    double sisa(int awal, int lama, [Curve kurva = Curves.linear]) =>
        1 - _bagian(t * AppMotion.pulauTutup.inMilliseconds, awal, lama, kurva);
    final lompat = 1 - sisa(180, 280);
    final baris = sisa(0, 110);
    final susut = sisa(60, 230, Curves.easeInOutCubic);
    return TahapPesan(
      pindah: 1 - Curves.easeInOutCubic.transform(lompat),
      panjang: math.sin(math.pi * lompat),
      lebar: susut,
      tinggi: susut,
      hadir: sisa(210, 110),
      baris1: baris,
      baris2: baris,
    );
  }

  /// Di antara [a] dan [b], untuk gerak yang disela di tengah jalan.
  factory TahapPesan.antara(TahapPesan a, TahapPesan b, double t) {
    double di(double dari, double ke) => lerpDouble(dari, ke, t)!;
    return TahapPesan(
      pipih: di(a.pipih, b.pipih),
      pindah: di(a.pindah, b.pindah),
      panjang: di(a.panjang, b.panjang),
      lebar: di(a.lebar, b.lebar),
      tinggi: di(a.tinggi, b.tinggi),
      hadir: di(a.hadir, b.hadir),
      mendarat: di(a.mendarat, b.mendarat),
      baris1: di(a.baris1, b.baris1),
      baris2: di(a.baris2, b.baris2),
    );
  }

  static const penuh = TahapPesan();

  /// Lonjakan lebar & tinggi kapsul, terhadap ukuran penuhnya.
  static const pantulLebar = 0.10;
  static const pantulTinggi = 0.14;

  /// Lama ancang-ancang, lompatan, dan jeda antarbaris teks (ms).
  static const _ancang = 90;
  static const _lompat = 240;
  static const _jedaBaris = 40;

  /// Maskot memipih menjadi 1,12 × 0,86 dan memanjang searah geraknya.
  static const lebarPipih = 0.12;
  static const tinggiPipih = 0.14;
  static const tambahPanjang = 0.18;
  static const kurangTebal = 0.10;

  /// 0–1: maskot sedang memipih.
  final double pipih;

  /// 0 = di rumahnya, 1 = di kapsulnya.
  final double pindah;

  /// 0–1: maskot sedang memanjang searah lompatannya.
  final double panjang;

  /// 0 = sebesar maskot, 1 = penuh; melewati 1 sekali saat membuka.
  final double lebar;
  final double tinggi;

  /// Seberapa jauh kacanya sudah hadir ([KacaBuram.kekuatan]).
  final double hadir;

  /// Skala maskot saat mendarat.
  final double mendarat;

  /// Kemunculan baris inti & baris tentang.
  final double baris1;
  final double baris2;

  /// Kemunculan baris ke-[urutan].
  double baris(int urutan) => urutan == 0 ? baris1 : baris2;

  static double _bagian(double ms, int awal, int lama, Curve kurva) =>
      kurva.transform(((ms - awal) / lama).clamp(0.0, 1.0));

  static double _pendaratan(double t) {
    if (t <= 0 || t >= 1) return 1;
    double antara(double dari, double ke, double awal, double akhir) =>
        lerpDouble(
          dari,
          ke,
          Curves.easeInOut.transform(
            ((t - awal) / (akhir - awal)).clamp(0.0, 1.0),
          ),
        )!;
    return t < 0.25
        ? antara(1, 1.08, 0, 0.25)
        : t < 0.6
        ? antara(1.08, 0.96, 0.25, 0.6)
        : antara(0.96, 1, 0.6, 1);
  }
}

/// 9-C16: penggerak satu pesan maskot: membuka, menutup, berganti isi, dan
/// digeser jari. Setiap gerak bisa disela: yang baru berangkat dari bentuk saat
/// itu, bukan dari awal.
class GerakPesan {
  GerakPesan(TickerProvider vsync, {this.saatTerbuka, this.saatTertutup})
    : mekar = AnimationController(vsync: vsync),
      ganti = AnimationController(vsync: vsync, value: 1),
      geser = AnimationController.unbounded(vsync: vsync) {
    mekar.addStatusListener(_saatStatus);
  }

  final VoidCallback? saatTerbuka;
  final VoidCallback? saatTertutup;

  /// 0–1 di sepanjang gerak yang sedang berjalan, membuka maupun menutup.
  final AnimationController mekar;

  /// 0–1: isi lama berganti isi baru; 1 = tidak sedang berganti.
  final AnimationController ganti;

  /// Geseran jari (px), negatif = ke atas.
  final AnimationController geser;

  late final Listenable semua = Listenable.merge([mekar, ganti, geser]);

  /// Tempat maskot berangkat dan pulang (koordinat layar).
  Rect asal = Rect.zero;

  /// Ukuran penuh isi kapsul; diisi saat ia disusun.
  Size isi = Size.zero;

  /// Ukuran penuh isi sebelumnya, selama [ganti].
  Size isiLama = Size.zero;

  /// Ukuran penuh kapsulnya saat ini (tanpa pantulan) dan lebar layarnya; diisi
  /// saat ia disusun.
  Size bingkai = Size.zero;
  double lebarLayar = 0;

  /// Titik tengah maskot saat duduk di sudut kiri atas kapsul yang diam. Tidak
  /// ikut melebar bersama pantulan kapsulnya, jadi tidak pernah keluar layar.
  Offset dudukMaskot(EdgeInsets aman) {
    const tengah = LetakPesan.maskot / 2 - LetakPesan.tonjol;
    return Offset(
      LetakPesan.tengahX(lebarLayar, aman) - bingkai.width / 2 + tengah,
      aman.top + LetakPesan.jarakAtas + tengah,
    );
  }

  bool _tampil = false;
  bool _menutup = false;

  /// Bentuk saat gerak sebelumnya disela; null = tidak disela.
  TahapPesan? _sela;

  /// Berbalik arah dimulai setelah lompatannya, dan bentuk yang disela melebur
  /// selama porsi ini.
  static const _mulaiBalik = 0.5;
  static const _lebur = 0.35;

  bool get menutup => _menutup;

  /// true = tidak ada yang bergerak, jadi tepi kacanya boleh mengental.
  bool get tenang =>
      _tampil &&
      !_menutup &&
      mekar.isCompleted &&
      ganti.isCompleted &&
      geser.value == 0;

  TahapPesan get tahap {
    final t = mekar.value;
    final kini = _menutup ? TahapPesan.tutup(t) : TahapPesan.buka(t);
    final sela = _sela;
    if (sela == null) return kini;
    final awal = _menutup ? 0.0 : _mulaiBalik;
    final maju = ((t - awal) / _lebur).clamp(0.0, 1.0);
    return TahapPesan.antara(sela, kini, AppMotion.kurva.transform(maju));
  }

  /// Muncul dari [dari] selama [lama] (nol = langsung penuh). Sedang menutup →
  /// berbalik arah.
  void buka(Rect dari, Duration lama) {
    final berbalik = _tampil && _menutup;
    _sela = berbalik ? tahap : null;
    if (!berbalik) {
      asal = dari;
      geser.value = 0;
    }
    _tampil = true;
    _menutup = false;
    mekar
      ..duration = lama
      ..forward(from: berbalik ? _mulaiBalik : 0);
  }

  /// Pulang ke [ke] selama [lama].
  void tutup(Rect ke, Duration lama) {
    if (!_tampil || _menutup) return;
    _sela = mekar.isCompleted ? null : tahap;
    asal = ke;
    _menutup = true;
    kembalikanGeser(lama);
    mekar
      ..duration = lama
      ..forward(from: 0);
  }

  /// Isi kapsulnya berganti tanpa menutup.
  void gantiIsi(Duration lama) {
    isiLama = isi;
    ganti
      ..duration = lama
      ..forward(from: 0);
  }

  /// Kapsul yang digeser jari kembali ke tempatnya.
  void kembalikanGeser(Duration lama) {
    if (geser.value == 0) return;
    if (lama == Duration.zero) {
      geser.value = 0;
      return;
    }
    geser.animateTo(
      0,
      duration: AppMotion.sedang,
      curve: AppMotion.kurvaMelambat,
    );
  }

  void _saatStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _sela = null;
    if (!_menutup) {
      saatTerbuka?.call();
      return;
    }
    _tampil = false;
    saatTertutup?.call();
  }

  void dispose() {
    mekar.dispose();
    ganti.dispose();
    geser.dispose();
  }
}

/// 9-C16: [TahapPesan] & kemajuan pergantian isi untuk yang berada di dalam pesan.
class LingkupPesan extends InheritedWidget {
  const LingkupPesan({
    super.key,
    required this.tahap,
    required this.ganti,
    required super.child,
  });

  final TahapPesan tahap;
  final double ganti;

  static LingkupPesan? _di(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupPesan>();

  /// Seberapa jauh baris ke-[urutan] sudah terlihat (0–1): mengikuti bukaan
  /// kapsulnya, atau pergantian isinya.
  static double hadirBaris(BuildContext context, int urutan) {
    final lingkup = _di(context);
    if (lingkup == null) return 1;
    final g = lingkup.ganti;
    final awal = _mulaiBaru + _jedaBaru * urutan;
    final berganti = g >= 1
        ? 1.0
        : AppMotion.kurva.transform(((g - awal) / _lamaBaru).clamp(0.0, 1.0));
    return math.min(lingkup.tahap.baris(urutan), berganti);
  }

  /// Isi lama habis pada porsi ini, dan isi baru mulai muncul sesudahnya.
  static const habisLama = 0.25;
  static const _mulaiBaru = 0.3;
  static const _jedaBaru = 0.08;
  static const _lamaBaru = 0.4;

  @override
  bool updateShouldNotify(LingkupPesan lama) =>
      !identical(lama.tahap, tahap) || lama.ganti != ganti;
}

/// 9-C16: satu baris teks pesan yang naik sambil memudar masuk pada gilirannya.
class BarisPesan extends StatelessWidget {
  const BarisPesan({super.key, required this.urutan, required this.child});

  final int urutan;
  final Widget child;

  static const _naik = 10.0;

  @override
  Widget build(BuildContext context) {
    final hadir = LingkupPesan.hadirBaris(context, urutan);
    return Opacity(
      opacity: hadir,
      child: Transform.translate(
        offset: Offset(0, _naik * (1 - hadir)),
        child: child,
      ),
    );
  }
}

/// 9-C16: tanda kecil di sudut maskot (ikon jenis kabar), yang membesar bersama
/// baris pertama.
class TandaPesan extends StatelessWidget {
  const TandaPesan({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Transform.scale(scale: LingkupPesan.hadirBaris(context, 0), child: child);
}

/// 9-C16: maskot dan pesannya di atas halaman. [pesan] (sebuah [KapsulPesan])
/// menetes dari [GerakPesan.asal] ke tengah atas, dan [maskot] melompat ke sudut
/// kiri atasnya; null = pesan tanpa maskot. Selain di kapsulnya, sentuhan
/// diteruskan ke halaman.
class SusunanMaskot extends StatelessWidget {
  const SusunanMaskot({
    super.key,
    required this.gerak,
    required this.aman,
    required this.pesan,
    this.maskot,
  });

  final GerakPesan gerak;
  final EdgeInsets aman;
  final Widget pesan;
  final Widget? maskot;

  @override
  Widget build(BuildContext context) {
    final maskot = this.maskot;
    return CustomMultiChildLayout(
      delegate: _TataPesan(gerak, aman),
      children: [
        LayoutId(id: _Bagian.pesan, child: pesan),
        if (maskot != null)
          LayoutId(
            id: _Bagian.maskot,
            // Sentuhan menembus ke kapsulnya, yang juga dibacakan.
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: AnimatedBuilder(
                  animation: gerak.semua,
                  builder: (context, badan) {
                    final tahap = gerak.tahap;
                    return Transform(
                      transform: _bentukMaskot(tahap),
                      child: LingkupPesan(
                        tahap: tahap,
                        ganti: gerak.ganti.value,
                        child: badan!,
                      ),
                    );
                  },
                  child: maskot,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Ukuran, pipihan, dan regangan maskot pada satu saat. Badannya selalu disusun
  /// sebesar [LetakPesan.maskot]; yang berubah hanya transformnya.
  Matrix4 _bentukMaskot(TahapPesan tahap) {
    const tengah = LetakPesan.maskot / 2;
    final sisi = lerpDouble(
      gerak.asal.shortestSide,
      LetakPesan.maskot,
      tahap.pindah,
    )!;
    final skala = sisi / LetakPesan.maskot * tahap.mendarat;
    // Searah lompatannya: dari rumah ke tempat duduknya.
    final arah = gerak.dudukMaskot(aman) - gerak.asal.center;
    final sudut = arah.distance == 0 ? 0.0 : arah.direction;
    final pipih = tahap.pipih;
    return Matrix4.identity()
      // Memipih dengan kaki tetap di tempatnya.
      ..translateByDouble(
        tengah,
        tengah + sisi * TahapPesan.tinggiPipih / 2 * pipih,
        0,
        1,
      )
      ..rotateZ(sudut)
      ..scaleByDouble(
        1 + TahapPesan.tambahPanjang * tahap.panjang,
        1 - TahapPesan.kurangTebal * tahap.panjang,
        1,
        1,
      )
      ..rotateZ(-sudut)
      ..scaleByDouble(
        skala * (1 + TahapPesan.lebarPipih * pipih),
        skala * (1 - TahapPesan.tinggiPipih * pipih),
        1,
        1,
      )
      ..translateByDouble(-tengah, -tengah, 0, 1);
  }
}

enum _Bagian { pesan, maskot }

class _TataPesan extends MultiChildLayoutDelegate {
  _TataPesan(this.gerak, this.aman) : super(relayout: gerak.semua);

  final GerakPesan gerak;
  final EdgeInsets aman;

  @override
  void performLayout(Size size) {
    gerak.lebarLayar = size.width;
    final tahap = gerak.tahap;
    final pindah = tahap.pindah;
    final bermaskot = hasChild(_Bagian.maskot);
    final asal = gerak.asal.center;
    final geser = Offset(0, gerak.geser.value);
    final atas = aman.top + LetakPesan.jarakAtas;
    final kapsul = layoutChild(
      _Bagian.pesan,
      BoxConstraints(
        maxWidth: size.width,
        maxHeight: math.max(0, size.height - atas),
      ),
    );
    // Terisi setelah kapsulnya disusun.
    final duduk = gerak.dudukMaskot(aman);
    var diam = Offset(
      LetakPesan.tengahX(size.width, aman) - kapsul.width / 2,
      atas,
    );
    if (bermaskot) {
      // Tumbuh dari maskotnya dan menyusut kembali ke sana, jadi keduanya tidak
      // pernah terpisah.
      diam = Offset.lerp(
        duduk - kapsul.center(Offset.zero),
        diam,
        tahap.lebar.clamp(0.0, 1.0),
      )!;
    }
    positionChild(
      _Bagian.pesan,
      Offset.lerp(asal - kapsul.center(Offset.zero), diam, pindah)! + geser,
    );

    if (!bermaskot) return;
    layoutChild(
      _Bagian.maskot,
      BoxConstraints.tight(const Size.square(LetakPesan.maskot)),
    );
    // Lompatannya melengkung: naik dulu, baru menyamping.
    final puncak = Offset(lerpDouble(asal.dx, duduk.dx, 0.25)!, duduk.dy);
    final letak = Offset.lerp(
      Offset.lerp(asal, puncak, pindah),
      Offset.lerp(puncak, duduk, pindah),
      pindah,
    )!;
    positionChild(
      _Bagian.maskot,
      letak.translate(-LetakPesan.maskot / 2, -LetakPesan.maskot / 2) + geser,
    );
  }

  @override
  bool shouldRelayout(_TataPesan lama) =>
      lama.gerak != gerak || lama.aman != aman;
}

/// 9-C16: kapsul kaca pesan maskot. Tumbuh dari lingkaran sebesar maskot di
/// rumahnya sampai sebesar isinya; [child] di sebelah kanan maskot. Berganti isi
/// ([isiLama] → [child]): kapsulnya meregang ke ukuran baru, tidak menutup dulu.
///
/// Yang dianimasikan bentuknya, bukan skala teksnya, jadi teks tidak pernah
/// gepeng. Kacanya hadir lewat [KacaBuram.kekuatan], bukan opasitas (9-R11), dan
/// memakai satu jatah kaca cair; bila habis, cadangannya.
class KapsulPesan extends StatelessWidget {
  const KapsulPesan({
    super.key,
    required this.gerak,
    required this.aman,
    this.bermaskot = true,
    this.isiLama,
    required this.child,
  });

  final GerakPesan gerak;
  final EdgeInsets aman;

  /// false = tanpa tempat maskot di kirinya.
  final bool bermaskot;

  /// Isi sebelumnya, yang menghilang di awal [GerakPesan.ganti].
  final Widget? isiLama;
  final Widget child;

  static const _jarakIsi = LetakPesan.maskot - LetakPesan.tonjol + 10;

  /// Isi dalam bingkainya; Material: gaya teks bawaan di atas Navigator.
  Widget _berbingkai(Widget isi) => Material(
    type: MaterialType.transparency,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: LetakPesan.tinggiMin),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          bermaskot ? _jarakIsi : AppSizes.m,
          AppSizes.s,
          AppSizes.l,
          AppSizes.s,
        ),
        child: isi,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final layar = MediaQuery.sizeOf(context);
    final maks = LetakPesan.lebarUntuk(layar, aman);
    final batas = LetakPesan.batasPantul(layar, aman);
    final lama = isiLama == null ? null : _berbingkai(isiLama!);
    return AnimatedBuilder(
      animation: gerak.semua,
      builder: (context, isi) {
        final tahap = gerak.tahap;
        final ganti = gerak.ganti.value;
        return KacaBuram.tebal(
          warna: Theme.of(context).colorScheme.surfaceContainer,
          // 9-J13: teks di atasnya hanya onSurface.
          cair: true,
          kekuatan: tahap.hadir,
          // 9-J16: tepinya mengental setelah selesai bergerak.
          tenang: gerak.tenang,
          child: _Mekar(
            gerak: gerak,
            lebar: tahap.lebar,
            tinggi: tahap.tinggi,
            ganti: ganti,
            asal: gerak.asal.size,
            maks: maks,
            batas: batas,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                LingkupPesan(tahap: tahap, ganti: ganti, child: isi!),
                if (lama != null && ganti < LingkupPesan.habisLama)
                  Positioned(
                    left: 0,
                    top: 0,
                    width: gerak.isiLama.width,
                    height: gerak.isiLama.height,
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: Opacity(
                          opacity: 1 - ganti / LingkupPesan.habisLama,
                          child: lama,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
      child: _berbingkai(child),
    );
  }
}

/// Bingkai yang ukurannya di antara [asal] dan ukuran penuh [child] (paling lebar
/// [maks]), dan tidak pernah lebih lebar dari [batas] di puncak pantulannya.
/// [child] disusun tepat sekali pada ukuran penuhnya, rata kiri & di tengah
/// vertikal.
class _Mekar extends SingleChildRenderObjectWidget {
  const _Mekar({
    required this.gerak,
    required this.lebar,
    required this.tinggi,
    required this.ganti,
    required this.asal,
    required this.maks,
    required this.batas,
    required super.child,
  });

  /// Tempat mencatat ukuran penuhnya.
  final GerakPesan gerak;
  final double lebar;
  final double tinggi;
  final double ganti;
  final Size asal;
  final double maks;
  final double batas;

  @override
  _RenderMekar createRenderObject(BuildContext context) => _RenderMekar(this);

  @override
  void updateRenderObject(BuildContext context, _RenderMekar renderObject) =>
      renderObject.atur(this);
}

class _RenderMekar extends RenderShiftedBox {
  _RenderMekar(this._atur) : super(null);

  _Mekar _atur;

  void atur(_Mekar baru) {
    final lama = _atur;
    _atur = baru;
    if (lama.gerak != baru.gerak ||
        lama.lebar != baru.lebar ||
        lama.tinggi != baru.tinggi ||
        lama.ganti != baru.ganti ||
        lama.asal != baru.asal ||
        lama.maks != baru.maks ||
        lama.batas != baru.batas) {
      markNeedsLayout();
    }
  }

  static const _membalGanti = KurvaMembal(0.08);
  static const _regang = 0.05;

  /// Ukuran penuh untuk isi seukuran [baru]; selama berganti, dari ukuran isi
  /// lama sambil meregang sebentar.
  Size _penuh(Size baru) {
    final lama = _atur.gerak.isiLama;
    final t = _atur.ganti;
    if (t >= 1 || lama.isEmpty) return baru;
    final maju = _membalGanti.transform(t);
    final regang = 1 + _regang * math.sin(math.pi * math.min(1.0, t * 1.6));
    return Size(
      lerpDouble(lama.width, baru.width, maju)! * regang,
      lerpDouble(lama.height, baru.height, maju)!,
    );
  }

  /// [f] ≤ 1: di antara [awal] dan [penuh]; di atasnya pantulan sejauh porsi
  /// [pantul] dari [penuh], paling banyak [ruang] px.
  static double _tumbuh(
    double f,
    double awal,
    double penuh, {
    required double pantul,
    required double ruang,
  }) {
    if (f <= 1) return lerpDouble(awal, penuh, f)!;
    final lebih = math.max(0.0, math.min(penuh * pantul, ruang));
    return penuh + (f - 1) / pantul * lebih;
  }

  Size _ukuranDari(Size penuh, BoxConstraints luar) => luar.constrain(
    Size(
      math.max(
        0,
        math.min(
          _atur.batas,
          _tumbuh(
            _atur.lebar,
            _atur.asal.width,
            penuh.width,
            pantul: TahapPesan.pantulLebar,
            ruang: _atur.batas - penuh.width,
          ),
        ),
      ),
      math.max(
        0,
        _tumbuh(
          _atur.tinggi,
          _atur.asal.height,
          penuh.height,
          pantul: TahapPesan.pantulTinggi,
          ruang: double.infinity,
        ),
      ),
    ),
  );

  BoxConstraints _batasAnak(BoxConstraints luar) =>
      BoxConstraints(maxWidth: _atur.maks, maxHeight: luar.maxHeight);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final anak = child;
    if (anak == null) return constraints.smallest;
    return _ukuranDari(
      _penuh(anak.getDryLayout(_batasAnak(constraints))),
      constraints,
    );
  }

  @override
  void performLayout() {
    final anak = child;
    if (anak == null) {
      size = constraints.smallest;
      return;
    }
    anak.layout(_batasAnak(constraints), parentUsesSize: true);
    final penuh = _penuh(anak.size);
    _atur.gerak
      ..isi = anak.size
      ..bingkai = Size(math.min(penuh.width, _atur.maks), penuh.height);
    size = _ukuranDari(penuh, constraints);
    (anak.parentData! as BoxParentData).offset = Offset(
      0,
      (size.height - anak.size.height) / 2,
    );
  }
}
