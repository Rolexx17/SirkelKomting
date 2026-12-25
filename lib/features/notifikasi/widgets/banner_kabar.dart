import 'dart:async' show scheduleMicrotask;
import 'dart:math' show Random;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/suara.dart';
import '../../../data/models/notifikasi.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/gerak_pesan.dart';
import '../../../shared/widgets/kartu_maskot.dart';
import '../../../shared/widgets/kendali_maskot.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/luar_kartu.dart';
import '../../../shared/widgets/maskot_sirkel.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../shared/widgets/susunan_maskot.dart';
import '../../../shared/widgets/ukuran_halus.dart';
import '../../../state/auth_provider.dart';
import '../../../state/notifikasi_provider.dart';
import '../../../state/pengaturan_provider.dart';
import '../../maskot/fakta_maskot.dart';
import '../../maskot/jadwal_fakta.dart';
import '../../maskot/maskot_strings.dart';
import '../../maskot/pintasan_maskot.dart';
import '../notifikasi_screen.dart';
import '../notifikasi_strings.dart';

/// 9-C16: semua pesan maskot Sirkel, dipasang sekali lewat
/// `MaterialApp.builder` di atas Navigator. Maskotnya sendiri tinggal di setiap
/// halaman (RumahMaskot); saat ada pesan ia melompat keluar dan pesannya memekar
/// di atas layar, di bawah area aman ([SusunanMaskot], [TahapPesan]). Satu
/// tempat untuk empat jenis pesan, menurut urutan prioritasnya:
///
/// 1. kabar notifikasi baru ([NotifikasiProvider.kabarAktif]), [lamaTampil];
///    diketuk ia membuka tujuannya (9-C1);
/// 2. konfirmasi singkat ([PulauAksi]), [AppMotion.pulauAksi] (9-C9);
/// 3. sapaan saat maskotnya diketuk: pintasan halamannya (9-E14) sebagai PANEL,
///    atau satu kalimat bila tidak ada; dan sapaan otomatis (9-J14),
///    [AppMotion.sapaan]. Tawaran avatar untuk akun baru (9-R24) memakai panel
///    yang sama;
/// 4. fakta acak saat layarnya didiamkan ([JadwalFakta], 9-J20),
///    [AppMotion.fakta]. Kartunya punya tombol untuk fakta berikutnya.
///
/// Hanya satu yang tampil pada satu waktu; yang lain menunggu. Pesan berikutnya
/// mengganti isi kapsul yang sama tanpa menutupnya dulu.
///
/// 9-C26: satu pengecualian: kabar yang diakibatkan aksi pengguna (lencana karena
/// menyimpan materi) menunggu konfirmasi aksinya selesai tampil. Dasar: urutan
/// sebab–akibat — "Materi disimpan" menjelaskan mengapa lencananya datang.
///
/// 9-C21: semuanya bisa disentuh ([SentuhPesan]): ditekan, waktunya berhenti;
/// digeser atau dilempar ke atas, ia langsung pulang (yang mengantre tampil
/// setelahnya). Kabar yang ditarik ke bawah mekar menjadi kartu berisi teks
/// lengkapnya & satu tombol ke tujuannya; kartu tidak menutup sendiri.
///
/// 9-J14: panel pintasan adalah kartu yang sama, langsung mekar saat maskotnya
/// diketuk. Kabar & konfirmasi yang datang selama kartu mana pun terbuka menunggu
/// sampai kartunya ditutup. 9-C22: tombol kembali menutup kartunya lebih dulu.
/// 9-C24: menggulir halaman di luar kartu juga menutupnya, dalam sentuhan yang
/// sama ([LuarKartu]).
///
/// 9-J23: suaranya mengikuti geraknya ([SaatPesan]): maskot melompat, kapsul
/// melebar, kapsul menyusut, dan maskot mendarat di rumahnya. Hanya kabar yang
/// bernada, tepat saat ikonnya muncul. 9-J24: dari kapsul judul maskotnya tidak
/// melompat, jadi hanya kapsulnya yang berbunyi. Dasar: umpan balik multisensori
/// yang sinkron — bunyi yang datang bersama geraknya terasa berasal dari gerak
/// itu.
///
/// 9-J24: bila rumahnya di kapsul judul yang sedang tampil (KapsulJudul),
/// kapsul itu sendiri yang menjadi pesan, lalu kembali menjadi judul. Bentuk
/// pulangnya mengikuti rumah yang aktif saat itu, juga bila berganti di tengah
/// geraknya ([_ikutiRumah]).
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

  _Isi.aksi(({int nomor, String teks, bool hati}) this.aksi)
    : kabar = null,
      sapaan = null,
      kunci = 'aksi-${aksi.nomor}';

  _Isi.sapaan(_Sapaan this.sapaan)
    : kabar = null,
      aksi = null,
      kunci = 'sapaan-${sapaan.nomor}';

  final Notifikasi? kabar;
  final ({int nomor, String teks, bool hati})? aksi;
  final _Sapaan? sapaan;
  final String kunci;

  RautMaskot get raut => switch (kabar?.jenis) {
    JenisNotifikasi.mentor => RautMaskot.bangga,
    JenisNotifikasi.lencana => RautMaskot.senang,
    null => sapaan?.pintasan.raut ?? RautMaskot.senang,
    _ => RautMaskot.kabar,
  };

  /// 9-R16: tanda di kepala maskotnya.
  EfekMaskot? get efek => aksi?.hati ?? false ? EfekMaskot.hati : null;

  /// true = punya kartu: teks lengkap kabar atau faktanya, atau panel
  /// pintasannya.
  bool get berkartu =>
      kabar != null ||
      fakta != null ||
      (sapaan?.pintasan.aksi.isNotEmpty ?? false);

  FaktaMaskot? get fakta => sapaan?.fakta;
}

