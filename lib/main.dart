import 'package:flutter/material.dart';

import 'app.dart';
import 'core/utils/binding_sirkel.dart';
import 'shared/widgets/gerak_diam.dart';

void main() {
  // 9-C7: dipasang sebelum runApp agar pengaturan "Gerak & animasi" juga
  // berlaku saat animasi sistem HP dimatikan (lihat BindingSirkel).
  BindingSirkel();
  // 9-J9: gerak saat layar diam hanya menyala di aplikasi sungguhan. Di test
  // tetap mati, agar pumpAndSettle selesai.
  GerakDiam.diizinkan = true;
  runApp(const SirkelApp());
}
