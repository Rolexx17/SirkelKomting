import 'package:flutter/material.dart';

import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/theme/bahan_isi.dart';
import 'gerak_diam.dart';
import 'ilustrasi_kursi.dart';
import 'kartu_kaca.dart';
import 'masuk_bertahap.dart';

/// Tampilan "kosong" rata tengah: ilustrasi, judul, pesan, dan tombol opsional.
/// Dipakai Jelajah, Ruang Materi, Sirkel Saya, Notifikasi, dan pengajuan mentor.
///
/// 8-E1: ilustrasi PNG diganti [IlustrasiKursi] (digambar dari kode, ikut
/// warna tema terang & gelap, sehingga tidak perlu BingkaiIlustrasi lagi);
/// judul ExtraBold. API (title, message, action, ringkas) tetap.
///
/// 9-E7: ilustrasi masuk sekali (membesar dari 0,9 sambil memudar), lalu judul,
/// pesan, dan tombol menyusul bertahap. Langsung utuh bila gerak dikurangi.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.action,
    this.ringkas = false,
    this.ikon = Icons.add,
    this.mengapung = true,
  });

  final String title;

  /// null = tanpa pesan (9-R23: penjelasannya di dalam [action]).
  final String? message;

  /// Widget opsional di bawah pesan (misalnya TextButton "Sesi berikutnya"),
  /// supaya jaraknya sama di semua layar yang memakai EmptyState.
  final Widget? action;

  /// true = ilustrasi kecil & jarak rapat, untuk area sempit (daftar sesi di
  /// Sirkel Saya) agar judul, pesan, dan tombol terlihat tanpa menggulir.
  final bool ringkas;

  /// Ikon di tengah ilustrasi (mis. sesuai konteks Jelajah di 8.2).
  final IconData ikon;

  /// 9-E9: false = ilustrasinya diam setelah masuk, untuk layar yang sudah
  /// punya dua gerak diam lain (Beranda).
  final bool mengapung;

  static const _ukuranIlustrasi = 120.0;
  static const _ukuranIlustrasiRingkas = 48.0;

  /// Skala awal ilustrasi saat masuk.
  static const skalaAwal = 0.9;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Ringkas: judul tetap seukuran titleMedium (hanya lebih tebal), agar
    // aksi di area sempit (Sirkel Saya 360×800) tetap terlihat tanpa menggulir.
    final gayaJudul = ringkas ? text.titleMedium : text.headlineSmall;

    final ilustrasi = TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.durasi(context, AppMotion.panjang),
      curve: AppMotion.kurva,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(
          scale: skalaAwal + (1 - skalaAwal) * t,
          child: child,
        ),
      ),
      // 9-E8: ilustrasi berdiri di atas lingkaran kaca (9-E15: kaca isi);
      // versi ringkas tanpa lingkaran agar aksinya tetap terlihat tanpa
      // menggulir.
      child: ringkas
          ? IlustrasiKursi(ukuran: _ukuranIlustrasiRingkas, ikon: ikon)
          : WadahKaca(
              bentuk: context.kacaIsi.kapsul,
              padding: const EdgeInsets.all(AppSizes.m),
              child: IlustrasiKursi(ukuran: _ukuranIlustrasi, ikon: ikon),
            ),
    );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 9-E9: setelah masuk, ilustrasi mengapung pelan selama layar diam.
          mengapung
              ? GerakDiam(ragam: RagamDiam.apung, child: ilustrasi)
              : ilustrasi,
          SizedBox(height: ringkas ? AppSizes.s : AppSizes.m),
          ItemMasukBertahap(
            indeks: 1,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: gayaJudul?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (message case final pesan?) ...[
            const SizedBox(height: AppSizes.xs),
            ItemMasukBertahap(
              indeks: 2,
              child: Text(
                pesan,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          if (action != null) ...[
            SizedBox(height: ringkas ? AppSizes.xs : AppSizes.s),
            // 9-E9: tombol aksi membesar masuk dengan satu pantulan.
            ItemMasukBertahap(indeks: 3, berskala: true, child: action!),
          ],
        ],
      ),
    );
  }
}
