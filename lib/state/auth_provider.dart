import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/akun.dart';
import '../data/models/app_user.dart';
import '../data/models/data_akademik.dart';
import '../data/models/notifikasi.dart';
import 'notifikasi_provider.dart';

/// State global akun: pengguna aktif (null = belum masuk), masuk/daftar/keluar,
/// profil, kata sandi, dan status mentor.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    bool sudahMasuk = false,
    this.jedaProses = const Duration(milliseconds: 800),
  }) : _masuk = sudahMasuk;

  /// Lama simulasi proses ke server saat masuk/daftar.
  final Duration jedaProses;

  /// Diisi ChangeNotifierProxyProvider; dipakai untuk kabar pengajuan mentor.
  NotifikasiProvider? notifikasi;

  bool _masuk;
  bool _memproses = false;
  bool _akunBaru = false;

  /// Pengguna yang sedang masuk; null bila belum masuk.
  AppUser? get pengguna => _masuk ? DummyData.penggunaAktif : null;
  bool get sudahMasuk => _masuk;

  /// true selama simulasi masuk/daftar berjalan (tombol menampilkan spinner).
  bool get memproses => _memproses;

  /// true setelah daftar akun berhasil (dipakai tur pengenalan).
  bool get akunBaru => _akunBaru;

  Future<HasilMasuk> masuk(String email, String kataSandi) async {
    _mulaiProses();
    await Future<void>.delayed(jedaProses);
    final hasil = DummyData.masuk(email, kataSandi);
    if (hasil == HasilMasuk.berhasil) {
      _masuk = true;
      _akunBaru = false;
      notifikasi?.segarkan();
    }
    _selesaiProses();
    return hasil;
  }

  Future<HasilDaftar> daftar({
    required String nama,
    required String nim,
    required String email,
    required String kataSandi,
  }) async {
    _mulaiProses();
    await Future<void>.delayed(jedaProses);
    final hasil = DummyData.daftarAkun(
      nama: nama,
      nim: nim,
      email: email,
      kataSandi: kataSandi,
    );
    if (hasil == HasilDaftar.berhasil) {
      _masuk = true;
      _akunBaru = true;
      notifikasi?.segarkan();
    }
    _selesaiProses();
    return hasil;
  }

  void keluar() {
    _masuk = false;
    _akunBaru = false;
    notifyListeners();
  }

  /// Menandai tur pengenalan akun baru sudah selesai.
  void selesaiTur() {
    if (!_akunBaru) return;
    _akunBaru = false;
    notifyListeners();
  }

  void ubahNama(String nama) {
    DummyData.ubahProfil(nama: nama);
    notifyListeners();
  }

  bool cocokKataSandi(String kataSandi) => DummyData.cocokKataSandi(kataSandi);

  bool ubahKataSandi({required String lama, required String baru}) {
    final berhasil = DummyData.ubahKataSandi(lama: lama, baru: baru);
    if (berhasil) notifyListeners();
    return berhasil;
  }

  // ---------------- Akademik & mentor ----------------
  DataAkademik get akademik => DummyData.akademikAktif();

  StatusMentor get statusMentor => DummyData.statusMentor;

  /// Mata kuliah yang boleh dibimbing pengguna aktif (kosong bila belum mentor).
  List<String> get mataKuliahTerverifikasi => DummyData.mataKuliahMentorAktif;

  /// Mengajukan diri menjadi mentor lalu menambah notifikasi "sedang diverifikasi".
  void ajukanMentor(List<String> mataKuliah, {DateTime? sekarang}) {
    final diajukan = DummyData.ajukanMentor(
      mataKuliah: mataKuliah,
      sekarang: sekarang,
    );
    if (diajukan.isEmpty) return;
    notifikasi?.tambah(
      teks:
          'Pengajuan mentor untuk ${diajukan.length} mata kuliah sedang diverifikasi.',
      jenis: JenisNotifikasi.mentor,
    );
    notifyListeners();
  }

  /// Dipanggil saat status yang dihitung dari waktu (menunggu → mentor) berubah.
  void segarkan() {
    notifyListeners();
    notifikasi?.segarkan();
  }

  void _mulaiProses() {
    _memproses = true;
    notifyListeners();
  }

  void _selesaiProses() {
    _memproses = false;
    notifyListeners();
  }
}
