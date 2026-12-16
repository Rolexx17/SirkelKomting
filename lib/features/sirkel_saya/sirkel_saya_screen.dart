import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/sesi_card.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../state/sirkel_provider.dart';
import '../sirkel/detail_sirkel_screen.dart';
import 'jadwal_util.dart';
import 'sirkel_saya_strings.dart';
import 'widgets/penilaian_sheet.dart';
import 'widgets/sesi_sheet.dart';

enum _Segmen { jadwal, sirkel }

/// Layar Sirkel Saya: jadwal sesi per hari seperti kalender (selalu ada satu
/// tanggal terpilih), detail tiap sesi lewat bottom sheet, dan daftar sirkel diikuti.
class SirkelSayaScreen extends StatefulWidget {
  const SirkelSayaScreen({super.key});

  /// Key pil penanda tanggal terpilih di strip minggu (dipakai test).
  static const kunciPilTanggal = ValueKey('pil-tanggal-terpilih');

  @override
  State<SirkelSayaScreen> createState() => _SirkelSayaScreenState();
}

class _SirkelSayaScreenState extends State<SirkelSayaScreen> {
  _Segmen _segmen = _Segmen.jadwal;

  /// 0 = minggu ini, 1 = minggu depan, dan seterusnya (selama masih ada data jadwal).
  int _mingguKe = 0;

  /// Tanggal yang dipilih di strip. null = belum dipilih, sehingga dipakai
  /// [tanggalAwalTerpilih] (hari ini atau tanggal bersesi pertama minggu ini).
  DateTime? _hariTerpilih;

  static const _ukuranTitik = 6.0;

  /// Strip minggu minimal mencakup 14 hari ke depan (lebih bila ada sesi lebih jauh).
  static const _rentangMinimalHari = 14;

  /// Arah perubahan terakhir: 1 = maju (tanggal/minggu berikutnya), -1 = mundur.
  /// Menentukan dari sisi mana strip minggu dan daftar sesi bergeser masuk.
  int _arahMinggu = 1;
  int _arahTanggal = 1;

  // Perubahan data (nilai terkirim, keluar sirkel) diterima lewat SirkelProvider,
  // jadi layar tidak perlu dibangun ulang manual setelah sheet/Detail ditutup.
  Future<void> _beriNilai(Sesi sesi) => showPenilaianSheet(context, sesi: sesi);

  /// [argumen]: id sirkel (String) atau [DetailSirkelArgumen] berisi tag Hero.
  Future<void> _bukaDetail(Object argumen) async {
    await Navigator.of(context)
        .pushNamed(AppRoutes.detailSirkel, arguments: argumen);
  }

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
        selisihHari(seninDari(sekarang), seninDari(sesi.waktu)) ~/ 7;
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
    final diikuti = sirkelProvider.diikuti;
    // Sesi sirkel yang diikuti yang belum selesai, urut waktu (data milik Ethan).
    final sesi = sirkelProvider.jadwal(sekarang);
    final terdekat = sesiTerdekat(sesi, sekarang);

