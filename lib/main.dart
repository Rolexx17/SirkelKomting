import 'dart:async';

import 'package:flutter/material.dart';

import 'app.dart';
import 'core/utils/binding_sirkel.dart';
import 'shared/widgets/gambar_matang.dart';
import 'shared/widgets/gerak_diam.dart';
import 'shared/widgets/kaca_cair.dart';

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
  // 9-J11: tidak ditunggu; sampai siap, kacanya kaca biasa.
  unawaited(KacaCair.muat());
  runApp(const SirkelApp());
}
