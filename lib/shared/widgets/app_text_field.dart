import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';

/// Kolom isian outlined (Material 3) dengan label dan ikon di depan.
/// Jika [obscure] bernilai true, isi disembunyikan dan muncul tombol mata.
/// Dipakai di Masuk, Daftar, dan Buat Sirkel.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.obscure = false,
    this.validator,
    this.keyboardType,
    this.errorText,
    this.onChanged,
  });

  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final bool obscure;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;

  /// Pesan error dari luar validator (misalnya "Kata sandi salah" dari hasil
  /// masuk). Selama tidak null, kolom tampil error dan form tidak valid.
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _tersembunyi;

  @override
  void initState() {
    super.initState();
    _tersembunyi = widget.obscure;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      forceErrorText: widget.errorText,
      onChanged: widget.onChanged,
      obscureText: _tersembunyi,
      autocorrect: !widget.obscure,
      enableSuggestions: !widget.obscure,
      // Bentuk garis, warna, dan pesan error merah diambil dari inputDecorationTheme.
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: Icon(widget.icon),
        // Tombol mata hanya untuk kolom rahasia; setState menukar tampil/sembunyi.
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: _tersembunyi
                    ? AppStrings.tampilkanSandi
                    : AppStrings.sembunyikanSandi,
                icon: Icon(
                  _tersembunyi ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () => setState(() => _tersembunyi = !_tersembunyi),
              )
            : null,
      ),
    );
  }
}
