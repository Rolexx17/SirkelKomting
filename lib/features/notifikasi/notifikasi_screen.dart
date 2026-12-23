import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/models/notifikasi.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_mengambang.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/pegas_terpilih.dart';
import '../../shared/widgets/tarik_segarkan.dart';
import '../../state/notifikasi_provider.dart';
import '../shell/main_shell.dart';
import 'notifikasi_strings.dart';

/// Kategori filter di layar Notifikasi. Satu kategori mencakup beberapa jenis.
enum KategoriNotifikasi { semua, sesi, sirkel, akun }

/// Kategori sebuah jenis notifikasi: sesi & jadwal → Sesi, diterima & materi
/// → Sirkel, lencana & mentor → Akun.
KategoriNotifikasi kategoriDari(JenisNotifikasi jenis) => switch (jenis) {
  JenisNotifikasi.sesi || JenisNotifikasi.jadwal => KategoriNotifikasi.sesi,
  JenisNotifikasi.diterima ||
  JenisNotifikasi.materi => KategoriNotifikasi.sirkel,
  JenisNotifikasi.lencana || JenisNotifikasi.mentor => KategoriNotifikasi.akun,
};

/// Notifikasi yang termasuk [kategori]; "Semua" mengembalikan seluruh daftar.
List<Notifikasi> saringNotifikasi(
  List<Notifikasi> daftar,
  KategoriNotifikasi kategori,
) {
  if (kategori == KategoriNotifikasi.semua) return daftar;
  return daftar.where((n) => kategoriDari(n.jenis) == kategori).toList();
}

/// Jumlah notifikasi belum dibaca di [kategori], untuk angka di chip filter.
int jumlahBelumDibaca(List<Notifikasi> daftar, KategoriNotifikasi kategori) =>
    saringNotifikasi(daftar, kategori).where((n) => n.belumDibaca).length;

/// Notifikasi yang membuka sesuatu saat diketuk (detail sirkel atau Profil).
bool notifikasiBisaDibuka(Notifikasi n) =>
    n.sirkelId != null ||
    n.jenis == JenisNotifikasi.lencana ||
    n.jenis == JenisNotifikasi.mentor;

/// 9-C1: aksi mengetuk notifikasi, dipakai bersama layar Notifikasi dan
/// BannerKabar agar tujuannya selalu sama: tandai dibaca, lalu sirkel →
/// Detail sirkel, lencana/mentor → tab Profil, lainnya → layar Notifikasi
/// (dari layar Notifikasi sendiri: tetap di sana).
///
/// [navigator] = Navigator aplikasi; [dariLayarNotifikasi] true bila diketuk di
/// daftar Notifikasi (lencana/mentor: tutup layar dengan
/// [NotifikasiScreen.hasilBukaProfil] agar Beranda membuka tab Profil).
void ketukNotifikasi(
  NavigatorState navigator,
  NotifikasiProvider provider,
  Notifikasi n, {
  required bool dariLayarNotifikasi,
}) {
  provider.tandaiDibaca(n.id);

  final sirkelId = n.sirkelId;
  if (sirkelId != null) {
    navigator.pushNamed(AppRoutes.detailSirkel, arguments: sirkelId);
  } else if (n.jenis == JenisNotifikasi.lencana ||
      n.jenis == JenisNotifikasi.mentor) {
    // Lencana dan status mentor tampil di Profil.
    if (dariLayarNotifikasi) {
      navigator.pop(NotifikasiScreen.hasilBukaProfil);
    } else {
      MainShell.kembaliKeShell(
        navigator.context,
        (shell) => shell.pindahTab(MainShell.tabProfil),
        tabCadangan: MainShell.tabProfil,
      );
    }
  } else if (!dariLayarNotifikasi) {
    navigator.pushNamed(AppRoutes.notifikasi);
  }
}

/// 9-C21: label tombol kartu kabar [n], sesuai tujuan [ketukNotifikasi].
String labelTujuan(Notifikasi n) => n.sirkelId != null
    ? NotifikasiStrings.lihatSirkel
    : n.jenis == JenisNotifikasi.lencana || n.jenis == JenisNotifikasi.mentor
    ? NotifikasiStrings.bukaProfil
    : NotifikasiStrings.bukaNotifikasi;

