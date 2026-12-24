import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/app_user.dart';
import '../data/models/notifikasi.dart';
import '../data/models/pesan_singkat.dart';
import '../data/models/sesi.dart';
import '../data/models/sirkel.dart';
import 'auth_provider.dart';
import 'notifikasi_provider.dart';

/// State global sirkel: daftar (mendatang/selesai/diikuti), gabung/keluar,
/// simpanan, laporan, riwayat pencarian, dan sirkel buatan mentor.
class SirkelProvider extends ChangeNotifier {
  SirkelProvider({this.notifikasi});

  /// Diisi ChangeNotifierProxyProvider; dipakai untuk notifikasi gabung/laporan/terbit.
  NotifikasiProvider? notifikasi;

  AuthProvider? _auth;
  AppUser? _pengguna;

  /// Diisi ChangeNotifierProxyProvider. 9-R24: nama atau avatar pengguna aktif
  /// berubah → kartu, daftar anggota, dan kursi yang memuatnya ikut dibangun
  /// ulang. Datanya sendiri sudah diganti lewat id di DummyData.
  set auth(AuthProvider? baru) {
    if (identical(baru, _auth)) return;
    _auth?.removeListener(_penggunaBerubah);
    _auth = baru;
    _pengguna = baru?.pengguna;
    baru?.addListener(_penggunaBerubah);
  }

  void _penggunaBerubah() {
    final lama = _pengguna;
    final baru = _pengguna = _auth?.pengguna;
    // Ganti akun membangun ulang semuanya lewat halamannya sendiri.
    if (lama == null || lama.id != baru?.id || identical(lama, baru)) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth?.removeListener(_penggunaBerubah);
    super.dispose();
  }

  List<Sirkel> get semua => DummyData.semuaSirkel;

  /// Sirkel yang belum selesai, urut dari yang paling dekat.
  List<Sirkel> mendatang([DateTime? sekarang]) =>
      DummyData.sirkelMendatang(sekarang);

  /// Sirkel yang sudah selesai, yang terbaru di atas.
  List<Sirkel> selesai([DateTime? sekarang]) =>
      DummyData.sirkelSelesai(sekarang);

  /// Sirkel yang diikuti pengguna aktif (peserta atau mentor).
  List<Sirkel> get diikuti => DummyData.sirkelDiikuti;

  /// 9-E3: sirkel dibatalkan yang pernah diikuti pengguna (tab Riwayat).
  List<Sirkel> get dibatalkanDiikuti => DummyData.sirkelDibatalkanDiikuti;

  /// 9-E3: jumlah sesi selesai & jam belajar minggu ini (Beranda, 9-C3).
  ({int sesi, double jam}) ringkasanMingguIni([DateTime? sekarang]) =>
      DummyData.ringkasanMingguIniSejak(sekarang ?? DateTime.now());

  /// 9-E3: banyak sirkel belum selesai yang dipandu [userId] (Profil, 9-R3).
  int jumlahDipanduMendatang(String userId) =>
      DummyData.jumlahSirkelDipanduMendatang(userId);

  List<Sesi> jadwal([DateTime? sekarang]) => DummyData.jadwalPengguna(sekarang);

  List<Sesi> riwayat([DateTime? sekarang]) =>
      DummyData.riwayatPengguna(sekarang);

  Sirkel? cari(String id) => DummyData.cariSirkel(id);

  /// 9-J7: tarik-untuk-segarkan. Data ada di memori, jadi cukup membaca ulang
  /// (status waktu seperti "Sedang berlangsung" dihitung dari jam sekarang).
  void segarkan() => notifyListeners();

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
      pesan: PesanSingkat.gabung(sirkel.judul),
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
      pesan: PesanSingkat.laporanDiterima(sirkel.judul),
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

  /// Menyimpan penilaian; false bila ditolak (mis. sirkel dibatalkan, 9-E3).
  bool beriPenilaian({
    required Sesi sesi,
    required int bintang,
    String komentar = '',
  }) {
    final berhasil = DummyData.beriPenilaian(
      sesi: sesi,
      bintang: bintang,
      komentar: komentar,
    );
    if (berhasil) notifyListeners();
    return berhasil;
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
      pesan: PesanSingkat.terbit(judul),
      jenis: JenisNotifikasi.diterima,
      gambar: cover,
      sirkelId: id,
      // 9-C1: terbit sudah diberi umpan balik SnackBar.
      tampilkanBanner: false,
    );
    notifyListeners();
    return hasil;
  }

  // ---------------- Urus sirkel oleh mentor (9-E3) ----------------
  /// Mengubah sirkel milik mentor (lihat [DummyData.ubahSirkel]). Mata kuliah
  /// tidak bisa diubah. Anggota dikabari di data akunnya bila jadwal berubah;
  /// mentor diberi umpan balik SnackBar oleh layar, jadi tanpa notifikasi gema.
  HasilUbah ubahSirkel(
    String id, {
    String? judul,
    String? deskripsi,
    ModeBelajar? mode,
    String? lokasi,
    DateTime? waktuMulai,
    Duration? durasi,
    int? kuota,
    String? cover,
  }) {
    final hasil = DummyData.ubahSirkel(
      id,
      judul: judul,
      deskripsi: deskripsi,
      mode: mode,
      lokasi: lokasi,
      waktuMulai: waktuMulai,
      durasi: durasi,
      kuota: kuota,
      cover: cover,
    );
    if (!hasil.berhasil) return hasil;
    notifyListeners();
    // Pengingat sesi terdekat bisa berganti setelah jadwal berubah (aksi
    // pengguna, jadi tanpa banner).
    notifikasi?.segarkan(tampilkanBanner: false);
    return hasil;
  }

  /// Membatalkan sirkel milik mentor: sirkel ditandai dibatalkan, anggota
  /// dikabari di data akunnya, dan mentor mendapat notifikasi gema (tanpa
  /// banner karena layar sudah memberi SnackBar).
  HasilBatal batalkanSirkel(String id) {
    final hasil = DummyData.batalkanSirkel(id);
    if (hasil != HasilBatal.berhasil) return hasil;
    final sirkel = cari(id)!;
    notifikasi?.tambah(
      teks: 'Sirkel **${sirkel.judul}** dibatalkan. Anggota sudah dikabari.',
      pesan: PesanSingkat.dibatalkan(sirkel.judul),
      jenis: JenisNotifikasi.jadwal,
      gambar: sirkel.cover,
      sirkelId: id,
      tampilkanBanner: false,
    );
    notifyListeners();
    return hasil;
  }
}
