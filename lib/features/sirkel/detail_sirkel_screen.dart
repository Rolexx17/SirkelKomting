import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/dummy/dummy_data.dart';
import '../../data/models/app_user.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/cover_image.dart';
import '../../shared/widgets/ikon_simpan.dart';
import '../../shared/widgets/info_row.dart';
import '../../shared/widgets/mode_badge.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/sirkel_card.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../state/auth_provider.dart';
import '../../state/sirkel_provider.dart';
import 'anggota_sheet.dart';
import 'denah_screen.dart';
import 'gabung_dialog.dart';
import 'laporan_sheet.dart';
import 'profil_mentor_sheet.dart';
import 'sirkel_layout.dart';
import 'sirkel_strings.dart';
import 'sirkel_waktu.dart';

/// Argumen route Detail Sirkel bila sampul kartu asal perlu terbang (Hero).
/// Pemanggil lain cukup mengirim id (String).
class DetailSirkelArgumen {
  const DetailSirkelArgumen(this.sirkelId, {required this.heroTag});

  final String sirkelId;

  /// Sama dengan [SirkelCard.heroTag] kartu yang diketuk.
  final Object heroTag;
}

/// Layar Detail Sirkel. Id sirkel dikirim lewat argumen route `/detail-sirkel`
/// (String atau [DetailSirkelArgumen]), atau lewat [sirkelId], lalu datanya
/// dibaca dari SirkelProvider (ikut berubah saat gabung/keluar).
class DetailSirkelScreen extends StatefulWidget {
  const DetailSirkelScreen({super.key, this.sirkelId});

  /// Opsional; bila null, id dibaca dari `ModalRoute.settings.arguments`.
  final String? sirkelId;

  @override
  State<DetailSirkelScreen> createState() => _DetailSirkelScreenState();
}

class _DetailSirkelScreenState extends State<DetailSirkelScreen> {
  Object? get _argumen => ModalRoute.of(context)?.settings.arguments;

  String? get _id {
    final arg = _argumen;
    return widget.sirkelId ??
        switch (arg) {
          final String id => id,
          final DetailSirkelArgumen a => a.sirkelId,
          _ => null,
        };
  }

  /// Tag Hero sampul: dari kartu asal, atau tag "detail" bila dibuka dari
  /// tempat tanpa kartu (notifikasi, sheet sesi).
  Object _heroTag(String id) {
    final arg = _argumen;
    return arg is DetailSirkelArgumen
        ? arg.heroTag
        : SirkelCard.tagSampul('detail', id);
  }

  /// true sesaat setelah pengguna bergabung di layar ini; avatarnya di baris
  /// anggota lalu muncul dengan fade + scale.
  bool _baruGabung = false;

  /// Pengguna yang baru keluar: data sudah dihapus seketika, tetapi avatarnya
  /// ditahan sebentar di baris anggota untuk animasi memudar + mengecil.
  AppUser? _avatarKeluar;

