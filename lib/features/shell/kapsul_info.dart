import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../shared/widgets/cincin_progres.dart';
import '../../shared/widgets/ikon_jam_pasir.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../profil/info_profil.dart';
import '../profil/lencana_progres.dart';
import 'info_singkat.dart';
import 'shell_strings.dart';

/// Isi yang dibangun [PemantauInfo]: [info] yang digambar (null = tidak ada),
/// [hadir] 0–1 seberapa jauh ia sudah tampil, dan [adaRuang] = ruangnya perlu
/// disediakan.
typedef PembangunInfo = Widget Function(
  BuildContext context,
  InfoSingkat? info,
  double hadir,
  bool adaRuang,
);

/// 9-C11: menghitung info singkat dari provider, menjaganya tetap sesuai jam,
/// dan memudarkannya masuk/keluar.
class PemantauInfo extends StatefulWidget {
  const PemantauInfo({
    super.key,
    required this.tab,
    required this.aktif,
    required this.disembunyikan,
    required this.builder,
  });

  final int tab;

  /// false = tidak ada info sama sekali (dimatikan di Pengaturan, atau tur
  /// sedang berjalan).
  final bool aktif;

  /// Kunci info yang disembunyikan pengguna ([InfoSingkat.kunci]).
  final Set<String> disembunyikan;
  final PembangunInfo builder;

  @override
  State<PemantauInfo> createState() => _PemantauInfoState();
}

class _PemantauInfoState extends State<PemantauInfo> {
  /// Info terakhir, tetap digambar selama memudar keluar.
  InfoSingkat? _terakhir;

  /// Timer sekali-jalan yang membaca ulang jam; hanya hidup selama info yang
  /// bergantung pada waktu tampil.
  Timer? _detak;
  bool _tiapDetik = false;

  void _aturDetak(JenisInfo? jenis) {
    final tiapDetik = switch (jenis) {
      JenisInfo.pengajuan => true,
      JenisInfo.berlangsung || JenisInfo.sesi => false,
      _ => null,
    };
    if (_detak != null && tiapDetik == _tiapDetik) return;
    _detak?.cancel();
    _detak = null;
    if (tiapDetik == null) return;
    _tiapDetik = tiapDetik;
    // Per menit: tepat setelah menit di jam berganti.
    final jeda = Duration(seconds: tiapDetik ? 1 : 60 - DateTime.now().second);
    _detak = Timer(jeda, () {
      _detak = null;
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _detak?.cancel();
    super.dispose();
  }

  InfoSingkat? _hitung(BuildContext context) {
    // P10: context.watch — info ikut berubah saat akun, sirkel, atau progres
    // baca berubah.
    final auth = context.watch<AuthProvider>();
    final sirkel = context.watch<SirkelProvider>();
    final materi = context.watch<MateriProvider>();
    // 9-R12: akun baru belum melihat info sampai turnya selesai.
    if (!widget.aktif || !auth.sudahMasuk || auth.akunBaru) return null;
    final sekarang = DateTime.now();
    final bacaan = materi.materiTerakhirDibaca;
    return pilihInfoSingkat(
      tab: widget.tab,
      sekarang: sekarang,
      jadwal: sirkel.jadwal(sekarang),
      cariSirkel: sirkel.cari,
      pengajuan: infoPengajuanMentor(DummyData.sisaPeninjauanMentor(sekarang)),
      bacaan: bacaan,
      rasioBacaan: bacaan == null ? 0 : materi.rasioBaca(bacaan.id),
      lencana: infoLencana(progresLencanaSaatIni(), auth.statusMentor),
      disembunyikan: widget.disembunyikan,
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = _hitung(context);
    if (info != null) _terakhir = info;
    final didepan = ModalRoute.isCurrentOf(context) ?? true;
    _aturDetak(didepan ? info?.jenis : null);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: info != null ? 1 : 0),
      // Tur dimulai: langsung hilang, tidak memudar di belakang tirainya.
      duration: widget.aktif
          ? AppMotion.durasi(context, AppMotion.sedang)
          : Duration.zero,
      curve: AppMotion.kurva,
      builder: (context, hadir, _) => widget.builder(
        context,
        hadir > 0 ? _terakhir : null,
        hadir,
        info != null,
      ),
    );
  }
}

/// 9-C11: info singkat sebagai kapsul kaca di atas kapsul tab (gaya mini player
/// Apple Music): cincin/ikon, judul, keterangan, panah. Saat kapsul tab
/// meramping ([ramping] → 1), ia melebur menjadi lingkaran berisi cincinnya
/// saja di kanan kapsul tab.
///
/// Dasar: Apple HIG — aksesori bar tab: hal yang sedang berjalan selalu satu
/// ketukan jauhnya, tanpa menutupi isi; dan mudah disingkirkan.
class KapsulInfo extends StatefulWidget {
  const KapsulInfo({
    super.key,
    required this.info,
    required this.hadir,
    required this.ramping,
    required this.lebarPenuh,
    required this.onKetuk,
    required this.onSembunyikan,
  });

