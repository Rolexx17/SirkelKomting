import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/notifikasi.dart';
import '../data/models/sesi.dart';
import '../data/models/sirkel.dart';
import 'notifikasi_provider.dart';

/// State global sirkel: daftar (mendatang/selesai/diikuti), gabung/keluar,
/// simpanan, laporan, riwayat pencarian, dan sirkel buatan mentor.
class SirkelProvider extends ChangeNotifier {
  SirkelProvider({this.notifikasi});

  /// Diisi ChangeNotifierProxyProvider; dipakai untuk notifikasi gabung/laporan/terbit.
  NotifikasiProvider? notifikasi;

  List<Sirkel> get semua => DummyData.semuaSirkel;

  /// Sirkel yang belum selesai, urut dari yang paling dekat.
  List<Sirkel> mendatang([DateTime? sekarang]) =>
      DummyData.sirkelMendatang(sekarang);

  /// Sirkel yang sudah selesai, yang terbaru di atas.
  List<Sirkel> selesai([DateTime? sekarang]) =>
      DummyData.sirkelSelesai(sekarang);

  /// Sirkel yang diikuti pengguna aktif (peserta atau mentor).
  List<Sirkel> get diikuti => DummyData.sirkelDiikuti;

  List<Sesi> jadwal([DateTime? sekarang]) => DummyData.jadwalPengguna(sekarang);

  List<Sesi> riwayat([DateTime? sekarang]) =>
      DummyData.riwayatPengguna(sekarang);

  Sirkel? cari(String id) => DummyData.cariSirkel(id);

  bool sudahGabung(String id) => DummyData.sudahGabung(id);

  bool adalahMentor(String id) => DummyData.adalahMentorSirkel(id);

  Sirkel? cariBentrok(Sirkel target) => DummyData.cariBentrok(target);

  /// Bergabung ke sirkel; ditolak bila penuh, bentrok, sudah lewat, atau sudah ikut.
  HasilGabung gabung(String id, {DateTime? sekarang}) {
    final hasil = DummyData.gabung(id, sekarang: sekarang);
    if (hasil != HasilGabung.berhasil) return hasil;
    final sirkel = cari(id)!;
    notifikasi?.tambah(
      teks:
          'Kamu bergabung ke sirkel **${sirkel.mataKuliah} · ${sirkel.judul}**.',
      jenis: JenisNotifikasi.diterima,
      gambar: sirkel.cover,
      sirkelId: id,
    );
    notifyListeners();
    return hasil;
  }

  void keluar(String id) {
    DummyData.keluarSirkel(id);
    notifyListeners();
    // Pengingat sesi terdekat bisa berganti setelah keluar.
    notifikasi?.segarkan();
  }

  // ---------------- Simpanan ----------------
  bool disimpan(String id) => DummyData.sirkelDisimpan(id);

  void toggleSimpan(String id) {
    DummyData.toggleSimpanSirkel(id);
    notifyListeners();
  }

  /// Sirkel yang disimpan, yang terakhir disimpan paling atas.
  List<Sirkel> get tersimpan => DummyData.sirkelTersimpan;

  List<String> get idTersimpan => DummyData.idSirkelDisimpan;

  void aturTersimpan(List<String> ids) {
    DummyData.aturSirkelDisimpan(ids);
    notifyListeners();
  }

  // ---------------- Laporan & penilaian ----------------
  void laporkan({
    required String sirkelId,
    required String alasan,
    String komentar = '',
  }) {
    final sirkel = cari(sirkelId);
    if (sirkel == null) return;
    DummyData.laporkanSirkel(
      sirkelId: sirkelId,
      alasan: alasan,
      komentar: komentar,
    );
    notifikasi?.tambah(
      teks:
          'Laporanmu tentang sirkel **${sirkel.mataKuliah} · ${sirkel.judul}** '
          'sudah diterima dan akan ditinjau.',
      jenis: JenisNotifikasi.diterima,
      gambar: sirkel.cover,
      sirkelId: sirkelId,
    );
    notifyListeners();
  }

  /// Sesi selesai (7 hari terakhir) yang belum dinilai, yang terbaru di atas.
  List<Sesi> perluDinilai([DateTime? sekarang]) =>
      DummyData.sesiPerluDinilaiSejak(sekarang ?? DateTime.now());

  /// Bintang yang diberikan pengguna untuk [sesi]; null bila belum dinilai.
  int? bintangSesi(Sesi sesi) => DummyData.bintangSesi(sesi);

  void beriPenilaian({
    required Sesi sesi,
    required int bintang,
    String komentar = '',
  }) {
    DummyData.beriPenilaian(sesi: sesi, bintang: bintang, komentar: komentar);
    notifyListeners();
  }

  // ---------------- Riwayat pencarian Jelajah ----------------
  List<String> get riwayatPencarian => DummyData.riwayatPencarian;

  void aturRiwayatPencarian(List<String> daftar) {
    DummyData.aturRiwayatPencarian(daftar);
    notifyListeners();
  }

  // ---------------- Sirkel buatan mentor ----------------
  /// Menerbitkan sirkel baru (hanya mentor terverifikasi untuk [mataKuliah]).
  /// Mengembalikan id barunya, atau string kosong bila ditolak.
  String tambahSirkel({
    required String mataKuliah,
    required String judul,
    required String deskripsi,
    required ModeBelajar mode,
    required String lokasi,
    required DateTime waktuMulai,
    Duration durasi = Sesi.durasiBawaan,
    required int kuota,
    required String cover,
  }) {
    final id = DummyData.tambahSirkel(
      mataKuliah: mataKuliah,
      judul: judul,
      deskripsi: deskripsi,
      mode: mode,
      lokasi: lokasi,
      waktuMulai: waktuMulai,
      durasi: durasi,
      kuota: kuota,
      cover: cover,
    );
    if (id.isEmpty) return id;
    notifikasi?.tambah(
      teks: 'Sirkel **$judul** berhasil diterbitkan.',
      jenis: JenisNotifikasi.diterima,
      gambar: cover,
      sirkelId: id,
    );
    notifyListeners();
    return id;
  }
}
