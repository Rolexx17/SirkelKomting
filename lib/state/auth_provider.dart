import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/akun.dart';
import '../data/models/app_user.dart';
import '../data/models/data_akademik.dart';
import '../data/models/notifikasi.dart';
import '../data/models/pesan_singkat.dart';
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
      // 9-C1: notifikasi yang sudah ada saat masuk tidak muncul sebagai banner.
      notifikasi
        ?..aturUlangKabar()
        ..segarkan();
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
      notifikasi
        ?..aturUlangKabar()
        ..segarkan();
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

  /// 7-C2: kartu "Baru di Sirkel?" di Beranda tampil untuk akun yang baru
  /// mendaftar SETELAH tur selesai, sampai ditutup atau Panduan dibuka.
  bool get tampilKartuPanduan =>
      _masuk && !_akunBaru && DummyData.kartuPanduanTampil;

  void tutupKartuPanduan() {
    if (!DummyData.kartuPanduanTampil) return;
    DummyData.tutupKartuPanduan();
    notifyListeners();
  }

  void ubahNama(String nama) {
    DummyData.ubahProfil(nama: nama);
    notifyListeners();
  }

  /// 9-R24: avatar baru untuk akun ini; kosong = inisial nama. Berubah di semua
  /// tempat ia tampil, juga di daftar anggota & kartu mentor (dicocokkan lewat id
  /// di DummyData; SirkelProvider ikut memberi tahu kartunya).
  void ubahAvatar(String avatar) {
    DummyData.ubahAvatar(avatar);
    notifyListeners();
  }

  /// Foto bawaan akun ini; kosong = tidak punya.
  String get fotoAsal => DummyData.fotoAsal;

  bool cocokKataSandi(String kataSandi) => DummyData.cocokKataSandi(kataSandi);

  bool ubahKataSandi({required String lama, required String baru}) {
    final berhasil = DummyData.ubahKataSandi(lama: lama, baru: baru);
    if (berhasil) notifyListeners();
    return berhasil;
  }

  // ---------------- Akademik & mentor ----------------
  DataAkademik get akademik => DummyData.akademikAktif();

  /// IPK minimal mentor (selain semester & nilai minimal di DummyData).
  static const ipkMinimalMentor = 3.0;

  /// 9-R23: syarat pengajuan mentor: semester ≥ 3, IPK ≥ 3,00, dan paling sedikit
  /// satu mata kuliah bernilai cukup. true = terpenuhi.
  static ({bool semester, bool ipk, bool nilai}) periksaSyaratMentor(
    DataAkademik data,
  ) => (
    semester: data.semester >= DummyData.semesterMinimalMentor,
    ipk: data.ipk >= ipkMinimalMentor,
    nilai: DummyData.jumlahNilaiMentor(data) > 0,
  );

  /// true bila semua syarat [periksaSyaratMentor] terpenuhi. Diperiksa saat
  /// halaman pengajuan dibuka, dan sekali lagi setelah "Kirim data".
  bool memenuhiSyaratMentor({DateTime? sekarang}) =>
      periksaSyaratMentor(DummyData.akademikAktif(sekarang: sekarang)) ==
      (semester: true, ipk: true, nilai: true);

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
  /// Tidak termasuk yang menunggu tinjauan atau dilepas (7-R3).
  List<String> get mataKuliahTerverifikasi => DummyData.mataKuliahMentorAktif;

  // ---------------- Kelola mata kuliah mentor (7-R3) ----------------
  /// Mata kuliah tambahan yang sedang menunggu tinjauan.
  List<String> get mataKuliahMenunggu => DummyData.mataKuliahMenungguTinjauan();

  /// Status [mataKuliah] bagi mentor aktif; null bila bukan mata kuliahnya.
  StatusMataKuliahMentor? statusMataKuliah(String mataKuliah) =>
      DummyData.statusMataKuliahMentor(mataKuliah);

  /// true bila mentor aktif masih memandu sirkel mendatang [mataKuliah].
  bool masihMemandu(String mataKuliah) =>
      DummyData.masihMemanduMataKuliah(mataKuliah);

  /// Teks notifikasi kelola mata kuliah (dipakai juga oleh test).
  static String teksPengajuanTambahan(int jumlah) =>
      'Pengajuan **$jumlah mata kuliah** sedang diverifikasi.';
  static String teksTambahanTerverifikasi(String mataKuliah) =>
      '**$mataKuliah** kini terverifikasi. Kamu bisa membuat sirkelnya.';
  static String teksBerhentiMemandu(String mataKuliah) =>
      'Kamu berhenti memandu **$mataKuliah**.';

  /// Mentor mengajukan mata kuliah tambahan; menunggu tinjauan
  /// [DummyData.lamaPeninjauanMentor] lalu terverifikasi. Mengembalikan true bila
  /// minimal satu mata kuliah diajukan.
  bool ajukanTambahanMentor(List<String> mataKuliah, {DateTime? sekarang}) {
    final diajukan = DummyData.ajukanTambahanMentor(
      mataKuliah: mataKuliah,
      sekarang: sekarang,
    );
    if (diajukan.isEmpty) return false;
    notifikasi?.tambah(
      teks: teksPengajuanTambahan(diajukan.length),
      pesan: PesanSingkat.tambahanDikirim(diajukan.length),
      jenis: JenisNotifikasi.mentor,
      // 9-C1: gema aksi pengguna (sudah ada umpan balik), tanpa banner.
      tampilkanBanner: false,
    );
    _jadwalkanPeninjauan();
    notifyListeners();
    return true;
  }

  /// Melepas mata kuliah terverifikasi; ditolak bila masih memandu sirkel
  /// mendatang mata kuliah itu.
  HasilLepasMataKuliah lepasMataKuliahMentor(
    String mataKuliah, {
    DateTime? sekarang,
  }) {
    final hasil = DummyData.lepasMataKuliahMentor(
      mataKuliah,
      sekarang: sekarang,
    );
    if (hasil == HasilLepasMataKuliah.berhasil) {
      notifikasi?.tambah(
        teks: teksBerhentiMemandu(mataKuliah),
        pesan: PesanSingkat.berhentiMemandu(mataKuliah),
        jenis: JenisNotifikasi.mentor,
        tampilkanBanner: false,
      );
      notifyListeners();
    }
    return hasil;
  }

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
      pesan: PesanSingkat.pengajuanDikirim(diajukan.length),
      jenis: JenisNotifikasi.mentor,
      tampilkanBanner: false,
    );
    _jadwalkanPeninjauan();
    notifyListeners();
    return true;
  }

  /// Dipanggil saat status yang dihitung dari waktu (menunggu → mentor) berubah.
  ///
  /// 9-R2: notifikasi disegarkan lebih dulu agar kabar "disetujui" masuk
  /// antrean banner SEBELUM kabar lencana Mentor Sebaya (pemeriksa lencana
  /// mendengarkan provider ini, lihat PemantauLencana).
  void segarkan() {
    notifikasi?.segarkan();
    notifyListeners();
  }

  /// Menjadwalkan satu Timer sampai peninjauan terdekat pengguna aktif selesai:
  /// pengajuan mentor pertama (peserta → mentor) atau pengajuan mata kuliah
  /// tambahan (7-R3), masing-masing [DummyData.lamaPeninjauanMentor]. Timer lama
  /// selalu dibatalkan. Saat berbunyi, semua peninjauan yang jatuh tempo pada
  /// saat itu ditandai selesai, lalu Timer berikutnya dijadwalkan.
  void _jadwalkanPeninjauan() {
    _batalkanPeninjauan();
    if (!pantauPeninjauan) return;
    final sekarang = DateTime.now();
    const lama = DummyData.lamaPeninjauanMentor;
    final userId = DummyData.penggunaAktif.id;
    final pertama = DummyData.sisaPeninjauanMentor(sekarang) == null
        ? null
        : DummyData.waktuPengajuanMentor;
    final tambahan = DummyData.pengajuanTambahanMenunggu(sekarang);

    // Batas waktu paling dekat dari semua peninjauan yang masih berjalan.
    DateTime? batas = pertama?.add(lama);
    for (final t in tambahan) {
      final selesai = t.diajukan.add(lama);
      if (batas == null || selesai.isBefore(batas)) batas = selesai;
    }
    if (batas == null) return;
    final sisa = batas.difference(sekarang);
    final jatuhTempo = batas;

    _timerPeninjauan = Timer(sisa.isNegative ? Duration.zero : sisa, () {
      _timerPeninjauan = null;
      // Dicocokkan dengan batas yang dijadwalkan (bukan DateTime.now()),
      // karena di test waktu nyata tidak ikut maju bersama tester.pump.
      if (pertama != null && !pertama.add(lama).isAfter(jatuhTempo)) {
        DummyData.selesaikanPeninjauanMentor(userId, pertama);
      }
      for (final t in tambahan) {
        if (t.diajukan.add(lama).isAfter(jatuhTempo)) continue;
        final baru = DummyData.selesaikanPeninjauanTambahan(
          userId,
          t.mataKuliah,
          t.diajukan,
        );
        if (baru) {
          notifikasi?.tambah(
            teks: teksTambahanTerverifikasi(t.mataKuliah),
            pesan: PesanSingkat.tambahanDisetujui(t.mataKuliah),
            jenis: JenisNotifikasi.mentor,
          );
        }
      }
      segarkan();
      // Pengajuan tambahan lain yang lebih lambat dijadwalkan berikutnya.
      _jadwalkanPeninjauan();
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
