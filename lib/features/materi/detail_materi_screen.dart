import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/rute_zoom.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/models/materi.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../shared/widgets/cincin_progres.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/ikon_simpan.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/materi_card.dart';
import '../../shared/widgets/tombol_kaca.dart';
import '../../state/materi_provider.dart';
import 'materi_strings.dart';
import 'pembaca_materi_screen.dart';
import 'simpan_materi.dart';
import 'widgets/materi_tidak_ditemukan.dart';

/// 9-E8: membuka Detail materi dari [kartu] (context sebuah [MateriCard]):
/// kartunya membesar menjadi halaman, dan mengecil kembali saat ditutup (atau
/// ditarik ke bawah). Dipakai Ruang materi & Simpanan lewat
/// [MateriCard.onBuka].
Future<void> bukaDetailMateri(BuildContext kartu) {
  final asal = kartu.widget as MateriCard;
  return bukaDenganZoom(
    kartu,
    asal: kartu,
    nama: AppRoutes.detailMateri,
    argumen: asal.materi.id,
    pratinjau: asal.gambar,
  );
}

/// Argumen route Detail Materi bila sampul kartu asal perlu terbang (Hero).
/// Pemanggil lain cukup mengirim id (String).
class DetailMateriArgumen {
  const DetailMateriArgumen(this.materiId, {required this.heroTag});

  final String materiId;

  /// Sama dengan [MateriCard.heroTag] kartu yang diketuk.
  final Object heroTag;
}

/// Layar Detail Materi. Id materi dikirim lewat argumen route `/detail-materi`
/// (String atau [DetailMateriArgumen]), atau lewat [materiId], lalu datanya
/// dibaca dari MateriProvider.
class DetailMateriScreen extends StatefulWidget {
  const DetailMateriScreen({super.key, this.materiId});

  /// Opsional; bila null, id dibaca dari `ModalRoute.settings.arguments`.
  final String? materiId;

  @override
  State<DetailMateriScreen> createState() => _DetailMateriScreenState();
}

class _DetailMateriScreenState extends State<DetailMateriScreen> {
  /// Membuka Pembaca di [bagian] (dari Daftar isi) atau di bagian terakhir
  /// yang dibaca (tombol Mulai/Lanjut baca).
  void _buka(Materi materi, {int? bagian}) =>
      bukaPembacaMateri(context, materi.id, bagianAwal: bagian);

  @override
  Widget build(BuildContext context) {
    // Navigasi dengan argumen: id dikirim RuangMateriScreen lewat pushNamed.
    final arg = ModalRoute.of(context)?.settings.arguments;
    final id =
        widget.materiId ??
        switch (arg) {
          final String teks => teks,
          final DetailMateriArgumen a => a.materiId,
          _ => null,
        };
    final materiProvider = context.watch<MateriProvider>();
    final materi = id == null ? null : materiProvider.cari(id);

    if (materi == null) return const MateriTidakDitemukan();

    final tersimpan = materiProvider.disimpan(materi.id);
    // Tag Hero dari kartu asal, atau tag "detail" bila dibuka tanpa kartu.
    final heroTag = arg is DetailMateriArgumen
        ? arg.heroTag
        : MateriCard.tagSampul('detail', materi.id);

    // P7 (orientasi): HP diputar ke landscape → pratinjau di kiri, info di kanan,
    // supaya pratinjau 200 px tidak menutupi lebih dari separuh layar.
    final landscapeHp =
        MediaQuery.orientationOf(context) == Orientation.landscape &&
        MediaQuery.sizeOf(context).height < AppSizes.tinggiMaksHpLandscape;

    final aksi = [
      _TombolBar(
        child: IconButton(
          tooltip: tersimpan
              ? MateriStrings.tooltipBatalSimpan
              : MateriStrings.tooltipSimpan,
          // Pola gerak sama dengan bookmark Detail Sirkel.
          icon: IkonSimpan(disimpan: tersimpan),
          onPressed: () => toggleSimpanMateri(context, materi.id),
        ),
      ),
      const SizedBox(width: AppSizes.s),
    ];

    final halaman = Scaffold(
      // 9-E7: isi tergulir di belakang bar aksi kaca.
      extendBody: true,
      // 9-E6: layar tegak memakai SliverAppBar dengan pratinjau yang melar
      // (lihat _KepalaMateri); HP landscape tetap AppBar biasa karena
      // pratinjaunya diam di kiri.
      appBar: landscapeHp
          ? AppBar(
              // 9-E9: tombol kembali bawaan, dibungkus agar ikut membal.
              leading: ModalRoute.of(context)?.canPop ?? false
                  ? const KetukMengecil(child: BackButton())
                  : null,
              // Judul halaman konsisten dengan layar lain yang punya AppBar.
              title: const Text(MateriStrings.judulDetail),
              actions: aksi,
            )
          : null,
      body: landscapeHp
          ? _TataLetakLandscape(
              materi: materi,
              heroTag: heroTag,
              onBukaBagian: (i) => _buka(materi, bagian: i),
            )
          : _TataLetakTegak(
              materi: materi,
              heroTag: heroTag,
              aksi: aksi,
              onBukaBagian: (i) => _buka(materi, bagian: i),
            ),
      bottomNavigationBar: _BarBawah(
        // Progres baca dari MateriProvider menentukan label tombol utama;
        // materi yang sudah selesai dibaca dibuka lagi dari Bagian 1 (7-E3).
        labelBuka: materiProvider.selesaiDibaca(materi.id)
            ? MateriStrings.bacaLagi
            : materiProvider.pernahDibuka(materi.id)
            ? MateriStrings.lanjutBaca(
                materiProvider.bagianTerakhir(materi.id) + 1,
              )
            : MateriStrings.mulaiBaca,
        onBuka: materiProvider.selesaiDibaca(materi.id)
            ? () => _buka(materi, bagian: 0)
            : () => _buka(materi),
      ),
    );
    // 9-E8: tombol kaca, bar judul, dan bar aksi berbagi satu pemburaman.
    return GrupKaca(child: halaman);
  }
}

