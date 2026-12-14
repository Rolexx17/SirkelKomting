import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/sesi_card.dart';
import '../../shared/widgets/sirkel_card.dart';
import 'jadwal_util.dart';
import 'sirkel_saya_strings.dart';
import 'widgets/penilaian_sheet.dart';
import 'widgets/sesi_sheet.dart';

enum _Segmen { jadwal, sirkel }

/// Layar Sirkel Saya: jadwal sesi per hari seperti kalender (selalu ada satu
/// tanggal terpilih), detail tiap sesi lewat bottom sheet, dan daftar sirkel diikuti.
class SirkelSayaScreen extends StatefulWidget {
  const SirkelSayaScreen({super.key});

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

  Future<void> _beriNilai(Sesi sesi) async {
    final terkirim = await showPenilaianSheet(context, sesi: sesi);
    // Sesi yang sudah dinilai hilang dari daftar, jadi kartu penilaian ikut hilang.
    if (terkirim == true && mounted) setState(() {});
  }

  Future<void> _bukaDetail(String sirkelId) async {
    await Navigator.of(context).pushNamed(AppRoutes.detailSirkel, arguments: sirkelId);
    if (mounted) setState(() {});
  }

  /// Membuka sheet detail sesi lalu membangun ulang jadwal (sirkel bisa saja
  /// ditinggalkan lewat Detail Sirkel yang dibuka dari sheet).
  Future<void> _bukaSesi(Sirkel sirkel, Sesi sesi) async {
    await showSesiSheet(context, sirkel: sirkel, sesi: sesi);
    if (mounted) setState(() {});
  }

  /// Tujuh tanggal (Senin–Minggu) pada minggu ke-[mingguKe] dari [sekarang].
  List<DateTime> _hariMinggu(DateTime sekarang, int mingguKe) => mingguDari(
        DateTime(sekarang.year, sekarang.month, sekarang.day + 7 * mingguKe),
      );

  /// Pindah minggu dengan panah: tanggal terpilih ikut pindah ke hari yang sama
  /// di minggu itu (atau tanggal bersesi pertama bila hari itu kosong).
  void _pindahMinggu(int mingguKe, DateTime terpilihLama) {
    final minggu = _hariMinggu(DateTime.now(), mingguKe);
    setState(() {
      _mingguKe = mingguKe;
      _hariTerpilih = tanggalSetelahPindahMinggu(
        minggu,
        DummyData.jadwalSesi,
        terpilihLama.weekday,
      );
    });
  }

  void _pilihHari(DateTime tgl) => setState(() => _hariTerpilih = awalHari(tgl));

  /// Tombol "Sesi berikutnya": memilih tanggal sesi itu, pindah minggu bila perlu.
  void _lompatKe(Sesi sesi) {
    final sekarang = DateTime.now();
    setState(() {
      _mingguKe = selisihHari(seninDari(sekarang), seninDari(sesi.waktu)) ~/ 7;
      _hariTerpilih = awalHari(sesi.waktu);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sekarang = DateTime.now();
    final diikuti = DummyData.sirkelDiikuti;
    // Sesi dari semua sirkel yang diikuti, sekarang s.d. 14 hari ke depan (data milik Ethan).
    final sesi = DummyData.jadwalSesi;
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
    final sirkel = DummyData.cariSirkel(sesi.sirkelId);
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

    // Data jadwal mencakup 14 hari, jadi minggu yang bisa dibuka dibatasi.
    final jumlah = jumlahMinggu(sekarang, DummyData.rentangJadwalHari);
    final mingguKe = _mingguKe.clamp(0, jumlah - 1);
    final hari = _hariMinggu(sekarang, mingguKe);

    // Selalu ada satu tanggal terpilih (seperti kalender pada umumnya). Bila
    // pilihan tersimpan tidak ada di minggu yang tampil, dihitung ulang.
    final tersimpan = _hariTerpilih;
    final terpilih = tersimpan != null && hari.any((h) => hariSama(h, tersimpan))
        ? tersimpan
        : mingguKe == 0
            ? tanggalAwalTerpilih(hari, sesi, sekarang)
            : tanggalSetelahPindahMinggu(hari, sesi, sekarang.weekday);
    // Daftar hanya berisi sesi pada tanggal terpilih.
    final tampil = sesi.where((s) => hariSama(s.waktu, terpilih)).toList();
    final berikutnya =
        tampil.isEmpty ? sesiBerikutnyaSetelah(sesi, terpilih) : null;
    // Satu kartu penilaian untuk sesi selesai terbaru yang belum dinilai.
    final perluDinilai = DummyData.sesiPerluDinilaiSejak(sekarang).firstOrNull;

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
        // P6: Row berisi 7 sel hari yang lebarnya dibagi rata dengan Expanded.
        Row(
          children: [
            for (final tgl in hari)
              Expanded(
                child: _selHari(
                  context,
                  tgl,
                  aktif: hariSama(tgl, terpilih),
                  hariIni: hariSama(tgl, sekarang),
                  // Titik hanya untuk tanggal yang benar-benar punya sesi.
                  bertitik: adaSesiPada(sesi, tgl),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSizes.l),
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
          )
        else
          // Tombol "Sesi berikutnya" memakai slot action EmptyState (jarak seragam).
          EmptyState(
            title: SirkelSayaStrings.tidakAdaSesiJudul,
            message: SirkelSayaStrings.tidakAdaSesiPesan,
            action: berikutnya == null
                ? null
                : TextButton(
                    onPressed: () => _lompatKe(berikutnya),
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
    );
  }

  /// Satu sesi memakai SesiCard (jam di dalam kartu, hierarki sama dengan
  /// Beranda). Sesi terdekat mendapat baris status + tombol di kartu yang sama.
  Widget _kartuSesi(Sesi sesi, DateTime sekarang, {required bool terdekat}) {
    final sirkel = DummyData.cariSirkel(sesi.sirkelId);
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs / 2),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => _pilihHari(tgl),
        // P5: Container berbentuk pil; berwarna primary hanya untuk hari terpilih.
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
          decoration: ShapeDecoration(
            color: aktif ? scheme.primary : null,
            shape: const StadiumBorder(),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                SirkelSayaStrings.namaHariSingkat[tgl.weekday - 1],
                style: text.bodySmall?.copyWith(
                  color: aktif ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.xs),
              Text('${tgl.day}', style: text.titleLarge?.copyWith(color: warnaAngka)),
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
      itemBuilder: (context, i) => SirkelCard(
        sirkel: diikuti[i],
        onTap: () => _bukaDetail(diikuti[i].id),
      ),
    );
  }
}
