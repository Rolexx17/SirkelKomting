import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/pulau_aksi.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/teks_galat.dart';
import '../../../state/auth_provider.dart';
import '../../auth/auth_strings.dart';
import '../../auth/auth_validator.dart';
import '../../auth/widgets/indikator_sandi.dart';
import '../profil_strings.dart';

/// Membuka form Ubah kata sandi: sandi lama, sandi baru (+ indikator kekuatan),
/// dan konfirmasi. Mengembalikan true bila sandi berhasil diganti.
Future<bool?> showUbahSandiSheet(BuildContext context) {
  // Aman keyboard: kolom yang difokuskan tetap terlihat di atas keyboard (6-R2).
  return showSheetForm<bool>(context, builder: (_) => const _UbahSandiSheet());
}

class _UbahSandiSheet extends StatefulWidget {
  const _UbahSandiSheet();

  @override
  State<_UbahSandiSheet> createState() => _UbahSandiSheetState();
}

class _UbahSandiSheetState extends State<_UbahSandiSheet> {
  final _formKey = GlobalKey<FormState>();

  /// 9-R6 (V1): setelah percobaan pertama, galat hilang begitu diperbaiki.
  AutovalidateMode _modeValidasi = AutovalidateMode.disabled;
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _konfirmasi = TextEditingController();

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _modeValidasi = AutovalidateMode.onUserInteraction);
      gulirKeGalatPertama(context);
      return;
    }
    // 9-R17: sejak ini sandi lama tidak cocok lagi. Tanpa ini, isi sheet yang
    // dibangun ulang saat keyboard menutup akan menampilkan "sandi lama salah".
    setState(() => _modeValidasi = AutovalidateMode.disabled);
    context.read<AuthProvider>().ubahKataSandi(
      lama: _lama.text,
      baru: _baru.text,
    );

    final pulau = PulauAksi.dari(context);
    Navigator.of(context).pop(true);
    pulau.tampilkan(ProfilStrings.sandiDiperbarui);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return SheetFormBody(
      builder: (context, padat) => Form(
        key: _formKey,
        autovalidateMode: _modeValidasi,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ProfilStrings.ubahSandi, style: text.titleLarge),
            const SizedBox(height: AppSizes.l),
            AppTextField(
              label: ProfilStrings.sandiLama,
              icon: Icons.lock_outline,
              controller: _lama,
              obscure: true,
              validator: (v) {
                if ((v ?? '').isEmpty) return AuthStrings.sandiWajib;
                return Provider.of<AuthProvider>(
                      context,
                      listen: false,
                    ).cocokKataSandi(v!)
                    ? null
                    : ProfilStrings.sandiLamaSalah;
              },
            ),
            const SizedBox(height: AppSizes.m),
            // Aturan sandi baru sama dengan Daftar, ditambah harus berbeda.
            AppTextField(
              label: ProfilStrings.sandiBaru,
              icon: Icons.lock_reset,
              controller: _baru,
              obscure: true,
              validator: (v) =>
                  AuthValidator.kataSandi(v) ??
                  (v == _lama.text ? ProfilStrings.sandiHarusBeda : null),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _baru,
              // Saat padat, kalimat saran sandi disembunyikan (bilah & label tetap).
              builder: (context, nilai, _) =>
                  IndikatorSandi(sandi: nilai.text, tampilkanSaran: !padat),
            ),
            const SizedBox(height: AppSizes.m),
            AppTextField(
              label: ProfilStrings.sandiKonfirmasi,
              icon: Icons.lock_outline,
              controller: _konfirmasi,
              obscure: true,
              validator: (v) =>
                  v == _baru.text ? null : ProfilStrings.sandiTidakSama,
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
