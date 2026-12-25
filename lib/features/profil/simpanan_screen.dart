import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/materi.dart';
import '../../data/models/sirkel.dart';
import '../../shared/widgets/bar_mengambang.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/materi_card.dart';
import '../../shared/widgets/pil_meleleh.dart';
import '../../shared/widgets/pulau_aksi.dart';
import '../../shared/widgets/reaksi_gulir.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../shared/widgets/sliver_daftar_kartu.dart';
import '../../shared/widgets/snack_bar_urungkan.dart';
import '../../state/materi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../materi/detail_materi_screen.dart';
import '../shell/main_shell.dart';
import '../sirkel/detail_sirkel_screen.dart';
import 'profil_strings.dart';

/// Menghapus [id] dari [daftar]. Mengembalikan daftar baru dan posisi asal [id]
/// (-1 bila tidak ada). Posisi disimpan supaya "Urungkan" bisa mengembalikan item
/// tepat ke tempatnya semula, bukan ke paling atas.
({List<String> daftar, int posisi}) hapusDariDaftar(
  List<String> daftar,
  String id,
) {
  final posisi = daftar.indexOf(id);
  if (posisi == -1) return (daftar: List.of(daftar), posisi: -1);
  final baru = [...daftar]..removeAt(posisi);
  return (daftar: baru, posisi: posisi);
}

/// Menyisipkan [id] kembali ke [posisi] (dibatasi 0 sampai panjang daftar).
/// Diabaikan bila [id] sudah ada, misalnya "Urungkan" ditekan dua kali.
List<String> sisipkanKembali(List<String> daftar, String id, int posisi) {
  if (daftar.contains(id)) return List.of(daftar);
  final aman = posisi < 0
      ? 0
      : posisi > daftar.length
      ? daftar.length
      : posisi;
  return [...daftar]..insert(aman, id);
}

/// Halaman Simpanan: sirkel dan materi yang disimpan pengguna, dibuka dari menu
/// Profil dan Drawer. P9: TabBar Sirkel / Materi; daftar dibaca dari
/// SirkelProvider dan MateriProvider.
class SimpananScreen extends StatefulWidget {
  const SimpananScreen({super.key});

  /// Argumen route: langsung membuka tab Materi (9-E14).
  static const tabMateri = 1;

  @override
  State<SimpananScreen> createState() => _SimpananScreenState();
}

class _SimpananScreenState extends State<SimpananScreen> {
  List<String> _idTersimpan({required bool sirkel}) => sirkel
      ? context.read<SirkelProvider>().idTersimpan
      : context.read<MateriProvider>().idTersimpan;

  void _aturTersimpan(List<String> ids, {required bool sirkel}) {
    if (sirkel) {
      context.read<SirkelProvider>().aturTersimpan(ids);
    } else {
      context.read<MateriProvider>().aturTersimpan(ids);
    }
  }

