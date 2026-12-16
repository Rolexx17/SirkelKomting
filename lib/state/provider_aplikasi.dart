import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'auth_provider.dart';
import 'materi_provider.dart';
import 'notifikasi_provider.dart';
import 'pengaturan_provider.dart';
import 'sirkel_provider.dart';

/// Semua provider global aplikasi, dipasang di atas MaterialApp.
///
/// Urutan sesuai dependensi: Pengaturan dan Notifikasi berdiri sendiri; Auth dan
/// Sirkel membaca NotifikasiProvider (ChangeNotifierProxyProvider) untuk
/// menambah notifikasi; Materi berdiri sendiri.
class ProviderAplikasi extends StatelessWidget {
  const ProviderAplikasi({
    super.key,
    required this.child,
    this.sudahMasuk = false,
  });

  final Widget child;

  /// true = langsung dalam keadaan masuk (dipakai test). Aplikasi mulai false.
  final bool sudahMasuk;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PengaturanProvider()),
        ChangeNotifierProvider(create: (_) => NotifikasiProvider()),
        ChangeNotifierProxyProvider<NotifikasiProvider, AuthProvider>(
          create: (_) => AuthProvider(sudahMasuk: sudahMasuk),
          update: (_, notifikasi, auth) => auth!..notifikasi = notifikasi,
        ),
        ChangeNotifierProvider(create: (_) => MateriProvider()),
        ChangeNotifierProxyProvider<NotifikasiProvider, SirkelProvider>(
          create: (_) => SirkelProvider(),
          update: (_, notifikasi, sirkel) => sirkel!..notifikasi = notifikasi,
        ),
      ],
      child: child,
    );
  }
}
