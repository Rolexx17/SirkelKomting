import 'dart:ui' as ui show Gradient, ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../state/pengaturan_provider.dart';

/// 9-J8: ketebalan bahan kaca.
/// - [tipis]: tombol, chip, dan baris saringan; isi di baliknya lebih terlihat.
/// - [tebal]: bar navigasi, bar judul, dan bar aksi.
/// - [lembar]: sheet, dialog, dan menu; paling pekat karena berisi teks panjang
///   dan tombol berwarna primary/error.
enum VarianKaca { tipis, tebal, lembar }

/// 9-J8: pengaturan "Kurangi transparansi" (seperti di iOS).
extension TransparansiContext on BuildContext {
  /// true = semua kaca menjadi bahan solid. Dipanggil di dalam build; bernilai
  /// false bila PengaturanProvider tidak terpasang (cuplikan widget di test).
  bool get kurangiTransparansi {
    final konteks = this;
    // P10: context.select — kaca hanya dibangun ulang saat pengaturan ini
    // berubah.
    return konteks.select<PengaturanProvider?, bool>(
      (p) => p?.kurangiTransparansi ?? false,
    );
  }
}

/// 9-J6: bahan kaca buram: isi di belakang [child] terlihat samar di bawah
/// lapisan warna permukaan. Satu-satunya tempat BackdropFilter di aplikasi.
///
/// 9-J8 (v2, "Liquid Glass"): empat lapisan, dari bawah ke atas:
/// 1. blur isi di belakangnya + lapisan warna tembus pandang ([VarianKaca]);
/// 2. [child];
/// 3. tepi cahaya: garis tipis terang di tepi atas/kiri dan redup di bawah,
///    sehingga kaca terasa punya ketebalan ([TepiCahaya]);
/// 4. sorot sentuh (opsional): cahaya lembut di titik jari, sekali.
///
/// Dasar: Apple HIG — kedalaman lewat bahan tembus pandang: pengguna tahu
/// masih ada isi di balik bar, tanpa bayangan. Warna di balik kaca selalu isi
/// nyata (kartu, sampul, avatar), bukan gradasi hias.
///
/// [aktif] false = latar solid tanpa blur dan tanpa garis (bar judul sebelum
/// halaman digulir). [child] selalu berada di tempat yang sama di pohon widget
/// saat [aktif] atau "Kurangi transparansi" berganti, sehingga state dan
/// GlobalKey di dalamnya aman (pelajaran 9.1b).
///
/// Kinerja: memakai `BackdropFilter.grouped`, jadi kaca-kaca di bawah satu
/// [GrupKaca] (MainShell, Detail, Pembaca) berbagi satu kali pemburaman. Kaca yang
/// tidak punya apa pun untuk diburamkan memakai [buram] false.
class KacaBuram extends StatelessWidget {
  /// Bar selebar layar (persegi, tanpa tepi cahaya; tepinya garis rambut).
  const KacaBuram({
    super.key,
    this.child,
    this.aktif = true,
    this.varian = VarianKaca.tebal,
    this.warna,
    this.warnaDiam,
    this.garisAtas = false,
    this.garisBawah = false,
  }) : bentuk = null,
       alfa = null,
       buram = true,
       sorotSentuh = false;

  /// Kaca tipis: tombol, chip, dan panel kecil di atas gambar.
  const KacaBuram.tipis({
    super.key,
    this.child,
    this.warna,
    this.alfa,
    ShapeBorder this.bentuk = const StadiumBorder(),
    this.buram = true,
    this.sorotSentuh = false,
  }) : varian = VarianKaca.tipis,
       aktif = true,
       warnaDiam = null,
       garisAtas = false,
       garisBawah = false;

  /// Kaca tebal yang mengambang: kapsul navigasi, kartu form, kartu tur.
  const KacaBuram.tebal({
    super.key,
    this.child,
    this.warna,
    this.alfa,
    ShapeBorder this.bentuk = bentukLembar,
    this.varian = VarianKaca.tebal,
    this.buram = true,
    this.sorotSentuh = false,
  }) : aktif = true,
       warnaDiam = null,
       garisAtas = false,
       garisBawah = false;