  /// Dipanggil setelah kartu digeser: hapus dari simpanan, lalu tawarkan Urungkan.
  void _hapus(String id, {required bool sirkel}) {
    final hasil = hapusDariDaftar(_idTersimpan(sirkel: sirkel), id);
    if (hasil.posisi == -1) return;
    _aturTersimpan(hasil.daftar, sirkel: sirkel);

    PulauAksi.dari(context).tutup();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        snackBarUrungkan(
          context,
          teks: sirkel
              ? ProfilStrings.sirkelDihapus
              : ProfilStrings.materiDihapus,
          onUrungkan: () {
            if (!mounted) return;
            _aturTersimpan(
              sisipkanKembali(_idTersimpan(sirkel: sirkel), id, hasil.posisi),
              sirkel: sirkel,
            );
          },
        ),
      );
  }

  /// Membungkus kartu dengan Dismissible: geser ke kiri untuk menghapus.
  Widget _bisaDigeser(Widget kartu, String id, {required bool sirkel}) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(sirkel ? 'sirkel-$id' : 'materi-$id'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.l),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => _hapus(id, sirkel: sirkel),
      child: kartu,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sirkel = context.watch<SirkelProvider>().tersimpan;
    final materi = context.watch<MateriProvider>().tersimpan;

    return DefaultTabController(
      length: 2,
      initialIndex: switch (ModalRoute.settingsOf(context)?.arguments) {
        SimpananScreen.tabMateri => SimpananScreen.tabMateri,
        _ => 0,
      },
      animationDuration: AppMotion.durasi(context, AppMotion.panjang),
      // 9-R8: judul besar tergulir, TabBar menempel di kepala halaman.
      child: HalamanTabJudulBesar(
        judul: ProfilStrings.simpananJudul,
        // Pindah tab lewat TabBar saja: geser mendatar dipakai Dismissible
        // (geser kartu ke kiri untuk menghapus).
        bisaDigeser: false,
        // 9-C19: wadahnya sama dengan Sirkel saya.
        tabBar: TabTersegmen(
          tabBar: TabBar(
            // 9-C8: pil kaca yang meregang saat meluncur antar-tab.
            indicator: IndikatorKaca.untuk(
              Theme.of(context).colorScheme,
              solid: context.kacaIsi.solid,
            ),
            indicatorAnimation: TabIndicatorAnimation.elastic,
            onTap: getarTab,
            tabs: [
              Tab(text: ProfilStrings.tabSirkel(sirkel.length)),
              Tab(text: ProfilStrings.tabMateri(materi.length)),
            ],
          ),
        ),
        tab: [
          _isiTab(
            context,
            kosong: sirkel.isEmpty,
            kosongIkon: Icons.bookmark_add_outlined,
            kosongJudul: ProfilStrings.sirkelKosongJudul,
            kosongPesan: ProfilStrings.sirkelKosongPesan,
            kosongAksi: ProfilStrings.jelajahiSirkel,
            onKosongAksi: () => MainShell.kembaliKeShell(
              context,
              (shell) => shell.bukaJelajah(),
              tabCadangan: MainShell.tabJelajah,
            ),
            grid: () => _gridSirkel(context, sirkel),
          ),
          _isiTab(
            context,
            kosong: materi.isEmpty,
            kosongIkon: Icons.menu_book_outlined,
            kosongJudul: ProfilStrings.materiKosongJudul,
            kosongPesan: ProfilStrings.materiKosongPesan,
            kosongAksi: ProfilStrings.lihatMateri,
            onKosongAksi: () => MainShell.kembaliKeShell(
              context,
              (shell) => shell.bukaMateri(),
              tabCadangan: MainShell.tabMateri,
            ),
            grid: () => _gridMateri(context, materi),
          ),
        ],
      ),
    );
  }

  /// 9-R8: kartu ke-[i] masuk bertahap saat tab dibuka (kartu di bawahnya
  /// langsung, agar menggulir tidak terasa lambat). Diberi key id kartu supaya
  /// menghapus satu kartu tidak memutar ulang gerak masuk kartu lain.
  Widget _masuk(int i, String id, Widget kartu) => i < AppMotion.maksBertahap
      ? ItemMasukBertahap(key: ValueKey('masuk-$id'), indeks: i, child: kartu)
      : kartu;

  /// Sliver isi satu tab: petunjuk geser + grid, atau EmptyState bila kosong
  /// (tergulir bersama judul, aman di HP landscape yang tingginya ±430).
  /// 7-R4: EmptyState selalu punya aksi lanjutan ([kosongAksi]) yang kembali
  /// ke tab terkait di MainShell.
  List<Widget> _isiTab(
    BuildContext context, {
    required bool kosong,
    required IconData kosongIkon,
    required String kosongJudul,
    required String kosongPesan,
    required String kosongAksi,
    required VoidCallback onKosongAksi,
    required Widget Function() grid,
  }) {
    if (kosong) {
      return [
        // hasScrollBody false: EmptyState mengisi sisa layar dan ditengahkan.
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            // 8-R3: teks kosong yang santai + ikon sesuai tab.
            child: EmptyState(
              ikon: kosongIkon,
              title: kosongJudul,
              message: kosongPesan,
              action: KetukMengecil(
                child: OutlinedButton(
                  onPressed: onKosongAksi,
                  child: Text(kosongAksi),
                ),
              ),
            ),
          ),
        ),
      ];
    }
    final scheme = Theme.of(context).colorScheme;
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          AppSizes.m,
          AppSizes.pagePadding,
          AppSizes.m,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            ProfilStrings.petunjukGeser,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
      SliverSafeArea(
        top: false,
        sliver: SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.pagePadding,
            0,
            AppSizes.pagePadding,
            AppSizes.pagePadding,
          ),
          sliver: grid(),
        ),
      ),
    ];
  }

  /// Skala huruf pengguna; tinggi sel grid dikali angka ini agar kartu tidak terpotong.
  double _skalaTeks(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(AppSizes.m) / AppSizes.m;

  /// 9-J9: tinggi bar judul + TabBar yang menempel. Di NestedScrollView bar itu
  /// milik gulir luar, jadi ReaksiGulir perlu diberi tahu.
  double _tinggiBarAtas(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).top +
      kToolbarHeight +
      kTextTabBarHeight +
      TabTersegmen.jarakDalam * 2 +
      SliverJudulBesar.sisipBawah * 2;

  Widget _gridSirkel(BuildContext context, List<Sirkel> daftar) {
    // P7: 1 kolom di ponsel, 2 di 600–839, 3 di ≥ 840 (sama dengan Jelajah).
    final kolom = Responsive.columns(
      context,
      compact: 1,
      medium: 2,
      expanded: 3,
    );
    // Kartu dibuat compact (sampul lebih pendek) bila grid lebih dari 1 kolom.
    final compact = kolom > 1;
    final tinggiSel =
        (compact ? AppSizes.coverCardCompact : AppSizes.coverCard) +
        AppSizes.sirkelCardBody * _skalaTeks(context);

    // 9-J5: 1 kolom = tinggi kartu mengikuti isi; ≥ 2 kolom = sel setinggi
    // [tinggiSel] (sama dengan Jelajah).
    return SliverDaftarKartu(
      kolom: kolom,
      tinggiSel: tinggiSel,
      jumlah: daftar.length,
      bangun: (context, i) => _masuk(
        i,
        daftar[i].id,
        _bisaDigeser(
          ReaksiGulir(
            tutupAtas: _tinggiBarAtas(context),
            child: SirkelCard(
              sirkel: daftar[i],
              compact: compact,
              menuKonteks: true,
              parallax: true,
              // 9-J8: kartu membesar menjadi Detail sirkel.
              onBuka: bukaDetailSirkel,
            ),
          ),
          daftar[i].id,
          sirkel: true,
        ),
      ),
    );
  }

  Widget _gridMateri(BuildContext context, List<Materi> daftar) {
    // P7: 2 kolom di ponsel, 3 di 600–839, 4 di ≥ 840 (sama dengan Ruang Materi).
    final kolom = Responsive.columns(
      context,
      compact: 2,
      medium: 3,
      expanded: 4,
    );
    // 9-E4b: satu sumber tinggi kartu materi (sama dengan Ruang materi).
    final tinggiSel = MateriCard.tinggiKartu(context);

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: kolom,
        mainAxisSpacing: AppSizes.m,
        crossAxisSpacing: AppSizes.m,
        mainAxisExtent: tinggiSel,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, i) => _masuk(
          i,
          daftar[i].id,
          _bisaDigeser(
            ReaksiGulir(
              tutupAtas: _tinggiBarAtas(context),
              child: MateriCard(
                materi: daftar[i],
                menuKonteks: true,
                parallax: true,
                // 9-E8: kartu membesar menjadi Detail materi.
                onBuka: bukaDetailMateri,
              ),
            ),
            daftar[i].id,
            sirkel: false,
          ),
        ),
        childCount: daftar.length,
      ),
    );
  }
}