    // P7: seluruh Scaffold (termasuk AppBar) dibatasi 560 px dan ditengahkan di atas
    // latar surface, sehingga judul AppBar sejajar dengan isi di layar lebar.
    return ColoredBox(
      color: scheme.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Scaffold(
            appBar: AppBar(title: const Text(SirkelSayaStrings.judul)),
            body: SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.s,
                      AppSizes.pagePadding,
                      AppSizes.m,
                    ),
                    // P4: SegmentedButton Material 3 untuk berpindah dua tampilan.
                    child: SegmentedButton<_Segmen>(
                      expandedInsets: EdgeInsets.zero,
                      segments: [
                        const ButtonSegment(
                          value: _Segmen.jadwal,
                          label: Text(SirkelSayaStrings.jadwal),
                        ),
                        ButtonSegment(
                          value: _Segmen.sirkel,
                          label: Text(SirkelSayaStrings.sirkel(diikuti.length)),
                        ),
                      ],
                      selected: {_segmen},
                      onSelectionChanged: (pilihan) =>
                          setState(() => _segmen = pilihan.first),
                    ),
                  ),
                  Expanded(
                    child: _segmen == _Segmen.jadwal
                        ? _tabJadwal(context, sesi, terdekat, sekarang)
                        : _tabSirkel(diikuti),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Tab Jadwal ----------------

  /// Kartu kecil "Bagaimana sesi X kemarin?" + tombol "Beri nilai".
  Widget _kartuPenilaian(BuildContext context, Sesi sesi, DateTime sekarang) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Layar sudah mendengarkan SirkelProvider di build; di sini cukup membaca.
    final sirkel = Provider.of<SirkelProvider>(
      context,
      listen: false,
    ).cari(sesi.sirkelId);
    if (sirkel == null) return const SizedBox.shrink();

    final kemarin = sekarang.subtract(const Duration(days: 1));
    final kapan = hariSama(sesi.waktu, sekarang)
        ? SirkelSayaStrings.hariIni
        : hariSama(sesi.waktu, kemarin)
        ? SirkelSayaStrings.kemarin
        : SirkelSayaStrings.hariLalu(namaHariDari(sesi.waktu));

    return Card.filled(
      margin: EdgeInsets.zero,
      color: scheme.tertiaryContainer,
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
              child: Text(
                SirkelSayaStrings.tanyaPenilaian(sirkel.mataKuliah, kapan),
                style: text.bodyMedium?.copyWith(
                  color: scheme.onTertiaryContainer,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.s),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: scheme.onTertiaryContainer,
              ),
              onPressed: () => _beriNilai(sesi),
              child: const Text(SirkelSayaStrings.beriNilai),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabJadwal(
    BuildContext context,
    List<Sesi> sesi,
    Sesi? terdekat,
    DateTime sekarang,
  ) {
    final text = Theme.of(context).textTheme;

    // Minggu yang bisa dibuka dibatasi sampai sesi terakhir (minimal 14 hari).
    final hariTerakhir = sesi.isEmpty
        ? 0
        : selisihHari(sekarang, sesi.last.waktu);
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
        tersimpan != null && hari.any((h) => hariSama(h, tersimpan))
        ? tersimpan
        : mingguKe == 0
        ? tanggalAwalTerpilih(hari, sesi, sekarang)
        : tanggalSetelahPindahMinggu(hari, sesi, sekarang.weekday);
    // Daftar hanya berisi sesi pada tanggal terpilih.
    final tampil = sesi.where((s) => hariSama(s.waktu, terpilih)).toList();
    final berikutnya = tampil.isEmpty
        ? sesiBerikutnyaSetelah(sesi, terpilih)
        : null;
    // Satu kartu penilaian untuk sesi selesai terbaru yang belum dinilai.
    final perluDinilai = context
        .watch<SirkelProvider>()
        .perluDinilai(sekarang)
        .firstOrNull;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        AppSizes.pagePadding,
      ),
      children: [
        if (perluDinilai != null) ...[
          _kartuPenilaian(context, perluDinilai, sekarang),
          const SizedBox(height: AppSizes.sm),
        ],
        Row(
          children: [
            Expanded(
              child: Text(
                SirkelSayaStrings.rentangMinggu(
                  tanggalSingkat(hari.first),
                  tanggalSingkat(hari.last),
                ),
                style: text.titleSmall,
              ),
            ),
            IconButton(
              tooltip: SirkelSayaStrings.mingguSebelumnya,
              onPressed: mingguKe > 0
                  ? () => _pindahMinggu(mingguKe - 1, terpilih)
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: SirkelSayaStrings.mingguBerikutnya,
              onPressed: mingguKe < jumlah - 1
                  ? () => _pindahMinggu(mingguKe + 1, terpilih)
                  : null,
              icon: const Icon(Icons.chevron_right),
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
        const SizedBox(height: AppSizes.l),
        // Umpan balik: judul tanggal + daftar sesi berganti dengan geser + fade
        // sesuai arah (tanggal maju → masuk dari kanan).
        ClipRect(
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
                Text(tanggalPanjang(terpilih), style: text.titleMedium),
                const SizedBox(height: AppSizes.sm),
                if (tampil.isNotEmpty)
                  for (final (i, s) in tampil.indexed) ...[
                    if (i > 0) const SizedBox(height: AppSizes.sm),
                    _kartuSesi(s, sekarang, terdekat: identical(s, terdekat)),
                  ]
                else if (sesi.isEmpty)
                  const EmptyState(
                    title: SirkelSayaStrings.jadwalKosongJudul,
                    message: SirkelSayaStrings.jadwalKosongPesan,
                    ringkas: true,
                  )
                else
                  // Tombol "Sesi berikutnya" memakai slot action EmptyState (jarak seragam).
                  // Versi ringkas agar tombol terlihat tanpa menggulir di 360×800.
                  EmptyState(
                    title: SirkelSayaStrings.tidakAdaSesiJudul,
                    message: SirkelSayaStrings.tidakAdaSesiPesan,
                    ringkas: true,
                    action: berikutnya == null
                        ? null
                        : TextButton(
                            onPressed: () => _lompatKe(berikutnya, terpilih),
                            child: Text(
                              SirkelSayaStrings.sesiBerikutnya(
                                SirkelSayaStrings.hariTanggal(
                                  namaHariDari(berikutnya.waktu),
                                  tanggalSingkat(berikutnya.waktu),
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
  }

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

  /// Strip 7 hari. Pil berwarna primary di belakang angka bergeser halus ke
  /// tanggal yang dipilih (AnimatedAlign), bukan melompat.
  Widget _stripMinggu(
    BuildContext context,
    List<DateTime> hari,
    DateTime terpilih,
    List<Sesi> sesi,
    DateTime sekarang,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final indeks = hari.indexWhere((h) => hariSama(h, terpilih));

    return Stack(
      children: [
        if (indeks >= 0)
          Positioned.fill(
            // Umpan balik: pil penanda bergeser ke tanggal yang baru dipilih.
            child: AnimatedAlign(
              key: SirkelSayaScreen.kunciPilTanggal,
              alignment: Alignment(-1 + 2 * indeks / (hari.length - 1), 0),
              duration: AppMotion.durasi(context, AppMotion.panjang),
              curve: AppMotion.kurva,
              child: FractionallySizedBox(
                widthFactor: 1 / hari.length,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.xs / 2,
                  ),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.primary,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
              ),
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
                  aktif: hariSama(tgl, terpilih),
                  hariIni: hariSama(tgl, sekarang),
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
                child: Text(SirkelSayaStrings.namaHariSingkat[tgl.weekday - 1]),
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
    );
  }

  // ---------------- Tab Sirkel ----------------

  Widget _tabSirkel(List<Sirkel> diikuti) {
    if (diikuti.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSizes.pagePadding),
        child: EmptyState(
          title: SirkelSayaStrings.sirkelKosongJudul,
          message: SirkelSayaStrings.sirkelKosongPesan,
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        AppSizes.pagePadding,
      ),
      itemCount: diikuti.length,
      separatorBuilder: (context, i) => const SizedBox(height: AppSizes.m),
      itemBuilder: (context, i) {
        final tag = SirkelCard.tagSampul('sirkel-saya', diikuti[i].id);
        // Sampul terbang ke header Detail (tag konteks Sirkel Saya).
        return SirkelCard(
          sirkel: diikuti[i],
          heroTag: tag,
          onTap: () =>
              _bukaDetail(DetailSirkelArgumen(diikuti[i].id, heroTag: tag)),
        );
      },
    );
  }
}
