import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../data/dummy/dummy_data.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/auth_strings.dart';
import '../../auth/auth_validator.dart';
import '../profil_strings.dart';

/// Membuka form Ubah profil (nama). Prodi dan angkatan berasal dari data akademik
/// sehingga tidak bisa diubah di sini. Mengembalikan true bila disimpan.
Future<bool?> showUbahProfilSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    // isScrollControlled: sheet bisa naik di atas keyboard.
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: AppSizes.sheetMaxWidth),
    builder: (_) => const _UbahProfilSheet(),
  );
}

class _UbahProfilSheet extends StatefulWidget {
  const _UbahProfilSheet();

  @override
  State<_UbahProfilSheet> createState() => _UbahProfilSheetState();
}

class _UbahProfilSheetState extends State<_UbahProfilSheet> {
  final _formKey = GlobalKey<FormState>();
  final _namaController =
      TextEditingController(text: DummyData.penggunaAktif.nama);

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    DummyData.ubahProfil(nama: _namaController.text.trim());
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        AppSizes.pagePadding + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ProfilStrings.ubahProfil, style: text.titleLarge),
            const SizedBox(height: AppSizes.l),
            AppTextField(
              label: AuthStrings.labelNama,
              icon: Icons.person,
              controller: _namaController,
              keyboardType: TextInputType.name,
              validator: AuthValidator.nama,
            ),
            const SizedBox(height: AppSizes.l),
            FilledButton(
              onPressed: _simpan,
              child: const Text(ProfilStrings.simpan),
            ),
          ],
        ),
      ),
    );
  }
}
