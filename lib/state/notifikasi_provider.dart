import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/notifikasi.dart';
import '../data/models/pesan_singkat.dart';
import 'pengaturan_provider.dart';

/// State global notifikasi pengguna aktif: daftar, jumlah belum dibaca (badge),
/// tandai dibaca, tambah notifikasi (dipanggil provider lain), dan 9-C1:
/// antrean kabar baru yang disampaikan maskot (BannerKabar).
class NotifikasiProvider extends ChangeNotifier {
  NotifikasiProvider() {
    aturUlangKabar();
  }

  PengaturanProvider? _pengaturan;

  // ---------------- Kabar masuk (9-C1) ----------------
  /// Banyak kabar paling banyak di antrean banner.
  static const maksKabar = 3;

  /// Kunci notifikasi yang sudah pernah terlihat sejak pengguna masuk.
  final Set<String> _terlihat = {};

  /// Akun pemilik [_terlihat]; berganti akun → kunci dihitung ulang.
  String? _akunTerlihat;
  final List<Notifikasi> _antrean = [];

  /// 9-C26: id kabar di antrean yang muncul karena aksi pengguna.
  final Set<String> _karenaAksi = {};
  bool _layarNotifikasiTerbuka = false;

  /// true selama layar Notifikasi terbuka.
  bool get layarNotifikasiTerbuka => _layarNotifikasiTerbuka;

  /// 9-R2: banyak penahan banner yang aktif (lihat [tahanKabar]).
  int _penahan = 0;

  /// Kabar yang sedang ditampilkan banner; null bila antrean kosong atau
  /// banner sedang ditahan (9-R2).
  Notifikasi? get kabarAktif =>
      _penahan > 0 || _antrean.isEmpty ? null : _antrean.first;

  /// 9-C26: true bila kabar [id] akibat aksi pengguna (lencana dari menyimpan
  /// materi), jadi ia menunggu konfirmasi aksinya selesai tampil.
  bool kabarKarenaAksi(String id) => _karenaAksi.contains(id);

  /// true selama banner ditahan (mis. dialog gabung terbuka).
  bool get kabarDitahan => _penahan > 0;

  /// 9-R2: menahan banner selama sebuah dialog momen puncak terbuka (dialog
  /// gabung). Kabar baru tetap masuk antrean dan tampil setelah
  /// [lepasKabar], jadi banner tidak menimpa dialog. Setiap panggilan wajib
  /// dipasangkan dengan [lepasKabar] (pakai try/finally).
  void tahanKabar() {
    _penahan++;
    // Banner yang sedang tampil disembunyikan dulu (tampil lagi setelah lepas).
    if (_penahan == 1 && _antrean.isNotEmpty) notifyListeners();
  }

  /// Melepas satu penahan; bila tidak ada penahan lagi, antrean tampil.
  void lepasKabar() {
    if (_penahan == 0) return;
    _penahan--;
    if (_penahan == 0 && _antrean.isNotEmpty) notifyListeners();
  }

  /// Jumlah kabar di antrean (termasuk [kabarAktif]).
  int get jumlahKabar => _antrean.length;

  /// Kunci kemunculan: pengingat sesi memakai id tetap, jadi sirkelnya ikut
  /// dihitung (pengingat untuk sesi lain = kabar baru).
  static String _kunci(Notifikasi n) =>
      n.id == DummyData.idPengingatSesi ? '${n.id}@${n.sirkelId}' : n.id;

  /// Notifikasi yang ADA saat masuk/ganti akun dianggap sudah terlihat dan
  /// tidak dimunculkan sebagai banner. Dipanggil AuthProvider saat masuk/daftar.
  void aturUlangKabar() {
    _akunTerlihat = DummyData.penggunaAktif.id;
    _terlihat
      ..clear()
      ..addAll(DummyData.notifikasi.map(_kunci));
    _antrean.clear();
    _karenaAksi.clear();
    _aksi = null;
  }

  /// Mencatat notifikasi yang belum pernah terlihat. Bila [tampilkan] dan masih
  /// belum dibaca, notifikasi masuk antrean banner (maks [maksKabar]), kecuali
  /// saat layar Notifikasi terbuka (kabarnya langsung terlihat di daftar).
  void _periksaKabar({required bool tampilkan}) {
    if (DummyData.penggunaAktif.id != _akunTerlihat) {
      aturUlangKabar();
      return;
    }
    final daftar = DummyData.notifikasi;
    for (final n in daftar) {
      final baru = _terlihat.add(_kunci(n));
      if (baru &&
          tampilkan &&
          n.belumDibaca &&
          !_layarNotifikasiTerbuka &&
          _antrean.length < maksKabar) {
        _antrean.add(n);
      }
    }
    // Kabar yang sudah dibaca di tempat lain tidak perlu ditampilkan lagi.
    final belumDibaca = {
      for (final n in daftar)
        if (n.belumDibaca) n.id,
    };
    _antrean.removeWhere((n) => !belumDibaca.contains(n.id));
    _karenaAksi.removeWhere((id) => !_antrean.any((n) => n.id == id));
  }

  // ---------------- Pulau aksi (9-C9) ----------------
  // Konfirmasi singkat ("Sirkel disimpan") dari maskot yang sama dengan kabar.
  // Bukan notifikasi: tidak masuk daftar dan tidak menambah badge.
  int _nomorAksi = 0;
  ({int nomor, String teks, bool hati})? _aksi;

  /// true selama BannerKabar terpasang (diatur olehnya); bila false,
  /// PulauAksi menampilkan konfirmasinya sendiri di Overlay.
  bool pulauTerpasang = false;