/// Yang dikatakan maskotnya sendiri: panel pintasan atau satu kalimat.
@immutable
class _Sapaan {
  const _Sapaan({
    required this.nomor,
    required this.pintasan,
    this.sumber,
    this.bukaNotifikasi = false,
    this.otomatis = false,
  }) : fakta = null;

  /// 9-J20: fakta acak, selalu tanpa diketuk.
  _Sapaan.fakta(FaktaMaskot this.fakta, {required this.nomor})
    : pintasan = PintasanMaskot(fakta.ringkas),
      sumber = null,
      bukaNotifikasi = false,
      otomatis = true;

  final int nomor;
  final PintasanMaskot pintasan;

  /// Halaman yang menjalankan aksinya.
  final SumberPintasan? sumber;

  /// true = tanpa pintasan, dan ketukannya membuka Notifikasi.
  final bool bukaNotifikasi;

  /// 9-J14: disampaikan tanpa diketuk.
  final bool otomatis;

  /// 9-J20: tidak null = fakta acak, dengan prioritas paling rendah.
  final FaktaMaskot? fakta;
}

/// 9-C22: tombol atau gestur kembali Android selama kartu terbuka.
///
/// Lapisan pesan berada di atas Navigator, jadi PopScope di dalamnya tidak punya
/// route. Penahan ini didaftarkan langsung ke route teratas dengan cara yang sama
/// seperti PopScope (ModalRoute.registerPopEntry): route itu tidak bisa ditutup
/// selama kartunya terbuka, dan Flutter memberi tahu Android bahwa tombol
/// kembalinya ditangani aplikasi (juga gestur kembali prediktif).
class _PenahanKembali extends PopEntry<Object?> {
  _PenahanKembali(this.saatKembali);

  final VoidCallback saatKembali;

