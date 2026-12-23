import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/notifikasi.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/kendali_maskot.dart';
import '../../../shared/widgets/maskot_sirkel.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../shared/widgets/susunan_maskot.dart';
import '../../../state/auth_provider.dart';
import '../../../state/notifikasi_provider.dart';
import '../../../state/pengaturan_provider.dart';
import '../notifikasi_screen.dart';
import '../notifikasi_strings.dart';

/// 9-C16: semua pesan maskot Sirkel, dipasang sekali lewat
/// `MaterialApp.builder` di atas Navigator. Maskotnya sendiri tinggal di setiap
/// halaman (RumahMaskot); saat ada pesan ia melompat keluar dan pesannya memekar
/// di atas layar, di bawah area aman ([SusunanMaskot], [TahapPesan]). Satu
/// tempat untuk tiga jenis pesan, menurut urutan prioritasnya:
///
/// 1. kabar notifikasi baru ([NotifikasiProvider.kabarAktif]), [lamaTampil];
///    diketuk ia membuka tujuannya (9-C1);
/// 2. konfirmasi singkat ([PulauAksi]), [AppMotion.pulauAksi] (9-C9);
/// 3. sapaan saat maskotnya diketuk: jumlah kabar yang belum dibaca.
///
/// Hanya satu yang tampil pada satu waktu; yang lain menunggu. Pesan berikutnya
/// mengganti isi kapsul yang sama tanpa menutupnya dulu. Kabar & sapaan digeser
/// ke atas untuk menutup.
///
/// Rumahnya tidak terlihat (tergulir, atau tertutup dialog, sheet, dan Drawer) →
/// pesannya muncul dari tengah atas dan menutup ke sana. Pindah halaman atau tab
/// tidak menutup pesannya: maskot pulang ke rumah yang baru. Maskot dimatikan
/// atau tur berjalan → pesannya tetap tampil, tanpa maskot.
///
/// Dasar: show don't tell — kabar asinkron (mentor disetujui, pengingat,
/// tambahan terverifikasi) langsung terlihat tanpa harus membuka lonceng;
/// tanpa dark pattern — tidak menghalangi layar dan bisa digeser untuk ditutup;
/// konsistensi — semua pesan singkat datang dari satu teman yang sama.
class BannerKabar extends StatefulWidget {
  const BannerKabar({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  /// Navigator aplikasi: pesannya berada di atas Navigator, jadi aksi ketuk
  /// memakai key ini (bukan Navigator.of(context)).
  final GlobalKey<NavigatorState> navigatorKey;

  /// Isi aplikasi (Navigator dari MaterialApp.builder).
  final Widget child;

  /// Key kapsul kabar, konfirmasi singkat, dan sapaan, serta maskot yang sedang
  /// di luar rumahnya (dipakai test).
  static const kunciKartu = ValueKey('banner-kabar');
  static const kunciAksi = ValueKey('pulau-aksi');
  static const kunciSapaan = ValueKey('sapaan-maskot');
  static const kunciMaskot = ValueKey('maskot-sirkel');

  /// Lama kabar & sapaan tampil sebelum menutup sendiri.
  static const lamaTampil = Duration(seconds: 4);

  /// Yang sedang terpasang; null bila tidak ada. Dipakai Splash (9-R14).
  static BannerKabarState? get terpasang => BannerKabarState._terpasang;

  /// Bentuk untuk `MaterialApp.builder`, bisa dirangkai dengan builder lain
  /// ([dalam], misalnya KetukTutupKeyboard.builder).
  static TransitionBuilder builder(
    GlobalKey<NavigatorState> navigatorKey, {
    TransitionBuilder? dalam,
  }) => (context, child) {
    final isi = child ?? const SizedBox.shrink();
    return BannerKabar(
      navigatorKey: navigatorKey,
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
  static final _kendali = KendaliMaskot.bersama;

  late final NotifikasiProvider _notifikasi;
  late final AuthProvider _auth;

  late final GerakPesan _gerak = GerakPesan(
    this,
    saatTerbuka: _saatTerbuka,
    saatTertutup: _saatTertutup,
  );

  /// 9-R14: logo Splash terbang ke rumah maskot di Onboarding.
  late final AnimationController _terbang;
  Rect? _terbangDari;
  Rect? _terbangKe;
  double _wujudAwal = 1;

  /// Yang sedang tampil (bisa masih di tengah gerak menutup), dan isi
  /// sebelumnya selama kapsulnya berganti isi.
  _Isi? _isi;
  _Isi? _isiLama;
  Timer? _timer;

  /// Maskot melirik ke pesannya hanya selama membuka, lalu kembali ke tengah.
  bool _melirik = false;

  /// true = pesan ini pulang ke rumah yang terlihat, bukan ke tengah atas.
  bool _keRumah = false;

  ({int nomor, String teks, bool bukaNotifikasi})? _sapaan;
  int _nomorSapaan = 0;
  bool _nyala = true;

  /// Jarak geser ke atas yang dianggap "tutup" (selain kecepatan lemparan), dan
  /// sejauh apa kapsulnya mengikuti jari.
  static const _ambangGeser = 20.0;
  static const _geserMaks = 40.0;

  @override
  void initState() {
    super.initState();
    _terpasang = this;
    _gerak.mekar.addListener(_ikutiRumah);
    _terbang = AnimationController(vsync: this)..addListener(_ikutiTujuan);
    _auth = context.read<AuthProvider>()..addListener(_cek);
    _notifikasi = context.read<NotifikasiProvider>();
    _notifikasi
      ..pulauTerpasang = true
      ..addListener(_cek);
    _kendali
      ..saatDiketuk = _ketukMaskot
      ..addListener(_saatKendaliBerubah);
    // Antrean yang sudah berisi diperiksa setelah frame pertama (setState
    // tidak boleh dipanggil di initState).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cek();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _nyala = context.watch<PengaturanProvider?>()?.maskot ?? true;
    _pastikanKeluar();
  }

  @override
  void dispose() {
    if (identical(_terpasang, this)) _terpasang = null;
    // Timer dibatalkan agar tidak menggantung (juga di test).
    _timer?.cancel();
    _auth.removeListener(_cek);
    _notifikasi
      ..pulauTerpasang = false
      ..removeListener(_cek);
    _kendali
      ..removeListener(_saatKendaliBerubah)
      ..pulang(this);
    if (_kendali.saatDiketuk == _ketukMaskot) _kendali.saatDiketuk = null;
    _terbang.dispose();
    _gerak.dispose();
    super.dispose();
  }

  /// MediaQuery tanpa mendaftar, untuk dipakai di luar build.
  MediaQueryData? get _media =>
      context.getInheritedWidgetOfExactType<MediaQuery>()?.data;

  Rect get _tengahAtas {
    final media = _media;
    return LetakPesan.asalAtas(
      media?.size ?? Size.zero,
      media?.viewPadding ?? EdgeInsets.zero,
    );
  }

  /// true = maskot ikut tampil di pesannya.
  bool get _bermaskot => _nyala && !_kendali.tersembunyi;

  /// Maskot dinyalakan lagi, atau turnya selesai, selagi pesannya tampil: ia
  /// berada di pesan itu, jadi rumahnya kosong.
  void _pastikanKeluar() {
    if (_isi != null && _bermaskot) _kendali.keluar(this);
  }

  void _saatKendaliBerubah() {
    if (!mounted || _isi == null) return;
    _pastikanKeluar();
    setState(() {});
  }

  // ---- 9-R14: dari Splash ----

  /// Logo Splash di [dari] (koordinat layar) terbang mengecil ke rumah maskot di
  /// halaman berikutnya; [wujud] = bentuk terakhirnya (0 logo – 1 maskot). false
  /// = tidak diterima (gerak dikurangi atau maskot dimatikan), logonya tetap di
  /// Splash.
  bool terbangkan(Rect dari, {double wujud = 1}) {
    final lama = AppMotion.durasi(context, AppMotion.terbang);
    if (!_bermaskot || lama == Duration.zero || _isi != null) return false;
    _kendali.keluar(this);
    setState(() {
      _terbangDari = dari;
      _terbangKe = null;
      _wujudAwal = wujud;
    });
    _terbang
      ..duration = lama
      ..forward(from: 0).whenComplete(() {
        if (mounted) _selesaiTerbang(memantul: true);
      });
    return true;
  }

  /// Rumahnya baru ada setelah halaman berikutnya disusun.
  void _ikutiTujuan() => _terbangKe = _kendali.kotakRumah ?? _terbangKe;

  void _selesaiTerbang({bool memantul = false}) {
    if (_terbangDari == null) return;
    setState(() => _terbangDari = null);
    _kendali.pulang(this, memantul: memantul);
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

  /// Dipanggil setiap provider atau sapaan berubah: isi baru → tampil atau
  /// mengganti yang ada; tidak ada lagi → menutup.
  void _cek() {
    // Provider bisa memberi tahu di tengah fase build: tunda ke akhir frame.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _cek();
      });
      return;
    }
    final baru = _kandidat;
    final lama = _isi;
    if (baru == null) {
      if (lama != null) _tutup();
    } else if (lama == null) {
      _buka(baru);
    } else if (baru.kunci != lama.kunci) {
      _ganti(lama, baru);
    } else if (_gerak.menutup) {
      // Kabar yang sempat ditahan (dialog gabung) tampil lagi.
      _buka(baru);
    }
  }

  void _buka(_Isi isi) {
    _selesaiTerbang();
    final rumah = _bermaskot ? _kendali.kotakRumah : null;
    setState(() {
      _isi = isi;
      _isiLama = null;
      _melirik = true;
    });
    if (_bermaskot) _kendali.keluar(this);
    _gerak.buka(
      rumah ?? _tengahAtas,
      // Animasi mati → durasi 0: langsung penuh, lama tampilnya tetap.
      AppMotion.durasi(context, AppMotion.pulau),
    );
    _saatTampil(isi);
  }

  /// Kapsulnya meregang ke isi yang baru tanpa menutup dulu.
  void _ganti(_Isi lama, _Isi baru) {
    final lamanya = AppMotion.durasi(context, AppMotion.lamaMembal);
    setState(() {
      _isi = baru;
      _isiLama = lamanya == Duration.zero ? null : lama;
    });
    _gerak.gantiIsi(lamanya);
    if (_gerak.menutup) {
      _gerak.buka(_tengahAtas, AppMotion.durasi(context, AppMotion.pulau));
    }
    _saatTampil(baru);
    // Konfirmasi & sapaan yang disela sudah sempat terbaca: tidak diulang.
    if (lama.sapaan != null && lama.sapaan == _sapaan) _sapaan = null;
    final aksi = lama.aksi;
    if (aksi != null) _notifikasi.tutupAksi(aksi.nomor);
  }

  void _saatTampil(_Isi isi) {
    // 9-R2 (U5): lencana baru dirayakan dengan getar sekali TEPAT saat
    // kabarnya terlihat (setelah dialog gabung ditutup), sehingga tidak
    // dobel dengan getar gabung (peak–end rule).
    if (isi.kabar?.jenis == JenisNotifikasi.lencana) AppHaptik.berhasil();
    _timer?.cancel();
    _timer = Timer(
      isi.aksi == null ? BannerKabar.lamaTampil : AppMotion.pulauAksi,
      _habis,
    );
  }

  /// Waktunya habis atau digeser ke atas: antreannya maju, lalu [_cek] mengganti
  /// isinya atau menutup.
  void _habis() {
    _timer?.cancel();
    _timer = null;
    final isi = _isi;
    if (isi == null || _gerak.menutup) return;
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

  void _tutup() {
    if (_gerak.menutup) return;
    _timer?.cancel();
    _timer = null;
    final rumah = _bermaskot ? _kendali.kotakRumah : null;
    _keRumah = rumah != null;
    _gerak.tutup(
      rumah ?? _tengahAtas,
      AppMotion.durasi(context, AppMotion.pulauTutup),
    );
  }

  /// Selama pulang, rumahnya bisa ikut bergerak (halaman bergeser, tergulir).
  void _ikutiRumah() {
    if (!_gerak.menutup || !_keRumah) return;
    _gerak.asal = _kendali.kotakRumah ?? _gerak.asal;
  }

  void _saatTerbuka() {
    if (mounted && _melirik) setState(() => _melirik = false);
  }

  void _saatTertutup() {
    if (!mounted) return;
    setState(() => _isi = _isiLama = null);
    _kendali.pulang(this, memantul: _keRumah);
  }

  /// Ketuk = aksi yang sama dengan mengetuk item di layar Notifikasi.
  void _ketukKabar(Notifikasi kabar) {
    // Ketukan kedua selagi kapsulnya menutup tidak membuka halaman lagi.
    if (_notifikasi.kabarAktif?.id != kabar.id) return;
    final navigator = widget.navigatorKey.currentState;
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
    final buka = sapaan.bukaNotifikasi && !_notifikasi.layarNotifikasiTerbuka;
    _sapaan = null;
    _cek();
    if (buka) {
      widget.navigatorKey.currentState?.pushNamed(AppRoutes.notifikasi);
    }
  }

  // ---- Geser ----

  /// Pesan digeser: hanya bisa ke atas.
  void _geserPesan(DragUpdateDetails d) {
    if (_gerak.menutup) return;
    _gerak.geser.value = (_gerak.geser.value + d.delta.dy).clamp(
      -_geserMaks,
      0.0,
    );
  }

  void _lepasPesan(DragEndDetails d) {
    final geser = _gerak.geser.value;
    if (geser < -_ambangGeser || ((d.primaryVelocity ?? 0) < 0 && geser < 0)) {
      _habis();
    }
    _kembalikanPesan();
  }

  void _kembalikanPesan() =>
      _gerak.kembalikanGeser(AppMotion.durasi(context, AppMotion.sedang));

  // ---- Tampilan ----

  @override
  Widget build(BuildContext context) {
    final aman = MediaQuery.viewPaddingOf(context);
    final isi = _isi;
    final dari = _terbangDari;
    return Stack(
      children: [
        widget.child,
        if (dari != null)
          Positioned.fill(
            child: IgnorePointer(child: ExcludeSemantics(child: _logo(dari))),
          ),
        if (isi != null)
          Positioned.fill(
            child: RepaintBoundary(
              child: SusunanMaskot(
                gerak: _gerak,
                aman: aman,
                pesan: _pesan(isi, aman),
                maskot: _bermaskot ? _maskot(isi) : null,
              ),
            ),
          ),
      ],
    );
  }

  /// 9-R14: logo Splash dalam perjalanan ke rumahnya.
  Widget _logo(Rect dari) => AnimatedBuilder(
    animation: _terbang,
    builder: (context, _) {
      final maju = AppMotion.kurvaMelambat.transform(_terbang.value);
      final wujud = AppMotion.kurva.transform(_terbang.value);
      return Stack(
        children: [
          Positioned.fromRect(
            rect: Rect.lerp(dari, _terbangKe ?? dari, maju)!,
            child: MaskotSirkel(
              key: BannerKabar.kunciMaskot,
              wujud: lerpDouble(_wujudAwal, 1, wujud)!,
              alas: wujud,
            ),
          ),
        ],
      );
    },
  );

  Widget _maskot(_Isi isi) {
    final kabar = isi.kabar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: MaskotSirkel(
            key: BannerKabar.kunciMaskot,
            raut: isi.raut,
            rautAwal: RautMaskot.diam,
            lirik: _melirik ? const Offset(1, 0) : Offset.zero,
          ),
        ),
        if (kabar != null)
          Positioned(
            right: -_keluarIkon,
            bottom: -_keluarIkon,
            width: _ukuranIkon,
            height: _ukuranIkon,
            child: TandaPesan(
              child: FittedBox(
                child: IkonNotifikasi(kabar.jenis, ukuran: _ukuranIkon * 2),
              ),
            ),
          ),
      ],
    );
  }

