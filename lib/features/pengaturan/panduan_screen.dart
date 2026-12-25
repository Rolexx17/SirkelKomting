import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/bar_aksi_bawah.dart';
import '../../shared/widgets/bingkai_ilustrasi.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/materi_card.dart';
import '../../shared/widgets/page_indicator.dart';
import '../../shared/widgets/sesi_card.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../state/auth_provider.dart';
import '../profil/pengajuan_mentor_screen.dart';
import '../profil/profil_strings.dart';
import '../shell/main_shell.dart';
import 'pengaturan_strings.dart';

/// Layar yang dibuka tombol "Coba sekarang" tiap langkah panduan.
enum _Tujuan { beranda, jelajah, sirkelSaya, materi, mentor }

/// Halaman "Panduan pengguna" (7-C2, route [AppRoutes.panduan]): 5 langkah dalam
/// PageView + PageIndicator + Sebelumnya/Berikutnya. Gambarnya cuplikan
/// komponen asli dari data (SirkelCard, SesiCard, MateriCard, LabelStatus),
/// tanpa aset baru. "Coba sekarang" menutup panduan lalu membuka layar terkait
/// lewat MainShell.
class PanduanScreen extends StatefulWidget {
  const PanduanScreen({super.key});

  /// Lebar asli cuplikan sebelum diperkecil (FittedBox).
  static const lebarCuplikan = 320.0;

  @override
  State<PanduanScreen> createState() => _PanduanScreenState();
}

class _PanduanScreenState extends State<PanduanScreen> {
  final _halaman = PageController();
  int _ke = 0;

  static const _tujuan = [
    _Tujuan.beranda,
    _Tujuan.jelajah,
    _Tujuan.sirkelSaya,
    _Tujuan.materi,
    _Tujuan.mentor,
  ];

  int get _jumlah => PengaturanStrings.langkahPanduanIsi.length;

