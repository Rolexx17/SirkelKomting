import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show VelocityTracker, kTouchSlop;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ChildLayoutHelper,
        ChildLayouter,
        ClipRectLayer,
        LayerHandle;

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import 'bingkai_maskot.dart';
import 'gerak_pesan.dart';
import 'kartu_maskot.dart';
import 'maskot_sirkel.dart';
import 'momen_sukses.dart' show PelukisCentang;

// ---- Isi pesan ----

/// 9-C21: isi satu pesan: teks di tengah kapsul, ikon di ujung kanannya, dan
/// (hanya kabar) isi kartu yang terbuka saat ditarik.
@immutable
class IsiPesan {
  const IsiPesan({
    required this.teks,
    required this.ikon,
    this.duaBaris = false,
    this.kartu,
  });

  final Widget teks;

  /// Sebuah [IkonPesan].
  final Widget ikon;
  final bool duaBaris;
  final Widget? kartu;
}

/// 9-C16: [TahapPesan] & kemajuan pergantian isi untuk yang berada di dalam pesan.
class LingkupPesan extends InheritedWidget {
  const LingkupPesan({
    super.key,
    required this.tahap,
    required this.ganti,
    this.lama = false,
    required super.child,
  });

  final TahapPesan tahap;
  final double ganti;

  /// true = isi sebelumnya, yang sedang pergi.
  final bool lama;

  static LingkupPesan? _di(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupPesan>();

  /// Isi lama habis pada porsi ini; isi baru mulai muncul setelah [_mulaiBaru].
  static const habisLama = 0.32;
  static const _mulaiBaru = 0.3;
  static const _jedaBaru = 0.08;
  static const _lamaBaru = 0.42;

  /// Ikon lama mengecil sampai porsi ini, lalu yang baru membal.
  static const gantiIkon = 0.35;
  static const _membalIkon = KurvaMembal(0.15);

  static const _geserMasuk = 10.0;
  static const _geserGanti = 14.0;

  static double _porsi(double t, double awal, double lama) =>
      ((t - awal) / lama).clamp(0.0, 1.0);

  /// Kepekatan & letak baris ke-[urutan]: datang dari kiri saat kapsulnya
  /// membuka; saat berganti, yang lama naik & hilang dan yang baru naik dari
  /// bawah.
  static (double, Offset) baris(BuildContext context, int urutan) {
    final lingkup = _di(context);
    if (lingkup == null) return (1, Offset.zero);
    final hadir = lingkup.tahap.baris(urutan);
    final g = lingkup.ganti;
    final masuk = Offset(-_geserMasuk * (1 - hadir), 0);
    if (lingkup.lama) {
      final pergi = AppMotion.kurva.transform(_porsi(g, 0, habisLama));
      return (hadir * (1 - pergi), masuk.translate(0, -_geserGanti * pergi));
    }
    if (g >= 1) return (hadir, masuk);
    final datang = AppMotion.kurva.transform(
      _porsi(g, _mulaiBaru + _jedaBaru * urutan, _lamaBaru),
    );
    return (hadir * datang, masuk.translate(0, _geserGanti * (1 - datang)));
  }

  /// Skala ikon, dan seberapa jauh gambarnya tergores.
  static (double, double) ikon(BuildContext context) {
    final lingkup = _di(context);
    if (lingkup == null) return (1, 1);
    final LingkupPesan(:tahap, ganti: g) = lingkup;
    final skala = g >= 1
        ? 1.0
        : g < gantiIkon
        ? 1 - g / gantiIkon
        : _membalIkon.transform(_porsi(g, gantiIkon, 1 - gantiIkon));
    return (
      math.max(0.0, tahap.ikon * skala),
      tahap.gores * (g >= 1 || lingkup.lama ? 1 : _porsi(g, 0.4, 0.5)),
    );
  }

  @override
  bool updateShouldNotify(LingkupPesan lama) =>
      !identical(lama.tahap, tahap) ||
      lama.ganti != ganti ||
      lama.lama != this.lama;
}

/// 9-C16: satu baris teks pesan yang datang & pergi pada gilirannya.
class BarisPesan extends StatelessWidget {
  const BarisPesan({super.key, required this.urutan, required this.child});

