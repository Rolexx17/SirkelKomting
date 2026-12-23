import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/models/materi.dart';
import '../../features/materi/materi_strings.dart';
import '../../features/materi/pembaca_materi_screen.dart';
import '../../features/materi/simpan_materi.dart';
import '../../state/materi_provider.dart';
import 'cover_image.dart';
import 'ikon_simpan.dart';
import 'kartu_kaca.dart';
import 'ketuk_mengecil.dart';
import 'label_status.dart';
import 'menu_konteks.dart';
import 'reaksi_gulir.dart';

/// Kartu satu materi untuk grid Ruang Materi dan Simpanan. Hierarki sama dengan
/// SirkelCard: sampul → MATA KULIAH → judul → waktu baca (atau jumlah halaman
/// bila sudah selesai).
/// Materi disediakan aplikasi, jadi tidak ada nama pengunggah.
///
/// 8-E2: sudut 24 dari tema, label "Selesai dibaca" berlatar aksenContainer,
/// dan bar progres tipis di tepi bawah sampul untuk materi yang pernah dibuka
/// tetapi belum selesai (tinggi kartu tetap).
class MateriCard extends StatelessWidget {
  const MateriCard({
    super.key,
    required this.materi,
    this.onTap,
    this.onBuka,
    this.heroTag,
    this.menuKonteks = false,
    this.parallax = false,
  });

  final Materi materi;
  final VoidCallback? onTap;

  /// 9-E8: seperti [onTap], tetapi menerima context kartu ini agar Detail
  /// materi membesar dari letak kartu (`bukaDetailMateri`). Diabaikan bila
  /// [onTap] terisi.
  final ValueChanged<BuildContext>? onBuka;

  /// Tag Hero sampul (lihat [tagSampul]); null = tanpa Hero.
  final Object? heroTag;

  /// 9-E7: true = tekan-lama membuka menu Buka, Lanjut baca (bila ada progres),
  /// dan Simpan/Hapus dari simpanan (Ruang materi, Simpanan). Hanya bila
  /// [onTap] atau [onBuka] terisi.
  final bool menuKonteks;

  /// 9-J9: true = sampul bergeser tipis saat daftar digulir ([ParallaxSampul]).
  final bool parallax;

  /// Tag Hero unik per konteks layar (Ruang Materi, Simpanan).
  static String tagSampul(String konteks, String materiId) =>
      'materi-$konteks-$materiId';

  /// 9-E8: gambar kartu ini saja (tanpa onTap, Hero, dan menu), dipakai menu
  /// konteks dan gerak zoom ke Detail materi.
  MateriCard get gambar => MateriCard(materi: materi, parallax: parallax);

  /// Tinggi bagian sampul termasuk jarak tepi atasnya ([SampulSisipan]).
  static const tinggiSampul = 92.0;

  /// Perkiraan tinggi bagian teks (padding + overline 2 baris + judul 3 baris +
  /// baris info). Dipakai grid untuk menghitung tinggi sel agar kartu tidak
  /// terpotong. 9-E5 (V3): 124 → 140, nama mata kuliah boleh dua baris.
  /// 9-E12: 140 → 162, judul boleh tiga baris (satu baris = 22).
  static const tinggiIsi = 162.0;

  /// 9-E4b (A1): tinggi kartu = sampul + bagian teks dikali skala teks
  /// pengguna. Satu sumber untuk semua wadah bertinggi tetap (sel grid Ruang
  /// materi & Simpanan, cuplikan Panduan) agar kartu tidak overflow saat
  /// ukuran huruf sistem diperbesar.
  static double tinggiKartu(BuildContext context) {
    final skalaTeks =
        MediaQuery.textScalerOf(context).scale(AppSizes.m) / AppSizes.m;
    return tinggiSampul + tinggiIsi * skalaTeks;
  }

  /// 8-E2: tinggi bar progres baca di dekat tepi bawah sampul (menumpuk di sampul,
  /// tidak menambah tinggi kartu).
  static const tinggiBarProgres = 4.0;

  /// Ruang penanda simpan di kanan atas: ikon 16 + padding 4 + 4, dan jarak 4
  /// di kedua sisinya.
  static const _lebarTanda = AppSizes.iconS + AppSizes.xs * 4;

  /// Opasitas latar pil di atas sampul.
  static const _opasitasLatar = 0.92;

