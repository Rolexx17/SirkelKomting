import 'package:flutter/material.dart';

import '../../core/constants/app_sizes.dart';
import '../../data/models/sirkel.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/masuk_bertahap.dart';
import '../../shared/widgets/sheet_form.dart';
import '../../shared/widgets/user_avatar.dart';
import 'sirkel_strings.dart';

/// Membuka bottom sheet daftar lengkap anggota [sirkel]. Hanya peserta: mentor
/// tidak termasuk anggota maupun hitungan kuota (mentor tampil di kartu mentor
/// Detail Sirkel). Dipanggil dari tombol "Lihat" di Detail Sirkel.
Future<void> showAnggotaSheet(BuildContext context, Sirkel sirkel) {
  return showSheetIsi<void>(
    context,
    builder: (_) => _AnggotaSheet(sirkel: sirkel),
  );
}

class _AnggotaSheet extends StatelessWidget {
  const _AnggotaSheet({required this.sirkel});

  final Sirkel sirkel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.tepiPermukaan,
            ),
            child: Text(
              SirkelStrings.anggota(sirkel.anggota.length, sirkel.kuota),
              style: text.titleLarge,
            ),
          ),
          const SizedBox(height: AppSizes.s),
          // P6: Flexible + ListView(shrinkWrap) → sheet setinggi isinya, dan
          // bisa digulir bila anggota banyak atau layar landscape.
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: AppSizes.m),
              children: [
                if (sirkel.anggota.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(AppSizes.tepiPermukaan),
                    child: EmptyState(
                      ikon: Icons.group_add_outlined,
                      title: SirkelStrings.belumAdaAnggota,
                      message: SirkelStrings.belumAdaAnggotaPesan,
                    ),
                  )
                else
                  // 9-J7: wajah anggota masuk bertahap.
                  for (final (i, a) in sirkel.anggota.indexed)
                    ItemMasukBertahap(
                      indeks: i,
                      child: _BarisOrang(
                        avatar: a.avatar,
                        nama: a.nama,
                        keterangan: SirkelStrings.prodiAngkatan(
                          a.prodi,
                          a.angkatan,
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarisOrang extends StatelessWidget {
  const _BarisOrang({
    required this.avatar,
    required this.nama,
    required this.keterangan,
  });

  final String avatar;
  final String nama;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.tepiPermukaan,
      ),
      // Nama ikut dikirim: akun baru tanpa foto tampil sebagai inisial.
      leading: UserAvatar(
        imagePath: avatar,
        nama: nama,
        size: AppSizes.avatarM,
      ),
      // 8-J3: nama tebal (w700) di atas prodi · angkatan.
      title: Text(
        nama,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(keterangan),
    );
  }
}
