import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/alas_kaca.dart';
import '../../shared/widgets/angka_berjalan.dart';
import '../../shared/widgets/dialog_sirkel.dart';
import '../../shared/widgets/judul_besar.dart';
import '../../shared/widgets/kaca_buram.dart';
import '../../shared/widgets/kartu_kaca.dart';
import '../../shared/widgets/ketuk_mengecil.dart';
import '../../shared/widgets/label_status.dart';
import '../../shared/widgets/latar_buram.dart';
import '../../shared/widgets/lingkup_pintasan.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/pulau_aksi.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/ubin_stat.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../maskot/jalankan_pintasan.dart';
import '../maskot/pintasan_maskot.dart';
import '../shell/main_shell.dart';
import '../tur/tur_kunci.dart';
import 'lencana_progres.dart';
import 'keluar_akun.dart';
import 'pengajuan_mentor_screen.dart';
import 'profil_strings.dart';
import 'widgets/lencana_item.dart';
import 'widgets/pilih_avatar_sheet.dart';
import 'widgets/semua_lencana_sheet.dart';
import 'widgets/ubah_profil_sheet.dart';

/// Tab Profil: identitas & status mentor, statistik belajar, lencana, manfaat
/// mentor (khusus mentor), dan menu akun. Pengguna aktif dibaca dari
/// AuthProvider; statistik ikut berubah lewat SirkelProvider dan MateriProvider.
/// Navigasi bawah tidak dibuat di sini karena dipegang MainShell.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  /// Key baris label peran di kepala profil (dipakai test).
  static const kunciLabelPeran = ValueKey('label-peran');

  /// 9-R24: avatar yang membuka "Pilih avatar" (dipakai test).
  static const kunciAvatar = ValueKey('avatar-profil');

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  static const _bentukKartu = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppSizes.radiusL)),
  );

  AppUser? _penggunaTerakhir;

  void _info(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _ubahProfil() async {
    final disimpan = await showUbahProfilSheet(context);
    // Nama baru sudah tampil lewat AuthProvider; di sini cukup konfirmasi.
    if (disimpan != true || !mounted) return;
    PulauAksi.dari(context).tampilkan(ProfilStrings.profilDiperbarui);
  }

  void _bukaSirkelSaya() {
    Navigator.of(context).pushNamed(AppRoutes.sirkelSaya);
  }

  // Pengajuan 2 tahap di halaman sendiri (6-R3). Status berubah menjadi
  // "Sedang ditinjau" lewat AuthProvider; SnackBar dari halaman pengajuan.
  Future<void> _jadiMentor() => bukaPengajuanMentor(context);

  // 7-R3: mentor menambah/melepas mata kuliah bimbingan (mode kelola).
  Future<void> _kelolaMataKuliah() => bukaKelolaMataKuliah(context);

  /// Dialog sertifikat (simulasi) dengan tombol Unduh.
  Future<void> _lihatSertifikat() async {
    final pengguna = context.read<AuthProvider>().pengguna;
    if (pengguna == null) return;
    final unduh = await tampilkanDialog<bool>(
      context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        icon: const Icon(Icons.workspace_premium),
        title: const Text(ProfilStrings.sertifikat),
        content: Text(
          ProfilStrings.isiSertifikat(
            pengguna.nama,
            DummyData.jamMembimbing(pengguna.id),
          ),
          textAlign: TextAlign.center,
        ),
        actions: [
          KetukMengecil(
            child: TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(ProfilStrings.tutup),
            ),
          ),
          KetukMengecil(
            child: FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(ProfilStrings.unduhSertifikat),
            ),
          ),
        ],
      ),
    );
    if (unduh == true && mounted) _info(ProfilStrings.sertifikatDiunduh);
  }

  void _bukaSimpanan() {
    Navigator.of(context).pushNamed(AppRoutes.simpanan);
  }

  // 6-R5: dialog Keluar yang sama dengan Drawer.
  Future<void> _keluar() => konfirmasiKeluarAkun(context);

  /// 9-E14: yang dikatakan maskot saat diketuk di Profil.
  PintasanMaskot _pintasan() => pintasanProfil(
    progresLencanaSaatIni(),
    context.read<AuthProvider>().statusMentor,
  );

  @override
  Widget build(BuildContext context) => LingkupPintasan(
    hitung: _pintasan,
    jalankan: (tujuan) => jalankanTujuan(context, tujuan),
    sesiTerlihat: MainShell.maybeOf(context)?.sesiDiInfo,
    child: _halaman(context),
  );

  Widget _halaman(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    // Didengarkan agar statistik (sirkel, jam belajar) dan jumlah simpanan ikut berubah.
    context.watch<SirkelProvider>();
    context.watch<MateriProvider>();
    // Selama transisi ke Masuk setelah keluar akun, pengguna sudah null; data
    // terakhir tetap ditampilkan agar layar tidak berkedip kosong.
    final pengguna = auth.pengguna ?? _penggunaTerakhir;
    if (pengguna == null) return const Scaffold();
    _penggunaTerakhir = pengguna;
    final statusMentor = auth.statusMentor;

    return Scaffold(
      body: SafeArea(
        // Tepi atas diurus SliverJudulBesar. 9-C6: isi tergulir di belakang
        // bar navigasi kaca; ruangnya diganti padding bawah di area gulir.
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // P7: statistik dan lencana bersebelahan bila lebar ≥ 600 ATAU layar
            // landscape. Di HP landscape tingginya pendek, jadi lebih hemat ditaruh
            // berdampingan daripada ditumpuk.
            final landscape =
                MediaQuery.orientationOf(context) == Orientation.landscape;
            final berdampingan =
                landscape ||
                constraints.maxWidth >= Responsive.mediumBreakpoint;
            // Lencana dihitung sekali per build dari data terbaru (gabung, simpan,
            // status mentor), lalu dipakai kartu statistik dan bagian lencana.
            final progres = progresLencanaSaatIni();
            // Lebar isi kartu lencana dihitung dari constraints halaman (bukan
            // LayoutBuilder di dalam kartu) karena kartu dibungkus IntrinsicHeight.
            final lebarKonten = math.min(
              constraints.maxWidth - AppSizes.pagePadding * 2,
              Responsive.expandedBreakpoint,
            );
            final lebarKartu = berdampingan
                ? (lebarKonten - AppSizes.xl) / 2
                : lebarKonten;
            final statistik = _kartuStatistik();
            final lencana = _bagianLencana(
              progres,
              lebarKartu - _paddingKartu * 2,
            );

            return CustomScrollView(
              slivers: [
                // 9-R8: judul besar ala iOS, sejajar dengan isi halaman.
                const SliverJudulBesar(
                  judul: ProfilStrings.judul,
                  halamanTab: true,
                  lebarIsi: Responsive.expandedBreakpoint,
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.s,
                    AppSizes.pagePadding,
                    AppSizes.pagePadding + MediaQuery.paddingOf(context).bottom,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Align(
                      alignment: Alignment.topCenter,
                      // P7: di layar sangat lebar konten dibatasi agar tidak
                      // terlalu melebar.
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Responsive.expandedBreakpoint,
                        ),
                        // Empat bagian dengan urutan tetap, sehingga kunci tur
                        // di dalamnya tidak berpindah induk saat status mentor
                        // berganti (pelajaran 9.1b).
                        child: MasukBertahap(
                          children: [
                            _kepala(pengguna, statusMentor, progres),
                            _bagianMentor(pengguna, statusMentor),
                            Padding(
                              padding: const EdgeInsets.only(top: AppSizes.xl),
                              child: berdampingan
                                  // IntrinsicHeight + stretch: tinggi kedua
                                  // kartu disamakan.
                                  ? IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(child: statistik),
                                          const SizedBox(width: AppSizes.xl),
                                          Expanded(child: lencana),
                                        ],
                                      ),
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        statistik,
                                        const SizedBox(height: AppSizes.m),
                                        lencana,
                                      ],
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: AppSizes.xl),
                              child: _menu(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// 8-R2: peserta → kartu sorotan ajakan mentor; mentor → kartu sorotan
  /// status mentor + Manfaat mentor; pengajuan ditinjau → kosong.
  Widget _bagianMentor(AppUser pengguna, StatusMentor statusMentor) {
    if (statusMentor == StatusMentor.menunggu) return const SizedBox.shrink();
    final mentor = statusMentor == StatusMentor.mentor;
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 9-R1: seluruh kartu disorot tur (langkah 8).
          if (!mentor)
            KeyedSubtree(
              key: TurKunci.kartuJadiMentor,
              child: _kartuAjakanMentor(),
            )
          else ...[
            KeyedSubtree(
              key: TurKunci.kartuStatusMentor,
              child: _kartuStatusMentor(),
            ),
            const SizedBox(height: AppSizes.m),
            _kartuManfaatMentor(pengguna.id),
          ],
        ],
      ),
    );
  }

  /// [pengguna] dan [statusMentor] dibaca dari AuthProvider di build, jadi
  /// perubahan dari Ubah profil atau pengajuan mentor langsung tampil.
  ///
  /// 9-R9: kartu identitas gaya Apple ID: avatar besar bercincin di tengah,
  /// nama besar, keterangan, lalu Ubah profil, di atas avatar yang diburamkan.
  ///
  /// 8-R2: avatar dalam cincin bersegmen (satu ruas per lencana, ruas terisi
  /// = lencana didapat, warna bergiliran seperti logo), nama ExtraBold, prodi
  /// · semester, dan label peran.
  Widget _kepala(
    AppUser pengguna,
    StatusMentor statusMentor,
    List<ProgresLencana> progres,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    // switch expression: satu status → jenis label status bersama (6-R6).
    // Warna & ikon diambil dari LabelStatus, sama dengan Drawer dan pengajuan.
    final (jenisPeran, labelPeran) = switch (statusMentor) {
      StatusMentor.peserta => (JenisStatus.peserta, ProfilStrings.peranPeserta),
      StatusMentor.menunggu => (
        JenisStatus.menunggu,
        ProfilStrings.peranMenunggu,
      ),
      StatusMentor.mentor => (
        JenisStatus.terverifikasi,
        ProfilStrings.peranMentor,
      ),
    };
    final didapat = progres.where((p) => p.didapat).length;
    final semester = context.read<AuthProvider>().akademik.semester;

    // 9-R9: avatar yang sama diburamkan besar di belakang kartu, jadi warna
    // setiap profil berasal dari fotonya sendiri (akun tanpa foto: polos).
    return PanelKacaGambar(
      path: pengguna.avatar,
      // Tanpa foto: kaca isi biasa, seperti kartu lainnya.
      warna: pengguna.avatar.isEmpty ? context.kacaIsi.kartu : null,
      pekat: true,
      bentuk: _bentukKartu,
      // 9-R10: latar identitas hanyut sangat pelan. 9-C15: diam selama ada
      // jam pasir yang berjalan (paling banyak dua gerak diam per layar).
      hanyut:
          statusMentor != StatusMentor.menunggu &&
          context.read<AuthProvider>().mataKuliahMenunggu.isEmpty,
      child: Padding(
        padding: const EdgeInsets.all(_paddingKartu),
        child: Column(
          children: [
            const SizedBox(height: AppSizes.s),
            // Akun baru (avatar kosong) tampil sebagai inisial nama.
            // Dasar: identitas dari logo + Self-Determination Theory
            // (kompeten) — cincin 3 warna logo terisi sesuai lencana yang
            // sudah didapat.
            // 9-R10: avatar membal saat disentuh. 9-R24: dan membuka "Pilih
            // avatar"; lencana pensilnya memberi tahu.
            KetukMengecil(
              ukuran: UkuranKetuk.tombol,
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  label: ProfilStrings.ubahAvatar,
                  child: GestureDetector(
                    key: ProfilScreen.kunciAvatar,
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ubahAvatar(context),
                    child: Stack(
                      children: [
                        UserAvatar(
                          imagePath: pengguna.avatar,
                          size: _ukuranAvatarCincin,
                          nama: pengguna.nama,
                          cincin: CincinAvatar(
                            nilai: progres.isEmpty
                                ? 0
                                : didapat / progres.length,
                            segmen: progres.length,
                            tebal: _tebalCincinAvatar,
                            jarak: _jarakCincinAvatar,
                            warnaSegmen: [
                              scheme.primary,
                              warna.aksen,
                              warna.lembut,
                            ],
                            warnaLatar: scheme.surfaceContainerHigh,
                            semanticsLabel: ProfilStrings.lencanaTerkumpul(
                              didapat,
                              progres.length,
                            ),
                          ),
                        ),
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: LencanaPensil(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              pengguna.nama,
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              ProfilStrings.prodiSemester(
                pengguna.prodi,
                AppStrings.labelSemester(semester),
              ),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSizes.s),
            // Label peran statis (ikon + teks, tanpa bentuk chip) agar tidak
            // tampak seperti tombol. Status mentor hanya tampil di sini, tidak
            // diulang di menu.
            LabelStatus(
              jenisPeran,
              key: ProfilScreen.kunciLabelPeran,
              teks: labelPeran,
              gaya: text.labelLarge,
            ),
            // 9-R4 (T2): saat pengajuan ditinjau label peran sudah berbunyi
            // "Sedang ditinjau", jadi tanpa keterangan tambahan. Keterangan
            // mentor ("Membimbing …") ada di kartu status mentor (8-R2).
            const SizedBox(height: AppSizes.m),
            SizedBox(
              width: double.infinity,
              child: KetukMengecil(
                child: OutlinedButton.icon(
                  onPressed: _ubahProfil,
                  icon: const Icon(Icons.edit),
                  label: const Text(ProfilStrings.ubahProfil),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 8-R2: kartu sorotan untuk peserta — ajakan jadi mentor sebaya dengan
  /// tombol aksen. Aksi tetap pengajuan mentor yang sudah ada.
  ///
  /// Dasar: Von Restorff — aksi jarang tetapi penting memakai warna aksen
  /// kuning agar menonjol; Self-Determination Theory (kompeten & terhubung)
  /// — manfaatnya ditulis singkat, pilihan tetap di pengguna.
  Widget _kartuAjakanMentor() {
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    return _KartuSorotan(
      judul: ProfilStrings.ajakanMentorJudul,
      isi: Text(
        ProfilStrings.ajakanMentorManfaat,
        style: text.bodyMedium?.copyWith(color: warna.onSorotan),
      ),
      // Key dipakai tur pengenalan (langkah terakhir "Jadi mentor").
      aksi: KeyedSubtree(
        key: TurKunci.jadiMentor,
        child: KetukMengecil(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: warna.aksen,
              foregroundColor: warna.onAksen,
            ),
            onPressed: _jadiMentor,
            icon: const Icon(Icons.school),
            label: const Text(ProfilStrings.jadiMentor),
          ),
        ),
      ),
    );
  }

  /// 8-R2: kartu sorotan untuk mentor — mata kuliah yang dibimbing, mata
  /// kuliah tambahan yang masih ditinjau, dan tombol aksen Kelola mata kuliah.
  Widget _kartuStatusMentor() {
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final menunggu = auth.mataKuliahMenunggu;
    return _KartuSorotan(
      judul: ProfilStrings.statusMentorJudul,
      isi: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ProfilStrings.membimbing(auth.mataKuliahTerverifikasi),
            style: text.bodyMedium?.copyWith(color: warna.onSorotan),
          ),
          // 7-R3: mata kuliah tambahan yang masih ditinjau.
          if (menunggu.isNotEmpty) ...[
            const SizedBox(height: AppSizes.xs),
            LabelStatus(
              JenisStatus.menunggu,
              teks: ProfilStrings.menungguMataKuliah(menunggu),
              warna: warna.onSorotan,
            ),
          ],
          const SizedBox(height: AppSizes.xs),
          _barisDipandu(),
        ],
      ),
      aksi: KetukMengecil(
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: warna.aksen,
            foregroundColor: warna.onAksen,
          ),
          onPressed: _kelolaMataKuliah,
          icon: const Icon(Icons.edit_note),
          label: const Text(ProfilStrings.kelolaMataKuliah),
        ),
      ),
    );
  }

  /// 9-R3: "Memandu N sirkel mendatang" (dari data; tanpa angka batas karena
  /// batas 3 tidak ditegakkan) — ketuk → Sirkel saya, tempat sesi yang dipandu
  /// tampil di Jadwal/Diikuti. Target ketuk ≥ 48.
  Widget _barisDipandu() {
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final id = auth.pengguna?.id;
    final jumlah = id == null
        ? 0
        : Provider.of<SirkelProvider>(
            context,
            listen: false,
          ).jumlahDipanduMendatang(id);
    return KetukMengecil(
      child: InkWell(
        onTap: _bukaSirkelSaya,
        borderRadius: BorderRadius.circular(AppSizes.radiusInput),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Row(
            children: [
              Icon(Icons.groups_outlined, color: warna.onSorotan),
              const SizedBox(width: AppSizes.s),
              Expanded(
                child: Text(
                  ProfilStrings.memanduSirkel(jumlah),
                  style: text.labelLarge?.copyWith(color: warna.onSorotan),
                ),
              ),
              Icon(Icons.chevron_right, color: warna.onSorotan),
            ],
          ),
        ),
      ),
    );
  }

  /// 8-R2: tiga ubin bento — sirkel diikuti, jam belajar, materi disimpan.
  /// Angkanya sama dengan masukan perhitungan lencana
  /// (`progresLencanaSaatIni`): sirkel yang sedang diikuti, jam belajar, dan
  /// materi tersimpan. Angka berhitung naik singkat saat Profil tampil
  /// (9-R7: [AngkaBerjalan]).
  Widget _kartuStatistik() {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final sirkel = DummyData.jadwalPengguna().length;
    final jam = DummyData.jumlahJamBelajar;
    final materi = DummyData.materiTersimpan.length;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: UbinStat(
              label: ProfilStrings.statSirkel,
              nilai: AngkaBerjalan(sirkel),
              warnaLatar: scheme.primaryContainer,
              warnaTeks: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: UbinStat(
              label: ProfilStrings.statJamBelajar,
              nilai: AngkaBerjalan(
                jam,
                desimal: 1,
                format: (v) => formatJam(v.toDouble()),
              ),
              warnaLatar: warna.aksenContainer,
              warnaTeks: warna.onAksenContainer,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: UbinStat(
              label: ProfilStrings.statMateriDisimpan,
              nilai: AngkaBerjalan(materi),
            ),
          ),
        ],
      ),
    );
  }

  /// Khusus mentor: sesi dipandu, jam membimbing, rating, dan progres sertifikat.
  Widget _kartuManfaatMentor(String id) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final jam = DummyData.jamMembimbing(id);
    final rating = DummyData.ratingMentor(id);
    const target = DummyData.jamMinimalSertifikat;

    return KartuKaca(
      child: Padding(
        padding: const EdgeInsets.all(_paddingKartu),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ProfilStrings.manfaatMentor, style: text.titleMedium),
            const SizedBox(height: AppSizes.m),
            Row(
              children: [
                _kolomStatistik(
                  AngkaBerjalan(DummyData.sesiDipandu(id)),
                  ProfilStrings.statSesiDipandu,
                ),
                _pemisah(),
                _kolomStatistik(
                  AngkaBerjalan(jam),
                  ProfilStrings.statJamMembimbing,
                ),
                _pemisah(),
                _kolomStatistik(
                  Text(
                    rating == null
                        ? ProfilStrings.tandaKosong
                        : ProfilStrings.angkaRating(rating),
                  ),
                  ProfilStrings.statRating,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.m),
            Row(
              children: [
                Icon(Icons.workspace_premium_outlined, color: scheme.primary),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Text(ProfilStrings.sertifikat, style: text.titleSmall),
                ),
                if (DummyData.sertifikatTersedia(id))
                  KetukMengecil(
                    child: TextButton(
                      onPressed: _lihatSertifikat,
                      child: const Text(ProfilStrings.lihatSertifikat),
                    ),
                  )
                else
                  Text(
                    ProfilStrings.progresSertifikat(jam, target),
                    style: text.labelLarge,
                  ),
              ],
            ),
            if (!DummyData.sertifikatTersedia(id)) ...[
              const SizedBox(height: AppSizes.s),
              BilahProgres(rasio: (jam / target).clamp(0.0, 1.0)),
            ],
            const SizedBox(height: AppSizes.s),
            Text(
              ProfilStrings.catatanSertifikat,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  // Expanded membagi lebar kartu menjadi 3 kolom sama besar.
  /// Satu angka statistik + label.
  Widget _kolomStatistik(Widget nilai, String label) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Expanded(
      child: Column(
        children: [
          DefaultTextStyle.merge(style: text.headlineSmall, child: nilai),
          Text(
            label,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _pemisah() {
    return Container(
      width: 1,
      height: AppSizes.xxl + AppSizes.s,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }

  /// Satu baris lencana teratas (yang sudah didapat lebih dulu, lalu yang paling
  /// dekat tercapai). Jumlah kolom mengikuti [lebarIsi]: 3 di ponsel, 4–6 di
  /// layar lebar; kotak ikon 48–72. Ketuk lencana untuk syarat dan progresnya.
  Widget _bagianLencana(List<ProgresLencana> progres, double lebarIsi) {
    final kolom = LencanaItem.kolomUntukLebar(lebarIsi);
    final ukuran = LencanaItem.ukuranUntukSel(lebarIsi / kolom);
    final daftar = progres.take(kolom).toList();

    return KartuKaca(
      child: Padding(
        padding: const EdgeInsets.all(_paddingKartu),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(
              title: ProfilStrings.lencanaJudul,
              actionLabel: ProfilStrings.semua,
              onAction: _bukaSemuaLencana,
            ),
            const SizedBox(height: AppSizes.s),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, item) in daftar.indexed)
                  Expanded(
                    // 9-R8: lencana masuk satu per satu.
                    child: ItemMasukBertahap(
                      indeks: i + 2,
                      child: LencanaItem(
                        progres: item,
                        ukuranKotak: ukuran,
                        latar: LencanaItem.warnaKe(context, i).$1,
                        warnaIkon: LencanaItem.warnaKe(context, i).$2,
                        onTap: () => showDetailLencanaSheet(
                          context,
                          progres: item,
                          latar: LencanaItem.warnaKe(context, i).$1,
                          warnaIkon: LencanaItem.warnaKe(context, i).$2,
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

  static const _paddingKartu = AppSizes.m;

  /// Avatar kepala 76 di dalam cincin bersegmen (tebal 5, jarak 3).
  static const _ukuranAvatarFoto = 76.0;
  static const _tebalCincinAvatar = 5.0;
  static const _jarakCincinAvatar = 3.0;
  static const _ukuranAvatarCincin =
      _ukuranAvatarFoto + (_tebalCincinAvatar + _jarakCincinAvatar) * 2;

  Future<void> _bukaSemuaLencana() => showSemuaLencanaSheet(context);

  /// Jarak kiri pemisah menu = padding 16 + ikon 24 + jarak ke judul 16.
  static const _indenPemisah = AppSizes.m * 2 + AppSizes.xl;

  Widget _menu() {
    final scheme = Theme.of(context).colorScheme;
    final jumlahSimpanan =
        DummyData.sirkelTersimpan.length + DummyData.materiTersimpan.length;

    // 8-R2: menu dalam satu kartu bergrup (sudut 24); Keluar berwarna error.
    // 9-R8: pemisah mulai sejajar teks baris, seperti daftar di iOS.
    final pemisah = Divider(
      indent: _indenPemisah,
      color: scheme.surfaceContainerHighest,
    );
    // 9-E15: satu kartu kaca isi untuk seluruh menu.
    return KartuKaca(
      child: Column(
        children: [
          KetukMengecil(
            child: ListTile(
              leading: const Icon(Icons.groups),
              title: const Text(ProfilStrings.menuSirkelSaya),
              trailing: const Icon(Icons.chevron_right),
              onTap: _bukaSirkelSaya,
            ),
          ),
          pemisah,
          KetukMengecil(
            child: ListTile(
              leading: const Icon(Icons.bookmarks_outlined),
              title: const Text(ProfilStrings.menuSimpanan),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // P4: Badge jumlah item tersimpan; disembunyikan bila 0.
                  Badge.count(
                    count: jumlahSimpanan,
                    isLabelVisible: jumlahSimpanan > 0,
                  ),
                  const SizedBox(width: AppSizes.s),
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: _bukaSimpanan,
            ),
          ),
          pemisah,
          KetukMengecil(
            child: ListTile(
              leading: const Icon(Icons.logout),
              iconColor: scheme.error,
              textColor: scheme.error,
              title: const Text(ProfilStrings.keluar),
              onTap: _keluar,
            ),
          ),
        ],
      ),
    );
  }
}

/// 8-R2: kartu sorotan Profil (kaca isi `sorotan`, sudut 28): judul ExtraBold,
/// isi, lalu satu tombol aksi.
class _KartuSorotan extends StatelessWidget {
  const _KartuSorotan({
    required this.judul,
    required this.isi,
    required this.aksi,
  });

  final String judul;
  final Widget isi;
  final Widget aksi;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final bahan = context.kacaIsi;
    final text = Theme.of(context).textTheme;
    final bentuk = bahan.bentukUtama(AppSizes.radiusSorotan);
    // 9-J6: Material (bukan Container), agar lapisan tekan baris "Memandu N
    // sirkel" tergambar di atas latar kartu, bukan tertutup olehnya.
    return BayanganKaca(
      bentuk: bentuk,
      child: Material(
        color: bahan.pekat(warna.sorotan),
        shape: bentuk,
        child: AlasKaca(
          ragam: RagamKaca.utama,
          warna: warna.sorotan,
          bentuk: bentuk,
          bertinta: true,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: text.titleLarge?.copyWith(
                    color: warna.onSorotan,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                isi,
                const SizedBox(height: AppSizes.m),
                aksi,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
