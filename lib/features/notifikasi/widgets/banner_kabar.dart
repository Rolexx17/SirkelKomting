import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_haptik.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/models/notifikasi.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../state/auth_provider.dart';
import '../../../state/notifikasi_provider.dart';
import '../notifikasi_screen.dart';
import '../notifikasi_strings.dart';

/// 9-C1: banner kabar baru di atas layar (di bawah status bar), dipasang
/// sekali lewat `MaterialApp.builder` di atas Navigator. Menampilkan
/// [NotifikasiProvider.kabarAktif] selama [lamaTampil] lalu antrean maju.
///
/// 9-C8 (gaya "Dynamic Island"): kabar datang sebagai kapsul gelap kecil di
/// tengah atas yang memekar menjadi kartu, lalu menyusut kembali menjadi
/// kapsul dan hilang.
/// 9-C9: konfirmasi singkat ([PulauAksi]) memakai pulau yang sama; bila isinya
/// berganti, pulau menyusut dan memekar lagi tanpa hilang. Ditarik ke bawah ia
/// meregang, digeser ke atas ia menutup.
///
/// Dasar: Apple HIG Motion — kontinuitas: kabar tumbuh dari satu titik dan
/// kembali ke titik yang sama, jadi mata tahu dari mana ia datang.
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

  /// 9-C9: key pulau saat berisi konfirmasi singkat ([PulauAksi]).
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

/// Isi pulau yang sedang tampil: kabar notifikasi, atau konfirmasi aksi.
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

  /// Pulau kembali ke tempatnya setelah ditarik lalu dilepas.
  late final AnimationController _pulang;

  /// Yang sedang tampil (bisa masih di tengah animasi keluar).
  _Isi? _isi;
  Timer? _timer;

  /// true selama pulau menyusut menjadi kapsul untuk berganti isi.
  bool _berganti = false;

  /// Jarak geser ke atas yang dianggap "tutup" (selain kecepatan lemparan).
  static const _ambangGeser = 24.0;

  /// Batas geser ke atas saat ditarik.
  static const _geserMaks = 200.0;

  /// 9-C9: ditarik ke bawah, pulau meregang dengan tahanan: makin jauh makin
  /// berat, paling panjang [_regangMaks].
  static const _regangMaks = 44.0;
  static const _tahanan = 90.0;
  static const _pantulPulang = 0.15;

  /// Geseran jari: negatif = ke atas (pulau ikut), positif = meregang.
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
    // 9-C9: masih ada isi berikutnya → pulau menyusut menjadi kapsul dulu, lalu
    // memekar lagi dengan isi baru. Ia tidak pernah hilang di antaranya.
    if (baru != null &&
        lama != null &&
        _gerak.value > PulauKabar.titikKapsul &&
        _lamaGerak > Duration.zero) {
      _berganti = true;
      _timer?.cancel();
      await _gerak.animateBack(PulauKabar.titikKapsul);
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
      ..forward(from: lama == null ? 0 : PulauKabar.titikKapsul);
    _timer = Timer(
      isi.kabar == null ? AppMotion.pulauAksi : BannerKabar.lamaTampil,
      _tutup,
    );
  }

  /// true bila masih ada isi lain setelah [isi] selesai.
  bool _adaBerikutnya(_Isi isi) {
    final aksi = _notifikasi.aksiAktif;
    return isi.kabar == null
        ? _notifikasi.kabarAktif != null || aksi?.nomor != isi.aksi?.nomor
        : _notifikasi.jumlahKabar > 1 || aksi != null;
  }

  /// Menyusut menjadi kapsul lalu hilang (atau berganti isi), kemudian antrean
  /// maju.
  Future<void> _tutup() async {
    _timer?.cancel();
    _timer = null;
    final isi = _isi;
    if (isi == null || _berganti) return;
    _gerak.duration = _lamaGerak;
    if (_adaBerikutnya(isi)) {
      await _gerak.animateBack(PulauKabar.titikKapsul);
    } else {
      await _gerak.reverse();
    }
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

  double get _regang =>
      _geser <= 0 ? 0 : _regangMaks * (1 - math.exp(-_geser / _tahanan));

  @override
  Widget build(BuildContext context) {
    final masuk = context.select<AuthProvider, bool>((a) => a.sudahMasuk);
    final isi = _isi;
    final kabar = isi?.kabar;
    final aksi = isi?.aksi;
    return Stack(
      children: [
        widget.child,
        if (masuk && isi != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.m,
                  vertical: AppSizes.s,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: BannerKabar.lebarMaks,
                    ),
                    child: Transform.translate(
                      offset: Offset(0, _geser.clamp(-_geserMaks, 0.0)),
                      child: GestureDetector(
                        onVerticalDragStart: _geserMulai,
                        onVerticalDragUpdate: _geserUbah,
                        onVerticalDragEnd: _geserAkhir,
                        child: PulauKabar(
                          key: kabar == null
                              ? BannerKabar.kunciAksi
                              : BannerKabar.kunciKartu,
                          gerak: _gerak,
                          regang: _regang,
                          child: kabar != null
                              ? _KartuKabar(
                                  kabar: kabar,
                                  gerak: _gerak,
                                  onTap: () => _ketuk(kabar),
                                )
                              : Material(
                                  type: MaterialType.transparency,
                                  child: IsiPulauAksi(
                                    aksi?.teks ?? '',
                                    gerak: _gerak,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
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

  /// Gerak pulaunya; ikon kategori membal terakhir.
  final Animation<double> gerak;
  final VoidCallback onTap;

  static const _ukuranIkon = 40.0;
  static const _opasitasWaktu = 0.8;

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
      // warna gelapnya (PulauKabar), yang juga memotong sudutnya.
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
                              color: scheme.onInverseSurface,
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
                            color: scheme.onInverseSurface.withValues(
                              alpha: _opasitasWaktu,
                            ),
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
