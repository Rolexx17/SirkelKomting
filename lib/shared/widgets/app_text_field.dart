import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';

/// Kolom isian outlined (Material 3) dengan label dan ikon di depan.
/// Jika [obscure] bernilai true, isi disembunyikan dan muncul tombol mata.
/// Dipakai di Masuk, Daftar, Buat Sirkel, sheet akun, dan pengajuan mentor.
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
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.inputFormatters,
    this.helperText,
    this.hintText,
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

  /// Batas jumlah karakter; penghitung "n/maks" tampil di bawah kolom.
  final int? maxLength;

  /// Untuk kolom beberapa baris (misalnya alasan); kolom sandi selalu 1 baris.
  final int? minLines;
  final int? maxLines;

  /// Penyaring ketikan, misalnya hanya angka untuk NIM.
  final List<TextInputFormatter>? inputFormatters;

  /// Keterangan kecil di bawah kolom (tertimpa pesan error bila ada).
  final String? helperText;

  /// Contoh isian; tampil saat kolom difokuskan dan masih kosong.
  final String? hintText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _tersembunyi;

  /// Lebar ruang ikon awalan (sama dengan ruang prefixIcon bawaan Material).
  static const _lebarIkon = 48.0;

  /// Padding atas isi kolom (contentPadding tema) dan tinggi satu baris
  /// bodyLarge (24), untuk menyejajarkan ikon dengan baris pertama.
  static const _paddingAtas = AppSizes.m;
  static const _tinggiBaris = 24.0;

  @override
  void initState() {
    super.initState();
    _tersembunyi = widget.obscure;
  }

  @override
  Widget build(BuildContext context) {
    final multiBaris = !widget.obscure && widget.maxLines != 1;

    final kolom = TextFormField(
      controller: widget.controller,
      keyboardType:
          widget.keyboardType ?? (multiBaris ? TextInputType.multiline : null),
      validator: widget.validator,
      forceErrorText: widget.errorText,
      onChanged: widget.onChanged,
      obscureText: _tersembunyi,
      autocorrect: !widget.obscure,
      enableSuggestions: !widget.obscure,
      maxLength: widget.maxLength,
      minLines: widget.obscure ? null : widget.minLines,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      inputFormatters: widget.inputFormatters,
      // Bentuk garis, warna, dan pesan error merah diambil dari inputDecorationTheme.
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        hintText: widget.hintText,
        // Kolom beberapa baris: label sejajar baris pertama, bukan di tengah.
        alignLabelWithHint: multiBaris,
        // 9.5: Material selalu menengahkan prefixIcon secara vertikal, jadi
        // kolom beberapa baris hanya memesan ruangnya; ikonnya digambar
        // sejajar baris pertama (lihat bawah).
        prefixIcon: multiBaris
            ? const SizedBox(width: _lebarIkon)
            : Icon(widget.icon),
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
    if (!multiBaris) return kolom;

    final tinggiBaris = MediaQuery.textScalerOf(context).scale(_tinggiBaris);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        kolom,
        PositionedDirectional(
          start: 0,
          top: _paddingAtas,
          width: _lebarIkon,
          height: tinggiBaris,
          // Ketukan di ikon tetap memfokuskan kolom di bawahnya.
          child: IgnorePointer(
            child: Icon(
              widget.icon,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
