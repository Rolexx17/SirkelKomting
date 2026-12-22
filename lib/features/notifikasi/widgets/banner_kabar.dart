import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/notifikasi.dart';
import '../../../routes/app_routes.dart';
import '../../../routes/pengamat_rute.dart';
import '../../../shared/widgets/logo_sirkel.dart';
import '../../../shared/widgets/maskot_sirkel.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../shared/widgets/sembunyikan_maskot.dart';
import '../../../shared/widgets/susunan_maskot.dart';
import '../../../state/auth_provider.dart';
import '../../../state/notifikasi_provider.dart';
import '../../../state/pengaturan_provider.dart';
import '../notifikasi_screen.dart';
import '../notifikasi_strings.dart';

/// 9-C14: maskot Sirkel di dinding kanan dan semua pesan yang keluar darinya,
/// dipasang sekali lewat `MaterialApp.builder` di atas Navigator. Satu tempat
/// untuk tiga jenis pesan, menurut urutan prioritasnya:
///
/// 1. kabar notifikasi baru ([NotifikasiProvider.kabarAktif]), [lamaTampil];
///    diketuk ia membuka tujuannya, digeser ke kanan ia menutup (9-C1);
/// 2. konfirmasi singkat ([PulauAksi]), [AppMotion.pulauAksi] (9-C9);
/// 3. sapaan saat maskotnya diketuk: jumlah kabar yang belum dibaca.
///
/// Hanya satu yang tampil pada satu waktu; yang lain menunggu. Pesan tetap
/// muncul walau maskotnya sedang menyingkir atau tidak ditampilkan.
///
/// Saat diam maskot hanya terlihat separuh. Ia menyingkir selama isi digulir ke
/// bawah, dan hilang selama ada dialog, sheet, menu ([PengamatRute]), Drawer,
/// tur ([SembunyikanMaskot]), atau keyboard.
///
/// Dasar: show don't tell — kabar asinkron (mentor disetujui, pengingat,
/// tambahan terverifikasi) langsung terlihat tanpa harus membuka lonceng;
/// tanpa dark pattern — tidak menghalangi layar dan bisa digeser untuk ditutup;
/// konsistensi — semua pesan singkat datang dari satu tempat yang sama.
class BannerKabar extends StatefulWidget {
  const BannerKabar({
    super.key,
    required this.navigatorKey,
    this.pengamat,
    required this.child,
  });

  /// Navigator aplikasi: maskot berada di atas Navigator, jadi aksi ketuk
  /// memakai key ini (bukan Navigator.of(context)).
  final GlobalKey<NavigatorState> navigatorKey;

  /// Pengamat Navigator yang sama; null = dialog & sheet tidak dipantau.
  final PengamatRute? pengamat;

  /// Isi aplikasi (Navigator dari MaterialApp.builder).
  final Widget child;

  /// Key kapsul kabar, konfirmasi singkat, dan sapaan, serta maskotnya (dipakai
  /// test).
  static const kunciKartu = ValueKey('banner-kabar');
  static const kunciAksi = ValueKey('pulau-aksi');
  static const kunciSapaan = ValueKey('sapaan-maskot');
  static const kunciMaskot = ValueKey('maskot-sirkel');

  /// Lama kabar & sapaan tampil sebelum menyusut sendiri.
  static const lamaTampil = Duration(seconds: 4);

  /// Yang sedang terpasang; null bila tidak ada. Dipakai Splash (9-R14).
  static BannerKabarState? get terpasang => BannerKabarState._terpasang;

  /// Bentuk untuk `MaterialApp.builder`, bisa dirangkai dengan builder lain
  /// ([dalam], misalnya KetukTutupKeyboard.builder).
  static TransitionBuilder builder(
    GlobalKey<NavigatorState> navigatorKey, {
    PengamatRute? pengamat,
    TransitionBuilder? dalam,
  }) => (context, child) {
    final isi = child ?? const SizedBox.shrink();
    return BannerKabar(
      navigatorKey: navigatorKey,
      pengamat: pengamat,
      child: dalam == null ? isi : dalam(context, isi),
    );
  };

  @override
  State<BannerKabar> createState() => BannerKabarState();
}

