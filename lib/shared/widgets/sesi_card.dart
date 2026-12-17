import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../features/sirkel/denah_screen.dart';
import '../../features/sirkel_saya/jadwal_util.dart';
import '../../features/sirkel_saya/sirkel_saya_strings.dart';
import 'cover_image.dart';
import 'label_status.dart';
import 'user_avatar.dart';

/// Kartu satu sesi dengan hierarki yang sama seperti SirkelCard: sampul kecil,
/// MATA KULIAH, judul topik, avatar + nama mentor, lalu waktu dan lokasi.
/// Dipakai di Sirkel Saya dan bagian "Jadwal terdekat" di Beranda.
class SesiCard extends StatelessWidget {
  const SesiCard({
    super.key,
    required this.sirkel,
    required this.sesi,
    required this.sekarang,
    this.onTap,
    this.tampilkanTanggal = false,
    this.onAksi,
  });

  final Sirkel sirkel;
  final Sesi sesi;

  /// Waktu acuan untuk teks status dan tombol aksi (bisa diisi tetap saat test).
  final DateTime sekarang;
  final VoidCallback? onTap;

  /// true = waktu ditulis lengkap dengan tanggal, misalnya "Rabu, 4 Nov · 16.00–17.30".
  /// Di Sirkel Saya cukup jamnya, karena tanggal sudah ada di judul daftar.
  final bool tampilkanTanggal;

  /// Bila diisi, bagian bawah kartu menampilkan status ("Mulai 2 hari lagi") dan
  /// tombol aksi. Dipakai untuk sesi terdekat saja. Sesi offline tidak memakai
  /// callback ini: tombolnya "Lihat denah" dan langsung membuka denah (6-C6).
  final VoidCallback? onAksi;

  static const _ukuranSampul = 56.0;
  static const _ukuranAvatar = 20.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final online = sirkel.mode == ModeBelajar.online;

    // Format tanggal & jam dari waktu_data.dart, sama dengan layar lain.
    final rentang = formatRentangJam(sesi.waktu, sesi.waktuSelesai);
    final waktu = tampilkanTanggal
        ? SirkelSayaStrings.waktuSesi(formatTanggal(sesi.waktu), rentang)
        : rentang;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CoverImage(
                    path: sirkel.cover,
                    width: _ukuranSampul,
                    height: _ukuranSampul,
                    radius: AppSizes.s,
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sirkel.mataKuliah.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        Text(
                          sirkel.judul,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Row(
                          children: [
                            UserAvatar(
                              imagePath: sirkel.mentor.avatar,
                              nama: sirkel.mentor.nama,
                              size: _ukuranAvatar,
                            ),
                            const SizedBox(width: AppSizes.s),
                            Expanded(
                              child: Text(
                                sirkel.mentor.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.xs),
                        // P6: Wrap agar waktu dan lokasi turun ke baris kedua bila
                        // tidak muat dalam satu baris (layar sempit atau tanggal panjang).
                        Wrap(
                          spacing: AppSizes.sm,
                          runSpacing: AppSizes.xs,
                          children: [
                            _IkonTeks(ikon: Icons.schedule, teks: waktu),
                            _IkonTeks(
                              ikon: online ? Icons.videocam : Icons.place,
                              teks: sirkel.lokasi,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (onAksi != null) ...[
                const Divider(height: AppSizes.l),
                _BarisAksi(
                  sirkel: sirkel,
                  sesi: sesi,
                  sekarang: sekarang,
                  onAksi: onAksi!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikon kecil + teks satu baris (terpotong elipsis bila terlalu panjang).
class _IkonTeks extends StatelessWidget {
  const _IkonTeks({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: AppSizes.iconS, color: scheme.onSurfaceVariant),
        const SizedBox(width: AppSizes.xs),
        Flexible(
          child: Text(
            teks,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// Baris status + tombol untuk sesi terdekat, di dalam kartu yang sama.
class _BarisAksi extends StatelessWidget {
  const _BarisAksi({
    required this.sirkel,
    required this.sesi,
    required this.sekarang,
    required this.onAksi,
  });

  final Sirkel sirkel;
  final Sesi sesi;
  final DateTime sekarang;
  final VoidCallback onAksi;

  @override
  Widget build(BuildContext context) {
    final gaya = Theme.of(context).textTheme.labelLarge;

    return Row(
      children: [
        Expanded(
          // Dihitung dari selisih waktu sesi dan sekarang. "Sedang berlangsung"
          // memakai label status bersama (tertiary + ikon).
          child: Align(
            alignment: Alignment.centerLeft,
            child: sesiBerlangsung(sesi.waktu, sekarang)
                ? LabelStatus(JenisStatus.berlangsung, gaya: gaya)
                : Text(teksMulai(sesi.waktu, sekarang), style: gaya),
          ),
        ),
        const SizedBox(width: AppSizes.s),
        TombolAksiSesi(
          sirkel: sirkel,
          sesi: sesi,
          sekarang: sekarang,
          onBukaSesi: onAksi,
        ),
      ],
    );
  }
}

/// Tombol aksi sesi bersama SesiCard dan HariIniCard Beranda (6-C6):
/// - online & sudah waktunya (15 menit sebelum mulai s.d. selesai) → "Masuk
///   sesi"; online lainnya → "Detail sesi". Keduanya memanggil [onBukaSesi]
///   (membuka sheet sesi);
/// - offline → "Lihat denah" yang langsung membuka denah, sama dengan sheet
///   sesi dan Detail Sirkel.
class TombolAksiSesi extends StatelessWidget {
  const TombolAksiSesi({
    super.key,
    required this.sirkel,
    required this.sesi,
    required this.sekarang,
    required this.onBukaSesi,
    this.style,
  });

  final Sirkel sirkel;
  final Sesi sesi;

  /// Waktu acuan status tombol (bisa diisi tetap saat test).
  final DateTime sekarang;
  final VoidCallback onBukaSesi;

  /// Gaya tambahan, misalnya latar surface di atas kartu primary Beranda.
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final online = sirkel.mode == ModeBelajar.online;
    final (label, ikon) = !online
        ? (SirkelSayaStrings.lihatDenah, Icons.map_outlined)
        : bisaMasukSesi(sesi.waktu, sekarang)
        ? (SirkelSayaStrings.masukSesi, Icons.videocam)
        : (SirkelSayaStrings.detailSesi, Icons.info_outline);

    return FilledButton.tonalIcon(
      style: style,
      onPressed: online ? onBukaSesi : () => bukaDenah(context, sirkel),
      icon: Icon(ikon),
      // Umpan balik: label berganti halus (misalnya "Detail sesi" →
      // "Masuk sesi") saat status sesi berubah.
      label: AnimatedSwitcher(
        duration: AppMotion.durasi(context, AppMotion.sedang),
        child: Text(label, key: ValueKey(label)),
      ),
    );
  }
}
