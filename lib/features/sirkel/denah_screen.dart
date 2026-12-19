import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_sizes.dart';
import '../../core/theme/warna_sirkel.dart';
import '../../data/models/sirkel.dart';
import '../../routes/app_routes.dart';
import '../../shared/widgets/info_row.dart';
import '../../state/sirkel_provider.dart';
import 'denah_data.dart';
import 'denah_painter.dart';
import 'sirkel_strings.dart';
import 'sirkel_waktu.dart';

/// Argumen route `/denah`: teks lokasi sirkel (ruang tujuan) dan id sirkel
/// (opsional, untuk menampilkan jadwal sesi di kartu info).
class DenahArgumen {
  const DenahArgumen({required this.lokasi, this.sirkelId});

  final String lokasi;
  final String? sirkelId;
}

/// Membuka layar Denah lokasi untuk sirkel offline [sirkel]. Dipakai Detail
/// Sirkel dan sheet detail sesi di Sirkel Saya.
Future<void> bukaDenah(BuildContext context, Sirkel sirkel) {
  return Navigator.of(context).pushNamed(
    AppRoutes.denah,
    arguments: DenahArgumen(lokasi: sirkel.lokasi, sirkelId: sirkel.id),
  );
}

/// Layar Denah lokasi: denah Gedung Utama per lantai (TabBar), ruang tujuan
/// disorot dengan pin, titik "Kamu di sini", rute putus-putus, dan kartu info.
class DenahScreen extends StatelessWidget {
  const DenahScreen({super.key, this.argumen});

  /// Opsional; bila null, dibaca dari `ModalRoute.settings.arguments`.
  final DenahArgumen? argumen;

  /// Lebar kartu info di samping denah saat landscape.
  static const _lebarInfo = 340.0;

  /// Porsi tinggi maksimum kartu info di bawah denah saat potret.
  static const _porsiInfoPotret = 0.45;

  @override
  Widget build(BuildContext context) {
    final arg =
        argumen ??
        switch (ModalRoute.of(context)?.settings.arguments) {
          final DenahArgumen a => a,
          _ => null,
        };
    final lokasi = arg?.lokasi ?? '';
    final tujuan = DenahData.cari(lokasi);
    final idSirkel = arg?.sirkelId;
    final sirkel = context.select<SirkelProvider, Sirkel?>(
      (p) => idSirkel == null ? null : p.cari(idSirkel),
    );
    const lantai = DenahData.lantai;

    // P9: TabBar lantai; tab awal = lantai ruang tujuan.
    return DefaultTabController(
      length: lantai.length,
      initialIndex: (tujuan?.lantai ?? 1) - 1,
      child: Scaffold(
        appBar: AppBar(
          title: Text(lokasi.isEmpty ? SirkelStrings.denahJudul : lokasi),
          bottom: TabBar(
            tabs: [
              for (final l in lantai) Tab(text: SirkelStrings.lantai(l.nomor)),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Geser antar-lantai lewat tab saja, agar seret di denah dipakai
              // InteractiveViewer untuk menggeser/zoom.
              final denah = TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final l in lantai)
                    _DenahLantai(lantai: l, tujuan: tujuan),
                ],
              );
              final info = SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.m),
                child: _KartuInfo(
                  lokasi: lokasi,
                  tujuan: tujuan,
                  sirkel: sirkel,
                ),
              );
              // P7: landscape → denah kiri, info kanan; potret → denah atas,
              // info bawah.
              final landscape =
                  MediaQuery.orientationOf(context) == Orientation.landscape;
              if (landscape) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: denah),
                    SizedBox(width: _lebarInfo, child: info),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(child: denah),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * _porsiInfoPotret,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.maxContentWidth,
                        ),
                        child: info,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Denah satu lantai yang bisa di-zoom & digeser (InteractiveViewer).
class _DenahLantai extends StatelessWidget {
  const _DenahLantai({required this.lantai, required this.tujuan});

  final LantaiDenah lantai;
  final TujuanDenah? tujuan;

  static const _zoomMaks = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ruangDiSini = tujuan?.lantai == lantai.nomor ? tujuan?.ruang : null;
    return Padding(
      padding: const EdgeInsets.all(AppSizes.m),
      child: InteractiveViewer(
        maxScale: _zoomMaks,
        boundaryMargin: const EdgeInsets.all(AppSizes.xxl),
        child: Center(
          child: AspectRatio(
            aspectRatio: DenahData.lebar / DenahData.tinggi,
            child: Semantics(
              label: SirkelStrings.semantikDenah(lantai.nomor, ruangDiSini),
              child: CustomPaint(
                painter: DenahPainter(
                  lantai: lantai,
                  tujuan: tujuan,
                  scheme: theme.colorScheme,
                  gayaTeks: theme.textTheme.labelSmall ?? const TextStyle(),
                  warnaPin: context.warna.aksen,
                  warnaTitikPin: context.warna.onAksen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu info: nama ruang, gedung & lantai, petunjuk singkat, jadwal sesi.
class _KartuInfo extends StatelessWidget {
  const _KartuInfo({
    required this.lokasi,
    required this.tujuan,
    required this.sirkel,
  });

  final String lokasi;
  final TujuanDenah? tujuan;
  final Sirkel? sirkel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = tujuan;
    final s = sirkel;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lokasi,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSizes.m),
            if (t != null) ...[
              InfoRow(
                icon: Icons.apartment,
                label: SirkelStrings.gedungDanLantai,
                value: SirkelStrings.gedungLantai(
                  t.luar ? SirkelStrings.areaLuar : SirkelStrings.gedungUtama,
                  t.lantai,
                ),
              ),
              const SizedBox(height: AppSizes.m),
            ],
            InfoRow(
              icon: Icons.directions_walk,
              label: SirkelStrings.petunjuk,
              value: t?.petunjuk ?? SirkelStrings.ruangTidakDikenal,
            ),
            if (s != null) ...[
              const SizedBox(height: AppSizes.m),
              InfoRow(
                icon: Icons.calendar_today_outlined,
                label: SirkelStrings.jadwalSesi,
                value: jadwalRingkas(s),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