  final InfoSingkat info;

  /// 0 = belum terlihat, 1 = tampil penuh.
  final double hadir;

  /// 0 = kapsul penuh, 1 = lingkaran.
  final double ramping;
  final double lebarPenuh;
  final VoidCallback onKetuk;
  final VoidCallback onSembunyikan;

  /// Kaca info singkat (dipakai test).
  static const kunciKaca = ValueKey('info-singkat');

  static const tinggi = 44.0;
  static const diameter = 52.0;

  /// Jarak info ke tepi atas kapsul tab.
  static const jarak = 6.0;

  /// Ruang tambahan di atas kapsul tab saat ada info.
  static const ruang = tinggi + jarak;

  /// Ruang di kanan kapsul tab yang ramping untuk lingkaran info.
  static const ruangLingkaran = diameter + AppSizes.s;

  /// Batas dua tahap melebur: menyempit ke kanan dulu, baru turun ke samping
  /// kapsul tab, sehingga kedua kacanya tidak bertumpuk.
  static const _batasTahap = 0.6;

  /// Kemajuan menyempit mendatar pada kerampingan [t]; kapsul tab memberi ruang
  /// di kanan dengan kemajuan yang sama.
  static double menyempit(double t) => (t / _batasTahap).clamp(0.0, 1.0);

  /// Letak info pada kerampingan [t], di area selebar [lebar]; [Rect.bottom]
  /// diukur dari dasar kapsul tab setinggi [tinggiTab] (negatif = ke atas).
  static Rect letak(
    double t, {
    required double lebar,
    required double tinggiTab,
  }) {
    final sempit = menyempit(t);
    final turun = ((t - _batasTahap) / (1 - _batasTahap)).clamp(0.0, 1.0);
    final l = lebar + (diameter - lebar) * sempit;
    final h = tinggi + (diameter - tinggi) * turun;
    final dasar = (tinggiTab + jarak) * (1 - turun);
    return Rect.fromLTWH(lebar - l, -dasar - h, l, h);
  }

  @override
  State<KapsulInfo> createState() => _KapsulInfoState();
}

class _KapsulInfoState extends State<KapsulInfo> {
  static const _ukuranPenanda = 24.0;
  static const _tebalCincin = 3.0;
  static const _ukuranJamPasir = 12.0;
  static const _jarakTepi = AppSizes.sm;
  static const _alfaJalur = 0.24;

  /// Digeser ke bawah sejauh ini (atau dilempar) = sembunyikan.
  static const _ambangGeser = 20.0;
  static const _geserMaks = 28.0;

  /// Jarak naik teks saat isinya berganti, terhadap tinggi barisnya.
  static const _geserTeks = 0.7;

  double _geser = 0;
  bool _diseret = false;

  void _geserUbah(DragUpdateDetails d) => setState(() {
    _diseret = true;
    _geser = (_geser + d.delta.dy).clamp(0.0, _geserMaks);
  });

