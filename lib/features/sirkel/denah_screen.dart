import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_mengambang.dart';
import '../../shared/widgets/info_row.dart';
import '../../shared/widgets/jalur_status.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/pil_meleleh.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/tombol_kaca.dart';
import '../../state/sirkel_provider.dart';
import 'denah_data.dart';
import 'denah_painter.dart';
import 'sirkel_strings.dart';
import 'sirkel_waktu.dart';

/// Argumen route `/denah`: teks lokasi sirkel (ruang tujuan) dan id sirkel
/// (opsional, untuk menampilkan jadwal sesi di kartu info).
class DenahArgumen {
  const DenahArgumen({required this.lokasi, this.sirkelId});

  final String lokasi;
  final String? sirkelId;
}

/// Membuka layar Denah lokasi untuk sirkel offline [sirkel]. Dipakai Detail
/// Sirkel dan sheet detail sesi di Sirkel Saya.
Future<void> bukaDenah(BuildContext context, Sirkel sirkel) {
  return Navigator.of(context).pushNamed(
    AppRoutes.denah,
    arguments: DenahArgumen(lokasi: sirkel.lokasi, sirkelId: sirkel.id),
  );
}

/// Layar Denah lokasi: denah Gedung Utama per lantai (TabBar), ruang tujuan
/// disorot dengan pin, titik "Kamu di sini", rute putus-putus, dan kartu info.
///
/// 9-J7: tampilan imersif, jadi memakai AppBar ringkas, bukan judul besar
/// (pengecualian bernama di test aturan kode). 9-C18: tombol, kapsul judul, dan
/// panel lantainya mengambang di atas denah. Pin tujuan jatuh memantul sekali
/// saat dibuka. 9-J8: kartu infonya berupa kaca.
///
/// 9-J26: denahnya diam: setiap lantai sebesar mungkin dan tepat di tengah
/// ruang di antara panel lantai & kartu info (landscape: di kolom kirinya), dan
/// tulisannya terbaca tanpa diperbesar.
/// Dasar: show don't tell — seluruh rute terlihat sekaligus, tanpa gestur yang
/// harus dicoba dulu.
class DenahScreen extends StatelessWidget {
  const DenahScreen({super.key, this.argumen});

  /// Opsional; bila null, dibaca dari `ModalRoute.settings.arguments`.
  final DenahArgumen? argumen;

  /// Key kartu info ruang tujuan (dipakai test).
  static const kunciInfo = ValueKey('denah-info');

  /// Jarak TabBar lantai (sudut 24) dari tepi panelnya (sudut 28): sepusat.
  static const _sisipPanel = AppSizes.xs;

  /// Lebar kartu info di samping denah saat landscape.
  static const _lebarInfo = 340.0;

  /// Porsi tinggi maksimum kartu info di bawah denah saat potret.
  static const _porsiInfoPotret = 0.45;

