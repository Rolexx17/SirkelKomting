import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/bahan_isi.dart';
import '../../../core/theme/warna_sirkel.dart';
import '../../../data/models/sesi.dart';
import '../../../data/models/sirkel.dart';
import '../../../data/util/waktu_data.dart';
import '../../../shared/widgets/avatar_stack.dart';
import '../../../shared/widgets/cincin_progres.dart';
import '../../../shared/widgets/kartu_kaca.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/label_status.dart';
import '../../../shared/widgets/sesi_card.dart';
import '../../../state/auth_provider.dart';
import '../beranda_strings.dart';

/// Kartu sorotan sesi berikutnya (8-C2): latar `sorotan`, sudut 28. Baris atas
/// pil waktu kuning (label hari + jam) dan mode; lalu MATA KULIAH → judul →
/// `bareng Kak <mentor>`; cincin hitung mundur di kanan; baris bawah wajah
/// anggota + "Kamu + N teman" dan tombol aksi sesi.
class HariIniCard extends StatelessWidget {
  const HariIniCard({
    super.key,
    required this.sirkel,
    required this.sesi,
    required this.label,
    required this.sekarang,
    required this.onBukaSesi,
    this.onBuka,
  });

  final Sirkel sirkel;

  /// Sesi yang ditampilkan; jamnya diambil dari [Sesi.waktu].
  final Sesi sesi;

  /// Label hari, dihitung Beranda lewat `BerandaScreen.labelSesi`.
  final String label;

  /// Waktu acuan tombol aksi & cincin hitung mundur (bisa diisi tetap saat test).
  final DateTime sekarang;

  /// Dipanggil tombol sesi online ("Masuk sesi"/"Detail sesi"): membuka sheet
  /// sesi. Sesi offline memakai "Lihat denah" yang langsung membuka denah.
  final VoidCallback onBukaSesi;

  /// 9-C25: kartu diketuk di luar tombolnya; menerima context kartu ini agar
  /// Detail sirkel bisa membesar dari letaknya. null = gambar saja.
  ///
  /// Dasar: hukum Fitts & konsistensi (Nielsen 4) — kartu sirkel lain membuka
  /// Detail di mana pun diketuk, jadi kartu terbesar di Beranda juga.
  final ValueChanged<BuildContext>? onBuka;

  /// 9-C25: gambar kartu ini saja, untuk gerak zoom ke Detail sirkel.
  HariIniCard get gambar => HariIniCard(
    sirkel: sirkel,
    sesi: sesi,
    label: label,
    sekarang: sekarang,
    onBukaSesi: () {},
  );

  /// Diameter cincin hitung mundur.
  static const ukuranCincin = 76.0;
  static const _tebalCincin = 6.0;
  static const _ukuranAvatar = 28.0;
  static const _maksAvatar = 3;

  /// Rentang hari hitung mundur: 7 hari lagi = cincin hampir kosong.
  static const _rentangHari = 7;

  /// Cincin tidak pernah benar-benar kosong agar tetap terbaca sebagai cincin.
  static const _nilaiMinimum = 0.1;

  /// Opasitas teks sekunder & lingkaran latar cincin di atas sorotan. 9-E15:
  /// 0,85 → 0,92, karena latarnya kini sedikit tembus pandang (tetap ≥ 4,5:1).
  static const _opasitasLembut = 0.92;
  static const _opasitasLatarCincin = 0.24;

