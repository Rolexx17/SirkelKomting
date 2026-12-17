import '../../core/constants/app_assets.dart';
import '../models/akun.dart';
import '../models/app_user.dart';
import 'kurikulum_data.dart';

/// Pengguna dan akun contoh yang sudah terdaftar (simulasi, tanpa backend).
/// Semua akun contoh memakai kata sandi [kataSandiContoh].
class AkunData {
  AkunData._();

  static const kataSandiContoh = 'sirkel123';

  // ---------------- Peserta ----------------
  static const nadia = AppUser(
    id: 'u1',
    nama: 'Nadia Putri',
    prodi: KurikulumData.si,
    angkatan: '2026',
    avatar: AppAssets.avatarNadia,
    nim: '261200017',
    email: 'nadia.putri@kampus.ac.id',
  );

  /// Kakak tingkat demo calon mentor (Teknik Informatika 2023).
  static const kakakTingkat = AppUser(
    id: 'u10',
    nama: 'Andi Wijaya',
    prodi: KurikulumData.ti,
    angkatan: '2023',
    avatar: '',
    nim: '231100001',
    email: 'andi.wijaya@kampus.ac.id',
  );

  static const bima = AppUser(
    id: 'u7',
    nama: 'Bima Aditya',
    prodi: KurikulumData.ti,
    angkatan: '2025',
    avatar: AppAssets.avatarDimas,
    nim: '251100073',
    email: 'bima.aditya@kampus.ac.id',
  );
  static const putri = AppUser(
    id: 'u8',
    nama: 'Putri Ayu',
    prodi: KurikulumData.ak,
    angkatan: '2025',
    avatar: AppAssets.avatarSinta,
    nim: '252200019',
    email: 'putri.ayu@kampus.ac.id',
  );
  static const rizky = AppUser(
    id: 'u9',
    nama: 'Rizky Ramadhan',
    prodi: KurikulumData.mn,
    angkatan: '2024',
    avatar: AppAssets.avatarKevin,
    nim: '242100026',
    email: 'rizky.ramadhan@kampus.ac.id',
  );

  // ---------------- Mentor (satu atau dua per prodi) ----------------
  static const raka = AppUser(
    id: 'u2',
    nama: 'Raka Pratama',
    prodi: KurikulumData.ti,
    angkatan: '2023',
    avatar: AppAssets.avatarRaka,
    isMentor: true,
    rating: 4.9,
    nim: '231100045',
    email: 'raka.pratama@kampus.ac.id',
  );
  static const sinta = AppUser(
    id: 'u3',
    nama: 'Sinta Maharani',
    prodi: KurikulumData.ti,
    angkatan: '2023',
    avatar: AppAssets.avatarSinta,
    isMentor: true,
    rating: 4.8,
    nim: '231100088',
    email: 'sinta.maharani@kampus.ac.id',
  );
  static const dimas = AppUser(
    id: 'u4',
    nama: 'Dimas Saputra',
    prodi: KurikulumData.si,
    angkatan: '2023',
    avatar: AppAssets.avatarDimas,
    isMentor: true,
    rating: 4.7,
    nim: '231200052',
    email: 'dimas.saputra@kampus.ac.id',
  );
  static const lia = AppUser(
    id: 'u5',
    nama: 'Lia Angelina',
    prodi: KurikulumData.mn,
    angkatan: '2022',
    avatar: AppAssets.avatarLia,
    isMentor: true,
    rating: 4.8,
    nim: '222100031',
    email: 'lia.angelina@kampus.ac.id',
  );
  static const kevin = AppUser(
    id: 'u6',
    nama: 'Kevin Halim',
    prodi: KurikulumData.si,
    angkatan: '2022',
    avatar: AppAssets.avatarKevin,
    isMentor: true,
    rating: 4.9,
    nim: '221200064',
    email: 'kevin.halim@kampus.ac.id',
  );

  // Mentor tambahan tanpa foto (avatar inisial) agar setiap prodi punya mentor.
  static const maya = AppUser(
    id: 'u11',
    nama: 'Maya Lestari',
    prodi: KurikulumData.bd,
    angkatan: '2023',
    avatar: '',
    isMentor: true,
    rating: 4.8,
    nim: '231300041',
    email: 'maya.lestari@kampus.ac.id',
  );
  static const fajar = AppUser(
    id: 'u12',
    nama: 'Fajar Nugroho',
    prodi: KurikulumData.te,
    angkatan: '2022',
    avatar: '',
    isMentor: true,
    rating: 4.7,
    nim: '221400027',
    email: 'fajar.nugroho@kampus.ac.id',
  );
  static const citra = AppUser(
    id: 'u13',
    nama: 'Citra Ayuningtyas',
    prodi: KurikulumData.ak,
    angkatan: '2023',
    avatar: '',
    isMentor: true,
    rating: 4.9,
    nim: '232200058',
    email: 'citra.ayuningtyas@kampus.ac.id',
  );

  // Mentor angkatan 2022 (7-E1): memandu mata kuliah semester 7–8, Kerja
  // Praktik, dan Skripsi, karena mentor harus sudah lulus mata kuliahnya.
  // Lia (Manajemen), Kevin (SI), dan Fajar (TE) juga angkatan 2022.
  static const teguh = AppUser(
    id: 'u14',
    nama: 'Teguh Firmansyah',
    prodi: KurikulumData.ti,
    angkatan: '2022',
    avatar: AppAssets.avatarRaka,
    isMentor: true,
    rating: 4.7,
    nim: '221100057',
    email: 'teguh.firmansyah@kampus.ac.id',
  );
  static const hendra = AppUser(
    id: 'u15',
    nama: 'Hendra Gunawan',
    prodi: KurikulumData.bd,
    angkatan: '2022',
    avatar: AppAssets.avatarKevin,
    isMentor: true,
    rating: 4.8,
    nim: '221300036',
    email: 'hendra.gunawan@kampus.ac.id',
  );
  static const yosua = AppUser(
    id: 'u16',
    nama: 'Yosua Tambunan',
    prodi: KurikulumData.ak,
    angkatan: '2022',
    avatar: AppAssets.avatarDimas,
    isMentor: true,
    rating: 4.6,
    nim: '222200044',
    email: 'yosua.tambunan@kampus.ac.id',
  );

  /// Semua pengguna contoh (data awal, sebelum ada perubahan profil).
  static const semuaPengguna = [
    nadia,
    raka,
    sinta,
    dimas,
    lia,
    kevin,
    bima,
    putri,
    rizky,
    kakakTingkat,
    maya,
    fajar,
    citra,
    teguh,
    hendra,
    yosua,
  ];

  /// Semua pengguna contoh adalah akun terdaftar dengan sandi [kataSandiContoh].
  static final List<Akun> akunAwal = [
    for (final p in semuaPengguna)
      Akun(
        userId: p.id,
        email: p.email,
        nim: p.nim,
        kataSandi: kataSandiContoh,
      ),
  ];

  /// Nilai yang ditetapkan (bukan hasil acak deterministik) per NIM. Kakak tingkat
  /// demo: Kalkulus I A dan B. Inggris Akademik A- (lolos syarat mentor),
  /// Basis Data B (tidak lolos). Nilai mentor contoh untuk mata kuliah yang ia
  /// pandu ditetapkan A di DummyData (dari data sirkel).
  static const nilaiTetap = <String, Map<String, String>>{
    '231100001': {
      'Kalkulus I': 'A',
      'B. Inggris Akademik': 'A-',
      'Basis Data': 'B',
    },
  };
}