  @override
  void initState() {
    super.initState();
    // Kartu "Baru di Sirkel?" di Beranda tidak tampil lagi setelah panduan
    // dibuka. Setelah frame pertama agar Beranda tidak dibangun ulang saat build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().tutupKartuPanduan();
    });
  }

  @override
  void dispose() {
    _halaman.dispose();
    super.dispose();
  }

  void _keHalaman(int ke) {
    final durasi = AppMotion.durasi(context, AppMotion.sedang);
    // 8-C4: animasi dimatikan → durasi 0, padahal animateToPage tidak
    // menerima durasi 0 (assertion). Langsung lompat ke halaman.
    if (durasi == Duration.zero) {
      _halaman.jumpToPage(ke);
      return;
    }
    _halaman.animateToPage(ke, duration: durasi, curve: AppMotion.kurva);
  }

  /// "Coba sekarang": kembali ke MainShell (menutup panduan dan halaman di
  /// atas MainShell, misalnya Bantuan), lalu membuka layar tujuan.
  /// 7.4: memakai helper bersama MainShell.kembaliKeShell.
  void _coba(_Tujuan tujuan) => MainShell.kembaliKeShell(context, (shell) {
    final status = shell.context.read<AuthProvider>().statusMentor;
    switch (tujuan) {
      case _Tujuan.beranda:
        shell.pindahTab(MainShell.tabBeranda);
      case _Tujuan.jelajah:
        shell.bukaJelajah();
      case _Tujuan.sirkelSaya:
        Navigator.of(shell.context).pushNamed(AppRoutes.sirkelSaya);
      case _Tujuan.materi:
        shell.bukaMateri();
      case _Tujuan.mentor:
        shell.pindahTab(MainShell.tabProfil);
        // Peserta → pengajuan mentor; mentor → Kelola mata kuliah (7-R3).
        if (status == StatusMentor.peserta) {
          bukaPengajuanMentor(shell.context);
        } else if (status == StatusMentor.mentor) {
          bukaKelolaMataKuliah(shell.context);
        }
    }
  });

  @override
  Widget build(BuildContext context) {
    final terakhir = _ke == _jumlah - 1;

    return Scaffold(
      // 9-C18: latar halaman terlihat di sekeliling bar aksinya; langkahnya
      // sendiri berhenti di atas bar itu (SafeArea di bawah).
      extendBody: true,
      // 9-C7: judul besar gaya iOS; halaman langkah mengisi sisa layar pas,
      // jadi tidak ada gulir vertikal di luar teks langkahnya.
      body: CustomScrollView(
        slivers: [
          const SliverJudulBesar(judul: PengaturanStrings.judulPanduan),
          SliverFillRemaining(
            child: SafeArea(
              top: false,
              child: PageView(
                controller: _halaman,
                onPageChanged: (ke) => setState(() => _ke = ke),
                children: [
                  for (final (i, (judul, isi))
                      in PengaturanStrings.langkahPanduanIsi.indexed)
                    _HalamanPanduan(
                      gambar: _cuplikan(i),
                      judul: judul,
                      isi: isi,
                      onCoba: () => _coba(_tujuan[i]),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BarAksiBawah(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PageIndicator(
              count: _jumlah,
              currentIndex: _ke,
              semanticsLabel: PengaturanStrings.langkahPanduan(
                _ke + 1,
                _jumlah,
              ),
            ),
            const SizedBox(height: AppSizes.s),
            // Flexible: label tombol boleh terlipat di layar sempit/teks besar
            // tanpa overflow.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: KetukMengecil(
                    child: TextButton(
                      onPressed: _ke == 0 ? null : () => _keHalaman(_ke - 1),
                      child: const Text(PengaturanStrings.sebelumnya),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.s),
                Flexible(
                  child: KetukMengecil(
                    child: FilledButton(
                      onPressed: terakhir
                          ? () => Navigator.of(context).pop()
                          : () => _keHalaman(_ke + 1),
                      child: Text(
                        terakhir
                            ? PengaturanStrings.selesai
                            : PengaturanStrings.berikutnya,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Gambar langkah [i]: ilustrasi onboarding (langkah 1) atau cuplikan
  /// komponen asli dari data (langkah 2–5).
  Widget _cuplikan(int i) {
    final sekarang = DateTime.now();
    final sirkel = DummyData.sirkelMendatang(sekarang).firstOrNull;
    switch (i) {
      case 0:
        return BingkaiIlustrasi(
          child: Image.asset(
            AppAssets.onboarding1,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.groups_outlined, size: AppSizes.xxl * 2),
          ),
        );
      case 1:
        return sirkel == null
            ? const SizedBox.shrink()
            : _Cuplikan(child: SirkelCard(sirkel: sirkel));
      case 2:
        return sirkel == null
            ? const SizedBox.shrink()
            : _Cuplikan(
                child: SesiCard(
                  sirkel: sirkel,
                  sesi: sirkel.sesi,
                  sekarang: sekarang,
                ),
              );
      case 3:
        final materi = DummyData.semuaMateri.firstOrNull;
        return materi == null
            ? const SizedBox.shrink()
            : const _Cuplikan(
                lebar: PanduanScreen.lebarCuplikan * 0.6,
                child: _CuplikanMateri(),
              );
      default:
        return const _Cuplikan(child: _CuplikanMentor());
    }
  }
}

/// Satu halaman panduan. Potret: gambar di atas, teks di bawah. Landscape
/// (lebar > tinggi dan ≥ 600): gambar kiri, teks kanan.
///
/// 9-C7: gambar lalu teks masuk bertahap saat langkah pertama kali tampil.
/// Halaman dijaga tetap hidup, jadi kembali ke langkah lama tidak mengulangnya.
class _HalamanPanduan extends StatefulWidget {
  const _HalamanPanduan({
    required this.gambar,
    required this.judul,
    required this.isi,
    required this.onCoba,
  });

  final Widget gambar;
  final String judul;
  final String isi;
  final VoidCallback onCoba;

  @override
  State<_HalamanPanduan> createState() => _HalamanPanduanState();
}

class _HalamanPanduanState extends State<_HalamanPanduan>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const _lebarMinLandscape = 600.0;

  /// Potret: tinggi maksimum area teks (judul + isi) terhadap tinggi halaman.
  static const _porsiTeksMaks = 0.45;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final teks = ItemMasukBertahap(
      indeks: 2,
      // 9-E16: teks panjang tidak langsung di atas cincin latar.
      child: KartuKaca(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.m),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 8-C3: judul langkah headlineMedium ExtraBold (dari tema).
              Text(widget.judul, style: text.headlineMedium),
              const SizedBox(height: AppSizes.s),
              Text(
                widget.isi,
                style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
    final tombol = KetukMengecil(
      child: OutlinedButton.icon(
        onPressed: widget.onCoba,
        icon: const Icon(Icons.arrow_forward),
        label: const Text(PengaturanStrings.cobaSekarang),
      ),
    );

    return LayoutBuilder(
      builder: (context, batas) {
        final landscape =
            batas.maxWidth > batas.maxHeight &&
            batas.maxWidth >= _lebarMinLandscape;
        final isiGambar = Center(
          child: ItemMasukBertahap(indeks: 0, child: widget.gambar),
        );
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.sheetMaxWidth * 1.5,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              child: landscape
                  ? Row(
                      children: [
                        Expanded(child: isiGambar),
                        const SizedBox(width: AppSizes.xl),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  teks,
                                  const SizedBox(height: AppSizes.l),
                                  tombol,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  // 8-C4: potret — tombol "Coba sekarang" di luar area teks
                  // yang bisa digulir, jadi selalu terlihat tanpa gulir. Teks
                  // memakai tingginya sendiri (maks [_porsiTeksMaks] tinggi
                  // halaman, sisanya digulir) dan gambar mengisi sisa ruang
                  // (diperkecil bila perlu).
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: isiGambar),
                        const SizedBox(height: AppSizes.l),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: batas.maxHeight * _porsiTeksMaks,
                          ),
                          child: SingleChildScrollView(child: teks),
                        ),
                        const SizedBox(height: AppSizes.l),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: tombol,
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Cuplikan komponen asli: tidak bisa diketuk dan tidak dibaca pembaca layar
/// (hanya gambar), diperkecil bila ruangnya kurang.
class _Cuplikan extends StatelessWidget {
  const _Cuplikan({
    required this.child,
    this.lebar = PanduanScreen.lebarCuplikan,
  });

  final Widget child;
  final double lebar;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(width: lebar, child: child),
        ),
      ),
    );
  }
}

/// Cuplikan MateriCard dari materi pertama di data.
class _CuplikanMateri extends StatelessWidget {
  const _CuplikanMateri();

  @override
  Widget build(BuildContext context) {
    // Tinggi sama dengan sel grid Ruang materi (sampul + bagian teks).
    // 9-C4b: ikut skala teks lewat satu sumber, agar tidak overflow saat
    // ukuran huruf sistem diperbesar (FittedBox hanya mengecilkan hasil).
    return SizedBox(
      height: MateriCard.tinggiKartu(context),
      child: MateriCard(materi: DummyData.semuaMateri.first),
    );
  }
}

/// Cuplikan status mentor: label Terverifikasi + manfaat mentor.
class _CuplikanMentor extends StatelessWidget {
  const _CuplikanMentor();

  static const _manfaat = [
    (Icons.workspace_premium_outlined, ProfilStrings.manfaatSertifikat),
    (Icons.schedule, ProfilStrings.manfaatJam),
    (Icons.star_outline, ProfilStrings.manfaatRating),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return KartuKaca(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabelStatus(
              JenisStatus.terverifikasi,
              teks: ProfilStrings.peranMentor,
              gaya: text.labelLarge,
            ),
            const SizedBox(height: AppSizes.sm),
            for (final (ikon, teks) in _manfaat)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
                child: Row(
                  children: [
                    Icon(ikon, size: AppSizes.l, color: scheme.primary),
                    const SizedBox(width: AppSizes.sm),
                    Expanded(child: Text(teks, style: text.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
