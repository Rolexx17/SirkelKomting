import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/sirkel.dart';
import '../../data/util/waktu_data.dart';
import '../../features/sirkel/ajak_teman.dart';
import '../../features/sirkel/simpan_sirkel.dart';
import '../../features/sirkel/sirkel_strings.dart';
import '../../features/sirkel/sirkel_waktu.dart';
import '../../state/sirkel_provider.dart';
import 'avatar_stack.dart';
import 'cover_image.dart';
import 'ikon_simpan.dart';
import 'kartu_kaca.dart';
import 'ketuk_mengecil.dart';
import 'label_status.dart';
import 'menu_konteks.dart';
import 'mode_badge.dart';
import 'reaksi_gulir.dart';
import 'ukuran_halus.dart';
import 'user_avatar.dart';

/// Kartu ringkasan satu sirkel. Dipakai di Beranda, Jelajah, Sirkel Saya, dan Simpanan.
///
/// 9-E15: kartu kaca isi (warna & tepi cahaya dari tema) dengan sampul yang
/// disisipkan di dalamnya ([SampulSisipan]).
///
/// 8-J2 (clean-playful): sampul berpil (kiri atas mode + lokasi singkat,
/// kanan atas status/sisa kursi kritis + penanda simpan), badan dengan eyebrow
/// mata kuliah, judul ExtraBold maks 2 baris, dan mentor.
/// 9-J7 (V3): jadwal punya baris sendiri sehingga jamnya tidak pernah
/// terpotong; di bawahnya wajah anggota, bar keterisian, dan sisa kursi dalam
/// satu baris. [menuKonteks] menambah menu tekan-lama ala iOS.
class SirkelCard extends StatelessWidget {
  const SirkelCard({
    super.key,
    required this.sirkel,
    this.onTap,
    this.onBuka,
    this.compact = false,
    this.penandaSampul,
    this.labelJadwal,
    this.labelPeran,
    this.pudarIsi = false,
    this.menuKonteks = false,
    this.parallax = false,
  });

  final Sirkel sirkel;
  final VoidCallback? onTap;

  /// 9-J8: seperti [onTap], tetapi menerima context kartu ini, sehingga
  /// halaman tujuan bisa membesar dari letak kartu (`bukaDetailSirkel`).
  /// Diabaikan bila [onTap] terisi.
  final ValueChanged<BuildContext>? onBuka;

  /// true = sampul lebih pendek (96 px), dipakai di grid layar lebar.
  final bool compact;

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

  /// 9-J7: true = tekan-lama membuka menu Buka, Simpan/Hapus dari simpanan,
  /// dan Ajak teman (Jelajah, Beranda, Simpanan). Hanya bila [onTap] atau
  /// [onBuka] terisi.
  final bool menuKonteks;

  /// 9-J9: true = sampul bergeser tipis di dalam bingkainya saat daftar
  /// digulir ([ParallaxSampul]); dipakai di dalam ReaksiGulir.
  final bool parallax;

  /// 9-J8: gambar kartu ini saja (tanpa onTap dan menu), dipakai menu
  /// konteks dan gerak zoom ke Detail sirkel.
  SirkelCard get gambar => SirkelCard(
    sirkel: sirkel,
    compact: compact,
    labelPeran: labelPeran,
    parallax: parallax,
  );

  /// Banyak avatar anggota yang ditampilkan; sisanya ditulis "+N".
  static const _maksAvatar = 3;

  /// Sisa kursi yang dianggap kritis: pil merah di sampul + bar berwarna error.
  static const batasKursiKritis = 2;

  /// Tinggi bar keterisian.
  static const _tinggiBar = 6.0;

  /// Porsi lebar maksimum teks sisa kursi di baris keterisian; teksnya
  /// mengecil bila lebih panjang, sehingga bar selalu punya ruang.
  static const _porsiSisa = 0.6;
  static const _lebarBarMinimum = 24.0;

  /// 9-J7: di bawah lebar isi ini (× skala teks) wajah anggota disembunyikan
  /// lebih dulu, agar bar dan sisa kursi tetap terbaca di kartu sempit.
  static const _lebarTanpaAvatar = 190.0;

  /// Rasio keterisian 0–1 (anggota ÷ kuota) untuk bar tipis.
  static double rasioKeterisian(Sirkel sirkel) => sirkel.kuota <= 0
      ? 1
      : (sirkel.anggota.length / sirkel.kuota).clamp(0.0, 1.0);

  /// Sampul kartu. Umpan balik: cross-fade saat sampul diganti (pratinjau Buat
  /// Sirkel).
  Widget _sampul(BuildContext context) {
    // 9-E15: jarak tepi atas diambil dari tinggi sampul, jadi tinggi kartu (dan
    // sel grid yang menghitungnya) tidak berubah.
    final tinggi =
        (compact ? AppSizes.coverCardCompact : AppSizes.coverCard) -
        AppSizes.sisipanSampul;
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
    return parallax ? ParallaxSampul(child: gambar) : gambar;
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

  /// 9-J7: baris jadwal selebar kartu. Boleh dua baris di kartu sangat sempit
  /// atau huruf besar, tidak pernah dipotong.
  Widget _barisJadwal(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            labelJadwal ?? formatTanggalJamSingkat(sirkel.waktuMulai),
            maksBaris: 2,
            gaya: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    );
  }

