import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/ketuk_mengecil.dart';
import '../../../shared/widgets/sheet_form.dart';
import '../../../shared/widgets/teks_galat.dart';
import '../auth_strings.dart';
import '../auth_validator.dart';

/// Membuka bottom sheet "Atur ulang kata sandi". Mengembalikan email yang valid
/// bila tombol Kirim tautan ditekan, atau null bila sheet ditutup.
Future<String?> showLupaSandiSheet(
  BuildContext context, {
  String emailAwal = '',
}) {
  // showSheetForm: sheet aman keyboard (kolom email tetap terlihat di landscape).
  return showSheetForm<String>(
    context,
    builder: (_) => _LupaSandiSheet(emailAwal: emailAwal),
  );
}

class _LupaSandiSheet extends StatefulWidget {
  const _LupaSandiSheet({required this.emailAwal});

  final String emailAwal;

  @override
  State<_LupaSandiSheet> createState() => _LupaSandiSheetState();
}

class _LupaSandiSheetState extends State<_LupaSandiSheet> {
  final _formKey = GlobalKey<FormState>();

  /// 9-R6 (V1): setelah percobaan pertama, galat hilang begitu diperbaiki.
  AutovalidateMode _modeValidasi = AutovalidateMode.disabled;
  late final _emailController = TextEditingController(text: widget.emailAwal);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _kirim() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _modeValidasi = AutovalidateMode.onUserInteraction);
      gulirKeGalatPertama(context);
      return;
    }
    Navigator.of(context).pop(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SheetFormBody(
      builder: (context, padat) => Form(
        key: _formKey,
        autovalidateMode: _modeValidasi,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AuthStrings.lupaSandiJudul, style: text.titleLarge),
            // Saat padat (landscape + keyboard) kalimat penjelasan disembunyikan.
            // Slot tetap ada (SizedBox.shrink) agar urutan anak Column tidak
            // bergeser, sehingga state & fokus kolom isian tetap terjaga.
            padat
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: AppSizes.s),
                    child: Text(
                      AuthStrings.lupaSandiPesan,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
            SizedBox(height: padat ? AppSizes.m : AppSizes.l),
            AppTextField(
              label: AuthStrings.labelEmail,
              icon: Icons.mail_outline,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: AuthValidator.email,
            ),
            const SizedBox(height: AppSizes.l),
            KetukMengecil(
              child: FilledButton(
                onPressed: _kirim,
                child: const Text(AuthStrings.kirimTautan),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
