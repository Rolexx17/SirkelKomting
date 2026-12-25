import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/kartu_kaca.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/teks_galat.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../state/auth_provider.dart';
import '../../auth/auth_strings.dart';
import '../../auth/auth_validator.dart';
import '../profil_strings.dart';
import 'pilih_avatar_sheet.dart';
import 'ubah_sandi_sheet.dart';

/// Membuka form Ubah profil: nama & avatar (9-R24, sheetnya sendiri) bisa
/// diubah; email, NIM, prodi, dan angkatan hanya dibaca (dari akun kampus &
/// data akademik). Mengembalikan true bila disimpan.
Future<bool?> showUbahProfilSheet(BuildContext context) {
  // Aman keyboard: kolom nama tetap terlihat di atas keyboard (6-R2).
  return showSheetForm<bool>(context, builder: (_) => const _UbahProfilSheet());
}

class _UbahProfilSheet extends StatefulWidget {
  const _UbahProfilSheet();

  @override
  State<_UbahProfilSheet> createState() => _UbahProfilSheetState();
}

class _UbahProfilSheetState extends State<_UbahProfilSheet> {
  final _formKey = GlobalKey<FormState>();

  /// 9-R6 (V1): setelah percobaan pertama, galat hilang begitu diperbaiki.
  AutovalidateMode _modeValidasi = AutovalidateMode.disabled;
  late final TextEditingController _namaController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: context.read<AuthProvider>().pengguna?.nama ?? '',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _modeValidasi = AutovalidateMode.onUserInteraction);
      gulirKeGalatPertama(context);
      return;
    }

    context.read<AuthProvider>().ubahNama(_namaController.text.trim());
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final auth = context.watch<AuthProvider>();
    final pengguna = auth.pengguna;
    if (pengguna == null) return const SizedBox.shrink();
    final akademik = auth.akademik;

    return SheetFormBody(
      builder: (context, padat) => Form(
        key: _formKey,
        autovalidateMode: _modeValidasi,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ProfilStrings.ubahProfil, style: text.titleLarge),
            const SizedBox(height: AppSizes.l),
            AppTextField(
              label: AuthStrings.labelNama,
              icon: Icons.person_outline,
              controller: _namaController,
              keyboardType: TextInputType.name,
              validator: AuthValidator.nama,
            ),
            const SizedBox(height: AppSizes.m),
            // Data hanya-baca: ListTile biasa, bukan kolom isian.
            // 8-R3: dikumpulkan dalam satu kartu bergrup (sudut 24) agar
            // jelas terpisah dari kolom yang bisa diubah.
            KartuKaca(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.m),
                child: Column(
                  children: [
                    _BarisBaca(
                      ikon: Icons.mail_outline,
                      label: ProfilStrings.labelEmail,
                      nilai: pengguna.email,
                      keterangan: ProfilStrings.emailTerhubung,
                      terkunci: true,
                      ringkas: padat,
                    ),
                    _BarisBaca(
                      ikon: Icons.badge_outlined,
                      label: ProfilStrings.labelNim,
                      nilai: akademik.nim,
                      keterangan: ProfilStrings.dataAkademik,
                      ringkas: padat,
                    ),
                    _BarisBaca(
                      ikon: Icons.school_outlined,
                      label: ProfilStrings.labelProdi,
                      nilai: akademik.prodi,
                      keterangan: ProfilStrings.dataAkademik,
                      ringkas: padat,
                    ),
                    _BarisBaca(
                      ikon: Icons.event_outlined,
                      label: ProfilStrings.labelAngkatan,
                      nilai: '${akademik.angkatan}',
                      keterangan: ProfilStrings.dataAkademik,
                      ringkas: padat,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.s),
            // 9-R24: tersimpan dari sheetnya sendiri, tanpa menunggu "Simpan".
            KetukMengecil(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ExcludeSemantics(
                  child: UserAvatar(
                    imagePath: pengguna.avatar,
                    nama: pengguna.nama,
                    size: AppSizes.avatarS,
                  ),
                ),
                title: const Text(ProfilStrings.ubahAvatar),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ubahAvatar(context),
              ),
            ),
            KetukMengecil(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_outline),
                title: const Text(ProfilStrings.ubahSandi),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showUbahSandiSheet(context),
              ),
            ),
            const SizedBox(height: AppSizes.l),
            KetukMengecil(
              child: FilledButton(
                onPressed: _simpan,
                child: const Text(ProfilStrings.simpan),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris data yang tidak bisa diubah: label kecil, nilai, dan asal datanya.
class _BarisBaca extends StatelessWidget {
  const _BarisBaca({
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.keterangan,
    this.terkunci = false,
    this.ringkas = false,
  });

  final IconData ikon;
  final String label;
  final String nilai;
  final String keterangan;

  /// Email kampus memberi ikon gembok kecil: tidak bisa diganti.
  final bool terkunci;

  /// true saat sheet padat (landscape + keyboard): keterangan asal data disembunyikan.
  final bool ringkas;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(ikon, color: scheme.onSurfaceVariant),
      trailing: terkunci
          ? Icon(
              Icons.lock_outline,
              size: AppSizes.iconS,
              color: scheme.onSurfaceVariant,
            )
          : null,
      title: Text(
        label,
        style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            nilai.isEmpty ? ProfilStrings.tandaKosong : nilai,
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
          if (!ringkas)
            Text(
              keterangan,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