  /// 9-R9: memburamkan seluruh area tanpa warna: latar di belakang dialog kaca.
  /// Hanya dipasang bila transparansi tidak dikurangi.
  const KacaBuram.latar({super.key})
    : child = null,
      aktif = true,
      varian = VarianKaca.lembar,
      warna = null,
      warnaDiam = null,
      bentuk = null,
      alfa = 0,
      buram = true,
      sorotSentuh = false,
      garisAtas = false,
      garisBawah = false;

  final Widget? child;
  final bool aktif;
  final VarianKaca varian;

  /// Warna dasar kaca (dari colorScheme); null = surface.
  final Color? warna;

  /// Latar saat [aktif] false; null = [warna] solid.
  final Color? warnaDiam;

  /// Bentuk kaca yang mengambang; null = persegi penuh (bar).
  final ShapeBorder? bentuk;

  /// Kepekatan khusus, misalnya kaca bertint primary; null = dari [varian].
  final double? alfa;

  /// false = tanpa blur, untuk kaca di atas latar polos atau di atas gambar
  /// yang sudah diburamkan (LatarBuram): hasilnya sama, tanpa biaya blur.
  final bool buram;

  /// true = cahaya lembut muncul di titik jari saat ditekan.
  final bool sorotSentuh;

  /// Garis rambut di tepi atas (bar aksi bawah) atau bawah (bar judul).
  final bool garisAtas;
  final bool garisBawah;

  /// Sudut kaca lembar (sheet, dialog, kartu mengambang).
  static const bentukLembar = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusXL)),
  );

  /// Kekuatan blur (sigma, piksel logis).
  static const kekuatanBlur = 20.0;

  /// Kepekatan lapisan warna: cukup tembus untuk melihat isi di baliknya,
  /// cukup pekat agar ikon & teks tetap terbaca. Tema gelap sedikit lebih
  /// pekat karena sampul terang di baliknya lebih mengganggu teks. Kontras
  /// teks ≥ 4,5:1 di latar terburuk setiap varian diuji di jelajah_test.
  static const alfaTerang = 0.72;
  static const alfaGelap = 0.76;
  static const alfaTipisTerang = 0.60;
  static const alfaTipisGelap = 0.74;
  static const alfaLembarTerang = 0.84;
  static const alfaLembarGelap = 0.76;

  /// Kaca bertint primary dengan isi onPrimary (FAB, tombol Lanjut, pil tab).
  static const alfaTintTerang = 0.88;
  static const alfaTintGelap = 0.80;

  /// Kepekatan [varian] pada tema [kecerahan].
  static double alfaVarian(VarianKaca varian, Brightness kecerahan) {
    final gelap = kecerahan == Brightness.dark;
    return switch (varian) {
      VarianKaca.tipis => gelap ? alfaTipisGelap : alfaTipisTerang,
      VarianKaca.tebal => gelap ? alfaGelap : alfaTerang,
      VarianKaca.lembar => gelap ? alfaLembarGelap : alfaLembarTerang,
    };
  }

  /// Kepekatan kaca bertint primary pada tema [kecerahan].
  static double alfaTint(Brightness kecerahan) =>
      kecerahan == Brightness.dark ? alfaTintGelap : alfaTintTerang;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final solid = context.kurangiTransparansi;
    final dasar = warna ?? scheme.surface;
    final kepekatan = alfa ?? alfaVarian(varian, scheme.brightness);
    // Lebar 0 = garis rambut: satu piksel fisik di layar mana pun.
    final garis = BorderSide(color: scheme.outlineVariant, width: 0);
    final tepi = bentuk;

    Widget latar = AnimatedContainer(
      duration: AppMotion.durasi(context, AppMotion.pendek),
      curve: AppMotion.kurva,
      color: !aktif
          ? warnaDiam ?? dasar
          : solid
          ? dasar
          : dasar.withValues(alpha: kepekatan),
      // foregroundDecoration: garis tidak menambah ukuran bar.
      foregroundDecoration: BoxDecoration(
        border: Border(
          top: aktif && garisAtas ? garis : BorderSide.none,
          bottom: aktif && garisBawah ? garis : BorderSide.none,
        ),
      ),
    );
    if (buram && !solid) {
      latar = BackdropFilter.grouped(
        enabled: aktif,
        filter: ui.ImageFilter.blur(sigmaX: kekuatanBlur, sigmaY: kekuatanBlur),
        child: latar,
      );
    }

    // P6: Stack. passthrough: ukuran kaca = ukuran child, seperti tanpa kaca.
    Widget isi = Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: latar),
        ?child,
        if (tepi != null) Positioned.fill(child: TepiCahaya(bentuk: tepi)),
      ],
    );
    if (sorotSentuh) isi = SorotSentuh(aktif: !solid, child: isi);
    return tepi == null
        ? ClipRect(child: isi)
        : ClipPath(
            clipper: ShapeBorderClipper(
              shape: tepi,
              textDirection: Directionality.maybeOf(context),
            ),
            child: isi,
          );
  }
}

