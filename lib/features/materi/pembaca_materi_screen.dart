import 'package:flutter/material.dart';
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/theme/rute_zoom.dart';
import '../../data/models/materi.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../shared/widgets/bar_mengambang.dart';
import '../../shared/widgets/jalur_status.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/kata_utuh.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/rumah_maskot.dart';
import '../../shared/widgets/tombol_kaca.dart';
import '../../state/materi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/pintasan_maskot.dart';
import '../shell/main_shell.dart';
import 'materi_strings.dart';
import 'widgets/isi_bagian_materi.dart';
import 'widgets/materi_tidak_ditemukan.dart';
import 'widgets/materi_tuntas_sheet.dart';

/// Argumen route `/pembaca-materi`: id materi dan bagian yang langsung dibuka.
class PembacaMateriArgumen {
  const PembacaMateriArgumen(this.materiId, {this.bagianAwal});

  final String materiId;

  /// null = bagian yang dilanjutkan (MateriProvider.bagianLanjut).
  final int? bagianAwal;
}

/// Membuka Pembaca lewat named route [AppRoutes.pembacaMateri] (6-E5), di
/// [bagianAwal] (dari Daftar isi) atau di bagian yang dilanjutkan.
///
/// 9-E8: bila [pratinjau] terisi, [context] adalah kartu yang diketuk (Lanjut
/// baca di Beranda): kartu itu membesar menjadi Pembaca (RuteZoom).
Future<void> bukaPembacaMateri(
  BuildContext context,
  String materiId, {
  int? bagianAwal,
  Widget? pratinjau,
}) {
  final argumen = PembacaMateriArgumen(materiId, bagianAwal: bagianAwal);
  if (pratinjau != null) {
    return bukaDenganZoom(
      context,
      asal: context,
      nama: AppRoutes.pembacaMateri,
      argumen: argumen,
      pratinjau: pratinjau,
    );
  }
  return Navigator.of(context)
      .pushNamed(AppRoutes.pembacaMateri, arguments: argumen);
}

/// Halaman route `/pembaca-materi`: membaca [PembacaMateriArgumen] dari
/// `ModalRoute.settings.arguments`, mencari materinya di MateriProvider, lalu
/// menampilkan [PembacaMateriScreen] (atau EmptyState bila tidak ditemukan).
class PembacaMateriRute extends StatelessWidget {
  const PembacaMateriRute({super.key});

  @override
  Widget build(BuildContext context) {
    final arg = switch (ModalRoute.of(context)?.settings.arguments) {
      final PembacaMateriArgumen a => a,
      _ => null,
    };
    final materi = context.select<MateriProvider, Materi?>(
      (p) => arg == null ? null : p.cari(arg.materiId),
    );
    if (arg == null || materi == null) return const MateriTidakDitemukan();
    return PembacaMateriScreen(materi: materi, bagianAwal: arg.bagianAwal);
  }
}

/// Pembaca materi: satu "kertas" berisi konten asli per bagian yang digeser
/// dengan PageView, plus deretan thumbnail bagian memakai CarouselView
/// Material 3. Dibuka di bagian terakhir yang dibaca (progres baca di
/// MateriProvider) atau di [bagianAwal] bila diisi (dari Daftar isi).
///
/// 9-E6: imersif ala Apple Books — saat isi digulir ke bawah, AppBar dan bar
/// bawah (thumbnail + tombol) menyingkir; digulir ke atas sedikit atau sampai
/// di ujung, keduanya kembali. Bilah progres selalu terlihat.
class PembacaMateriScreen extends StatefulWidget {
  const PembacaMateriScreen({super.key, required this.materi, this.bagianAwal});

  final Materi materi;

  /// Indeks bagian yang langsung dibuka; null = bagian yang dilanjutkan.
  final int? bagianAwal;

  /// Tinggi deretan thumbnail pada skala teks 1.
  static const tinggiCarouselDasar = 80.0;

  /// Tinggi isi thumbnail pada skala teks 1 (80 − padding carousel 2×4 −
  /// padding thumbnail 2×8 = 56): label 1 baris + judul maks 2 baris.
  static const tinggiIsiThumbnail = 56.0;

