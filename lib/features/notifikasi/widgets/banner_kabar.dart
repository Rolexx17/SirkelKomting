import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/notifikasi.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/gerak_pesan.dart';
import '../../../shared/widgets/kartu_maskot.dart';
import '../../../shared/widgets/kendali_maskot.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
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
/// mengganti isi kapsul yang sama tanpa menutupnya dulu.
///
/// 9-C21: semuanya bisa disentuh ([SentuhPesan]): ditekan, waktunya berhenti;
/// digeser atau dilempar ke atas, ia langsung pulang (yang mengantre tampil
/// setelahnya). Kabar yang ditarik ke bawah mekar menjadi kartu berisi teks
/// lengkapnya & satu tombol ke tujuannya; kartu tidak menutup sendiri.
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

  /// 9-C21: tombol di kartu kabar, dan area di luar kartunya.
  static const kunciTombol = ValueKey('tombol-kartu-kabar');
  static const kunciLuar = ValueKey('luar-kartu-kabar');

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

  RautMaskot get raut => switch (kabar?.jenis) {
    JenisNotifikasi.mentor => RautMaskot.bangga,
    JenisNotifikasi.lencana => RautMaskot.senang,
    null when !(sapaan?.bukaNotifikasi ?? false) => RautMaskot.senang,
    _ => RautMaskot.kabar,
  };
}

