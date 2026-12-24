import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'core/utils/binding_sirkel.dart';
import 'core/utils/suara.dart';
import 'features/maskot/jadwal_fakta.dart';
import 'shared/widgets/gambar_matang.dart';
import 'shared/widgets/gerak_diam.dart';
import 'shared/widgets/kaca_cair.dart';
import 'shared/widgets/kaca_isi.dart';
import 'shared/widgets/kendali_maskot.dart';
import 'shared/widgets/lingkup_pintasan.dart';

void main() {
  // 9-C7: dipasang sebelum runApp agar pengaturan "Gerak & animasi" juga
  // berlaku saat animasi sistem HP dimatikan (lihat BindingSirkel).
  BindingSirkel();
  // 9-J9: gerak saat layar diam hanya menyala di aplikasi sungguhan. Di test
  // tetap mati, agar pumpAndSettle selesai.
  GerakDiam.diizinkan = true;
  // 9-J15: latar buram dimatangkan sekali menjadi gambar kecil. Di test tetap
  // cara lama.
  GambarMatang.diizinkan = true;
  // 9-J17: kartu & tombol membelokkan latar matang itu. Di test tetap kaca isi
  // biasa.
  KacaIsi.diizinkan = true;
  // 9-J14: maskot boleh menyapa sendiri (sekali untuk setiap hal penting). Di
  // test tetap mati, agar tidak ada Timer yang tersisa.
  LingkupPintasan.sapaanDiizinkan = true;
  // 9-J20: fakta acak saat layarnya didiamkan. Di test tetap mati, dengan alasan
  // yang sama.
  JadwalFakta.diizinkan = true;
  // 9-R16: maskot bereaksi di rumahnya. Di test tetap mati, dengan alasan yang
  // sama.
  KendaliMaskot.reaksiDiizinkan = true;
  // 9-J22: suara maskot & Splash. Di test tetap mati. Berkasnya dimuat sisi
  // Android sendiri, jadi tidak ada yang ditunggu di sini.
  Suara.diizinkan = true;
  // 9-J11: tidak ditunggu; sampai siap, kacanya kaca biasa.
  unawaited(KacaCair.muat());
  unawaited(KacaIsi.muat());
  runApp(const SirkelApp());
}
