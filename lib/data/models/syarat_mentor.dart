/// Hasil pemeriksaan syarat mentor untuk satu mata kuliah, misalnya
/// (lolos: false, alasan: "Nilai B+ (minimal A-)").
class SyaratMentor {
  const SyaratMentor({required this.lolos, required this.alasan});

  final bool lolos;

  /// Keterangan singkat yang bisa langsung ditampilkan sebagai subtitle.
  final String alasan;
}
