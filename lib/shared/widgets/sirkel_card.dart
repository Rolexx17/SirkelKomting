import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../features/sirkel/sirkel_strings.dart';
import '../../features/sirkel/sirkel_waktu.dart';
import '../../state/sirkel_provider.dart';
import 'avatar_stack.dart';
import 'cover_image.dart';
import 'ikon_simpan.dart';
import 'ketuk_mengecil.dart';
import 'label_status.dart';
import 'mode_badge.dart';
import 'ukuran_halus.dart';
import 'user_avatar.dart';

/// Kartu ringkasan satu sirkel. Dipakai di Beranda, Jelajah, Sirkel Saya, dan Simpanan.
///
/// 8-J2 (clean-playful): sampul berpil (kiri atas mode + lokasi singkat,
/// kanan atas status/sisa kursi kritis + penanda simpan), badan dengan eyebrow
/// mata kuliah, judul ExtraBold maks 2 baris, mentor, baris jadwal + wajah
/// anggota, lalu bar keterisian tipis.
class SirkelCard extends StatelessWidget {
  const SirkelCard({
    super.key,
    required this.sirkel,
    this.onTap,
    this.compact = false,
    this.heroTag,
    this.penandaSampul,
    this.labelJadwal,
    this.labelPeran,
    this.pudarIsi = false,
  });

  final Sirkel sirkel;
  final VoidCallback? onTap;

  /// true = sampul lebih pendek (96 px), dipakai di grid layar lebar.
  final bool compact;

  /// Tag Hero sampul (lihat [tagSampul]); null = tanpa Hero (misalnya pratinjau).
  final Object? heroTag;

  /// Teks di sampul netral bila `sirkel.cover` masih kosong (pratinjau Buat
  /// Sirkel sebelum sampul/mata kuliah dipilih).
  final String? penandaSampul;

  /// Pengganti teks tanggal & jam (pratinjau Buat Sirkel sebelum tanggal/jam
  /// dipilih); null = tanggal sesi sirkel, misalnya "Kam, 24 Des · 19.00".
  final String? labelJadwal;

  /// Label peran di samping ModeBadge, misalnya "Kamu mentor" (Sirkel Saya);
  /// null = tanpa label.
  final String? labelPeran;

  /// 9-E6: true = mata kuliah, judul, dan jadwal berganti dengan pudar silang
  /// (pratinjau Buat Sirkel, yang isinya berubah saat mengetik).
  /// Di daftar biasa false: isi kartu tidak berubah selagi tampil.
  final bool pudarIsi;

  /// Tag Hero unik per konteks layar, supaya sirkel yang sama di dua bagian
  /// (misalnya Beranda dan Jelajah dalam satu shell) tidak bentrok.
  static String tagSampul(String konteks, String sirkelId) =>
      'sampul-$konteks-$sirkelId';

  /// Banyak avatar anggota yang ditampilkan; sisanya ditulis "+N".
  static const _maksAvatar = 3;

  /// Sisa kursi yang dianggap kritis: pil merah di sampul + bar berwarna error.
  static const batasKursiKritis = 2;

  /// Tinggi bar keterisian.
  static const _tinggiBar = 6.0;

  /// Porsi lebar maksimum kelompok [anggota + sisa kursi] di baris jadwal, agar
  /// teks tanggal di kirinya tetap terbaca di kartu sempit (grid 3 kolom, 320 px).
  static const _porsiKanan = 0.6;

  /// Rasio keterisian 0–1 (anggota ÷ kuota) untuk bar tipis.
  static double rasioKeterisian(Sirkel sirkel) => sirkel.kuota <= 0
      ? 1
      : (sirkel.anggota.length / sirkel.kuota).clamp(0.0, 1.0);

  /// Sampul kartu. Umpan balik: cross-fade saat sampul diganti (pratinjau Buat
  /// Sirkel). Bila [SirkelCard.heroTag] ada, sampul terbang ke header Detail.
  Widget _sampul(BuildContext context) {
    final tinggi = compact ? AppSizes.coverCardCompact : AppSizes.coverCard;
    final gambar = AnimatedSwitcher(
      duration: AppMotion.durasi(context, AppMotion.sedang),
      child: sirkel.cover.isEmpty
          ? _SampulNetral(
              key: const ValueKey('sampul-netral'),
              tinggi: tinggi,
              teks: penandaSampul,
            )
          : CoverImage(
              key: ValueKey(sirkel.cover),
              path: sirkel.cover,
              width: double.infinity,
              height: tinggi,
              radius: 0,
            ),
    );
    final tag = heroTag;
    return tag == null ? gambar : Hero(tag: tag, child: gambar);
  }

