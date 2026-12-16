import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../data/dummy/dummy_data.dart';
import '../../../data/models/data_akademik.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../state/auth_provider.dart';
import '../profil_strings.dart';

/// Membuka sheet "Ajukan jadi mentor": daftar mata kuliah di transkrip beserta hasil
/// pemeriksaan syarat (nilai minimal A- dan minimal semester 3). Dipakai dari
/// Profil dan dari dialog "Khusus mentor" di Buat Sirkel.
/// Mengembalikan true bila pengajuan dikirim.
Future<bool?> showPengajuanMentorSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    builder: (_) => const _PengajuanMentorSheet(),
  );
}

class _PengajuanMentorSheet extends StatefulWidget {
  const _PengajuanMentorSheet();

  @override
  State<_PengajuanMentorSheet> createState() => _PengajuanMentorSheetState();
}

class _PengajuanMentorSheetState extends State<_PengajuanMentorSheet> {
  final Set<String> _dipilih = {};

  void _ajukan() {
    context.read<AuthProvider>().ajukanMentor(_dipilih.toList());
    // Messenger diambil sebelum sheet ditutup agar SnackBar tampil di layar asal.
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop(true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(ProfilStrings.pengajuanDikirim)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // Setiap mata kuliah di transkrip diperiksa dengan aturan yang sama di
    // DummyData, jadi alasan di layar selalu sama dengan keputusan pengajuan.
    // Yang lolos ditaruh di atas.
    final akademik = context.watch<AuthProvider>().akademik;
    final semua = {
      for (final mk in akademik.transkrip.keys)
        mk: DummyData.cekSyaratMentor(mk),
    };
    final syarat = {
      for (final e in semua.entries)
        if (e.value.lolos) e.key: e.value,
      for (final e in semua.entries)
        if (!e.value.lolos) e.key: e.value,
    };
    final adaYangLolos = syarat.values.any((s) => s.lolos);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        AppSizes.pagePadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ProfilStrings.ajukanJudul, style: text.titleLarge),
          const SizedBox(height: AppSizes.xs),
          Text(
            ProfilStrings.syaratMentor,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSizes.m),
          if (!adaYangLolos)
            EmptyState(
              title: ProfilStrings.belumMemenuhiJudul,
              message: _alasanUtama(akademik),
            )
          else ...[
            // P3/P4: CheckboxListTile; yang tidak lolos syarat dinonaktifkan
            // (onChanged null) dan alasannya tampil sebagai subtitle.
            for (final MapEntry(key: mk, value: s) in syarat.entries)
              // Umpan balik: baris yang dicentang diberi latar lembut yang
              // muncul (dan hilang) halus.
              AnimatedContainer(
                duration: AppMotion.durasi(context, AppMotion.sedang),
                curve: AppMotion.kurva,
                decoration: BoxDecoration(
                  color: _dipilih.contains(mk)
                      ? scheme.secondaryContainer
                      : scheme.secondaryContainer.withValues(alpha: 0),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                // Material transparan agar efek ketuk tetap terlihat di atas latar.
                child: Material(
                  type: MaterialType.transparency,
                  child: CheckboxListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.s,
                    ),
                    value: _dipilih.contains(mk),
                    title: Text(mk),
                    subtitle: Text(s.alasan),
                    onChanged: s.lolos
                        ? (pilih) => setState(() {
                            if (pilih ?? false) {
                              _dipilih.add(mk);
                            } else {
                              _dipilih.remove(mk);
                            }
                          })
                        : null,
                  ),
                ),
              ),
            const SizedBox(height: AppSizes.m),
            const _Manfaat(
              ikon: Icons.workspace_premium_outlined,
              teks: ProfilStrings.manfaatSertifikat,
            ),
            const _Manfaat(
              ikon: Icons.schedule,
              teks: ProfilStrings.manfaatJam,
            ),
            const _Manfaat(
              ikon: Icons.star_outline,
              teks: ProfilStrings.manfaatRating,
            ),
            const SizedBox(height: AppSizes.l),
            FilledButton(
              // Aktif bila minimal satu mata kuliah dipilih.
              onPressed: _dipilih.isEmpty ? null : _ajukan,
              // Umpan balik: label "Ajukan N mata kuliah" berganti (geser +
              // fade) setiap centang berubah.
              child: AnimatedSwitcher(
                duration: AppMotion.durasi(context, AppMotion.pendek),
                transitionBuilder: (child, animasi) => FadeTransition(
                  opacity: animasi,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(animasi),
                    child: child,
                  ),
                ),
                child: Text(
                  _dipilih.isEmpty
                      ? ProfilStrings.ajukan
                      : ProfilStrings.ajukanJumlah(_dipilih.length),
                  key: ValueKey(_dipilih.length),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Alasan utama bila tidak ada mata kuliah yang lolos: semester dulu, lalu nilai.
  String _alasanUtama(DataAkademik akademik) =>
      akademik.semester < DummyData.semesterMinimalMentor
      ? ProfilStrings.minimalSemester(DummyData.semesterMinimalMentor)
      : ProfilStrings.tanpaNilaiCukup;
}

/// Satu poin manfaat: ikon kecil + teks pendek.
class _Manfaat extends StatelessWidget {
  const _Manfaat({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
      child: Row(
        children: [
          Icon(ikon, size: AppSizes.l, color: scheme.primary),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Text(teks, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