  @override
  Widget build(BuildContext context) {
    final arg =
        argumen ??
        switch (ModalRoute.of(context)?.settings.arguments) {
          final DenahArgumen a => a,
          _ => null,
        };
    final lokasi = arg?.lokasi ?? '';
    final tujuan = DenahData.cari(lokasi);
    final idSirkel = arg?.sirkelId;
    final sirkel = context.select<SirkelProvider, Sirkel?>(
      (p) => idSirkel == null ? null : p.cari(idSirkel),
    );
    const lantai = DenahData.lantai;

    // P9: TabBar lantai; tab awal = lantai ruang tujuan.
    return DefaultTabController(
      length: lantai.length,
      initialIndex: (tujuan?.lantai ?? 1) - 1,
      // 9-J7: lantai bergeser searah tab yang diketuk (langsung bila gerak
      // dikurangi).
      animationDuration: AppMotion.durasi(context, AppMotion.panjang),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          // Alfa 0: tanpa latar, tetapi ikon status bar mengikuti surface.
          backgroundColor: Theme.of(context).colorScheme.surface
              .withValues(alpha: 0),
          centerTitle: true,
          titleSpacing: AppSizes.s,
          clipBehavior: Clip.none,
          flexibleSpace: const Align(
            alignment: Alignment.topCenter,
            child: JalurStatus(),
          ),
          leading: ModalRoute.of(context)?.canPop ?? false
              ? const TombolKaca(child: BackButton())
              : null,
          // Halaman ini tanpa judul besar, jadi kapsulnya selalu tampil.
          title: KapsulJudul(
            tampil: true,
            awalan: context.maskotNyala
                ? const RumahMaskot(ukuran: RumahMaskot.kecil)
                : null,
            child: Text(
              lokasi.isEmpty ? SirkelStrings.denahJudul : lokasi,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(
              kTextTabBarHeight + _sisipPanel * 2,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.s),
              child: KacaBuram.permukaan(
                child: Material(
                  // Lapisan tekan tab tergambar di atas kacanya.
                  type: MaterialType.transparency,
                  child: Padding(
                    padding: const EdgeInsets.all(_sisipPanel),
                    child: TabBar(
                      // 9-C8: pil kaca yang meregang, sama dengan Sirkel saya &
                      // Simpanan.
                      indicator: IndikatorKaca.untuk(
                        Theme.of(context).colorScheme,
                        solid: context.kacaIsi.solid,
                      ),
                      indicatorAnimation: TabIndicatorAnimation.elastic,
                      onTap: getarTab,
                      tabs: [
                        for (final l in lantai)
                          Tab(text: SirkelStrings.lantai(l.nomor)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // 9-J26: lantai berganti lewat tab saja.
              final denah = TabBarView(
                // Lantai yang sedang bergeser tidak terpotong di tepi kolomnya;
                // di landscape ia lewat di balik kartu info (kartunya digambar
                // setelah denah).
                clipBehavior: Clip.none,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final l in lantai)
                    _DenahLantai(lantai: l, tujuan: tujuan),
                ],
              );
              // P7: landscape → denah kiri, info kanan; potret → denah atas,
              // info bawah.
              final landscape =
                  MediaQuery.orientationOf(context) == Orientation.landscape;
              // Body berada di balik bar judul: di landscape kartu info
              // diturunkan setinggi bar (padding atas dari Scaffold).
              final tinggiBar = MediaQuery.paddingOf(context).top;
              final info = SingleChildScrollView(
                // Potret: jarak ke denah sudah milik denahnya, jadi denah tepat
                // di tengah antara panel lantai dan kartu ini.
                padding: const EdgeInsets.all(AppSizes.m)
                    .copyWith(top: landscape ? AppSizes.m + tinggiBar : 0),
                child: ItemMasukBertahap(
                  indeks: 1,
                  child: _KartuInfo(
                    key: kunciInfo,
                    lokasi: lokasi,
                    tujuan: tujuan,
                    sirkel: sirkel,
                  ),
                ),
              );
              if (landscape) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: denah),
                    SizedBox(width: _lebarInfo, child: info),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(child: denah),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * _porsiInfoPotret,
                    ),
                    child: Center(
                      // Setinggi isinya, jadi kartunya tepat di bawah layar dan
                      // sisa ruangnya untuk denah.
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: info,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Denah satu lantai: gambar yang diam di tengah ruangnya (9-J26), sebesar
/// isinya ([LantaiDenah.batas]).
///
/// 9-J7: di lantai tujuan, pin jatuh dengan pegas setelah halaman selesai
/// masuk, memantul, lalu diam; getar ringan sekali saat mendarat. Lantai
/// tujuan dijaga tetap hidup (keep-alive) sehingga pin tidak jatuh lagi saat
/// kembali dari lantai lain. Langsung mendarat bila gerak dikurangi.
/// Dasar: Von Restorff — gerak singkat menarik mata ke ruang yang dicari.
class _DenahLantai extends StatefulWidget {
  const _DenahLantai({required this.lantai, required this.tujuan});

  final LantaiDenah lantai;
  final TujuanDenah? tujuan;

  @override
  State<_DenahLantai> createState() => _DenahLantaiState();
}

class _DenahLantaiState extends State<_DenahLantai>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  // unbounded: pegas boleh melewati 0 (dipantulkan ke atas oleh painter).
  late final AnimationController _jatuh = AnimationController.unbounded(
    vsync: this,
  );
  Animation<double>? _masukHalaman;
  bool _dimulai = false;
  bool _mendarat = false;

  bool get _lantaiTujuan => widget.tujuan?.lantai == widget.lantai.nomor;

  @override
  bool get wantKeepAlive => _lantaiTujuan;

  @override
  void initState() {
    super.initState();
    _jatuh.addListener(_cekMendarat);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dimulai || !_lantaiTujuan) return;
    _dimulai = true;
    if (AppMotion.durasi(context, AppMotion.panjang) == Duration.zero) return;
    _jatuh.value = AppMotion.tinggiJatuhPin;
    final masuk = ModalRoute.of(context)?.animation;
    if (masuk == null || masuk.isCompleted) {
      _jatuhkan();
    } else {
      _masukHalaman = masuk..addStatusListener(_saatHalamanMasuk);
    }
  }

  void _saatHalamanMasuk(AnimationStatus status) {
    if (!status.isCompleted) return;
    _masukHalaman?.removeStatusListener(_saatHalamanMasuk);
    _masukHalaman = null;
    _jatuhkan();
  }

  void _jatuhkan() => _jatuh.animateWith(
    SpringSimulation(
      AppMotion.pegasJatuh,
      AppMotion.tinggiJatuhPin,
      0,
      0,
      snapToEnd: true,
    ),
  );

  void _cekMendarat() {
    if (_mendarat || _jatuh.value > 0) return;
    _mendarat = true;
    AppHaptik.ringan();
  }

  @override
  void dispose() {
    _masukHalaman?.removeStatusListener(_saatHalamanMasuk);
    _jatuh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final lantai = widget.lantai;
    final tujuan = widget.tujuan;
    final ruangDiSini = _lantaiTujuan ? tujuan?.ruang : null;
    return Padding(
      // Di bawah bar judul & panel lantai. Garis tepi dan pin yang jatuh boleh
      // sedikit melewati kotak gambarnya, ke dalam jarak ini.
      padding: const EdgeInsets.all(AppSizes.m)
          .copyWith(top: AppSizes.m + MediaQuery.paddingOf(context).top),
      child: Center(
        child: AspectRatio(
          aspectRatio: lantai.batas.width / lantai.batas.height,
          child: Semantics(
            label: SirkelStrings.semantikDenah(lantai.nomor, ruangDiSini),
            child: CustomPaint(
              painter: DenahPainter(
                lantai: lantai,
                tujuan: tujuan,
                scheme: theme.colorScheme,
                gayaTeks: theme.textTheme.labelSmall ?? const TextStyle(),
                skalaTeks: MediaQuery.textScalerOf(context),
                warnaPin: context.warna.aksen,
                warnaTitikPin: context.warna.onAksen,
                jatuhPin: _jatuh,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu info: nama ruang, gedung & lantai, petunjuk singkat, jadwal sesi.
class _KartuInfo extends StatelessWidget {
  const _KartuInfo({
    super.key,
    required this.lokasi,
    required this.tujuan,
    required this.sirkel,
  });

  final String lokasi;
  final TujuanDenah? tujuan;
  final Sirkel? sirkel;

  static const _bentuk = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusM)),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = tujuan;
    final s = sirkel;
    return KacaBuram.tebal(
      bentuk: _bentuk,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lokasi,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSizes.m),
            if (t != null) ...[
              InfoRow(
                icon: Icons.apartment,
                label: SirkelStrings.gedungDanLantai,
                value: SirkelStrings.gedungLantai(
                  t.luar ? SirkelStrings.areaLuar : SirkelStrings.gedungUtama,
                  t.lantai,
                ),
              ),
              const SizedBox(height: AppSizes.m),
            ],
            InfoRow(
              icon: Icons.directions_walk,
              label: SirkelStrings.petunjuk,
              value: t?.petunjuk ?? SirkelStrings.ruangTidakDikenal,
            ),
            if (s != null) ...[
              const SizedBox(height: AppSizes.m),
              InfoRow(
                icon: Icons.calendar_today_outlined,
                label: SirkelStrings.jadwalSesi,
                value: jadwalRingkas(s),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
