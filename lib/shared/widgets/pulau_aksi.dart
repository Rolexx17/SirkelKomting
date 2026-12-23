import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../state/notifikasi_provider.dart';
import '../../state/pengaturan_provider.dart';
import 'kendali_maskot.dart';
import 'maskot_sirkel.dart';
import 'susunan_maskot.dart';

/// 9-C9: konfirmasi sukses satu baris yang tampil sebentar
/// (±[AppMotion.pulauAksi]). 9-C16: disampaikan maskot di atas layar, dengan raut
/// senang (BannerKabar).
///
/// Dipakai HANYA untuk konfirmasi sukses tanpa tombol: disimpan, tautan
/// disalin, laporan & penilaian terkirim, profil/sandi/Mata kuliahmu
/// diperbarui, perubahan disimpan. Yang punya aksi (Urungkan), galat, dan hasil
/// besar (sirkel terbit, dibatalkan, akun dibuat) tetap SnackBar di bawah.
///
/// Tidak masuk daftar notifikasi dan tidak menambah badge. Kabar notifikasi
/// didahulukan; konfirmasi menunggu, dan yang terbaru mengganti yang lama.
/// Tempatnya berbeda dengan SnackBar, jadi keduanya boleh tampil bersamaan,
/// kecuali untuk hal yang sama (disimpan lalu dihapus): lihat [tutup].
///
/// Ambil sebelum halaman ditutup, seperti ScaffoldMessenger:
/// `final pulau = PulauAksi.dari(context); … pulau.tampilkan(teks);`
class PulauAksi {
  const PulauAksi._(this._notifikasi, this._lapisan);

  factory PulauAksi.dari(BuildContext context) => PulauAksi._(
    context.read<NotifikasiProvider?>(),
    Overlay.maybeOf(context, rootOverlay: true),
  );

  final NotifikasiProvider? _notifikasi;
  final OverlayState? _lapisan;

  /// Konfirmasi terakhir di Overlay (layar tanpa BannerKabar).
  static OverlayEntry? _lepas;

  void tampilkan(String teks) {
    final notifikasi = _notifikasi;
    if (notifikasi != null && notifikasi.pulauTerpasang) {
      notifikasi.tampilkanAksi(teks);
      return;
    }
    // Layar yang dipasang tanpa BannerKabar (cuplikan, test): pesan maskot yang
    // sama di Overlay Navigator, tanpa antrean.
    final lapisan = _lapisan;
    if (lapisan == null || !lapisan.mounted) return;
    _hapus(_lepas);
    late final OverlayEntry entri;
    entri = OverlayEntry(
      builder: (_) => _PesanLepas(teks: teks, saatSelesai: () => _hapus(entri)),
    );
    _lepas = entri;
    lapisan.insert(entri);
  }

  /// 9-C14: menutup konfirmasi yang masih tampil, karena hal yang sama baru
  /// saja dibatalkan ("Sirkel disimpan" lalu dihapus lagi).
  void tutup() {
    _hapus(_lepas);
    final notifikasi = _notifikasi;
    final aksi = notifikasi?.aksiAktif;
    if (notifikasi != null && aksi != null) notifikasi.tutupAksi(aksi.nomor);
  }

  static void _hapus(OverlayEntry? entri) {
    if (entri == null || !identical(entri, _lepas)) return;
    _lepas = null;
    if (entri.mounted) entri.remove();
  }
}

/// Isi konfirmasi: satu kalimat; rautnya sudah menandakan berhasil.
class IsiPulauAksi extends StatelessWidget {
  const IsiPulauAksi(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    // widthFactor 1: kapsulnya selebar teksnya.
    child: Align(
      alignment: Alignment.centerLeft,
      widthFactor: 1,
      heightFactor: 1,
      child: BarisPesan(
        urutan: 0,
        child: Text(
          teks,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
    ),
  );
}

/// Konfirmasi yang berdiri sendiri di Overlay (lihat [PulauAksi.tampilkan]):
/// gerak & tempatnya sama dengan pesan BannerKabar, tanpa antrean.
class _PesanLepas extends StatefulWidget {
  const _PesanLepas({required this.teks, required this.saatSelesai});

  final String teks;
  final VoidCallback saatSelesai;

  @override
  State<_PesanLepas> createState() => _PesanLepasState();
}

class _PesanLepasState extends State<_PesanLepas>
    with TickerProviderStateMixin {
  static final _kendali = KendaliMaskot.bersama;

  late final GerakPesan _gerak = GerakPesan(this, saatTertutup: _selesai);
  Timer? _timer;
  bool _bermaskot = true;
  bool _keRumah = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    _bermaskot =
        (context.read<PengaturanProvider?>()?.maskot ?? true) &&
        !_kendali.tersembunyi;
    final dari = _tempatMaskot();
    if (_bermaskot) _kendali.keluar(this);
    _gerak.buka(dari, AppMotion.durasi(context, AppMotion.pulau));
    _timer = Timer(AppMotion.pulauAksi, _tutup);
  }

  /// Rumah maskot yang terlihat, atau tengah atas layar.
  Rect _tempatMaskot() {
    final rumah = _bermaskot ? _kendali.kotakRumah : null;
    _keRumah = rumah != null;
    return rumah ??
        LetakPesan.asalAtas(
          MediaQuery.sizeOf(context),
          MediaQuery.viewPaddingOf(context),
        );
  }

  void _tutup() => _gerak.tutup(
    _tempatMaskot(),
    AppMotion.durasi(context, AppMotion.pulauTutup),
  );

  void _selesai() {
    _kendali.pulang(this, memantul: _keRumah);
    if (mounted) widget.saatSelesai();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _kendali.pulang(this);
    _gerak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aman = MediaQuery.viewPaddingOf(context);
    return IgnorePointer(
      child: SusunanMaskot(
        gerak: _gerak,
        aman: aman,
        pesan: KapsulPesan(
          gerak: _gerak,
          aman: aman,
          bermaskot: _bermaskot,
          child: IsiPulauAksi(widget.teks),
        ),
        maskot: _bermaskot
            ? const MaskotSirkel(
                raut: RautMaskot.senang,
                rautAwal: RautMaskot.diam,
              )
            : null,
      ),
    );
  }
}
