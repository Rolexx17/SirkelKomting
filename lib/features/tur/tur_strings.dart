/// Teks statis tur pengenalan akun baru (7-R2: judul + manfaat + petunjuk aksi).
class TurStrings {
  TurStrings._();

  /// Label aksesibilitas indikator titik, misalnya "Langkah 2 dari 6".
  static String langkah(int ke, int total) => 'Langkah $ke dari $total';
  static const lanjut = 'Lanjut';
  static const kembali = 'Kembali';

  // Kartu sambutan (sebelum langkah 1)
  static const sambutanJudul = 'Selamat datang di Sirkel';
  static const sambutanIsi =
      'Belajar bareng kakak tingkat per mata kuliah. Gratis, online atau di '
      'kampus.';
  static const mulaiTur = 'Mulai tur';

  // Kartu ringkasan (penutup)
  static const ringkasanJudul = 'Kamu siap belajar bareng!';
  static const ringkasanCari = 'Cari & gabung sirkel';
  static const ringkasanJadwal = 'Ikuti jadwal & lihat denah';
  static const ringkasanMateri = 'Baca materi';
  static const mulaiBelajar = 'Mulai belajar';

  // Langkah 1 — Beranda
  static const sesiJudul = 'Sesi terdekat';
  static const sesiIsi = 'Lihat sesi berikutnya tanpa membuka jadwal.';
  static const sesiPetunjuk = 'Ketuk kartu sesi untuk lanjut';
  static const mataKuliahJudul = 'Mata kuliahmu';
  static const mataKuliahIsi =
      'Mulai dari mata kuliah KRS-mu untuk mencari sirkel.';
  static const mataKuliahPetunjuk = 'Ketuk daftar mata kuliah untuk lanjut';

  // Langkah 2–4 — Jelajah
  static const cariJudul = 'Cari sirkel';
  static const cariIsi = 'Temukan sirkel lewat nama mata kuliah atau judulnya.';
  static const cariPetunjuk = 'Ketuk kolom cari untuk lanjut';
  static const filterJudul = 'Saring hasil';
  static const filterIsi = 'Pilih mode, jadwal, dan mata kuliah yang cocok.';
  static const filterPetunjuk = 'Ketuk tombol Filter untuk lanjut';
  static const kartuJudul = 'Gabung sirkel';
  static const kartuIsi = 'Buka kartu untuk melihat jadwal, lalu ketuk Gabung.';
  static const kartuPetunjuk = 'Ketuk kartu sirkel untuk lanjut';

  // Langkah 5 — Materi
  static const materiJudul = 'Ruang materi';
  static const materiIsi = 'Baca ringkasan materi tiap mata kuliah kapan saja.';
  static const materiPetunjuk = 'Ketuk tab Materi untuk lanjut';

  // Langkah 6 — Profil (peserta: Jadi mentor; mentor: tab Profil)
  static const mentorJudul = 'Jadi mentor';
  static const mentorIsi =
      'Semester 3 dengan nilai A-? Bantu adik tingkat dan dapat sertifikat.';
  static const mentorPetunjuk = 'Ketuk Jadi mentor untuk lanjut';
  static const profilJudul = 'Profil';
  static const profilIsi = 'Lihat status mentor, lencana, dan simpananmu.';
  static const profilPetunjuk = 'Ketuk tab Profil untuk lanjut';
}