/// 9-E8: tombol di bar Detail materi: kaca bulat selama pratinjau terlihat,
/// lalu kacanya memudar saat bar sendiri sudah menjadi kaca (isi tergulir di
/// belakangnya). Di HP landscape bar-nya polos, jadi tanpa kaca.
class _TombolBar extends StatelessWidget {
  const _TombolBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bar = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>();
    return TombolKaca(
      melayang: bar != null && !(bar.isScrolledUnder ?? false),
      child: child,
    );
  }
}

/// Ponsel tegak, tablet, dan desktop: satu kolom maksimal 560 px di tengah,
/// di bawah kepala pratinjau yang melar (9-E6).
class _TataLetakTegak extends StatelessWidget {
  const _TataLetakTegak({
    required this.materi,
    required this.heroTag,
    required this.aksi,
    required this.onBukaBagian,
  });

  final Materi materi;
  final Object heroTag;
  final List<Widget> aksi;
  final ValueChanged<int> onBukaBagian;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          stretch: true,
          // Judul di tengah bar kaca, sama dengan bar ringkas SliverJudulBesar.
          centerTitle: true,
          leading: ModalRoute.of(context)?.canPop ?? false
              ? const _TombolBar(child: BackButton())
              : null,
          title: Text(
            MateriStrings.judulDetail,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          actions: aksi,
          // Alfa 0 (bukan Colors.transparent) agar ikon status bar tetap
          // mengikuti surface; latar sebenarnya digambar KacaBuram.
          backgroundColor: scheme.surface.withValues(alpha: 0),
          expandedHeight:
              kToolbarHeight +
              _KepalaMateri.jarakAtas +
              _Pratinjau.tinggiNormal,
          flexibleSpace: _KepalaMateri(materi: materi, heroTag: heroTag),
        ),
        // Ruang bawah = tinggi bar aksi kaca (padding MediaQuery body).
        SliverSafeArea(
          top: false,
          sliver: SliverToBoxAdapter(
            // P7: konten dibatasi 560 px dan ditengahkan di layar lebar.
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.xl,
                    AppSizes.pagePadding,
                    AppSizes.pagePadding,
                  ),
                  child: _Info(materi: materi, onBukaBagian: onBukaBagian),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 9-E6: ruang di bawah bar Detail materi berisi pratinjau sampul.
/// - Ditarik melewati atas: pratinjau melar mengikuti jari.
/// - Digulir: pratinjau bergerak setengah kecepatan isi (parallax), masuk ke
///   balik bar, dan memudar; bar menjadi [KacaBuram] bergaris rambut begitu
///   isi berada di belakangnya.
/// - 9-E15: di belakang semuanya LatarHalaman bergambar sampul yang sama.
/// Dasar: Apple HIG Motion — gerak mengikuti guliran & kedalaman lewat bahan.
class _KepalaMateri extends StatelessWidget {
  const _KepalaMateri({required this.materi, required this.heroTag});

  final Materi materi;
  final Object heroTag;

  static const jarakAtas = AppSizes.s;

  /// Porsi guliran yang diikuti pratinjau (1 = secepat isi).
  static const _parallax = 0.5;

  @override
  Widget build(BuildContext context) {
    final ukuran = context
        .dependOnInheritedWidgetOfExactType<FlexibleSpaceBarSettings>()!;
    return LayoutBuilder(
      builder: (context, batas) {
        const penuh = jarakAtas + _Pratinjau.tinggiNormal;
        // Tinggi ruang di bawah bar: < penuh saat digulir, > penuh saat ditarik.
        final ruang = math.max(0.0, batas.maxHeight - ukuran.minExtent);
        final tergulir = math.max(0.0, penuh - ruang);
        final tarikan = math.max(0.0, ruang - penuh);
        return Stack(
          children: [
            Positioned.fill(
              child: KacaBuram(
                aktif: ukuran.isScrolledUnder ?? false,
                warnaDiam: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0),
                garisBawah: true,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: ruang,
              child: ClipRect(
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: jarakAtas - tergulir * _parallax,
                      height: _Pratinjau.tinggiNormal + tarikan,
                      child: Opacity(
                        opacity: 1 - tergulir / penuh,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppSizes.maxContentWidth,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.pagePadding,
                              ),
                              child: _Pratinjau(
                                materi: materi,
                                tinggi: _Pratinjau.tinggiNormal + tarikan,
                                heroTag: heroTag,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// HP landscape: pratinjau tetap di kiri (±40%), informasi di kanan bisa di-scroll.
class _TataLetakLandscape extends StatelessWidget {
  const _TataLetakLandscape({
    required this.materi,
    required this.heroTag,
    required this.onBukaBagian,
  });

  final Materi materi;
  final Object heroTag;
  final ValueChanged<int> onBukaBagian;

  static const _tinggiMin = 120.0;

  @override
  Widget build(BuildContext context) {
    // 9-E7: tinggi bar aksi kaca yang menutupi bagian bawah body.
    final bar = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        AppSizes.s,
        AppSizes.pagePadding,
        0,
      ),
      // P6: Row dua bagian; Expanded flex 2:3 ≈ 40% : 60%.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            // P7: LayoutBuilder membaca sisa tinggi agar pratinjau tidak melebihi layar.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tinggi = (constraints.maxHeight - bar - AppSizes.m)
                    .clamp(_tinggiMin, _Pratinjau.tinggiNormal)
                    .toDouble();
                return Align(
                  alignment: Alignment.topCenter,
                  child: _Pratinjau(
                    materi: materi,
                    tinggi: tinggi,
                    heroTag: heroTag,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: AppSizes.xl),
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: AppSizes.pagePadding + bar),
              child: _Info(materi: materi, onBukaBagian: onBukaBagian),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hierarki: MATA KULIAH → judul → satu baris info (semester, format, halaman,
/// waktu baca) → daftar isi dari bagian asli. Materi disediakan aplikasi, jadi
/// tanpa kartu pengunggah.
class _Info extends StatelessWidget {
  const _Info({required this.materi, required this.onBukaBagian});

  final Materi materi;

  /// Mengetuk baris daftar isi membuka Pembaca langsung di bagian itu.
  final ValueChanged<int> onBukaBagian;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final materiProvider = context.watch<MateriProvider>();
    final dibuka = materiProvider.pernahDibuka(materi.id);
    final terakhir = materiProvider.bagianTerakhir(materi.id);
    final selesai = materiProvider.selesaiDibaca(materi.id);

    final jumlah = materi.jumlahBagian;
    // Bagian yang sudah dilewati, sama dengan dasar rasioBaca (bagian
    // terakhir ÷ jumlah bagian; selesai = semua).
    final dilewati = selesai ? jumlah : (dibuka ? terakhir : 0);

    // 8-E2: isi Detail masuk bertahap saat pertama tampil. 9-E7: setiap baris
    // daftar isi punya gilirannya sendiri, jadi urutannya ditulis eksplisit.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ItemMasukBertahap(
          indeks: 0,
          child: _judul(context, materiProvider, dilewati, selesai: selesai),
        ),
        const SizedBox(height: AppSizes.s),
        ItemMasukBertahap(
          indeks: 1,
          child: _keterangan(context, materiProvider, selesai: selesai),
        ),
        const SizedBox(height: AppSizes.xl),
        ItemMasukBertahap(
          indeks: 2,
          child: Text(MateriStrings.daftarIsi, style: text.titleMedium),
        ),
        const SizedBox(height: AppSizes.xs),
        // 9-E15: seluruh daftar isi di satu kartu kaca, bukan satu per baris.
        KartuKaca(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.m,
              vertical: AppSizes.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, bagian) in materi.bagian.indexed)
                  ItemMasukBertahap(
                    indeks: i + 3,
                    child: _BarisDaftarIsi(
                      nomor: i + 1,
                      judul: bagian.judul,
                      rentang: materi.rentangHalaman(i),
                      // Bagian sebelum yang terakhir dibuka dianggap sudah
                      // dibaca; materi yang selesai dibaca: semua bagian
                      // bercentang.
                      sudahDibaca: selesai || (dibuka && i < terakhir),
                      terakhirDibaca: !selesai && dibuka && i == terakhir,
                      onTap: () => onBukaBagian(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Mata kuliah + judul di kiri, cincin progres di kanan.
  Widget _judul(
    BuildContext context,
    MateriProvider materiProvider,
    int dilewati, {
    required bool selesai,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warna = context.warna;
    final jumlah = materi.jumlahBagian;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                materi.mataKuliah.toUpperCase(),
                // 9-E15: onSurfaceVariant, karena primary kurang kontras
                // langsung di atas gambar latar.
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.xs),
              Text(
                materi.judul,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.m),
        // Dasar: goal-gradient + show, don't tell — cincin "N/M" menunjukkan
        // seberapa jauh materi ini sudah dibaca. 9-E12: kata "bagian" di bawah
        // cincin, agar angkanya tidak berdesakan dengan busurnya.
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CincinProgres(
              nilai: materiProvider.rasioBaca(materi.id),
              ukuran: _ukuranCincin,
              tebal: _tebalCincin,
              warna: selesai ? warna.aksen : scheme.primary,
              membal: true,
              semanticsLabel: MateriStrings.semantikBagianDibaca(
                dilewati,
                jumlah,
              ),
              child: Text(
                MateriStrings.bagianDibaca(dilewati, jumlah),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: AppSizes.xs),
            // Sudah disebut di label cincinnya.
            ExcludeSemantics(
              child: Text(
                MateriStrings.bagianKecil,
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Satu baris info, lalu pil "Selesai dibaca" bila materi sudah tuntas.
  Widget _keterangan(
    BuildContext context,
    MateriProvider materiProvider, {
    required bool selesai,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warna = context.warna;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Teks biasa (bukan chip) agar tidak tampak seperti tombol.
        Text(
          MateriStrings.infoMateri(
            materiProvider.semester(materi),
            materi.format,
            materi.halaman,
            materi.menitBaca,
          ),
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        // 7-E3: status statis (bukan tombol) setelah materi selesai dibaca.
        // 8-E2: berupa pil kuning lembut (warna aksen logo).
        if (selesai) ...[
          const SizedBox(height: AppSizes.s),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.xs,
              ),
              decoration: ShapeDecoration(
                color: warna.aksenContainer,
                shape: const StadiumBorder(),
              ),
              child: LabelStatus(
                JenisStatus.selesaiBaca,
                warna: warna.onAksenContainer,
              ),
            ),
          ),
        ],
      ],
    );
  }

  static const _ukuranCincin = 64.0;
  static const _tebalCincin = 5.0;
}

/// Satu baris daftar isi: nomor (atau centang bila sudah dibaca), judul bagian,
/// rentang halaman. Bagian yang terakhir dibaca diberi keterangan kecil.
class _BarisDaftarIsi extends StatelessWidget {
  const _BarisDaftarIsi({
    required this.nomor,
    required this.judul,
    required this.rentang,
    required this.sudahDibaca,
    required this.terakhirDibaca,
    required this.onTap,
  });

  final int nomor;
  final String judul;
  final ({int awal, int akhir}) rentang;
  final bool sudahDibaca;
  final bool terakhirDibaca;
  final VoidCallback onTap;

  static const _ukuranBulat = 28.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sekunder = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    // 9-E9: baris daftar isi juga membal (dulu tanpa efek tekan).
    return KetukMengecil(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusInput),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 8-E2: centang bulat — sudah dibaca = lingkaran primary berisi
              // centang, belum = lingkaran bergaris berisi nomor.
              // Umpan balik: berganti dengan fade saat bagian dilewati.
              AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.pendek),
                child: Container(
                  key: ValueKey(sudahDibaca),
                  width: _ukuranBulat,
                  height: _ukuranBulat,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: sudahDibaca ? scheme.primary : null,
                    border: sudahDibaca
                        ? null
                        : Border.all(color: scheme.outline),
                  ),
                  child: sudahDibaca
                      ? Icon(
                          Icons.check,
                          size: AppSizes.iconS,
                          color: scheme.onPrimary,
                        )
                      : Text('$nomor', style: text.labelMedium),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul, style: text.bodyLarge),
                    if (terakhirDibaca)
                      Text(
                        MateriStrings.terakhirDibaca,
                        style: text.labelSmall?.copyWith(color: scheme.primary),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.s),
              Text(
                MateriStrings.rentang(rentang.awal, rentang.akhir),
                style: sekunder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pratinjau: sampul di belakang dan "kertas" miring di depannya.
class _Pratinjau extends StatelessWidget {
  const _Pratinjau({
    required this.materi,
    required this.tinggi,
    required this.heroTag,
  });

  final Materi materi;
  final double tinggi;
  final Object heroTag;

  static const tinggiNormal = 200.0;

  /// 8-E2: sudut sama dengan kartu (24).
  static const _radius = AppSizes.radiusM;

  // Transform.rotate memakai radian: −3° × π / 180 ≈ −0,052 rad (miring ke kiri).
  static const _sudut = -3 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    // P5 & P6: ClipRRect memotong sudut, Stack menumpuk kertas di atas sampul.
    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      child: SizedBox(
        height: tinggi,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Sampul kartu yang diketuk terbang ke sini (Hero).
            Hero(
              tag: heroTag,
              child: CoverImage(path: materi.cover, radius: 0),
            ),
            // P5: Align menurunkan kertas sedikit; FractionallySizedBox membuat
            // ukurannya mengikuti kotak sehingga tetap proporsional.
            Align(
              alignment: const Alignment(0, 0.6),
              child: FractionallySizedBox(
                widthFactor: 0.42,
                heightFactor: 0.84,
                child: Transform.rotate(
                  angle: _sudut,
                  child: _Kertas(
                    judul: materi.judul,
                    cuplikan: materi.bagian.isEmpty
                        ? ''
                        : materi.bagian.first.paragraf.first,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Kertas extends StatelessWidget {
  const _Kertas({required this.judul, required this.cuplikan});

  final String judul;

  /// Awal paragraf pertama materi, ditulis kecil sebagai isi "kertas".
  final String cuplikan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.m),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        // 8-E2 (clean-playful): tanpa bayangan, cukup garis tipis.
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            // 9-E12: judul panjang turun ke baris kedua, bukan terpotong.
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall,
          ),
          const SizedBox(height: AppSizes.xs),
          // P7: Expanded memberi sisa tinggi kertas; teks yang tidak muat memudar
          // (fade) sehingga kertas tidak pernah overflow di pratinjau landscape.
          Expanded(
            child: Text(
              cuplikan,
              overflow: TextOverflow.fade,
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar bawah tetap ([BarAksiBawah], 6-E5): hanya aksi utama "Mulai baca" /
/// "Lanjut baca (Bagian N)". Simpan cukup di actions AppBar, sama dengan
/// Detail Sirkel.
class _BarBawah extends StatelessWidget {
  const _BarBawah({required this.labelBuka, required this.onBuka});

  final String labelBuka;
  final VoidCallback onBuka;

  @override
  Widget build(BuildContext context) {
    // Susunan & padding sama dengan bar bawah Detail Sirkel dan Buat Sirkel;
    // tombol utama selebar bar.
    return BarAksiBawah(
      child: KetukMengecil(
        child: FilledButton.icon(
          onPressed: onBuka,
          icon: const Icon(Icons.menu_book_outlined),
          // Umpan balik: label berganti dengan fade saat progres berubah
          // (Mulai baca → Lanjut baca).
          label: AnimatedSwitcher(
            duration: AppMotion.durasi(context, AppMotion.pendek),
            child: Text(
              labelBuka,
              key: ValueKey(labelBuka),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
