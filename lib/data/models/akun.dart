/// Akun yang terdaftar di Sirkel (simulasi, disimpan di memori).
class Akun {
  const Akun({
    required this.userId,
    required this.email,
    required this.nim,
    required this.kataSandi,
  });

  /// Id [AppUser] pemilik akun.
  final String userId;

  /// Email kampus (.ac.id); dibandingkan tanpa peka huruf besar/kecil.
  final String email;
  final String nim;
  final String kataSandi;

  Akun copyWith({String? kataSandi}) => Akun(
    userId: userId,
    email: email,
    nim: nim,
    kataSandi: kataSandi ?? this.kataSandi,
  );
}

/// Hasil percobaan masuk.
enum HasilMasuk { berhasil, emailTidakTerdaftar, sandiSalah }

/// Hasil pendaftaran akun baru.
enum HasilDaftar {
  berhasil,
  nimTidakValid,
  nimTerdaftar,
  emailTidakValid,
  emailTerdaftar,
}
