import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/pil_kaca.dart';
import '../../shared/widgets/pil_meleleh.dart';
import '../../shared/widgets/potong_bayangan.dart';
import '../../shared/widgets/sesi_card.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../state/sirkel_provider.dart';
import '../shell/main_shell.dart';
import '../sirkel/detail_sirkel_screen.dart';
import 'jadwal_util.dart';
import 'sirkel_saya_strings.dart';
import 'widgets/penilaian_sheet.dart';
import 'widgets/sesi_sheet.dart';

/// Layar Sirkel Saya dengan TabBar (6-C3):
/// - Jadwal: strip tanggal per minggu (selalu ada satu tanggal terpilih), sesi
///   pada tanggal itu, detail sesi lewat bottom sheet;
/// - Diikuti: sirkel mendatang yang diikuti atau dipandu ("Kamu mentor");
/// - Riwayat: sirkel yang sudah selesai, dengan Beri nilai atau nilai yang diberikan.
class SirkelSayaScreen extends StatefulWidget {
  const SirkelSayaScreen({super.key});

  /// Key pil penanda tanggal terpilih di strip minggu (dipakai test).
  static const kunciPilTanggal = ValueKey('pil-tanggal-terpilih');

  @override
  State<SirkelSayaScreen> createState() => _SirkelSayaScreenState();
}

class _SirkelSayaScreenState extends State<SirkelSayaScreen> {
  /// 0 = minggu ini, 1 = minggu depan, dan seterusnya (selama masih ada data jadwal).
  int _mingguKe = 0;

  /// Tanggal yang dipilih di strip. null = belum dipilih, sehingga dipakai
  /// [tanggalAwalTerpilih] (hari ini atau tanggal bersesi pertama minggu ini).
  DateTime? _hariTerpilih;

  static const _ukuranTitik = 6.0;

  /// 8-C3: tinggi tab di dalam wadah pil tersegmen = target sentuh minimum
  /// 48 (aksesibilitas). Ruang tambahannya diambil dari jarak atas daftar
  /// jadwal dan jarak di bawah strip minggu (lihat _tabJadwal).
  static const _tinggiTab = AppSizes.buttonHeight;

  /// Strip minggu minimal mencakup 14 hari ke depan (lebih bila ada sesi lebih jauh).
  static const _rentangMinimalHari = 14;

  /// Arah perubahan terakhir: 1 = maju (tanggal/minggu berikutnya), -1 = mundur.
  /// Menentukan dari sisi mana strip minggu dan daftar sesi bergeser masuk.
  int _arahMinggu = 1;
  int _arahTanggal = 1;

  // Perubahan data (nilai terkirim, keluar sirkel) diterima lewat SirkelProvider,
  // jadi layar tidak perlu dibangun ulang manual setelah sheet/Detail ditutup.
  Future<void> _beriNilai(Sesi sesi) => showPenilaianSheet(context, sesi: sesi);

  /// 7-C4: "Cari sirkel" dari keadaan kosong. Sirkel Saya adalah route di atas
  /// MainShell, jadi halaman ditutup lalu tab Jelajah dibuka tanpa filter.
  void _cariSirkel() => MainShell.kembaliKeShell(
    context,
    (shell) => shell.bukaJelajah(),
    tabCadangan: MainShell.tabJelajah,
  );

  /// Tombol aksi utama EmptyState "Cari sirkel" (OutlinedButton).
  Widget _tombolCariSirkel() => KetukMengecil(
    child: OutlinedButton(
      onPressed: _cariSirkel,
      child: const Text(SirkelSayaStrings.cariSirkel),
    ),
  );

