import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_motion.dart';
import '../../state/notifikasi_provider.dart';
import '../../state/pengaturan_provider.dart';
import 'gerak_pesan.dart';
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
/// Tidak masuk daftar notifikasi dan tidak menambah badge. Kabar yang datang
/// sendiri didahulukan; konfirmasi menunggu, dan yang terbaru mengganti yang
/// lama. 9-C26: kabar yang diakibatkan aksi itu sendiri (lencana) menunggu
/// konfirmasinya.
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

  /// [hati] = dengan tanda hati di kepala maskotnya (9-R16).
  void tampilkan(String teks, {bool hati = false}) {
    final notifikasi = _notifikasi;
    if (notifikasi != null && notifikasi.pulauTerpasang) {
      notifikasi.tampilkanAksi(teks, hati: hati);
      return;
    }
    // Layar yang dipasang tanpa BannerKabar (cuplikan, test): pesan maskot yang
    // sama di Overlay Navigator, tanpa antrean.
    final lapisan = _lapisan;
    if (lapisan == null || !lapisan.mounted) return;
    _hapus(_lepas);
    late final OverlayEntry entri;
    entri = OverlayEntry(
      builder: (_) =>
          _PesanLepas(teks: teks, hati: hati, saatSelesai: () => _hapus(entri)),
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

/// Isi konfirmasi: satu kalimat. Dibacakan sebagai kabar, bukan tombol, karena
/// tidak punya tujuan.
class IsiPulauAksi extends StatelessWidget {
  const IsiPulauAksi(this.teks, {super.key, this.onTutup});

  final String teks;

  /// Menutupnya lewat pembaca layar.
  final VoidCallback? onTutup;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    onDismiss: onTutup,
    child: TeksPesan(inti: teks, maksBaris: 2),
  );
}

/// Konfirmasi yang berdiri sendiri di Overlay (lihat [PulauAksi.tampilkan]):
/// bahan, gerak, dan sentuhannya sama dengan pesan BannerKabar, tanpa antrean.
class _PesanLepas extends StatefulWidget {
  const _PesanLepas({
    required this.teks,
    required this.hati,
    required this.saatSelesai,
  });

  final String teks;
  final bool hati;
  final VoidCallback saatSelesai;

  @override
  State<_PesanLepas> createState() => _PesanLepasState();
}

class _PesanLepasState extends State<_PesanLepas>
    with TickerProviderStateMixin {
  static final _kendali = KendaliMaskot.bersama;

  late final GerakPesan _gerak = GerakPesan(this, saatTertutup: _selesai);
  late final WaktuPesan _waktu = WaktuPesan(_tutup);
  bool _dimulai = false;
  bool _bermaskot = true;
  bool _keRumah = false;
  bool _dilempar = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _gerak.langsung =
        AppMotion.durasi(context, AppMotion.pulau) == Duration.zero;
    if (MediaQuery.maybeAccessibleNavigationOf(context) ?? false) {
      _waktu.tahan(PenahanWaktu.pembacaLayar);
    } else {
      _waktu.lanjutkan(PenahanWaktu.pembacaLayar);
    }
    if (_dimulai) return;
    _dimulai = true;
    _bermaskot =
        (context.read<PengaturanProvider?>()?.maskot ?? true) &&
        !_kendali.tersembunyi;
    final dari = _tempatMaskot();
    final kapsul = _bermaskot ? AsalKapsul.kini() : null;
    if (_bermaskot) _kendali.keluar(this);
    final lama = AppMotion.durasi(
      context,
      GerakPesan.lamaBuka(kapsul: kapsul != null),
    );
    _gerak.buka(
      dari,
      lama,
      bermaskot: _bermaskot,
      kapsul: kapsul,
      jarakAtas: kapsul == null
          ? LetakPesan.jarakAtas
          : kapsul.kotak.top - MediaQuery.viewPaddingOf(context).top,
    );
    _kendali.aturPesan(_gerak);
    _waktu.mulai(AppMotion.pulauAksi + AppMotion.selisihMaskot(lama));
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

  void _tutup() => _pulang();

  /// 9-J24: kapsul judul yang sedang tampil → pesannya menyusut menjadi kapsul
  /// itu.
  void _pulang({bool dilempar = false}) {
    _waktu.batal();
    _dilempar = dilempar;
    final kapsul = _bermaskot ? AsalKapsul.kini() : null;
    _gerak.tutup(_tempatMaskot(), _lamaPulang(kapsul), kapsul: kapsul);
  }

  Duration _lamaPulang(AsalKapsul? kapsul) => AppMotion.durasi(
    context,
    GerakPesan.lamaTutup(kapsul: kapsul != null, dilempar: _dilempar),
  );

  void _lempar() => _pulang(dilempar: true);

  void _selesai() {
    _kendali
      ..aturPesan(null, lama: _gerak)
      ..pulang(this, memantul: _keRumah && !_gerak.pulangKeKapsul);
    if (mounted) widget.saatSelesai();
  }

  @override
  void dispose() {
    _waktu.batal();
    _kendali
      ..aturPesan(null, lama: _gerak)
      ..pulang(this);
    _gerak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aman = MediaQuery.viewPaddingOf(context);
    return SusunanMaskot(
      gerak: _gerak,
      aman: aman,
      raut: _bermaskot ? RautMaskot.senang : null,
      efek: widget.hati ? EfekMaskot.hati : null,
      pesan: SentuhPesan(
        gerak: _gerak,
        bermaskot: _bermaskot,
        saatDitekan: () => _waktu.tahan(PenahanWaktu.jari),
        saatDilepas: () =>
            _waktu.lanjutkan(PenahanWaktu.jari, minimal: _gerak.sisaDilepas),
        saatDitutup: _lempar,
        child: KapsulPesan(
          gerak: _gerak,
          aman: aman,
          bermaskot: _bermaskot,
          isi: IsiPesan(
            teks: IsiPulauAksi(widget.teks, onTutup: _lempar),
            ikon: const IkonPesan(),
          ),
        ),
      ),
    );
  }
}
