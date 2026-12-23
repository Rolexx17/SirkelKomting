import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'kaca_buram.dart';
import 'tombol_kaca.dart';

/// 9-C18: kapan judul ringkas (dan kaca bar lainnya) muncul dan hilang, menurut
/// sisa judul besar yang masih terlihat (px). Batas munculnya lebih kecil daripada
/// batas hilangnya, sehingga guliran yang berhenti tepat di batasnya, atau jari
/// yang bergetar di sana, tidak membuatnya berkedip.
///
/// Semua bagian bar memakai satu objek ini. [perbarui] boleh dipanggil beberapa
/// kali dalam satu frame: sisa yang sama selalu memberi jawaban yang sama.
class AmbangBar {
  AmbangBar({this._muncul = 0, this._hilang = double.infinity});

  double _muncul;
  double _hilang;
  bool _tampil = false;

  bool get tampil => _tampil;

  /// Muncul saat sisanya ≤ [muncul], hilang lagi saat ≥ [hilang].
  void atur({required double muncul, required double hilang}) {
    assert(hilang > muncul);
    _muncul = muncul;
    _hilang = hilang;
  }

  bool perbarui(double sisa) {
    if (_tampil ? sisa >= _hilang : sisa <= _muncul) _tampil = !_tampil;
    return _tampil;
  }
}

/// 9-C18: [AmbangBar] untuk semua yang berada di dalam satu SliverAppBar: tombol,
/// kapsul judul, panel di bawahnya, dan jalur status bar.
class LingkupBar extends InheritedWidget {
  const LingkupBar({super.key, required this.ambang, required super.child});

  final AmbangBar ambang;

  static double? _sisa(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    return ukuran == null ? null : ukuran.currentExtent - ukuran.minExtent;
  }

  /// true = judul besarnya sudah lewat, jadi judul ringkas yang tampil.
  static bool judulLewat(BuildContext context) {
    final sisa = _sisa(context);
    final lingkup = context.dependOnInheritedWidgetOfExactType<LingkupBar>();
    return sisa != null && (lingkup?.ambang.perbarui(sisa) ?? false);
  }

  /// true = ada isi yang tergulir di balik bar, jadi tombol & panelnya berupa
  /// kaca. Selain setelah [judulLewat], juga saat hanya isi tab yang tergulir
  /// (SliverJudulBesar.paksaKaca).
  static bool tergulir(BuildContext context) {
    final lewat = judulLewat(context);
    final diBalik =
        context
            .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()
            ?.isScrolledUnder ??
        false;
    return lewat || diBalik;
  }

  /// true = [context] berada di dalam bar yang isinya bisa lewat di baliknya.
  static bool ada(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupBar>() != null;

  @override
  bool updateShouldNotify(LingkupBar lama) => !identical(lama.ambang, ambang);
}

/// 9-C18: tombol ikon di bar judul besar. Di puncak halaman tanpa alas; begitu isi
/// tergulir di baliknya menjadi [TombolKaca] yang mengambang.
class TombolBar extends StatelessWidget {
  const TombolBar({super.key, required this.child});

  /// BackButton atau IconButton; efek tekannya dari [TombolKaca].
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      TombolKaca(melayang: LingkupBar.tergulir(context), child: child);
}

/// 9-C18: judul ringkas di kapsul kaca cair di tengah bar, di antara tombol-
/// tombolnya. Lebarnya mengikuti [child]; yang tidak muat dipotong elipsis.
///
/// Muncul dengan membal dari tengahnya ([AppMotion.membal]), dan menyusut kembali
/// ke sana saat [tampil] false. Isinya disusun sekali seukuran akhirnya; yang
/// bergerak hanya skalanya, dan setelah diam tidak meminta frame lagi.
///
/// Di atas kaca cair teksnya hanya onSurface.
///
/// Dasar: Apple HIG — kontinuitas ruang: nama halaman tidak pernah hilang, hanya
/// berpindah ke tempat yang lebih kecil.
class KapsulJudul extends StatefulWidget {
  const KapsulJudul({
    super.key,
    required this.tampil,
    this.tetap = false,
    this.awalan,
    required this.child,
  });

  final bool tampil;

  /// true = [child] selalu terlihat, juga tanpa kapsulnya: halaman yang tidak
  /// punya judul besar (Detail materi).
  final bool tetap;

  /// Tempat maskot di kiri teks, sebesar [ukuranAwalan]; null = tanpa tempat.
  final Widget? awalan;
  final Widget child;

  /// Tinggi paling kecilnya; judul dua baris (Pembaca) boleh sedikit lebih
  /// tinggi di huruf besar, asal tetap di dalam bar.
  static const tinggi = 40.0;
  static const ukuranAwalan = 28.0;

  /// Penanda kaca kapsulnya (dipakai test).
  static const kunciKaca = ValueKey('kapsul-judul');

  static const _skalaAwal = 0.6;
  static const _puncak = 1.06;