  /// Konfirmasi yang menunggu atau sedang tampil; hanya satu (yang terbaru).
  ({int nomor, String teks, bool hati})? get aksiAktif => _aksi;

  /// 9-R16: [hati] = maskotnya menyampaikannya dengan tanda hati (disimpan).
  void tampilkanAksi(String teks, {bool hati = false}) {
    _aksi = (nomor: ++_nomorAksi, teks: teks, hati: hati);
    notifyListeners();
  }

  /// Dipanggil setelah konfirmasi [nomor] selesai tampil; diabaikan bila sudah
  /// diganti yang lebih baru.
  void tutupAksi(int nomor) {
    if (_aksi?.nomor != nomor) return;
    _aksi = null;
    notifyListeners();
  }

  /// Menutup kabar aktif (habis waktu, digeser, atau diketuk); antrean maju.
  void tutupKabar() {
    if (_antrean.isEmpty) return;
    _karenaAksi.remove(_antrean.removeAt(0).id);
    notifyListeners();
  }

  /// Dipanggil layar Notifikasi saat dibuka (true) dan ditutup (false). Saat
  /// terbuka antrean dikosongkan dan kabar baru tidak dimunculkan sebagai banner.
  void aturLayarNotifikasi({required bool terbuka}) {
    _layarNotifikasiTerbuka = terbuka;
    if (terbuka && _antrean.isNotEmpty) {
      _antrean.clear();
      _karenaAksi.clear();
      notifyListeners();
    }
  }

  /// Diisi ChangeNotifierProxyProvider. Switch & Slider pengingat di Pengaturan
  /// langsung mengubah pengingat sesi (muncul/tidak, dan teks menitnya).
  set pengaturan(PengaturanProvider? baru) {
    if (identical(baru, _pengaturan)) return;
    _pengaturan?.removeListener(_pengaturanBerubah);
    _pengaturan = baru;
    baru?.addListener(_pengaturanBerubah);
    _terapkanPengaturan();
  }

  void _terapkanPengaturan() {
    final p = _pengaturan;
    if (p == null) return;
    DummyData.aturPengingat(aktif: p.notifikasiAktif, menit: p.pengingatMenit);
  }

  // Dipanggil saat pengguna mengubah Pengaturan (di luar fase build). Pengingat
  // yang muncul karena Switch dinyalakan adalah gema aksi pengguna: tanpa banner.
  void _pengaturanBerubah() {
    _terapkanPengaturan();
    _periksaKabar(tampilkan: false);
    notifyListeners();
  }

  @override
  void dispose() {
    _pengaturan?.removeListener(_pengaturanBerubah);
    super.dispose();
  }

  /// Daftar notifikasi terbaru (pengingat sesi dan kabar mentor dihitung saat dibaca).
  List<Notifikasi> get daftar => DummyData.notifikasi;

  int get jumlahBelumDibaca => DummyData.jumlahNotifikasiBelumDibaca;

  bool get adaBelumDibaca => jumlahBelumDibaca > 0;

  void tandaiDibaca(String id) {
    DummyData.tandaiNotifikasiDibaca(id);
    _periksaKabar(tampilkan: false);
    notifyListeners();
  }

  void tandaiSemuaDibaca() {
    DummyData.tandaiSemuaNotifikasiDibaca();
    _periksaKabar(tampilkan: false);
    notifyListeners();
  }

  /// Menambah notifikasi baru di urutan teratas (belum dibaca). [teks] untuk
  /// layar Notifikasi, [pesan] untuk maskot (9-E13).
  ///
  /// 9-C1: [tampilkanBanner] false untuk gema aksi pengguna yang SUDAH diberi
  /// umpan balik saat itu (dialog gabung, SnackBar terbit/laporan/lepas,
  /// halaman hasil pengajuan). Notifikasi turunan yang ikut muncul karena aksi
  /// yang sama (misalnya pengingat sesi baru) juga tidak dimunculkan.
  ///
  /// 9-C26: [karenaAksi] true untuk kabar yang diakibatkan aksi pengguna dan
  /// konfirmasinya tampil di pulau aksi: sebabnya disampaikan dulu.
  void tambah({
    required String teks,
    required PesanSingkat pesan,
    required JenisNotifikasi jenis,
    String? gambar,
    String? sirkelId,
    bool tampilkanBanner = true,
    bool karenaAksi = false,
  }) {
    DummyData.tambahNotifikasi(
      teks: teks,
      pesan: pesan,
      jenis: jenis,
      gambar: gambar,
      sirkelId: sirkelId,
    );
    final sebelumnya = {for (final n in _antrean) n.id};
    _periksaKabar(tampilkan: tampilkanBanner);
    if (karenaAksi) {
      _karenaAksi.addAll([
        for (final n in _antrean)
          if (!sebelumnya.contains(n.id) && n.jenis == jenis) n.id,
      ]);
    }
    notifyListeners();
  }

  /// Memberi tahu layar bahwa notifikasi turunan (pengingat sesi, kabar mentor
  /// disetujui) mungkin berubah, misalnya setelah keluar sirkel atau ganti akun.
  /// 9-C1: kabar turunan yang baru muncul masuk antrean banner, kecuali
  /// [tampilkanBanner] false (perubahan karena aksi pengguna, misalnya keluar).
  void segarkan({bool tampilkanBanner = true}) {
    _periksaKabar(tampilkan: tampilkanBanner);
    notifyListeners();
  }
}
