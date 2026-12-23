import 'package:flutter/material.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/bahan_isi.dart';
import '../../../data/models/bagian_materi.dart';
import '../materi_strings.dart';

/// Jarak antarbaris teks bacaan agar nyaman dibaca lama (1,6 × ukuran huruf).
const _jarakBaris = 1.6;

/// Isi satu bagian materi di Pembaca Materi: judul, paragraf, lalu (bila ada)
/// rumus, contoh soal, kode, dan tabel. Bagian terakhir ikut menampilkan
/// [ringkasan] materi.
class IsiBagianMateri extends StatelessWidget {
  const IsiBagianMateri({
    super.key,
    required this.bagian,
    this.ringkasan = const [],
  });

  final BagianMateri bagian;

  /// Poin ringkasan; hanya diisi untuk bagian terakhir.
  final List<String> ringkasan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final gayaParagraf = text.bodyLarge?.copyWith(height: _jarakBaris);
    final contoh = bagian.contoh;
    final kode = bagian.kode;
    final tabel = bagian.tabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(bagian.judul, style: text.titleLarge),
        for (final p in bagian.paragraf) ...[
          const SizedBox(height: AppSizes.sm),
          Text(p, style: gayaParagraf),
        ],
        if (bagian.rumus.isNotEmpty) ...[
          const SizedBox(height: AppSizes.m),
          KotakRumus(rumus: bagian.rumus),
        ],
        if (kode != null) ...[
          const SizedBox(height: AppSizes.m),
          KotakKode(kode: kode),
        ],
        if (tabel != null) ...[
          const SizedBox(height: AppSizes.m),
          TabelMateriView(tabel: tabel),
        ],
        if (contoh != null) ...[
          const SizedBox(height: AppSizes.m),
          KartuContohSoal(contoh: contoh),
        ],
        if (ringkasan.isNotEmpty) ...[
          const SizedBox(height: AppSizes.xl),
          RingkasanMateri(poin: ringkasan),
        ],
      ],
    );
  }
}

/// Kotak rumus: kaca isi secondaryContainer, satu rumus per baris.
class KotakRumus extends StatelessWidget {
  const KotakRumus({super.key, required this.rumus});

  final List<String> rumus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final warna = scheme.onSecondaryContainer;
    final bahan = context.kacaIsi;

