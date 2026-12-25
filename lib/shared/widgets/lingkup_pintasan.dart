import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../features/maskot/pintasan_maskot.dart';
import '../../state/sirkel_provider.dart';
import 'kendali_maskot.dart';

/// 9-J14: pintasan maskot milik sebuah halaman (9-E14). Dibaca rumah maskot yang
/// aktif di bawahnya; halaman tanpa lingkup ini hanya disapa.
///
/// Isinya baru dihitung ([hitung]) saat maskotnya diketuk atau saat halamannya
/// diperiksa untuk SAPAAN OTOMATIS: yang penting saja ([PintasanMaskot.sapaan]),
/// atau sesi yang segera mulai dan tidak terlihat di halaman ini. Pemeriksaannya
/// menunggu halamannya tenang selama [AppMotion.jedaSapaan], dan diulang setiap
/// kali keadaannya berubah: isiannya, halaman di depannya, keyboard, atau
/// pesan lain yang baru selesai. Boleh tidaknya ia menyapa diputuskan penyampainya
/// (BannerKabar).
///
/// KESELAMATAN TEST: [sapaanDiizinkan] bawaannya false, jadi tidak ada Timer.
/// Hanya `main.dart` yang menyalakannya (pola yang sama dengan
/// GerakDiam.diizinkan).
///
/// Dasar: tanpa dark pattern — maskot hanya menyela untuk hal yang merugikan bila
/// terlewat, dan tidak pernah mengulang.
class LingkupPintasan extends StatefulWidget {
  const LingkupPintasan({
    super.key,
    required this.hitung,
    required this.jalankan,
    this.sesiTerlihat,
    this.daftarKartu = false,
    required this.child,
  });

  final PintasanMaskot Function() hitung;
  final ValueChanged<TujuanPintasan> jalankan;

  /// true bila sesi sirkel dengan id itu sudah ditampilkan di layar ini (kartu
  /// sesi, info singkat, atau halamannya sendiri); null = tidak pernah.
  final bool Function(String sirkelId)? sesiTerlihat;

  /// Lihat [SumberPintasan.daftarKartu].
  final bool daftarKartu;
  final Widget child;

  /// Dinyalakan sekali di main.dart sebelum runApp.
  static bool sapaanDiizinkan = false;

  /// Pintasan halaman tempat [context] berada; tidak mendaftar sebagai pendengar.
  static SumberPintasan? cari(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Lingkup>()?.sumber;

  @override
  State<LingkupPintasan> createState() => _LingkupPintasanState();
}

class _LingkupPintasanState extends State<LingkupPintasan>
    with WidgetsBindingObserver
    implements SumberPintasan {
  static final _kendali = KendaliMaskot.bersama;

  Timer? _tenang;
  bool _dipantau = false;
  PenampungPintasan? _penampung;

  @override
  void initState() {
    super.initState();
    if (!LingkupPintasan.sapaanDiizinkan) return;
    _dipantau = true;
    WidgetsBinding.instance.addObserver(this);
    _kendali.addListener(_periksaNanti);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _penampung = context
        .dependOnInheritedWidgetOfExactType<WadahPintasan>()
        ?.penampung;
    _penampung?.sumber = this;
    if (!_dipantau) return;
    // Mendaftar: diperiksa lagi saat halaman atau tab ini tampil di depan.
    Visibility.of(context);
    ModalRoute.isCurrentOf(context);
    _periksaNanti();
  }

  @override
  void didUpdateWidget(LingkupPintasan oldWidget) {
    super.didUpdateWidget(oldWidget);
    _periksaNanti();
  }

  /// Keyboard dibuka atau ditutup.
  @override
  void didChangeMetrics() => _periksaNanti();

  @override
  void dispose() {
    _tenang?.cancel();
    // Penggantinya di tab yang sama bisa sudah masuk lebih dulu.
    if (identical(_penampung?.sumber, this)) _penampung?.sumber = null;
    if (_dipantau) {
      WidgetsBinding.instance.removeObserver(this);
      _kendali.removeListener(_periksaNanti);
    }
    super.dispose();
  }

  void _periksaNanti() {
    if (!_dipantau) return;
    _tenang?.cancel();
    _tenang = Timer(AppMotion.jedaSapaan, _periksa);
  }

  void _periksa() {
    _tenang = null;
    if (!mounted || !identical(_kendali.rumahAktif?.sumberPintasan, this)) {
      return;
    }
    for (final pintasan in [hitung(), ?_sesiSegera()]) {
      final kunci = pintasan.sapaan;
      if (kunci == null || _kendali.sudahDisapa.contains(kunci)) continue;
      if (_kendali.saatMenyapa?.call(pintasan, this) ?? false) {
        _kendali.sudahDisapa.add(kunci);
      }
      return;
    }
  }

  PintasanMaskot? _sesiSegera() {
    final sirkel = context.read<SirkelProvider?>();
    if (sirkel == null) return null;
    final sekarang = DateTime.now();
    return pintasanSesiSegera(
      sirkel.jadwal(sekarang),
      sekarang: sekarang,
      cariSirkel: sirkel.cari,
      sudahTampil: widget.sesiTerlihat ?? (_) => false,
    );
  }

  @override
  bool get daftarKartu => widget.daftarKartu;

  @override
  PintasanMaskot hitung() => widget.hitung();

  @override
  void jalankan(TujuanPintasan tujuan) {
    if (mounted) widget.jalankan(tujuan);
  }

  @override
  Widget build(BuildContext context) =>
      _Lingkup(sumber: this, child: widget.child);
}

/// 9-C28: pintasan milik satu tab, untuk rumah maskot yang berada di luar tab itu
/// (rail). Diisi [LingkupPintasan] di bawah [WadahPintasan]-nya.
class PenampungPintasan {
  SumberPintasan? sumber;
}

class WadahPintasan extends InheritedWidget {
  const WadahPintasan({
    super.key,
    required this.penampung,
    required super.child,
  });

  final PenampungPintasan penampung;

  @override
  bool updateShouldNotify(WadahPintasan lama) => lama.penampung != penampung;
}

class _Lingkup extends InheritedWidget {
  const _Lingkup({required this.sumber, required super.child});

  final SumberPintasan sumber;

  @override
  bool updateShouldNotify(_Lingkup lama) => lama.sumber != sumber;
}
