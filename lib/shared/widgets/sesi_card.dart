import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/models/sesi.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../features/sirkel/denah_screen.dart';
import '../../features/sirkel_saya/jadwal_util.dart';
import '../../features/sirkel_saya/sirkel_saya_strings.dart';
import 'avatar_stack.dart';
import 'kartu_kaca.dart';
import 'ketuk_mengecil.dart';
import 'label_status.dart';
import 'mode_badge.dart';

/// Kartu satu sesi: blok tanggal di kiri, lalu MATA KULIAH, judul, jam,
/// mode + lokasi, dan wajah mentor & anggota. Dipakai di Sirkel Saya dan
/// bagian "Jadwal terdekat" di Beranda.
///
/// 8-C3: blok tanggal besar (hari ini = kuning aksen logo), judul ExtraBold
/// maks 2 baris, ModeBadge berlokasi, AvatarStack, efek tekan. Dasar: show,
/// don't tell — tanggal terbaca sekilas tanpa membaca kalimat; Self-
/// Determination Theory (terhubung) — wajah mentor & teman tampil di kartu.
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

  /// Waktu acuan untuk teks status, tombol aksi, dan penanda "hari ini" di
  /// blok tanggal (bisa diisi tetap saat test).
  final DateTime sekarang;
  final VoidCallback? onTap;

  /// true = waktu ditulis lengkap dengan tanggal, misalnya "Rabu, 4 Nov · 16.00–17.30".
  /// Di Sirkel Saya cukup jamnya, karena tanggal sudah ada di judul daftar.
  final bool tampilkanTanggal;

  /// Bila diisi, bagian bawah kartu menampilkan status ("Mulai 2 hari lagi") dan
  /// tombol aksi. Dipakai untuk sesi terdekat saja. Sesi offline tidak memakai
  /// callback ini: tombolnya "Lihat denah" dan langsung membuka denah (6-C6).
  final VoidCallback? onAksi;

  /// Key blok tanggal (dipakai test).
  static const kunciBlokTanggal = ValueKey('blok-tanggal-sesi');

  static const _ukuranAvatar = 24.0;

  /// Wajah anggota yang ditampilkan di samping mentor; sisanya jadi "+N".
  static const _maksAnggota = 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // Format tanggal & jam dari waktu_data.dart, sama dengan layar lain.
    final rentang = formatRentangJam(sesi.waktu, sesi.waktuSelesai);
    final waktu = tampilkanTanggal
        ? SirkelSayaStrings.waktuSesi(formatTanggal(sesi.waktu), rentang)
        : rentang;
    final anggota = sirkel.anggota.take(_maksAnggota).toList();
    final wajah = [sirkel.mentor.avatar, for (final a in anggota) a.avatar];
    final sisaAnggota = sirkel.anggota.length - anggota.length;

    final isi = Padding(
      padding: const EdgeInsets.all(AppSizes.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BlokTanggal(
                key: kunciBlokTanggal,
                tanggal: sesi.waktu,
                hariIni: tanggalSama(sesi.waktu, sekarang),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Eyebrow mata kuliah (labelSmall kapital, primary).
                    // 9-C5 (V3): boleh dua baris agar tidak terpotong.
                    Text(
                      sirkel.mataKuliah.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(color: scheme.primary),
                    ),
                    const SizedBox(height: AppSizes.xs / 2),
                    Text(
                      sirkel.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSizes.xs),
                    _IkonTeks(ikon: Icons.schedule, teks: waktu),
                    const SizedBox(height: AppSizes.xs),
                    ModeBadge(mode: sirkel.mode, lokasi: sirkel.lokasi),
                    const SizedBox(height: AppSizes.s),
                    // Wajah mentor + anggota, nama mentor di sampingnya.
                    Row(
                      children: [
                        AvatarStack(
                          images: wajah,
                          // 9-C3: inisial untuk mentor/peserta tanpa foto.
                          nama: [
                            sirkel.mentor.nama,
                            for (final a in anggota) a.nama,
                          ],
                          size: _ukuranAvatar,
                          extra: sisaAnggota,
                          warnaLatar: scheme.surfaceContainerLow,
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
                  ],
                ),
              ),
            ],
          ),
          if (onAksi != null) ...[
            Divider(height: AppSizes.l, color: scheme.surfaceContainerHigh),
            _BarisAksi(
              sirkel: sirkel,
              sesi: sesi,
              sekarang: sekarang,
              onAksi: onAksi!,
            ),
          ],
        ],
      ),
    );

    // 9-E15: kaca isi dari CardTheme. Kartu ini tidak bersampul; blok tanggalnya
    // sudah berjarak 12 dari tepi.
    return KetukMengecil(
      enabled: onTap != null,
      child: KartuKaca(
        child: InkWell(onTap: onTap, child: isi),
      ),
    );
  }
}

/// 8-C3: blok tanggal SesiCard — angka hari besar + bulan kapital. Latar
/// primaryContainer; sesi hari ini memakai kuning aksen logo agar menonjol
/// (Dasar: Von Restorff).
class _BlokTanggal extends StatelessWidget {
  const _BlokTanggal({super.key, required this.tanggal, required this.hariIni});

  final DateTime tanggal;
  final bool hariIni;

  static const _lebar = 52.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    final latar = hariIni ? warna.aksen : scheme.primaryContainer;
    final teks = hariIni ? warna.onAksen : scheme.onPrimaryContainer;
    return Container(
      width: _lebar,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.s),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(AppSizes.radiusInput),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${tanggal.day}',
            maxLines: 1,
            style: text.headlineSmall?.copyWith(
              color: teks,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            namaBulanSingkat(tanggal).toUpperCase(),
            maxLines: 1,
            style: text.labelSmall?.copyWith(color: teks),
          ),
        ],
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
            child: sesiBerlangsung(sesi.waktu, sekarang, durasi: sesi.durasi)
                ? LabelStatus(JenisStatus.berlangsung, gaya: gaya)
                : Text(
                    teksMulai(sesi.waktu, sekarang, durasi: sesi.durasi),
                    style: gaya,
                  ),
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

  /// Pengganti gaya tonal bawaan, misalnya di atas kartu primary Beranda.
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final online = sirkel.mode == ModeBelajar.online;
    final (label, ikon) = !online
        ? (SirkelSayaStrings.lihatDenah, Icons.map_outlined)
        : bisaMasukSesi(sesi.waktu, sekarang, durasi: sesi.durasi)
        ? (SirkelSayaStrings.masukSesi, Icons.videocam)
        : (SirkelSayaStrings.detailSesi, Icons.info_outline);

    // 9-J15: tema FilledButton berlaku juga untuk varian tonal, jadi warna
    // tonalnya ditulis di sini.
    final scheme = Theme.of(context).colorScheme;
    return KetukMengecil(
      child: FilledButton.tonalIcon(
        style:
            style ??
            FilledButton.styleFrom(
              backgroundColor: context.kacaIsi.berwarna(
                scheme.secondaryContainer,
              ),
              foregroundColor: scheme.onSecondaryContainer,
            ),
        onPressed: online ? onBukaSesi : () => bukaDenah(context, sirkel),
        icon: Icon(ikon),
        // Umpan balik: label berganti halus (misalnya "Detail sesi" →
        // "Masuk sesi") saat status sesi berubah.
        label: AnimatedSwitcher(
          duration: AppMotion.durasi(context, AppMotion.sedang),
          child: Text(label, key: ValueKey(label)),
        ),
      ),
    );
  }
}