  /// Selalu false: selama terdaftar, route-nya tidak boleh ditutup.
  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier(false);

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (!didPop) saatKembali();
  }

  void dispose() => canPopNotifier.dispose();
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
    saatTertutup: _saatTertutup,
    saatLewat: _bunyikan,
  );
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

  /// true = pesan ini pulang ke rumah yang terlihat, bukan ke tengah atas; dan
  /// true bila ia digeser atau dilempar ke sana.
  bool _keRumah = false;
  bool _dilempar = false;

  /// 9-C28: ukuran layar tempat rumah tujuannya terakhir dibaca.
  Size? _layarPulang;

  /// 9-C26: kabar karena aksi yang rangkaian kejadiannya sudah selesai, jadi
  /// konfirmasinya (bila ada) sudah masuk.
  String? _kabarSiap;

  /// 9-J23: kabar yang sedang ditahan dialog setelah sempat tampil, dan true
  /// selama ia menghilang atau tampil lagi: keduanya tanpa suara.
  String? _kabarDitahan;
  bool _diam = false;

  _Sapaan? _sapaan;
  int _nomorSapaan = 0;

  /// 9-R24: tawaran yang menunggu maskotnya bebas; null = tidak ada.
  PintasanMaskot? _tawaran;
  bool _nyala = true;

  /// 9-J20: fakta acak, dan kapan ia disampaikan.
  final Random _acak = JadwalFakta.pengacak();
  late final _kocokan = KocokanFakta(_acak);
  late final _jadwalFakta = JadwalFakta(
    sampaikan: _sampaikanFakta,
    acak: _acak,
  );

  @override
  void initState() {
    super.initState();
    _terpasang = this;
    _gerak.mekar.addListener(_ikutiRumah);
    _terbang = AnimationController(vsync: this)..addListener(_ikutiTujuan);
    _auth = context.read<AuthProvider>()..addListener(_saatAkunBerubah);
    _notifikasi = context.read<NotifikasiProvider>();
    _notifikasi
      ..pulauTerpasang = true
      ..addListener(_cek);
    _kendali
      ..saatDiketuk = _ketukMaskot
      ..saatMenyapa = _sapaSendiri
      ..saatMenawarkan = _terimaTawaran
      ..tutupKartu = _tutupKartu
      ..addListener(_saatKendaliBerubah);
    if (_auth.sudahMasuk) _jadwalFakta.mulai();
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
    _jadwalFakta.berhenti();
    _auth.removeListener(_saatAkunBerubah);
    _notifikasi
      ..pulauTerpasang = false
      ..removeListener(_cek);
    _kendali
      ..removeListener(_saatKendaliBerubah)
      ..aturPesan(null, lama: _gerak)
      ..pulang(this);
    if (_kendali.saatDiketuk == _ketukMaskot) _kendali.saatDiketuk = null;
    if (_kendali.saatMenyapa == _sapaSendiri) _kendali.saatMenyapa = null;
    if (_kendali.saatMenawarkan == _terimaTawaran) {
      _kendali.saatMenawarkan = null;
    }
    if (_kendali.tutupKartu == _tutupKartu) _kendali.tutupKartu = null;
    _lepasPenahan();
    _penahan.dispose();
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
    // Turnya baru hilang dari layar, atau pesan sebelumnya baru pulang.
    if (_tawaran != null) scheduleMicrotask(_cobaTawaran);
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
        if (!mounted) return;
        // 9-R25: masih terbang = tidak disela pesan lain.
        if (_terbangDari != null) Suara.putar(NadaSuara.muncul);
        _selesaiTerbang(memantul: true);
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
    final aksi = _notifikasi.aksiAktif;
    // 9-C26: kabar yang sudah tampil tidak disela lagi, agar tidak terlihat dua
    // kali.
    final menunggu =
        kabar != null &&
        aksi != null &&
        _notifikasi.kabarKarenaAksi(kabar.id) &&
        _isi?.kabar?.id != kabar.id;
    if (kabar != null && !menunggu) return _Isi.kabar(kabar);
    if (aksi != null) return _Isi.aksi(aksi);
    final sapaan = _sapaan;
    return sapaan == null ? null : _Isi.sapaan(sapaan);
  }

  /// 9-J14: setelah keluar, akun berikutnya belum pernah disapa. 9-J20: fakta
  /// pertamanya dihitung sejak ia masuk.
  void _saatAkunBerubah() {
    if (_auth.sudahMasuk) {
      _jadwalFakta.mulai();
    } else {
      _kendali.sudahDisapa.clear();
      _jadwalFakta.berhenti();
      _tawaran = null;
    }
    _cek();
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
    // 9-J14: panel pintasan yang terbuka tidak disela; yang datang menunggu.
    final sapaan = lama?.sapaan;
    if (sapaan != null && sapaan == _sapaan && _gerak.kartuTerbuka) return;
    if (_tungguKonfirmasi(baru)) return;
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

  /// 9-C26: lencana dicatat begitu simpanannya berubah, sesaat sebelum
  /// konfirmasinya dikirim di rangkaian kejadian yang sama. Kabarnya baru
  /// diputuskan setelah rangkaian itu selesai (microtask, belum ada frame), jadi
  /// urutan masuknya tidak berpengaruh.
  bool _tungguKonfirmasi(_Isi? baru) {
    final id = baru?.kabar?.id;
    if (id == null ||
        id == _kabarSiap ||
        id == _isi?.kabar?.id ||
        !_notifikasi.kabarKarenaAksi(id)) {
      return false;
    }
    scheduleMicrotask(() {
      if (!mounted) return;
      _kabarSiap = id;
      _cek();
    });
    return true;
  }

  void _buka(_Isi isi) {
    _selesaiTerbang();
    final rumah = _bermaskot ? _kendali.kotakRumah : null;
    // Dibaca sebelum maskotnya keluar, karena setelah itu kapsulnya kosong.
    final kapsul = _bermaskot ? AsalKapsul.kini() : null;
    setState(() {
      _isi = isi;
      _isiLama = null;
    });
    if (_bermaskot) _kendali.keluar(this);
    _aturDiam(isi);
    _bukaGerak(
      isi,
      rumah ?? _tengahAtas,
      kapsul: kapsul,
      kartu: isi.sapaan != null && isi.berkartu && !isi.sapaan!.otomatis,
    );
  }

  /// Animasi mati → durasi 0: langsung penuh, lama tampilnya tetap.
  void _bukaGerak(
    _Isi isi,
    Rect dari, {
    AsalKapsul? kapsul,
    bool kartu = false,
  }) {
    final lama = AppMotion.durasi(
      context,
      GerakPesan.lamaBuka(kapsul: _gerak.akanDariKapsul(kapsul)),
    );
    _gerak.buka(
      dari,
      lama,
      bermaskot: _bermaskot,
      kartu: kartu,
      kapsul: kapsul,
      jarakAtas: kapsul == null
          ? LetakPesan.jarakAtas
          : kapsul.kotak.top - (_media?.viewPadding.top ?? 0),
    );
    _kendali.aturPesan(_gerak);
    _saatTampil(isi, lama);
  }

  /// Kapsulnya memekar ke isi yang baru tanpa menutup dulu.
  void _ganti(_Isi lama, _Isi baru) {
    final lamanya = AppMotion.durasi(context, AppMotion.gantiPesan);
    setState(() {
      _isi = baru;
      _isiLama = lamanya == Duration.zero ? null : lama;
    });
    _aturDiam(baru);
    // 9-J23: yang berbalik arah dari menutup dibunyikan gerak membukanya.
    if (!_gerak.menutup && !_diam) {
      Suara.putar(baru.kabar != null ? NadaSuara.kabar : NadaSuara.lompat);
    }
    _gerak.gantiIsi(lamanya);
    if (_gerak.menutup) {
      _bukaGerak(baru, _tengahAtas);
    } else {
      _saatTampil(baru, lamanya);
    }
    // Konfirmasi & sapaan yang disela sudah sempat terbaca: tidak diulang.
    if (lama.sapaan != null && lama.sapaan == _sapaan) _sapaan = null;
    if (lama.fakta != null) _jadwalFakta.selesai();
    final aksi = lama.aksi;
    if (aksi != null) _notifikasi.tutupAksi(aksi.nomor);
  }

  /// [gerak] = lama gerak yang menampilkannya.
  void _saatTampil(_Isi isi, Duration gerak) {
    // 9-R2 (U5): lencana baru dirayakan dengan getar sekali TEPAT saat
    // kabarnya terlihat (setelah dialog gabung ditutup), sehingga tidak
    // dobel dengan getar gabung (peak–end rule).
    if (isi.kabar?.jenis == JenisNotifikasi.lencana) AppHaptik.berhasil();
    final tampil = isi.aksi != null
        ? AppMotion.pulauAksi
        : isi.fakta != null
        ? AppMotion.fakta
        : isi.sapaan?.otomatis ?? false
        ? AppMotion.sapaan
        : BannerKabar.lamaTampil;
    // 9-J25: geraknya melambat, waktu membacanya tidak berkurang.
    _waktu.mulai(tampil + AppMotion.selisihMaskot(gerak));
    if (_gerak.kartuTerbuka) _waktu.tahan(PenahanWaktu.kartu);
    _aturPenahan();
  }

  /// 9-J23: kabar yang tampil lagi setelah ditahan dialog tidak berbunyi lagi.
  void _aturDiam(_Isi isi) {
    final kabar = isi.kabar;
    _diam = kabar != null && kabar.id == _kabarDitahan;
    if (_diam) _kabarDitahan = null;
  }

  /// 9-J23: paling banyak satu suara per frame. Bila beberapa saat terlewati
  /// sekaligus (mode Kurangi, frame yang terlambat), yang terpenting yang
  /// berbunyi.
  void _bunyikan(List<SaatPesan> lewat) {
    if (_diam) return;
    final nada = lewat.contains(SaatPesan.ikon) && _isi?.kabar != null
        ? NadaSuara.kabar
        : lewat.contains(SaatPesan.melebar)
        ? NadaSuara.buka
        : lewat.contains(SaatPesan.lompat)
        ? NadaSuara.lompat
        : lewat.contains(SaatPesan.menyusut)
        ? NadaSuara.tutup
        : lewat.contains(SaatPesan.sampai) && _keRumah
        ? NadaSuara.mendarat
        : null;
    if (nada != null) Suara.putar(nada);
  }

  // ---- 9-C22: tombol kembali ----

  late final _penahan = _PenahanKembali(_saatKembali);

  /// Route yang sedang ditahan; null = kartunya tertutup.
  ModalRoute<Object?>? _ruteDitahan;

  /// Memasang penahan di route teratas selama kartunya terbuka, dan melepasnya
  /// begitu mulai menutup.
  void _aturPenahan() {
    final terbuka = _isi != null && _gerak.kartuTerbuka;
    _kendali.kartuTerbuka = terbuka;
    if (!terbuka) {
      _lepasPenahan();
      return;
    }
    Route<Object?>? teratas;
    widget.navigatorKey.currentState?.popUntil((rute) {
      teratas = rute;
      return true;
    });
    final rute = teratas;
    if (identical(rute, _ruteDitahan)) return;
    _lepasPenahan(terbuka: true);
    if (rute is ModalRoute<Object?>) {
      _ruteDitahan = rute..registerPopEntry(_penahan);
    }
  }

  void _lepasPenahan({bool terbuka = false}) {
    if (!terbuka) _kendali.kartuTerbuka = false;
    _ruteDitahan?.unregisterPopEntry(_penahan);
    _ruteDitahan = null;
  }

  /// Ditunda sampai semua PopScope halaman itu selesai diberi tahu: mereka
  /// mengabaikannya karena [KendaliMaskot.kartuTerbuka] masih true.
  void _saatKembali() => scheduleMicrotask(() {
    if (mounted) _habis();
  });

  /// Halaman lain bisa terbuka sendiri di atasnya (dari Timer): penahannya ikut
  /// pindah ke route teratas yang baru.
  bool _saatNavigasi(NavigationNotification _) {
    if (_gerak.kartuTerbuka) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _aturPenahan();
      });
    }
    return false;
  }

  /// Digeser atau dilempar ke atas (juga oleh pembaca layar): langsung pulang,
  /// lebih cepat. Yang mengantre tampil setelah maskotnya sampai.
  void _pulangkan() {
    final isi = _isi;
    if (isi == null || _gerak.menutup) return;
    _dipulangkan = true;
    _majukan(isi);
    _tutup(dilempar: true);
  }

  /// 9-C30: kartu atau panel yang terbuka menutup; pesan lain tetap.
  void _tutupKartu() {
    if (_gerak.kartuTerbuka) _habis();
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
      if (isi.fakta != null) _jadwalFakta.selesai(digeser: _dipulangkan);
      _cek();
    }
  }

  void _tutup({bool dilempar = false}) {
    if (_gerak.menutup) return;
    _waktu.batal();
    // 9-J23: kabar yang hanya ditahan dialog akan kembali.
    final kabar = _isi?.kabar;
    _diam = kabar != null && _notifikasi.kabarDitahan;
    if (_diam) _kabarDitahan = kabar?.id;
    final rumah = _bermaskot ? _kendali.kotakRumah : null;
    final kapsul = _bermaskot ? AsalKapsul.kini() : null;
    _keRumah = rumah != null;
    _dilempar = dilempar;
    _layarPulang = _media?.size;
    _gerak.tutup(rumah ?? _tengahAtas, _lamaPulang(kapsul), kapsul: kapsul);
    _aturPenahan();
    // Kartunya (bila terbuka) tidak lagi menutupi halaman.
    if (mounted) setState(() {});
  }

  Duration _lamaPulang(AsalKapsul? kapsul) => AppMotion.durasi(
    context,
    GerakPesan.lamaTutup(kapsul: kapsul != null, dilempar: _dilempar),
  );

  /// Selama pulang, rumahnya bisa ikut bergerak (halaman bergeser, tergulir).
  /// 9-C28: HP diputar → rumahnya pindah (rail ↔ judul), jadi didekati bertahap.
  /// 9-J24: rumahnya masuk atau keluar dari kapsul judul (digulir, pindah tab
  /// atau halaman) → bentuk pulangnya ikut berganti, dari bentuk saat itu.
  void _ikutiRumah() {
    if (!_gerak.menutup || !_keRumah || _gerak.mekar.isCompleted) return;
    final rumah = _kendali.kotakRumah;
    final tujuan = _gerak.kapsul?.pemilik;
    if (rumah == null) {
      // Halamannya hanya tertutup dialog → tetap ke sana; kapsulnya sudah tidak
      // ada → tengah atas.
      if (tujuan != null && tujuan.kotakKapsul == null) {
        _keRumah = false;
        _gerak.alihkanPulang(_tengahAtas, _lamaPulang(null));
      }
      return;
    }
    final layar = _media?.size;
    final kapsul = _kendali.kapsulRumah;
    final kotak = kapsul?.kotakKapsul;
    if (!identical(kapsul, tujuan) ||
        (kapsul != null && layar != _layarPulang)) {
      _layarPulang = layar;
      final baru = AsalKapsul.kini();
      _gerak.alihkanPulang(rumah, _lamaPulang(baru), kapsul: baru);
    } else if (kotak != null) {
      _gerak.geserKapsul(rumah, kotak);
    } else if (layar == _layarPulang) {
      _gerak.asal = rumah;
    } else {
      _layarPulang = layar;
      _gerak.alihkanAsal(rumah);
    }
  }

  void _saatTertutup() {
    if (!mounted) return;
    setState(() => _isi = _isiLama = null);
    _kendali
      ..aturPesan(null, lama: _gerak)
      // 9-J24: kapsulnya sudah menjadi judul lagi, tidak ada yang mendarat.
      ..pulang(this, memantul: _keRumah && !_gerak.pulangKeKapsul);
    if (!_dipulangkan) return;
    // Setelah frame ini, sehingga pesan berikutnya berangkat dari rumahnya.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dipulangkan = false;
      if (!mounted) return;
      _cek();
      _cobaTawaran();
    });
  }

  /// 9-C21: kabar ditarik ke bawah (atau dibuka pembaca layar) → kartu. 9-J14:
  /// sapaan otomatis yang punya pintasan juga.
  void _mekarkan() {
    if (_gerak.menutup || _gerak.kartuTerbuka) return;
    AppHaptik.ringan();
    _waktu.tahan(PenahanWaktu.kartu);
    setState(_gerak.mekarkanKartu);
    _aturPenahan();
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

  /// Maskot diketuk: pintasan halamannya, atau sapaan selama
  /// [BannerKabar.lamaTampil].
  void _ketukMaskot() {
    if (_isi != null || _terbangDari != null) return;
    AppHaptik.ringan();
    final rumah = _kendali.rumahAktif;
    final sumber = _auth.sudahMasuk ? rumah?.sumberPintasan : null;
    _sapaan = sumber == null
        ? _sapaanUmum(rumah?.namaLayar)
        : _Sapaan(
            nomor: ++_nomorSapaan,
            pintasan: sumber.hitung(),
            sumber: sumber,
          );
    _cek();
  }

  /// Sapaan halaman tanpa pintasan: sesuai layarnya, atau jumlah kabar yang
  /// belum dibaca.
  _Sapaan _sapaanUmum(String? rute) {
    final masuk = _auth.sudahMasuk;
    final belum = masuk ? _notifikasi.jumlahBelumDibaca : 0;
    final layar = masuk ? sapaanLayar(rute, belumDibaca: belum) : null;
    final hitung = layar == null && belum > 0;
    return _Sapaan(
      nomor: ++_nomorSapaan,
      pintasan: PintasanMaskot(
        layar ??
            (!masuk
                ? NotifikasiStrings.sapaanMaskot
                : hitung
                ? NotifikasiStrings.kabarBelumDibaca(belum)
                : NotifikasiStrings.semuaSudahDibaca),
        ikon: hitung ? Icons.notifications_none : Icons.waving_hand_outlined,
        raut: hitung ? RautMaskot.kabar : RautMaskot.senang,
      ),
      bukaNotifikasi: hitung,
    );
  }

  /// 9-J14: sapaan otomatis dari halaman [sumber]; false = sekarang belum boleh.
  /// Ia tidak pernah mengganti atau mengantre di belakang pesan lain, kecuali
  /// fakta acak yang kartunya belum dibuka (9-J20).
  bool _sapaSendiri(PintasanMaskot pintasan, SumberPintasan sumber) {
    if (!_bolehMenyapa(menyelaFakta: true)) return false;
    _sapaan = _Sapaan(
      nomor: ++_nomorSapaan,
      pintasan: pintasan,
      sumber: sumber,
      otomatis: true,
    );
    _cek();
    return true;
  }

  /// 9-R24: tawaran datang; ditiadakan bila maskotnya dimatikan.
  void _terimaTawaran(PintasanMaskot tawaran) {
    if (!_nyala) return;
    _tawaran = tawaran;
    _cobaTawaran();
  }

  /// Panelnya langsung terbuka, seperti maskot yang diketuk. Selama rumahnya
  /// belum terlihat atau ada pesan lain, ia menunggu ([_saatKendaliBerubah]).
  void _cobaTawaran() {
    final tawaran = _tawaran;
    if (!mounted || tawaran == null) return;
    final sumber = _kendali.rumahAktif?.sumberPintasan;
    if (sumber == null ||
        _isi != null ||
        _kandidat != null ||
        _terbangDari != null ||
        _dipulangkan ||
        _notifikasi.kabarDitahan ||
        !_auth.sudahMasuk ||
        !_bermaskot ||
        _kendali.kotakRumah == null) {
      return;
    }
    _tawaran = null;
    _sapaan = _Sapaan(nomor: ++_nomorSapaan, pintasan: tawaran, sumber: sumber);
    _cek();
  }

  /// 9-J20: satu fakta acak di halaman yang sedang didiamkan; false = sekarang
  /// belum boleh. Prioritasnya terendah.
  bool _sampaikanFakta() {
    if (!_bolehMenyapa() ||
        !FaktaMaskot.layar.contains(_kendali.rumahAktif?.namaLayar)) {
      return false;
    }
    _sapaan = _faktaBerikutnya();
    _cek();
    return true;
  }

  _Sapaan _faktaBerikutnya() =>
      _Sapaan.fakta(_kocokan.ambil(), nomor: ++_nomorSapaan);

  /// 9-J20: "Satu lagi": fakta berikutnya di kartu yang sama, tanpa menutupnya.
  void _satuLagi(_Sapaan sapaan) {
    if (_sapaan != sapaan || _gerak.menutup || !_gerak.kartuTerbuka) return;
    final lamanya = AppMotion.durasi(context, AppMotion.gantiPesan);
    final baru = _sapaan = _faktaBerikutnya();
    setState(() {
      _isiLama = lamanya == Duration.zero ? null : _isi;
      _isi = _Isi.sapaan(baru);
    });
    Suara.putar(NadaSuara.lompat);
    _gerak.gantiIsi(lamanya, kartuTetap: true);
  }

  /// true = maskotnya boleh berbicara tanpa diketuk. [menyelaFakta] = juga saat
  /// yang tampil hanya fakta acak.
  bool _bolehMenyapa({bool menyelaFakta = false}) {
    final media = _media;
    final kandidat = _kandidat;
    final sepi = _isi == null && kandidat == null;
    final hanyaFakta =
        menyelaFakta &&
        _isi?.fakta != null &&
        kandidat?.fakta != null &&
        !_gerak.kartuTerbuka;
    return mounted &&
        (sepi || hanyaFakta) &&
        _terbangDari == null &&
        !_dipulangkan &&
        !_notifikasi.kabarDitahan &&
        _auth.sudahMasuk &&
        // Akun baru: setelah turnya selesai.
        !_auth.akunBaru &&
        _bermaskot &&
        (context.read<PengaturanProvider?>()?.sapaanMaskot ?? true) &&
        // null juga saat tertutup dialog, sheet, Drawer, atau tur.
        _kendali.kotakRumah != null &&
        media != null &&
        media.viewInsets.bottom == 0 &&
        !media.accessibleNavigation;
  }

  /// 9-J14: tombol di panel: dijalankan setelah kartunya mulai menutup.
  void _pilihAksi(_Sapaan sapaan, AksiPintasan aksi) {
    if (_sapaan != sapaan || _gerak.menutup) return;
    _habis();
    sapaan.sumber?.jalankan(aksi.tujuan);
  }

  void _ketukSapaan() {
    final sapaan = _sapaan;
    if (sapaan == null || _isi?.sapaan != sapaan) return;
    // Sapaan otomatis yang diketuk membuka panelnya; panel yang sudah terbuka
    // hanya punya tombol-tombolnya.
    if (_isi!.berkartu) {
      _mekarkan();
      return;
    }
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
        NotificationListener<NavigationNotification>(
          onNotification: _saatNavigasi,
          // 9-R16: satu pendengar gulir untuk mata maskot di semua halaman.
          child: NotificationListener<ScrollNotification>(
            onNotification: _kendali.pantauGulir,
            child: widget.child,
          ),
        ),
        if (dari != null)
          Positioned.fill(
            child: IgnorePointer(child: ExcludeSemantics(child: _logo(dari))),
          ),
        // 9-C21: ketukan di luar kartu hanya menutupnya, tidak sampai ke halaman.
        // 9-C24: geserannya menutup kartu sambil menggulir halaman.
        if (isi != null && _gerak.kartuTerbuka)
          Positioned.fill(
            child: LuarKartu(
              key: BannerKabar.kunciLuar,
              saatDiketuk: _habis,
              saatDigeser: _habis,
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
                efek: isi.efek,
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
          _waktu.lanjutkan(PenahanWaktu.jari, minimal: _gerak.sisaDilepas),
      saatDitutup: _pulangkan,
      saatDitarik: isi.berkartu ? _mekarkan : null,
      bermaskot: _bermaskot,
      // Konfirmasi tidak punya tujuan, jadi tidak bisa diketuk.
      child: isi.aksi != null
          ? KeyedSubtree(key: BannerKabar.kunciAksi, child: kapsul)
          : GestureDetector(
              key: isi.kabar == null
                  ? BannerKabar.kunciSapaan
                  : BannerKabar.kunciKartu,
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (detail) {
                // 9-R16: wajahnya di kartu boleh diketuk-ketuk; tujuannya sudah
                // punya tombol sendiri di sana.
                if (_bermaskot &&
                    _gerak.kartuTerbuka &&
                    _gerak.diWajah(detail.globalPosition)) {
                  return;
                }
                _aksiKetuk(isi)();
              },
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
    final pintasan = sapaan.pintasan;
    final fakta = sapaan.fakta;
    return IsiPesan(
      teks: _IsiSapaan(
        teks: pintasan.kalimat,
        // Panel yang terbuka: yang bisa diketuk hanya tombol-tombolnya.
        onTap: isi.berkartu && _gerak.kartuTerbuka ? null : _aksiKetuk(isi),
        onTutup: _pulangkan,
      ),
      ikon: IkonPesan(ikon: pintasan.ikon),
      kartu: fakta != null
          ? _KartuFakta(fakta: fakta, onLagi: () => _satuLagi(sapaan))
          : isi.berkartu
          ? _PanelPintasan(
              aksi: pintasan.aksi,
              onPilih: (aksi) => _pilihAksi(sapaan, aksi),
            )
          : null,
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

/// 9-J20: kartu fakta: teks lengkapnya dan "Satu lagi", yang mengganti isinya di
/// kartu yang sama; tingginya mengikuti dengan halus.
class _KartuFakta extends StatelessWidget {
  const _KartuFakta({required this.fakta, required this.onLagi});

  final FaktaMaskot fakta;
  final VoidCallback onLagi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KartuMaskot(
      isi: UkuranHalus(
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          // Yang lama langsung pergi, jadi dua teks tidak pernah bertumpuk.
          layoutBuilder: (kini, _) => kini ?? const SizedBox.shrink(),
          child: SizedBox(
            key: ValueKey(fakta.ringkas),
            width: double.infinity,
            child: Text(
              fakta.lengkap,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
      aksi: SizedBox(
        height: AppSizes.buttonHeight,
        child: KetukMengecil(
          child: FilledButton(
            key: BannerKabar.kunciTombol,
            onPressed: onLagi,
            child: const Text(MaskotStrings.satuLagi),
          ),
        ),
      ),
    );
  }
}

/// 9-J14: panel pintasan: tombol pil kaca berikon, membungkus ke baris baru.
/// Boleh lebih dari satu, dan tidak ada yang lebih menonjol dari yang lain.
class _PanelPintasan extends StatelessWidget {
  const _PanelPintasan({required this.aksi, required this.onPilih});

  final List<AksiPintasan> aksi;
  final ValueChanged<AksiPintasan> onPilih;

  @override
  Widget build(BuildContext context) => KartuMaskot(
    isi: Wrap(
      spacing: AppSizes.s,
      runSpacing: AppSizes.s,
      children: [
        for (final a in aksi)
          KetukMengecil(
            child: OutlinedButton.icon(
              // Bahan pil kacanya dari tema; hanya jaraknya yang lebih rapat.
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppSizes.buttonHeight),
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
              ),
              onPressed: () => onPilih(a),
              icon: Icon(a.ikon),
              label: Text(a.label),
            ),
          ),
      ],
    ),
  );
}

/// Isi sapaan maskot; sama dengan konfirmasi, tetapi bisa diketuk.
class _IsiSapaan extends StatelessWidget {
  const _IsiSapaan({
    required this.teks,
    required this.onTap,
    required this.onTutup,
  });

  final String teks;

  /// null = panelnya terbuka: kalimat ini hanya dibacakan.
  final VoidCallback? onTap;
  final VoidCallback onTutup;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    button: onTap != null,
    label: teks,
    onTap: onTap,
    onDismiss: onTutup,
    excludeSemantics: true,
    child: TeksPesan(inti: teks, maksBaris: 2),
  );
}
