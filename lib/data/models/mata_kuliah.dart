import '../../core/constants/app_assets.dart';

/// Rumpun keilmuan mata kuliah; menentukan sampul yang dipakai (hanya ada 6
/// aset sampul, jadi mata kuliah dikelompokkan ke 6 rumpun).
enum RumpunMataKuliah {
  /// Matematika, fisika, elektro hitungan → sampul kalkulus.
  matematika,

  /// Statistika, ekonomi kuantitatif, akuntansi → sampul statistika.
  statistika,

  /// Algoritma, struktur data, logika → sampul struktur data.
  algoritma,

  /// Pemrograman, rekayasa, sistem digital → sampul mobile.
  pemrograman,

  /// Basis data, sistem informasi, analitik → sampul basis data.
  data,

  /// Bahasa, mata kuliah umum, manajemen & bisnis → sampul bahasa Inggris.
  umum,
}

/// Satu mata kuliah di kurikulum (SIAKAD simulasi).
class MataKuliah {
  const MataKuliah({
    required this.kode,
    required this.nama,
    required this.sks,
    required this.semester,
    required this.prodi,
    required this.rumpun,
  });

  /// Kode unik, misalnya "TI101".
  final String kode;

  /// Nama tampilan; dipakai sebagai kunci mata kuliah di sirkel, KRS, dan transkrip.
  final String nama;
  final int sks;

  /// Semester kurikulum (1–8).
  final int semester;

  /// Nama prodi, atau [prodiUmum] untuk mata kuliah umum lintas prodi.
  final String prodi;
  final RumpunMataKuliah rumpun;

  /// Penanda prodi untuk mata kuliah umum (dipakai bersama semua prodi).
  static const prodiUmum = 'Umum';

  /// Sampul dari rumpun: aturan tetap agar mata kuliah serumpun bersampul sama.
  String get sampul => sampulRumpun(rumpun);

  static String sampulRumpun(RumpunMataKuliah rumpun) => switch (rumpun) {
    RumpunMataKuliah.matematika => AppAssets.coverKalkulus,
    RumpunMataKuliah.statistika => AppAssets.coverStatistika,
    RumpunMataKuliah.algoritma => AppAssets.coverStrukdat,
    RumpunMataKuliah.pemrograman => AppAssets.coverMobile,
    RumpunMataKuliah.data => AppAssets.coverBasisData,
    RumpunMataKuliah.umum => AppAssets.coverInggris,
  };
}
