import 'package:flutter/widgets.dart';

import '../../routes/app_routes.dart';
import '../materi/pembaca_materi_screen.dart';
import '../profil/simpanan_screen.dart';
import '../profil/widgets/pilih_avatar_sheet.dart';
import '../profil/widgets/semua_lencana_sheet.dart';
import '../shell/main_shell.dart';
import 'pintasan_maskot.dart';

/// 9-E14: menjalankan [tujuan] dari halaman [context], memakai helper navigasi
/// yang sudah ada. Tujuan milik halamannya sendiri (filter Jelajah, menggulir ke
/// isian) ditangani halaman itu sebelum memanggil ini.
Future<void> jalankanTujuan(BuildContext context, TujuanPintasan tujuan) async {
  final navigator = Navigator.of(context);
  final id = tujuan.id;
  switch (tujuan.jenis) {
    case JenisTujuan.notifikasi:
      await navigator.pushNamed(AppRoutes.notifikasi);
    case JenisTujuan.sirkelKrs:
      MainShell.kembaliKeShell(
        context,
        (shell) => shell.bukaJelajah(hanyaKrs: true),
        tabCadangan: MainShell.tabJelajah,
      );
    case JenisTujuan.simpananSirkel:
      await navigator.pushNamed(AppRoutes.simpanan);
    case JenisTujuan.simpananMateri:
      await navigator.pushNamed(
        AppRoutes.simpanan,
        arguments: SimpananScreen.tabMateri,
      );
    case JenisTujuan.bacaMateri when id != null:
      await bukaPembacaMateri(context, id);
    case JenisTujuan.detailMateri when id != null:
      await navigator.pushNamed(AppRoutes.detailMateri, arguments: id);
    case JenisTujuan.detailSirkel when id != null:
      await navigator.pushNamed(AppRoutes.detailSirkel, arguments: id);
    case JenisTujuan.cariSirkel:
      MainShell.kembaliKeShell(
        context,
        (shell) => shell.bukaJelajah(mataKuliah: id),
        tabCadangan: MainShell.tabJelajah,
      );
    case JenisTujuan.lencana when id != null:
      await jalankanAksiLencana(context, id);
    case JenisTujuan.pilihAvatar:
      await ubahAvatar(context);
    case JenisTujuan.nanti:
      break;
    case JenisTujuan.bacaMateri:
    case JenisTujuan.detailMateri:
    case JenisTujuan.detailSirkel:
    case JenisTujuan.lencana:
    case JenisTujuan.tampilkanMuat:
    case JenisTujuan.aturUlangFilter:
    case JenisTujuan.isian:
      assert(false, '$tujuan ditangani halamannya');
  }
}
