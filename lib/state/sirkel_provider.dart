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

  /// 9-E1: sesi pengguna (diikuti atau dipandu) yang bertabrakan dengan sesi
  /// [mulai]–[mulai] + [durasi]; null bila aman (validator Buat Sirkel).
  Sirkel? cariBentrokJadwal(
    DateTime mulai,
    Duration durasi, {
    String? kecualiId,
  }) => DummyData.cariBentrokJadwal(mulai, durasi, kecualiId: kecualiId);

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
      // 9-C1: gabung sudah diberi umpan balik dialog, jadi tanpa banner.
      tampilkanBanner: false,
    );
    notifyListeners();
    return hasil;
  }

  /// Keluar dari sirkel. 9-E1: ditolak bila sesi sudah dimulai, pengguna
  /// mentornya, atau belum bergabung; hasilnya dipakai UI untuk memberi pesan.
  HasilKeluar keluar(String id, {DateTime? sekarang}) {
    final hasil = DummyData.keluarSirkel(id, sekarang: sekarang);
    if (hasil != HasilKeluar.berhasil) return hasil;
    notifyListeners();
    // Pengingat sesi terdekat bisa berganti setelah keluar (aksi pengguna,
    // jadi tanpa banner, 9-C1).
    notifikasi?.segarkan(tampilkanBanner: false);
    return hasil;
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
      // 9-C1: laporan sudah diberi umpan balik SnackBar.
      tampilkanBanner: false,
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
  /// 9-E1: mengembalikan [HasilTerbit]; notifikasi & notifyListeners hanya
  /// bila berhasil, jadi penolakan tidak pernah terlihat seperti sukses.
  HasilTerbit tambahSirkel({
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
    final hasil = DummyData.tambahSirkel(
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
    final id = hasil.id;
    if (id == null) return hasil;
    notifikasi?.tambah(
      teks: 'Sirkel **$judul** berhasil diterbitkan.',
      jenis: JenisNotifikasi.diterima,
      gambar: cover,
      sirkelId: id,
      // 9-C1: terbit sudah diberi umpan balik SnackBar.
      tampilkanBanner: false,
    );
    notifyListeners();
    return hasil;
  }
}