  /// 9-E4 (A1): tinggi deretan thumbnail untuk [skala] teks. Padding tetap,
  /// isi (teks) mengikuti skala; pada skala 1 hasilnya [tinggiCarouselDasar].
  static double tinggiCarousel(TextScaler skala) =>
      tinggiCarouselDasar -
      tinggiIsiThumbnail +
      skala.scale(tinggiIsiThumbnail);

  @override
  State<PembacaMateriScreen> createState() => _PembacaMateriScreenState();
}

/// 9-E20: tombol kanan Pembaca.
enum _AksiUtama {
  berikutnya(MateriStrings.berikutnya, Icons.chevron_right),

  /// Di bagian terakhir, selama masih ada bagian lain yang belum dibaca.
  terlewat(MateriStrings.bacaTerlewat, Icons.replay),

  /// Bagian ini yang terakhir belum dibaca, atau materinya memang sudah tuntas.
  selesai(MateriStrings.selesai, Icons.check);

  const _AksiUtama(this.label, this.ikon);

  final String label;
  final IconData ikon;
}

class _PembacaMateriScreenState extends State<PembacaMateriScreen>
    with SingleTickerProviderStateMixin {
  /// 9-E6: 0 = kedua bar tampil penuh, 1 = tersembunyi.
  late final AnimationController _sembunyi = AnimationController(vsync: this);

  /// Tujuan [_sembunyi] saat ini.
  bool _tersembunyi = false;

  /// Jarak gulir searah sejak arah terakhir berganti (positif = ke bawah).
  double _jarakSearah = 0;

  /// 9-C18: bacaan sudah tergulir ke balik status bar ([JalurStatus]).
  final _tergulir = ValueNotifier<bool>(false);

  /// Jarak gulir searah sebelum bar menyingkir / kembali, agar gerakan jari
  /// kecil tidak membuat bar berkedip.
  static const _jarakSembunyi = 24.0;
  static const _jarakTampil = 12.0;

  /// Isi yang hampir muat di layar tidak perlu menyembunyikan bar.
  static const _rentangMinimum = 160.0;

  late final PageController _halamanController;
  late final CarouselController _carouselController;
  late int _bagian;

  /// 9-E7: arah pindah bagian terakhir: 1 = maju, −1 = mundur.
  int _arah = 1;

  static const _lebarThumbnail = 140.0;
  static const _tinggiBilah = 3.0;

  /// Jarak label tombol dari tepinya: dua tombol berjajar di dalam kapsul 360 px.
  static const _jarakTombol = EdgeInsets.symmetric(horizontal: AppSizes.sm);

  /// 8-E2: sudut thumbnail carousel & tebal bingkai thumbnail aktif.
  static const _radiusThumbnail = AppSizes.radiusInput;

  Materi get _materi => widget.materi;
  int get _jumlah => _materi.jumlahBagian;

  /// 9-E20: bagian yang dituju [_keBagian] selama halamannya masih bergeser.
  /// Bagian yang hanya terlewati di antaranya tidak dibuka, jadi tidak dicatat.
  int? _tujuan;
  int _perjalanan = 0;

  /// Bagian lain yang belum dibaca, urut dari awal.
  List<int> _belumLain(MateriProvider provider) => [
    for (final i in provider.bagianBelumDibaca(_materi.id))
      if (i != _bagian) i,
  ];

  _AksiUtama _aksiUtama(MateriProvider provider) {
    final diUjung = _bagian == _jumlah - 1;
    if (_belumLain(provider).isNotEmpty) {
      return diUjung ? _AksiUtama.terlewat : _AksiUtama.berikutnya;
    }
    return diUjung || !provider.selesaiDibaca(_materi.id)
        ? _AksiUtama.selesai
        : _AksiUtama.berikutnya;
  }

  /// Judul bagian ke-[i]; bila materi tanpa bagian, pakai judul materi.
  String _judulBagian(int i) =>
      i < _materi.bagian.length ? _materi.bagian[i].judul : _materi.judul;

  @override
  void initState() {
    super.initState();
    final awal =
        widget.bagianAwal ??
        context.read<MateriProvider>().bagianLanjut(_materi.id);
    _bagian = awal.clamp(0, _jumlah - 1);
    _halamanController = PageController(initialPage: _bagian);
    _carouselController = CarouselController(initialItem: _bagian);
    // Pembukaan dicatat setelah frame pertama (tidak boleh memicu
    // notifyListeners saat build), sehingga Detail Materi menampilkan
    // "Lanjut baca" walau pengguna belum menggeser bagian.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MateriProvider>().catatBagian(_materi.id, _bagian);
      }
    });
  }

  @override
  void dispose() {
    _sembunyi.dispose();
    _tergulir.dispose();
    _halamanController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  /// 8-E4: durasi geser halaman & thumbnail dari AppMotion (0 bila animasi
  /// dimatikan).
  Duration get _durasiGeser => AppMotion.durasi(context, AppMotion.sedang);

  void _keBagian(int i) {
    if (i == _bagian && _tujuan == null) return;
    final durasi = _durasiGeser;
    // animateToPage tidak menerima durasi 0 → langsung lompat.
    if (durasi == Duration.zero) {
      _halamanController.jumpToPage(i);
      return;
    }
    _tujuan = i;
    final perjalanan = ++_perjalanan;
    _halamanController
        .animateToPage(
          i,
          // 9-E9: bergeser dengan pegas halus. Isi bacaannya sendiri tidak
          // pernah bergerak selama dibaca (tanpa GerakDiam di Pembaca).
          duration: AppMotion.durasi(context, AppMotion.panjang),
          curve: AppMotion.kurvaPegasHalus,
        )
        // Juga saat disela jari: yang dibuka bagian tempat ia berhenti.
        .whenComplete(() {
          if (!mounted || perjalanan != _perjalanan) return;
          _tujuan = null;
          final halaman = _halamanController.hasClients
              ? _halamanController.page?.round()
              : null;
          if (halaman != null && halaman != _bagian) {
            _saatBagianBerubah(halaman);
          }
        });
  }

  /// 7-E3: "Selesai" mencatat bagian ini. 9-E20: karena yang lain sudah dibaca,
  /// materinya menjadi tuntas.
  ///
  /// 8-E2: umpan balik SnackBar diganti sheet perayaan "Materi tuntas!" di
  /// atas Pembaca. Pilihan sheet:
  /// - `Cari sirkel <mata kuliah>` (atau "Jelajahi sirkel" bila mata kuliah
  ///   itu belum punya sirkel mendatang): sheet & Pembaca ditutup, lalu tab
  ///   Jelajah dibuka lewat [MainShell.kembaliKeShell];
  /// - "Kembali ke materi" atau sheet digeser tutup: Pembaca ditutup, kembali
  ///   ke Detail Materi.
  Future<void> _selesai() async {
    context.read<MateriProvider>().tandaiDibaca(_materi.id, _bagian);
    final mataKuliah = _materi.mataKuliah;
    final adaSirkel = context.read<SirkelProvider>().mendatang().any(
      (s) => s.mataKuliah == mataKuliah,
    );
    final pilihan = await showMateriTuntasSheet(
      context,
      materi: _materi,
      adaSirkel: adaSirkel,
    );
    if (!mounted) return;
    if (pilihan == PilihanMateriTuntas.cariSirkel) {
      MainShell.kembaliKeShell(
        context,
        (shell) => shell.bukaJelajah(mataKuliah: adaSirkel ? mataKuliah : null),
        tabCadangan: MainShell.tabJelajah,
      );
    } else {
      Navigator.pop(context);
    }
  }

  /// 9-E20: dari bagian terakhir ke bagian pertama yang belum dibaca.
  void _keTerlewat() {
    final terlewat = _belumLain(context.read<MateriProvider>()).firstOrNull;
    if (terlewat != null) _keBagian(terlewat);
  }

  /// 9-E6: menyembunyikan/menampilkan kedua bar dengan pegas tanpa pantul.
  /// Bisa disela: arah baru meneruskan posisi & kecepatan yang sedang berjalan.
  /// Dasar: Apple HIG — isi menjadi fokus, kontrol kembali begitu dicari.
  void _aturBar({required bool sembunyi}) {
    if (_tersembunyi == sembunyi) return;
    _tersembunyi = sembunyi;
    final tujuan = sembunyi ? 1.0 : 0.0;
    if (AppMotion.durasi(context, AppMotion.sedang) == Duration.zero) {
      _sembunyi.value = tujuan;
      return;
    }
    _sembunyi.animateWith(
      SpringSimulation(
        AppMotion.pegasHalus,
        _sembunyi.value,
        tujuan,
        _sembunyi.velocity,
        snapToEnd: true,
      ),
    );
  }

  /// Bar selalu tampil bila animasi dimatikan atau pembaca layar aktif
  /// (tombolnya harus selalu bisa dicapai).
  bool get _barTetap =>
      AppMotion.durasi(context, AppMotion.sedang) == Duration.zero ||
      MediaQuery.accessibleNavigationOf(context);

  bool _pantauGulir(ScrollUpdateNotification n) {
    final posisi = n.metrics;
    // Tabel & kode digeser mendatar, begitu juga pindah halaman.
    if (posisi.axis != Axis.vertical) return false;
    // Batas mati & nyalanya berbeda, agar tidak berkedip di puncak.
    _tergulir.value = posisi.pixels > (_tergulir.value ? 0 : AppSizes.s);
    final diUjung =
        posisi.pixels <= posisi.minScrollExtent ||
        posisi.pixels >= posisi.maxScrollExtent;
    if (_barTetap ||
        diUjung ||
        posisi.maxScrollExtent - posisi.minScrollExtent < _rentangMinimum) {
      _jarakSearah = 0;
      _aturBar(sembunyi: false);
      return false;
    }
    final geser = n.scrollDelta ?? 0;
    if (geser == 0) return false;
    _jarakSearah = _jarakSearah.sign == geser.sign
        ? _jarakSearah + geser
        : geser;
    if (_jarakSearah >= _jarakSembunyi) {
      _aturBar(sembunyi: true);
    } else if (_jarakSearah <= -_jarakTampil) {
      _aturBar(sembunyi: false);
    }
    return false;
  }

  void _saatBagianBerubah(int i) {
    final tujuan = _tujuan;
    if (i == _bagian || (tujuan != null && i != tujuan)) return;
    final ditinggalkan = _bagian;
    setState(() {
      _arah = i >= _bagian ? 1 : -1;
      _bagian = i;
    });
    // Bagian baru dibuka dari atas: judul & tombol terlihat lagi.
    _jarakSearah = 0;
    _tergulir.value = false;
    _aturBar(sembunyi: false);
    // Progres baca disimpan global agar materi dibuka lagi di bagian ini.
    context.read<MateriProvider>()
      ..tandaiDibaca(_materi.id, ditinggalkan)
      ..catatBagian(_materi.id, i);
    // Thumbnail ikut bergeser ke bagian aktif. hasClients dicek karena carousel
    // disembunyikan di HP landscape (controller-nya tidak terpasang).
    if (_carouselController.hasClients) {
      final durasi = _durasiGeser;
      if (durasi == Duration.zero) {
        // animateToItem tidak menerima durasi 0: lompat ke posisi item
        // (lebar item tetap [_lebarThumbnail]), dibatasi rentang gulir.
        final posisi = _carouselController.position;
        _carouselController.jumpTo(
          (i * _lebarThumbnail).clamp(
            posisi.minScrollExtent,
            posisi.maxScrollExtent,
          ),
        );
      } else {
        _carouselController.animateToItem(
          i,
          duration: durasi,
          curve: AppMotion.kurva,
        );
      }
    }
  }

  /// 9-E14: yang dikatakan maskot saat diketuk selagi membaca.
  PintasanMaskot _pintasan() => pintasanBacaan(
    _materi,
    bagian: _bagian,
    belumDibaca: context.read<MateriProvider>().bagianBelumDibaca(_materi.id),
    dibuka: true,
    selesai: context.read<MateriProvider>().selesaiDibaca(_materi.id),
    adaSirkel: context.read<SirkelProvider>().mendatang().any(
      (s) => s.mataKuliah == _materi.mataKuliah,
    ),
  );

  @override
  Widget build(BuildContext context) => LingkupPintasan(
    hitung: _pintasan,
    jalankan: (tujuan) => jalankanTujuan(context, tujuan),
    // 9-E20: bagian yang sedang dibuka dihitung dibaca begitu Pembaca ditutup,
    // dengan cara apa pun.
    child: PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          context.read<MateriProvider>().tandaiDibaca(_materi.id, _bagian);
        }
      },
      child: _halaman(context),
    ),
  );

  Widget _halaman(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final rentang = _materi.rentangHalaman(_bagian);
    // P10: context.select — hanya dibangun ulang bila tombolnya berganti.
    final aksi = context.select<MateriProvider, _AksiUtama>(_aksiUtama);

    // P7 (orientasi): di HP landscape tinggi layar sempit, jadi deretan thumbnail
    // disembunyikan agar kertas tetap terbaca.
    final landscapeHp =
        MediaQuery.orientationOf(context) == Orientation.landscape &&
        MediaQuery.sizeOf(context).height < AppSizes.tinggiMaksHpLandscape;

    final halaman = Scaffold(
      // 9-E6: isi terbentang di belakang kedua bar, sehingga posisi teks tidak
      // melompat saat bar menyingkir. Tinggi bar masuk ke padding MediaQuery
      // dan dipakai kertas sebagai ruang atas & bawah.
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + _tinggiBilah),
        child: _KepalaPembaca(
          sembunyi: _sembunyi,
          tergulir: _tergulir,
          tinggiBilah: _tinggiBilah,
          bar: AppBar(
            // 9-C18: tanpa latar; tombol & kapsul judulnya mengambang di atas
            // bacaan. Alfa 0 (bukan Colors.transparent) agar ikon status bar
            // tetap mengikuti terang-gelapnya permukaan.
            backgroundColor: scheme.surfaceContainer.withValues(alpha: 0),
            centerTitle: true,
            titleSpacing: AppSizes.s,
            clipBehavior: Clip.none,
            leading: ModalRoute.of(context)?.canPop ?? false
                ? const TombolKaca(child: BackButton())
                : null,
            // Halaman ini tanpa judul besar, jadi kapsulnya selalu tampil.
            title: KapsulJudul(
              tampil: true,
              awalan: context.maskotNyala
                  ? const RumahMaskot(ukuran: RumahMaskot.kecil)
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _materi.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  _GantiSearah(
                    arah: _arah,
                    letak: Alignment.center,
                    child: Text(
                      MateriStrings.subjudulPembaca(
                        _bagian + 1,
                        _jumlah,
                        rentang.awal,
                        rentang.akhir,
                      ),
                      key: ValueKey(_bagian),
                      // 7.4b: satu baris agar judul + subjudul selalu muat di
                      // toolbar.
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // Di atas kaca cair hanya onSurface.
                      style: text.labelSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bilah progres bacaan di bawah kapsul judul.
          // Umpan balik: bilah terisi ke bagian baru saat pindah bagian dan
          // mendarat dengan pantulan kecil (9-E9), tanpa melewati ujungnya.
          bilah: TweenAnimationBuilder<double>(
            tween: Tween(end: (_bagian + 1) / _jumlah),
            duration: AppMotion.durasi(context, AppMotion.lamaMembal),
            curve: AppMotion.kurvaMembal,
            // 9-E8: ujung bilah bercahaya lembut (diam, tidak berkedip).
            builder: (context, nilai, _) {
              final progres = nilai.clamp(0.0, 1.0);
              return CustomPaint(
                foregroundPainter: _PelukisUjungBilah(
                  progres: progres,
                  warna: scheme.primary,
                ),
                child: LinearProgressIndicator(
                  value: progres,
                  minHeight: _tinggiBilah,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(_tinggiBilah / 2),
                  ),
                  color: scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              );
            },
          ),
        ),
      ),
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: _pantauGulir,
        // 9-E7: kertas masuk halus sekali saat Pembaca dibuka.
        child: ItemMasukBertahap(
          indeks: 1,
          // P6: PageView menggeser satu bagian penuh setiap kali.
          child: PageView.builder(
            controller: _halamanController,
            itemCount: _jumlah,
            onPageChanged: _saatBagianBerubah,
            itemBuilder: (context, i) =>
                _HalamanKertas(materi: _materi, indeks: i),
          ),
        ),
      ),
      bottomNavigationBar: _BarMenyingkir(
        sembunyi: _sembunyi,
        // 9-C18: deretan thumbnail & tombolnya di satu kapsul, bukan dua kaca yang
        // menempel.
        child: BarAksiBawah(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!landscapeHp && _jumlah > 1) ...[
                SizedBox(
                  // 9-E4 (A1): bagian isi thumbnail ikut skala teks pengguna
                  // agar label + judul 2 baris tidak terpotong saat font
                  // sistem besar (pola sama dengan carousel Mata kuliahmu di
                  // Beranda).
                  height: PembacaMateriScreen.tinggiCarousel(
                    MediaQuery.textScalerOf(context),
                  ),
                  // P6: CarouselView (Material 3) berisi thumbnail bagian;
                  // ketuk untuk lompat.
                  child: CarouselView(
                    controller: _carouselController,
                    itemExtent: _lebarThumbnail,
                    padding: const EdgeInsets.all(AppSizes.xs),
                    // 8-E2: thumbnail bersudut 16.
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(_radiusThumbnail),
                      ),
                    ),
                    onTap: _keBagian,
                    children: [
                      for (var i = 0; i < _jumlah; i++)
                        _Thumbnail(
                          label: MateriStrings.labelBagian(i + 1),
                          judul: _judulBagian(i),
                          aktif: i == _bagian,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.s),
              ],
              // 6-E5: tombolnya di bar aksi bawah bersama.
              Row(
                children: [
                  Expanded(
                    child: KetukMengecil(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(padding: _jarakTombol),
                        // Tombol nonaktif (null) di bagian pertama.
                        onPressed: _bagian > 0
                            ? () => _keBagian(_bagian - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                        label: const KataUtuh(
                          child: Text(MateriStrings.sebelumnya),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.s),
                  Expanded(
                    child: KetukMengecil(
                      child: FilledButton(
                        style: FilledButton.styleFrom(padding: _jarakTombol),
                        onPressed: switch (aksi) {
                          _AksiUtama.berikutnya => () => _keBagian(_bagian + 1),
                          _AksiUtama.terlewat => _keTerlewat,
                          _AksiUtama.selesai => _selesai,
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              // "Berikutnya" ↔ "Selesai" berganti halus.
                              child: _GantiSearah(
                                arah: _arah,
                                child: KataUtuh(
                                  key: ValueKey(aksi),
                                  child: Text(
                                    aksi.label,
                                    // "Baca yang terlewat" menjadi dua baris.
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.s),
                            Icon(aksi.ikon),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    // 9-E8: bar atas dan bar bawah berbagi satu pemburaman.
    return GrupKaca(child: halaman);
  }
}

/// 9-E8: cahaya lembut di ujung bilah progres bacaan, mengikuti [progres].
class _PelukisUjungBilah extends CustomPainter {
  const _PelukisUjungBilah({required this.progres, required this.warna});

  final double progres;
  final Color warna;

  static const _jariJari = 4.0;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    Offset(size.width * progres, size.height / 2),
    _jariJari,
    Paint()
      ..color = warna.withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _jariJari),
  );

  @override
  bool shouldRepaint(_PelukisUjungBilah lama) =>
      lama.progres != progres || lama.warna != warna;
}

/// 9-E7: teks yang berganti saat pindah bagian: yang baru masuk searah geseran
/// ([arah] 1 = dari kanan, −1 = dari kiri) sambil memudar, yang lama memudar.
class _GantiSearah extends StatelessWidget {
  const _GantiSearah({
    required this.arah,
    this.letak = AlignmentDirectional.centerStart,
    required this.child,
  });

  final int arah;
  final AlignmentGeometry letak;

  /// Beri key yang berganti bersama isinya.
  final Widget child;

  static const _porsiGeser = 0.15;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      switchInCurve: AppMotion.kurva,
      switchOutCurve: const Interval(0.5, 1, curve: AppMotion.kurva),
      layoutBuilder: (sekarang, sebelumnya) =>
          Stack(alignment: letak, children: [...sebelumnya, ?sekarang]),
      transitionBuilder: (isi, animasi) => FadeTransition(
        opacity: animasi,
        child: SlideTransition(
          position: Tween(
            begin: isi.key == child.key
                ? Offset(_porsiGeser * arah, 0)
                : Offset.zero,
            end: Offset.zero,
          ).animate(animasi),
          child: isi,
        ),
      ),
      child: child,
    );
  }
}

/// 9-E6: kepala Pembaca: [bar] (AppBar) yang menyingkir ke atas sesuai
/// [sembunyi] (0–1), dan [bilah] progres yang ikut naik lalu berhenti tepat di
/// bawah status bar, jadi progres bacaan selalu terlihat. 9-C18: di balik jam &
/// baterai [JalurStatus], selama bacaannya [tergulir]. 9.16c: jalurnya dua: yang
/// sepanjang bar berada di balik tombol & kapsul judul dan memendek bersama bar
/// yang menyingkir; yang pendek di atasnya baru hadir selama bar menyingkir.
class _KepalaPembaca extends StatelessWidget {
  const _KepalaPembaca({
    required this.sembunyi,
    required this.tergulir,
    required this.tinggiBilah,
    required this.bar,
    required this.bilah,
  });

  final Animation<double> sembunyi;
  final ValueNotifier<bool> tergulir;
  final double tinggiBilah;
  final Widget bar;
  final Widget bilah;

  /// Jalur pendek hadir penuh setelah bar menyingkir sejauh ini, yaitu selagi
  /// tombolnya baru mulai masuk ke balik jam & baterai.
  static const _porsiTutup = 0.25;

  /// Jalur di tepi atas layar menurut [buat], yang menerima apakah bacaannya sudah
  /// tergulir dan sejauh mana bar menyingkir (0–1).
  Widget _jalur(JalurStatus Function(bool tergulir, double t) buat) =>
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        child: AnimatedBuilder(
          animation: Listenable.merge([sembunyi, tergulir]),
          builder: (context, _) => buat(tergulir.value, sembunyi.value),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final atas = MediaQuery.paddingOf(context).top;
    return Stack(
      // Jalurnya memudar sampai di bawah tepi bar.
      clipBehavior: Clip.none,
      children: [
        // Di balik tombol & kapsul judul.
        _jalur(
          (tergulir, t) => JalurStatus(
            tampil: tergulir,
            penuh: JalurStatus.penuhBar * (1 - t),
            pudar: JalurStatus.pudarBar * (1 - t),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: atas + kToolbarHeight,
          child: _BarMenyingkir(
            sembunyi: sembunyi,
            keAtas: true,
            jarak: kToolbarHeight,
            child: bar,
          ),
        ),
        // Teks bacaan tidak pernah beradu dengan jam & ikon sistem, dan bar yang
        // menyingkir masuk ke baliknya.
        _jalur(
          (tergulir, t) => JalurStatus(
            tampil: tergulir,
            kekuatan: (t / _porsiTutup).clamp(0.0, 1.0),
          ),
        ),
        Positioned(
          left: BarAksiBawah.jarakTepi,
          right: BarAksiBawah.jarakTepi,
          top: atas,
          height: kToolbarHeight + tinggiBilah,
          child: AnimatedBuilder(
            animation: sembunyi,
            builder: (context, bilah) => Transform.translate(
              offset: Offset(0, kToolbarHeight * (1 - sembunyi.value)),
              child: bilah,
            ),
            child: Align(alignment: Alignment.topCenter, child: bilah),
          ),
        ),
      ],
    );
  }
}

/// 9-E6: menggeser [child] keluar layar (ke bawah, atau [keAtas]) sesuai
/// [sembunyi] (0–1). Saat tersembunyi tidak menerima ketukan.
/// 9-R11: tidak lagi memudar sambil bergeser, karena bar kaca di dalam lapisan
/// ber-opasitas kehilangan blurnya di tengah gerak. 9-C18: selama bergeser
/// kaca-kacanya memakai cadangannya ([LingkupTenang]).
class _BarMenyingkir extends StatelessWidget {
  const _BarMenyingkir({
    required this.sembunyi,
    required this.child,
    this.keAtas = false,
    this.jarak,
  });

  final Animation<double> sembunyi;
  final Widget child;
  final bool keAtas;

  /// Jarak geser penuh (piksel); null = setinggi [child].
  final double? jarak;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: sembunyi,
      builder: (context, child) {
        final t = sembunyi.value;
        final arah = keAtas ? -t : t;
        final tetap = jarak;
        // Hanya 1 atau 0: hilang (juga bagi pembaca layar) setelah di luar.
        final isi = Opacity(
          opacity: t >= 1 ? 0 : 1,
          child: LingkupTenang(tenang: t == 0, child: child!),
        );
        return IgnorePointer(
          ignoring: t > 0.5,
          child: tetap == null
              ? FractionalTranslation(translation: Offset(0, arah), child: isi)
              : Transform.translate(
                  offset: Offset(0, arah * tetap),
                  child: isi,
                ),
        );
      },
      child: child,
    );
  }
}

/// Satu thumbnail di carousel: label bagian + judul poin (maks. 2 baris).
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.label,
    required this.judul,
    required this.aktif,
  });

  final String label;
  final String judul;
  final bool aktif;

  static const _radius = AppSizes.radiusInput;
  static const _tebalBingkai = 2.0;
  static const _skalaDiam = 0.94;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warnaTeks = aktif
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    // 8-E2: thumbnail aktif berbingkai primary (bingkai di dalam sudut 16
    // carousel). Padding dikurangi tebal bingkai agar tinggi isi tetap 56.
    // 9-E9: thumbnail aktif membesar ke ukuran penuhnya dengan satu pantulan;
    // yang lain sedikit lebih kecil.
    return AnimatedScale(
      scale: aktif ? 1 : _skalaDiam,
      duration: AppMotion.durasi(context, AppMotion.lamaMembal),
      curve: AppMotion.kurvaMembal,
      child: Container(
        decoration: BoxDecoration(
          color: aktif ? scheme.primaryContainer : scheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(_radius)),
          border: Border.all(
            color: aktif ? scheme.primary : scheme.surface,
            width: _tebalBingkai,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm - _tebalBingkai,
            vertical: AppSizes.s - _tebalBingkai,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 7.4b: label satu baris. Item tepi CarouselView menyempit saat
              // digeser; tanpa batas ini "Bagian N" terlipat beberapa baris dan
              // melebihi tinggi isi thumbnail (80 − 2×4 − 2×8 = 56 px pada skala
              // teks 1; ikut skala sejak 9-E4). Judul Flexible mengisi sisa
              // tinggi (maks 2 baris).
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(color: warnaTeks),
              ),
              Flexible(
                child: Text(
                  judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: warnaTeks),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu halaman "kertas": isi asli satu bagian (judul, paragraf, rumus,
/// contoh soal, kode, tabel) yang bisa digulir; bagian terakhir ditutup
/// ringkasan materi.
class _HalamanKertas extends StatelessWidget {
  const _HalamanKertas({required this.materi, required this.indeks});

  final Materi materi;
  final int indeks;

  @override
  Widget build(BuildContext context) {
    final bagian = materi.bagian;
    final terakhir = indeks == materi.jumlahBagian - 1;

    // 9-E6: padding MediaQuery = tinggi AppBar & bar bawah yang melayang di
    // atas isi, jadi awal dan akhir kertas tidak pernah tertutup bar.
    final bar = MediaQuery.paddingOf(context);

    // P7: kertas maksimal 560 px (±65 karakter per baris, nyaman dibaca) dan
    // isinya digulir sendiri sehingga aman di potret maupun landscape.
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        AppSizes.pagePadding + bar.top,
        AppSizes.pagePadding,
        AppSizes.pagePadding + bar.bottom,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: WadahKaca(
            // 9-E15: satu lembar kaca isi yang lebih pekat dari kartu biasa, agar
            // teks panjang tenang dibaca.
            ragam: RagamKaca.bacaan,
            warna: context.kacaIsi.bacaan,
            padding: const EdgeInsets.all(AppSizes.l),
            child: indeks < bagian.length
                ? IsiBagianMateri(
                    bagian: bagian[indeks],
                    ringkasan: terakhir ? materi.ringkasan : const [],
                  )
                : Text(
                    materi.judul,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
          ),
        ),
      ),
    );
  }
}
