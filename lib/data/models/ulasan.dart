/// Ulasan peserta untuk seorang mentor setelah mengikuti sesi sirkelnya.
class Ulasan {
  const Ulasan({
    required this.id,
    required this.mentorId,
    required this.sirkelId,
    required this.namaPenulis,
    required this.bintang,
    this.komentar = '',
    required this.waktu,
  });

  final String id;
  final String mentorId;
  final String sirkelId;
  final String namaPenulis;

  /// Nilai 1–5.
  final int bintang;

  /// Boleh kosong (peserta cukup memberi bintang).
  final String komentar;

  /// Teks relatif, misalnya "3 hari lalu".
  final String waktu;
}