  void _snack(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _gabung(Sirkel sirkel) async {
    final sirkelProvider = context.read<SirkelProvider>();
    // Gabung ditolak bila waktunya tumpang tindih dengan sirkel yang sudah diikuti.
    final bentrok = sirkelProvider.cariBentrok(sirkel);
    if (bentrok != null) {
      await _infoBentrok(context, sirkel, bentrok);
      return;
    }
    // Gabung lewat provider: pengguna masuk anggota & jadwal, kursi berkurang,
    // dan semua layar yang memakai SirkelProvider ikut diperbarui.
    final hasil = sirkelProvider.gabung(sirkel.id);
    switch (hasil) {
      case HasilGabung.berhasil:
        setState(() {
          _baruGabung = true;
          _avatarKeluar = null;
        });
        await showGabungDialog(
          context,
          sirkelProvider.cari(sirkel.id) ?? sirkel,
        );
      case HasilGabung.penuh:
        _snack(SirkelStrings.gabungPenuh);
      case HasilGabung.sudahLewat:
        _snack(SirkelStrings.gabungLewat);
      case HasilGabung.bentrok:
      case HasilGabung.sudahGabung:
      case HasilGabung.tidakDitemukan:
        break;
    }
  }

  // Keluar sirkel lewat konfirmasi lebih dulu, karena jadwalnya ikut terhapus.
  Future<void> _keluar(Sirkel sirkel) async {
    final yakin = await _konfirmasiKeluar(context, sirkel);
    if (yakin != true || !mounted) return;
    // Pengguna dihapus dari anggota & sirkel diikuti → sesinya hilang dari jadwal.
    final pengguna = context.read<AuthProvider>().pengguna;
    context.read<SirkelProvider>().keluar(sirkel.id);
    // Avatar hanya ditahan bila animasi aktif (bila "kurangi gerak" aktif,
    // avatar langsung hilang).
    final animasiAktif =
        AppMotion.durasi(context, AppMotion.panjang) > Duration.zero;
    setState(() {
      _baruGabung = false;
      _avatarKeluar = animasiAktif ? pengguna : null;
    });
    _snack(SirkelStrings.keluarBerhasil);
  }

  // Status simpan disimpan di SirkelProvider, jadi tetap sama saat Detail dibuka lagi.
  void _toggleSimpan(String id) {
    final sirkelProvider = context.read<SirkelProvider>()..toggleSimpan(id);
    _snack(
      sirkelProvider.disimpan(id)
          ? SirkelStrings.disimpan
          : SirkelStrings.dihapusDariSimpanan,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sirkelProvider = context.watch<SirkelProvider>();
    final id = _id;
    final sirkel = id == null ? null : sirkelProvider.cari(id);
    if (sirkel == null) return const _TidakDitemukan();

    final sudahGabung = sirkelProvider.sudahGabung(sirkel.id);
    final mentorSendiri = sirkelProvider.adalahMentor(sirkel.id);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              sirkel: sirkel,
              heroTag: _heroTag(sirkel.id),
              disimpan: sirkelProvider.disimpan(sirkel.id),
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
                    baruGabung: _baruGabung,
                    avatarKeluar: _avatarKeluar,
                    onAvatarHilang: () {
                      if (mounted) setState(() => _avatarKeluar = null);
                    },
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

/// Dialog jadwal bentrok: gabung ditolak karena waktunya tumpang tindih dengan
/// sirkel yang sudah diikuti.
Future<void> _infoBentrok(BuildContext context, Sirkel sirkel, Sirkel bentrok) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.event_busy),
      title: const Text(SirkelStrings.bentrokJudul),
      content: Text(
        SirkelStrings.bentrokPesan(
          judul: sirkel.judul,
          jadwal: jadwalRingkas(sirkel),
          judulBentrok: '${bentrok.mataKuliah} · ${bentrok.judul}',
          jadwalBentrok: jadwalRingkas(bentrok),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(SirkelStrings.mengerti),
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
    required this.heroTag,
    required this.disimpan,
    required this.onSimpan,
    required this.onLaporkan,
  });

  final Sirkel sirkel;
  final Object heroTag;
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
          // Sampul kartu yang diketuk terbang ke sini (Hero).
          Hero(
            tag: heroTag,
            child: CoverImage(
              path: sirkel.cover,
              width: double.infinity,
              height: tinggi,
              radius: 0,
            ),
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
                  _TombolSimpan(disimpan: disimpan, onPressed: onSimpan),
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

/// Tombol bookmark bulat; ikonnya beranimasi lewat [IkonSimpan] (pola gerak
/// bersama yang juga dipakai Detail Materi).
class _TombolSimpan extends StatelessWidget {
  const _TombolSimpan({required this.disimpan, required this.onPressed});

  final bool disimpan;
  final VoidCallback onPressed;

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
      child: IconButton(
        tooltip: disimpan ? SirkelStrings.hapusSimpanan : SirkelStrings.simpan,
        onPressed: onPressed,
        icon: IkonSimpan(
          disimpan: disimpan,
          warna: disimpan ? scheme.primary : scheme.onSurface,
        ),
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
    required this.baruGabung,
    required this.avatarKeluar,
    required this.onAvatarHilang,
    required this.onLihatAnggota,
    required this.onLihatMentor,
  });

  final Sirkel sirkel;
  final bool sudahGabung;
  final bool mentorSendiri;
  final bool baruGabung;

  /// Avatar pengguna yang baru keluar (ditahan selama animasi), atau null.
  final AppUser? avatarKeluar;

  /// Dipanggil setelah animasi avatar keluar selesai.
  final VoidCallback onAvatarHilang;
  final VoidCallback onLihatAnggota;
  final VoidCallback onLihatMentor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final online = sirkel.mode == ModeBelajar.online;
    final idPengguna = context.watch<AuthProvider>().pengguna?.id;
    final sekarang = DateTime.now();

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
            // Versi polos agar rata kiri dengan judul.
            ModeBadge(mode: sirkel.mode, polos: true),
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
                // Tanggal lengkap + keterangan relatif ("3 hari lagi", "Hari
                // ini", "Sedang berlangsung", "Sudah selesai").
                InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: SirkelStrings.jadwal,
                  value: jadwalPanjang(sirkel),
                  subtitle: keteranganWaktu(sirkel, sekarang),
                  warnaSubtitle: warnaTahap(
                    scheme,
                    tahapSesi(sirkel, sekarang),
                  ),
                ),
                const SizedBox(height: AppSizes.m),
                InfoRow(
                  icon: online ? Icons.videocam : Icons.place,
                  label: SirkelStrings.lokasi,
                  value: sirkel.lokasi,
                  subtitle: _keteranganLokasi(online),
                  // Sirkel offline: buka denah gedung dengan ruang tujuan (6-J4).
                  trailing: online
                      ? null
                      : TextButton.icon(
                          onPressed: () => bukaDenah(context, sirkel),
                          icon: const Icon(Icons.map_outlined),
                          label: const Text(SirkelStrings.lihatDenah),
                        ),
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
        if (sirkel.anggota.isEmpty && avatarKeluar == null)
          Text(
            SirkelStrings.belumAdaAnggota,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        // P6: Wrap agar avatar anggota pindah baris otomatis bila tidak muat.
        // Umpan balik: tinggi baris anggota menyesuaikan halus saat gabung/keluar.
        AnimatedSize(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          curve: AppMotion.kurva,
          alignment: Alignment.topLeft,
          child: Wrap(
            spacing: AppSizes.m,
            runSpacing: AppSizes.m,
            children: [
              for (final a in sirkel.anggota)
                _munculBila(
                  context,
                  aktif: baruGabung && a.id == idPengguna,
                  child: _itemAnggota(text, a),
                ),
              // Umpan balik: avatar pengguna yang keluar memudar + mengecil
              // (kebalikan animasi gabung), lalu dilepas dari baris.
              if (avatarKeluar case final a?)
                TweenAnimationBuilder<double>(
                  key: ValueKey('keluar-${a.id}'),
                  tween: Tween(begin: 1, end: 0),
                  duration: AppMotion.durasi(context, AppMotion.panjang),
                  curve: AppMotion.kurva,
                  onEnd: onAvatarHilang,
                  builder: (context, t, child) => Opacity(
                    opacity: t,
                    child: Transform.scale(scale: t, child: child),
                  ),
                  child: _itemAnggota(text, a),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Satu anggota: avatar + nama depan.
  Widget _itemAnggota(TextTheme text, AppUser a) {
    return SizedBox(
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
    );
  }

  /// Umpan balik: avatar pengguna yang baru bergabung muncul dengan fade + scale.
  /// Anggota lain (dan saat halaman baru dibuka) tampil langsung tanpa animasi.
  Widget _munculBila(
    BuildContext context, {
    required bool aktif,
    required Widget child,
  }) {
    if (!aktif) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, AppMotion.panjang),
      curve: AppMotion.kurva,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: t, child: child),
      ),
      child: child,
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
    final terverifikasi = DummyData.mataKuliahTerverifikasi(mentor.id)
        .contains(sirkel.mataKuliah);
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
                      SirkelStrings.prodiAngkatan(
                        mentor.prodi,
                        mentor.angkatan,
                      ),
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

/// Bar bawah tetap, isinya mengikuti status: Kamu mentor ("Lihat jadwal"),
/// Sudah selesai (nonaktif), Kamu anggota ("Keluar sirkel"), Penuh (Gabung
/// nonaktif, label merah), atau "Gabung sirkel".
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

    // Gabung hanya aktif bila masih ada kursi; sirkel yang sudah selesai tidak
    // bisa digabung lagi.
    final bisaGabung = !sirkel.penuh;
    final selesai = sirkel.sudahSelesai(DateTime.now());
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
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        // Umpan balik: sisa kursi berhitung turun saat bergabung
                        // (dan naik saat keluar). Tween awal begin = end, jadi
                        // tidak beranimasi saat halaman dibuka.
                        TweenAnimationBuilder<int>(
                          tween: IntTween(
                            begin: sirkel.sisaKursi,
                            end: sirkel.sisaKursi,
                          ),
                          duration: AppMotion.durasi(
                            context,
                            AppMotion.panjang,
                          ),
                          curve: AppMotion.kurva,
                          // "Penuh" memakai warna error (label status seragam).
                          builder: (context, sisa, _) => Text(
                            sisa <= 0
                                ? SirkelStrings.penuh
                                : SirkelStrings.sisaKursi(sisa),
                            style: text.titleMedium?.copyWith(
                              color: sisa <= 0 ? scheme.error : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.m),
                  // Umpan balik: tombol Gabung ↔ Keluar sirkel berganti dengan fade.
                  AnimatedSwitcher(
                    duration: AppMotion.durasi(context, AppMotion.sedang),
                    // Mentor tidak bisa bergabung/keluar dari sirkelnya sendiri.
                    child: mentorSendiri
                        ? OutlinedButton(
                            key: const ValueKey('mentor'),
                            onPressed: () =>
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.sirkelSaya),
                            child: const Text(SirkelStrings.lihatJadwal),
                          )
                        : selesai
                        ? const FilledButton(
                            key: ValueKey('selesai'),
                            onPressed: null,
                            child: Text(SirkelStrings.sudahSelesai),
                          )
                        : sudahGabung
                        ? OutlinedButton(
                            key: const ValueKey('anggota'),
                            onPressed: onKeluar,
                            child: const Text(SirkelStrings.keluarSirkel),
                          )
                        : FilledButton(
                            key: const ValueKey('gabung'),
                            onPressed: bisaGabung ? onGabung : null,
                            child: const Text(SirkelStrings.gabung),
                          ),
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
      appBar: AppBar(title: const Text(SirkelStrings.judulDetail)),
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