  final int urutan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (kuat, geser) = LingkupPesan.baris(context, urutan);
    return Opacity(
      opacity: kuat.clamp(0.0, 1.0),
      child: Transform.translate(offset: geser, child: child),
    );
  }
}

/// 9-C21: teks pesan: [inti] tebal, lalu [tentang] bila ada. Tentangnya sedikit
/// lebih besar dari keterangan biasa, karena harus terbaca dalam sekali lirik;
/// inti yang lebih besar dari ini tidak lagi utuh di 360 px skala 1,3 (9-E13).
class TeksPesan extends StatelessWidget {
  const TeksPesan({
    super.key,
    required this.inti,
    this.tentang = '',
    this.maksBaris = 1,
  });

  final String inti;
  final String tentang;

  /// 1 = [inti] tidak pernah terpotong: ia mengecil bila huruf sistem sangat
  /// besar.
  final int maksBaris;

  static const _ukuranTentang = 13.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // 9-J13: kedua baris onSurface, dibedakan lewat ketebalan hurufnya.
    final warna = Theme.of(context).colorScheme.onSurface;
    final baris = Text(
      inti,
      maxLines: maksBaris,
      overflow: maksBaris == 1 ? null : TextOverflow.ellipsis,
      style: text.labelLarge?.copyWith(
        color: warna,
        fontWeight: FontWeight.w800,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BarisPesan(
          urutan: 0,
          child: maksBaris == 1
              ? FittedBox(fit: BoxFit.scaleDown, child: baris)
              : baris,
        ),
        if (tentang.isNotEmpty)
          BarisPesan(
            urutan: 1,
            child: Text(
              tentang,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                color: warna,
                fontSize: _ukuranTentang,
                height: 18 / _ukuranTentang,
              ),
            ),
          ),
      ],
    );
  }
}

/// 9-C21: ikon di ujung kanan kapsul: lingkaran primary yang membal masuk, lalu
/// gambarnya tergores. [ikon] null = centang (konfirmasi berhasil).
class IkonPesan extends StatelessWidget {
  const IkonPesan({super.key, this.ikon});

  final IconData? ikon;