  /// Nilai cincin hitung mundur: 1 − selisihHari ÷ 7, dijepit 0,1–1.
  ///
  /// Dasar: goal-gradient — makin dekat sesi, cincin makin penuh, sehingga
  /// kedekatan tujuan terasa tanpa perlu membaca tanggal.
  static double nilaiHitungMundur(DateTime waktuSesi, DateTime sekarang) {
    final selisih = jumlahHariMenuju(waktuSesi, sekarang);
    return (1 - selisih / _rentangHari).clamp(_nilaiMinimum, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final bahan = context.kacaIsi;
    final text = Theme.of(context).textTheme;
    final teks = warna.onSorotan;
    final teksLembut = teks.withValues(alpha: _opasitasLembut);
    final buka = onBuka;
    final ketuk = buka == null ? null : () => buka(context);

    final online = sirkel.mode == ModeBelajar.online;
    final mode = online ? BerandaStrings.online : BerandaStrings.offline;
    final tampil = sirkel.anggota.take(_maksAvatar).toList();
    final avatar = [for (final a in tampil) a.avatar];
    // Anggota yang tidak tampil fotonya ditulis sebagai "+N".
    final sisaAnggota = sirkel.anggota.length - avatar.length;
    // Pengguna anggota sirkel → "Kamu + N teman"; mentor sirkelnya sendiri →
    // "N anggota".
    final idPengguna = context.select<AuthProvider, String?>(
      (a) => a.pengguna?.id,
    );
    final kamuAnggota = sirkel.anggota.any((a) => a.id == idPengguna);
    final teksAnggota = kamuAnggota
        ? BerandaStrings.kamuDanTeman(sirkel.anggota.length - 1)
        : BerandaStrings.jumlahAnggota(sirkel.anggota.length);

    // Baris atas: pil waktu (kuning logo, onAksen) + mode berikon.
    final barisAtas = Wrap(
      spacing: AppSizes.s,
      runSpacing: AppSizes.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm,
            vertical: AppSizes.xs,
          ),
          decoration: ShapeDecoration(
            color: warna.aksen,
            shape: const StadiumBorder(),
          ),
          child: Text(
            BerandaStrings.labelWaktu(label, formatJamMenit(sesi.waktu)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium?.copyWith(
              color: warna.onAksen,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              online ? Icons.videocam : Icons.place,
              size: AppSizes.iconS,
              color: teks,
            ),
            const SizedBox(width: AppSizes.xs),
            Text(mode, style: text.labelMedium?.copyWith(color: teks)),
          ],
        ),
      ],
    );

