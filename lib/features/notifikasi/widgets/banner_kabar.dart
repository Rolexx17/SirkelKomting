import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/notifikasi.dart';
import '../../../shared/widgets/kaca_buram.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../state/auth_provider.dart';
import '../../../state/notifikasi_provider.dart';
import '../notifikasi_screen.dart';
import '../notifikasi_strings.dart';

/// 9-C1: banner kabar baru di atas layar (di bawah status bar), dipasang
/// sekali lewat `MaterialApp.builder` di atas Navigator. Menampilkan
/// [NotifikasiProvider.kabarAktif] selama [lamaTampil] lalu antrean maju.
///
/// 9-C10: berupa spanduk kaca biasa. Sejak muncul sudah selebar kartunya; ia
/// turun dari balik tepi area aman (tidak pernah berada di area status bar atau
/// takik), lalu naik lagi. Digeser ke atas ia menutup; diketuk ia membuka
/// tujuannya.
///
/// 9-C9: antreannya dipakai bersama konfirmasi singkat ([PulauAksi]), yang
/// tampil sebagai kapsul di BAWAH layar ([KapsulAksi]). Hanya satu yang tampil
/// pada satu waktu.
///
/// Dasar: show don't tell — kabar asinkron (mentor disetujui, pengingat,
/// tambahan terverifikasi) langsung terlihat tanpa harus membuka lonceng;
/// tanpa dark pattern — tidak menghalangi layar dan bisa digeser ke atas.
class BannerKabar extends StatefulWidget {
  const BannerKabar({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  /// Navigator aplikasi: banner berada di atas Navigator, jadi aksi ketuk
  /// memakai key ini (bukan Navigator.of(context)).
  final GlobalKey<NavigatorState> navigatorKey;

  /// Isi aplikasi (Navigator dari MaterialApp.builder).
  final Widget child;

  /// Key kartu banner (dipakai test untuk menemukan banner).
  static const kunciKartu = ValueKey('banner-kabar');

  /// 9-C10: key area tempat banner boleh terlihat (di bawah area aman atas).
  static const kunciArea = ValueKey('area-banner-kabar');

  /// 9-C9: key kapsul konfirmasi singkat ([PulauAksi]).
  static const kunciAksi = ValueKey('pulau-aksi');

  /// Lama banner tampil sebelum keluar sendiri.
  static const lamaTampil = Duration(seconds: 4);

  /// Lebar maksimal kartu di layar lebar (tengah).
  static const lebarMaks = AppSizes.maxContentWidth;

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
  State<BannerKabar> createState() => _BannerKabarState();
}

/// Isi yang sedang tampil: kabar notifikasi, atau konfirmasi aksi.
@immutable
class _Isi {
  _Isi.kabar(Notifikasi this.kabar) : aksi = null, kunci = kabar.id;

  _Isi.aksi(({int nomor, String teks}) this.aksi)
    : kabar = null,
      kunci = 'aksi-${aksi.nomor}';

  final Notifikasi? kabar;
  final ({int nomor, String teks})? aksi;
  final String kunci;
}

class _BannerKabarState extends State<BannerKabar>
    with TickerProviderStateMixin {
  late final NotifikasiProvider _notifikasi;
  late final AnimationController _gerak;

  /// Banner kembali ke tempatnya setelah ditarik lalu dilepas.
  late final AnimationController _pulang;

  /// Yang sedang tampil (bisa masih di tengah animasi keluar).
  _Isi? _isi;
  Timer? _timer;

  /// true selama isi lama keluar untuk digantikan isi baru.
  bool _berganti = false;

  /// Jarak geser ke atas yang dianggap "tutup" (selain kecepatan lemparan).
  static const _ambangGeser = 24.0;

  /// Batas geser ke atas saat ditarik.
  static const _geserMaks = 200.0;

  /// 9-C9: ditarik ke bawah, banner ikut dengan tahanan: makin jauh makin
  /// berat, paling jauh [_regangMaks].
  static const _regangMaks = 44.0;
  static const _tahanan = 90.0;
  static const _pantulPulang = 0.15;

  /// Turun dengan satu pantulan tipis; naik tanpa pantulan.
  static const _turun = KurvaMembal(0.05);

  /// Geseran jari: negatif = ke atas, positif = ke bawah (tertahan).
  double _geser = 0;

  @override
  void initState() {
    super.initState();
    _gerak = AnimationController(vsync: this);
    _pulang = AnimationController.unbounded(vsync: this)
      ..addListener(() => setState(() => _geser = _pulang.value));
    _notifikasi = context.read<NotifikasiProvider>();
    _notifikasi
      ..pulauTerpasang = true
      ..addListener(_cek);
    // Antrean yang sudah berisi diperiksa setelah frame pertama (setState
    // tidak boleh dipanggil di initState).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cek();
    });
  }

