/// Jadwal satu sesi belajar. Sejak Iterasi 6 satu sirkel = satu sesi pada tanggal
/// dan jam tertentu, jadi sesi diturunkan langsung dari `Sirkel.waktuMulai`.
class Sesi {
  const Sesi({
    required this.sirkelId,
    required this.waktu,
    this.durasi = durasiBawaan,
  });

  /// Lama sesi bawaan (dipakai bila sirkel tidak menentukan lain).
  static const durasiBawaan = Duration(minutes: 90);

  final String sirkelId;
  final DateTime waktu;
  final Duration durasi;

  DateTime get waktuSelesai => waktu.add(durasi);
}
