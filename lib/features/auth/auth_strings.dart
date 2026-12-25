import '../../core/constants/app_strings.dart';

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

  /// 9-R22: tautan di Daftar; kata berikutnya [masuk].
  static const sudahPunyaAkun = 'Sudah punya akun? ';

  // Lupa kata sandi (bottom sheet)
  static const lupaSandiJudul = 'Atur ulang kata sandi';
  static const lupaSandiPesan =
      'Masukkan email kampusmu. Kami akan mengirim tautan untuk membuat kata sandi baru.';
  static const kirimTautan = 'Kirim tautan';
  static String tautanTerkirim(String email) =>
      'Tautan atur ulang dikirim ke $email (simulasi)';

  // Daftar
  static const kembali = 'Kembali';
  static const daftarJudul = 'Buat akun';
  static const daftarSubjudul = 'Satu langkah lagi untuk menemukan sirkelmu.';
  static const labelNama = 'Nama lengkap';
  static const labelNim = 'NIM';
  // 7.5b: Sirkel khusus mahasiswa S1.
  static const helperNim = 'NIM mahasiswa S1, 9 digit';
  static String ringkasAkademik(
    String prodi,
    int angkatan,
    int semester,
    int jumlahKrs,
  ) =>
      // 7.5b: semester 9–14 tampil "Tingkat akhir" (AppStrings.labelSemester).
      '$prodi · Angkatan $angkatan · ${AppStrings.labelSemester(semester)} · '
      '$jumlahKrs mata kuliah KRS';
  static const infoMentor =
      'Ingin jadi mentor? Ajukan dari Profil setelah mendaftar.';
  // Kalimat persetujuan: hanya "ketentuan penggunaan" yang menjadi tautan (7-R1).
  static const setujuAwal = 'Saya setuju dengan ';
  static const tautanKetentuan = 'ketentuan penggunaan';
  // 9-R6 (V1): galat di bawah centang saat Buat akun ditekan tanpa persetujuan.
  static const ketentuanWajib =
      'Centang ketentuan penggunaan untuk melanjutkan';

  /// Label pembaca layar untuk membuka halaman Ketentuan dari baris centang.
  static const bukaKetentuan = 'Buka ketentuan penggunaan';
  static const buatAkun = 'Buat akun';
  static const akunDibuat = 'Akun berhasil dibuat';

  // Ketentuan penggunaan (7-R1)
  static const ketentuanJudul = 'Ketentuan penggunaan';
  static const ketentuanPengantar =
      'Dengan memakai Sirkel, kamu menyetujui hal berikut.';
  static const sayaMengerti = 'Saya mengerti';

  /// Poin ketentuan (judul, isi), tampil bernomor di KetentuanScreen (8-R3).
  static const poinKetentuan = [
    // 7.5b: Sirkel khusus mahasiswa S1.
    (
      'Sirkel untuk mahasiswa S1',
      'Mata kuliah dan mentor mengikuti kurikulum S1.',
    ),
    (
      'Data akademik',
      'NIM, KRS, dan transkrip hanya dipakai untuk mencocokkan mata kuliah dan memverifikasi mentor.',
    ),
    (
      'Sirkel gratis',
      'Mentor dan peserta tidak memungut bayaran dalam bentuk apa pun.',
    ),
    (
      'Jaga etika',
      'Bersikap sopan, hadir tepat waktu, dan kabari mentor bila batal ikut.',
    ),
    (
      'Sesi offline di kampus',
      'Sesi tatap muka hanya diadakan di ruang atau area kampus.',
    ),
    (
      'Laporkan pelanggaran',
      'Laporkan sirkel atau mentor yang melanggar; status mentor dapat dicabut.',
    ),
    ('Privasi', 'Data pribadimu tidak dibagikan ke pengguna lain tanpa izin.'),
    ('Penonaktifan akun', 'Akun yang melanggar ketentuan dapat dinonaktifkan.'),
  ];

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
