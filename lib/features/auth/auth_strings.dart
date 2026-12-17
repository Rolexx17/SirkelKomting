/// Teks statis layar Masuk dan Daftar.
class AuthStrings {
  AuthStrings._();

  // Kolom bersama
  static const labelEmail = 'Email kampus';
  static const labelSandi = 'Kata sandi';

  // Masuk
  static const masukJudul = 'Selamat datang kembali';
  static const masukSubjudul = 'Masuk untuk lanjut belajar bareng sirkelmu.';
  static const lupaSandi = 'Lupa kata sandi?';
  static const masuk = 'Masuk';
  static const emailBelumTerdaftar = 'Email belum terdaftar';
  static const sandiSalah = 'Kata sandi salah';
  static const belumPunyaAkun = 'Belum punya akun? ';
  static const daftar = 'Daftar';

  // Lupa kata sandi (bottom sheet)
  static const lupaSandiJudul = 'Atur ulang kata sandi';
  static const lupaSandiPesan =
      'Masukkan email kampusmu. Kami akan mengirim tautan untuk membuat kata sandi baru.';
  static const kirimTautan = 'Kirim tautan';
  static String tautanTerkirim(String email) =>
      'Tautan atur ulang dikirim ke $email (simulasi).';

  // Daftar
  static const kembali = 'Kembali';
  static const daftarJudul = 'Buat akun';
  static const daftarSubjudul = 'Satu langkah lagi untuk menemukan sirkelmu.';
  static const labelNama = 'Nama lengkap';
  static const labelNim = 'NIM';
  static String ringkasAkademik(
    String prodi,
    int angkatan,
    int semester,
    int jumlahKrs,
  ) =>
      '$prodi · Angkatan $angkatan · Semester $semester · '
      '$jumlahKrs mata kuliah KRS';
  static const infoMentor =
      'Ingin jadi mentor? Ajukan dari Profil setelah mendaftar.';
  static const setuju = 'Saya setuju dengan ketentuan penggunaan';
  static const buatAkun = 'Buat akun';
  static const akunDibuat = 'Akun berhasil dibuat';

  // Pesan validasi
  static const emailWajib = 'Email kampus wajib diisi';
  static const emailTidakValid =
      'Masukkan email kampus yang valid (berakhiran .ac.id)';
  static const sandiWajib = 'Kata sandi wajib diisi';
  static const sandiMinimal = 'Kata sandi minimal 6 karakter';
  static const sandiLemah = 'Kata sandi lemah';
  static const sandiSedang = 'Kata sandi sedang';
  static const sandiKuat = 'Kata sandi kuat';
  static const saranSandi =
      'Gunakan 8+ karakter, huruf besar & kecil, angka, dan simbol.';
  static const namaWajib = 'Nama lengkap wajib diisi';
  static const nimWajib = 'NIM wajib diisi';
  static const nimFormat = 'NIM terdiri dari 9 angka';
  static const nimTerdaftar = 'NIM sudah terdaftar';
  static const emailTerdaftar = 'Email sudah terdaftar';
}
