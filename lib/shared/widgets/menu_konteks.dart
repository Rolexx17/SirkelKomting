import 'package:flutter/cupertino.dart'
    show CupertinoContextMenu, CupertinoContextMenuAction;
import 'package:flutter/material.dart';

import '../../core/constants/app_haptik.dart';
import '../../core/constants/app_motion.dart';
import '../../core/constants/app_sizes.dart';
import 'ketuk_mengecil.dart';
import 'sheet_form.dart';

/// Satu aksi di [MenuKonteks].
@immutable
class AksiKonteks {
  const AksiKonteks({
    required this.label,
    required this.ikon,
    required this.onPilih,
  });

  final String label;
  final IconData ikon;

  /// Dijalankan setelah menu selesai menutup.
  final VoidCallback onPilih;
}

/// 9-J7: menu konteks ala iOS untuk kartu (SirkelCard, MateriCard):
/// tekan-lama → pratinjau kartu membesar di atas layar yang buram, dengan
/// daftar [aksi] di dekatnya. Ketukan biasa pada [child] tidak berubah.
///
/// Dasar: Apple HIG — jalan pintas untuk pengguna mahir. Setiap aksinya tetap
/// bisa dicapai lewat halaman Detail, jadi tidak ada fungsi yang tersembunyi.
///
/// PERHATIAN: CupertinoContextMenu menampilkan kartu di dua tempat (di
/// halaman dan di lapisan atas). Karena itu lapisan atas memakai [pratinjau]
/// terpisah yang TANPA Hero dan TANPA GlobalKey; GlobalKey milik halaman
/// (misalnya TurKunci.kartuSirkel) dipasang di luar widget ini.
///
/// Bila gerak dikurangi, tekan-lama membuka bottom sheet berisi aksi yang
/// sama, tanpa pembesaran.
class MenuKonteks extends StatefulWidget {
  const MenuKonteks({
    super.key,
    required this.aksi,
    required this.pratinjau,
    required this.child,
  });

  /// Tidak boleh kosong.
  final List<AksiKonteks> aksi;

  /// Salinan kartu untuk lapisan atas (tanpa onTap, Hero, dan GlobalKey).
  final Widget pratinjau;
  final Widget child;

  @override
  State<MenuKonteks> createState() => _MenuKonteksState();
}

class _MenuKonteksState extends State<MenuKonteks> {
  /// Ukuran kartu di halaman saat mulai ditekan; pratinjau disusun dengan
  /// ukuran yang sama lalu diperbesar, sehingga teksnya tidak tersusun ulang.
  Size? _ukuran;

  void _catatUkuran(PointerDownEvent _) {
    final kotak = context.findRenderObject();
    if (kotak is RenderBox && kotak.hasSize) _ukuran = kotak.size;
  }

  /// Menutup menu, menunggu sampai route menu benar-benar hilang, baru
  /// menjalankan aksinya. [contextAksi] berada di dalam route menu.
  ///
  /// 9.7b: aksi yang membuka halaman tidak boleh dijalankan tepat setelah
  /// pop(). Pada frame itu isi menu sedang dipindah (GlobalKey) ke susunan
  /// animasi tutupnya, sementara penghalang halaman baru menutup menu dari
  /// pohon semantics; induk semantics yang lama lalu tetap dipakai dan
  /// Flutter melempar assertion `_SemanticsGeometry.computeChildGeometry`.
  /// `completed` (bukan hasil pop) selesai setelah animasi tutup berakhir dan
  /// lapisan menu dilepas.
  Future<void> _pilih(BuildContext contextAksi, AksiKonteks aksi) async {
    final menu = ModalRoute.of(contextAksi);
    // Ketukan kedua saat menu sedang menutup diabaikan.
    if (menu == null || !menu.isCurrent) return;
    Navigator.of(contextAksi).pop();
    await menu.completed;
    if (mounted) aksi.onPilih();
  }

  Future<void> _bukaSheetAksi() async {
    AppHaptik.ringan();
    final pilihan = await showSheetPilihan<AksiKonteks>(
      context,
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.m),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final a in widget.aksi)
              KetukMengecil(
                child: ListTile(
                  leading: Icon(a.ikon),
                  title: Text(a.label),
                  onTap: () => Navigator.of(context).pop(a),
                ),
              ),
          ],
        ),
      ),
    );
    if (mounted) pilihan?.onPilih();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.durasi(context, AppMotion.panjang) == Duration.zero) {
      return GestureDetector(onLongPress: _bukaSheetAksi, child: widget.child);
    }
    final gaya = Theme.of(context).textTheme.bodyLarge;
    return Listener(
      onPointerDown: _catatUkuran,
      child: CupertinoContextMenu.builder(
        enableHapticFeedback: true,
        actions: [
          for (final a in widget.aksi)
            // Builder: context di dalam route menu, untuk menutupnya.
            Builder(
              builder: (contextAksi) => CupertinoContextMenuAction(
                trailingIcon: a.ikon,
                onPressed: () => _pilih(contextAksi, a),
                child: Text(a.label, style: gaya),
              ),
            ),
        ],
        // Dipanggil di halaman (di bawah widget ini) dan di lapisan atas
        // (Overlay & route menu, tanpa leluhur MenuKonteks).
        builder: (context, animasi) {
          final diHalaman =
              context.findAncestorWidgetOfExactType<MenuKonteks>() != null;
          final ukuran = _ukuran;
          if (diHalaman || ukuran == null) return widget.child;
          return FittedBox(
            child: SizedBox.fromSize(size: ukuran, child: widget.pratinjau),
          );
        },
      ),
    );
  }
}