/// Publik agar Splash bisa menyerahkan logonya ([terbangkan]).
class BannerKabarState extends State<BannerKabar>
    with TickerProviderStateMixin {
  static BannerKabarState? _terpasang;
  static final _kendali = KendaliMaskot.bersama;

  late final NotifikasiProvider _notifikasi;
  late final AuthProvider _auth;

  late final GerakPesan _gerak = GerakPesan(this, saatTertutup: _saatTertutup);
  late final WaktuPesan _waktu = WaktuPesan(_habis);

  /// 9-R14: logo Splash terbang ke rumah maskot di Onboarding.
  late final AnimationController _terbang;
  Rect? _terbangDari;
  Rect? _terbangKe;
  double _wujudAwal = 1;

  /// Yang sedang tampil (bisa masih di tengah gerak menutup), dan isi
  /// sebelumnya selama kapsulnya berganti isi.
  _Isi? _isi;
  _Isi? _isiLama;

  /// 9-C21: true sejak pesannya digeser ke atas sampai ia pulang: yang mengantre
  /// menunggu, bukan mengganti isinya.
  bool _dipulangkan = false;

  /// true = pesan ini pulang ke rumah yang terlihat, bukan ke tengah atas.
  bool _keRumah = false;

  ({int nomor, String teks, bool bukaNotifikasi})? _sapaan;
  int _nomorSapaan = 0;
  bool _nyala = true;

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
    // 9-C21: pembaca layar butuh waktu untuk sampai ke pesannya.
    if (MediaQuery.maybeAccessibleNavigationOf(context) ?? false) {
      _waktu.tahan(PenahanWaktu.pembacaLayar);
    } else {
      _waktu.lanjutkan(PenahanWaktu.pembacaLayar);
    }
    _gerak.langsung =
        AppMotion.durasi(context, AppMotion.pulau) == Duration.zero;
    _pastikanKeluar();
  }

  @override
  void dispose() {
    if (identical(_terpasang, this)) _terpasang = null;
    // Waktunya dibatalkan agar tidak ada Timer yang menggantung (juga di test).
    _waktu.batal();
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
    if (_dipulangkan) return;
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
    });
    if (_bermaskot) _kendali.keluar(this);
    _gerak.buka(
      rumah ?? _tengahAtas,
      // Animasi mati → durasi 0: langsung penuh, lama tampilnya tetap.
      AppMotion.durasi(context, AppMotion.pulau),
      bermaskot: _bermaskot,
    );
    _saatTampil(isi);
  }

  /// Kapsulnya memekar ke isi yang baru tanpa menutup dulu.
  void _ganti(_Isi lama, _Isi baru) {
    final lamanya = AppMotion.durasi(context, AppMotion.gantiPesan);
    setState(() {
      _isi = baru;
      _isiLama = lamanya == Duration.zero ? null : lama;
    });
    _gerak.gantiIsi(lamanya);
    if (_gerak.menutup) {
      _gerak.buka(
        _tengahAtas,
        AppMotion.durasi(context, AppMotion.pulau),
        bermaskot: _bermaskot,
      );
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
    _waktu.mulai(
      isi.aksi == null ? BannerKabar.lamaTampil : AppMotion.pulauAksi,
    );
  }

  /// Digeser atau dilempar ke atas (juga oleh pembaca layar): langsung pulang,
  /// 1,25× lebih cepat. Yang mengantre tampil setelah maskotnya sampai.
  void _pulangkan() {
    final isi = _isi;
    if (isi == null || _gerak.menutup) return;
    _dipulangkan = true;
    _majukan(isi);
    _tutup(lama: AppMotion.pulauLempar);
  }

  /// Waktunya habis, atau kartunya ditutup dari luar: antreannya maju, lalu
  /// [_cek] mengganti isinya atau menutup.
  void _habis() {
    _waktu.batal();
    final isi = _isi;
    if (isi == null || _gerak.menutup) return;
    _majukan(isi);
  }

  /// Melepas [isi] dari antreannya.
  void _majukan(_Isi isi) {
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

  void _tutup({Duration lama = AppMotion.pulauTutup}) {
    if (_gerak.menutup) return;
    _waktu.batal();
    final rumah = _bermaskot ? _kendali.kotakRumah : null;
    _keRumah = rumah != null;
    _gerak.tutup(rumah ?? _tengahAtas, AppMotion.durasi(context, lama));
    // Kartunya (bila terbuka) tidak lagi menutupi halaman.
    if (mounted) setState(() {});
  }

  /// Selama pulang, rumahnya bisa ikut bergerak (halaman bergeser, tergulir).
  void _ikutiRumah() {
    if (!_gerak.menutup || !_keRumah) return;
    final rumah = _kendali.kotakRumah;
    if (rumah != null) _gerak.asal = rumah;
  }

  void _saatTertutup() {
    if (!mounted) return;
    setState(() => _isi = _isiLama = null);
    _kendali.pulang(this, memantul: _keRumah);
    if (!_dipulangkan) return;
    // Setelah frame ini, sehingga pesan berikutnya berangkat dari rumahnya.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dipulangkan = false;
      if (mounted) _cek();
    });
  }

  /// 9-C21: kabar ditarik ke bawah (atau dibuka pembaca layar) → kartu.
  void _mekarkan() {
    if (_gerak.menutup || _gerak.kartuTerbuka) return;
    AppHaptik.ringan();
    _waktu.tahan(PenahanWaktu.kartu);
    setState(_gerak.mekarkanKartu);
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
        // 9-C21: ketukan di luar kartu hanya menutupnya, tidak sampai ke halaman.
        if (isi != null && _gerak.kartuTerbuka)
          Positioned.fill(
            child: GestureDetector(
              key: BannerKabar.kunciLuar,
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _habis,
            ),
          ),
        if (isi != null)
          Positioned.fill(
            child: RepaintBoundary(
              child: SusunanMaskot(
                gerak: _gerak,
                aman: aman,
                pesan: _pesan(isi, aman),
                raut: _bermaskot ? isi.raut : null,
                kunciMaskot: BannerKabar.kunciMaskot,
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

  Widget _pesan(_Isi isi, EdgeInsets aman) {
    final lama = _isiLama;
    final kapsul = KapsulPesan(
      gerak: _gerak,
      aman: aman,
      bermaskot: _bermaskot,
      isiLama: lama == null ? null : _isiPesan(lama),
      isi: _isiPesan(isi),
    );
    return SentuhPesan(
      gerak: _gerak,
      saatDitekan: () => _waktu.tahan(PenahanWaktu.jari),
      saatDilepas: () =>
          _waktu.lanjutkan(PenahanWaktu.jari, minimal: AppMotion.sisaPesan),
      saatDitutup: _pulangkan,
      saatDitarik: isi.kabar == null ? null : _mekarkan,
      // Konfirmasi tidak punya tujuan, jadi tidak bisa diketuk.
      child: isi.aksi != null
          ? KeyedSubtree(key: BannerKabar.kunciAksi, child: kapsul)
          : GestureDetector(
              key: isi.kabar == null
                  ? BannerKabar.kunciSapaan
                  : BannerKabar.kunciKartu,
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _aksiKetuk(isi),
              child: kapsul,
            ),
    );
  }

  VoidCallback _aksiKetuk(_Isi isi) {
    final kabar = isi.kabar;
    return kabar == null ? _ketukSapaan : () => _ketukKabar(kabar);
  }

  IsiPesan _isiPesan(_Isi isi) {
    final kabar = isi.kabar;
    if (kabar != null) {
      return IsiPesan(
        teks: _IsiKabar(
          kabar: kabar,
          onTap: _aksiKetuk(isi),
          onTutup: _pulangkan,
          onLengkap: _gerak.kartuTerbuka ? null : _mekarkan,
        ),
        ikon: IkonPesan(ikon: ikonJenis(kabar.jenis)),
        duaBaris: kabar.tentang.isNotEmpty,
        kartu: _KartuKabar(kabar: kabar, onBuka: _aksiKetuk(isi)),
      );
    }
    final aksi = isi.aksi;
    if (aksi != null) {
      return IsiPesan(
        teks: IsiPulauAksi(aksi.teks, onTutup: _pulangkan),
        ikon: const IkonPesan(),
      );
    }
    final sapaan = isi.sapaan!;
    return IsiPesan(
      teks: _IsiSapaan(
        teks: sapaan.teks,
        onTap: _aksiKetuk(isi),
        onTutup: _pulangkan,
      ),
      ikon: IkonPesan(
        ikon: sapaan.bukaNotifikasi
            ? Icons.notifications_none
            : _auth.sudahMasuk
            ? null
            : Icons.waving_hand_outlined,
      ),
    );
  }
}

/// Isi kabar: dua baris pendeknya (9-E13): intinya tebal dan selalu utuh, lalu
/// tentang apa. Teks lengkapnya di kartunya & di layar Notifikasi.
class _IsiKabar extends StatelessWidget {
  const _IsiKabar({
    required this.kabar,
    required this.onTap,
    required this.onTutup,
    required this.onLengkap,
  });

  final Notifikasi kabar;
  final VoidCallback onTap;
  final VoidCallback onTutup;

  /// Membuka kartunya; null = sudah terbuka.
  final VoidCallback? onLengkap;

  @override
  Widget build(BuildContext context) {
    final teksPolos = kabar.teks.replaceAll(NotifikasiStrings.penandaTebal, '');
    final lengkap = onLengkap;
    // Pembaca layar langsung membacakan kabar (liveRegion) beserta teks lengkap,
    // dan bisa membuka kartunya tanpa menarik.
    return Semantics(
      container: true,
      liveRegion: true,
      button: true,
      label: NotifikasiStrings.labelBanner(teksPolos),
      onTap: onTap,
      onDismiss: onTutup,
      customSemanticsActions: lengkap == null
          ? null
          : {
              const CustomSemanticsAction(label: NotifikasiStrings.bacaLengkap):
                  lengkap,
            },
      excludeSemantics: true,
      child: TeksPesan(inti: kabar.inti, tentang: kabar.tentang),
    );
  }
}

/// 9-C21: kartu kabar: teks lengkapnya dan satu tombol ke tujuannya.
class _KartuKabar extends StatelessWidget {
  const _KartuKabar({required this.kabar, required this.onBuka});

  final Notifikasi kabar;
  final VoidCallback onBuka;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final warna = Theme.of(context).colorScheme.onSurface;
    return KartuMaskot(
      isi: Text.rich(
        TextSpan(
          children: NotifikasiScreen.uraiTebal(
            kabar.teks,
            const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        style: text.bodyMedium?.copyWith(color: warna),
      ),
      aksi: SizedBox(
        height: AppSizes.buttonHeight,
        child: KetukMengecil(
          child: FilledButton(
            key: BannerKabar.kunciTombol,
            onPressed: onBuka,
            child: Text(labelTujuan(kabar)),
          ),
        ),
      ),
    );
  }
}

/// Isi sapaan maskot; sama dengan konfirmasi, tetapi bisa diketuk.
class _IsiSapaan extends StatelessWidget {
  const _IsiSapaan({
    required this.teks,
    required this.onTap,
    required this.onTutup,
  });

  final String teks;
  final VoidCallback onTap;
  final VoidCallback onTutup;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    button: true,
    label: teks,
    onTap: onTap,
    onDismiss: onTutup,
    excludeSemantics: true,
    child: TeksPesan(inti: teks, maksBaris: 2),
  );
}
