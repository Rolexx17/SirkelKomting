import 'package:flutter/material.dart';

import 'app.dart';
import 'core/utils/binding_sirkel.dart';

void main() {
  // 9-C7: dipasang sebelum runApp agar pengaturan "Gerak & animasi" juga
  // berlaku saat animasi sistem HP dimatikan (lihat BindingSirkel).
  BindingSirkel();
  runApp(const SirkelApp());
}
