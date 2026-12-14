import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/info_row.dart';
import '../../shared/widgets/mode_badge.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/user_avatar.dart';
import 'anggota_sheet.dart';
import 'gabung_dialog.dart';
import 'laporan_sheet.dart';
import 'profil_mentor_sheet.dart';
import 'sirkel_layout.dart';
import 'sirkel_strings.dart';
import 'sirkel_waktu.dart';

/// Layar Detail Sirkel. Id sirkel dikirim lewat argumen route `/detail-sirkel`
/// (atau lewat [sirkelId]), lalu datanya diambil dengan `DummyData.cariSirkel`.
class DetailSirkelScreen extends StatefulWidget {
  const DetailSirkelScreen({super.key, this.sirkelId});

  /// Opsional; bila null, id dibaca dari `ModalRoute.settings.arguments`.
  final String? sirkelId;

  @override
  State<DetailSirkelScreen> createState() => _DetailSirkelScreenState();
}

class _DetailSirkelScreenState extends State<DetailSirkelScreen> {
  String? get _id {
    final arg = ModalRoute.of(context)?.settings.arguments;
    return widget.sirkelId ?? (arg is String ? arg : null);
  }

  void _snack(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _gabung(Sirkel sirkel) async {
    // Cek bentrok dengan jadwal sirkel yang sudah diikuti. Bila bentrok, pengguna
    // diberi tahu dulu dan boleh tetap gabung (misalnya hanya ikut sebagian sesi).
    final bentrok = cariBentrok(sirkel, DummyData.sirkelDiikuti);
    if (bentrok != null) {
      final tetapGabung = await _konfirmasiBentrok(context, sirkel, bentrok);
      if (tetapGabung != true) return;
    }
    if (!mounted) return;
    // Gabung mengubah data di memori: Nadia masuk anggota & sirkelDiikuti, kursi berkurang.
    DummyData.gabung(sirkel.id);
    setState(() {});
    await showGabungDialog(context, DummyData.cariSirkel(sirkel.id) ?? sirkel);
  }

  // Keluar sirkel lewat konfirmasi lebih dulu, karena jadwalnya ikut terhapus.
  Future<void> _keluar(Sirkel sirkel) async {
    final yakin = await _konfirmasiKeluar(context, sirkel);
    if (yakin != true || !mounted) return;
    // Pengguna dihapus dari anggota & sirkelDiikuti → sesinya hilang dari jadwal.
    DummyData.keluarSirkel(sirkel.id);
    setState(() {});
    _snack(SirkelStrings.keluarBerhasil);
  }

  // Status simpan disimpan di DummyData, jadi tetap sama saat Detail dibuka lagi.
  void _toggleSimpan(String id) {
    DummyData.toggleSimpanSirkel(id);
    setState(() {});
    _snack(
      DummyData.sirkelDisimpan(id)
          ? SirkelStrings.disimpan
          : SirkelStrings.dihapusDariSimpanan,
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = _id;
    final sirkel = id == null ? null : DummyData.cariSirkel(id);
    if (sirkel == null) return const _TidakDitemukan();

    final sudahGabung = DummyData.sudahGabung(sirkel.id);
    final mentorSendiri = DummyData.adalahMentorSirkel(sirkel.id);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              sirkel: sirkel,
              disimpan: DummyData.sirkelDisimpan(sirkel.id),
              onSimpan: () => _toggleSimpan(sirkel.id),
              onLaporkan: () => showLaporanSheet(context, sirkel.id),
            ),
            // P7: di layar lebar konten dibatasi 560 px dan ditengahkan,
            // sedangkan header di atas tetap selebar layar.
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxContentWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.pagePadding),
                  child: _Konten(
                    sirkel: sirkel,
                    sudahGabung: sudahGabung,
                    mentorSendiri: mentorSendiri,
                    onLihatAnggota: () => showAnggotaSheet(context, sirkel),
                    onLihatMentor: () =>
                        showProfilMentorSheet(context, sirkel.mentor),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _BarBawah(
        sirkel: sirkel,
        sudahGabung: sudahGabung,
        mentorSendiri: mentorSendiri,
        onGabung: () => _gabung(sirkel),
        onKeluar: () => _keluar(sirkel),
      ),
    );
  }
}

