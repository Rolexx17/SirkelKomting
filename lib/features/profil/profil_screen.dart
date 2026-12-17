import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../data/util/waktu_data.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../../state/sirkel_provider.dart';
import '../tur/tur_kunci.dart';
import 'lencana_progres.dart';
import 'pengajuan_mentor_screen.dart';
import 'profil_strings.dart';
import 'simpanan_screen.dart';
import 'widgets/lencana_item.dart';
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

  /// Dialog konfirmasi umum; true bila tombol [labelYa] ditekan.
  Future<bool> _konfirmasi({
    required String judul,
    required String isi,
    required String labelYa,
    bool bahaya = false,
  }) async {
    final scheme = Theme.of(context).colorScheme;
    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(ProfilStrings.batal),
          ),
          TextButton(
            // Aksi berbahaya (Keluar) memakai warna error dari tema.
            style: bahaya
                ? TextButton.styleFrom(foregroundColor: scheme.error)
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(labelYa),
          ),
        ],
      ),
    );
    // Dialog ditutup dengan tap di luar → null, dianggap batal.
    return hasil ?? false;
  }

  Future<void> _ubahProfil() async {
    final disimpan = await showUbahProfilSheet(context);
    // Nama baru sudah tampil lewat AuthProvider; di sini cukup SnackBar.
    if (disimpan != true || !mounted) return;
    _info(ProfilStrings.profilDiperbarui);
  }

  void _bukaSirkelSaya() {
    Navigator.of(context).pushNamed(AppRoutes.sirkelSaya);
  }

  // Pengajuan 2 tahap di halaman sendiri (6-R3). Status berubah menjadi
  // "Sedang diverifikasi" lewat AuthProvider; SnackBar dari halaman pengajuan.
  Future<void> _jadiMentor() => bukaPengajuanMentor(context);

  /// Dialog sertifikat (simulasi) dengan tombol Unduh.
  Future<void> _lihatSertifikat() async {
    final pengguna = context.read<AuthProvider>().pengguna;
    if (pengguna == null) return;
    final unduh = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(ProfilStrings.tutup),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(ProfilStrings.unduhSertifikat),
          ),
        ],
      ),
    );
    if (unduh == true && mounted) _info(ProfilStrings.sertifikatDiunduh);
  }

  void _bukaSimpanan() {
    // SimpananScreen tidak punya route di AppRoutes, jadi dibuka lewat MaterialPageRoute.
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SimpananScreen()));
  }

  Future<void> _keluar() async {
    final ya = await _konfirmasi(
      judul: ProfilStrings.keluarJudul,
      isi: ProfilStrings.keluarIsi,
      labelYa: ProfilStrings.keluar,
      bahaya: true,
    );
    if (!ya || !mounted) return;
    // pushNamedAndRemoveUntil menghapus seluruh riwayat, jadi tombol kembali di
    // Masuk tidak bisa membuka Profil lagi setelah keluar.
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.masuk, (route) => false);
    context.read<AuthProvider>().keluar();
  }

  @override
  Widget build(BuildContext context) {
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
            final statistik = _kartuStatistik(progres);
            final lencana = _bagianLencana(
              progres,
              lebarKartu - _paddingKartu * 2,
            );
            final mentor = statusMentor == StatusMentor.mentor;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              child: Align(
                alignment: Alignment.topCenter,
                // P7: di layar sangat lebar konten dibatasi agar tidak terlalu melebar.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Responsive.expandedBreakpoint,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _kepala(pengguna, statusMentor),
                      // Manfaat mentor tepat di bawah kepala profil.
                      if (mentor) ...[
                        const SizedBox(height: AppSizes.xl),
                        _kartuManfaatMentor(pengguna.id),
                      ],
                      const SizedBox(height: AppSizes.xl),
                      if (berdampingan)
                        // IntrinsicHeight + stretch: tinggi kedua kartu disamakan.
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: statistik),
                              const SizedBox(width: AppSizes.xl),
                              Expanded(child: lencana),
                            ],
                          ),
                        )
                      else ...[
                        statistik,
                        const SizedBox(height: AppSizes.m),
                        lencana,
                      ],
                      const SizedBox(height: AppSizes.xl),
                      _menu(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// [pengguna] dan [statusMentor] dibaca dari AuthProvider di build, jadi
  /// perubahan dari Ubah profil atau pengajuan mentor langsung tampil.
  Widget _kepala(AppUser pengguna, StatusMentor statusMentor) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // switch expression: satu status → label, ikon, dan warna.
    final (labelPeran, ikonPeran, warnaPeran) = switch (statusMentor) {
      StatusMentor.peserta => (
        ProfilStrings.peranPeserta,
        Icons.person_outline,
        scheme.onSurfaceVariant,
      ),
      StatusMentor.menunggu => (
        ProfilStrings.peranMenunggu,
        Icons.hourglass_top,
        scheme.tertiary,
      ),
      StatusMentor.mentor => (
        ProfilStrings.peranMentor,
        Icons.verified,
        scheme.primary,
      ),
    };

    return Column(
      children: [
        // Akun baru (avatar kosong) tampil sebagai inisial nama.
        UserAvatar(
          imagePath: pengguna.avatar,
          size: AppSizes.avatarL,
          nama: pengguna.nama,
        ),
        const SizedBox(height: AppSizes.m),
        Text(
          pengguna.nama,
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        const SizedBox(height: AppSizes.xs),
        Text(
          ProfilStrings.prodiAngkatan(pengguna.prodi, pengguna.angkatan),
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSizes.s),
        // Label peran statis (ikon + teks, tanpa bentuk chip) agar tidak tampak
        // seperti tombol; gayanya sama dengan baris "Online · Pemula" di Detail
        // Sirkel. Status mentor hanya tampil di sini, tidak diulang di menu.
        Row(
          key: ProfilScreen.kunciLabelPeran,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikonPeran, size: AppSizes.iconS, color: warnaPeran),
            const SizedBox(width: AppSizes.xs),
            Text(
              labelPeran,
              style: text.labelLarge?.copyWith(color: warnaPeran),
            ),
          ],
        ),
        // Keterangan pendek hanya bila perlu (menunggu / mentor).
        if (statusMentor != StatusMentor.peserta) ...[
          const SizedBox(height: AppSizes.xs),
          _barisStatus(statusMentor),
        ],
        const SizedBox(height: AppSizes.m),
        // Peserta: tombol tonal "Jadi mentor" di samping Ubah profil.
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSizes.s,
          runSpacing: AppSizes.s,
          children: [
            OutlinedButton.icon(
              onPressed: _ubahProfil,
              icon: const Icon(Icons.edit),
              label: const Text(ProfilStrings.ubahProfil),
            ),
            if (statusMentor == StatusMentor.peserta)
              // Key dipakai tur pengenalan (langkah terakhir "Jadi mentor").
              KeyedSubtree(
                key: TurKunci.jadiMentor,
                child: FilledButton.tonalIcon(
                  onPressed: _jadiMentor,
                  icon: const Icon(Icons.school),
                  label: const Text(ProfilStrings.jadiMentor),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// "Sedang diverifikasi" atau "Membimbing Kalkulus I, …" dengan ikon kecil.
  /// Keterangan di bawah label peran: "Sedang diverifikasi" atau "Membimbing …".
  /// Teks biasa tanpa ikon, karena ikonnya sudah ada di label peran.
  Widget _barisStatus(StatusMentor status) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Text(
      status == StatusMentor.menunggu
          ? ProfilStrings.sedangDiverifikasi
          : ProfilStrings.membimbing(
              Provider.of<AuthProvider>(
                context,
                listen: false,
              ).mataKuliahTerverifikasi,
            ),
      textAlign: TextAlign.center,
      style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
    );
  }

  Widget _kartuStatistik(List<ProgresLencana> progres) {
    return Card(
      shape: _bentukKartu,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.l),
        // Center: saat tingginya disamakan dengan kartu lencana, isi tetap di tengah.
        child: Center(
          child: Row(
            children: [
              _kolomStatistik(
                '${DummyData.sirkelDiikuti.length}',
                ProfilStrings.statSirkel,
                angka: DummyData.sirkelDiikuti.length,
              ),
              _pemisah(),
              _kolomStatistik(
                formatJam(DummyData.jumlahJamBelajar),
                ProfilStrings.statJamBelajar,
                angka: DummyData.jumlahJamBelajar,
              ),
              _pemisah(),
              _kolomStatistik(
                '${progres.where((p) => p.didapat).length}',
                ProfilStrings.statLencana,
                angka: progres.where((p) => p.didapat).length,
              ),
            ],
          ),
        ),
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

    return Card(
      shape: _bentukKartu,
      margin: EdgeInsets.zero,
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
                  '${DummyData.sesiDipandu(id)}',
                  ProfilStrings.statSesiDipandu,
                ),
                _pemisah(),
                _kolomStatistik('$jam', ProfilStrings.statJamMembimbing),
                _pemisah(),
                _kolomStatistik(
                  rating == null
                      ? ProfilStrings.tandaKosong
                      : ProfilStrings.angkaRating(rating),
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
                  TextButton(
                    onPressed: _lihatSertifikat,
                    child: const Text(ProfilStrings.lihatSertifikat),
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
  /// Satu angka statistik + label. Bila [angka] diisi, angka berhitung naik
  /// dari 0 saat Profil pertama tampil (dan berhitung ke nilai baru bila
  /// berubah); di akhir animasi tampil [nilai] persis.
  Widget _kolomStatistik(String nilai, String label, {num? angka}) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final akhir = angka?.toDouble();

    return Expanded(
      child: Column(
        children: [
          if (akhir == null)
            Text(nilai, style: text.headlineSmall)
          else
            // Umpan balik: angka statistik berhitung naik singkat saat tampil.
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: akhir),
              duration: AppMotion.durasi(context, AppMotion.panjang),
              curve: AppMotion.kurva,
              builder: (context, v, _) => Text(
                v == akhir ? nilai : '${v.round()}',
                style: text.headlineSmall,
              ),
            ),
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
    final scheme = Theme.of(context).colorScheme;
    final kolom = LencanaItem.kolomUntukLebar(lebarIsi);
    final ukuran = LencanaItem.ukuranUntukSel(lebarIsi / kolom);
    final daftar = progres.take(kolom).toList();

    return Card(
      shape: _bentukKartu,
      margin: EdgeInsets.zero,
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
                    child: LencanaItem(
                      progres: item,
                      ukuranKotak: ukuran,
                      latar: LencanaItem.warnaKe(scheme, i).$1,
                      warnaIkon: LencanaItem.warnaKe(scheme, i).$2,
                      onTap: () => showDetailLencanaSheet(
                        context,
                        progres: item,
                        latar: LencanaItem.warnaKe(scheme, i).$1,
                        warnaIkon: LencanaItem.warnaKe(scheme, i).$2,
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

  Future<void> _bukaSemuaLencana() => showSemuaLencanaSheet(context);

  Widget _menu() {
    final scheme = Theme.of(context).colorScheme;
    final jumlahSimpanan =
        DummyData.sirkelTersimpan.length + DummyData.materiTersimpan.length;

    return Card(
      shape: _bentukKartu,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.groups),
            title: const Text(ProfilStrings.menuSirkelSaya),
            trailing: const Icon(Icons.chevron_right),
            onTap: _bukaSirkelSaya,
          ),
          const Divider(indent: AppSizes.m, endIndent: AppSizes.m),
          ListTile(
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
          const Divider(indent: AppSizes.m, endIndent: AppSizes.m),
          ListTile(
            leading: const Icon(Icons.logout),
            iconColor: scheme.error,
            textColor: scheme.error,
            title: const Text(ProfilStrings.keluar),
            onTap: _keluar,
          ),
        ],
      ),
    );
  }
}
