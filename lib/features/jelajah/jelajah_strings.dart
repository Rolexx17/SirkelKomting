import 'filter_sheet.dart';

/// Teks statis layar Jelajah dan bottom sheet Filter.
class JelajahStrings {
  JelajahStrings._();

  // Jelajah
  static const judul = 'Jelajah sirkel';
  static const cariHint = 'Cari mata kuliah atau topik';
  static const tooltipFilter = 'Filter';
  static const chipHariIni = 'Hari ini';
  static const chipMingguIni = 'Minggu ini';
  static const kosongJudul = 'Sirkel tidak ditemukan';
  static const kosongPesan = 'Coba kata kunci atau filter lain.';
  static const kosongMingguIniJudul = 'Sesi minggu ini sudah selesai';
  static const kosongMingguIniPesan =
      'Matikan chip Minggu ini untuk melihat semua sirkel.';
  static const kosongHariIniJudul = 'Tidak ada sesi lagi hari ini';
  static const kosongHariIniPesan =
      'Matikan chip Hari ini untuk melihat semua sirkel.';
  static const buatSirkel = 'Buat sirkel';
  static const riwayatJudul = 'Pencarian terakhir';
  static const hapusRiwayat = 'Hapus dari riwayat';
  static String jumlahHasil(int n) => '$n sirkel';

  // Filter
  static const filterJudul = 'Filter sirkel';
  static const urutkan = 'Urutkan';
  static String labelUrutan(UrutanSirkel u) => switch (u) {
    UrutanSirkel.relevan => 'Paling sesuai',
    UrutanSirkel.terdekat => 'Jadwal terdekat',
    UrutanSirkel.kursiTerbanyak => 'Kursi terbanyak',
    UrutanSirkel.ratingMentor => 'Rating mentor',
  };
  static const mataKuliah = 'Mata kuliah';
  static const lebihSedikit = 'Tampilkan lebih sedikit';
  static const modeBelajar = 'Mode belajar';
  static const modeSemua = 'Semua';
  static const tanggal = 'Tanggal';
  static const kapanSaja = 'Kapan saja';
  static const pilihTanggal = 'Pilih tanggal';
  static const hapusTanggal = 'Hapus tanggal';
  static const jamMulai = 'Jam mulai';
  static String labelJam(int jam) => '${jam.toString().padLeft(2, '0')}.00';
  static String rentangJam(String dari, String sampai) => '$dari–$sampai';
  static const hanyaAdaKursi = 'Hanya yang masih ada kursi';
  static const hanyaAdaKursiSub = 'Sembunyikan sirkel yang penuh';
  static const reset = 'Reset';
  static String tampilkan(int n) => 'Tampilkan $n sirkel';
}
