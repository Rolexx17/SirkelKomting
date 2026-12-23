/// Teks statis tur pengenalan akun baru (7-R2: judul + manfaat; 9-R1: petunjuk
/// "Ketuk tab …" hanya untuk langkah tab, langkah lain memakai tombol Lanjut;
/// 9-R6: tur bisa dilewati; 9-R15: letak tabnya ditunjuk panah, bukan kata).
class TurStrings {
  TurStrings._();

  /// Label aksesibilitas indikator titik, misalnya "Langkah 2 dari 8".
  static String langkah(int ke, int total) => 'Langkah $ke dari $total';
  static const lanjut = 'Lanjut';
  static const kembali = 'Kembali';

  // 9-R6: tur boleh dilewati kapan saja; SnackBar memberi tahu jalan kembalinya.
  static const lewati = 'Lewati';
  static const turDilewati =
      'Tur bisa dibuka lagi dari Menu → Panduan aplikasi';

  // 9-R15: elemen yang disorot diketuk, tetapi aksinya akan meninggalkan tur.
  static const setelahTur = 'Bisa kamu coba setelah tur';

  // Kartu sambutan (sebelum langkah 1)
  static const sambutanJudul = 'Selamat datang di Sirkel';
  static const sambutanIsi =
      'Belajar bareng kakak tingkat per mata kuliah. Gratis, online atau di '
      'kampus.';
  static const mulaiTur = 'Mulai tur';

  // Kartu ringkasan (penutup)
  static const ringkasanJudul = 'Kamu siap belajar bareng!';

  // 9-R16: hanya bila maskotnya dinyalakan.
  static const perkenalanMaskot =
      'Aku ada di samping judul. Ketuk aku kalau butuh jalan pintas';
  static const ringkasanCari = 'Cari & gabung sirkel';
  static const ringkasanJadwal = 'Ikuti jadwal & lihat denah';
  static const ringkasanMateri = 'Baca materi';
  static const mulaiBelajar = 'Mulai belajar';

  // Langkah 1 — Beranda (lihat)
  static const sesiJudul = 'Sesi terdekat';
  static const sesiIsi = 'Lihat sesi berikutnya tanpa membuka jadwal.';
  static const mataKuliahJudul = 'Mata kuliahmu';
  static const mataKuliahIsi =
      'Mulai dari mata kuliah KRS-mu untuk mencari sirkel.';

  // Langkah 2 — tab Jelajah (tab)
  static const jelajahJudul = 'Jelajah';
  static const jelajahIsi = 'Semua sirkel yang bisa kamu ikuti ada di sini.';
  static const jelajahPetunjuk = 'Ketuk tab Jelajah';

  // Langkah 3–4 — Jelajah (lihat)
  static const cariJudul = 'Cari & saring';
  static const cariIsi =
      'Cari mata kuliah, topik, atau mentor, lalu saring mode dan jadwalnya.';
  static const kartuJudul = 'Gabung sirkel';
  static const kartuIsi =
      'Buka kartu untuk melihat jadwal & kursi, lalu Gabung.';

  // Langkah 5 — tab Materi (tab)
  static const materiJudul = 'Ruang materi';
  static const materiIsi = 'Baca ringkasan materi tiap mata kuliah kapan saja.';
  static const materiPetunjuk = 'Ketuk tab Materi';

  // Langkah 6 — Ruang materi (lihat; chipnya sungguh bisa dicoba)
  static const krsJudul = 'KRS saya';
  static const krsIsi = 'Materi mata kuliah KRS-mu ada di sini.';
  static const krsNyalaJudul = 'Ini materi KRS-mu';
  static const krsNyalaIsi = 'Hanya mata kuliah semester ini yang tampil.';

  // Langkah 7 — tab Profil (tab)
  static const profilJudul = 'Profil';
  static const profilIsi = 'Lihat status mentor, lencana, dan simpananmu.';
  static const profilPetunjuk = 'Ketuk tab Profil';

  // Langkah 8 — Profil (lihat; peserta: Jadi mentor, mentor: status mentor)
  static const mentorJudul = 'Jadi mentor';
  static const mentorIsi =
      'Minimal semester 3 dan nilai mata kuliah minimal A-? Bantu adik '
      'tingkat dan dapatkan sertifikat.';
  static const statusMentorJudul = 'Status mentor';
  static const statusMentorIsi =
      'Kelola mata kuliah yang kamu bimbing dan lihat manfaat mentor.';
}
