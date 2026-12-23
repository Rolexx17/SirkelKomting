import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import 'kendali_maskot.dart';
import 'ketuk_mengecil.dart';
import 'pegas_terpilih.dart';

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

  /// 9-R10: naik setiap kali kolom mendapat fokus; ikon awalannya membal
  /// sekali. Garis tepi yang menebal & label mengambang tetap bawaan Material.
  int _kaliFokus = 0;

  bool _fokus = false;

  void _saatFokus(bool fokus) {
    _fokus = fokus;
    if (fokus) setState(() => _kaliFokus++);
    _laporkanSandi();
  }

  /// 9-R16: maskot menutup mata selama sandinya diketik tersembunyi. Yang
  /// disampaikan hanya status fokus & tersembunyinya, bukan isinya.
  void _laporkanSandi() {
    if (!widget.obscure) return;
    KendaliMaskot.bersama.aturSandi(
      this,
      tersembunyi: _fokus ? _tersembunyi : null,
    );
  }

  void _gantiTersembunyi() {
    setState(() => _tersembunyi = !_tersembunyi);
    _laporkanSandi();
  }

  /// Ikon awalan yang membal saat kolom difokuskan (hanya transform, jadi
  /// tinggi kolom tidak berubah).
  Widget _ikonAwalan({Color? warna}) => PegasTerpilih(
    terpilih: _kaliFokus,
    ukuran: UkuranKetuk.ikon,
    child: Icon(widget.icon, color: warna),
  );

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
  void dispose() {
    KendaliMaskot.bersama.aturSandi(this, tersembunyi: null);
    super.dispose();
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
            : _ikonAwalan(),
        // Tombol mata hanya untuk kolom rahasia; setState menukar tampil/sembunyi.
        suffixIcon: widget.obscure
            ? KetukMengecil(
                child: IconButton(
                  tooltip: _tersembunyi
                      ? AppStrings.tampilkanSandi
                      : AppStrings.sembunyikanSandi,
                  icon: IkonMata(tercoret: !_tersembunyi),
                  onPressed: _gantiTersembunyi,
                ),
              )
            : null,
      ),
    );
    // Hanya mendengarkan fokus anaknya; tidak ikut urutan Tab.
    Widget pantauFokus(Widget isi) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _saatFokus,
      child: isi,
    );
    if (!multiBaris) return pantauFokus(kolom);

    final tinggiBaris = MediaQuery.textScalerOf(context).scale(_tinggiBaris);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        pantauFokus(kolom),
        PositionedDirectional(
          start: 0,
          top: _paddingAtas,
          width: _lebarIkon,
          height: tinggiBaris,
          // Ketukan di ikon tetap memfokuskan kolom di bawahnya.
          child: IgnorePointer(
            child: _ikonAwalan(
              warna: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// 9-R10: ikon mata kolom sandi yang berubah bentuk: garis coretnya ditarik
/// dari kiri atas saat sandi tampil, dan ditarik mundur saat disembunyikan.
/// Diam di ikon Material biasa.
class IkonMata extends StatelessWidget {
  const IkonMata({super.key, required this.tercoret});

  final bool tercoret;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: tercoret ? 1 : 0),
      duration: AppMotion.durasi(context, AppMotion.sedang),
      curve: AppMotion.kurva,
      builder: (context, t, _) => t == 1
          ? const Icon(Icons.visibility_off)
          : CustomPaint(
              foregroundPainter: _PelukisCoret(
                panjang: t,
                warna:
                    IconTheme.of(context).color ??
                    Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: const Icon(Icons.visibility),
            ),
    );
  }
}

/// Garis coret [IkonMata] sepanjang [panjang] (0–1), sejajar dengan coretan
/// ikon visibility_off.
class _PelukisCoret extends CustomPainter {
  const _PelukisCoret({required this.panjang, required this.warna});

  final double panjang;
  final Color warna;

  static const _awal = Offset(0.13, 0.15);
  static const _akhir = Offset(0.85, 0.87);
  static const _tebal = 0.08;

  @override
  void paint(Canvas canvas, Size size) {
    if (panjang == 0) return;
    Offset titik(Offset o) => Offset(o.dx * size.width, o.dy * size.height);
    canvas.drawLine(
      titik(_awal),
      titik(Offset.lerp(_awal, _akhir, panjang)!),
      Paint()
        ..color = warna
        ..strokeWidth = size.shortestSide * _tebal,
    );
  }

  @override
  bool shouldRepaint(_PelukisCoret lama) =>
      lama.panjang != panjang || lama.warna != warna;
}