  /// Teks kartu; berganti dengan pudar silang bila [pudarIsi]. Tinggi baris
  /// menyesuaikan halus saat judul bertambah satu baris.
  Widget _teksIsi(
    BuildContext context,
    String isi, {
    required int maksBaris,
    TextStyle? gaya,
  }) {
    final lama = AppMotion.durasi(context, AppMotion.pendek);
    final teks = Text(
      isi,
      key: pudarIsi ? ValueKey(isi) : null,
      maxLines: maksBaris,
      overflow: TextOverflow.ellipsis,
      style: gaya,
    );
    // Animasi mati: teks langsung berganti, tanpa pembungkus apa pun.
    if (!pudarIsi || lama == Duration.zero) return teks;
    return UkuranHalus(
      duration: AppMotion.pendek,
      alignment: Alignment.topLeft,
      child: AnimatedSwitcher(
        duration: lama,
        layoutBuilder: (sekarang, sebelumnya) => Stack(
          alignment: Alignment.topLeft,
          children: [...sebelumnya, ?sekarang],
        ),
        child: teks,
      ),
    );
  }

  /// Lebar baris pil di bawah nilai ini: lokasi di pil mode disembunyikan.
  static const _lebarTanpaLokasi = 240.0;

  /// Porsi lebar maksimum kelompok kanan (status + penanda simpan); sisanya
  /// untuk pil mode yang paling sedikit memuat ikon + elipsis.
  static const _porsiPilKanan = 0.7;