/// Pesan yang sedang tampil: kabar notifikasi, konfirmasi aksi, atau sapaan.
@immutable
class _Isi {
  _Isi.kabar(Notifikasi this.kabar)
    : aksi = null,
      sapaan = null,
      kunci = kabar.id;

  _Isi.aksi(({int nomor, String teks}) this.aksi)
    : kabar = null,
      sapaan = null,
      kunci = 'aksi-${aksi.nomor}';

  _Isi.sapaan(({int nomor, String teks, bool bukaNotifikasi}) this.sapaan)
    : kabar = null,
      aksi = null,
      kunci = 'sapaan-${sapaan.nomor}';

  final Notifikasi? kabar;
  final ({int nomor, String teks})? aksi;
  final ({int nomor, String teks, bool bukaNotifikasi})? sapaan;
  final String kunci;

  RautMaskot get raut => kabar != null || (sapaan?.bukaNotifikasi ?? false)
      ? RautMaskot.kabar
      : RautMaskot.senang;
}

/// Publik agar Splash bisa menyerahkan logonya ([terbangkan]).
class BannerKabarState extends State<BannerKabar>
    with TickerProviderStateMixin {
  static BannerKabarState? _terpasang;

  late final NotifikasiProvider _notifikasi;
  late final AuthProvider _auth;

  /// Pesan: 0 = belum memekar, 1 = penuh.
  late final AnimationController _gerak;

  /// Lebar maskot yang terlihat dari dinding (px).
  late final AnimationController _terlihat;

  /// Geseran jari mendatar (px), positif = ke kanan.
  late final AnimationController _geser;

  /// 9-R14: logo Splash terbang ke tempat maskot.
  late final AnimationController _terbang;

  /// Yang sedang tampil (bisa masih di tengah animasi menyusut).
  _Isi? _isi;
  Timer? _timer;

  /// true selama isi lama menyusut untuk digantikan isi baru.
  bool _berganti = false;

  ({int nomor, String teks, bool bukaNotifikasi})? _sapaan;
  int _nomorSapaan = 0;

  /// Lebar yang dituju [_terlihat]; null sebelum frame pertama.
  double? _tujuan;
  bool _nyala = true;
  bool _tersembunyi = true;
  bool _menyingkir = false;
  Timer? _tungguKembali;

  /// Letak vertikal maskot; diingat selama aplikasi berjalan.
  double _porsiY = LetakMaskot.porsiAwal;

  Rect? _terbangDari;
  double _wujudAwal = 1;

  /// Jarak geser ke kanan yang dianggap "tutup" (selain kecepatan lemparan).
  static const _ambangGeser = 24.0;

  /// Maskot yang ditarik jari: paling jauh sekian px dari dinding, lalu membal
  /// kembali sejauh porsi ini.
  static const _tarikMaks = 120.0;
  static const _pantul = 0.12;

  /// Guliran lebih kecil dari ini per frame tidak mengubah arah.
  static const _gulirMinimum = 0.5;

  @override
  void initState() {
    super.initState();
    _terpasang = this;
    _gerak = AnimationController(vsync: this);
    _terlihat = AnimationController.unbounded(vsync: this);
    _geser = AnimationController.unbounded(vsync: this);
    _terbang = AnimationController(vsync: this, value: 1);
    _auth = context.read<AuthProvider>()..addListener(_cek);
    _notifikasi = context.read<NotifikasiProvider>();
    _notifikasi
      ..pulauTerpasang = true
      ..addListener(_cek);
    // Antrean yang sudah berisi diperiksa setelah frame pertama (setState
    // tidak boleh dipanggil di initState).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cek();
    });
    _pantau();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _nyala = context.watch<PengaturanProvider?>()?.maskot ?? true;
  }

  @override
  void dispose() {
    if (identical(_terpasang, this)) _terpasang = null;
    // Timer dibatalkan agar tidak menggantung (juga di test).
    _timer?.cancel();
    _tungguKembali?.cancel();
    _auth.removeListener(_cek);
    _notifikasi
      ..pulauTerpasang = false
      ..removeListener(_cek);
    _terbang.dispose();
    _geser.dispose();
    _terlihat.dispose();
    _gerak.dispose();
    super.dispose();
  }

  Duration get _lamaGerak => AppMotion.durasi(context, AppMotion.pulau);

  /// MediaQuery tanpa mendaftar, untuk dipakai di luar build.
  MediaQueryData? get _media =>
      context.getInheritedWidgetOfExactType<MediaQuery>()?.data;

  // ---- Letak maskot saat diam ----

  /// Memeriksa apakah maskot harus hilang setelah setiap frame yang memang
  /// digambar; tidak meminta frame baru, jadi tidak ada kerja saat layar diam.
  void _pantau() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _tersembunyi =
          SembunyikanMaskot.aktif ||
          (widget.pengamat?.adaPopup ?? false) ||
          (_media?.viewInsets.bottom ?? 0) > 0;
      _aturTerlihat();
      _pantau();
    });
  }

  void _aturTerlihat() {
    final aman = _media?.viewPadding ?? EdgeInsets.zero;
    final tujuan = !_nyala || _tersembunyi
        ? 0.0
        : _menyingkir
        ? LetakMaskot.terlihatSingkir
        : LetakMaskot.lebarDiam(aman);
    final lama = _tujuan;
    if (tujuan == lama) return;
    _tujuan = tujuan;
    // Maskot baru dipasang/dilepas hanya bila berganti antara ada dan tidak.
    if ((lama ?? 0) > 0 != tujuan > 0) setState(() {});
    if (lama == null ||
        AppMotion.durasi(context, AppMotion.sedang) == Duration.zero) {
      _terlihat.value = tujuan;
      return;
    }
    if (tujuan > _terlihat.value) {
      _terlihat.animateWith(
        AppMotion.membal(
          awal: _terlihat.value,
          akhir: tujuan,
          puncak: tujuan + (tujuan - _terlihat.value) * _pantul,
        ),
      );
      return;
    }
    _terlihat
        .animateTo(
          tujuan,
          duration: AppMotion.sedang,
          curve: AppMotion.kurvaMelambat,
        )
        .whenComplete(() {
          if (mounted && tujuan == 0) setState(() {});
        });
  }

  /// Digulir ke bawah → maskot menyingkir; ke atas, atau diam selama
  /// [AppMotion.maskotKembali] → kembali. Pantulan di ujung daftar diabaikan.
  bool _pantauGulir(ScrollUpdateNotification n) {
    final posisi = n.metrics;
    if (posisi.axis != Axis.vertical || posisi.outOfRange) return false;
    final geser = n.scrollDelta ?? 0;
    if (geser.abs() < _gulirMinimum) return false;
    _tungguKembali?.cancel();
    _tungguKembali = null;
    _menyingkir = geser > 0;
    _aturTerlihat();
    if (_menyingkir) {
      _tungguKembali = Timer(AppMotion.maskotKembali, () {
        _menyingkir = false;
        if (mounted) _aturTerlihat();
      });
    }
    return false;
  }

  /// 9-R14: logo Splash di [dari] (koordinat layar) terbang mengecil ke tempat
  /// maskot; [wujud] = bentuk terakhirnya (0 logo – 1 maskot). false = tidak
  /// diterima (gerak dikurangi atau maskot dimatikan), logonya tetap di Splash.
  bool terbangkan(Rect dari, {double wujud = 1}) {
    final lama = AppMotion.durasi(context, AppMotion.terbang);
    if (!_nyala || lama == Duration.zero || _isi != null) return false;
    final aman = _media?.viewPadding ?? EdgeInsets.zero;
    setState(() {
      _tersembunyi = false;
      _menyingkir = false;
      _tujuan = LetakMaskot.lebarDiam(aman);
      _terbangDari = dari;
      _wujudAwal = wujud;
    });
    _terlihat.value = _tujuan!;
    _terbang
      ..duration = lama
      ..forward(from: 0).whenComplete(() {
        if (mounted) setState(() => _terbangDari = null);
      });
    return true;
  }

  // ---- Pesan ----

  /// Kabar notifikasi (hanya saat sudah masuk) mendahului konfirmasi aksi, lalu
  /// sapaan.
  _Isi? get _kandidat {
    final kabar = _auth.sudahMasuk ? _notifikasi.kabarAktif : null;
    if (kabar != null) return _Isi.kabar(kabar);
    final aksi = _notifikasi.aksiAktif;
    if (aksi != null) return _Isi.aksi(aksi);
    final sapaan = _sapaan;
    return sapaan == null ? null : _Isi.sapaan(sapaan);
  }

  /// Dipanggil setiap provider atau sapaan berubah: isi baru → tampil.
  Future<void> _cek() async {
    // Provider bisa memberi tahu di tengah fase build: tunda ke akhir frame.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _cek();
      });
      return;
    }
    if (_berganti) return;
    final baru = _kandidat;
    final lama = _isi;
    if (baru?.kunci == lama?.kunci) return;
    // Isi baru menyela: yang lama menyusut dulu, baru penggantinya memekar.
    if (baru != null &&
        lama != null &&
        _gerak.value > 0 &&
        _lamaGerak > Duration.zero) {
      _berganti = true;
      _timer?.cancel();
      _keDinding();
      await _gerak.reverse();
      _berganti = false;
      if (!mounted) return;
      _pasang(_kandidat);
      return;
    }
    _pasang(baru);
  }

  void _pasang(_Isi? isi) {
    _timer?.cancel();
    _timer = null;
    final lama = _isi;
    _geser.value = 0;
    setState(() => _isi = isi);
    // Konfirmasi & sapaan yang disela sudah sempat terbaca: tidak diulang.
    if (lama?.sapaan != null && lama?.sapaan == _sapaan) _sapaan = null;
    final aksiLama = lama?.aksi;
    if (aksiLama != null) _notifikasi.tutupAksi(aksiLama.nomor);
    if (isi == null) {
      _gerak.value = 0;
      return;
    }
    // 9-R2 (U5): lencana baru dirayakan dengan getar sekali TEPAT saat
    // kabarnya terlihat (setelah dialog gabung ditutup), sehingga tidak
    // dobel dengan getar gabung (peak–end rule).
    if (isi.kabar?.jenis == JenisNotifikasi.lencana) AppHaptik.berhasil();
    // Animasi mati → durasi 0: langsung penuh, lama tampilnya tetap.
    _gerak
      ..duration = _lamaGerak
      ..forward(from: 0);
    _timer = Timer(
      isi.aksi == null ? BannerKabar.lamaTampil : AppMotion.pulauAksi,
      _tutup,
    );
  }

  /// Menyusut ke dinding, kemudian antrean maju.
  Future<void> _tutup() async {
    _timer?.cancel();
    _timer = null;
    final isi = _isi;
    if (isi == null || _berganti) return;
    _gerak.duration = _lamaGerak;
    _keDinding();
    await _gerak.reverse();
    if (!mounted || _isi?.kunci != isi.kunci) return;
    _lepasDariAntrean(isi);
  }

  void _lepasDariAntrean(_Isi isi) {
    final aksi = isi.aksi;
    if (isi.kabar != null) {
      _notifikasi.tutupKabar();
    } else if (aksi != null) {
      _notifikasi.tutupAksi(aksi.nomor);
    } else {
      _sapaan = null;
      _cek();
    }
  }

  /// Ketuk = aksi yang sama dengan mengetuk item di layar Notifikasi.
  void _ketukKabar(Notifikasi kabar) {
    // Ketukan kedua selagi kapsulnya menutup tidak membuka halaman lagi.
    if (_notifikasi.kabarAktif?.id != kabar.id) return;
    final navigator = widget.navigatorKey.currentState;
    _timer?.cancel();
    _timer = null;
    _notifikasi.tutupKabar();
    if (navigator == null) return;
    ketukNotifikasi(navigator, _notifikasi, kabar, dariLayarNotifikasi: false);
  }

  /// Maskot diketuk: ia menyapa selama [BannerKabar.lamaTampil].
  void _ketukMaskot() {
    if (_isi != null || _terbangDari != null) return;
    AppHaptik.ringan();
    final masuk = _auth.sudahMasuk;
    final belum = masuk ? _notifikasi.jumlahBelumDibaca : 0;
    _sapaan = (
      nomor: ++_nomorSapaan,
      teks: !masuk
          ? NotifikasiStrings.sapaanMaskot
          : belum > 0
          ? NotifikasiStrings.kabarBelumDibaca(belum)
          : NotifikasiStrings.semuaSudahDibaca,
      bukaNotifikasi: belum > 0,
    );
    _cek();
  }

  void _ketukSapaan() {
    final sapaan = _sapaan;
    if (sapaan == null || _isi?.sapaan != sapaan) return;
    if (!sapaan.bukaNotifikasi || _notifikasi.layarNotifikasiTerbuka) {
      _tutup();
      return;
    }
    _sapaan = null;
    _cek();
    widget.navigatorKey.currentState?.pushNamed(AppRoutes.notifikasi);
  }

  // ---- Geser ----

  /// Pesan digeser: hanya bisa ke kanan, ke arah dindingnya.
  void _geserPesan(DragUpdateDetails d) =>
      _geser.value = math.max(0, _geser.value + d.delta.dx);

  void _lepasPesan(DragEndDetails d) {
    final laju = d.primaryVelocity ?? 0;
    if (_geser.value > _ambangGeser || (laju > 0 && _geser.value > 0)) {
      _tutup();
    } else {
      _keDinding();
    }
  }

  /// Kembali ke dinding tanpa pantulan.
  void _keDinding() {
    if (_geser.value == 0) return;
    if (_lamaGerak == Duration.zero) {
      _geser.value = 0;
      return;
    }
    _geser.animateTo(
      0,
      duration: AppMotion.sedang,
      curve: AppMotion.kurvaMelambat,
    );
  }

  /// Maskot ditarik: mengikuti jari ke segala arah.
  void _geserMaskot(DragUpdateDetails d) {
    if (_isi != null || _terbangDari != null) return;
    final media = _media;
    if (media == null) return;
    _geser.value = (_geser.value + d.delta.dx).clamp(-_tarikMaks, 0.0);
    final layar = media.size;
    final y =
        LetakMaskot.tengahY(layar, media.viewPadding, _porsiY) + d.delta.dy;
    setState(
      () => _porsiY =
          LetakMaskot.tengahY(layar, media.viewPadding, y / layar.height) /
          layar.height,
    );
  }

  /// Dilepas: membal ke dinding di ketinggian yang baru.
  void _lepasMaskot([DragEndDetails? _]) {
    final awal = _geser.value;
    if (awal == 0) return;
    if (_lamaGerak == Duration.zero) {
      _geser.value = 0;
      return;
    }
    _geser.animateWith(
      AppMotion.membal(awal: awal, akhir: 0, puncak: -awal * _pantul),
    );
  }

  // ---- Tampilan ----

  @override
  Widget build(BuildContext context) {
    final aman = MediaQuery.viewPaddingOf(context);
    final isi = _isi;
    final adaMaskot = isi != null || (_tujuan ?? 0) > 0 || _terlihat.value > 0;
    return Stack(
      children: [
        NotificationListener<ScrollUpdateNotification>(
          onNotification: _pantauGulir,
          child: widget.child,
        ),
        if (adaMaskot)
          Positioned.fill(
            // Overlay sendiri: tooltip maskot membutuhkannya, sedangkan Overlay
            // aplikasi berada di dalam Navigator di bawah lapisan ini.
            child: RepaintBoundary(
              child: Overlay.wrap(
                child: SusunanMaskot(
                  aman: aman,
                  porsiY: _porsiY,
                  terlihat: _terlihat,
                  gerak: _gerak,
                  geser: _geser,
                  terbang: _terbang,
                  terbangDari: _terbangDari,
                  pesan: isi == null ? null : _pesan(isi, aman),
                  maskot: _maskot(isi),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _maskot(_Isi? isi) {
    if (isi != null) {
      // Sentuhan menembus ke kapsul pesannya.
      return IgnorePointer(
        child: ExcludeSemantics(
          child: MaskotSirkel(
            key: BannerKabar.kunciMaskot,
            raut: isi.raut,
            lirik: const Offset(1, 0),
          ),
        ),
      );
    }
    if (_terbangDari != null) {
      final dari = LogoSirkel.warnaDiAtasPrimary(context);
      final ke = MaskotSirkel.warnaBawaan(context);
      return ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _terbang,
          builder: (context, _) {
            final t = AppMotion.kurva.transform(_terbang.value);
            return MaskotSirkel(
              key: BannerKabar.kunciMaskot,
              wujud: lerpDouble(_wujudAwal, 1, t)!,
              alas: t,
              warnaRuas: [
                for (var i = 0; i < ke.length; i++)
                  Color.lerp(dari[i], ke[i], t)!,
              ],
            );
          },
        ),
      );
    }
    return Tooltip(
      message: NotifikasiStrings.maskot,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        label: NotifikasiStrings.maskot,
        onTap: _ketukMaskot,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _ketukMaskot,
          onPanStart: (_) => _geser.stop(),
          onPanUpdate: _geserMaskot,
          onPanEnd: _lepasMaskot,
          onPanCancel: _lepasMaskot,
          child: const MaskotSirkel(key: BannerKabar.kunciMaskot, hidup: true),
        ),
      ),
    );
  }

  Widget _pesan(_Isi isi, EdgeInsets aman) {
    final kabar = isi.kabar;
    final aksi = isi.aksi;
    if (aksi != null) {
      // Konfirmasi tidak menangkap sentuhan: tidak ada yang bisa ditekan.
      return IgnorePointer(
        key: BannerKabar.kunciAksi,
        child: _kapsul(aman, IsiPulauAksi(aksi.teks)),
      );
    }
    final ketuk = kabar == null ? _ketukSapaan : () => _ketukKabar(kabar);
    return GestureDetector(
      key: kabar == null ? BannerKabar.kunciSapaan : BannerKabar.kunciKartu,
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: ketuk,
      onHorizontalDragStart: (_) => _geser.stop(),
      onHorizontalDragUpdate: _geserPesan,
      onHorizontalDragEnd: _lepasPesan,
      onHorizontalDragCancel: _keDinding,
      child: _kapsul(
        aman,
        kabar == null
            ? _IsiSapaan(teks: isi.sapaan!.teks, onTap: ketuk)
            : _IsiKabar(kabar: kabar, onTap: ketuk),
      ),
    );
  }

  Widget _kapsul(EdgeInsets aman, Widget isi) =>
      KapsulPesan(gerak: _gerak, terlihat: _terlihat, aman: aman, child: isi);
}

/// Isi kabar: ikon jenis dalam lingkaran tonal dan dua baris pendeknya (9-E13):
/// intinya tebal dan selalu utuh, lalu tentang apa. Teks panjangnya di layar
/// Notifikasi.
class _IsiKabar extends StatelessWidget {
  const _IsiKabar({required this.kabar, required this.onTap});

  final Notifikasi kabar;
  final VoidCallback onTap;

  static const _ukuranIkon = 32.0;

  @override
  Widget build(BuildContext context) {
    final teksPolos = kabar.teks.replaceAll(NotifikasiStrings.penandaTebal, '');
    final text = Theme.of(context).textTheme;
    // 9-J13: di atas kaca cair hanya onSurface yang cukup kontras; kedua baris
    // dibedakan lewat ketebalan hurufnya.
    final warna = Theme.of(context).colorScheme.onSurface;

    // Pembaca layar langsung membacakan kabar (liveRegion) beserta teks lengkap.
    return Semantics(
      container: true,
      liveRegion: true,
      button: true,
      label: NotifikasiStrings.labelBanner(teksPolos),
      onTap: onTap,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IkonNotifikasi(kabar.jenis, ukuran: _ukuranIkon),
          const SizedBox(width: AppSizes.s),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Intinya mengecil sedikit bila huruf sistem sangat besar,
                // tidak pernah terpotong.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    kabar.inti,
                    maxLines: 1,
                    style: text.labelLarge?.copyWith(
                      color: warna,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (kabar.tentang.isNotEmpty)
                  Text(
                    kabar.tentang,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: warna),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Isi sapaan maskot; sama dengan konfirmasi, tetapi bisa diketuk.
class _IsiSapaan extends StatelessWidget {
  const _IsiSapaan({required this.teks, required this.onTap});

  final String teks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    button: true,
    label: teks,
    onTap: onTap,
    excludeSemantics: true,
    child: IsiPulauAksi(teks),
  );
}
