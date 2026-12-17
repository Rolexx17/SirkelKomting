import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/akun.dart';
import '../data/models/app_user.dart';
import '../data/models/data_akademik.dart';
import '../data/models/notifikasi.dart';
import '../data/models/pengajuan_mentor.dart';
import 'notifikasi_provider.dart';

/// State global akun: pengguna aktif (null = belum masuk), masuk/daftar/keluar,
/// profil, kata sandi, dan status mentor.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    bool sudahMasuk = false,
    this.jedaProses = const Duration(milliseconds: 800),
    this.pantauPeninjauan = false,
  }) : _masuk = sudahMasuk {
    if (sudahMasuk) _jadwalkanPeninjauan();
  }

  /// Lama simulasi proses ke server saat masuk/daftar.
  final Duration jedaProses;

  /// true (dipasang ProviderAplikasi): setelah pengajuan mentor, satu Timer
  /// dijadwalkan sampai saat persetujuan lalu memanggil [segarkan], sehingga
  /// Profil, badge lonceng, dan tombol Buat sirkel berubah tepat waktu tanpa
  /// menunggu layar dibangun ulang. Objek uji tanpa widget memakai false agar
  /// tidak meninggalkan Timer.
  final bool pantauPeninjauan;

  /// Timer persetujuan pengajuan mentor; null bila tidak ada yang ditunggu.
  Timer? _timerPeninjauan;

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
      // Ganti akun: Timer akun lama dibatalkan; bila pengajuan akun ini masih
      // menunggu, sisa waktunya dijadwalkan ulang.
      _jadwalkanPeninjauan();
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
      _batalkanPeninjauan();
      notifikasi?.segarkan();
    }
    _selesaiProses();
    return hasil;
  }

  void keluar() {
    _batalkanPeninjauan();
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

  /// IPK minimal syarat umum mentor (selain semester minimal di DummyData).
  static const ipkMinimalMentor = 3.0;

  /// Syarat umum mentor (dicek di tahap 1 pengajuan): semester ≥ 3 dan IPK ≥ 3,00.
  bool memenuhiSyaratUmumMentor({DateTime? sekarang}) {
    final data = DummyData.akademikAktif(sekarang: sekarang);
    return data.semester >= DummyData.semesterMinimalMentor &&
        data.ipk >= ipkMinimalMentor;
  }

  /// Data pengajuan mentor per akun (id pengguna → data).
  final Map<String, PengajuanMentor> _pengajuan = {};

  /// Data pengajuan mentor pengguna aktif; null bila belum pernah mengirim data.
  PengajuanMentor? get pengajuanMentor =>
      _pengajuan[DummyData.penggunaAktif.id];

  /// Menyimpan data tahap 1 pengajuan mentor (ketersediaan, mode, alasan, transkrip).
  void simpanDataPengajuan(PengajuanMentor data) {
    _pengajuan[DummyData.penggunaAktif.id] = data;
    notifyListeners();
  }

  StatusMentor get statusMentor => DummyData.statusMentor;

  /// Mata kuliah yang boleh dibimbing pengguna aktif (kosong bila belum mentor).
  List<String> get mataKuliahTerverifikasi => DummyData.mataKuliahMentorAktif;

  /// Mengajukan diri menjadi mentor (tahap 2) lalu menambah notifikasi "sedang
  /// diverifikasi". Mata kuliah yang lolos ikut disimpan di data pengajuan.
  /// Mengembalikan true bila pengajuan diterima (status menjadi menunggu).
  bool ajukanMentor(List<String> mataKuliah, {DateTime? sekarang}) {
    final diajukan = DummyData.ajukanMentor(
      mataKuliah: mataKuliah,
      sekarang: sekarang,
    );
    if (diajukan.isEmpty) return false;
    final id = DummyData.penggunaAktif.id;
    final data = _pengajuan[id];
    if (data != null) _pengajuan[id] = data.copyWith(mataKuliah: diajukan);
    notifikasi?.tambah(
      teks:
          'Pengajuan mentor untuk ${diajukan.length} mata kuliah sedang diverifikasi.',
      jenis: JenisNotifikasi.mentor,
    );
    _jadwalkanPeninjauan();
    notifyListeners();
    return true;
  }

  /// Dipanggil saat status yang dihitung dari waktu (menunggu → mentor) berubah.
  void segarkan() {
    notifyListeners();
    notifikasi?.segarkan();
  }

  /// Menjadwalkan satu Timer sampai pengajuan mentor pengguna aktif disetujui
  /// (sisa dari [DummyData.lamaPeninjauanMentor]). Timer lama selalu dibatalkan.
  void _jadwalkanPeninjauan() {
    _batalkanPeninjauan();
    if (!pantauPeninjauan) return;
    final sisa = DummyData.sisaPeninjauanMentor(DateTime.now());
    final diajukan = DummyData.waktuPengajuanMentor;
    if (sisa == null || diajukan == null) return;
    final userId = DummyData.penggunaAktif.id;
    _timerPeninjauan = Timer(sisa.isNegative ? Duration.zero : sisa, () {
      _timerPeninjauan = null;
      DummyData.selesaikanPeninjauanMentor(userId, diajukan);
      segarkan();
    });
  }

  void _batalkanPeninjauan() {
    _timerPeninjauan?.cancel();
    _timerPeninjauan = null;
  }

  @override
  void dispose() {
    _batalkanPeninjauan();
    super.dispose();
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
