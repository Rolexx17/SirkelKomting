import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../features/profil/pemantau_lencana.dart';
import 'auth_provider.dart';
import 'materi_provider.dart';
import 'notifikasi_provider.dart';
import 'pengaturan_provider.dart';
import 'sirkel_provider.dart';

/// Semua provider global aplikasi, dipasang di atas MaterialApp.
///
/// Urutan sesuai dependensi: Pengaturan berdiri sendiri; Notifikasi membaca
/// Pengaturan (pengingat sesi); Auth dan
/// Sirkel membaca NotifikasiProvider (ChangeNotifierProxyProvider) untuk
/// menambah notifikasi; Materi berdiri sendiri. 9-R2: [PemantauLencana]
/// mendengarkan Auth, Sirkel, dan Materi untuk kabar lencana baru.
class ProviderAplikasi extends StatelessWidget {
  const ProviderAplikasi({
    super.key,
    required this.child,
    this.sudahMasuk = false,
    this.modeGerak = ModeGerak.selaluTampil,
  });

  final Widget child;

  /// true = langsung dalam keadaan masuk (dipakai test). Aplikasi mulai false.
  final bool sudahMasuk;

  /// 9-C7: mode gerak awal; test keadaan "animasi mati" memakai
  /// [ModeGerak.ikutiSistem] atau [ModeGerak.kurangi].
  final ModeGerak modeGerak;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PengaturanProvider(modeGerak: modeGerak),
        ),
        // lazy: false → langsung dibuat dan mendengarkan Pengaturan, sehingga
        // pengingat sesi mengikuti Pengaturan walau Notifikasi belum dibuka.
        ChangeNotifierProxyProvider<PengaturanProvider, NotifikasiProvider>(
          lazy: false,
          create: (_) => NotifikasiProvider(),
          update: (_, pengaturan, notifikasi) =>
              notifikasi!..pengaturan = pengaturan,
        ),
        ChangeNotifierProxyProvider<NotifikasiProvider, AuthProvider>(
          create: (_) =>
              AuthProvider(sudahMasuk: sudahMasuk, pantauPeninjauan: true),
          update: (_, notifikasi, auth) => auth!..notifikasi = notifikasi,
        ),
        ChangeNotifierProvider(create: (_) => MateriProvider()),
        ChangeNotifierProxyProvider<NotifikasiProvider, SirkelProvider>(
          create: (_) => SirkelProvider(),
          update: (_, notifikasi, sirkel) => sirkel!..notifikasi = notifikasi,
        ),
      ],
      // 9-R2: satu pemeriksa lencana baru di bawah semua provider (gabung,
      // simpan, mentor disetujui → kabar lencana baru).
      child: PemantauLencana(child: child),
    );
  }
}
