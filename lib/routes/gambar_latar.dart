import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_assets.dart';
import '../data/dummy/kurikulum_data.dart';
import '../features/materi/pembaca_materi_screen.dart';
import '../features/sirkel_saya/jadwal_util.dart';
import '../state/auth_provider.dart';
import '../state/materi_provider.dart';
import '../state/sirkel_provider.dart';

/// 9-J15: gambar LatarHalaman untuk setiap halaman: sampul yang sedang relevan,
/// tidak pernah foto pengguna. Semua fungsi dipanggil di dalam build dan hanya
/// membangun ulang latarnya bila gambarnya berganti (context.select).
///
/// Layar tanpa sampul sendiri: sampul mata kuliah pertama di KRS; ilustrasi
/// aplikasi sebelum masuk atau bila KRS kosong.
String gambarLatarUmum(BuildContext context) =>
    context.select<AuthProvider?, String>((auth) {
      if (auth == null || !auth.sudahMasuk) return AppAssets.onboarding1;
      final krs = auth.akademik.krs;
      return krs.isEmpty
          ? AppAssets.onboarding1
          : KurikulumData.sampul(krs.first);
    });

/// Sebelum masuk (Onboarding, Masuk, Daftar): ilustrasi onboarding.
String gambarLatarAwal(BuildContext context) => AppAssets.onboarding1;

/// Beranda: sampul sesi terdekat; tanpa sesi = [gambarLatarUmum].
String gambarLatarBeranda(BuildContext context) {
  final umum = gambarLatarUmum(context);
  final sampul = context.select<SirkelProvider?, String>((sirkel) {
    if (sirkel == null) return '';
    final sekarang = DateTime.now();
    final sesi = sesiTerdekat(sirkel.jadwal(sekarang), sekarang);
    return sesi == null ? '' : sirkel.cari(sesi.sirkelId)?.cover ?? '';
  });
  return sampul.isEmpty ? umum : sampul;
}

/// Detail sirkel: sampul sirkelnya (argumen route = id sirkel).
String gambarLatarSirkel(BuildContext context) {
  final umum = gambarLatarUmum(context);
  final id = _argumen(context);
  final sampul = context.select<SirkelProvider?, String>(
    (sirkel) => id is String ? sirkel?.cari(id)?.cover ?? '' : '',
  );
  return sampul.isEmpty ? umum : sampul;
}

/// Detail materi & Pembaca: sampul materinya.
String gambarLatarMateri(BuildContext context) {
  final umum = gambarLatarUmum(context);
  final id = switch (_argumen(context)) {
    final String id => id,
    PembacaMateriArgumen(:final materiId) => materiId,
    _ => null,
  };
  final sampul = context.select<MateriProvider?, String>(
    (materi) => id == null ? '' : materi?.cari(id)?.cover ?? '',
  );
  return sampul.isEmpty ? umum : sampul;
}

Object? _argumen(BuildContext context) =>
    ModalRoute.of(context)?.settings.arguments;
