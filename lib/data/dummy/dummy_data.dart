import 'package:flutter/foundation.dart';

import '../../core/constants/app_assets.dart';
import '../konten/materi_akuntansi.dart';
import '../konten/materi_akuntansi_lanjut.dart';
import '../konten/materi_bisnis_digital.dart';
import '../konten/materi_bisnis_digital_lanjut.dart';
import '../konten/materi_elektro.dart';
import '../konten/materi_elektro_lanjut.dart';
import '../konten/materi_informatika.dart';
import '../konten/materi_informatika_lanjut.dart';
import '../konten/materi_manajemen.dart';
import '../konten/materi_manajemen_lanjut.dart';
import '../konten/materi_sistem_informasi.dart';
import '../konten/materi_sistem_informasi_lanjut.dart';
import '../konten/materi_umum.dart';
import '../models/akun.dart';
import '../models/app_user.dart';
import '../models/data_akademik.dart';
import '../models/mata_kuliah.dart';
import '../models/materi.dart';
import '../models/notifikasi.dart';
import '../models/pesan_singkat.dart';
import '../models/sesi.dart';
import '../models/sirkel.dart';
import '../models/syarat_mentor.dart';
import '../models/ulasan.dart';
import '../util/waktu_data.dart';
import 'akademik_data.dart';
import 'akun_data.dart';
import 'kurikulum_data.dart';
import 'sirkel_data.dart';

/// Data milik satu akun yang bisa berubah selama aplikasi berjalan. Disimpan per
/// akun sehingga keluar lalu masuk dengan akun lain tidak mencampur datanya.
class _DataPengguna {
  _DataPengguna({List<String> diikuti = const [], this.jamRiwayat = 0})
    : diikuti = List.of(diikuti);

  /// Id sirkel yang diikuti sebagai peserta atau dibuat sendiri.
  List<String> diikuti;

  /// Waktu bergabung/membuat sirkel di aplikasi (id sirkel → waktu).
  Map<String, DateTime> waktuGabung = {};

  /// Jam belajar sebelum data aplikasi dimulai.
  double jamRiwayat;
  List<String> mataKuliahDiajukan = [];
  DateTime? waktuPengajuan;

  /// true setelah Timer AuthProvider menandai peninjauan selesai (lihat
  /// [DummyData.selesaikanPeninjauanMentor]).
  bool peninjauanSelesai = false;

  /// 7-R3: pengajuan mata kuliah tambahan setelah menjadi mentor (mata kuliah →
  /// waktu pengajuan). Menunggu tinjauan selama [DummyData.lamaPeninjauanMentor].
  Map<String, DateTime> pengajuanTambahan = {};

  /// Mata kuliah tambahan yang peninjauannya sudah ditandai selesai oleh Timer
  /// AuthProvider (DateTime.now() tidak maju di test).
  Set<String> tambahanSelesai = {};

  /// Mata kuliah yang dilepas mentor: tidak lagi terverifikasi.
  Set<String> mataKuliahDilepas = {};
  List<Notifikasi> notifikasiTambahan = [];
  Set<String> notifikasiDibaca = {};

  /// Kunci sesi yang pengingatnya sudah dibaca (lihat `_kunciSesi`).
  String? pengingatDibaca;
  Set<String> sesiDinilai = {};

  /// Bintang yang diberikan per sesi (kunci sesi → 1–5), untuk tab Riwayat.
  Map<String, int> bintangSesi = {};

  // List (bukan Set) agar urutan menyimpan tetap tercatat.
  List<String> sirkelDisimpan = [];
  List<String> materiDisimpan = [];
  List<String> riwayatPencarian = [];

  /// Bagian terakhir yang dibuka per materi (id materi → indeks bagian).
  Map<String, int> bagianMateri = {};

  /// 9-E20: bagian yang sudah dibaca per materi (id materi → indeks bagian).
  /// Materinya tuntas bila semuanya ada di sini.
  Map<String, Set<int>> bagianDibaca = {};

  /// 9-E3: id materi urut waktu dibuka (lama → baru, tanpa duplikat), untuk
  /// kartu "Lanjutkan bacaan" Beranda ([DummyData.materiTerakhirDibaca]).
  List<String> urutanBukaMateri = [];

  /// true setelah kartu "Baru di Sirkel?" di Beranda ditutup atau Panduan
  /// pengguna dibuka (7-C2).
  bool kartuPanduanDitutup = false;

  /// 9-E1: id lencana yang pernah didapat akun ini. Tetap tercatat walau
  /// syaratnya kemudian tidak terpenuhi lagi (dipakai 9-R2).
  Set<String> lencanaDidapat = {};

  /// 9-R9: id lencana yang baru didapat dan belum pernah tampil di Profil.
  Set<String> lencanaBelumDirayakan = {};
}

/// Data contoh seluruh aplikasi, disimpan di memori selama aplikasi berjalan
/// (repository tanpa backend).
///
/// Provider di `lib/state/` memanggil fungsi kelas ini lalu `notifyListeners`,
/// sehingga semua layar membaca sumber yang sama dan selalu sinkron.
/// Data akademik, kurikulum, akun, dan sirkel contoh ada di file `*_data.dart`.
class DummyData {
  DummyData._();

  // ---------------- Konstanta yang dipakai layar ----------------
  static const kataSandiContoh = AkunData.kataSandiContoh;
  static const levelBawaan = SirkelData.levelBawaan;
  static const ruangKampus = SirkelData.ruangKampus;
  static const platformOnline = SirkelData.platformOnline;

  /// Jam belajar Nadia sebelum data aplikasi dimulai; ditambah sesi s8 yang
  /// sudah selesai (1,5 jam) menjadi 24 jam.
  static const _jamRiwayatNadia = 22.5;

  // ---------------- Materi ----------------
  // Materi disediakan aplikasi per mata kuliah (tanpa pengunggah). Kontennya
  // ditulis per prodi di lib/data/konten/ (6-E4).
  static const _materi = [
    ...MateriInformatika.daftar,
    ...MateriSistemInformasi.daftar,
    ...MateriElektro.daftar,
    ...MateriBisnisDigital.daftar,
    ...MateriManajemen.daftar,
    ...MateriAkuntansi.daftar,
    ...MateriUmum.daftar,
    // 7-E2: materi mata kuliah semester 5–8 (berkas *_lanjut.dart).
    ...MateriInformatikaLanjut.daftar,
    ...MateriSistemInformasiLanjut.daftar,
    ...MateriElektroLanjut.daftar,
    ...MateriBisnisDigitalLanjut.daftar,
    ...MateriManajemenLanjut.daftar,
    ...MateriAkuntansiLanjut.daftar,
  ];

  // ---------------- Notifikasi ----------------
  // Notifikasi tetap (n1 "dimulai 1 jam lagi" dihapus; pengingat sesi kini dibuat
  // otomatis dari jadwal, lihat [notifikasiSejak]).
  static const _notifikasiStatis = [
    Notifikasi(
      id: 'n2',
      // Materi disediakan aplikasi, jadi notifikasi tidak menyebut pengunggah.
      teks: 'Materi baru untuk **Struktur Data**: Traversal Tree dan Graph.',
      pesan: PesanSingkat.materiBaru('Traversal Tree dan Graph'),
      waktu: '15.20',
      grup: 'Hari ini',
      jenis: JenisNotifikasi.materi,
      belumDibaca: true,
      gambar: AppAssets.coverStrukdat,
      sirkelId: 's2',
    ),
    Notifikasi(
      id: 'n3',
      teks: 'Kamu diterima di sirkel **Basis Data · Normalisasi**.',
      pesan: PesanSingkat.diterima('Basis Data · Normalisasi'),
      waktu: 'Kemarin',
      grup: 'Minggu ini',
      jenis: JenisNotifikasi.diterima,
      gambar: AppAssets.coverBasisData,
      sirkelId: 's3',
    ),
    Notifikasi(
      id: 'n4',
      // 9.2b: lencana yang benar-benar didapat Nadia di data awal (24 jam
      // belajar ≥ 20), berformat sama dengan ProfilStrings.kabarLencanaBaru
      // (data tidak mengimpor features; kecocokannya diuji).
      teks: 'Lencana baru: **Rajin Hadir**! Mengumpulkan 20 jam belajar.',
      pesan: PesanSingkat.lencana('Rajin Hadir'),
      waktu: '2 hari lalu',
      grup: 'Minggu ini',
      jenis: JenisNotifikasi.lencana,
    ),
    Notifikasi(
      id: 'n5',
      teks: '**Kevin** memindahkan sesi Basis Data ke besok pukul 16.00.',
      pesan: PesanSingkat(
        inti: 'Jadwal sesimu berubah',
        tentang: 'Basis Data · besok 16.00',
      ),
      waktu: '3 hari lalu',
      grup: 'Minggu ini',
      jenis: JenisNotifikasi.jadwal,
      gambar: AppAssets.avatarKevin,
      sirkelId: 's3',
    ),
  ];