  /// EmptyState tab Diikuti/Riwayat: ditengahkan di sisa layar dan ikut
  /// tergulir, agar aksi tetap terjangkau di HP landscape 915×412 (Pixel 8).
  List<Widget> _kosong({
    required IconData ikon,
    required String judul,
    required String pesan,
    required Widget aksi,
  }) => [
    SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: EmptyState(
            ikon: ikon,
            title: judul,
            message: pesan,
            action: aksi,
          ),
        ),
      ),
    ),
  ];

  /// 9-C7: daftar kartu sebuah tab. Kartu-kartu pertama masuk bertahap saat
  /// tab dibuka; sisanya langsung agar menggulir tidak terasa lambat.
  List<Widget> _daftarKartu({
    required int jumlah,
    required double jarak,
    required IndexedWidgetBuilder bangun,
  }) => [
    SliverSafeArea(
      top: false,
      sliver: SliverPadding(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        sliver: SliverList.separated(
          itemCount: jumlah,
          separatorBuilder: (context, i) => SizedBox(height: jarak),
          itemBuilder: (context, i) => i < AppMotion.maksBertahap
              ? ItemMasukBertahap(indeks: i, child: bangun(context, i))
              : bangun(context, i),
        ),
      ),
    ),
  ];

  Future<void> _bukaSesi(Sirkel sirkel, Sesi sesi) =>
      showSesiSheet(context, sirkel: sirkel, sesi: sesi);

  /// Tujuh tanggal (Senin–Minggu) pada minggu ke-[mingguKe] dari [sekarang].
  List<DateTime> _hariMinggu(DateTime sekarang, int mingguKe) => mingguDari(
    DateTime(sekarang.year, sekarang.month, sekarang.day + 7 * mingguKe),
  );

  /// Pindah minggu dengan panah: tanggal terpilih ikut pindah ke hari yang sama
  /// di minggu itu (atau tanggal bersesi pertama bila hari itu kosong).
  void _pindahMinggu(int mingguKe, DateTime terpilihLama) {
    final minggu = _hariMinggu(DateTime.now(), mingguKe);
    setState(() {
      _arahMinggu = mingguKe >= _mingguKe ? 1 : -1;
      _arahTanggal = _arahMinggu;
      _mingguKe = mingguKe;
      _hariTerpilih = tanggalSetelahPindahMinggu(
        minggu,
        context.read<SirkelProvider>().jadwal(),
        terpilihLama.weekday,
      );
    });
  }

  void _pilihHari(DateTime tgl, DateTime terpilihLama) => setState(() {
    _arahTanggal = tgl.isBefore(terpilihLama) ? -1 : 1;
    _hariTerpilih = awalHari(tgl);
  });

  /// Tombol "Sesi berikutnya": memilih tanggal sesi itu, pindah minggu bila perlu.
  void _lompatKe(Sesi sesi, DateTime terpilihLama) {
    final sekarang = DateTime.now();
    final mingguBaru =
        jumlahHariMenuju(seninDari(sesi.waktu), seninDari(sekarang)) ~/ 7;
    setState(() {
      _arahTanggal = sesi.waktu.isBefore(terpilihLama) ? -1 : 1;
      if (mingguBaru != _mingguKe) {
        _arahMinggu = mingguBaru > _mingguKe ? 1 : -1;
      }
      _mingguKe = mingguBaru;
      _hariTerpilih = awalHari(sesi.waktu);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sekarang = DateTime.now();
    final sirkelProvider = context.watch<SirkelProvider>();
    // Sesi sirkel yang diikuti yang belum selesai, urut waktu (data milik Ethan).
    final sesi = sirkelProvider.jadwal(sekarang);
    final terdekat = sesiTerdekat(sesi, sekarang);
    // Diikuti: sirkel yang belum selesai, sesi terdekat di atas.
    final diikuti = [
      for (final s in sirkelProvider.diikuti)
        if (!s.sudahSelesai(sekarang)) s,
    ]..sort((a, b) => a.waktuMulai.compareTo(b.waktuMulai));
    // 9-C3: Riwayat = sesi selesai + sirkel dibatalkan yang pernah diikuti
    // (9-E3), urut waktu terbaru di atas.
    final riwayat = <_ItemRiwayat>[
      for (final s in sirkelProvider.riwayat(sekarang))
        (sesi: s, dibatalkan: false),
      for (final s in sirkelProvider.dibatalkanDiikuti)
        (sesi: s.sesi, dibatalkan: true),
    ]..sort((a, b) => b.sesi.waktu.compareTo(a.sesi.waktu));

    // P7: seluruh Scaffold (termasuk AppBar) dibatasi 560 px dan ditengahkan di atas
    // LatarHalaman, sehingga judul AppBar sejajar dengan isi di layar lebar.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        // P9: TabBar + TabBarView (Jadwal · Diikuti · Riwayat). 9-C7: judul
        // besar tergulir, TabBar menempel di bar kaca.
        child: DefaultTabController(
          length: 3,
          animationDuration: AppMotion.durasi(context, AppMotion.panjang),
          child: HalamanTabJudulBesar(
            judul: SirkelSayaStrings.judul,
            tabBar: _TabTersegmen(
              tabBar: TabBar(
                // 9-C8: pil kaca yang meregang saat meluncur antar-tab.
                indicator: IndikatorKaca.untuk(
                  scheme,
                  solid: context.kacaIsi.solid,
                ),
                indicatorAnimation: TabIndicatorAnimation.elastic,
                onTap: getarTab,
                tabs: [
                  const Tab(height: _tinggiTab, text: SirkelSayaStrings.jadwal),
                  Tab(
                    height: _tinggiTab,
                    text: SirkelSayaStrings.diikuti(diikuti.length),
                  ),
                  Tab(
                    height: _tinggiTab,
                    text: SirkelSayaStrings.riwayat(riwayat.length),
                  ),
                ],
              ),
            ),
            tab: [
              _tabJadwal(context, sesi, terdekat, sekarang),
              _tabDiikuti(diikuti),
              _tabRiwayat(context, riwayat, sekarang),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Tab Jadwal ----------------

  /// Kartu kecil "Bagaimana sesi X kemarin?" + tombol "Beri nilai" (tab Riwayat).
  Widget _kartuPenilaian(BuildContext context, Sesi sesi, DateTime sekarang) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Layar sudah mendengarkan SirkelProvider di build; di sini cukup membaca.
    final sirkel = Provider.of<SirkelProvider>(
      context,
      listen: false,
    ).cari(sesi.sirkelId);
    if (sirkel == null) return const SizedBox.shrink();

    // 9-C2: satu helper bersama dengan ajakan penilaian Beranda.
    final kapan = kapanSesiLalu(sesi.waktu, sekarang);

    return KartuKaca(
      margin: EdgeInsets.zero,
      ragam: RagamKaca.warna,
      color: context.kacaIsi.berwarna(scheme.tertiaryContainer),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.m,
          AppSizes.s,
          AppSizes.s,
          AppSizes.s,
        ),
        child: Row(
          children: [
            Icon(Icons.star_rounded, color: scheme.onTertiaryContainer),
            const SizedBox(width: AppSizes.sm),
            Expanded(
              // 9-E16: bersama padding kartunya, teks berjarak 12 dari tepi.
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
                child: Text(
                  SirkelSayaStrings.tanyaPenilaian(sirkel.mataKuliah, kapan),
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.s),
            KetukMengecil(
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onTertiaryContainer,
                ),
                onPressed: () => _beriNilai(sesi),
                child: const Text(SirkelSayaStrings.beriNilai),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _tabJadwal(
    BuildContext context,
    List<Sesi> sesi,
    Sesi? terdekat,
    DateTime sekarang,
  ) {
    final text = Theme.of(context).textTheme;

    // Minggu yang bisa dibuka dibatasi sampai sesi terakhir (minimal 14 hari).
    final hariTerakhir = sesi.isEmpty
        ? 0
        : jumlahHariMenuju(sesi.last.waktu, sekarang);
    final jumlah = jumlahMinggu(
      sekarang,
      hariTerakhir > _rentangMinimalHari ? hariTerakhir : _rentangMinimalHari,
    );
    final mingguKe = _mingguKe.clamp(0, jumlah - 1);
    final hari = _hariMinggu(sekarang, mingguKe);

    // Selalu ada satu tanggal terpilih (seperti kalender pada umumnya). Bila
    // pilihan tersimpan tidak ada di minggu yang tampil, dihitung ulang.
    final tersimpan = _hariTerpilih;
    final terpilih =
        tersimpan != null && hari.any((h) => tanggalSama(h, tersimpan))
        ? tersimpan
        : mingguKe == 0
        ? tanggalAwalTerpilih(hari, sesi, sekarang)
        : tanggalSetelahPindahMinggu(hari, sesi, sekarang.weekday);
    // Daftar hanya berisi sesi pada tanggal terpilih.
    final tampil = sesi.where((s) => tanggalSama(s.waktu, terpilih)).toList();
    final berikutnya = tampil.isEmpty
        ? sesiBerikutnyaSetelah(sesi, terpilih)
        : null;

    // 8-C3: jarak atas 0 (wadah tab pil sudah memberi jarak bawah) dan jarak
    // di bawah strip minggu 16 (dulu 20), mengimbangi tab setinggi 48 agar
    // tombol "Sesi berikutnya" tetap terlihat tanpa gulir di 360×800.
    return _isiJadwal([
      Row(
        children: [
          Expanded(
            child: Text(
              SirkelSayaStrings.rentangMinggu(
                formatTanggalBulan(hari.first),
                formatTanggalBulan(hari.last),
              ),
              style: text.titleSmall,
            ),
          ),
          KetukMengecil(
            child: IconButton(
              tooltip: SirkelSayaStrings.mingguSebelumnya,
              onPressed: mingguKe > 0
                  ? () => _pindahMinggu(mingguKe - 1, terpilih)
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
          ),
          KetukMengecil(
            child: IconButton(
              tooltip: SirkelSayaStrings.mingguBerikutnya,
              onPressed: mingguKe < jumlah - 1
                  ? () => _pindahMinggu(mingguKe + 1, terpilih)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSizes.xs),
      // Umpan balik: strip minggu bergeser sesuai arah panah (maju → dari kanan).
      ClipRect(
        child: AnimatedSwitcher(
          duration: AppMotion.durasi(context, AppMotion.panjang),
          switchInCurve: AppMotion.kurva,
          switchOutCurve: AppMotion.kurva,
          transitionBuilder: (child, animasi) => _geserMasuk(
            child,
            animasi,
            arah: _arahMinggu,
            masuk: child.key == ValueKey(mingguKe),
          ),
          child: KeyedSubtree(
            key: ValueKey(mingguKe),
            child: _stripMinggu(context, hari, terpilih, sesi, sekarang),
          ),
        ),
      ),
      const SizedBox(height: AppSizes.m),
      // Umpan balik: judul tanggal + daftar sesi berganti dengan geser + fade
      // sesuai arah (tanggal maju → masuk dari kanan).
      ClipRect(
        clipper: const PotongBayangan(),
        child: AnimatedSwitcher(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          switchInCurve: AppMotion.kurva,
          switchOutCurve: AppMotion.kurva,
          layoutBuilder: (sekarangTampil, sebelumnya) => Stack(
            alignment: Alignment.topCenter,
            children: [...sebelumnya, ?sekarangTampil],
          ),
          transitionBuilder: (child, animasi) => _geserMasuk(
            child,
            animasi,
            arah: _arahTanggal,
            masuk: child.key == ValueKey(terpilih),
          ),
          child: Column(
            key: ValueKey(terpilih),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                formatTanggalPanjang(terpilih),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSizes.sm),
              if (tampil.isNotEmpty)
                for (final (i, s) in tampil.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSizes.sm),
                  _kartuSesi(s, sekarang, terdekat: identical(s, terdekat)),
                ]
              else if (sesi.isEmpty)
                // 7-C4: belum ada sesi sama sekali → aksi "Cari sirkel".
                EmptyState(
                  ikon: Icons.event_available_outlined,
                  title: SirkelSayaStrings.jadwalKosongJudul,
                  message: SirkelSayaStrings.jadwalKosongPesan,
                  ringkas: true,
                  action: _tombolCariSirkel(),
                )
              else
                // Tombol "Sesi berikutnya" memakai slot action EmptyState (jarak seragam).
                // Versi ringkas agar tombol terlihat tanpa menggulir di 360×800.
                EmptyState(
                  ikon: Icons.event_busy_outlined,
                  title: SirkelSayaStrings.tidakAdaSesiJudul,
                  message: SirkelSayaStrings.tidakAdaSesiPesan,
                  ringkas: true,
                  // 7-C4: tanggal sesudah sesi terakhir → "Cari sirkel".
                  action: berikutnya == null
                      ? _tombolCariSirkel()
                      // 7.4b: aksi utama EmptyState = OutlinedButton.
                      : KetukMengecil(
                          child: OutlinedButton(
                            onPressed: () => _lompatKe(berikutnya, terpilih),
                            child: Text(
                              SirkelSayaStrings.sesiBerikutnya(
                                formatTanggal(berikutnya.waktu),
                              ),
                            ),
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    ]);
  }

  /// Bungkus sliver isi tab Jadwal; bagian-bagiannya masuk bertahap sekali.
  List<Widget> _isiJadwal(List<Widget> isi) => [
    SliverSafeArea(
      top: false,
      sliver: SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          0,
          AppSizes.pagePadding,
          AppSizes.pagePadding,
        ),
        sliver: SliverToBoxAdapter(child: MasukBertahap(children: isi)),
      ),
    ),
  ];

  /// Transisi geser + fade untuk AnimatedSwitcher. Anak baru ([masuk]) datang
  /// dari sisi [arah]; anak lama keluar ke sisi sebaliknya.
  Widget _geserMasuk(
    Widget child,
    Animation<double> animasi, {
    required int arah,
    required bool masuk,
  }) {
    final dari = Offset((masuk ? arah : -arah) * _porsiGeser, 0);
    return FadeTransition(
      opacity: animasi,
      child: SlideTransition(
        position: Tween(begin: dari, end: Offset.zero).animate(animasi),
        child: child,
      ),
    );
  }

  static const _porsiGeser = 0.25;

  /// Strip 7 hari. Pil berwarna primary di belakang angka meluncur ke tanggal
  /// yang dipilih ([PilKolom]), bukan melompat.
  Widget _stripMinggu(
    BuildContext context,
    List<DateTime> hari,
    DateTime terpilih,
    List<Sesi> sesi,
    DateTime sekarang,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final indeks = hari.indexWhere((h) => tanggalSama(h, terpilih));

    return Stack(
      children: [
        if (indeks >= 0)
          Positioned.fill(
            // Umpan balik: pil penanda meluncur ke tanggal yang baru dipilih
            // sambil melebar ke arahnya (9-C8: sama dengan pil tab bawah).
            child: PilKolom(
              key: SirkelSayaScreen.kunciPilTanggal,
              jumlah: hari.length,
              indeks: indeks,
              warna: scheme.primary,
              jarak: const EdgeInsets.symmetric(horizontal: AppSizes.xs / 2),
            ),
          ),
        // P6: Row berisi 7 sel hari yang lebarnya dibagi rata dengan Expanded.
        Row(
          children: [
            for (final tgl in hari)
              Expanded(
                child: _selHari(
                  context,
                  tgl,
                  terpilih: terpilih,
                  aktif: tanggalSama(tgl, terpilih),
                  hariIni: tanggalSama(tgl, sekarang),
                  // Titik hanya untuk tanggal yang benar-benar punya sesi.
                  bertitik: adaSesiPada(sesi, tgl),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Satu sesi memakai SesiCard (jam di dalam kartu, hierarki sama dengan
  /// Beranda). Sesi terdekat mendapat baris status + tombol di kartu yang sama.
  Widget _kartuSesi(Sesi sesi, DateTime sekarang, {required bool terdekat}) {
    // Layar sudah mendengarkan SirkelProvider di build; di sini cukup membaca.
    final sirkel = Provider.of<SirkelProvider>(
      context,
      listen: false,
    ).cari(sesi.sirkelId);
    if (sirkel == null) return const SizedBox.shrink();
    return SesiCard(
      sirkel: sirkel,
      sesi: sesi,
      sekarang: sekarang,
      onTap: () => _bukaSesi(sirkel, sesi),
      onAksi: terdekat ? () => _bukaSesi(sirkel, sesi) : null,
    );
  }

  Widget _selHari(
    BuildContext context,
    DateTime tgl, {
    required DateTime terpilih,
    required bool aktif,
    required bool hariIni,
    required bool bertitik,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Hari ini diberi warna primary agar mudah ditemukan walau belum dipilih.
    final warnaAngka = aktif
        ? scheme.onPrimary
        : (hariIni ? scheme.primary : scheme.onSurface);

    final durasiWarna = AppMotion.durasi(context, AppMotion.panjang);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs / 2),
      // 9-C9: angka hari membal saat diketuk, bersamaan dengan pil yang
      // meluncur ke sana.
      child: KetukMengecil(
        ukuran: UkuranKetuk.tombol,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => _pilihHari(tgl, terpilih),
          // P5: sel berbentuk pil; latar primary hari terpilih digambar oleh pil
          // bergerak di _stripMinggu, warna teks ikut berganti halus.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedDefaultTextStyle(
                  duration: durasiWarna,
                  style: text.bodySmall!.copyWith(
                    color: aktif ? scheme.onPrimary : scheme.onSurfaceVariant,
                  ),
                  child: Text(namaHariSingkat(tgl)),
                ),
                const SizedBox(height: AppSizes.xs),
                AnimatedDefaultTextStyle(
                  duration: durasiWarna,
                  style: text.titleLarge!.copyWith(color: warnaAngka),
                  child: Text('${tgl.day}'),
                ),
                const SizedBox(height: AppSizes.xs),
                // Titik tetap memakan tempat walau tersembunyi, agar tinggi semua sel sama.
                Visibility(
                  visible: bertitik,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Container(
                    width: _ukuranTitik,
                    height: _ukuranTitik,
                    decoration: BoxDecoration(
                      color: aktif ? scheme.onPrimary : scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Tab Diikuti ----------------

  List<Widget> _tabDiikuti(List<Sirkel> diikuti) {
    if (diikuti.isEmpty) {
      return _kosong(
        ikon: Icons.groups_outlined,
        judul: SirkelSayaStrings.sirkelKosongJudul,
        pesan: SirkelSayaStrings.sirkelKosongPesan,
        aksi: _tombolCariSirkel(),
      );
    }
    final sirkelProvider = Provider.of<SirkelProvider>(context, listen: false);
    return _daftarKartu(
      jumlah: diikuti.length,
      jarak: AppSizes.m,
      bangun: (context, i) {
        final s = diikuti[i];
        return SirkelCard(
          sirkel: s,
          // Sirkel buatan sendiri diberi label peran.
          labelPeran: sirkelProvider.adalahMentor(s.id)
              ? SirkelSayaStrings.kamuMentor
              : null,
          // 9-C9: kartu membesar menjadi Detail sirkel (dulu Hero sampul).
          onBuka: bukaDetailSirkel,
        );
      },
    );
  }

  // ---------------- Tab Riwayat ----------------

  /// Sirkel yang sudah selesai (terbaru di atas). Peserta: kartu penilaian
  /// "Bagaimana sesi …?" + Beri nilai bila belum dinilai, atau bintang yang
  /// sudah diberikan. Sirkel yang dipandu sendiri tidak dinilai.
  /// 9-C3: sirkel dibatalkan ikut tampil berlabel Dibatalkan (SirkelCard),
  /// tanpa penilaian dan tanpa jam belajar; ketuk → Detail Sirkel.
  List<Widget> _tabRiwayat(
    BuildContext context,
    List<_ItemRiwayat> riwayat,
    DateTime sekarang,
  ) {
    if (riwayat.isEmpty) {
      // 7-C4: "Lihat jadwal" pindah ke tab Jadwal bila ada sesi mendatang;
      // bila jadwal juga kosong, "Cari sirkel" ke Jelajah. Builder dipakai
      // agar DefaultTabController (di bawah context layar) bisa ditemukan.
      final adaJadwal = Provider.of<SirkelProvider>(
        context,
        listen: false,
      ).jadwal(sekarang).isNotEmpty;
      return _kosong(
        ikon: Icons.history,
        judul: SirkelSayaStrings.riwayatKosongJudul,
        pesan: SirkelSayaStrings.riwayatKosongPesan,
        aksi: adaJadwal
            ? Builder(
                builder: (context) => KetukMengecil(
                  child: OutlinedButton(
                    onPressed: () => DefaultTabController.of(context).animateTo(
                      0,
                      duration: AppMotion.durasi(context, AppMotion.sedang),
                      curve: AppMotion.kurva,
                    ),
                    child: const Text(SirkelSayaStrings.lihatJadwal),
                  ),
                ),
              )
            : _tombolCariSirkel(),
      );
    }
    final sirkelProvider = Provider.of<SirkelProvider>(context, listen: false);
    return _daftarKartu(
      jumlah: riwayat.length,
      jarak: AppSizes.l,
      bangun: (context, i) {
        final (:sesi, :dibatalkan) = riwayat[i];
        final sirkel = sirkelProvider.cari(sesi.sirkelId);
        if (sirkel == null) return const SizedBox.shrink();
        final mentor = sirkelProvider.adalahMentor(sirkel.id);
        final bintang = sirkelProvider.bintangSesi(sesi);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SirkelCard(
              sirkel: sirkel,
              labelPeran: mentor ? SirkelSayaStrings.kamuMentor : null,
              onBuka: bukaDetailSirkel,
            ),
            if (!mentor && !dibatalkan) ...[
              const SizedBox(height: AppSizes.sm),
              // Umpan balik: kartu penilaian berganti menjadi bintang setelah dinilai.
              AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.sedang),
                child: bintang == null
                    ? KeyedSubtree(
                        key: const ValueKey('belum-dinilai'),
                        child: _kartuPenilaian(context, sesi, sekarang),
                      )
                    : _NilaiDiberikan(
                        key: const ValueKey('sudah-dinilai'),
                        bintang: bintang,
                      ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// 9-C3: satu item tab Riwayat: sesi selesai atau sirkel dibatalkan.
typedef _ItemRiwayat = ({Sesi sesi, bool dibatalkan});

/// Baris bintang yang sudah diberikan pengguna, misalnya ★★★★☆ "Nilaimu".
class _NilaiDiberikan extends StatelessWidget {
  const _NilaiDiberikan({super.key, required this.bintang});

  final int bintang;

  static const _jumlahBintang = 5;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: SirkelSayaStrings.nilaimuSemantik(bintang),
      excludeSemantics: true,
      child: Align(
        alignment: Alignment.centerLeft,
        child: PilKaca(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                SirkelSayaStrings.nilaimu,
                style: text.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: AppSizes.s),
              for (var i = 1; i <= _jumlahBintang; i++)
                Icon(
                  i <= bintang
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: AppSizes.xl,
                  color: scheme.tertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 8-C3: TabBar di dalam wadah pil (9-E15: kaca isi) sehingga tampak
/// seperti tombol tersegmen; indikatornya pil kaca (9-C8).
class _TabTersegmen extends StatelessWidget implements PreferredSizeWidget {
  const _TabTersegmen({required this.tabBar});

  final TabBar tabBar;

  /// Jarak wadah ke tab (2) dan ke isi di bawahnya (4): tinggi total bagian
  /// bawah AppBar = 48 + 2 (garis indikator TabBar) + 2×2 + 4 = 58, hanya
  /// 10 px di atas TabBar polos dulu (48); selisihnya dibayar di _tabJadwal.
  static const _jarakDalam = AppSizes.xs / 2;
  static const _jarakBawah = AppSizes.xs;

  @override
  Size get preferredSize => Size.fromHeight(
    tabBar.preferredSize.height + _jarakDalam * 2 + _jarakBawah,
  );

  @override
  Widget build(BuildContext context) {
    final bahan = context.kacaIsi;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        _jarakBawah,
      ),
      child: WadahKaca(
        ragam: RagamKaca.isian,
        warna: bahan.isian,
        bentuk: bahan.kapsul,
        padding: const EdgeInsets.all(_jarakDalam),
        child: tabBar,
      ),
    );
  }
}
