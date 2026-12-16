import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/notifikasi.dart';

/// State global notifikasi pengguna aktif: daftar, jumlah belum dibaca (badge),
/// tandai dibaca, dan tambah notifikasi (dipanggil provider lain).
class NotifikasiProvider extends ChangeNotifier {
  /// Daftar notifikasi terbaru (pengingat sesi dan kabar mentor dihitung saat dibaca).
  List<Notifikasi> get daftar => DummyData.notifikasi;

  int get jumlahBelumDibaca => DummyData.jumlahNotifikasiBelumDibaca;

  bool get adaBelumDibaca => jumlahBelumDibaca > 0;

  void tandaiDibaca(String id) {
    DummyData.tandaiNotifikasiDibaca(id);
    notifyListeners();
  }

  void tandaiSemuaDibaca() {
    DummyData.tandaiSemuaNotifikasiDibaca();
    notifyListeners();
  }

  /// Menambah notifikasi baru di urutan teratas (belum dibaca).
  void tambah({
    required String teks,
    required JenisNotifikasi jenis,
    String? gambar,
    String? sirkelId,
  }) {
    DummyData.tambahNotifikasi(
      teks: teks,
      jenis: jenis,
      gambar: gambar,
      sirkelId: sirkelId,
    );
    notifyListeners();
  }

  /// Memberi tahu layar bahwa notifikasi turunan (pengingat sesi, kabar mentor
  /// disetujui) mungkin berubah, misalnya setelah keluar sirkel atau ganti akun.
  void segarkan() => notifyListeners();
}