  // ---------------- Ulasan mentor ----------------
  static const _ulasanAwal = [
    Ulasan(
      id: 'ul1',
      mentorId: 'u2',
      sirkelId: 's1',
      namaPenulis: 'Dimas Saputra',
      bintang: 5,
      komentar: 'Penjelasan limitnya runtut, contoh soalnya mirip UTS.',
      waktu: '2 hari lalu',
    ),
    Ulasan(
      id: 'ul2',
      mentorId: 'u2',
      sirkelId: 's6',
      namaPenulis: 'Rizky Ramadhan',
      bintang: 5,
      komentar: 'Suasananya santai, jadi berani mencoba presentasi.',
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul3',
      mentorId: 'u2',
      sirkelId: 's1',
      namaPenulis: 'Lia Angelina',
      bintang: 5,
      waktu: '2 minggu lalu',
    ),
    Ulasan(
      id: 'ul4',
      mentorId: 'u3',
      sirkelId: 's2',
      namaPenulis: 'Bima Aditya',
      bintang: 5,
      komentar: 'Latihan di papan tulis bikin BFS dan DFS jadi jelas.',
      waktu: '3 hari lalu',
    ),
    Ulasan(
      id: 'ul5',
      mentorId: 'u3',
      sirkelId: 's2',
      namaPenulis: 'Kevin Halim',
      bintang: 4,
      komentar: 'Materinya padat, semoga waktunya ditambah.',
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul6',
      mentorId: 'u3',
      sirkelId: 's2',
      namaPenulis: 'Lia Angelina',
      bintang: 5,
      waktu: '2 minggu lalu',
    ),
    Ulasan(
      id: 'ul7',
      mentorId: 'u4',
      sirkelId: 's5',
      namaPenulis: 'Putri Ayu',
      bintang: 5,
      komentar: 'Contoh layout-nya langsung bisa dipraktikkan.',
      waktu: '4 hari lalu',
    ),
    Ulasan(
      id: 'ul8',
      mentorId: 'u4',
      sirkelId: 's7',
      namaPenulis: 'Rizky Ramadhan',
      bintang: 4,
      komentar: 'Seru, tapi temponya agak cepat.',
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul9',
      mentorId: 'u4',
      sirkelId: 's5',
      namaPenulis: 'Kevin Halim',
      bintang: 5,
      waktu: '3 minggu lalu',
    ),
    Ulasan(
      id: 'ul10',
      mentorId: 'u5',
      sirkelId: 's4',
      namaPenulis: 'Bima Aditya',
      bintang: 5,
      komentar: 'Cara memilih uji statistiknya mudah diingat.',
      waktu: '2 hari lalu',
    ),
    Ulasan(
      id: 'ul11',
      mentorId: 'u5',
      sirkelId: 's4',
      namaPenulis: 'Putri Ayu',
      bintang: 4,
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul12',
      mentorId: 'u5',
      sirkelId: 's4',
      namaPenulis: 'Rizky Ramadhan',
      bintang: 5,
      komentar: 'Soal latihannya pas, tidak terlalu sulit.',
      waktu: '2 minggu lalu',
    ),
    Ulasan(
      id: 'ul13',
      mentorId: 'u6',
      sirkelId: 's3',
      namaPenulis: 'Dimas Saputra',
      bintang: 5,
      komentar: 'Studi kasus normalisasinya dekat dengan tugas kuliah.',
      waktu: '5 hari lalu',
    ),
    Ulasan(
      id: 'ul14',
      mentorId: 'u6',
      sirkelId: 's3',
      namaPenulis: 'Lia Angelina',
      bintang: 5,
      komentar: 'Penjelasannya sabar dan jelas.',
      waktu: '2 minggu lalu',
    ),
  ];

  // ---------------- Manfaat mentor ----------------
  /// Riwayat sesi yang sudah dipandu mentor contoh (sebelum data aplikasi dimulai).
  static const _sesiDipanduContoh = {
    'u2': 24,
    'u3': 16,
    'u4': 20,
    'u5': 12,
    'u6': 6,
    'u11': 14,
    'u12': 18,
    'u13': 11,
    'u14': 9,
    'u15': 13,
    'u16': 8,
  };

  /// Jam membimbing minimal agar Sertifikat Mentor Sebaya bisa diunduh. Sertifikat
  /// adalah bukti kegiatan yang bisa dilampirkan untuk poin keaktifan/SKPI (simulasi).
  static const jamMinimalSertifikat = 10;

  // ---------------- Laporan sirkel ----------------
  static const alasanLaporan = [
    'Mentor tidak hadir',
    'Materi tidak sesuai',
    'Perilaku tidak pantas',
    'Lokasi tidak aman',
    'Lainnya',
  ];

  // ---------------- State yang bisa berubah ----------------
  // Diisi dari data awal; resetUntukTes() mengembalikannya ke kondisi ini.

  /// Waktu acuan data: tanggal sirkel contoh dihitung relatif terhadap waktu ini.
  static DateTime _awalData = DateTime.now();
  static AppUser _aktif = AkunData.nadia;
  static List<Sirkel> _sirkel = SirkelData.buat(_awalData);
  static List<Akun> _akun = List.of(AkunData.akunAwal);

  /// Pengguna yang mendaftar lewat aplikasi (selain pengguna contoh).
  static List<AppUser> _penggunaBaru = [];

  /// 9-R24: data terbaru pengguna yang pernah mengubah profilnya (id → data),
  /// agar nama & avatarnya tetap sama setelah keluar lalu masuk lagi, juga bila
  /// akun lain sempat masuk di antaranya.
  static Map<String, AppUser> _penggunaDiubah = {};
  static Map<String, _DataPengguna> _dataPengguna = {};

  static List<Ulasan> _ulasanTambahan = [];
  static List<({String sirkelId, String alasan, String komentar})> _laporan =
      [];

  /// Nomor id pengguna baru berikutnya (u20, u21, ...).
  static int _nomorPengguna = 20;
  static int _nomorUlasan = 1;

  /// Nomor id sirkel baru berikutnya (s9, s10, ...).
  static int _nomorBerikut = 9;

  /// Nomor id notifikasi tambahan berikutnya (n-baru-1, n-baru-2, ...).
  static int _nomorNotifikasi = 1;

  /// Data milik pengguna aktif; dibuat saat pertama kali dibutuhkan.
  static _DataPengguna get _d =>
      _dataPengguna.putIfAbsent(_aktif.id, () => _dataAwal(_aktif.id));

  /// 9-E2: data awal satu akun. SATU sumber keanggotaan: sirkel yang diikuti
  /// sejak awal = sirkel yang daftar `anggota`-nya memuat akun itu. Dulu hanya
  /// Nadia yang diberi `diikuti` (dari [SirkelData.diikutiNadia]); akun contoh
  /// lain (mis. Raka di s2) tercatat di `anggota` tetapi `diikuti`-nya kosong,
  /// sehingga sesinya tidak tampil di jadwal, lolos pemeriksaan bentrok, dan
  /// akun itu bisa gabung lagi (namanya tercatat dua kali).
  ///
  /// Untuk Nadia hasilnya tetap s1, s2, s3, s8 (= [SirkelData.diikutiNadia],
  /// diuji). Jam riwayat sebelum aplikasi hanya milik Nadia; akun lain mulai
  /// dari 0 dan jam belajarnya dihitung dari sesi selesai yang ia ikuti
  /// ([jumlahJamBelajarSejak]).
  static _DataPengguna _dataAwal(String userId) => _DataPengguna(
    diikuti: [
      for (final s in _sirkel)
        if (s.anggota.any((a) => a.id == userId)) s.id,
    ],
    jamRiwayat: userId == AkunData.nadia.id ? _jamRiwayatNadia : 0,
  );

  // ---------------- Pengguna & akun ----------------
  /// Pengguna yang sedang aktif di data (status masuk/keluar diatur AuthProvider).
  static AppUser get penggunaAktif => _aktif;

  /// Semua pengguna; pengguna aktif memakai data terbarunya.
  static List<AppUser> get pengguna => [
    for (final p in [...AkunData.semuaPengguna, ..._penggunaBaru])
      p.id == _aktif.id ? _aktif : _penggunaDiubah[p.id] ?? p,
  ];

  static AppUser? _cariPengguna(String id) =>
      pengguna.where((p) => p.id == id).firstOrNull;

  static String _normal(String email) => email.trim().toLowerCase();

  /// Akun terdaftar dengan [email] (tidak peka huruf besar/kecil); null bila tidak ada.
  static Akun? cariAkunEmail(String email) =>
      _akun.where((a) => a.email.toLowerCase() == _normal(email)).firstOrNull;

  static bool nimTerdaftar(String nim) => _akun.any((a) => a.nim == nim.trim());

  static bool emailTerdaftar(String email) => cariAkunEmail(email) != null;