    final isi = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  barisAtas,
                  const SizedBox(height: AppSizes.sm),
                  // Eyebrow mata kuliah (labelSmall kapital); boleh dua
                  // baris agar tidak terpotong (9-C5, V3).
                  Text(
                    sirkel.mataKuliah.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(color: teksLembut),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    sirkel.judul,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge?.copyWith(
                      color: teks,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    BerandaStrings.barengMentor(sirkel.mentor.nama),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: teksLembut),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            // 9-R14: tanpa GerakDiam napas lagi. Beranda paling banyak dua
            // gerak diam; latar halamannya sendiri diam (9-J15).
            _CincinHitungMundur(sesi: sesi, sekarang: sekarang),
          ],
        ),
        const SizedBox(height: AppSizes.m),
        Row(
          children: [
            // Tombol diukur lebih dulu; avatar + teks mengecil bila ruang
            // sempit (layar 320 px).
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Dasar: Self-Determination Theory (terhubung) — wajah
                      // teman satu sirkel tampil di kartu.
                      AvatarStack(
                        images: avatar,
                        // 9-C3: inisial untuk peserta tanpa foto.
                        nama: [for (final a in tampil) a.nama],
                        size: _ukuranAvatar,
                        extra: sisaAnggota,
                        warnaLatar: warna.sorotan,
                      ),
                      const SizedBox(width: AppSizes.s),
                      Text(
                        teksAnggota,
                        maxLines: 1,
                        style: text.labelMedium?.copyWith(color: teks),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            // 6-C6: aksi sesi sama dengan SesiCard (TombolAksiSesi); di atas
            // kartu sorotan warnanya dibalik agar kontras.
            TombolAksiSesi(
              sirkel: sirkel,
              sesi: sesi,
              sekarang: sekarang,
              onBukaSesi: onBukaSesi,
              style: FilledButton.styleFrom(
                backgroundColor: warna.onSorotan,
                foregroundColor: warna.sorotan,
              ),
            ),
          ],
        ),
      ],
    );

    // P5: Container berhias (WadahKaca berwarna sorotan, sudut 28) menjadi
    // latar kartu (9-E15).
    // 9-C25: InkWell di dalam Material transparan, agar riaknya di atas
    // hiasannya dan terpotong sudut kartunya. Tombol di dalamnya menang atas
    // InkWell ini dan menjadi sasaran tersendiri bagi pembaca layar.
    return KetukMengecil(
      enabled: ketuk != null,
      child: WadahKaca(
        ragam: RagamKaca.utama,
        warna: bahan.pekat(warna.sorotan),
        bentuk: bahan.bentukUtama(AppSizes.radiusSorotan),
        child: Semantics(
          container: true,
          button: ketuk != null,
          onTapHint: ketuk == null ? null : BerandaStrings.membukaDetailSirkel,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: ketuk,
              customBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSorotan),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.l),
                child: isi,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cincin hitung mundur di kanan kartu sorotan: angka hari + "hari lagi";
/// hari ini → jam mulai + "hari ini"; sedang berlangsung → label status.
class _CincinHitungMundur extends StatelessWidget {
  const _CincinHitungMundur({required this.sesi, required this.sekarang});

  final Sesi sesi;
  final DateTime sekarang;

  /// Lebar label "Sedang berlangsung" sebelum dikecilkan agar muat di cincin.
  static const _lebarLabel = 72.0;

  @override
  Widget build(BuildContext context) {
    final warna = context.warna;
    final text = Theme.of(context).textTheme;
    final teks = warna.onSorotan;
    final berlangsung =
        !sekarang.isBefore(sesi.waktu) && sekarang.isBefore(sesi.waktuSelesai);
    final hari = jumlahHariMenuju(sesi.waktu, sekarang);
    final jam = formatJamMenit(sesi.waktu);

    final Widget isi;
    final String semantik;
    if (berlangsung) {
      // Lebar dibatasi agar label terlipat dua baris sebelum dikecilkan
      // FittedBox (tetap terbaca di dalam cincin).
      isi = SizedBox(
        width: _lebarLabel,
        child: LabelStatus(
          JenisStatus.berlangsung,
          warna: teks,
          gaya: text.labelSmall,
        ),
      );
      semantik = LabelStatus.teksBawaan(JenisStatus.berlangsung);
    } else if (hari <= 0) {
      isi = _DuaBaris(
        atas: jam,
        bawah: BerandaStrings.hariIniKecil,
        warna: teks,
      );
      semantik = BerandaStrings.semantikHariIni(jam);
    } else {
      isi = _DuaBaris(
        atas: '$hari',
        bawah: BerandaStrings.hariLagi,
        warna: teks,
      );
      semantik = BerandaStrings.semantikHariLagi(hari);
    }

    return CincinProgres(
      nilai: berlangsung
          ? 1
          : HariIniCard.nilaiHitungMundur(sesi.waktu, sekarang),
      ukuran: HariIniCard.ukuranCincin,
      tebal: HariIniCard._tebalCincin,
      warna: warna.aksen,
      warnaLatar: teks.withValues(alpha: HariIniCard._opasitasLatarCincin),
      semanticsLabel: semantik,
      // 9-E12: CincinProgres menjaga jarak & ukuran isinya.
      child: isi,
    );
  }
}

/// Angka besar + keterangan kecil di tengah cincin.
class _DuaBaris extends StatelessWidget {
  const _DuaBaris({
    required this.atas,
    required this.bawah,
    required this.warna,
  });

  final String atas;
  final String bawah;
  final Color warna;

  /// Jarak baris angka dirapatkan agar muat di dalam cincin.
  static const _tinggiBaris = 1.1;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          atas,
          style: text.titleLarge?.copyWith(
            color: warna,
            fontWeight: FontWeight.w800,
            height: _tinggiBaris,
          ),
        ),
        Text(bawah, style: text.labelSmall?.copyWith(color: warna)),
      ],
    );
  }
}