  /// Sampul kartu; bila [heroTag] ada, sampul terbang ke pratinjau Detail Materi.
  Widget _sampul() {
    final gambar = CoverImage(
      path: materi.cover,
      width: double.infinity,
      height: tinggiSampul - AppSizes.sisipanSampul,
      radius: 0,
    );
    final tag = heroTag;
    final isi = parallax ? ParallaxSampul(child: gambar) : gambar;
    return tag == null ? isi : Hero(tag: tag, child: isi);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warna = context.warna;
    final selesai = context.select<MateriProvider, bool>(
      (p) => p.selesaiDibaca(materi.id),
    );
    // Materi pernah dibuka & belum selesai → rasio baca untuk bar progres.
    final rasioBaca = context.select<MateriProvider, double?>(
      (p) => p.pernahDibuka(materi.id) && !p.selesaiDibaca(materi.id)
          ? p.rasioBaca(materi.id)
          : null,
    );

    // Status dibaca dari MateriProvider, jadi selalu sama dengan Detail Materi.
    final disimpan = context.select<MateriProvider, bool>(
      (p) => p.disimpan(materi.id),
    );

    final dariKartu = onBuka;
    final ketuk =
        onTap ?? (dariKartu == null ? null : () => dariKartu(context));

    // P4: Card kaca isi, elevation 0, sudut 24 (dari cardTheme).
    // KetukMengecil (Listener) hanya menambah efek tekan.
    final kartu = KetukMengecil(
      enabled: ketuk != null,
      lepasSaatDitahan: menuKonteks,
      child: KartuKaca(
        child: InkWell(
          onTap: ketuk,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // P6: Stack menumpuk penanda "tersimpan" di pojok kanan atas sampul
              // dan label "Selesai dibaca" di pojok kiri atas.
              // 9-E15: sampul disisipkan 8 px di dalam kartu kaca.
              SampulSisipan(
                child: Stack(
                  children: [
                    _sampul(),
                    // 7.1b: label selesai di atas sampul (bukan di baris info),
                    // karena di grid 2 kolom 360 px baris info + label tidak muat
                    // tanpa memotong teks. Tinggi dan hierarki kartu tetap.
                    if (selesai)
                      Positioned(
                        top: AppSizes.xs,
                        left: AppSizes.xs,
                        // Selebar sampul (dikurangi penanda simpan): di kartu sempit
                        // atau huruf besar labelnya terlipat, bukan terpotong.
                        right: disimpan ? _lebarTanda : AppSizes.xs,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(
                              AppSizes.xs,
                              AppSizes.xs,
                              AppSizes.s,
                              AppSizes.xs,
                            ),
                            // 8-E2: pil kuning lembut (aksenContainer) agar capaian
                            // terlihat menonjol.
                            decoration: ShapeDecoration(
                              color: warna.aksenContainer,
                              shape: const StadiumBorder(),
                            ),
                            child: LabelStatus(
                              JenisStatus.selesaiBaca,
                              gaya: text.labelSmall,
                              warna: warna.onAksenContainer,
                            ),
                          ),
                        ),
                      ),
                    if (disimpan)
                      Positioned(
                        top: AppSizes.xs,
                        right: AppSizes.xs,
                        child: Tooltip(
                          message: MateriStrings.tersimpan,
                          // P5: gaya sama seperti ModeBadge (latar surface 92%, sudut 8).
                          child: Container(
                            padding: const EdgeInsets.all(AppSizes.xs),
                            decoration: BoxDecoration(
                              color: scheme.surface.withValues(
                                alpha: _opasitasLatar,
                              ),
                              shape: BoxShape.circle,
                            ),
                            // Pola ikon simpan yang sama dengan Detail Materi.
                            child: IkonSimpan(
                              disimpan: true,
                              ukuran: AppSizes.iconS,
                              warna: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    // Dasar: show, don't tell — progres baca digambar sebagai bar
                    // tipis (apa adanya: baru dibuka di bagian pertama = 0).
                    if (rasioBaca != null)
                      Positioned(
                        // 9-E15: menjorok agar ujungnya tidak terpotong sudut
                        // sampul.
                        left: AppSizes.sm,
                        right: AppSizes.sm,
                        bottom: AppSizes.xs,
                        child: LinearProgressIndicator(
                          value: rasioBaca,
                          minHeight: tinggiBarProgres,
                          borderRadius: BorderRadius.circular(
                            tinggiBarProgres / 2,
                          ),
                          color: scheme.primary,
                          backgroundColor: scheme.surface.withValues(
                            alpha: _opasitasLatar,
                          ),
                          semanticsLabel: MateriStrings.semantikProgresBaca(
                            (rasioBaca * 100).round(),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.m,
                  AppSizes.sm,
                  AppSizes.m,
                  AppSizes.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mata kuliah lebih penting daripada format, jadi tampil sebagai
                    // overline (gaya sama dengan SirkelCard). Maks dua baris
                    // agar tinggi kartu tetap sesuai tinggiIsi (9-E5, V3).
                    Text(
                      materi.mataKuliah.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(color: scheme.primary),
                    ),
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      materi.judul,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s),
                    Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: AppSizes.iconS,
                          color: scheme.onSurfaceVariant,
                        ),
                        // Jarak ikon–teks sama dengan SirkelCard & SesiCard.
                        const SizedBox(width: AppSizes.xs),
                        Expanded(
                          child: Text(
                            // Materi selesai: waktu baca tidak relevan lagi.
                            selesai
                                ? MateriStrings.infoKartuSelesai(materi.halaman)
                                : MateriStrings.infoKartu(materi.menitBaca),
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
        ),
      ),
    );
    if (!menuKonteks || ketuk == null) return kartu;
    // 9-E7: menu konteks yang sama dengan SirkelCard (9-J7).
    return MenuKonteks(
      aksi: [
        AksiKonteks(
          label: MateriStrings.buka,
          ikon: Icons.open_in_full,
          onPilih: ketuk,
        ),
        if (rasioBaca != null)
          AksiKonteks(
            label: MateriStrings.lanjutBacaMenu,
            ikon: Icons.menu_book_outlined,
            onPilih: () => bukaPembacaMateri(context, materi.id),
          ),
        AksiKonteks(
          label: disimpan
              ? MateriStrings.tooltipBatalSimpan
              : MateriStrings.tooltipSimpan,
          ikon: disimpan
              ? Icons.bookmark_remove_outlined
              : Icons.bookmark_border,
          onPilih: () => toggleSimpanMateri(context, materi.id),
        ),
      ],
      pratinjau: gambar,
      child: kartu,
    );
  }
}
