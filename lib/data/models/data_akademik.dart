/// Data akademik mahasiswa dari sistem akademik kampus (SIAKAD simulasi):
/// identitas, KRS semester berjalan, transkrip nilai, dan IPK.
///
/// Aplikasi tidak meminta pengguna mengetik prodi atau mata kuliah; semuanya
/// dibaca dari data ini berdasarkan NIM.
class DataAkademik {
  const DataAkademik({
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.angkatan,
    required this.semester,
    required this.krs,
    required this.transkrip,
    required this.ipk,
  });

  final String nim;

  /// Kosong bila data dibentuk dari NIM saja (nama diambil dari form Daftar).
  final String nama;
  final String prodi;

  /// Tahun masuk, misalnya 2025.
  final int angkatan;

  /// Semester berjalan pada saat data dibaca (1 = mahasiswa baru).
  final int semester;

  /// Mata kuliah yang diambil semester ini (Kartu Rencana Studi).
  final List<String> krs;

  /// Mata kuliah yang sudah ditempuh → nilai huruf, misalnya {'Kalkulus I': 'A'}.
  final Map<String, String> transkrip;
  final double ipk;
}