  @override
  State<KapsulJudul> createState() => _KapsulJudulState();
}

class _KapsulJudulState extends State<KapsulJudul>
    with SingleTickerProviderStateMixin {
  // unbounded: pegasnya melewati 1 sebentar.
  late final AnimationController _hadir;

  @override
  void initState() {
    super.initState();
    _hadir = AnimationController.unbounded(
      vsync: this,
      value: widget.tampil ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(KapsulJudul oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tampil == widget.tampil) return;
    if (AppMotion.durasi(context, AppMotion.lamaMembal) == Duration.zero) {
      _hadir.value = widget.tampil ? 1 : 0;
    } else if (widget.tampil) {
      _hadir.animateWith(
        AppMotion.membal(awal: _hadir.value, puncak: KapsulJudul._puncak),
      );
    } else {
      _hadir.animateTo(0, duration: AppMotion.pendek, curve: AppMotion.kurva);
    }
  }

  @override
  void dispose() {
    _hadir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final awalan = widget.awalan;
    final isi = Padding(
      padding: EdgeInsets.only(
        // Awalannya sepusat dengan ujung kapsul yang membulat.
        left: awalan == null
            ? AppSizes.m
            : (KapsulJudul.tinggi - KapsulJudul.ukuranAwalan) / 2,
        right: AppSizes.m,
        top: AppSizes.xs / 2,
        bottom: AppSizes.xs / 2,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (awalan != null) ...[
            SizedBox.square(dimension: KapsulJudul.ukuranAwalan, child: awalan),
            const SizedBox(width: AppSizes.s),
          ],
          Flexible(child: widget.child),
        ],
      ),
    );
    return AnimatedBuilder(
      animation: _hadir,
      builder: (context, isi) {
        final nilai = _hadir.value;
        final ada = widget.tampil || nilai > 0;
        if (!ada && !widget.tetap) return const SizedBox.shrink();
        final hadir = nilai.clamp(0.0, 1.0);
        final skala =
            KapsulJudul._skalaAwal + (1 - KapsulJudul._skalaAwal) * nilai;
        // Yang sedang pergi tidak dibacakan: judul besarnya sudah kembali.
        return ExcludeSemantics(
          excluding: !widget.tampil && !widget.tetap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: KapsulJudul.tinggi),
            // P6: Stack. Ukurannya dari isinya, kacanya mengisi.
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (ada)
                  Positioned.fill(
                    child: Transform.scale(
                      scale: skala,
                      child: KacaBuram.tipis(
                        key: KapsulJudul.kunciKaca,
                        cair: true,
                        kekuatan: hadir,
                        tenang: !_hadir.isAnimating,
                      ),
                    ),
                  ),
                // Kapsulnya yang membal; opasitas hanya untuk teksnya.
                if (widget.tetap)
                  isi!
                else
                  Transform.scale(
                    scale: skala,
                    child: Opacity(opacity: hadir, child: isi),
                  ),
              ],
            ),
          ),
        );
      },
      child: isi,
    );
  }
}

/// 9-C18: isi yang menempel di bawah bar (kolom cari & chip, filter, TabBar),
/// dengan ruang untuk panel kacanya ([KacaPanelBar]) di sekelilingnya. Selama
/// panelnya tampil, yang digeser mendatar (deretan chip) terpotong di tepinya.
class IsiPanel extends StatelessWidget implements PreferredSizeWidget {
  const IsiPanel({super.key, required this.child});

  final PreferredSizeWidget child;

  /// Jarak isi dari tepi atas & bawah panel. Dengan TabBar 48 (sudut 24) dan
  /// panel bersudut 28, keduanya sepusat.
  static const sisip = AppSizes.xs;

  /// Jarak panel dari tepi kiri & kanan layar.
  static const jarakTepi = AppSizes.s;

  /// Jarak TabBar dari tepi layar, sehingga pilnya sepusat dengan panel.
  static const jarakTab = jarakTepi + sisip;

  @override
  Size get preferredSize =>
      Size.fromHeight(child.preferredSize.height + sisip * 2);

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: _PotongPanel(aktif: LingkupBar.tergulir(context)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: sisip),
      child: child,
    ),
  );
}

/// Memotong isi panel di tepi kacanya; tidak [aktif] = tanpa potongan.
class _PotongPanel extends CustomClipper<Path> {
  const _PotongPanel({required this.aktif});

  final bool aktif;

  /// Cukup jauh untuk bayangan & isi yang digeser sampai ke tepi layar.
  static const _bebas = 64.0;

  @override
  Path getClip(Size size) {
    final kotak = Offset.zero & size;
    if (!aktif) return Path()..addRect(kotak.inflate(_bebas));
    return KacaBuram.bentukLembar.getOuterPath(
      Rect.fromLTRB(
        IsiPanel.jarakTepi,
        0,
        size.width - IsiPanel.jarakTepi,
        size.height,
      ),
    );
  }

  @override
  bool shouldReclip(_PotongPanel lama) => lama.aktif != aktif;
}

/// 9-C18: kaca panel di belakang [IsiPanel]: bahan yang sama dengan sheet
/// (tepinya bening, tengahnya pekat), karena di atasnya ada teks petunjuk dan
/// label onSurfaceVariant. Tidak ada widget kaca selama belum [tampil].
class KacaPanelBar extends StatelessWidget {
  const KacaPanelBar({super.key, required this.tampil});

  final bool tampil;

  /// Penanda panelnya (dipakai test).
  static const kunciKaca = ValueKey('panel-bar');

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: tampil ? 1 : 0),
    duration: AppMotion.durasi(context, AppMotion.pendek),
    curve: AppMotion.kurva,
    builder: (context, kekuatan, _) => kekuatan == 0
        ? const SizedBox.shrink()
        : KacaBuram.permukaan(key: kunciKaca, kekuatan: kekuatan),
  );
}