  static const _ukuranIkon = 20.0;
  static const _keluarIkon = 2.0;

  Widget _pesan(_Isi isi, EdgeInsets aman) {
    final kapsul = KapsulPesan(
      gerak: _gerak,
      aman: aman,
      bermaskot: _bermaskot,
      isiLama: _isiLama == null ? null : _teks(_isiLama!),
      child: _teks(isi),
    );
    if (isi.aksi != null) {
      // Konfirmasi tidak menangkap sentuhan: tidak ada yang bisa ditekan.
      return IgnorePointer(key: BannerKabar.kunciAksi, child: kapsul);
    }
    return GestureDetector(
      key: isi.kabar == null ? BannerKabar.kunciSapaan : BannerKabar.kunciKartu,
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _aksiKetuk(isi),
      onVerticalDragStart: (_) => _gerak.geser.stop(),
      onVerticalDragUpdate: _geserPesan,
      onVerticalDragEnd: _lepasPesan,
      onVerticalDragCancel: _kembalikanPesan,
      child: kapsul,
    );
  }

  VoidCallback _aksiKetuk(_Isi isi) {
    final kabar = isi.kabar;
    return kabar == null ? _ketukSapaan : () => _ketukKabar(kabar);
  }

  Widget _teks(_Isi isi) {
    final kabar = isi.kabar;
    final aksi = isi.aksi;
    if (kabar != null) {
      return _IsiKabar(
        kabar: kabar,
        berikon: !_bermaskot,
        onTap: _aksiKetuk(isi),
      );
    }
    return aksi != null
        ? IsiPulauAksi(aksi.teks)
        : _IsiSapaan(teks: isi.sapaan!.teks, onTap: _aksiKetuk(isi));
  }
}

/// Isi kabar: dua baris pendeknya (9-E13): intinya tebal dan selalu utuh, lalu
/// tentang apa. Teks panjangnya di layar Notifikasi. Ikon jenisnya di sudut
/// maskot; tanpa maskot, di kiri teksnya ([berikon]).
class _IsiKabar extends StatelessWidget {
  const _IsiKabar({
    required this.kabar,
    required this.berikon,
    required this.onTap,
  });

  final Notifikasi kabar;
  final bool berikon;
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
          if (berikon) ...[
            IkonNotifikasi(kabar.jenis, ukuran: _ukuranIkon),
            const SizedBox(width: AppSizes.s),
          ],
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Intinya mengecil sedikit bila huruf sistem sangat besar,
                // tidak pernah terpotong.
                BarisPesan(
                  urutan: 0,
                  child: FittedBox(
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
                ),
                if (kabar.tentang.isNotEmpty)
                  BarisPesan(
                    urutan: 1,
                    child: Text(
                      kabar.tentang,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: warna),
                    ),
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