/// Layar Notifikasi: daftar kabar per grup ("Hari ini", "Minggu ini")
/// dengan status belum dibaca dari NotifikasiProvider (badge ikut berubah).
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  /// Hasil `Navigator.pop` saat notifikasi lencana/mentor diketuk; Beranda lalu membuka tab Profil.
  static const hasilBukaProfil = 'profil';

  /// Memecah teks di tanda `**`: potongan berindeks ganjil (yang diapit `**`)
  /// diberi [gayaTebal], sisanya memakai gaya induk TextSpan.
  /// Contoh: "Lencana baru: **Rajin Hadir**." → [TextSpan("Lencana baru: "),
  /// TextSpan("Rajin Hadir", tebal), TextSpan(".")].
  static List<TextSpan> uraiTebal(String teks, TextStyle? gayaTebal) {
    final potongan = teks.split(NotifikasiStrings.penandaTebal);
    return [
      for (var i = 0; i < potongan.length; i++)
        if (potongan[i].isNotEmpty)
          TextSpan(text: potongan[i], style: i.isOdd ? gayaTebal : null),
    ];
  }

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  static const _ukuranTitik = 8.0;

  /// 9-E15: kepekatan lapisan primaryContainer di baris yang belum dibaca.
  static const _alfaBelumDibaca = 0.5;

  KategoriNotifikasi _kategori = KategoriNotifikasi.semua;

  /// Disimpan agar bisa dipakai di dispose (context tidak boleh dibaca di sana).
  late final NotifikasiProvider _notifikasi;

  @override
  void initState() {
    super.initState();
    _notifikasi = context.read<NotifikasiProvider>();
    // 9-C1: selama layar ini terbuka kabar baru langsung terlihat di daftar,
    // jadi banner tidak dimunculkan. Setelah frame pertama agar
    // notifyListeners tidak terjadi saat build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notifikasi.aturLayarNotifikasi(terbuka: true);
    });
  }

  @override
  void dispose() {
    _notifikasi.aturLayarNotifikasi(terbuka: false);
    super.dispose();
  }

  /// Geser ke kanan pada notifikasi belum dibaca = tandai dibaca. Item tidak
  /// dihapus (confirmDismiss mengembalikan false), hanya status bacanya berubah.
  Future<bool> _geserTandaiDibaca(Notifikasi n) async {
    context.read<NotifikasiProvider>().tandaiDibaca(n.id);
    return false;
  }

  void _tandaiSemuaDibaca() {
    // Status global di NotifikasiProvider, sehingga Badge lonceng di Beranda
    // ikut hilang tanpa perlu dibangun ulang manual.
    context.read<NotifikasiProvider>().tandaiSemuaDibaca();
  }

  /// 7.3b: "Jelajahi sirkel" saat belum ada notifikasi sama sekali: kembali ke
  /// MainShell (menutup Notifikasi) lalu membuka tab Jelajah tanpa filter.
  /// 7.4: memakai helper bersama MainShell.kembaliKeShell.
  void _jelajahiSirkel() =>
      MainShell.kembaliKeShell(context, (shell) => shell.bukaJelajah());

  /// 7.3b: "Lihat semua notifikasi" saat kategori terpilih kosong.
  void _lihatSemua() => setState(() => _kategori = KategoriNotifikasi.semua);

  /// 9-C1: aksi bersama dengan BannerKabar (lihat [ketukNotifikasi]).
  void _ketuk(Notifikasi n) => ketukNotifikasi(
    Navigator.of(context),
    context.read<NotifikasiProvider>(),
    n,
    dariLayarNotifikasi: true,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final notifikasi = context.watch<NotifikasiProvider>();
    final semua = notifikasi.daftar;
    final adaBelumDibaca = notifikasi.adaBelumDibaca;
    final daftar = saringNotifikasi(semua, _kategori);

    // Urutan grup mengikuti urutan kemunculan di data ("Hari ini" lalu "Minggu ini").
    final grup = <String>[];
    for (final n in daftar) {
      if (!grup.contains(n.grup)) grup.add(n.grup);
    }

    // P7: seluruh Scaffold (termasuk AppBar) dibatasi 560 px dan ditengahkan di atas
    // LatarHalaman, sehingga judul & "Tandai dibaca" sejajar dengan isi di layar lebar.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: Scaffold(
          // 9-C6: judul besar gaya iOS yang menciut menjadi kapsul kaca.
          body: CustomScrollView(
            slivers: [
              SliverJudulBesar(
                judul: NotifikasiStrings.judul,
                bisaDisegarkan: true,
                actions: [
                  // Ikon + tooltip agar bar tidak sesak di 360 px;
                  // nonaktif bila semua sudah dibaca.
                  TombolBar(
                    child: IconButton(
                      icon: const Icon(Icons.done_all),
                      tooltip: NotifikasiStrings.tandaiSemuaDibaca,
                      onPressed: adaBelumDibaca ? _tandaiSemuaDibaca : null,
                    ),
                  ),
                  const SizedBox(width: AppSizes.s),
                ],
              ),
              // 9-C7: pengingat sesi & kabar mentor dihitung ulang dari jam
              // sekarang.
              SliverTarikSegarkan(
                onSegarkan: () => context.read<NotifikasiProvider>().segarkan(),
              ),
              // 7.3b: kedua keadaan kosong selalu punya aksi lanjutan (aksi
              // utama OutlinedButton). Sisa layar diisi EmptyState di tengah;
              // bila tidak muat (HP landscape) halaman bisa digulir.
              if (semua.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.pagePadding),
                      child: ItemMasukBertahap(
                        indeks: 0,
                        child: EmptyState(
                          ikon: Icons.notifications_none,
                          title: NotifikasiStrings.kosongJudul,
                          message: NotifikasiStrings.kosongPesan,
                          action: KetukMengecil(
                            child: OutlinedButton(
                              onPressed: _jelajahiSirkel,
                              child: const Text(
                                NotifikasiStrings.jelajahiSirkel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverSafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: AppSizes.pagePadding),
                  // P6: SliverList vertikal berisi chip, judul grup, dan item.
                  sliver: SliverList.list(
                    children: [
                      for (final (i, isi) in _isiDaftar(
                        daftar,
                        grup,
                        scheme,
                        text,
                      ).indexed)
                        // Isi pertama masuk bertahap; sisanya langsung agar
                        // tidak terlambat muncul saat digulir.
                        if (i < AppMotion.maksBertahap)
                          ItemMasukBertahap(indeks: i, child: isi)
                        else
                          isi,
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Isi daftar dari atas: chip kategori, lalu judul grup + item-itemnya, atau
  /// EmptyState bila kategori terpilih kosong.
  List<Widget> _isiDaftar(
    List<Notifikasi> daftar,
    List<String> grup,
    ColorScheme scheme,
    TextTheme text,
  ) => [
    // P10: Consumer — baris chip kategori (Badge.count per kategori) membaca
    // NotifikasiProvider sendiri; builder-nya dipanggil ulang setiap jumlah
    // belum dibaca berubah.
    Consumer<NotifikasiProvider>(
      builder: (context, notifikasi, _) => _filterKategori(notifikasi.daftar),
    ),
    if (daftar.isEmpty)
      Padding(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: EmptyState(
          ikon: Icons.filter_list,
          title: NotifikasiStrings.kategoriKosongJudul,
          message: NotifikasiStrings.kategoriKosongPesan,
          action: KetukMengecil(
            child: OutlinedButton(
              onPressed: _lihatSemua,
              child: const Text(NotifikasiStrings.lihatSemuaNotifikasi),
            ),
          ),
        ),
      ),
    for (final g in grup) ...[
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          AppSizes.m,
          AppSizes.pagePadding,
          AppSizes.s,
        ),
        child: Text(
          g,
          style: text.titleSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      // 9-E15: satu kartu kaca per grup, bukan satu per baris.
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
        child: KartuKaca(
          child: Column(
            children: [
              for (final n in daftar.where((x) => x.grup == g))
                _itemBisaDigeser(context, n),
            ],
          ),
        ),
      ),
    ],
  ];

  /// Deretan ChoiceChip kategori; jumlah belum dibaca tampil sebagai Badge angka.
  Widget _filterKategori(List<Notifikasi> semua) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        AppSizes.s,
        AppSizes.pagePadding,
        0,
      ),
      child: Row(
        spacing: AppSizes.s,
        children: [
          for (final k in KategoriNotifikasi.values)
            // 9-C8: chip memantul tipis saat terpilih/dilepas.
            PegasTerpilih(
              terpilih: _kategori == k,
              child: ChoiceChip(
                label: _labelChip(k, jumlahBelumDibaca(semua, k)),
                selected: _kategori == k,
                onSelected: (_) {
                  if (_kategori != k) AppHaptik.ringan();
                  setState(() => _kategori = k);
                },
              ),
            ),
        ],
      ),
    );
  }

  /// Nama kategori + Badge.count (hanya bila ada yang belum dibaca).
  Widget _labelChip(KategoriNotifikasi k, int belumDibaca) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(NotifikasiStrings.labelKategori(k)),
        // Umpan balik: angka badge berganti (scale + fade) dan hilang halus
        // saat notifikasi ditandai dibaca.
        AnimatedSwitcher(
          duration: AppMotion.durasi(context, AppMotion.pendek),
          transitionBuilder: (child, animasi) => ScaleTransition(
            scale: animasi,
            child: FadeTransition(opacity: animasi, child: child),
          ),
          child: belumDibaca > 0
              ? Padding(
                  key: ValueKey(belumDibaca),
                  padding: const EdgeInsets.only(left: AppSizes.s),
                  child: Badge.count(count: belumDibaca),
                )
              : const SizedBox.shrink(key: ValueKey(0)),
        ),
      ],
    );
  }

  /// Item notifikasi yang bisa digeser ke kanan untuk ditandai dibaca.
  Widget _itemBisaDigeser(BuildContext context, Notifikasi n) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Dismissible(
      key: ValueKey('notifikasi-${n.id}'),
      // Yang sudah dibaca tidak perlu digeser lagi.
      direction: n.belumDibaca
          ? DismissDirection.startToEnd
          : DismissDirection.none,
      confirmDismiss: (_) => _geserTandaiDibaca(n),
      background: Container(
        color: scheme.primaryContainer,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.done_all, color: scheme.onPrimaryContainer),
            const SizedBox(width: AppSizes.s),
            // Kartu grup lebih sempit dari layar: teksnya yang mengalah, ikonnya
            // tetap utuh.
            Flexible(
              child: Text(
                NotifikasiStrings.geserDibaca,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
      child: _item(context, n),
    );
  }

  Widget _item(BuildContext context, Notifikasi n) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final isi = KetukMengecil(
      child: InkWell(
        onTap: () => _ketuk(n),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.m,
            vertical: AppSizes.sm,
          ),
          child: Row(
            children: [
              IkonNotifikasi(n.jenis),
              const SizedBox(width: AppSizes.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // P3: Text.rich menggabungkan potongan teks biasa dan tebal dalam satu paragraf.
                    Text.rich(
                      TextSpan(
                        style: text.bodyLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                        children: NotifikasiScreen.uraiTebal(
                          n.teks,
                          const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      n.waktu,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              // Umpan balik: titik belum-dibaca memudar saat ditandai dibaca.
              AnimatedOpacity(
                opacity: n.belumDibaca ? 1 : 0,
                duration: AppMotion.durasi(context, AppMotion.sedang),
                curve: AppMotion.kurva,
                child: Container(
                  width: _ukuranTitik,
                  height: _ukuranTitik,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Lapisan primaryContainer tipis hanya untuk notifikasi yang belum dibaca
    // (kacanya sendiri dari kartu grup).
    // Umpan balik: latar memudar ke transparan saat ditandai dibaca.
    // Material transparan di dalamnya menjaga efek ketuk InkWell tetap terlihat.
    // 8-C3: item yang membuka sesuatu mengecil sekilas saat ditekan.
    return KetukMengecil(
      enabled: notifikasiBisaDibuka(n),
      child: AnimatedContainer(
        duration: AppMotion.durasi(context, AppMotion.sedang),
        curve: AppMotion.kurva,
        color: scheme.primaryContainer.withValues(
          alpha: n.belumDibaca ? _alfaBelumDibaca : 0,
        ),
        child: Material(type: MaterialType.transparency, child: isi),
      ),
    );
  }
}

/// 8-C3: ikon jenis notifikasi dalam lingkaran tonal; warnanya per kategori
/// (Sesi = primaryContainer, Sirkel = aksenContainer, Akun =
/// lembutContainer), sehingga kategori langsung terlihat tanpa dibaca.
class IkonNotifikasi extends StatelessWidget {
  const IkonNotifikasi(this.jenis, {super.key, this.ukuran = AppSizes.avatarM});

  final JenisNotifikasi jenis;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final (latar, warnaIkon) = switch (kategoriDari(jenis)) {
      KategoriNotifikasi.sesi => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      KategoriNotifikasi.sirkel => (
        warna.aksenContainer,
        warna.onAksenContainer,
      ),
      _ => (warna.lembutContainer, warna.onLembutContainer),
    };
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: latar, shape: BoxShape.circle),
      child: Icon(ikonJenis(jenis), color: warnaIkon),
    );
  }
}

/// 8-C3: ikon tiap jenis notifikasi (lencana & mentor tetap seperti dulu).
IconData ikonJenis(JenisNotifikasi jenis) => switch (jenis) {
  JenisNotifikasi.sesi => Icons.event_outlined,
  JenisNotifikasi.jadwal => Icons.schedule,
  JenisNotifikasi.diterima => Icons.group_add_outlined,
  JenisNotifikasi.materi => Icons.menu_book_outlined,
  JenisNotifikasi.lencana => Icons.emoji_events,
  JenisNotifikasi.mentor => Icons.school,
};