  void _geserAkhir([DragEndDetails? d]) {
    final laju = d?.primaryVelocity ?? 0;
    final tutup =
        d != null && (_geser >= _ambangGeser || (laju > 0 && _geser > 0));
    setState(() {
      _diseret = false;
      _geser = 0;
    });
    if (tutup) widget.onSembunyikan();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final info = widget.info;
    final label = ShellStrings.infoSingkat(info.judul, info.keterangan);
    return IgnorePointer(
      // Selama memudar, sentuhan diteruskan ke isi tab di belakangnya.
      ignoring: widget.hadir < 1,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _geser),
        duration: _diseret
            ? Duration.zero
            : AppMotion.durasi(context, AppMotion.sedang),
        curve: AppMotion.kurva,
        builder: (context, geser, isi) =>
            Transform.translate(offset: Offset(0, geser), child: isi),
        child: KetukMengecil(
          ukuran: UkuranKetuk.tombol,
          child: Semantics(
            container: true,
            button: true,
            label: label,
            onTap: widget.onKetuk,
            customSemanticsActions: {
              const CustomSemanticsAction(label: ShellStrings.sembunyikan):
                  widget.onSembunyikan,
            },
            excludeSemantics: true,
            // Saat berupa lingkaran, teksnya tetap terbaca lewat tekan-lama.
            child: Tooltip(
              message: label,
              excludeFromSemantics: true,
              child: GestureDetector(
                onTap: widget.onKetuk,
                onVerticalDragUpdate: _geserUbah,
                onVerticalDragEnd: _geserAkhir,
                onVerticalDragCancel: _geserAkhir,
                child: KacaBuram.tipis(
                  key: KapsulInfo.kunciKaca,
                  warna: scheme.surfaceContainer,
                  cair: true,
                  sorotSentuh: true,
                  // 9-R11: kacanya hadir lewat kekuatan, isinya lewat opasitas.
                  kekuatan: widget.hadir,
                  child: Opacity(opacity: widget.hadir, child: _isi(context)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _isi(BuildContext context) {
    final t = widget.ramping;
    const kiriTeks = _jarakTepi + _ukuranPenanda + AppSizes.s;
    final lebarTeks = math.max(0.0, widget.lebarPenuh - kiriTeks - _jarakTepi);
    // Penanda berakhir tepat di tengah lingkaran.
    const kiriLingkaran = (KapsulInfo.diameter - _ukuranPenanda) / 2;
    return Stack(
      children: [
        // Lebarnya tetap selebar kapsul penuh: saat menyempit teksnya
        // terpotong tepi kaca, bukan tersusun ulang setiap frame.
        Positioned(
          left: kiriTeks,
          top: 0,
          bottom: 0,
          width: lebarTeks,
          child: Opacity(
            opacity: (1 - t * 2).clamp(0.0, 1.0),
            child: _teks(context, lebarTeks),
          ),
        ),
        Positioned(
          left: _jarakTepi + (kiriLingkaran - _jarakTepi) * t,
          top: 0,
          bottom: 0,
          width: _ukuranPenanda,
          child: Center(child: _penanda(context)),
        ),
      ],
    );
  }

  /// Cincin (bergerak ke nilai baru saat info berganti) atau ikon.
  Widget _penanda(BuildContext context) {
    // 9-J13: kaca cair, hanya onSurface yang cukup kontras; judul & keterangan
    // dibedakan lewat ketebalan hurufnya.
    final scheme = Theme.of(context).colorScheme;
    final nilai = widget.info.nilai;
    return AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      child: nilai == null
          ? Icon(
              widget.info.ikon,
              key: ValueKey(widget.info.ikon),
              size: _ukuranPenanda,
              color: scheme.onSurface,
            )
          : CincinProgres(
              key: const ValueKey('cincin'),
              nilai: nilai,
              ukuran: _ukuranPenanda,
              tebal: _tebalCincin,
              warna: scheme.onSurface,
              warnaLatar: scheme.onSurface.withValues(alpha: _alfaJalur),
              lama: AppMotion.sedang,
              semanticsLabel: widget.info.judul,
              // 9-C15: masih ditinjau = jam pasirnya berjalan.
              child: widget.info.jenis == JenisInfo.pengajuan
                  ? IkonJamPasir(
                      ukuran: _ukuranJamPasir,
                      warna: scheme.onSurface,
                    )
                  : null,
            ),
    );
  }

  Widget _teks(BuildContext context, double lebar) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final info = widget.info;
    final kunci = ValueKey(info.kunci);
    const ukuranPanah = AppSizes.l;
    final lebarIsi = math.max(0.0, lebar - ukuranPanah - AppSizes.s);
    return Row(
      children: [
        Expanded(
          // Isi berganti: teks lama naik & memudar, teks baru naik dari bawah.
          child: AnimatedSwitcher(
            duration: AppMotion.durasi(context, AppMotion.sedang),
            switchInCurve: AppMotion.kurva,
            switchOutCurve: AppMotion.kurva,
            transitionBuilder: (anak, animasi) => SlideTransition(
              position: Tween(
                begin: Offset(0, anak.key == kunci ? _geserTeks : -_geserTeks),
                end: Offset.zero,
              ).animate(animasi),
              child: FadeTransition(opacity: animasi, child: anak),
            ),
            child: Row(
              key: kunci,
              children: [
                Expanded(
                  child: Text(
                    info.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.s),
                // Keterangan selalu utuh: mengecil, bukan terpotong, bila
                // huruf sistemnya sangat besar.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: lebarIsi),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      info.keterangan,
                      maxLines: 1,
                      style: text.labelMedium?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Icon(Icons.chevron_right, size: ukuranPanah, color: scheme.onSurface),
      ],
    );
  }
}