/// Dialog peringatan jadwal bentrok. Mengembalikan true bila "Tetap gabung" ditekan.
Future<bool?> _konfirmasiBentrok(
  BuildContext context,
  Sirkel sirkel,
  Sirkel bentrok,
) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.event_busy),
      title: const Text(SirkelStrings.bentrokJudul),
      content: Text(
        SirkelStrings.bentrokPesan(
          judul: sirkel.judul,
          jadwal: SirkelStrings.jadwalLengkap(
            sirkel.hari,
            sirkel.jam,
            jamSelesai(sirkel.jam),
          ),
          judulBentrok: '${bentrok.mataKuliah} · ${bentrok.judul}',
          jadwalBentrok: SirkelStrings.jadwalLengkap(
            bentrok.hari,
            bentrok.jam,
            jamSelesai(bentrok.jam),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(SirkelStrings.batal),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(SirkelStrings.tetapGabung),
        ),
      ],
    ),
  );
}

/// Dialog konfirmasi keluar. Mengembalikan true bila "Keluar" ditekan,
/// false untuk "Batal", dan null bila dialog ditutup dengan mengetuk di luar.
Future<bool?> _konfirmasiKeluar(BuildContext context, Sirkel sirkel) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(SirkelStrings.keluarJudul(sirkel.judul)),
        content: const Text(SirkelStrings.keluarPesan),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(SirkelStrings.batal),
          ),
          // Aksi yang menghapus data diberi warna error sebagai peringatan (M3).
          TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(SirkelStrings.keluar),
          ),
        ],
      );
    },
  );
}

/// Header: sampul (220 px, 140 px di HP landscape) dengan tombol kembali,
/// bookmark, dan menu Lainnya (Laporkan sirkel).
class _Header extends StatelessWidget {
  const _Header({
    required this.sirkel,
    required this.disimpan,
    required this.onSimpan,
    required this.onLaporkan,
  });

  final Sirkel sirkel;
  final bool disimpan;
  final VoidCallback onSimpan;
  final VoidCallback onLaporkan;

  @override
  Widget build(BuildContext context) {
    // P7: hanya di HP landscape header dipendekkan agar tidak memakan lebih dari
    // setengah layar. Desktop & tablet landscape tetap 220 px (lihat landscapeHp).
    final tinggi = landscapeHp(context)
        ? AppSizes.detailHeaderLandscape
        : AppSizes.detailHeader;

    // P6: Stack menumpuk tombol di atas gambar sampul.
    return SizedBox(
      height: tinggi,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CoverImage(
            path: sirkel.cover,
            width: double.infinity,
            height: tinggi,
            radius: 0,
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TombolBulat(
                    icon: Icons.arrow_back,
                    tooltip: SirkelStrings.kembali,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  _TombolBulat(
                    icon: disimpan ? Icons.bookmark : Icons.bookmark_border,
                    tooltip: disimpan
                        ? SirkelStrings.hapusSimpanan
                        : SirkelStrings.simpan,
                    onPressed: onSimpan,
                  ),
                  const SizedBox(width: AppSizes.s),
                  _MenuLainnya(onLaporkan: onLaporkan),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menu ⋮ "Lainnya" berlatar bulat seperti tombol header lain.
class _MenuLainnya extends StatelessWidget {
  const _MenuLainnya({required this.onLaporkan});

  final VoidCallback onLaporkan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: AppSizes.circleButton,
      height: AppSizes.circleButton,
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: PopupMenuButton<void>(
        tooltip: SirkelStrings.lainnya,
        icon: Icon(Icons.more_vert, color: scheme.onSurface),
        itemBuilder: (_) => [
          PopupMenuItem<void>(
            onTap: onLaporkan,
            child: const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.flag_outlined),
              title: Text(SirkelStrings.laporkan),
            ),
          ),
        ],
      ),
    );
  }
}

class _TombolBulat extends StatelessWidget {
  const _TombolBulat({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // P5: Container bulat berlatar surface 90% agar ikon terbaca di atas gambar.
    return Container(
      width: AppSizes.circleButton,
      height: AppSizes.circleButton,
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: scheme.onSurface),
        onPressed: onPressed,
      ),
    );
  }
}

