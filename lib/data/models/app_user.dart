/// Status pengguna sebagai mentor: peserta biasa, sedang mengajukan, atau sudah mentor.
enum StatusMentor { peserta, menunggu, mentor }

/// 7-R3: status satu mata kuliah bimbingan mentor. Terverifikasi = boleh dibuat
/// sirkelnya; menunggu = pengajuan tambahan sedang ditinjau; dilepas = mentor
/// berhenti memandu mata kuliah itu (boleh diajukan lagi).
enum StatusMataKuliahMentor { terverifikasi, menunggu, dilepas }

/// 7-R3: hasil melepas mata kuliah bimbingan. [masihMemandu] = ditolak karena
/// mentor masih memandu sirkel mendatang mata kuliah itu.
enum HasilLepasMataKuliah { berhasil, masihMemandu, tidakAda }

/// Data seorang pengguna Sirkel (peserta atau mentor).
class AppUser {
  const AppUser({
    required this.id,
    required this.nama,
    required this.prodi,
    required this.angkatan,
    required this.avatar,
    this.isMentor = false,
    this.rating,
    this.nim = '',
    this.email = '',
  });

  final String id;
  final String nama;
  final String prodi;
  final String angkatan;

  /// Path gambar avatar dari `AppAssets`; string kosong berarti belum punya foto
  /// (UserAvatar lalu menampilkan inisial nama).
  final String avatar;
  final bool isMentor;

  /// Hanya mentor yang punya rating, karena itu nullable.
  final double? rating;

  /// NIM 9 digit: 2 digit akhir tahun angkatan + 2 digit kode prodi + nomor urut.
  /// Dipakai untuk mencari data akademik (KRS, transkrip). Kosong = belum diisi.
  final String nim;

  /// Email kampus (berakhiran .ac.id).
  final String email;

  /// Salinan dengan nama, prodi, peran, atau avatar baru (dipakai Ubah profil).
  /// Id, angkatan, rating, NIM, dan email tetap sama.
  AppUser copyWith({
    String? nama,
    String? prodi,
    bool? isMentor,
    String? avatar,
  }) {
    return AppUser(
      id: id,
      nama: nama ?? this.nama,
      prodi: prodi ?? this.prodi,
      angkatan: angkatan,
      avatar: avatar ?? this.avatar,
      isMentor: isMentor ?? this.isMentor,
      rating: rating,
      nim: nim,
      email: email,
    );
  }
}
