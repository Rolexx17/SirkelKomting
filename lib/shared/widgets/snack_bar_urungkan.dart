import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';

/// 9-E10: SnackBar "dihapus dari simpanan" beserta tombol Urungkan. Satu-satunya
/// pembuat SnackBar beraksi di aplikasi.
///
/// Sejak Flutter 3.38, SnackBar yang punya aksi menetap sampai ditutup. Di sini
/// ia kembali hilang sendiri setelah durasi bawaan (4 detik), kecuali pembaca
/// layar aktif: penggunanya butuh waktu lebih untuk mencapai tombolnya.
///
/// SnackBar juga ditutup begitu pengguna berpindah: membuka halaman lain
/// (diurus isinya sendiri) atau pindah tab ([tutupSnackBarUrungkan]).
///
/// Dasar: tanpa dark pattern (P14) — aksi merugikan mudah dibatalkan, tanpa
/// menghalangi isi layar setelahnya.
SnackBar snackBarUrungkan(
  BuildContext context, {
  required String teks,
  required VoidCallback onUrungkan,
}) => SnackBar(
  content: _IsiUrungkan(teks),
  persist: MediaQuery.maybeAccessibleNavigationOf(context) ?? false,
  action: SnackBarAction(label: AppStrings.urungkan, onPressed: onUrungkan),
);

/// Menutup SnackBar Urungkan yang masih tampil; SnackBar lain dibiarkan.
void tutupSnackBarUrungkan(BuildContext context) {
  if (_IsiUrungkanState._terpasang.isEmpty) return;
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
}

/// Teks SnackBar yang menutup SnackBar-nya saat halamannya tertutup halaman
/// lain. Kembali ke halaman sebelumnya tidak menutupnya, jadi Urungkan masih
/// bisa dipakai setelah keluar dari Detail.
class _IsiUrungkan extends StatefulWidget {
  const _IsiUrungkan(this.teks);

  final String teks;

  @override
  State<_IsiUrungkan> createState() => _IsiUrungkanState();
}

class _IsiUrungkanState extends State<_IsiUrungkan> {
  static final _terpasang = <_IsiUrungkanState>{};

  bool _teratas = false;

  @override
  void initState() {
    super.initState();
    _terpasang.add(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rute = ModalRoute.of(context);
    final teratas = rute?.isCurrent ?? true;
    final tertutup = _teratas && !teratas;
    _teratas = teratas;
    if (!tertutup) return;
    // Setelah frame ini: SnackBar tidak boleh ditutup di tengah build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (rute?.isActive ?? false)) tutupSnackBarUrungkan(context);
    });
  }

  @override
  void dispose() {
    _terpasang.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(widget.teks);
}