    return Container(
      padding: const EdgeInsets.all(AppSizes.m),
      decoration: bahan.hiasan(
        warna: bahan.berwarna(scheme.secondaryContainer),
        bentuk: bahan.bentuk(AppSizes.radiusInput),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            MateriStrings.rumus,
            style: text.labelMedium?.copyWith(color: warna),
          ),
          for (final r in rumus) ...[
            const SizedBox(height: AppSizes.xs),
            Text(
              r,
              style: text.bodyLarge?.copyWith(
                color: warna,
                height: _jarakBaris,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Potongan kode dalam kotak monospace. Baris panjang tidak dipatahkan; kotak
/// bisa digeser ke samping agar indentasi kode tetap utuh.
class KotakKode extends StatelessWidget {
  const KotakKode({super.key, required this.kode});

  final KodeMateri kode;

  static const _ukuranHuruf = 13.0;

  /// Font monospace bawaan sistem (Android: monospace, iOS/macOS: Menlo,
  /// Windows: Consolas), tanpa menambah aset font baru.
  static const _gayaKode = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: ['RobotoMono', 'Menlo', 'Consolas', 'Courier New'],
    fontSize: _ukuranHuruf,
    height: 1.5,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final bahan = context.kacaIsi;

    return Container(
      decoration: bahan.hiasan(
        warna: bahan.berwarna(scheme.surfaceContainerHighest),
        bentuk: bahan.bentuk(AppSizes.radiusInput),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.m,
              AppSizes.s,
              AppSizes.m,
              0,
            ),
            child: Text(
              kode.bahasa,
              style: text.labelMedium?.copyWith(color: scheme.primary),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSizes.m,
              AppSizes.s,
              AppSizes.m,
              AppSizes.m,
            ),
            child: Text(
              kode.isi,
              softWrap: false,
              style: _gayaKode.copyWith(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tabel kecil berbingkai. Kolom berbagi lebar rata; bila layar terlalu sempit
/// untuk semua kolom, tabel bisa digeser ke samping.
class TabelMateriView extends StatelessWidget {
  const TabelMateriView({super.key, required this.tabel});

  final TabelMateri tabel;

  static const _lebarMinKolom = 96.0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget sel(String isi, {bool judul = false}) => Padding(
      padding: const EdgeInsets.all(AppSizes.s),
      child: Text(
        isi,
        style: judul
            ? text.labelLarge?.copyWith(color: scheme.onSurface)
            : text.bodyMedium,
      ),
    );

    // ClipRRect agar latar baris judul ikut melengkung di sudut bingkai.
    final tabelWidget = ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      child: Table(
        border: TableBorder.all(
          color: scheme.outlineVariant,
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
        ),
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        children: [
          TableRow(
            decoration: BoxDecoration(color: scheme.surfaceContainerHigh),
            children: [for (final k in tabel.kolom) sel(k, judul: true)],
          ),
          for (final baris in tabel.baris)
            TableRow(children: [for (final isi in baris) sel(isi)]),
        ],
      ),
    );

    // P7: LayoutBuilder memilih tabel selebar layar atau tabel yang bisa digeser.
    return LayoutBuilder(
      builder: (context, constraints) {
        final lebarMin = tabel.kolom.length * _lebarMinKolom;
        if (constraints.maxWidth >= lebarMin) return tabelWidget;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: lebarMin, child: tabelWidget),
        );
      },
    );
  }
}

/// Contoh soal (soal → pembahasan) dalam kotak kaca isi.
class KartuContohSoal extends StatelessWidget {
  const KartuContohSoal({super.key, required this.contoh});

  final ContohSoal contoh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final label = text.labelLarge?.copyWith(color: scheme.primary);
    final bahan = context.kacaIsi;

    return Container(
      padding: const EdgeInsets.all(AppSizes.m),
      decoration: bahan.hiasan(
        warna: bahan.isian,
        bentuk: bahan.bentuk(AppSizes.radiusInput),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(MateriStrings.contohSoal, style: label),
          const SizedBox(height: AppSizes.xs),
          Text(
            contoh.soal,
            style: text.bodyLarge?.copyWith(height: _jarakBaris),
          ),
          const Divider(height: AppSizes.xl),
          Text(MateriStrings.pembahasan, style: label),
          const SizedBox(height: AppSizes.xs),
          Text(
            contoh.pembahasan,
            style: text.bodyMedium?.copyWith(height: _jarakBaris),
          ),
        ],
      ),
    );
  }
}

/// Ringkasan poin penting di akhir materi.
class RingkasanMateri extends StatelessWidget {
  const RingkasanMateri({super.key, required this.poin});

  final List<String> poin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final bahan = context.kacaIsi;

    return Container(
      padding: const EdgeInsets.all(AppSizes.m),
      // 8-E2: kotak di dalam lembar bacaan memakai sudut 16.
      decoration: bahan.hiasan(
        warna: bahan.berwarna(scheme.primaryContainer),
        bentuk: bahan.bentuk(AppSizes.radiusInput),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            MateriStrings.ringkasan,
            style: text.titleMedium?.copyWith(color: scheme.onPrimaryContainer),
          ),
          for (final p in poin)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.s),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    // Ikon sejajar baris pertama teks.
                    padding: const EdgeInsets.only(top: AppSizes.xs),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: AppSizes.iconS,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppSizes.s),
                  Expanded(
                    child: Text(
                      p,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        height: _jarakBaris,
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
