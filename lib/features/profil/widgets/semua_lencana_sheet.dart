import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../data/models/app_user.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/angka_berjalan.dart';
import '../../../shared/widgets/kartu_kaca.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/masuk_bertahap.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../state/auth_provider.dart';
import '../../shell/main_shell.dart';
import '../lencana_progres.dart';
import '../pengajuan_mentor_screen.dart';
import '../profil_strings.dart';
import 'lencana_item.dart';

/// 9-R3 (F6): aksi menuju syarat lencana [id] yang belum didapat, sesuai
/// status mentor [status]; null bila tidak ada langkah yang bisa diambil
/// (mis. Mentor Sebaya saat pengajuan sedang ditinjau).
///
/// Dasar: goal-gradient — tunjukkan langkah berikutnya, bukan hanya angka.
({String label, IconData ikon})? aksiLencana(String id, StatusMentor status) =>
    switch (id) {
      IdLencana.sirkelPertama || IdLencana.anggotaAktif => (
        label: ProfilStrings.aksiCariSirkel,
        ikon: Icons.search,
      ),
      IdLencana.rajinHadir => (
        label: ProfilStrings.aksiLihatJadwal,
        ikon: Icons.event_outlined,
      ),
      IdLencana.kolektorMateri => (
        label: ProfilStrings.aksiLihatMateri,
        ikon: Icons.menu_book_outlined,
      ),
      IdLencana.penjelajah => (
        label: ProfilStrings.aksiJelajahiSirkel,
        ikon: Icons.explore_outlined,
      ),
      IdLencana.mentorSebaya when status == StatusMentor.peserta => (
        label: ProfilStrings.jadiMentor,
        ikon: Icons.school_outlined,
      ),
      _ => null,
    };

/// 9-R12: tab yang dibuka [jalankanAksiLencana] untuk lencana [id]; null bila
/// aksinya membuka halaman, bukan tab.
int? tabAksiLencana(String id) => switch (id) {
  IdLencana.sirkelPertama ||
  IdLencana.anggotaAktif ||
  IdLencana.penjelajah => MainShell.tabJelajah,
  IdLencana.kolektorMateri => MainShell.tabMateri,
  _ => null,
};

/// 9-R3: menjalankan aksi lencana [id] dari [context] (layar di bawah sheet)
/// memakai helper navigasi yang sudah ada.
Future<void> jalankanAksiLencana(BuildContext context, String id) async {
  switch (id) {
    case IdLencana.sirkelPertama ||
        IdLencana.anggotaAktif ||
        IdLencana.penjelajah:
      MainShell.kembaliKeShell(
        context,
        (shell) => shell.bukaJelajah(),
        tabCadangan: MainShell.tabJelajah,
      );
    case IdLencana.rajinHadir:
      await Navigator.of(context).pushNamed(AppRoutes.sirkelSaya);
    case IdLencana.kolektorMateri:
      MainShell.kembaliKeShell(
        context,
        (shell) => shell.bukaMateri(),
        tabCadangan: MainShell.tabMateri,
      );
    case IdLencana.mentorSebaya:
      await bukaPengajuanMentor(context);
  }
}

/// Membuka bottom sheet berisi semua lencana beserta syarat dan progresnya.
Future<void> showSemuaLencanaSheet(BuildContext context) {
  return showSheetIsi<void>(
    context,
    builder: (_) => const _SemuaLencanaSheet(),
  );
}

/// Membuka bottom sheet detail satu lencana: syarat, progres, dan sisa langkahnya.
/// 9-R3: bila aksi lencana diketuk, sheet ditutup lalu aksinya dijalankan
/// dari [context] pemanggil (Profil), bukan dari context sheet.
Future<void> showDetailLencanaSheet(
  BuildContext context, {
  required ProgresLencana progres,
  required Color latar,
  required Color warnaIkon,
}) async {
  // 7-R5: tinggi mengikuti isi (tidak dibatasi 9/16 layar); isi sudah
  // SingleChildScrollView sehingga utuh di HP landscape 915×412.
  final aksi = await showSheetIsi<String>(
    context,
    builder: (_) =>
        _DetailLencana(progres: progres, latar: latar, warnaIkon: warnaIkon),
  );
  if (aksi == null || !context.mounted) return;
  await jalankanAksiLencana(context, aksi);
}

class _SemuaLencanaSheet extends StatelessWidget {
  const _SemuaLencanaSheet();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final daftar = progresLencanaSaatIni();
    final jumlahDidapat = daftar.where((p) => p.didapat).length;