  @override
  void dispose() {
    // Timer dibatalkan agar tidak menggantung (juga di test).
    _timer?.cancel();
    _notifikasi
      ..pulauTerpasang = false
      ..removeListener(_cek);
    _pulang.dispose();
    _gerak.dispose();
    super.dispose();
  }

  Duration get _lamaGerak => AppMotion.durasi(context, AppMotion.pulau);

  /// Kabar notifikasi mendahului konfirmasi aksi.
  _Isi? get _kandidat {
    final kabar = _notifikasi.kabarAktif;
    if (kabar != null) return _Isi.kabar(kabar);
    final aksi = _notifikasi.aksiAktif;
    return aksi == null ? null : _Isi.aksi(aksi);
  }

  /// Dipanggil setiap NotifikasiProvider berubah: isi baru → tampil.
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
    // Isi baru menyela: yang lama keluar dulu, baru penggantinya masuk.
    if (baru != null &&
        lama != null &&
        _gerak.value > 0 &&
        _lamaGerak > Duration.zero) {
      _berganti = true;
      _timer?.cancel();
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
    _pulang.stop();
    setState(() {
      _isi = isi;
      _geser = 0;
    });
    // Konfirmasi yang disela kabar sudah sempat terbaca: tidak diulang.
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
    // Animasi mati → durasi 0: langsung berupa kartu, lama tampilnya tetap.
    _gerak
      ..duration = _lamaGerak
      ..forward(from: 0);
    _timer = Timer(
      isi.kabar == null ? AppMotion.pulauAksi : BannerKabar.lamaTampil,
      _tutup,
    );
  }

  /// Keluar ke arah datangnya, kemudian antrean maju.
  Future<void> _tutup() async {
    _timer?.cancel();
    _timer = null;
    final isi = _isi;
    if (isi == null || _berganti) return;
    _gerak.duration = _lamaGerak;
    await _gerak.reverse();
    if (!mounted || _isi?.kunci != isi.kunci) return;
    _lepasDariAntrean(isi);
  }

  void _lepasDariAntrean(_Isi isi) {
    final aksi = isi.aksi;
    if (aksi == null) {
      _notifikasi.tutupKabar();
    } else {
      _notifikasi.tutupAksi(aksi.nomor);
    }
  }

  /// Ketuk = aksi yang sama dengan mengetuk item di layar Notifikasi.
  void _ketuk(Notifikasi kabar) {
    final navigator = widget.navigatorKey.currentState;
    _timer?.cancel();
    _timer = null;
    _notifikasi.tutupKabar();
    if (navigator == null) return;
    ketukNotifikasi(navigator, _notifikasi, kabar, dariLayarNotifikasi: false);
  }

  void _geserMulai(DragStartDetails _) => _pulang.stop();

  void _geserUbah(DragUpdateDetails d) => setState(() => _geser += d.delta.dy);

  void _geserAkhir(DragEndDetails detail) {
    final laju = detail.primaryVelocity ?? 0;
    if (_geser < -_ambangGeser || (laju < 0 && _geser <= 0)) {
      _tutup();
      return;
    }
    // Dilepas: kembali dengan satu pantulan.
    if (_geser == 0 || _lamaGerak == Duration.zero) {
      setState(() => _geser = 0);
      return;
    }
    _pulang.animateWith(
      AppMotion.membal(awal: _geser, akhir: 0, puncak: -_geser * _pantulPulang),
    );
  }

  /// 9-C10: SnackBar tampil di tempat yang sama dengan konfirmasi singkat,
  /// jadi yang baru menutup yang lama (kebalikannya di PulauAksi.tampilkan).
  void _tutupKonfirmasi() {
    final aksi = _notifikasi.aksiAktif;
    if (aksi != null) _notifikasi.tutupAksi(aksi.nomor);
  }

  /// Letak banner mengikuti jari: ke atas bebas, ke bawah tertahan.
  double get _letak => _geser <= 0
      ? math.max(_geser, -_geserMaks)
      : _regangMaks * (1 - math.exp(-_geser / _tahanan));