  static const _ukuranGambar = 17.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (skala, gores) = LingkupPesan.ikon(context);
    final gambar = ikon;
    return ExcludeSemantics(
      child: Transform.scale(
        scale: skala,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: LetakPesan.ikon,
            child: gambar == null
                ? CustomPaint(
                    painter: _PelukisCentangPesan(gores, scheme.onPrimary),
                  )
                : Center(
                    child: ClipRect(
                      clipper: _Goresan(gores),
                      child: Icon(
                        gambar,
                        size: _ukuranGambar,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Centang yang sama dengan momen sukses lainnya, mengikuti waktu pesannya.
class _PelukisCentangPesan extends CustomPainter {
  const _PelukisCentangPesan(this.gores, this.warna);

  final double gores;
  final Color warna;

  @override
  void paint(Canvas canvas, Size size) =>
      PelukisCentang.gariskan(canvas, size.shortestSide, gores, warna);

  @override
  bool shouldRepaint(_PelukisCentangPesan lama) =>
      lama.gores != gores || lama.warna != warna;
}

/// Gambar yang terlihat dari kiri sejauh [maju].
class _Goresan extends CustomClipper<Rect> {
  const _Goresan(this.maju);

  final double maju;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * maju.clamp(0.0, 1.0), size.height);

  @override
  bool shouldReclip(_Goresan lama) => lama.maju != maju;
}

// ---- Lapisan pesan ----

/// 9-C16: pesan & maskotnya di atas halaman. [pesan] (berisi [KapsulPesan]) tumbuh
/// di belakang maskot yang melompat dari [GerakPesan.asal] ke tengah atas, lalu
/// memekar. Selain di kapsulnya, sentuhan diteruskan ke halaman.
///
/// 9-C21: maskotnya di DALAM kapsul dan mengikuti tepi kirinya; cincinnya menjadi
/// bingkai kapsul itu (9-R19).
class SusunanMaskot extends StatelessWidget {
  const SusunanMaskot({
    super.key,
    required this.gerak,
    required this.aman,
    required this.pesan,
    required this.raut,
    this.efek,
    this.kunciMaskot,
  });

  final GerakPesan gerak;
  final EdgeInsets aman;
  final Widget pesan;

  /// Raut maskot untuk pesan ini; null = tanpa maskot & tanpa bingkainya.
  final RautMaskot? raut;

  /// 9-R16: tanda di sekitar kepalanya, sekali setelah ia sampai.
  final EfekMaskot? efek;
  final Key? kunciMaskot;

  @override
  Widget build(BuildContext context) {
    final raut = this.raut;
    final lebarLayar = MediaQuery.sizeOf(context).width;
    return AnimatedBuilder(
      animation: gerak.tekan,
      // Kapsul, bingkai, dan maskotnya membesar bersama saat ditekan.
      builder: (context, isi) => Transform.scale(
        scale: gerak.skala,
        alignment: Alignment.topLeft,
        origin: Offset(
          LetakPesan.tengahX(lebarLayar, aman),
          aman.top + gerak.jarakAtas,
        ),
        child: isi,
      ),
      child: CustomMultiChildLayout(
        delegate: _TataPesan(gerak, aman),
        children: [
          LayoutId(id: _Bagian.pesan, child: pesan),
          if (raut != null) ...[
            LayoutId(
              id: _Bagian.maskot,
              // Sentuhan menembus ke kapsulnya, yang juga dibacakan.
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: gerak.semua,
                    builder: (context, _) {
                      final tahap = gerak.tahap;
                      return Transform(
                        transform: _bentukMaskot(tahap),
                        child: MaskotSirkel(
                          key: kunciMaskot,
                          raut: gerak.rautUntuk(raut),
                          rautAwal: RautMaskot.diam,
                          efek: gerak.sudahSampai ? efek : null,
                          lirik: gerak.lirik,
                          lepas: tahap.bingkai.clamp(0.0, 1.0),
                          gulir: gerak.putar,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            // Di atas maskotnya: selagi cincinnya terlepas atau kembali, alas maskot
            // yang memudar tidak menutupi bingkainya.
            LayoutId(
              id: _Bagian.bingkai,
              child: BingkaiMaskot(gerak: gerak),
            ),
          ],
        ],
      ),
    );
  }

  /// Ukuran, pipihan, dan regangan maskot pada satu saat. Badannya selalu disusun
  /// sebesar [LetakPesan.maskot]; yang berubah hanya transformnya.
  Matrix4 _bentukMaskot(TahapPesan tahap) {
    const tengah = LetakPesan.maskot / 2;
    final sisi = gerak.sisiMaskot(tahap);
    final skala = sisi / LetakPesan.maskot;
    // Searah lompatannya: dari rumah ke tengah atas.
    final arah =
        Offset(
          LetakPesan.tengahX(gerak.lebarLayar, aman),
          aman.top + gerak.jarakAtas + gerak.penuh.height / 2,
        ) -
        gerak.asal.center;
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

enum _Bagian { pesan, bingkai, maskot }

class _TataPesan extends MultiChildLayoutDelegate {
  _TataPesan(this.gerak, this.aman) : super(relayout: gerak.semua);

  final GerakPesan gerak;
  final EdgeInsets aman;

  @override
  void performLayout(Size size) {
    gerak.lebarLayar = size.width;
    final atas = aman.top + gerak.jarakAtas;
    final kapsul = layoutChild(
      _Bagian.pesan,
      BoxConstraints(
        maxWidth: size.width,
        maxHeight: math.max(0, size.height - atas - LetakPesan.jarakAtas),
      ),
    );
    // Terisi setelah kapsulnya disusun.
    final baris = gerak.tinggiBaris;
    final tarik = gerak.tarik.value;
    final turun = math.max(0.0, tarik) * porsiTurun;
    final tengahX = LetakPesan.tengahX(size.width, aman);
    final tahap = gerak.tahap;
    final lebarPenuh = gerak.kartuTerbuka
        ? LetakPesan.lebarUntuk(size, aman)
        : gerak.penuh.width;
    gerak.kotakPenuh = Rect.fromLTWH(
      tengahX - lebarPenuh / 2,
      atas,
      lebarPenuh,
      gerak.penuh.height,
    );

    // Tengah & tepi atas kapsulnya, dan jarak maskot dari tepi kirinya.
    final (tengah, puncak, wajah) = gerak.kapsul == null
        ? _melompat(tahap, Offset(tengahX, atas), kapsul.width, baris)
        : _dariKapsul(gerak.kapsul!, tahap, Offset(tengahX, atas));
    final tengahKini = gerak.sambung(UkurPesan.tengah, tengah);
    final atasKini = gerak.sambung(UkurPesan.atas, puncak);
    final wajahKini = gerak.sambung(UkurPesan.maskot, wajah);

    // Digeser ke samping tidak pernah sampai keluar layar.
    final sisa = math.max(
      0.0,
      (LetakPesan.batasPantul(size, aman) / gerak.skala - kapsul.width) / 2,
    );
    final letak = Offset(
      tengahKini - kapsul.width / 2 + gerak.samping.value.clamp(-sisa, sisa),
      atasKini + math.min(0.0, tarik),
    );
    positionChild(_Bagian.pesan, letak);
    final maskot =
        letak +
        Offset(wajahKini, math.min(baris, gerak.penuh.height) / 2 + turun);
    gerak.bentuk.value = BentukPesan(
      kapsul: letak & kapsul,
      maskot: maskot,
      sisi: gerak.sisiMaskot(tahap),
    );

    if (!hasChild(_Bagian.maskot)) return;
    layoutChild(_Bagian.bingkai, BoxConstraints.tight(size));
    positionChild(_Bagian.bingkai, Offset.zero);
    layoutChild(
      _Bagian.maskot,
      BoxConstraints.tight(const Size.square(LetakPesan.maskot)),
    );
    positionChild(
      _Bagian.maskot,
      maskot.translate(-LetakPesan.maskot / 2, -LetakPesan.maskot / 2),
    );
  }

  /// Dari rumah biasa: lompatannya melengkung, naik dulu baru menyamping. [penuh]
  /// = tengah tepi atas pesan yang terbuka.
  (double, double, double) _melompat(
    TahapPesan tahap,
    Offset penuh,
    double lebar,
    double baris,
  ) {
    final asal = gerak.asal.center;
    final duduk = penuh.translate(0, gerak.penuh.height / 2);
    final puncak = Offset(lerpDouble(asal.dx, duduk.dx, 0.25)!, duduk.dy);
    final pusat = Offset.lerp(
      Offset.lerp(asal, puncak, tahap.pindah),
      Offset.lerp(puncak, duduk, tahap.pindah),
      tahap.pindah,
    )!;
    return (
      pusat.dx,
      pusat.dy - baris / 2,
      LetakPesan.pusatMaskot(lebar, baris),
    );
  }

  /// 9-J24: dari kapsul judul: kapsulnya tetap di tempatnya, dan maskotnya hanya
  /// bergeser di dalamnya.
  (double, double, double) _dariKapsul(
    AsalKapsul asal,
    TahapPesan tahap,
    Offset penuh,
  ) => (
    lerpDouble(asal.kotak.center.dx, penuh.dx, tahap.pindah)!,
    lerpDouble(asal.kotak.top, penuh.dy, tahap.pindah)! +
        TahapPesan.turunMampat * tahap.mampat,
    lerpDouble(
      asal.maskot.center.dx,
      LetakPesan.tepiKiri + LetakPesan.maskot / 2,
      tahap.pindah,
    )!,
  );

  /// Baris atasnya ikut turun sejauh porsi ini dari tarikannya.
  static const porsiTurun = 0.12;

  @override
  bool shouldRelayout(_TataPesan lama) =>
      lama.gerak != gerak || lama.aman != aman;
}

// ---- Kapsul ----

/// 9-C16: kapsul kaca pesan maskot. Tumbuh dari lingkaran di belakang maskot
/// sampai sebesar isinya. Berganti isi ([isiLama] → [isi]): kapsulnya mengecil
/// sedikit lalu memekar ke ukuran barunya, tidak menutup dulu.
///
/// 9-C21: bahannya kaca buram yang sama di setiap frame ([KerangkaPesan]), bukan
/// kaca cair yang baru menyala setelah diam. Ditarik ke bawah ia menjadi kartu
/// ([IsiPesan.kartu]).
///
/// Yang dianimasikan bentuknya, bukan skala teksnya, jadi teks tidak pernah
/// gepeng. Kacanya hadir lewat kekuatannya, bukan opasitas (9-R11).
class KapsulPesan extends StatelessWidget {
  const KapsulPesan({
    super.key,
    required this.gerak,
    required this.aman,
    this.bermaskot = true,
    this.isiLama,
    required this.isi,
  });

  final GerakPesan gerak;
  final EdgeInsets aman;

  /// false = tanpa tempat maskot di kirinya, dan tepinya garis cahaya biasa.
  final bool bermaskot;

  /// Isi sebelumnya, yang menghilang di awal [GerakPesan.ganti].
  final IsiPesan? isiLama;
  final IsiPesan isi;

  @override
  Widget build(BuildContext context) {
    final layar = MediaQuery.sizeOf(context);
    final maks = LetakPesan.lebarUntuk(layar, aman);
    final batas = LetakPesan.batasPantul(layar, aman);
    return AnimatedBuilder(
      animation: gerak.semua,
      builder: (context, _) {
        final tahap = gerak.tahap;
        final ganti = gerak.ganti.value;
        final lama = ganti < 1 ? isiLama : null;
        final kartu = isi.kartu;
        final mekar = math.max(0.0, gerak.kartu.value);
        final asal = gerak.kapsul;
        final berjudul = tahap.judul > 0 ? gerak.berjudul : null;
        Widget lingkup(Widget child, {bool pergi = false}) => LingkupPesan(
          tahap: tahap,
          ganti: lama == null ? 1 : ganti,
          lama: pergi,
          child: child,
        );
        return KerangkaPesan(
          kekuatan: tahap.hadir,
          bahan: tahap.bahan,
          garisTepi: !bermaskot || tahap.bingkai <= 0,
          child: _TataKapsul(
            gerak: gerak,
            atur: (
              lebar: tahap.lebar,
              kaca: tahap.kaca,
              tegang: tahap.tegang,
              mampat: tahap.mampat,
              sambung: gerak.sisaSambung,
              dasar: asal?.kotak.size,
              berjudul: berjudul?.kotak.size ?? Size.zero,
              sisi: bermaskot ? gerak.sisiMaskot(tahap) : 0,
              ganti: lama == null ? 1 : ganti,
              tarik: math.max(0, gerak.tarik.value),
              mekar: mekar,
              kiri: LetakPesan.awalTeks(bermaskot: bermaskot),
              maks: maks,
              batas: batas / gerak.skala,
              tinggiMin: isi.duaBaris
                  ? LetakPesan.tinggiDuaBaris
                  : LetakPesan.tinggiSatuBaris,
            ),
            teks: lingkup(isi.teks),
            teksLama: lama != null && ganti < LingkupPesan.habisLama
                ? ExcludeSemantics(child: lingkup(lama.teks, pergi: true))
                : null,
            ikon: lama != null && ganti < LingkupPesan.gantiIkon
                ? lingkup(lama.ikon, pergi: true)
                : lingkup(isi.ikon),
            // Judulnya tetap dibacakan dari halamannya.
            judul: berjudul == null
                ? null
                : IgnorePointer(
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: tahap.judul.clamp(0.0, 1.0),
                        child: berjudul.judul,
                      ),
                    ),
                  ),
            // Baru dibangun saat dibuka, jadi tidak dibacakan & tidak bisa
            // diketuk sebelumnya.
            kartu: kartu != null && (gerak.kartuTerbuka || mekar > 0)
                ? IgnorePointer(
                    ignoring: !gerak.kartuTerbuka,
                    child: Opacity(
                      opacity: ((mekar - 0.35) / 0.5).clamp(0.0, 1.0),
                      child: kartu,
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }
}

enum _Slot { judul, teks, teksLama, ikon, kartu }

/// Yang menentukan ukuran kapsul pada satu saat.
///
/// [dasar] = ukuran kapsul judul tempatnya tumbuh (9-J24); null = dari lingkaran
/// di belakang maskotnya, sebesar [sisi]. [berjudul] = ukuran kapsul yang
/// judulnya digambar. [sambung] = [GerakPesan.sisaSambung], agar disusun ulang
/// selama bentuknya masih disambung.
typedef _Atur = ({
  double lebar,
  double kaca,
  double tegang,
  double mampat,
  double sambung,
  Size? dasar,
  Size berjudul,
  double sisi,
  double ganti,
  double tarik,
  double mekar,
  double kiri,
  double maks,
  double batas,
  double tinggiMin,
});

/// Menyusun isi kapsul: setiap child disusun tepat sekali pada ukuran penuhnya,
/// lalu kapsulnya mengambil ukuran di antara lingkaran, kapsul, dan kartunya.
class _TataKapsul
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _TataKapsul({
    required this.gerak,
    required this.atur,
    required this.teks,
    required this.teksLama,
    required this.ikon,
    required this.judul,
    required this.kartu,
  });

  /// Tempat mencatat ukuran penuhnya.
  final GerakPesan gerak;
  final _Atur atur;
  final Widget teks;
  final Widget? teksLama;
  final Widget ikon;
  final Widget? judul;
  final Widget? kartu;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.teks => teks,
    _Slot.teksLama => teksLama,
    _Slot.ikon => ikon,
    _Slot.judul => judul,
    _Slot.kartu => kartu,
  };

  @override
  _RenderTataKapsul createRenderObject(BuildContext context) =>
      _RenderTataKapsul(gerak, atur);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTataKapsul renderObject,
  ) => renderObject
    ..gerak = gerak
    ..atur = atur;
}

class _RenderTataKapsul extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderTataKapsul(this.gerak, this._atur);

  GerakPesan gerak;

  _Atur _atur;
  set atur(_Atur baru) {
    if (baru == _atur) return;
    _atur = baru;
    markNeedsLayout();
  }

  static const _pantulGanti = KurvaMembal(TahapPesan.pantul);

  /// Selagi berganti isi, kapsulnya mengecil dulu sejauh ini.
  static const _kecilGanti = 0.05;
  static const _lamaKecil = 0.42;

  /// Lebarnya menyusut sejauh porsi ini dari tarikannya ke bawah.
  static const _susutTarik = 0.12;

  /// Isi kartu naik sejauh ini selama kartunya mekar.
  static const _naikKartu = 12.0;

  /// Ukuran kapsul, ukuran penuhnya, dan tinggi baris atasnya saat ini.
  (Size, Size, double) _hitung(BoxConstraints luar, ChildLayouter susun) {
    final a = _atur;
    Size ukur(_Slot slot, BoxConstraints batas) {
      final anak = childForSlot(slot);
      return anak == null ? Size.zero : susun(anak, batas);
    }

    final batasTeks = BoxConstraints(
      maxWidth: math.max(0, a.maks - a.kiri - LetakPesan.akhirTeks),
    );
    final teks = ukur(_Slot.teks, batasTeks);
    ukur(_Slot.teksLama, batasTeks);
    ukur(
      _Slot.ikon,
      const BoxConstraints.tightFor(
        width: LetakPesan.ikon,
        height: LetakPesan.ikon,
      ),
    );
    ukur(_Slot.judul, BoxConstraints.tight(a.berjudul));

    var penuh = Size(
      math.min(a.maks, a.kiri + teks.width + LetakPesan.akhirTeks),
      math.max(a.tinggiMin, teks.height + LetakPesan.ruangTeks * 2),
    );
    final lama = gerak.isiLama;
    if (a.ganti < 1 && !lama.isEmpty) {
      final kecil = math.sin(math.pi * math.min(1, a.ganti / _lamaKecil));
      penuh = Size(
        lerpDouble(lama.width, penuh.width, _pantulGanti.transform(a.ganti))! *
            (1 - _kecilGanti * kecil),
        lerpDouble(
          lama.height,
          penuh.height,
          Curves.easeInOutCubic.transform(a.ganti),
        )!,
      );
    }

    // Kapsul judulnya, atau lingkaran di belakang maskot → kapsul.
    final dasar = a.dasar;
    final tegak = lerpDouble(dasar?.height ?? a.sisi, penuh.height, a.kaca)!;
    final baris = gerak.sambung(UkurPesan.tinggi, tegak * (1 + a.tegang));
    var lebar = gerak.sambung(
      UkurPesan.lebar,
      lerpDouble(dasar?.width ?? tegak, penuh.width, a.lebar)! -
          TahapPesan.sempitMampat * a.mampat,
    );
    var tinggi = baris;
    // Kapsul → kartu.
    if (childForSlot(_Slot.kartu) != null) {
      final atas = penuh.height + KartuMaskot.jarakAtas;
      final isi = ukur(
        _Slot.kartu,
        BoxConstraints(
          minWidth: math.max(0, a.maks - KartuMaskot.tepi * 2),
          maxWidth: math.max(0, a.maks - KartuMaskot.tepi * 2),
          maxHeight: math.max(0, luar.maxHeight - atas - KartuMaskot.tepi),
        ),
      );
      lebar = lerpDouble(lebar, a.maks, a.mekar)!;
      tinggi = lerpDouble(
        tinggi,
        atas + isi.height + KartuMaskot.tepi,
        a.mekar,
      )!;
    }
    // Melar seperti karet.
    lebar -= a.tarik * _susutTarik;
    tinggi += a.tarik;
    return (
      luar.constrain(
        Size(math.max(0, math.min(lebar, a.batas)), math.max(0, tinggi)),
      ),
      penuh,
      baris,
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _hitung(constraints, ChildLayoutHelper.dryLayoutChild).$1;

  @override
  void performLayout() {
    final (ukuran, penuh, baris) = _hitung(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    size = ukuran;
    gerak
      ..penuh = penuh
      ..tinggiBaris = baris;
    final tengah =
        math.min(baris, penuh.height) / 2 + _atur.tarik * _TataPesan.porsiTurun;
    void letakkan(_Slot slot, Offset Function(Size) letak) {
      final anak = childForSlot(slot);
      if (anak == null) return;
      (anak.parentData! as BoxParentData).offset = letak(anak.size);
    }

    letakkan(_Slot.judul, (s) => Offset(0, tengah - s.height / 2));
    Offset diTeks(Size s) => Offset(_atur.kiri, tengah - s.height / 2);
    letakkan(_Slot.teks, diTeks);
    letakkan(_Slot.teksLama, diTeks);
    letakkan(
      _Slot.ikon,
      (s) => Offset(
        size.width - LetakPesan.tepiKanan - s.width,
        tengah - s.height / 2,
      ),
    );
    letakkan(
      _Slot.kartu,
      (_) => Offset(
        (size.width - (_atur.maks - KartuMaskot.tepi * 2)) / 2,
        penuh.height +
            KartuMaskot.jarakAtas +
            _naikKartu * (1 - math.min(1, _atur.mekar)),
      ),
    );
  }

  /// Teksnya hanya terlihat sampai tepat sebelum ikonnya, juga selagi kapsulnya
  /// masih sempit. Saat ditarik penuh kapsulnya menyusut 8,4 px, jadi teksnya
  /// masih utuh.
  static const _sebelumIkon = LetakPesan.ikon + LetakPesan.tepiKanan + 2;
  Rect get _areaTeks =>
      Rect.fromLTRB(0, 0, math.max(0, size.width - _sebelumIkon), size.height);

  final _potongan = LayerHandle<ClipRectLayer>();

  void _lukis(PaintingContext context, Offset offset, _Slot slot) {
    final anak = childForSlot(slot);
    if (anak == null) return;
    context.paintChild(
      anak,
      offset + (anak.parentData! as BoxParentData).offset,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _potongan.layer = context.pushClipRect(
      needsCompositing,
      offset,
      _areaTeks,
      (context, offset) {
        _lukis(context, offset, _Slot.teksLama);
        _lukis(context, offset, _Slot.teks);
      },
      oldLayer: _potongan.layer,
    );
    _lukis(context, offset, _Slot.judul);
    _lukis(context, offset, _Slot.ikon);
    _lukis(context, offset, _Slot.kartu);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      identical(child, childForSlot(_Slot.teks)) ||
          identical(child, childForSlot(_Slot.teksLama))
      ? _areaTeks
      : null;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final slot in const [_Slot.kartu, _Slot.ikon, _Slot.teks]) {
      final anak = childForSlot(slot);
      if (anak == null) continue;
      final kena = result.addWithPaintOffset(
        offset: (anak.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (hasil, letak) => anak.hitTest(hasil, position: letak),
      );
      if (kena) return true;
    }
    return false;
  }

  @override
  void dispose() {
    _potongan.layer = null;
    super.dispose();
  }
}

// ---- Sentuhan ----

/// 9-C21: kapsul yang terasa di jari, seperti Dynamic Island: membesar saat
/// ditekan, ikut sedikit ke samping, melar ke bawah, dan pulang bila digeser atau
/// dilempar ke atas. Ketukannya tetap milik [child].
///
/// Memakai Listener, jadi jawabannya terlihat sejak jari menempel, bukan setelah
/// gesturnya dikenali.
class SentuhPesan extends StatefulWidget {
  const SentuhPesan({
    super.key,
    required this.gerak,
    required this.saatDitekan,
    required this.saatDilepas,
    required this.saatDitutup,
    this.saatDitarik,
    this.bermaskot = true,
    required this.child,
  });

  final GerakPesan gerak;
  final VoidCallback saatDitekan;
  final VoidCallback saatDilepas;

  /// Digeser atau dilempar ke atas.
  final VoidCallback saatDitutup;

  /// Ditarik melewati [LetakPesan.ambangKartu]; null = pesannya tidak punya
  /// kartu.
  final VoidCallback? saatDitarik;

  /// false = tidak ada wajah yang bisa diketuk.
  final bool bermaskot;
  final Widget child;

  @override
  State<SentuhPesan> createState() => _SentuhPesanState();
}

class _SentuhPesanState extends State<SentuhPesan> {
  /// Hanya jari pertama yang diikuti.
  int? _jari;
  VelocityTracker? _laju;

  /// 9-R16: ketukan beruntun di wajah maskotnya, dan waktu yang terakhir.
  int _ketukan = 0;
  Duration _terakhir = Duration.zero;
  static const _ketukanGeli = 3;

  /// Hanya menghitung: ketukannya tetap milik [SentuhPesan.child].
  void _hitungKetukan(PointerUpEvent e) {
    final gerak = widget.gerak;
    if (!widget.bermaskot ||
        !gerak.diWajah(e.position) ||
        gerak.geserJari > kTouchSlop) {
      _ketukan = 0;
      return;
    }
    final beruntun = e.timeStamp - _terakhir <= AppMotion.ketukBeruntun;
    _ketukan = beruntun ? _ketukan + 1 : 1;
    _terakhir = e.timeStamp;
    if (_ketukan < _ketukanGeli) return;
    _ketukan = 0;
    AppHaptik.ringan();
    gerak.gelikan();
  }

  void _turun(PointerDownEvent e) {
    if (_jari != null || widget.gerak.menutup) return;
    _jari = e.pointer;
    _laju = VelocityTracker.withKind(e.kind)
      ..addPosition(e.timeStamp, e.position);
    widget.gerak.sentuh(e.position);
    widget.saatDitekan();
  }

  void _geser(PointerMoveEvent e) {
    if (e.pointer != _jari) return;
    _laju?.addPosition(e.timeStamp, e.position);
    final gerak = widget.gerak..seret(e.position);
    final tarik = widget.saatDitarik;
    if (tarik == null ||
        gerak.menutup ||
        gerak.kartuTerbuka ||
        gerak.turunJari <= LetakPesan.ambangKartu) {
      return;
    }
    // Setelah menjadi kartu, sisa tarikannya tidak diikuti lagi.
    tarik();
    _selesai();
  }

  void _naik(PointerUpEvent e) {
    if (e.pointer != _jari) return;
    final gerak = widget.gerak;
    _hitungKetukan(e);
    final laju = _laju?.getVelocity().pixelsPerSecond.dy ?? 0;
    final tutup =
        gerak.tarik.value < -LetakPesan.ambangTutup ||
        (laju < -LetakPesan.lemparan && gerak.turunJari < 0);
    _selesai();
    if (tutup && !gerak.menutup) widget.saatDitutup();
  }

  void _batal(PointerCancelEvent e) {
    if (e.pointer == _jari) _selesai();
  }

  void _selesai() {
    _jari = null;
    _laju = null;
    widget.gerak.lepas();
    widget.saatDilepas();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: _turun,
    onPointerMove: _geser,
    onPointerUp: _naik,
    onPointerCancel: _batal,
    child: widget.child,
  );
}