class _Konten extends StatelessWidget {
  const _Konten({
    required this.sirkel,
    required this.sudahGabung,
    required this.mentorSendiri,
    required this.onLihatAnggota,
    required this.onLihatMentor,
  });

  final Sirkel sirkel;
  final bool sudahGabung;
  final bool mentorSendiri;
  final VoidCallback onLihatAnggota;
  final VoidCallback onLihatMentor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final online = sirkel.mode == ModeBelajar.online;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sirkel.mataKuliah.toUpperCase(),
          style: text.labelMedium?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: AppSizes.xs),
        Text(sirkel.judul, style: text.headlineSmall),
        const SizedBox(height: AppSizes.sm),
        // Label statis (bukan Chip yang tampak seperti tombol): ModeBadge + level.
        Row(
          children: [
            ModeBadge(mode: sirkel.mode),
            const SizedBox(width: AppSizes.sm),
            Icon(
              Icons.signal_cellular_alt,
              size: AppSizes.iconS,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSizes.xs),
            Text(
              sirkel.level,
              style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.l),
        _KartuMentor(sirkel: sirkel, onTap: onLihatMentor),
        const SizedBox(height: AppSizes.xl),
        Text(SirkelStrings.tentang, style: text.titleMedium),
        const SizedBox(height: AppSizes.s),
        Text(
          sirkel.deskripsi,
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSizes.l),
        // P4: Card bergaya sama dengan kartu mentor, jadi semua blok info seragam.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.m),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: SirkelStrings.jadwal,
                  value: SirkelStrings.jadwalLengkap(
                    sirkel.hari,
                    sirkel.jam,
                    jamSelesai(sirkel.jam),
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                InfoRow(
                  icon: online ? Icons.videocam : Icons.place,
                  label: SirkelStrings.lokasi,
                  value: sirkel.lokasi,
                  subtitle: _keteranganLokasi(online),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.xl),
        SectionHeader(
          title: SirkelStrings.anggota(sirkel.anggota.length, sirkel.kuota),
          actionLabel: SirkelStrings.lihat,
          onAction: onLihatAnggota,
        ),
        const SizedBox(height: AppSizes.sm),
        if (sirkel.anggota.isEmpty)
          Text(
            SirkelStrings.belumAdaAnggota,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        // P6: Wrap agar avatar anggota pindah baris otomatis bila tidak muat.
        Wrap(
          spacing: AppSizes.m,
          runSpacing: AppSizes.m,
          children: [
            for (final a in sirkel.anggota)
              SizedBox(
                width: AppSizes.avatarAnggota + AppSizes.m,
                child: Column(
                  children: [
                    UserAvatar(
                      imagePath: a.avatar,
                      nama: a.nama,
                      size: AppSizes.avatarAnggota,
                    ),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      a.nama.split(' ').first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  // Offline: cukup "Di area kampus". Online: keterangan tautan sesuai peran.
  String? _keteranganLokasi(bool online) {
    if (!online) return SirkelStrings.areaKampus;
    if (mentorSendiri) return SirkelStrings.tautanUntukMentor;
    return sudahGabung
        ? SirkelStrings.tautanDariMentor
        : SirkelStrings.tautanSetelahGabung;
  }
}

/// Kartu mentor: identitas, baris kepercayaan (terverifikasi + nilai, rating
/// dari ulasan). Ketuk untuk membuka profil mentor.
class _KartuMentor extends StatelessWidget {
  const _KartuMentor({required this.sirkel, required this.onTap});

  final Sirkel sirkel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final mentor = sirkel.mentor;
    // Rating = rata-rata ulasan, sama dengan urutan "Rating mentor" di Jelajah.
    final rating = DummyData.ratingMentor(mentor.id);
    final terverifikasi =
        DummyData.mataKuliahTerverifikasi(mentor.id).contains(sirkel.mataKuliah);
    final nilai = DummyData.nilaiMataKuliah(mentor.id, sirkel.mataKuliah);
    final kecil = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.m),
          child: Row(
            children: [
              UserAvatar(
                imagePath: mentor.avatar,
                nama: mentor.nama,
                size: AppSizes.avatarM,
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mentor.nama, style: text.titleSmall),
                    Text(
                      SirkelStrings.prodiAngkatan(mentor.prodi, mentor.angkatan),
                      style: kecil,
                    ),
                    if (terverifikasi && nilai != null) ...[
                      const SizedBox(height: AppSizes.xs),
                      _BarisIkon(
                        ikon: Icons.verified,
                        warnaIkon: scheme.primary,
                        teks: SirkelStrings.terverifikasi(
                          nilai,
                          sirkel.mataKuliah,
                        ),
                        gaya: text.labelMedium?.copyWith(color: scheme.primary),
                      ),
                    ],
                    if (rating != null) ...[
                      const SizedBox(height: AppSizes.xs),
                      _BarisIkon(
                        ikon: Icons.star_rounded,
                        warnaIkon: scheme.tertiary,
                        teks: SirkelStrings.ratingUlasan(
                          SirkelStrings.angkaRating(rating),
                          DummyData.jumlahUlasan(mentor.id),
                        ),
                        gaya: kecil,
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                semanticLabel: SirkelStrings.lihatProfilMentor,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikon kecil + teks satu baris (dipakai baris kepercayaan kartu mentor).
class _BarisIkon extends StatelessWidget {
  const _BarisIkon({
    required this.ikon,
    required this.warnaIkon,
    required this.teks,
    this.gaya,
  });

  final IconData ikon;
  final Color warnaIkon;
  final String teks;
  final TextStyle? gaya;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, size: AppSizes.iconS, color: warnaIkon),
        const SizedBox(width: AppSizes.xs),
        Expanded(
          child: Text(
            teks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gaya,
          ),
        ),
      ],
    );
  }
}

/// Bar bawah tetap, isinya mengikuti peran pengguna:
/// mentor → "Lihat jadwal"; anggota → "Keluar sirkel"; lainnya → "Gabung sirkel".
class _BarBawah extends StatelessWidget {
  const _BarBawah({
    required this.sirkel,
    required this.sudahGabung,
    required this.mentorSendiri,
    required this.onGabung,
    required this.onKeluar,
  });

  final Sirkel sirkel;
  final bool sudahGabung;
  final bool mentorSendiri;
  final VoidCallback onGabung;
  final VoidCallback onKeluar;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // Gabung hanya aktif bila masih ada kursi.
    final bisaGabung = !sirkel.penuh;
    final label = mentorSendiri
        ? SirkelStrings.kamuMentor
        : sudahGabung
            ? SirkelStrings.kamuAnggota
            : SirkelStrings.kuota;

    return Container(
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        // P7: isi bar ikut dibatasi 560 px; heightFactor 1 agar tinggi bar mengikuti isinya.
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding,
                vertical: AppSizes.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: text.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        Text(
                          sirkel.penuh
                              ? SirkelStrings.penuh
                              : SirkelStrings.sisaKursi(sirkel.sisaKursi),
                          style: text.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.m),
                  // Mentor tidak bisa bergabung/keluar dari sirkelnya sendiri.
                  if (mentorSendiri)
                    OutlinedButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.sirkelSaya),
                      child: const Text(SirkelStrings.lihatJadwal),
                    )
                  else if (sudahGabung)
                    OutlinedButton(
                      onPressed: onKeluar,
                      child: const Text(SirkelStrings.keluarSirkel),
                    )
                  else
                    FilledButton(
                      onPressed: bisaGabung ? onGabung : null,
                      child: const Text(SirkelStrings.gabung),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ditampilkan bila id sirkel kosong atau tidak ada di data.
class _TidakDitemukan extends StatelessWidget {
  const _TidakDitemukan();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                SirkelStrings.tidakDitemukan,
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
              const SizedBox(height: AppSizes.s),
              Text(
                SirkelStrings.tidakDitemukanPesan,
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