  @override
  Widget build(BuildContext context) {
    final masuk = context.select<AuthProvider, bool>((a) => a.sudahMasuk);
    final isi = _isi;
    final kabar = isi?.kabar;
    final aksi = isi?.aksi;
    return Stack(
      children: [
        _Messenger(saatSnackBar: _tutupKonfirmasi, child: widget.child),
        if (masuk && kabar != null)
          Positioned(top: 0, left: 0, right: 0, child: _spanduk(kabar)),
        if (masuk && aksi != null)
          Positioned.fill(
            child: DiAtasPenghalang(
              child: KapsulAksi(
                key: BannerKabar.kunciAksi,
                gerak: _gerak,
                child: IsiPulauAksi(aksi.teks, gerak: _gerak),
              ),
            ),
          ),
      ],
    );
  }

  Widget _spanduk(Notifikasi kabar) => SafeArea(
    bottom: false,
    // Banner bergerak di balik tepi ini, bukan di atas status bar.
    child: ClipRect(
      key: BannerKabar.kunciArea,
      clipper: const _PotongAtas(),
      child: AnimatedBuilder(
        animation: _gerak,
        builder: (context, kartu) {
          final t = _gerak.value;
          final turun = _gerak.status == AnimationStatus.reverse
              ? AppMotion.kurva.transform(t)
              : _turun.transform(t);
          return FractionalTranslation(
            translation: Offset(0, turun - 1),
            child: Transform.translate(offset: Offset(0, _letak), child: kartu),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.m,
            vertical: AppSizes.s,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: BannerKabar.lebarMaks,
              ),
              child: GestureDetector(
                key: BannerKabar.kunciKartu,
                onVerticalDragStart: _geserMulai,
                onVerticalDragUpdate: _geserUbah,
                onVerticalDragEnd: _geserAkhir,
                child: KacaBuram.tebal(
                  warna: Theme.of(context).colorScheme.surfaceContainer,
                  child: _KartuKabar(
                    kabar: kabar,
                    gerak: _gerak,
                    onTap: () => _ketuk(kabar),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Memotong hanya tepi atas; sisi lain dibiarkan.
class _PotongAtas extends CustomClipper<Rect> {
  const _PotongAtas();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, 0, size.width * 2, size.height * 3);

  @override
  bool shouldReclip(_PotongAtas lama) => false;
}

/// ScaffoldMessenger untuk seluruh aplikasi yang memberi tahu setiap kali
/// SnackBar baru akan tampil.
class _Messenger extends ScaffoldMessenger {
  const _Messenger({required this.saatSnackBar, required super.child});

  final VoidCallback saatSnackBar;

  @override
  ScaffoldMessengerState createState() => _MessengerState();
}

class _MessengerState extends ScaffoldMessengerState {
  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
  }) {
    final messenger = widget;
    if (messenger is _Messenger) messenger.saatSnackBar();
    return super.showSnackBar(
      snackBar,
      snackBarAnimationStyle: snackBarAnimationStyle,
    );
  }
}

/// Isi banner: ikon kategori dalam lingkaran tonal, teks kabar (maks 2 baris,
/// penanda ** ditebalkan seperti di layar Notifikasi), dan "Baru saja".
class _KartuKabar extends StatelessWidget {
  const _KartuKabar({
    required this.kabar,
    required this.gerak,
    required this.onTap,
  });

  final Notifikasi kabar;

  /// Gerak bannernya; ikon kategori membal terakhir.
  final Animation<double> gerak;
  final VoidCallback onTap;

  static const _ukuranIkon = 40.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final teksPolos = kabar.teks.replaceAll(NotifikasiStrings.penandaTebal, '');

    // Pembaca layar langsung membacakan kabar (liveRegion) beserta teks lengkap.
    return Semantics(
      container: true,
      liveRegion: true,
      button: true,
      label: NotifikasiStrings.labelBanner(teksPolos),
      onTap: onTap,
      excludeSemantics: true,
      // Sistem desain: tanpa bayangan; banner dipisahkan dari isi layar oleh
      // bahan kaca & tepi cahayanya (KacaBuram), yang juga memotong sudutnya.
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            // Target ketuk ≥ 48.
            constraints: const BoxConstraints(minHeight: AppSizes.buttonHeight),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: Row(
                children: [
                  IkonPulau(
                    gerak: gerak,
                    child: IkonNotifikasi(kabar.jenis, ukuran: _ukuranIkon),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                            children: NotifikasiScreen.uraiTebal(
                              kabar.teks,
                              const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          NotifikasiStrings.baruSaja,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