    // Scroll sebagai pengaman di HP landscape yang tingginya hanya ±360.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.tepiPermukaan,
        0,
        AppSizes.tepiPermukaan,
        AppSizes.tepiPermukaan,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ProfilStrings.semuaLencanaJudul, style: text.titleLarge),
          const SizedBox(height: AppSizes.xs),
          // 9-R7: jumlah lencana berhitung naik saat sheet dibuka.
          AngkaBerjalan(
            jumlahDidapat,
            format: (n) =>
                ProfilStrings.lencanaTerkumpul(n.toInt(), daftar.length),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.m),
          // P6: daftar lencana memakai Column di dalam scroll (jumlahnya sedikit).
          for (final (i, progres) in daftar.indexed) ...[
            if (i > 0) const SizedBox(height: AppSizes.m),
            // 9-R8: baris lencana masuk bertahap.
            ItemMasukBertahap(
              indeks: i,
              child: _BarisLencana(progres: progres, indeksWarna: i),
            ),
          ],
        ],
      ),
    );
  }
}

/// Satu baris lencana: kotak ikon, nama, syarat, dan bilah progres.
class _BarisLencana extends StatelessWidget {
  const _BarisLencana({required this.progres, required this.indeksWarna});

  final ProgresLencana progres;
  final int indeksWarna;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (latar, warnaIkon) = LencanaItem.warnaKe(context, indeksWarna);
    final didapat = progres.didapat;

    return Row(
      children: [
        KotakLencana(
          progres: progres,
          latar: latar,
          warnaIkon: warnaIkon,
          ukuran: _ukuranKotak,
        ),
        const SizedBox(width: AppSizes.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(progres.lencana.nama, style: text.titleSmall),
              Text(
                progres.syarat,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSizes.s),
              // P4: LinearProgressIndicator M3 (lewat BilahProgres yang terisi halus).
              BilahProgres(rasio: progres.rasio),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.m),
        didapat
            ? Icon(Icons.check_circle, color: scheme.primary)
            : Text(
                ProfilStrings.progres(progres.nilaiTampil, progres.target),
                style: text.labelLarge,
              ),
      ],
    );
  }

  static const _ukuranKotak = 48.0;
}

class _DetailLencana extends StatelessWidget {
  const _DetailLencana({
    required this.progres,
    required this.latar,
    required this.warnaIkon,
  });

  final ProgresLencana progres;
  final Color latar;
  final Color warnaIkon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final didapat = progres.didapat;
    final sisa = progres.target - progres.nilaiTampil;
    // 9-R3: lencana yang sudah didapat tanpa aksi.
    final aksi = didapat
        ? null
        : aksiLencana(
            progres.id,
            Provider.of<AuthProvider>(context, listen: false).statusMentor,
          );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.tepiPermukaan,
        0,
        AppSizes.tepiPermukaan,
        AppSizes.tepiPermukaan,
      ),
      child: bertahapkan(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KotakLencana(progres: progres, latar: latar, warnaIkon: warnaIkon),
            const SizedBox(height: AppSizes.m),
            Text(progres.lencana.nama, style: text.titleLarge),
            const SizedBox(height: AppSizes.xs),
            Text(
              didapat ? ProfilStrings.didapat : ProfilStrings.belumDidapat,
              style: text.labelLarge?.copyWith(
                color: didapat ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSizes.l),
            KartuKaca(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.m),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ProfilStrings.syaratLabel,
                      style: text.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(progres.syarat, style: text.bodyLarge),
                    const SizedBox(height: AppSizes.sm),
                    BilahProgres(rasio: progres.rasio),
                    const SizedBox(height: AppSizes.s),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ProfilStrings.progres(
                              progres.nilaiTampil,
                              progres.target,
                            ),
                            style: text.labelLarge,
                          ),
                        ),
                        if (!didapat)
                          Text(
                            ProfilStrings.sisaMenujuLencana(sisa),
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (aksi != null) ...[
              const SizedBox(height: AppSizes.m),
              // Aksi tunggal ke tempat syaratnya bisa dipenuhi; sheet ditutup
              // dengan id lencana, lalu pemanggil menjalankan aksinya.
              SizedBox(
                width: double.infinity,
                child: KetukMengecil(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(progres.id),
                    icon: Icon(aksi.ikon),
                    label: Text(aksi.label),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