  /// Email kampus wajib berakhiran .ac.id.
  static bool emailKampus(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.ac\.id$').hasMatch(_normal(email));

  /// Masuk dengan akun terdaftar. Bila berhasil, akun itu menjadi pengguna aktif.
  static HasilMasuk masuk(String email, String kataSandi) {
    final akun = cariAkunEmail(email);
    if (akun == null) return HasilMasuk.emailTidakTerdaftar;
    if (akun.kataSandi != kataSandi) return HasilMasuk.sandiSalah;
    final pengguna = _cariPengguna(akun.userId);
    if (pengguna == null) return HasilMasuk.emailTidakTerdaftar;
    _aktif = pengguna;
    return HasilMasuk.berhasil;
  }

  /// Membuat akun baru dari form Daftar dan menjadikannya pengguna aktif. Prodi dan
  /// angkatan diambil dari data akademik NIM (bukan diketik pengguna). Akun baru
  /// mulai sebagai peserta: tanpa foto (inisial), jam belajar 0, tanpa sirkel.
  /// Ditolak (tanpa perubahan apa pun) bila NIM tidak valid atau NIM/email sudah
  /// terdaftar, atau email bukan email kampus.
  static HasilDaftar daftarAkun({
    required String nama,
    required String nim,
    required String email,
    required String kataSandi,
    DateTime? sekarang,
  }) {
    final akademik = cariDataAkademik(nim, sekarang: sekarang);
    if (akademik == null) return HasilDaftar.nimTidakValid;
    if (nimTerdaftar(akademik.nim)) return HasilDaftar.nimTerdaftar;
    if (!emailKampus(email)) return HasilDaftar.emailTidakValid;
    if (emailTerdaftar(email)) return HasilDaftar.emailTerdaftar;

    final baru = AppUser(
      id: 'u${_nomorPengguna++}',
      nama: nama.trim(),
      prodi: akademik.prodi,
      angkatan: '${akademik.angkatan}',
      avatar: '',
      nim: akademik.nim,
      email: email.trim(),
    );
    _penggunaBaru.add(baru);
    _akun.add(
      Akun(
        userId: baru.id,
        email: email.trim(),
        nim: akademik.nim,
        kataSandi: kataSandi,
      ),
    );
    _aktif = baru;
    _dataPengguna[baru.id] = _DataPengguna();
    return HasilDaftar.berhasil;
  }

  // ---------------- Kartu panduan Beranda (7-C2) ----------------
  /// true bila pengguna aktif mendaftar lewat aplikasi dan belum menutup kartu
  /// "Baru di Sirkel?" (akun contoh seperti Nadia tidak pernah melihatnya).
  static bool get kartuPanduanTampil =>
      _penggunaBaru.any((p) => p.id == _aktif.id) && !_d.kartuPanduanDitutup;

  static void tutupKartuPanduan() => _d.kartuPanduanDitutup = true;

  static Akun? get _akunAktif =>
      _akun.where((a) => a.userId == _aktif.id).firstOrNull;

  static bool cocokKataSandi(String kataSandi) =>
      _akunAktif?.kataSandi == kataSandi;

  /// Mengganti kata sandi (simulasi, disimpan di memori). Gagal bila [lama] tidak
  /// cocok, [baru] kosong, atau [baru] sama dengan [lama]. Aturan kekuatan sandi
  /// diperiksa di layar (AuthValidator).
  static bool ubahKataSandi({required String lama, required String baru}) {
    final akun = _akunAktif;
    if (akun == null ||
        akun.kataSandi != lama ||
        baru.isEmpty ||
        baru == lama) {
      return false;
    }
    _akun = [
      for (final a in _akun)
        a.userId == akun.userId ? a.copyWith(kataSandi: baru) : a,
    ];
    return true;
  }

  /// Mengganti nama pengguna aktif. Prodi dan angkatan berasal dari data
  /// akademik, jadi tidak bisa diubah di sini.
  static void ubahProfil({required String nama}) {
    _gantiPenggunaAktif(_aktif.copyWith(nama: nama));
  }

  /// 9-R24: mengganti avatar pengguna aktif; kosong = inisial nama.
  static void ubahAvatar(String avatar) =>
      _gantiPenggunaAktif(_aktif.copyWith(avatar: avatar));

  /// 9-R24: foto bawaan akun yang aktif; kosong = tidak punya.
  static String get fotoAsal =>
      AkunData.semuaPengguna
          .where((p) => p.id == _aktif.id)
          .firstOrNull
          ?.avatar ??
      '';

  /// Mengganti pengguna aktif dan objeknya di `anggota`/`mentor` semua sirkel
  /// (dicocokkan lewat id), karena AppUser immutable dan disimpan sebagai objek.
  static void _gantiPenggunaAktif(AppUser baru) {
    _aktif = baru;
    _penggunaDiubah[baru.id] = baru;
    _penggunaBaru = [for (final p in _penggunaBaru) p.id == baru.id ? baru : p];
    _sirkel = [
      for (final s in _sirkel)
        s.copyWith(
          mentor: s.mentor.id == baru.id ? baru : s.mentor,
          anggota: [for (final a in s.anggota) a.id == baru.id ? baru : a],
        ),
    ];
  }

  // ---------------- Data akademik (SIAKAD simulasi) ----------------
  /// Pesan penolakan NIM ("Angkatan pada NIM belum dimulai", dst.); null bila valid.
  static String? alasanNimDitolak(String nim, {DateTime? sekarang}) =>
      AkademikData.alasanDitolak(nim, sekarang: sekarang);

  /// Data akademik dari NIM (lihat [AkademikData]); null bila NIM ditolak.
  /// Nilai mentor contoh untuk mata kuliah yang ia pandu ditetapkan A.
  static DataAkademik? cariDataAkademik(String nim, {DateTime? sekarang}) {
    final bersih = nim.trim();
    final akun = _akun.where((a) => a.nim == bersih).firstOrNull;
    final pemilik = akun == null ? null : _cariPengguna(akun.userId);
    return AkademikData.dari(
      bersih,
      sekarang: sekarang,
      nama: pemilik?.nama ?? '',
      nilaiTetap: {
        for (final s in _sirkel)
          if (s.mentor.nim == bersih && s.mentor.isMentor) s.mataKuliah: 'A',
        ...?AkunData.nilaiTetap[bersih],
      },
    );
  }

  /// Data akademik pengguna aktif. Bila NIM-nya tidak valid, dibentuk dari
  /// profilnya tanpa KRS dan transkrip.
  static DataAkademik akademikAktif({DateTime? sekarang}) =>
      cariDataAkademik(_aktif.nim, sekarang: sekarang) ??
      DataAkademik(
        nim: _aktif.nim,
        nama: _aktif.nama,
        prodi: _aktif.prodi,
        angkatan: int.tryParse(_aktif.angkatan) ?? DateTime.now().year,
        semester: 1,
        krs: const [],
        transkrip: const {},
        ipk: 0,
      );

  /// KRS pengguna aktif (mata kuliah prodinya pada semester berjalan).
  static List<String> get mataKuliahKrs => akademikAktif().krs;

  /// Mata kuliah yang punya sirkel, urut abjad tanpa peka huruf besar/kecil
  /// (dipakai filter dan pilihan). 9-E3: sirkel dibatalkan tidak dihitung.
  static List<String> get daftarMataKuliah =>
      {for (final s in _sirkelAktif) s.mataKuliah}.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  // ---------------- Syarat mentor ----------------
  /// Urutan nilai huruf dari yang tertinggi.
  static const urutanNilai = ['A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'D', 'E'];
  static const nilaiMinimalMentor = 'A-';
  static const semesterMinimalMentor = 3;

  /// true bila [nilai] sama dengan atau lebih tinggi dari [nilaiMinimalMentor].
  static bool _nilaiMemenuhi(String nilai) {
    final posisi = urutanNilai.indexOf(nilai);
    return posisi != -1 && posisi <= urutanNilai.indexOf(nilaiMinimalMentor);
  }

  /// 9-R23: banyak mata kuliah di transkrip [akademik] yang nilainya cukup untuk
  /// dibimbing.
  static int jumlahNilaiMentor(DataAkademik akademik) =>
      akademik.transkrip.values.where(_nilaiMemenuhi).length;

  /// Memeriksa apakah pengguna aktif boleh membimbing [mataKuliah]. Urutan
  /// pemeriksaan: semester dulu, lalu ada/tidaknya nilai, lalu besar nilainya.
  static SyaratMentor cekSyaratMentor(String mataKuliah, {DateTime? sekarang}) {
    final akademik = akademikAktif(sekarang: sekarang);
    if (akademik.semester < semesterMinimalMentor) {
      return const SyaratMentor(
        lolos: false,
        alasan: 'Minimal semester $semesterMinimalMentor',
      );
    }
    final nilai = akademik.transkrip[mataKuliah];
    if (nilai == null) {
      return const SyaratMentor(
        lolos: false,
        alasan: 'Belum menempuh mata kuliah ini',
      );
    }
    if (!_nilaiMemenuhi(nilai)) {
      return SyaratMentor(
        lolos: false,
        alasan: 'Nilai $nilai (minimal $nilaiMinimalMentor)',
      );
    }
    return SyaratMentor(lolos: true, alasan: 'Nilai $nilai');
  }

  // ---------------- Status mentor ----------------
  /// Lama peninjauan pengajuan mentor (simulasi tanpa backend): setelah waktu ini
  /// pengajuan dianggap disetujui tim Sirkel.
  static const lamaPeninjauanMentor = Duration(seconds: 30);

  static StatusMentor get statusMentor => statusMentorSejak(DateTime.now());

  /// Peserta → menunggu (setelah [ajukanMentor]) → mentor (setelah peninjauan
  /// selesai). Dihitung dari waktu pengajuan, jadi tidak perlu timer dan bisa dites.
  static StatusMentor statusMentorSejak(DateTime sekarang) {
    if (_aktif.isMentor) return StatusMentor.mentor;
    final diajukan = _d.waktuPengajuan;
    if (diajukan == null) return StatusMentor.peserta;
    return _d.peninjauanSelesai ||
            sekarang.difference(diajukan) >= lamaPeninjauanMentor
        ? StatusMentor.mentor
        : StatusMentor.menunggu;
  }

  /// Sisa waktu peninjauan pengajuan mentor pengguna aktif pada [sekarang];
  /// null bila statusnya tidak sedang menunggu. Dipakai AuthProvider untuk
  /// menjadwalkan Timer persetujuan.
  static Duration? sisaPeninjauanMentor(DateTime sekarang) {
    final diajukan = _d.waktuPengajuan;
    if (diajukan == null) return null;
    if (statusMentorSejak(sekarang) != StatusMentor.menunggu) return null;
    return diajukan.add(lamaPeninjauanMentor).difference(sekarang);
  }

  /// Waktu pengajuan mentor pengguna aktif (null = belum mengajukan).
  static DateTime? get waktuPengajuanMentor => _d.waktuPengajuan;

  /// Menandai peninjauan pengajuan [userId] yang diajukan pada [diajukan]
  /// selesai (disetujui). Dipanggil Timer AuthProvider tepat saat waktu
  /// peninjauan habis. Diabaikan bila pengajuan itu sudah tidak ada (misalnya
  /// data sudah di-reset), sehingga Timer lama tidak mengubah data lain.
  static void selesaikanPeninjauanMentor(String userId, DateTime diajukan) {
    final data = _dataPengguna[userId];
    if (data == null || data.waktuPengajuan != diajukan) return;
    data.peninjauanSelesai = true;
  }

  /// Mengajukan diri menjadi mentor untuk [mataKuliah]. Hanya mata kuliah yang lolos
  /// [cekSyaratMentor] yang disimpan; status peserta → menunggu. Disetujui otomatis
  /// [lamaPeninjauanMentor] kemudian (simulasi verifikasi tim akademik).
  /// Mengembalikan mata kuliah yang diajukan (kosong = diabaikan, misalnya tidak
  /// ada yang lolos atau status bukan peserta). [sekarang] bisa diisi untuk test.
  static List<String> ajukanMentor({
    required List<String> mataKuliah,
    DateTime? sekarang,
  }) {
    final waktu = sekarang ?? DateTime.now();
    if (statusMentorSejak(waktu) != StatusMentor.peserta) return const [];
    final lolos = [
      for (final mk in akademikAktif(sekarang: waktu).transkrip.keys)
        if (mataKuliah.contains(mk) &&
            cekSyaratMentor(mk, sekarang: waktu).lolos)
          mk,
    ];
    if (lolos.isEmpty) return const [];

    _d
      ..mataKuliahDiajukan = lolos
      ..waktuPengajuan = waktu;
    return lolos;
  }

  /// Mata kuliah yang sudah terverifikasi untuk pengguna aktif (kosong bila
  /// belum mentor). Tidak termasuk yang menunggu tinjauan atau dilepas (7-R3).
  static List<String> get mataKuliahMentorAktif =>
      mataKuliahMentorSejak(DateTime.now());

  /// Mata kuliah terverifikasi pada [sekarang]: yang diajukan pertama kali
  /// (urutan pengajuan), tambahan yang sudah ditinjau, lalu mata kuliah sirkel
  /// yang pernah ia pandu (mentor contoh); tanpa yang menunggu atau dilepas.
  /// Kosong bila statusnya belum mentor.
  static List<String> mataKuliahMentorSejak(DateTime sekarang) {
    if (statusMentorSejak(sekarang) != StatusMentor.mentor) return const [];
    return List.unmodifiable([
      for (final mk in _mataKuliahBimbingan())
        if (!_d.mataKuliahDilepas.contains(mk) &&
            !_tambahanMenunggu(mk, sekarang))
          mk,
    ]);
  }

  /// Semua mata kuliah yang pernah diajukan atau dipandu pengguna aktif, tanpa
  /// duplikat (urutan: pengajuan pertama, tambahan, lalu yang dipandu).
  static List<String> _mataKuliahBimbingan() => {
    ..._d.mataKuliahDiajukan,
    ..._d.pengajuanTambahan.keys,
    ..._mataKuliahDipandu(_aktif.id),
  }.toList();

  // ---------------- Kelola mata kuliah mentor (7-R3) ----------------
  /// true bila pengajuan tambahan [mataKuliah] pengguna aktif masih ditinjau.
  static bool _tambahanMenunggu(String mataKuliah, DateTime sekarang) {
    final diajukan = _d.pengajuanTambahan[mataKuliah];
    if (diajukan == null || _d.tambahanSelesai.contains(mataKuliah)) {
      return false;
    }
    return sekarang.difference(diajukan) < lamaPeninjauanMentor;
  }

  /// Status [mataKuliah] bagi pengguna aktif yang sudah mentor; null bila
  /// belum mentor atau mata kuliah itu belum pernah diajukan/dipandu.
  static StatusMataKuliahMentor? statusMataKuliahMentor(
    String mataKuliah, {
    DateTime? sekarang,
  }) {
    final waktu = sekarang ?? DateTime.now();
    if (statusMentorSejak(waktu) != StatusMentor.mentor) return null;
    if (_tambahanMenunggu(mataKuliah, waktu)) {
      return StatusMataKuliahMentor.menunggu;
    }
    if (_d.mataKuliahDilepas.contains(mataKuliah)) {
      return StatusMataKuliahMentor.dilepas;
    }
    return _mataKuliahBimbingan().contains(mataKuliah)
        ? StatusMataKuliahMentor.terverifikasi
        : null;
  }

  /// Mata kuliah tambahan pengguna aktif yang sedang menunggu tinjauan
  /// (urutan pengajuan).
  static List<String> mataKuliahMenungguTinjauan({DateTime? sekarang}) {
    final waktu = sekarang ?? DateTime.now();
    if (statusMentorSejak(waktu) != StatusMentor.mentor) return const [];
    return [
      for (final mk in _d.pengajuanTambahan.keys)
        if (_tambahanMenunggu(mk, waktu)) mk,
    ];
  }

  /// Pengajuan tambahan yang masih ditinjau beserta waktu pengajuannya; dipakai
  /// AuthProvider untuk menjadwalkan Timer yang paling dekat waktunya.
  static List<({String mataKuliah, DateTime diajukan})>
  pengajuanTambahanMenunggu(DateTime sekarang) => [
    for (final mk in mataKuliahMenungguTinjauan(sekarang: sekarang))
      (mataKuliah: mk, diajukan: _d.pengajuanTambahan[mk]!),
  ];

  /// Mengajukan mata kuliah tambahan untuk mentor (status harus mentor). Hanya
  /// mata kuliah yang lolos [cekSyaratMentor] dan belum terverifikasi atau
  /// menunggu yang disimpan; mata kuliah yang pernah dilepas boleh diajukan
  /// lagi. Mengembalikan yang diajukan (kosong = diabaikan).
  static List<String> ajukanTambahanMentor({
    required List<String> mataKuliah,
    DateTime? sekarang,
  }) {
    final waktu = sekarang ?? DateTime.now();
    if (statusMentorSejak(waktu) != StatusMentor.mentor) return const [];
    final diajukan = <String>[];
    for (final mk in mataKuliah) {
      final status = statusMataKuliahMentor(mk, sekarang: waktu);
      if (status == StatusMataKuliahMentor.terverifikasi ||
          status == StatusMataKuliahMentor.menunggu ||
          !cekSyaratMentor(mk, sekarang: waktu).lolos ||
          diajukan.contains(mk)) {
        continue;
      }
      // Diajukan ulang: hapus dulu agar urutan map mengikuti pengajuan terbaru.
      _d.pengajuanTambahan.remove(mk);
      _d.pengajuanTambahan[mk] = waktu;
      _d.tambahanSelesai.remove(mk);
      _d.mataKuliahDilepas.remove(mk);
      diajukan.add(mk);
    }
    return diajukan;
  }

  /// Menandai peninjauan pengajuan tambahan [mataKuliah] milik [userId] yang
  /// diajukan pada [diajukan] selesai. Mengembalikan true bila baru ditandai
  /// (dipakai AuthProvider untuk mengirim kabar "kini terverifikasi" sekali).
  static bool selesaikanPeninjauanTambahan(
    String userId,
    String mataKuliah,
    DateTime diajukan,
  ) {
    final data = _dataPengguna[userId];
    if (data == null || data.pengajuanTambahan[mataKuliah] != diajukan) {
      return false;
    }
    return data.tambahanSelesai.add(mataKuliah);
  }

  /// true bila pengguna aktif masih memandu sirkel [mataKuliah] yang belum
  /// selesai (mata kuliah itu belum boleh dilepas). Sirkel dibatalkan tidak
  /// dihitung (9-E3).
  static bool masihMemanduMataKuliah(String mataKuliah, {DateTime? sekarang}) {
    final waktu = sekarang ?? DateTime.now();
    return _sirkelAktif.any(
      (s) =>
          s.mentor.id == _aktif.id &&
          s.mataKuliah == mataKuliah &&
          !s.sudahSelesai(waktu),
    );
  }

  /// Melepas [mataKuliah] terverifikasi pengguna aktif. Ditolak bila ia masih
  /// memandu sirkel mendatang mata kuliah itu. Mata kuliah yang dilepas tidak
  /// lagi terverifikasi (Buat Sirkel, profil mentor, Jelajah ikut berubah).
  static HasilLepasMataKuliah lepasMataKuliahMentor(
    String mataKuliah, {
    DateTime? sekarang,
  }) {
    final waktu = sekarang ?? DateTime.now();
    if (statusMataKuliahMentor(mataKuliah, sekarang: waktu) !=
        StatusMataKuliahMentor.terverifikasi) {
      return HasilLepasMataKuliah.tidakAda;
    }
    if (masihMemanduMataKuliah(mataKuliah, sekarang: waktu)) {
      return HasilLepasMataKuliah.masihMemandu;
    }
    _d.mataKuliahDilepas.add(mataKuliah);
    _d.pengajuanTambahan.remove(mataKuliah);
    _d.tambahanSelesai.remove(mataKuliah);
    return HasilLepasMataKuliah.berhasil;
  }

  /// Mata kuliah sirkel yang dipandu [userId], urut abjad. Sengaja memakai
  /// SEMUA sirkel (termasuk yang dibatalkan, 9-E3): membatalkan satu sesi
  /// tidak mencabut status terverifikasi mentor contoh.
  static List<String> _mataKuliahDipandu(String userId) => {
    for (final s in _sirkel)
      if (s.mentor.id == userId) s.mataKuliah,
  }.toList()..sort();

  /// Mata kuliah terverifikasi seorang mentor. Untuk mentor contoh: mata kuliah
  /// sirkel yang ia pandu (semuanya bernilai A di transkripnya), kecuali yang
  /// sudah ia lepas (7-R3).
  static List<String> mataKuliahTerverifikasi(String userId) {
    if (userId == _aktif.id) return mataKuliahMentorAktif;
    final dilepas =
        _dataPengguna[userId]?.mataKuliahDilepas ?? const <String>{};
    return [
      for (final mk in _mataKuliahDipandu(userId))
        if (!dilepas.contains(mk)) mk,
    ];
  }

  /// Nilai huruf [mataKuliah] di transkrip pengguna [userId]; null bila belum ditempuh.
  static String? nilaiMataKuliah(String userId, String mataKuliah) {
    final nim = _cariPengguna(userId)?.nim;
    if (nim == null) return null;
    return cariDataAkademik(nim)?.transkrip[mataKuliah];
  }

  // ---------------- Sirkel ----------------
  /// Salinan tak-bisa-diubah; perubahan hanya lewat fungsi di kelas ini.
  /// Termasuk sirkel dibatalkan (data mentah, dipakai test invarian).
  static List<Sirkel> get semuaSirkel => List.unmodifiable(_sirkel);

  /// 9-E3: SATU penyaring sirkel yang masih berjalan (tidak dibatalkan).
  /// Dipakai semua kueri daftar: mendatang/Jelajah, rekomendasi, jadwal &
  /// diikuti, selesai/riwayat, bentrok, jam belajar, ringkasan minggu ini,
  /// sesi dipandu, mata kuliah bersirkel, pengingat, dan ajakan penilaian,
  /// sehingga sirkel dibatalkan tidak bocor ke mana pun. [cariSirkel] tetap
  /// menemukannya (Detail Sirkel, Simpanan, notifikasi).
  static Iterable<Sirkel> get _sirkelAktif =>
      _sirkel.where((s) => !s.dibatalkan);

  static Sirkel? cariSirkel(String id) =>
      _sirkel.where((s) => s.id == id).firstOrNull;

  /// Sirkel yang belum selesai, urut dari yang paling dekat.
  static List<Sirkel> sirkelMendatang([DateTime? sekarang]) {
    final waktu = sekarang ?? DateTime.now();
    return [
      for (final s in _sirkelAktif)
        if (!s.sudahSelesai(waktu)) s,
    ]..sort((a, b) => a.waktuMulai.compareTo(b.waktuMulai));
  }

  /// Sirkel yang sudah selesai, yang terbaru di atas. Sirkel dibatalkan tidak
  /// dianggap "selesai" walau waktunya sudah lewat (9-E3).
  static List<Sirkel> sirkelSelesai([DateTime? sekarang]) {
    final waktu = sekarang ?? DateTime.now();
    return [
      for (final s in _sirkelAktif)
        if (s.sudahSelesai(waktu)) s,
    ]..sort((a, b) => b.waktuMulai.compareTo(a.waktuMulai));
  }

  /// 9-E3: sirkel dibatalkan yang anggotanya memuat pengguna aktif (untuk tab
  /// Riwayat Sirkel saya), yang terbaru di atas.
  static List<Sirkel> get sirkelDibatalkanDiikuti => [
    for (final s in _sirkel)
      if (s.dibatalkan && s.anggota.any((a) => a.id == _aktif.id)) s,
  ]..sort((a, b) => b.waktuMulai.compareTo(a.waktuMulai));

  /// 9-E3: banyak sirkel belum selesai yang dipandu [userId] (kartu status
  /// mentor di Profil). Tanpa batas (aturan maks 3 tidak ditegakkan, 9-E1).
  static int jumlahSirkelDipanduMendatang(String userId, {DateTime? sekarang}) {
    final waktu = sekarang ?? DateTime.now();
    return _sirkelAktif
        .where((s) => s.mentor.id == userId && !s.sudahSelesai(waktu))
        .length;
  }

  /// true bila pengguna aktif adalah mentor sirkel tersebut.
  static bool adalahMentorSirkel(String sirkelId) =>
      cariSirkel(sirkelId)?.mentor.id == _aktif.id;

  /// true bila pengguna aktif peserta atau mentor sirkel tersebut.
  static bool sudahGabung(String sirkelId) =>
      _d.diikuti.contains(sirkelId) || adalahMentorSirkel(sirkelId);

  /// Sirkel yang diikuti pengguna aktif sebagai peserta atau mentor (tanpa
  /// sirkel dibatalkan, 9-E3). Menjadi dasar jadwal, riwayat, bentrok, jam
  /// belajar, pengingat, dan ajakan penilaian.
  static List<Sirkel> get sirkelDiikuti => [
    for (final s in _sirkelAktif)
      if (sudahGabung(s.id)) s,
  ];

  /// 9-E1: satu-satunya pemeriksa bentrok jadwal. Memeriksa SEMUA sesi
  /// pengguna aktif yang belum selesai: sirkel yang ia ikuti sebagai peserta
  /// DAN sirkel yang ia pandu sebagai mentor. Mengembalikan sesi bentrok yang
  /// paling awal (waktu tumpang tindih: mulaiA < selesaiB dan mulaiB <
  /// selesaiA), atau null bila aman. [kecualiId] dilewati (sirkel yang sedang
  /// diperiksa). Dipakai gabung, validator Buat Sirkel, dan penjaga
  /// [tambahSirkel], sehingga ketiganya selalu sepakat.
  static Sirkel? cariBentrokJadwal(
    DateTime mulai,
    Duration durasi, {
    String? kecualiId,
  }) {
    final selesai = mulai.add(durasi);
    final sekarang = DateTime.now();
    final sesi = [
      for (final s in sirkelDiikuti)
        if (s.id != kecualiId && !s.sudahSelesai(sekarang)) s,
    ]..sort((a, b) => a.waktuMulai.compareTo(b.waktuMulai));
    for (final s in sesi) {
      if (mulai.isBefore(s.waktuSelesai) && s.waktuMulai.isBefore(selesai)) {
        return s;
      }
    }
    return null;
  }

  /// Pembungkus [cariBentrokJadwal] untuk sirkel yang sudah ada (dipakai
  /// gabung dan dialog bentrok Detail Sirkel).
  static Sirkel? cariBentrok(Sirkel target) =>
      cariBentrokJadwal(target.waktuMulai, target.durasi, kecualiId: target.id);

  /// Menambah pengguna aktif ke anggota sirkel. Ditolak bila sirkel tidak ada,
  /// sudah bergabung, sudah selesai/dimulai, penuh, atau bentrok dengan sesi
  /// lain yang ia ikuti maupun pandu ([cariBentrokJadwal]).
  static HasilGabung gabung(String sirkelId, {DateTime? sekarang}) {
    final i = _sirkel.indexWhere((s) => s.id == sirkelId);
    if (i == -1) return HasilGabung.tidakDitemukan;
    final lama = _sirkel[i];
    final waktu = sekarang ?? DateTime.now();
    if (lama.dibatalkan) return HasilGabung.dibatalkan;
    if (sudahGabung(sirkelId)) return HasilGabung.sudahGabung;
    if (!lama.waktuMulai.isAfter(waktu)) return HasilGabung.sudahLewat;
    if (lama.penuh) return HasilGabung.penuh;
    if (cariBentrok(lama) != null) return HasilGabung.bentrok;

    // Objek Sirkel tidak bisa diubah, jadi diganti dengan salinan berisi anggota baru.
    _sirkel[i] = lama.copyWith(anggota: [...lama.anggota, _aktif]);
    _d.diikuti.add(sirkelId);
    _d.waktuGabung[sirkelId] = waktu;
    return HasilGabung.berhasil;
  }

  /// Kebalikan [gabung]. Ditolak (tanpa perubahan data) bila belum bergabung,
  /// pengguna adalah mentor sirkel tersebut (mentor tidak bisa meninggalkan
  /// sirkelnya), atau 9-E1: sesi sudah dimulai (waktuMulai ≤ sekarang).
  static HasilKeluar keluarSirkel(String sirkelId, {DateTime? sekarang}) {
    if (cariSirkel(sirkelId)?.dibatalkan ?? false) {
      return HasilKeluar.dibatalkan;
    }
    if (!sudahGabung(sirkelId)) return HasilKeluar.bukanAnggota;
    if (adalahMentorSirkel(sirkelId)) return HasilKeluar.mentor;
    final i = _sirkel.indexWhere((s) => s.id == sirkelId);
    if (i != -1) {
      final lama = _sirkel[i];
      if (!lama.waktuMulai.isAfter(sekarang ?? DateTime.now())) {
        return HasilKeluar.sudahDimulai;
      }
      _sirkel[i] = lama.copyWith(
        anggota: lama.anggota.where((a) => a.id != _aktif.id).toList(),
      );
    }
    _d.diikuti.remove(sirkelId);
    _d.waktuGabung.remove(sirkelId);
    return HasilKeluar.berhasil;
  }

  /// Membuat sirkel baru dengan pengguna aktif sebagai mentornya. Penjaga
  /// lapisan data (selain validasi form): hanya mentor terverifikasi untuk
  /// [mataKuliah] ([HasilTerbit.tidakBerhak]), dan jadwalnya tidak boleh
  /// bentrok dengan sesi mana pun yang ia ikuti atau pandu
  /// ([HasilTerbit.bentrok], 9-E1). Hasil ditolak tidak mengubah data.
  static HasilTerbit tambahSirkel({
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
    if (!mataKuliahMentorAktif.contains(mataKuliah)) {
      return const HasilTerbit.tidakBerhak();
    }
    final bentrok = cariBentrokJadwal(waktuMulai, durasi);
    if (bentrok != null) return HasilTerbit.bentrok(bentrok);

    final id = 's${_nomorBerikut++}';
    _sirkel.insert(
      0,
      Sirkel(
        id: id,
        mataKuliah: mataKuliah,
        judul: judul,
        deskripsi: deskripsi,
        cover: cover,
        waktuMulai: waktuMulai,
        durasi: durasi,
        lokasi: lokasi,
        level: levelBawaan,
        mentor: _aktif,
        anggota: const [],
        mode: mode,
        kuota: kuota,
      ),
    );
    _d.diikuti.add(id);
    _d.waktuGabung[id] = DateTime.now();
    return HasilTerbit.berhasil(id);
  }

  // ---------------- Urus sirkel oleh mentor (9-E3) ----------------
  // Dasar: fungsi lengkap untuk peran mentor — sirkel yang dibuat harus bisa
  // diurus (diubah atau dibatalkan), dan anggotanya selalu dikabari.

  /// Mengubah sirkel [id] milik pengguna aktif. Aturan: hanya mentor sirkel
  /// itu, hanya sebelum sesi dimulai, sirkel belum dibatalkan, mata kuliah
  /// TIDAK bisa diubah (tidak ada parameternya), kuota ≥ jumlah anggota saat
  /// ini, jadwal baru setelah [sekarang] dan tidak bentrok dengan jadwal mentor
  /// ([cariBentrokJadwal] dengan kecualiId = sirkel itu). Anggota tetap.
  /// Bila jadwal, durasi, mode, atau lokasi berubah, setiap anggota yang punya
  /// akun dikabari lewat notifikasi di data akunnya (simulasi).
  static HasilUbah ubahSirkel(
    String id, {
    String? judul,
    String? deskripsi,
    ModeBelajar? mode,
    String? lokasi,
    DateTime? waktuMulai,
    Duration? durasi,
    int? kuota,
    String? cover,
    DateTime? sekarang,
  }) {
    final waktu = sekarang ?? DateTime.now();
    final i = _sirkel.indexWhere((s) => s.id == id);
    if (i == -1) return const HasilUbah(StatusUbah.tidakDitemukan);
    final lama = _sirkel[i];
    if (lama.mentor.id != _aktif.id) {
      return const HasilUbah(StatusUbah.bukanMentor);
    }
    if (lama.dibatalkan) return const HasilUbah(StatusUbah.dibatalkan);
    if (!lama.waktuMulai.isAfter(waktu)) {
      return const HasilUbah(StatusUbah.sudahDimulai);
    }
    final mulaiBaru = waktuMulai ?? lama.waktuMulai;
    final durasiBaru = durasi ?? lama.durasi;
    if (!mulaiBaru.isAfter(waktu)) {
      return const HasilUbah(StatusUbah.waktuLewat);
    }
    if ((kuota ?? lama.kuota) < lama.anggota.length) {
      return const HasilUbah(StatusUbah.kuotaKurang);
    }
    final bentrok = cariBentrokJadwal(mulaiBaru, durasiBaru, kecualiId: id);
    if (bentrok != null) return HasilUbah.bentrok(bentrok);

    final baru = lama.copyWith(
      judul: judul,
      deskripsi: deskripsi,
      mode: mode,
      lokasi: lokasi,
      waktuMulai: mulaiBaru,
      durasi: durasiBaru,
      kuota: kuota,
      cover: cover,
    );
    _sirkel[i] = baru;

    final jadwalBerubah =
        baru.waktuMulai != lama.waktuMulai ||
        baru.durasi != lama.durasi ||
        baru.mode != lama.mode ||
        baru.lokasi != lama.lokasi;
    if (jadwalBerubah) {
      _kabariAnggota(
        baru,
        'Jadwal sirkel **${baru.judul}** diubah mentor: '
        '${formatTanggalJamSingkat(baru.waktuMulai)} · ${baru.lokasi}.',
        PesanSingkat.jadwalBerubah(baru.mataKuliah, baru.waktuMulai, waktu),
      );
    }
    return const HasilUbah(StatusUbah.berhasil);
  }

  /// Membatalkan sirkel [id] milik pengguna aktif: sirkel DITANDAI
  /// [Sirkel.dibatalkan] (tidak dihapus) dan setiap anggota yang punya akun
  /// dikabari. Ditolak bila bukan mentornya, sesi sudah dimulai, atau sudah
  /// dibatalkan. Notifikasi gema untuk mentor dikirim SirkelProvider.
  static HasilBatal batalkanSirkel(String id, {DateTime? sekarang}) {
    final waktu = sekarang ?? DateTime.now();
    final i = _sirkel.indexWhere((s) => s.id == id);
    if (i == -1) return HasilBatal.tidakDitemukan;
    final lama = _sirkel[i];
    if (lama.mentor.id != _aktif.id) return HasilBatal.bukanMentor;
    if (lama.dibatalkan) return HasilBatal.sudahDibatalkan;
    if (!lama.waktuMulai.isAfter(waktu)) return HasilBatal.sudahDimulai;

    final batal = lama.copyWith(dibatalkan: true);
    _sirkel[i] = batal;
    _kabariAnggota(
      batal,
      'Sirkel **${batal.judul}** (${formatTanggalJamSingkat(batal.waktuMulai)}) '
      'dibatalkan mentor.',
      PesanSingkat.dibatalkan(batal.judul),
    );
    return HasilBatal.berhasil;
  }

  /// Menambah notifikasi [teks] & [pesan] ke data akun SETIAP anggota [sirkel] yang
  /// punya akun terdaftar (bukan ke akun aktif). Peserta tanpa akun
  /// (PesertaContoh) tidak dicatat. Jenis jadwal + sirkelId, jadi ketukannya
  /// membuka Detail Sirkel.
  static void _kabariAnggota(Sirkel sirkel, String teks, PesanSingkat pesan) {
    for (final a in sirkel.anggota) {
      if (a.id == _aktif.id || !_akun.any((k) => k.userId == a.id)) continue;
      final data = _dataPengguna.putIfAbsent(a.id, () => _dataAwal(a.id));
      data.notifikasiTambahan.insert(
        0,
        Notifikasi(
          id: 'n-baru-${_nomorNotifikasi++}',
          teks: teks,
          pesan: pesan,
          waktu: _waktuBaru,
          grup: _grupHariIni,
          jenis: JenisNotifikasi.jadwal,
          belumDibaca: true,
          gambar: sirkel.cover,
          sirkelId: sirkel.id,
        ),
      );
    }
  }

  // ---------------- Jadwal & jam belajar ----------------
  /// Sesi sirkel yang diikuti (peserta atau mentor) yang belum selesai, urut waktu.
  /// Sesi yang sedang berlangsung tetap termasuk.
  static List<Sesi> jadwalPengguna([DateTime? sekarang]) {
    final waktu = sekarang ?? DateTime.now();
    return [
      for (final s in sirkelDiikuti)
        if (!s.sudahSelesai(waktu)) s.sesi,
    ]..sort((a, b) => a.waktu.compareTo(b.waktu));
  }

  /// Sesi sirkel yang diikuti yang sudah selesai, yang terbaru di atas.
  static List<Sesi> riwayatPengguna([DateTime? sekarang]) {
    final waktu = sekarang ?? DateTime.now();
    return [
      for (final s in sirkelDiikuti)
        if (s.sudahSelesai(waktu)) s.sesi,
    ]..sort((a, b) => b.waktu.compareTo(a.waktu));
  }

  static double get jumlahJamBelajar => jumlahJamBelajarSejak(DateTime.now());

  /// Riwayat awal (Nadia 22,5 jam, akun baru 0) + durasi setiap sirkel yang
  /// diikuti sebagai peserta dan sudah selesai. Sirkel yang digabung lewat
  /// aplikasi hanya dihitung bila sesinya dimulai setelah waktu bergabung.
  static double jumlahJamBelajarSejak(DateTime sekarang) {
    var menit = 0;
    for (final s in _sesiBelajarSelesai(sekarang)) {
      menit += s.durasi.inMinutes;
    }
    return _d.jamRiwayat + menit / 60;
  }

  /// Sirkel diikuti sebagai PESERTA yang sudah selesai dan dihitung sebagai
  /// jam belajar (sesi yang digabung lewat aplikasi hanya bila dimulai setelah
  /// waktu bergabung). Sirkel dibatalkan sudah tersaring [sirkelDiikuti].
  /// Dipakai bersama jam belajar Profil dan [ringkasanMingguIniSejak].
  static Iterable<Sirkel> _sesiBelajarSelesai(DateTime sekarang) =>
      sirkelDiikuti.where((s) {
        if (s.mentor.id == _aktif.id || !s.sudahSelesai(sekarang)) {
          return false;
        }
        final gabung = _d.waktuGabung[s.id];
        return gabung == null || !s.waktuMulai.isBefore(gabung);
      });

  /// 9-E3: ringkasan minggu ini untuk Beranda (lihat [ringkasanMingguIniSejak]).
  static ({int sesi, double jam}) get ringkasanMingguIni =>
      ringkasanMingguIniSejak(DateTime.now());

  /// Jumlah sesi selesai dan jam belajar MINGGU INI (Senin 00.00 s.d. Minggu
  /// 23.59 waktu lokal; acuan = waktu mulai sesi). Keputusan: hanya sesi
  /// sebagai PESERTA, dengan aturan yang sama dengan "Jam belajar" di Profil
  /// ([_sesiBelajarSelesai]); sesi yang dipandu tidak dihitung, karena jam
  /// membimbing sudah punya tempat sendiri (kartu status mentor). Jam riwayat
  /// sebelum aplikasi tidak termasuk (tidak bertanggal).
  static ({int sesi, double jam}) ringkasanMingguIniSejak(DateTime sekarang) {
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    // weekday: Senin = 1 … Minggu = 7.
    final senin = DateTime(
      hariIni.year,
      hariIni.month,
      hariIni.day - (hariIni.weekday - DateTime.monday),
    );
    final seninDepan = DateTime(senin.year, senin.month, senin.day + 7);
    var sesi = 0;
    var menit = 0;
    for (final s in _sesiBelajarSelesai(sekarang)) {
      if (s.waktuMulai.isBefore(senin) || !s.waktuMulai.isBefore(seninDepan)) {
        continue;
      }
      sesi++;
      menit += s.durasi.inMinutes;
    }
    return (sesi: sesi, jam: menit / 60);
  }

  // ---------------- Notifikasi ----------------
  /// Id tetap untuk notifikasi pengingat sesi.
  static const idPengingatSesi = 'n-sesi';
  static const idMentorDisetujui = 'n-mentor-disetujui';

  // Pengaturan pengingat sesi (diisi NotifikasiProvider dari PengaturanProvider).
  static bool _pengingatAktif = true;
  static int _pengingatMenit = 15;

  /// Mengatur pengingat sesi: [aktif] = Switch "Pengingat sesi", [menit] = Slider
  /// "Ingatkan N menit sebelum sesi" di Pengaturan.
  static void aturPengingat({required bool aktif, required int menit}) {
    _pengingatAktif = aktif;
    _pengingatMenit = menit;
  }

  static List<Notifikasi> get notifikasi => notifikasiSejak(DateTime.now());

  static int get jumlahNotifikasiBelumDibaca =>
      notifikasi.where((n) => n.belumDibaca).length;

  /// Menyusun daftar notifikasi pada waktu [sekarang]: kabar mentor disetujui
  /// (bila ada) → pengingat sesi terdekat (bila ada) → notifikasi tambahan → statis.
  static List<Notifikasi> notifikasiSejak(DateTime sekarang) {
    return [
      // Null-aware element: item hanya masuk daftar bila tidak null.
      ?_mentorDisetujui(sekarang),
      ?_pengingatSesi(sekarang),
      // Notifikasi statis milik akun demo Nadia, jadi tidak tampil di akun lain.
      for (final n in [
        ..._d.notifikasiTambahan,
        if (_aktif.id == AkunData.nadia.id) ..._notifikasiStatis,
      ])
        _d.notifikasiDibaca.contains(n.id) ? n.copyWith(belumDibaca: false) : n,
    ];
  }

  /// Pengingat untuk sesi pertama di jadwal yang belum dimulai; null bila tidak
  /// ada atau pengingat dimatikan. Bila sesi tinggal ≤ [_pengingatMenit] menit,
  /// teksnya menyebut sisa menit; bila belum, menyebut kapan akan diingatkan.
  static Notifikasi? _pengingatSesi(DateTime sekarang) {
    if (!_pengingatAktif) return null;
    final sesi = _sesiBerikutnya(sekarang);
    if (sesi == null) return null;
    final sirkel = cariSirkel(sesi.sirkelId);
    if (sirkel == null) return null;

    final kapan =
        '**Sesi ${sirkel.mataKuliah}** ${labelHariSesi(sesi.waktu, sekarang)} '
        'pukul ${formatJamMenit(sesi.waktu)}';
    final sisa = sesi.waktu.difference(sekarang).inMinutes;
    final sebentarLagi = sisa <= _pengingatMenit;
    final menit = sisa < 1 ? 1 : sisa;
    final teks = sebentarLagi
        ? '$kapan, mulai $menit menit lagi. Siapkan soal yang mau dibahas.'
        : '$kapan. Kamu diingatkan lagi $_pengingatMenit menit sebelum mulai.';

    return Notifikasi(
      id: idPengingatSesi,
      teks: teks,
      pesan: sebentarLagi
          ? PesanSingkat.sesiSebentarLagi(menit, sirkel.judul)
          : PesanSingkat.sesiMendatang(sesi.waktu, sekarang, sirkel.judul),
      waktu: _waktuPengingat,
      grup: _grupHariIni,
      jenis: JenisNotifikasi.sesi,
      belumDibaca: _d.pengingatDibaca != _kunciSesi(sesi),
      gambar: sirkel.mentor.avatar,
      sirkelId: sirkel.id,
    );
  }

  static Sesi? _sesiBerikutnya(DateTime sekarang) =>
      jadwalPengguna(sekarang)
          .where((s) => s.waktu.isAfter(sekarang))
          .firstOrNull;

  /// Kabar bahwa pengajuan mentor disetujui; null bila belum mengajukan atau
  /// peninjauannya belum selesai.
  static Notifikasi? _mentorDisetujui(DateTime sekarang) {
    if (_d.waktuPengajuan == null) return null;
    if (statusMentorSejak(sekarang) != StatusMentor.mentor) return null;

    return Notifikasi(
      id: idMentorDisetujui,
      teks:
          'Pengajuan mentor **disetujui**. Kamu bisa membuat sirkel untuk: '
          '${_d.mataKuliahDiajukan.join(', ')}.',
      pesan: PesanSingkat.mentorDisetujui(_d.mataKuliahDiajukan.length),
      waktu: _waktuBaru,
      grup: _grupHariIni,
      jenis: JenisNotifikasi.mentor,
      belumDibaca: !_d.notifikasiDibaca.contains(idMentorDisetujui),
    );
  }

  static String _kunciSesi(Sesi sesi) =>
      '${sesi.sirkelId}@${sesi.waktu.toIso8601String()}';

  static const _grupHariIni = 'Hari ini';
  static const _waktuBaru = 'Baru saja';
  static const _waktuPengingat = 'Pengingat jadwal';

  /// Menambah notifikasi baru di urutan teratas (grup "Hari ini", belum dibaca).
  /// Dipanggil lewat NotifikasiProvider oleh provider lain.
  static void tambahNotifikasi({
    required String teks,
    required PesanSingkat pesan,
    required JenisNotifikasi jenis,
    String? gambar,
    String? sirkelId,
  }) {
    _d.notifikasiTambahan.insert(
      0,
      Notifikasi(
        id: 'n-baru-${_nomorNotifikasi++}',
        teks: teks,
        pesan: pesan,
        waktu: _waktuBaru,
        grup: _grupHariIni,
        jenis: jenis,
        belumDibaca: true,
        gambar: gambar,
        sirkelId: sirkelId,
      ),
    );
  }

  static void tandaiNotifikasiDibaca(String id) {
    if (id == idPengingatSesi) {
      final sesi = _sesiBerikutnya(DateTime.now());
      if (sesi != null) _d.pengingatDibaca = _kunciSesi(sesi);
    } else {
      _d.notifikasiDibaca.add(id);
    }
  }

  static void tandaiSemuaNotifikasiDibaca() {
    for (final n in notifikasi) {
      tandaiNotifikasiDibaca(n.id);
    }
  }

  // ---------------- Materi ----------------
  static List<Materi> get semuaMateri => _materi;

  static Materi? cariMateri(String id) =>
      _materi.where((m) => m.id == id).firstOrNull;

  /// Bagian terakhir yang dibuka dari materi [id] (0 bila belum pernah dibuka).
  static int bagianTerakhirMateri(String id) => _d.bagianMateri[id] ?? 0;

  /// true bila materi [id] pernah dibuka di Pembaca (untuk tombol "Lanjut baca").
  static bool materiPernahDibuka(String id) => _d.bagianMateri.containsKey(id);

  /// Semester mata kuliah materi menurut kurikulum prodi pengguna aktif; bila
  /// mata kuliah itu tidak ada di prodinya, memakai prodi penyusun materi.
  static int? semesterMateri(Materi materi) {
    final milikProdi = KurikulumData.cari(
      materi.mataKuliah,
      prodi: _aktif.prodi,
    );
    if (milikProdi != null &&
        (milikProdi.prodi == _aktif.prodi ||
            milikProdi.prodi == MataKuliah.prodiUmum)) {
      return milikProdi.semester;
    }
    return KurikulumData.cari(materi.mataKuliah, prodi: materi.prodi)?.semester;
  }

  static void catatBagianMateri(String id, int bagian) {
    _d.bagianMateri[id] = bagian;
    tandaiMateriDibuka(id);
  }

  /// 9-E3: memindahkan [id] ke ujung urutan materi yang dibuka. Mengembalikan
  /// true bila urutannya berubah (materi lain dibuka sesudahnya).
  static bool tandaiMateriDibuka(String id) {
    final urutan = _d.urutanBukaMateri;
    if (urutan.isNotEmpty && urutan.last == id) return false;
    urutan
      ..remove(id)
      ..add(id);
    return true;
  }

  /// 9-E3: materi yang pernah dibuka, belum selesai, dan PALING TERAKHIR
  /// dibuka (kartu "Lanjutkan bacaan" Beranda); null bila tidak ada.
  static Materi? get materiTerakhirDibaca {
    for (final id in _d.urutanBukaMateri.reversed) {
      if (materiSelesaiDibaca(id)) continue;
      final materi = cariMateri(id);
      if (materi != null) return materi;
    }
    return null;
  }

  /// 9-E20: bagian materi [id] yang sudah dibaca (indeks mulai 0), satu-satunya
  /// sumber progres baca. Hanya bertambah, jadi membaca lagi tidak mengurangi
  /// apa pun.
  static Set<int> bagianDibacaMateri(String id) =>
      Set.unmodifiable(_d.bagianDibaca[id] ?? const <int>{});

  /// Mencatat bagian ke-[bagian] sudah dibaca; false bila sudah tercatat, atau
  /// materi & bagiannya tidak ada.
  static bool tandaiBagianDibaca(String id, int bagian) {
    final materi = cariMateri(id);
    if (materi == null || bagian < 0 || bagian >= materi.jumlahBagian) {
      return false;
    }
    return _d.bagianDibaca.putIfAbsent(id, () => {}).add(bagian);
  }

  /// true bila semua bagian materi [id] sudah dibaca (7-E3, 9-E20).
  static bool materiSelesaiDibaca(String id) {
    final dibaca = _d.bagianDibaca[id];
    // Kebanyakan materi belum dibaca sama sekali: tidak perlu dicari.
    if (dibaca == null || dibaca.isEmpty) return false;
    final materi = cariMateri(id);
    return materi != null && dibaca.length >= materi.jumlahBagian;
  }

  /// Mencatat semua bagian materi [id] sudah dibaca; false bila memang sudah.
  static bool tandaiMateriSelesai(String id) {
    if (materiSelesaiDibaca(id)) return false;
    final jumlah = cariMateri(id)?.jumlahBagian ?? 0;
    for (var i = 0; i < jumlah; i++) {
      tandaiBagianDibaca(id, i);
    }
    return jumlah > 0;
  }

  // ---------------- Lencana didapat (9-E1) ----------------
  /// Mencatat lencana [id] sebagai sudah didapat pengguna aktif. Mengembalikan
  /// true hanya saat pertama kali dicatat (untuk kabar lencana baru di 9-R2).
  /// Disimpan per akun, ikut reset dan berganti bersama akun.
  static bool catatLencanaDidapat(String id) => _d.lencanaDidapat.add(id);

  /// true bila lencana [id] pernah didapat pengguna aktif.
  static bool lencanaSudahDidapat(String id) => _d.lencanaDidapat.contains(id);

  /// 9-R9: menandai lencana [id] untuk dirayakan saat pertama kali tampil.
  static void tandaiLencanaBaru(String id) => _d.lencanaBelumDirayakan.add(id);

  /// 9-R9: true tepat sekali untuk setiap lencana yang ditandai
  /// [tandaiLencanaBaru]; panggilan berikutnya false.
  static bool ambilLencanaBaru(String id) =>
      _d.lencanaBelumDirayakan.remove(id);

  // ---------------- Manfaat mentor ----------------
  /// Jumlah sesi yang sudah dipandu. Mentor contoh memakai data riwayat ditambah
  /// sirkelnya yang sudah selesai; mentor baru dihitung dari sirkel buatannya.
  static int sesiDipandu(String userId, {DateTime? sekarang}) {
    final waktu = sekarang ?? DateTime.now();
    var jumlah = _sesiDipanduContoh[userId] ?? 0;
    for (final s in _sirkelAktif) {
      if (s.mentor.id == userId && s.sudahSelesai(waktu)) jumlah++;
    }
    return jumlah;
  }

  /// Jam membimbing = sesi dipandu × 90 menit (dibulatkan ke bawah).
  static int jamMembimbing(String userId, {DateTime? sekarang}) =>
      sesiDipandu(userId, sekarang: sekarang) *
      Sesi.durasiBawaan.inMinutes ~/
      60;

  static bool sertifikatTersedia(String userId, {DateTime? sekarang}) =>
      jamMembimbing(userId, sekarang: sekarang) >= jamMinimalSertifikat;

  // ---------------- Ulasan & penilaian ----------------
  /// Ulasan untuk [mentorId], yang terbaru di atas.
  static List<Ulasan> ulasanMentor(String mentorId) => [
    for (final u in [..._ulasanTambahan, ..._ulasanAwal])
      if (u.mentorId == mentorId) u,
  ];

  static int jumlahUlasan(String mentorId) => ulasanMentor(mentorId).length;

  /// Rata-rata bintang ulasan; bila belum ada ulasan memakai [AppUser.rating].
  static double? ratingMentor(String mentorId) {
    final daftar = ulasanMentor(mentorId);
    if (daftar.isEmpty) return _cariPengguna(mentorId)?.rating;
    final total = daftar.fold<int>(0, (jumlah, u) => jumlah + u.bintang);
    return total / daftar.length;
  }

  /// Sesi sirkel yang diikuti sebagai peserta, selesai dalam 7 hari terakhir,
  /// dan belum dinilai; yang terbaru di atas.
  static List<Sesi> sesiPerluDinilaiSejak(DateTime sekarang) {
    final dari = sekarang.subtract(const Duration(days: 7));
    return [
      for (final sesi in riwayatPengguna(sekarang))
        if (cariSirkel(sesi.sirkelId)?.mentor.id != _aktif.id &&
            sesi.waktuSelesai.isAfter(dari) &&
            !_d.sesiDinilai.contains(_kunciSesi(sesi)))
          sesi,
    ];
  }

  /// Menyimpan ulasan pengguna aktif untuk mentor sirkel dari [sesi] dan menandai
  /// sesi itu sudah dinilai. [bintang] dibatasi 1–5. 9-E3: mengembalikan false
  /// (tanpa perubahan) bila sirkel tidak ada atau sudah dibatalkan.
  static bool beriPenilaian({
    required Sesi sesi,
    required int bintang,
    String komentar = '',
  }) {
    final sirkel = cariSirkel(sesi.sirkelId);
    if (sirkel == null || sirkel.dibatalkan) return false;
    _ulasanTambahan.insert(
      0,
      Ulasan(
        id: 'ul-baru-${_nomorUlasan++}',
        mentorId: sirkel.mentor.id,
        sirkelId: sirkel.id,
        namaPenulis: _aktif.nama,
        bintang: bintang.clamp(1, 5),
        komentar: komentar.trim(),
        waktu: _waktuBaru,
      ),
    );
    _d.sesiDinilai.add(_kunciSesi(sesi));
    _d.bintangSesi[_kunciSesi(sesi)] = bintang.clamp(1, 5);
    return true;
  }

  /// Bintang yang diberikan pengguna aktif untuk [sesi]; null bila belum dinilai.
  static int? bintangSesi(Sesi sesi) => _d.bintangSesi[_kunciSesi(sesi)];

  // ---------------- Laporan sirkel ----------------
  static List<({String sirkelId, String alasan, String komentar})>
  get laporanTerkirim => List.unmodifiable(_laporan);

  /// Menyimpan laporan tentang sirkel (alasan dari [alasanLaporan]). Mengembalikan
  /// false bila sirkel tidak ada. Peninjauan disimulasikan, tidak ada tindak lanjut.
  static bool laporkanSirkel({
    required String sirkelId,
    required String alasan,
    String komentar = '',
  }) {
    if (cariSirkel(sirkelId) == null) return false;
    _laporan.add((
      sirkelId: sirkelId,
      alasan: alasan,
      komentar: komentar.trim(),
    ));
    return true;
  }

  // ---------------- Simpanan (bookmark) ----------------
  static bool sirkelDisimpan(String id) => _d.sirkelDisimpan.contains(id);

  static void toggleSimpanSirkel(String id) {
    // List.remove mengembalikan false bila id belum ada, jadi saat itu id ditambahkan.
    if (!_d.sirkelDisimpan.remove(id)) _d.sirkelDisimpan.add(id);
  }

  /// Sirkel yang disimpan, yang terakhir disimpan paling atas.
  static List<Sirkel> get sirkelTersimpan =>
      _d.sirkelDisimpan.reversed.map(cariSirkel).whereType<Sirkel>().toList();

  static bool materiDisimpan(String id) => _d.materiDisimpan.contains(id);

  static void toggleSimpanMateri(String id) {
    if (!_d.materiDisimpan.remove(id)) _d.materiDisimpan.add(id);
  }

  /// Materi yang disimpan, yang terakhir disimpan paling atas.
  static List<Materi> get materiTersimpan =>
      _d.materiDisimpan.reversed.map(cariMateri).whereType<Materi>().toList();

  /// Id yang disimpan sesuai urutan menyimpan (lama → baru). Dipakai halaman
  /// Simpanan untuk menghapus dan mengurungkan hapus di posisi semula.
  static List<String> get idSirkelDisimpan =>
      List.unmodifiable(_d.sirkelDisimpan);
  static List<String> get idMateriDisimpan =>
      List.unmodifiable(_d.materiDisimpan);
  static void aturSirkelDisimpan(List<String> ids) =>
      _d.sirkelDisimpan = List.of(ids);
  static void aturMateriDisimpan(List<String> ids) =>
      _d.materiDisimpan = List.of(ids);

  // ---------------- Riwayat pencarian Jelajah ----------------
  // Aturan isinya ada di fitur Jelajah (perbaruiRiwayat).
  static List<String> get riwayatPencarian =>
      List.unmodifiable(_d.riwayatPencarian);
  static void aturRiwayatPencarian(List<String> daftar) =>
      _d.riwayatPencarian = List.of(daftar);

  // ---------------- Test ----------------
  /// Mengembalikan semua data ke kondisi awal (Nadia sebagai pengguna aktif,
  /// tanggal sirkel relatif terhadap sekarang). Data disimpan statis, jadi tanpa
  /// ini perubahan di satu test (misalnya gabung) ikut terbawa ke test berikutnya.
  @visibleForTesting
  static void resetUntukTes() {
    _awalData = DateTime.now();
    _aktif = AkunData.nadia;
    _sirkel = SirkelData.buat(_awalData);
    _akun = List.of(AkunData.akunAwal);
    _penggunaBaru = [];
    _penggunaDiubah = {};
    _dataPengguna = {};
    _ulasanTambahan = [];
    _laporan = [];
    _nomorPengguna = 20;
    _nomorUlasan = 1;
    _nomorBerikut = 9;
    _nomorNotifikasi = 1;
    _pengingatAktif = true;
    _pengingatMenit = 15;
  }

  /// Jalan pintas test: menjadikan pengguna aktif mentor yang sudah terverifikasi
  /// untuk [mataKuliah], tanpa melewati syarat nilai dan peninjauan 30 detik.
  @visibleForTesting
  static void jadikanMentorUntukTes({required List<String> mataKuliah}) {
    _d.mataKuliahDiajukan = List.of(mataKuliah);
    _gantiPenggunaAktif(_aktif.copyWith(isMentor: true));
  }

  /// Jalan pintas test: menjadikan akun [email] pengguna aktif tanpa sandi.
  @visibleForTesting
  static void aktifkanAkunUntukTes(String email) {
    final akun = cariAkunEmail(email);
    final pengguna = akun == null ? null : _cariPengguna(akun.userId);
    if (pengguna != null) _aktif = pengguna;
  }
}
