import 'filter_sheet.dart';

/// Teks statis layar Jelajah dan bottom sheet Filter.
class JelajahStrings {
  JelajahStrings._();

  // Jelajah
  static const judul = 'Jelajah';
  static const subjudul = 'Cari teman belajar per mata kuliah';
  // 9-J1: pencarian juga mencocokkan nama mentor dan kode mata kuliah.
  static const cariHint = 'Cari mata kuliah, topik, atau mentor';
  static const tooltipFilter = 'Filter';
  // 9-J3: chip cepat KRS saya (sama dengan Ruang materi) + keadaan kosongnya.
  static const chipKrs = 'KRS saya';
  static const kosongKrsJudul = 'Sirkel KRS-mu belum dibuka';
  static const kosongKrsPesan =
      'Belum ada sirkel mendatang untuk mata kuliah semester ini. '
      'Lihat sirkel lain dulu, yuk.';
  static const chipHariIni = 'Hari ini';
  static const chipMingguIni = 'Minggu ini';
  static const kosongJudul = 'Belum ketemu sirkelnya';
  static const kosongPesan = 'Coba kata kunci lain, atau longgarkan filternya.';
  static const kosongMingguIniJudul = 'Sesi minggu ini sudah beres';
  static const kosongMingguIniPesan =
      'Matikan chip Minggu ini untuk melihat semua sirkel.';
  static const kosongHariIniJudul = 'Sesi hari ini sudah beres';
  static const kosongHariIniPesan =
      'Matikan chip Hari ini untuk melihat semua sirkel.';
  static const buatSirkel = 'Buat sirkel';

  // 7-J2: filter mata kuliah sebagai InputChip & EmptyState kontekstual.
  static const hapusFilterMataKuliah = 'Hapus filter mata kuliah';
  static String kosongMataKuliahJudul(String mataKuliah) =>
      'Belum ada sirkel $mataKuliah';
  static const kosongMataKuliahPesan =
      'Sesi mendatangnya belum ada, nih. Lihat sirkel lain dulu, yuk.';
  static const lihatSemuaSirkel = 'Lihat semua sirkel';
  static const jadiMentor = 'Jadi mentor';
  static const tambahMataKuliah = 'Tambah mata kuliah';
  static const lihatSemuaTanggal = 'Lihat semua tanggal';
  static const aturUlangFilter = 'Atur ulang filter';
  static const riwayatJudul = 'Pencarian terakhir';
  static const hapusRiwayat = 'Hapus dari riwayat';
  static String jumlahHasil(int n) => '$n sirkel mendatang';

  /// 8-J2: urutan yang sedang dipakai di samping jumlah hasil.
  static String urutanAktif(String urutan) => 'Urutan: $urutan';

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
  static String rentangJam(String dari, String sampai) => '$dari–$sampai';
  static const hanyaAdaKursi = 'Hanya yang masih ada kursi';
  static const hanyaAdaKursiSub = 'Sembunyikan sirkel yang penuh';
  static const reset = 'Atur ulang';
  static String tampilkan(int n) => 'Tampilkan $n sirkel';
}
