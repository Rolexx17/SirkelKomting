import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_sizes.dart';
import 'bingkai_ilustrasi.dart';

/// Tampilan "kosong" rata tengah: ilustrasi, judul, pesan, dan tombol opsional.
/// Dipakai Jelajah, Ruang Materi, Sirkel Saya, Notifikasi, dan pengajuan mentor.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.ringkas = false,
  });

  final String title;
  final String message;

  /// Widget opsional di bawah pesan (misalnya TextButton "Sesi berikutnya"),
  /// supaya jaraknya sama di semua layar yang memakai EmptyState.
  final Widget? action;

  /// true = ilustrasi kecil & jarak rapat, untuk area sempit (daftar sesi di
  /// Sirkel Saya) agar judul, pesan, dan tombol terlihat tanpa menggulir.
  final bool ringkas;

  static const _tinggiIlustrasi = 120.0;
  static const _tinggiIlustrasiRingkas = 48.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 6-E5: di tema gelap ilustrasi diberi bingkai dari colorScheme
          // (BingkaiIlustrasi) agar tidak terlalu kontras; aset tidak diubah.
          BingkaiIlustrasi(
            ringkas: ringkas,
            child: Image.asset(
              AppAssets.emptyState,
              height: ringkas ? _tinggiIlustrasiRingkas : _tinggiIlustrasi,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.inbox_outlined,
                size: ringkas ? _tinggiIlustrasiRingkas : AppSizes.xxl * 2,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(height: ringkas ? AppSizes.s : AppSizes.m),
          Text(title, textAlign: TextAlign.center, style: text.titleMedium),
          const SizedBox(height: AppSizes.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (action != null) ...[
            SizedBox(height: ringkas ? AppSizes.xs : AppSizes.s),
            action!,
          ],
        ],
      ),
    );
  }
}
