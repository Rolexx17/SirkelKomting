import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../data/models/sesi.dart';
import '../../../data/models/sirkel.dart';
import '../../../data/util/waktu_data.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/widgets/cover_image.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/label_status.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../sirkel/ajak_teman.dart';
import '../../sirkel/denah_screen.dart';
import '../jadwal_util.dart';
import '../sirkel_saya_strings.dart';

/// Halaman lanjutan yang dipilih dari sheet sesi.
enum _Lanjut { detail, denah }

/// Membuka bottom sheet detail satu sesi (dipakai Beranda, Sirkel Saya, dan
/// Detail Sirkel). Future selesai setelah sheet ditutup, atau setelah Detail
/// Sirkel / Denah yang dibuka dari sheet ditutup, sehingga pemanggil bisa
/// langsung membangun ulang datanya.
///
/// 9-J2: [tampilkanLihatDetail] false saat dibuka dari Detail Sirkel, agar
/// tombol "Lihat detail sirkel" tidak menumpuk Detail yang sama dua kali.
Future<void> showSesiSheet(
  BuildContext context, {
  required Sirkel sirkel,
  required Sesi sesi,
  bool tampilkanLihatDetail = true,
}) async {
  // 7-C5: showSheetPilihan = isScrollControlled + useSafeArea + drag handle +
  // lebar maks; seluruh isi sheet berada di area gulir (aman di HP landscape
  // 915×412 dengan status bar & nav bar).
  final lanjut = await showSheetPilihan<_Lanjut>(
    context,
    builder: (_) => _SesiSheet(
      sirkel: sirkel,
      sesi: sesi,
      tampilkanLihatDetail: tampilkanLihatDetail,
    ),
  );
  if (!context.mounted) return;
  // Halaman lanjutan dibuka dari context pemanggil setelah sheet tertutup.
  switch (lanjut) {
    case _Lanjut.detail:
      await Navigator.of(context)
          .pushNamed(AppRoutes.detailSirkel, arguments: sirkel.id);
    case _Lanjut.denah:
      // 6-C4: sesi offline → layar denah dengan ruang tujuan (6-J4).
      await bukaDenah(context, sirkel);
    case null:
      break;
  }
}

class _SesiSheet extends StatefulWidget {
  const _SesiSheet({
    required this.sirkel,
    required this.sesi,
    required this.tampilkanLihatDetail,
  });

  final Sirkel sirkel;
  final Sesi sesi;

  /// false = tanpa tombol "Lihat detail sirkel" (dibuka dari Detail Sirkel).
  final bool tampilkanLihatDetail;

  @override
  State<_SesiSheet> createState() => _SesiSheetState();
}

class _SesiSheetState extends State<_SesiSheet> {
  bool _disalin = false;

  static const _ukuranSampul = 56.0;
  static const _ukuranAvatar = AppSizes.avatarS;

  /// Indentasi tombol "Salin tautan" agar sejajar dengan teks InfoRow
  /// (8-J3: lingkaran ikon 36 + jarak 16).
  static const _indentInfo = InfoRow.indentTeks;

  Future<void> _salin(String tautan) async {
    // 9-J4: lewat helper bersama (Clipboard hanya di ajak_teman.dart).
    await salinKeClipboard(tautan);
    if (!mounted) return;
    // Umpan balik di tombol itu sendiri: SnackBar akan tertutup sheet ini.
    setState(() => _disalin = true);
  }

  /// Online: simulasi membuka rapat. Offline: tutup sheet lalu buka denah.
  void _masuk({required bool online}) {
    if (!online) {
      Navigator.of(context).pop(_Lanjut.denah);
      return;
    }
    final lokasi = widget.sirkel.lokasi;
    // Messenger diambil sebelum sheet ditutup agar SnackBar tampil di layar asal.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(SirkelSayaStrings.membuka(lokasi))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final sirkel = widget.sirkel;
    final mulai = widget.sesi.waktu;
    final durasi = widget.sesi.durasi;
    final sekarang = DateTime.now();

    final online = sirkel.mode == ModeBelajar.online;
    final tautan = SirkelSayaStrings.tautanOnline(sirkel.id);
    // Online: Masuk sesi hanya aktif dari 15 menit sebelum mulai sampai selesai.
    // Offline: lokasi boleh dilihat kapan saja, jadi tombolnya selalu aktif.
    final bisaMasuk = bisaMasukSesi(mulai, sekarang, durasi: durasi);
    final tombolAktif = !online || bisaMasuk;

    // Gulir & SafeArea bawah disediakan showSheetPilihan.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.tepiPermukaan,
        0,
        AppSizes.tepiPermukaan,
        AppSizes.tepiPermukaan,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CoverImage(
                path: sirkel.cover,
                width: _ukuranSampul,
                height: _ukuranSampul,
                radius: AppSizes.radiusInput,
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 8-C3: eyebrow labelSmall kapital + judul ExtraBold.
                    Text(
                      sirkel.mataKuliah.toUpperCase(),
                      style: text.labelSmall?.copyWith(color: scheme.primary),
                    ),
                    Text(
                      sirkel.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSizes.xs),
                    // Hierarki baku: mata kuliah → judul → mentor (tanpa kata "Mentor").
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
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.l),
          InfoRow(
            icon: Icons.schedule,
            label: SirkelSayaStrings.waktu,
            // Format sama dengan jadwal Detail Sirkel (waktu_data.dart).
            value: SirkelSayaStrings.waktuSesi(
              formatTanggalPanjang(mulai),
              formatRentangJam(mulai, widget.sesi.waktuSelesai),
            ),
            subtitle: teksMulai(mulai, sekarang, durasi: durasi),
            // "Sedang berlangsung" berwarna label status bersama (tertiary).
            warnaSubtitle: sesiBerlangsung(mulai, sekarang, durasi: durasi)
                ? gayaStatus(scheme, JenisStatus.berlangsung).warna
                : null,
          ),
          const SizedBox(height: AppSizes.m),
          InfoRow(
            icon: online ? Icons.videocam : Icons.place,
            label: SirkelSayaStrings.lokasi,
            value: sirkel.lokasi,
            subtitle: online ? tautan : null,
          ),
          if (online)
            Padding(
              padding: const EdgeInsets.only(left: _indentInfo),
              child: Align(
                alignment: Alignment.centerLeft,
                child: KetukMengecil(
                  child: TextButton.icon(
                    onPressed: () => _salin(tautan),
                    icon: Icon(_disalin ? Icons.check : Icons.copy),
                    label: Text(
                      _disalin
                          ? SirkelSayaStrings.tautanDisalin
                          : SirkelSayaStrings.salinTautan,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSizes.xl),
          // Online → "Masuk sesi" (rapat); offline → "Lihat denah" (6-J4).
          KetukMengecil(
            child: FilledButton.icon(
              onPressed: tombolAktif ? () => _masuk(online: online) : null,
              icon: Icon(online ? Icons.videocam : Icons.map_outlined),
              label: Text(
                online
                    ? SirkelSayaStrings.masukSesi
                    : SirkelSayaStrings.lihatDenah,
              ),
            ),
          ),
          if (!tombolAktif)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.xs),
              child: Text(
                SirkelSayaStrings.bantuanMasuk(batasMasukAwal.inMinutes),
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          if (widget.tampilkanLihatDetail) ...[
            const SizedBox(height: AppSizes.s),
            KetukMengecil(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(_Lanjut.detail),
                child: const Text(SirkelSayaStrings.lihatDetailSirkel),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