  /// 9-J7: wajah anggota (maks 3 + "+N"), bar keterisian, dan sisa kursi.
  /// Dasar: show, don't tell — siapa yang sudah ikut dan seberapa penuh
  /// sirkelnya terbaca dari satu baris gambar.
  Widget _barisKeterisian(
    BuildContext context, {
    required bool kritis,
    required bool tampilSisa,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final skala =
        MediaQuery.textScalerOf(context).scale(AppSizes.m) / AppSizes.m;
    final tampil = sirkel.anggota.take(_maksAvatar).toList();
    final sisaOrang = sirkel.anggota.length - tampil.length;
    final lebarAvatar = AvatarStack.lebarUntuk(
      tampil.length + (sisaOrang > 0 ? 1 : 0),
      size: AppSizes.avatarS,
    );
    // P7: LayoutBuilder membaca lebar kartu untuk memutuskan isi baris.
    return LayoutBuilder(
      builder: (context, batas) {
        final tampilAvatar =
            tampil.isNotEmpty && batas.maxWidth >= _lebarTanpaAvatar * skala;
        // 9-C10: deretan avatar lebih lebar, jadi teks sisa kursi menyisakan
        // ruang untuk bar.
        final lebarSisa = math.min(
          batas.maxWidth * _porsiSisa,
          batas.maxWidth -
              (tampilAvatar ? lebarAvatar + AppSizes.s : 0) -
              AppSizes.s -
              _lebarBarMinimum,
        );
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.avatarS),
          child: Row(
            children: [
              if (tampilAvatar) ...[
                AvatarStack(
                  images: [for (final a in tampil) a.avatar],
                  // 9-C3: inisial untuk peserta tanpa foto.
                  nama: [for (final a in tampil) a.nama],
                  size: AppSizes.avatarS,
                  extra: sisaOrang,
                ),
                const SizedBox(width: AppSizes.s),
              ],
              // Bar tipis anggota ÷ kuota, merah bila kritis.
              Expanded(
                child: LinearProgressIndicator(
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
              ),
              if (tampilSisa) ...[
                const SizedBox(width: AppSizes.s),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: math.max(0, lebarSisa)),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      SirkelStrings.sisaKursi(sirkel.sisaKursi),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// 9-J7: aksi menu konteks; sama dengan yang ada di Detail Sirkel.
  List<AksiKonteks> _aksiKonteks(
    BuildContext context, {
    required bool disimpan,
    required VoidCallback buka,
  }) => [
    AksiKonteks(
      label: SirkelStrings.buka,
      ikon: Icons.open_in_full,
      onPilih: buka,
    ),
    AksiKonteks(
      label: disimpan ? SirkelStrings.hapusSimpanan : SirkelStrings.simpan,
      ikon: disimpan ? Icons.bookmark_remove_outlined : Icons.bookmark_border,
      onPilih: () => toggleSimpanSirkel(context, sirkel.id),
    ),
    // Tautan hanya berguna untuk sirkel yang masih bisa diikuti.
    if (!sirkel.dibatalkan && !sirkel.sudahSelesai(DateTime.now()))
      AksiKonteks(
        label: SirkelStrings.ajakTeman,
        ikon: Icons.share_outlined,
        onPilih: () => salinTautanSirkel(context, sirkel.id),
      ),
  ];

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

    final dariKartu = onBuka;
    final ketuk =
        onTap ?? (dariKartu == null ? null : () => dariKartu(context));

    // InkWell di dalam Card: efek ripple tergambar di permukaan Card dan ikut
    // terpotong sudut 24 karena Card memakai clipBehavior antiAlias (tema).
    // KetukMengecil (Listener) hanya menambah efek tekan, tidak merebut onTap.
    final kartu = KetukMengecil(
      enabled: ketuk != null,
      lepasSaatDitahan: menuKonteks,
      child: KartuKaca(
        child: InkWell(
          onTap: ketuk,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // P6: Stack menumpuk pil mode/lokasi di kiri atas dan status +
              // penanda simpan di kanan atas sampul.
              // 9-E15: sampul disisipkan 8 px di dalam kartu kaca; sudutnya
              // sepusat dengan sudut kartu, dan pilnya sepusat dengan sampul.
              SampulSisipan(
                child: Stack(
                  children: [
                    _sampul(context),
                    Positioned(
                      left: AppSizes.xs,
                      top: AppSizes.xs,
                      right: AppSizes.xs,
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
                    _barisJadwal(context),
                    const SizedBox(height: AppSizes.sm),
                    _barisKeterisian(
                      context,
                      kritis: kritis,
                      tampilSisa: sisaDiBaris,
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
    return MenuKonteks(
      aksi: _aksiKonteks(context, disimpan: disimpan, buka: ketuk),
      pratinjau: gambar,
      child: kartu,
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
