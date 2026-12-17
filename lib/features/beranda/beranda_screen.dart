import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/kurikulum_data.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/sesi_card.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../state/auth_provider.dart';
import '../../state/notifikasi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../notifikasi/notifikasi_screen.dart';
import '../sirkel/detail_sirkel_screen.dart';
import '../shell/main_shell.dart';
import '../shell/shell_strings.dart';
import '../sirkel_saya/jadwal_util.dart';
import '../sirkel_saya/widgets/sesi_sheet.dart';
import '../tur/tur_kunci.dart';
import 'beranda_strings.dart';
import 'widgets/atur_mata_kuliah_sheet.dart';
import 'widgets/hari_ini_card.dart';

/// Tab Beranda: sapaan, kartu sesi berikutnya, carousel mata kuliah, jadwal
/// terdekat (layar lebar), dan rekomendasi sirkel. Navigasi bawah dipegang MainShell.
/// Data dibaca dari Provider (Auth, Sirkel, Notifikasi), jadi Beranda ikut
/// berubah setelah gabung/keluar sirkel atau membaca notifikasi.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  /// Sapaan sesuai jam: pagi (04–10), siang (11–14), sore (15–17), malam (18–03).
  static String sapaan(int jam) {
    if (jam >= 4 && jam < 11) return BerandaStrings.pagi;
    if (jam >= 11 && jam < 15) return BerandaStrings.siang;
    if (jam >= 15 && jam < 18) return BerandaStrings.sore;
    return BerandaStrings.malam;
  }

  /// Label kartu sesi: "HARI INI" (hari yang sama), "BESOK" (selisih 1 hari),
  /// selebihnya nama hari + tanggal, misalnya "KAMIS, 5 NOV".
  static String labelSesi(DateTime waktu, DateTime sekarang) {
    final selisih = jumlahHariMenuju(waktu, sekarang);
    if (selisih == 0) return BerandaStrings.hariIni;
    if (selisih == 1) return BerandaStrings.besok;
    return BerandaStrings.labelTanggal(formatTanggal(waktu));
  }

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  static const _maksRekomendasi = 3;
  static const _maksJadwalTerdekat = 3;

  // Ukuran item carousel mata kuliah.
  static const _lebarItemMk = 140.0;
  static const _ukuranTitikBadge = 6.0;
  static const _lebarItemMinMk = 100.0;
  static const _tinggiSampulMk = 84.0;
  static const _radiusSampulMk = 14.0;

  /// Tinggi satu baris nama mata kuliah (bodyMedium 14/20).
  static const _tinggiNamaMk = 20.0;

  /// Mata kuliah yang tampil di carousel: awalnya seluruh KRS pengguna aktif
  /// (data akademik), lalu bisa disaring lewat sheet "Atur".
  late List<String> _mataKuliah;

  @override
  void initState() {
    super.initState();
    _mataKuliah = context.read<AuthProvider>().akademik.krs;
  }

  void _buka(String route, {Object? arguments}) {
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  Future<void> _bukaSesi(Sirkel sirkel, Sesi sesi) =>
      showSesiSheet(context, sirkel: sirkel, sesi: sesi);

  Future<void> _bukaNotifikasi() async {
    final hasil = await Navigator.of(context).pushNamed(AppRoutes.notifikasi);
    if (!mounted) return;
    // Notifikasi lencana menutup layar dengan hasil "profil" → pindah ke tab Profil.
    if (hasil == NotifikasiScreen.hasilBukaProfil) {
      MainShell.maybeOf(context)?.pindahTab(MainShell.tabProfil);
    }
  }

  Future<void> _aturMataKuliah() async {
    final hasil = await showAturMataKuliahSheet(
      context,
      // Sheet hanya berisi mata kuliah KRS, tidak bisa menambah di luar KRS.
      semua: context.read<AuthProvider>().akademik.krs,
      terpilih: _mataKuliah,
    );
    if (hasil == null || !mounted) return;
    setState(() => _mataKuliah = hasil);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(BerandaStrings.aturTersimpan)),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Jadwal dihitung sekali per build dari waktu sekarang (data milik Ethan).
    final sirkelProvider = context.watch<SirkelProvider>();
    final sekarang = DateTime.now();
    final daftarSesi = sirkelProvider.jadwal(sekarang);
    final sesi = sesiTerdekat(daftarSesi, sekarang);
    final sirkelSesi = sesi == null ? null : sirkelProvider.cari(sesi.sirkelId);
    final sesiBerikutnya = daftarSesi
        .where((s) => !identical(s, sesi))
        .take(_maksJadwalTerdekat)
        .toList();

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // P7: yang dibaca lebar area konten (constraints), bukan lebar layar,
          // karena di layar lebar sebagian lebar sudah dipakai NavigationRail.
          final ukuran = Responsive.fromWidth(constraints.maxWidth);

          final kartuSesi = sesi != null && sirkelSesi != null
              ? HariIniCard(
                  sirkel: sirkelSesi,
                  sesi: sesi,
                  label: BerandaScreen.labelSesi(sesi.waktu, sekarang),
                  sekarang: sekarang,
                  onBukaSesi: () => _bukaSesi(sirkelSesi, sesi),
                )
              : null;

          final kiri = <Widget>[
            // KeyedSubtree: posisi kartu sesi & mata kuliah dibaca tur pengenalan.
            if (kartuSesi != null) ...[
              KeyedSubtree(key: TurKunci.berandaSesi, child: kartuSesi),
              const SizedBox(height: AppSizes.xl),
            ],
            KeyedSubtree(
              key: TurKunci.berandaMataKuliah,
              child: _carouselMataKuliah(context),
            ),
            // P7: ≥ 840 kolom kiri diisi "Jadwal terdekat" agar tidak ada ruang kosong.
            if (ukuran == WindowSize.expanded && sesiBerikutnya.isNotEmpty) ...[
              const SizedBox(height: AppSizes.xl),
              _jadwalTerdekat(context, sesiBerikutnya, sekarang),
            ],
          ];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context),
                const SizedBox(height: AppSizes.xl),
                // P7: ≥ 840 dua kolom (kiri: sesi, mata kuliah, jadwal; kanan: rekomendasi).
                if (ukuran == WindowSize.expanded)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: kiri,
                        ),
                      ),
                      const SizedBox(width: AppSizes.xl),
                      Expanded(child: _rekomendasi(context, kolom: 1)),
                    ],
                  )
                else ...[
                  ...kiri,
                  const SizedBox(height: AppSizes.xl),
                  // P7: 600–839 rekomendasi 2 kolom; < 600 satu kolom.
                  _rekomendasi(
                    context,
                    kolom: ukuran == WindowSize.medium ? 2 : 1,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pengguna = context.watch<AuthProvider>().pengguna;
    if (pengguna == null) return const SizedBox.shrink();
    final namaDepan = pengguna.nama.split(' ').first;
    final adaBelumDibaca = context.select<NotifikasiProvider, bool>(
      (n) => n.adaBelumDibaca,
    );

    return Row(
      children: [
        // P9: ikon menu membuka Drawer MainShell. Di layar lebar Drawer dibuka
        // dari ikon menu di NavigationRail, jadi di sini hanya untuk ponsel.
        if (context.isCompact) ...[
          IconButton(
            tooltip: ShellStrings.menu,
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
          const SizedBox(width: AppSizes.xs),
        ],
        // Akun baru tanpa foto → UserAvatar menampilkan inisial dari nama.
        UserAvatar(
          imagePath: pengguna.avatar,
          size: AppSizes.avatarM,
          nama: pengguna.nama,
        ),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                BerandaScreen.sapaan(DateTime.now().hour),
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              Text(
                namaDepan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleLarge,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: BerandaStrings.tooltipNotifikasi,
          onPressed: _bukaNotifikasi,
          // P3: Badge titik tampil hanya bila masih ada notifikasi belum dibaca.
          // Umpan balik: titik mengecil sampai hilang setelah semua dibaca.
          icon: TweenAnimationBuilder<double>(
            tween: Tween(end: adaBelumDibaca ? 1 : 0),
            duration: AppMotion.durasi(context, AppMotion.sedang),
            curve: AppMotion.kurva,
            builder: (context, t, ikon) => Badge(
              isLabelVisible: t > 0,
              smallSize: _ukuranTitikBadge * t,
              child: ikon,
            ),
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
      ],
    );
  }

  Widget _carouselMataKuliah(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // P7: tinggi carousel ikut skala teks pengguna agar nama mata kuliah tidak terpotong.
    // Tinggi = sampul + nama + padding teks (atas-bawah) + padding bawaan item CarouselView (4 + 4).
    final tinggiNama = MediaQuery.textScalerOf(context).scale(_tinggiNamaMk);
    final tinggiCarousel =
        _tinggiSampulMk + tinggiNama + AppSizes.s * 2 + AppSizes.xs * 2;
    final krsKosong = context.watch<AuthProvider>().akademik.krs.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Keterangan "KRS 2026/2027 Ganjil" menunjukkan data dari sistem akademik.
        SectionHeader(
          title: BerandaStrings.mataKuliahmu,
          subtitle: BerandaStrings.krs(labelTahunAkademik(DateTime.now())),
          actionLabel: krsKosong ? null : BerandaStrings.atur,
          onAction: _aturMataKuliah,
        ),
        const SizedBox(height: AppSizes.s),
        if (krsKosong)
          Text(
            BerandaStrings.krsKosong,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          )
        else
          SizedBox(
            height: tinggiCarousel,
            // P6: CarouselView Material 3. Berbeda dengan ListView horizontal, item di
            // tepi mengecil sampai shrinkExtent saat digeser, setiap item sudah
            // berbentuk kartu yang bisa diketuk (onTap), dan efek riak disediakan otomatis.
            child: CarouselView(
              itemExtent: _lebarItemMk,
              shrinkExtent: _lebarItemMinMk,
              backgroundColor: scheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_radiusSampulMk),
              ),
              // 7-J2: membuka Jelajah dengan filter mata kuliah (InputChip),
              // bukan kata kunci, sehingga hasilnya tepat mata kuliah itu.
              onTap: (i) =>
                  MainShell.maybeOf(context)
                      ?.bukaJelajah(mataKuliah: _mataKuliah[i]),
              children: [
                for (final mk in _mataKuliah)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: CoverImage(
                          path: KurikulumData.sampul(mk),
                          radius: 0,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSizes.s),
                        child: Text(
                          mk,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// Jadwal terdekat (layar ≥ 840) memakai SesiCard yang sama dengan Sirkel Saya,
  /// dengan tanggal di baris waktu ("Rabu, 4 Nov · 16.00–17.30").
  Widget _jadwalTerdekat(
    BuildContext context,
    List<Sesi> daftar,
    DateTime sekarang,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: BerandaStrings.jadwalTerdekat,
          actionLabel: BerandaStrings.lihatSemua,
          onAction: () => _buka(AppRoutes.sirkelSaya),
        ),
        const SizedBox(height: AppSizes.s),
        for (final sesi in daftar)
          if (Provider.of<SirkelProvider>(
                context,
                listen: false,
              ).cari(sesi.sirkelId)
              case final sirkel?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.s),
              child: SesiCard(
                sirkel: sirkel,
                sesi: sesi,
                sekarang: sekarang,
                tampilkanTanggal: true,
                onTap: () => _bukaSesi(sirkel, sesi),
              ),
            ),
      ],
    );
  }

  Widget _rekomendasi(BuildContext context, {required int kolom}) {
    // Rekomendasi (6-C4) = sirkel mendatang (per tanggal, sesi terdekat dulu)
    // di mata kuliah KRS pengguna yang belum diikuti dan belum penuh; maks 3.
    final sirkelProvider = context.watch<SirkelProvider>();
    final krs = context.watch<AuthProvider>().akademik.krs;
    var daftar = [
      for (final s in sirkelProvider.mendatang())
        if (krs.contains(s.mataKuliah) &&
            !sirkelProvider.sudahGabung(s.id) &&
            !s.penuh)
          s,
    ].take(_maksRekomendasi).toList();
    // Di grid 2 kolom jumlah kartu dibuat genap agar baris terakhir tidak bolong.
    if (kolom == 2 && daftar.length > 1 && daftar.length.isOdd) {
      daftar = daftar.take(daftar.length - 1).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: BerandaStrings.rekomendasi,
          actionLabel: BerandaStrings.lihatSemua,
          // Pindah tab lewat state MainShell, bukan pushNamed, agar navigasi bawah tetap ada.
          onAction: () =>
              MainShell.maybeOf(context)?.pindahTab(MainShell.tabJelajah),
        ),
        const SizedBox(height: AppSizes.s),
        if (daftar.isEmpty)
          const EmptyState(
            title: BerandaStrings.rekomendasiKosongJudul,
            message: BerandaStrings.rekomendasiKosongPesan,
            ringkas: true,
          ),
        // P6 + P7: kartu disusun per baris berisi [kolom] kartu (Row + Expanded),
        // sehingga tinggi baris mengikuti isi kartu dan tidak bisa overflow.
        for (var i = 0; i < daftar.length; i += kolom)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.m),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = i; j < i + kolom; j++) ...[
                  if (j > i) const SizedBox(width: AppSizes.m),
                  Expanded(
                    child: j < daftar.length
                        ? SirkelCard(
                            sirkel: daftar[j],
                            compact: kolom > 1,
                            // Sampul terbang ke header Detail (tag konteks Beranda).
                            heroTag: SirkelCard.tagSampul(
                              'beranda',
                              daftar[j].id,
                            ),
                            onTap: () => _buka(
                              AppRoutes.detailSirkel,
                              arguments: DetailSirkelArgumen(
                                daftar[j].id,
                                heroTag: SirkelCard.tagSampul(
                                  'beranda',
                                  daftar[j].id,
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