/// 9-J8: kaca-kaca di bawah [child] yang tampil bersamaan dan tidak saling
/// menumpuk (bar atas, tombol, bar bawah) berbagi satu kali pemburaman layar.
/// Kuncinya disimpan di State, jadi tidak berganti saat halaman dibangun ulang.
class GrupKaca extends StatefulWidget {
  const GrupKaca({super.key, required this.child});

  final Widget child;

  @override
  State<GrupKaca> createState() => _GrupKacaState();
}

class _GrupKacaState extends State<GrupKaca> {
  final _kunci = BackdropKey();

  @override
  Widget build(BuildContext context) =>
      BackdropGroup(backdropKey: _kunci, child: widget.child);
}

/// 9-J8: garis tepi kaca: terang di kiri atas, redup di kanan bawah, seolah
/// cahaya datang dari atas. Tidak menerima sentuhan dan tidak menambah ukuran.
class TepiCahaya extends StatelessWidget {
  const TepiCahaya({super.key, required this.bentuk});

  final ShapeBorder bentuk;

  @override
  Widget build(BuildContext context) {
    final (terang, redup) = warna(Theme.of(context).colorScheme);
    return IgnorePointer(
      child: CustomPaint(
        painter: PelukisTepiCahaya(
          bentuk: bentuk,
          terang: terang,
          redup: redup,
          arah: Directionality.maybeOf(context),
        ),
      ),
    );
  }

  /// Warna ujung terang & redup garis tepi untuk [scheme].
  static (Color terang, Color redup) warna(ColorScheme scheme) =>
      scheme.brightness == Brightness.dark
      ? (
          scheme.onSurface.withValues(alpha: 0.36),
          scheme.onSurface.withValues(alpha: 0.08),
        )
      : (
          scheme.surfaceContainerLowest.withValues(alpha: 0.95),
          scheme.outlineVariant.withValues(alpha: 0.80),
        );
}

/// Pelukis [TepiCahaya]. Publik agar warnanya bisa diperiksa di test.
class PelukisTepiCahaya extends CustomPainter {
  const PelukisTepiCahaya({
    required this.bentuk,
    required this.terang,
    required this.redup,
    this.arah,
  });

  final ShapeBorder bentuk;
  final Color terang;
  final Color redup;
  final TextDirection? arah;

  static const tebal = 1.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide <= tebal) return;
    final kotak = (Offset.zero & size).deflate(tebal / 2);
    canvas.drawPath(
      bentuk.getOuterPath(kotak, textDirection: arah),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tebal
        ..shader = ui.Gradient.linear(kotak.topLeft, kotak.bottomRight, [
          terang,
          redup,
        ]),
    );
  }

  @override
  bool shouldRepaint(PelukisTepiCahaya lama) =>
      lama.bentuk != bentuk ||
      lama.terang != terang ||
      lama.redup != redup ||
      lama.arah != arah;
}

