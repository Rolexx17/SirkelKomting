import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../data/dummy/dummy_data.dart';
import '../../state/auth_provider.dart';
import '../../state/materi_provider.dart';
import '../../state/notifikasi_provider.dart';
import '../../state/sirkel_provider.dart';
import 'lencana_progres.dart';

/// 9-R2 (U5): memeriksa lencana baru setiap kali state yang menentukan nilai
/// lencana berubah, lalu memanggil satu pemeriksa [periksaLencanaBaru].
///
/// Dipasang sekali di bawah semua provider (ProviderAplikasi), jadi pemicunya
/// tidak tersebar di setiap layar: gabung & simpan sirkel (SirkelProvider),
/// simpan materi (MateriProvider), mentor disetujui & masuk/ganti akun
/// (AuthProvider). Jam belajar dihitung dari waktu, jadi ikut terperiksa pada
/// perubahan berikutnya dari provider mana pun.
///
/// Saat pertama dipasang, saat masuk, dan saat akun berganti, pencatatan
/// dilakukan diam-diam (tanpa notifikasi) sebagai dasar: lencana yang sudah
/// dimiliki tidak dirayakan ulang.
class PemantauLencana extends StatefulWidget {
  const PemantauLencana({super.key, required this.child});

  final Widget child;

  @override
  State<PemantauLencana> createState() => _PemantauLencanaState();
}

class _PemantauLencanaState extends State<PemantauLencana> {
  late final AuthProvider _auth;
  late final NotifikasiProvider _notifikasi;
  late final Listenable _sumber;

  /// Akun yang sudah punya dasar catatan lencana; null = belum masuk.
  String? _akunDasar;

  @override
  void initState() {
    super.initState();
    _auth = context.read<AuthProvider>();
    _notifikasi = context.read<NotifikasiProvider>();
    _sumber = Listenable.merge([
      _auth,
      context.read<SirkelProvider>(),
      context.read<MateriProvider>(),
    ]);
    _sumber.addListener(_periksa);
    // Dasar awal (diam) dicatat setelah frame pertama.
    _periksa();
  }

  @override
  void dispose() {
    _sumber.removeListener(_periksa);
    super.dispose();
  }

  void _periksa() {
    // Provider bisa memberi tahu di tengah fase build (mis. initState layar):
    // pemeriksaan ditunda ke akhir frame agar notifikasi tidak ditambah saat
    // widget sedang dibangun.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _periksa();
      });
      return;
    }
    if (!_auth.sudahMasuk) {
      _akunDasar = null;
      return;
    }
    final akun = DummyData.penggunaAktif.id;
    final dasar = akun != _akunDasar;
    _akunDasar = akun;
    periksaLencanaBaru(notifikasi: dasar ? null : _notifikasi);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