  /// Baris pil di atas sampul selebar [lebar]: kiri pil mode (+ lokasi bila
  /// muat) dan label peran, kanan [status] dan penanda simpan.
  Widget _barisPil(
    BuildContext context, {
    required double lebar,
    required Widget? status,
    required bool disimpan,
  }) {
    final tampilLokasi = lebar >= _lebarTanpaLokasi && sirkel.lokasi.isNotEmpty;
    return Row(
      children: [
        // Pil kiri mengambil sisa lebar (terpotong elipsis bila sempit).
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Umpan balik: badge berganti saat mode diganti (pratinjau
                // Buat Sirkel).
                Flexible(
                  child: AnimatedSwitcher(
                    duration: AppMotion.durasi(context, AppMotion.pendek),
                    child: ModeBadge(
                      key: ValueKey(sirkel.mode),
                      mode: sirkel.mode,
                      lokasi: tampilLokasi ? sirkel.lokasi : null,
                    ),
                  ),
                ),
                if (labelPeran case final peran?) ...[
                  const SizedBox(width: AppSizes.xs),
                  Flexible(child: _LabelPeran(teks: peran)),
                ],
              ],
            ),
          ),
        ),
        if (status != null || disimpan) ...[
          const SizedBox(width: AppSizes.xs),
          // Kelompok kanan dibatasi agar pil mode tetap punya ruang minimum;
          // teks status terpotong elipsis bila tetap tidak muat.
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: lebar * _porsiPilKanan),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (status != null) Flexible(child: status),
                // Status simpan dibaca dari SirkelProvider, jadi sama di
                // semua layar.
                if (disimpan) ...[
                  if (status != null) const SizedBox(width: AppSizes.xs),
                  const _TandaSimpan(),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tahap = labelJadwal == null
        ? tahapSesi(sirkel, DateTime.now())
        : TahapSesi.mendatang;
    final kritis = sirkel.sisaKursi <= batasKursiKritis;

    // Status di kanan atas sampul (LabelStatus bersama, 6-J5): Selesai,
    // Sedang berlangsung, Penuh, atau pil "Sisa N kursi" merah bila sisa ≤ 2.
    // Sisa kursi yang masih lega ditulis di baris jadwal (bukan di sampul),
    // jadi "Sisa N kursi" selalu tampil satu kali per kartu.
    // 9-J3: sirkel dibatalkan (mis. di Simpanan) berlabel Dibatalkan,
    // menggantikan label kursi/penuh/tahap.
    final Widget? statusSampul = sirkel.dibatalkan
        ? const _PilSampul(
            child: LabelStatus(JenisStatus.dibatalkan, maxBaris: 1),
          )
        : switch (tahap) {
            TahapSesi.selesai => const _PilSampul(
              child: LabelStatus(JenisStatus.selesai, maxBaris: 1),
            ),
            TahapSesi.berlangsung => const _PilSampul(
              child: LabelStatus(JenisStatus.berlangsung, maxBaris: 1),
            ),
            TahapSesi.mendatang when sirkel.penuh => const _PilSampul(
              child: LabelStatus(JenisStatus.penuh, maxBaris: 1),
            ),
            // Dasar: tanpa dark pattern — "Sisa N kursi" adalah data asli, hanya
            // ditonjolkan saat memang tinggal sedikit.
            TahapSesi.mendatang when kritis => _PilSampul(
              warna: scheme.errorContainer,
              child: Text(
                SirkelStrings.sisaKursi(sirkel.sisaKursi),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(
                  color: scheme.onErrorContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TahapSesi.mendatang => null,
          };
    final sisaDiBaris = statusSampul == null;
    final disimpan = context.select<SirkelProvider, bool>(
      (p) => p.disimpan(sirkel.id),
    );
    final fotoAnggota = sirkel.anggota
        .take(_maksAvatar)
        .map((a) => a.avatar)
        .toList();

    // InkWell di dalam Card: efek ripple tergambar di permukaan Card dan ikut
    // terpotong sudut 24 karena Card memakai clipBehavior antiAlias (tema).
    // KetukMengecil (Listener) hanya menambah efek tekan, tidak merebut onTap.
    return KetukMengecil(
      enabled: onTap != null,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // P6: Stack menumpuk pil mode/lokasi di kiri atas dan status +
              // penanda simpan di kanan atas sampul.
              Stack(
                children: [
                  _sampul(context),
                  Positioned(
                    left: AppSizes.sm,
                    top: AppSizes.sm,
                    right: AppSizes.sm,
                    // 8.2b: lebar pil dibaca agar baris tidak pernah
                    // overflow. Prioritas: status kanan (data asli) tetap
                    // terbaca; lokasi di pil mode disembunyikan lebih dulu
                    // saat sempit; semua teks pil satu baris + elipsis.
                    child: LayoutBuilder(
                      builder: (context, batas) => _barisPil(
                        context,
                        lebar: batas.maxWidth,
                        status: statusSampul,
                        disimpan: disimpan,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.m,
                  AppSizes.sm,
                  AppSizes.m,
                  AppSizes.m,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Eyebrow mata kuliah (labelSmall kapital, primary).
                    // 9-J5 (V3): dua baris bila tinggi kartu mengikuti isi;
                    // satu baris di grid ([compact]) yang tingginya tetap.
                    _teksIsi(
                      context,
                      sirkel.mataKuliah.toUpperCase(),
                      maksBaris: compact ? 1 : 2,
                      gaya: text.labelSmall?.copyWith(color: scheme.primary),
                    ),
                    const SizedBox(height: AppSizes.xs),
                    _teksIsi(
                      context,
                      sirkel.judul,
                      maksBaris: 2,
                      gaya: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSizes.s),
                    // Dasar: Self-Determination Theory (terhubung) — wajah
                    // mentor dan teman tampil di kartu.
                    Row(
                      children: [
                        UserAvatar(
                          imagePath: sirkel.mentor.avatar,
                          nama: sirkel.mentor.nama,
                          size: AppSizes.avatarS,
                        ),
                        const SizedBox(width: AppSizes.s),
                        // Hierarki baku: cukup avatar + nama mentor, tanpa
                        // kata "Mentor".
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
                    const SizedBox(height: AppSizes.s),
                    // P7: LayoutBuilder membaca lebar kartu. Kelompok anggota +
                    // sisa kursi dibatasi 60% lebar dan mengecil (FittedBox)
                    // bila kurang, sehingga baris ini tidak overflow.
                    LayoutBuilder(
                      builder: (context, constraints) => Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: AppSizes.iconS,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSizes.xs),
                          Expanded(
                            child: _teksIsi(
                              context,
                              labelJadwal ??
                                  formatTanggalJamSingkat(sirkel.waktuMulai),
                              maksBaris: 1,
                              gaya: text.labelMedium,
                            ),
                          ),
                          const SizedBox(width: AppSizes.s),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth * _porsiKanan,
                              minHeight: AppSizes.avatarS,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Maksimal 3 foto + "+N", jadi jumlah foto
                                  // tidak terbaca sebagai jumlah kursi.
                                  AvatarStack(
                                    images: fotoAnggota,
                                    // 9-C3: inisial untuk peserta tanpa foto.
                                    nama: [
                                      for (final a in sirkel.anggota.take(
                                        _maksAvatar,
                                      ))
                                        a.nama,
                                    ],
                                    size: AppSizes.avatarS,
                                    extra:
                                        sirkel.anggota.length -
                                        fotoAnggota.length,
                                  ),
                                  if (sisaDiBaris) ...[
                                    const SizedBox(width: AppSizes.s),
                                    Text(
                                      SirkelStrings.sisaKursi(sirkel.sisaKursi),
                                      style: text.labelMedium,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    // Dasar: show, don't tell — keterisian kursi digambar
                    // sebagai bar tipis (anggota ÷ kuota), merah bila kritis.
                    LinearProgressIndicator(
                      value: rasioKeterisian(sirkel),
                      minHeight: _tinggiBar,
                      borderRadius: BorderRadius.circular(_tinggiBar / 2),
                      color: kritis ? scheme.error : scheme.primary,
                      backgroundColor: scheme.surfaceContainerHighest,
                      semanticsLabel: SirkelStrings.semantikKeterisian(
                        sirkel.anggota.length,
                        sirkel.kuota,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sampul netral (belum ada gambar): latar surfaceContainerHighest + ikon
/// gambar + teks penanda, agar tidak terkesan sudah memilih mata kuliah tertentu.
class _SampulNetral extends StatelessWidget {
  const _SampulNetral({super.key, required this.tinggi, this.teks});

  final double tinggi;
  final String? teks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final penanda = teks;
    return Container(
      width: double.infinity,
      height: tinggi,
      color: scheme.surfaceContainerHighest,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            color: scheme.onSurfaceVariant,
          ),
          if (penanda != null) ...[
            const SizedBox(height: AppSizes.xs),
            Text(
              penanda,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pil kecil di atas sampul (latar surface 92% atau [warna]), bentuk sama
/// dengan ModeBadge.
class _PilSampul extends StatelessWidget {
  const _PilSampul({required this.child, this.warna});

  final Widget child;

  /// Latar pil; null = surface 92%.
  final Color? warna;

  static const _opasitasLatar = 0.92;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s,
        vertical: AppSizes.xs,
      ),
      decoration: ShapeDecoration(
        color: warna ?? scheme.surface.withValues(alpha: _opasitasLatar),
        shape: const StadiumBorder(),
      ),
      child: child,
    );
  }
}

/// Ikon bookmark kecil di sampul, bulat sewarna pil ModeBadge.
class _TandaSimpan extends StatelessWidget {
  const _TandaSimpan();

  static const _opasitasLatar = 0.92;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // P5: Container bulat agar serasi dengan pil di sampingnya.
    return Container(
      padding: const EdgeInsets.all(AppSizes.xs),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: _opasitasLatar),
        shape: BoxShape.circle,
      ),
      // Pola ikon simpan yang sama dengan Detail Sirkel/Materi.
      child: IkonSimpan(
        disimpan: true,
        ukuran: AppSizes.iconS,
        warna: scheme.primary,
        labelSemantik: SirkelStrings.tandaDisimpan,
      ),
    );
  }
}

/// Label peran kecil di atas sampul (pil primaryContainer).
class _LabelPeran extends StatelessWidget {
  const _LabelPeran({required this.teks});

  final String teks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s,
        vertical: AppSizes.xs,
      ),
      decoration: ShapeDecoration(
        color: scheme.primaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Text(
        teks,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: scheme.onPrimaryContainer),
      ),
    );
  }
}