/// 9-R9: bentuk kartu bertepi cahaya untuk widget Material yang menggambar
/// latarnya sendiri (AlertDialog), lihat [TepiCahaya].
class BentukKaca extends RoundedRectangleBorder {
  const BentukKaca({
    super.borderRadius,
    required this.terang,
    required this.redup,
  });

  final Color terang;
  final Color redup;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.save();
    canvas.translate(rect.left, rect.top);
    PelukisTepiCahaya(
      bentuk: RoundedRectangleBorder(borderRadius: borderRadius),
      terang: terang,
      redup: redup,
      arah: textDirection,
    ).paint(canvas, rect.size);
    canvas.restore();
  }

  @override
  BentukKaca copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) =>
      BentukKaca(
        borderRadius: borderRadius ?? this.borderRadius,
        terang: terang,
        redup: redup,
      );

  @override
  bool operator ==(Object other) =>
      other is BentukKaca &&
      other.borderRadius == borderRadius &&
      other.terang == terang &&
      other.redup == redup;

  @override
  int get hashCode => Object.hash(borderRadius, terang, redup);
}

/// 9-J8: cahaya lembut di titik jari saat [child] ditekan, memudar dalam
/// [AppMotion.sorot]. Memakai Listener sehingga tidak merebut ketukan. Diam
/// bila [aktif] false atau gerak dikurangi.
class SorotSentuh extends StatefulWidget {
  const SorotSentuh({super.key, this.aktif = true, required this.child});

  final bool aktif;
  final Widget child;

  @override
  State<SorotSentuh> createState() => _SorotSentuhState();
}

class _SorotSentuhState extends State<SorotSentuh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _kontrol = AnimationController(
    vsync: this,
    duration: AppMotion.sorot,
  );
  Offset _titik = Offset.zero;

  void _tekan(PointerDownEvent detail) {
    if (!widget.aktif) return;
    if (AppMotion.durasi(context, AppMotion.sorot) == Duration.zero) return;
    _titik = detail.localPosition;
    _kontrol.forward(from: 0);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: _tekan,
      child: AnimatedBuilder(
        animation: _kontrol,
        builder: (context, child) => CustomPaint(
          foregroundPainter: PelukisSorot(
            kemajuan: _kontrol.value,
            titik: _titik,
            // Terang di tema gelap, bernada primary di tema terang (cahaya
            // putih tidak terlihat di atas kaca terang).
            warna: scheme.brightness == Brightness.dark
                ? scheme.onSurface
                : scheme.primary,
          ),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Pelukis [SorotSentuh] pada [kemajuan] 0–1 (0 dan 1 = tidak menggambar).
class PelukisSorot extends CustomPainter {
  const PelukisSorot({
    required this.kemajuan,
    required this.titik,
    required this.warna,
  });

  final double kemajuan;
  final Offset titik;
  final Color warna;

  static const _jariJari = 90.0;
  static const _alfaPuncak = 0.20;

  /// Porsi durasi untuk muncul; sisanya memudar.
  static const _muncul = 0.25;

  /// Kepekatan cahaya saat ini.
  double get kepekatan => kemajuan <= 0 || kemajuan >= 1
      ? 0
      : _alfaPuncak *
            (kemajuan < _muncul
                ? kemajuan / _muncul
                : (1 - kemajuan) / (1 - _muncul));

  @override
  void paint(Canvas canvas, Size size) {
    if (kepekatan == 0) return;
    canvas.drawCircle(
      titik,
      _jariJari,
      Paint()
        ..shader = ui.Gradient.radial(titik, _jariJari, [
          warna.withValues(alpha: kepekatan),
          warna.withValues(alpha: 0),
        ]),
    );
  }

  @override
  bool shouldRepaint(PelukisSorot lama) =>
      lama.kemajuan != kemajuan || lama.titik != titik || lama.warna != warna;
}
