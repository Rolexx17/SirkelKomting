/// Teks statis tur pengenalan akun baru.
class TurStrings {
  TurStrings._();

  static String langkah(int ke, int total) => '$ke/$total';
  static const ketukSorotan = 'Ketuk bagian yang disorot';
  static const lanjut = 'Lanjut';
  static const selesai = 'Selesai';
  static const siapBelajar = 'Kamu siap belajar bareng!';

  // Langkah 1 — Beranda
  static const sesiJudul = 'Sesi terdekat';
  static const sesiIsi = 'Sesi berikutnya yang kamu ikuti tampil di sini.';
  static const mataKuliahJudul = 'Mata kuliahmu';
  static const mataKuliahIsi =
      'Mata kuliah KRS-mu. Sesi yang kamu ikuti nanti tampil di Beranda.';

  // Langkah 2–4 — Jelajah
  static const cariJudul = 'Cari sirkel';
  static const cariIsi = 'Ketik nama mata kuliah atau judul sirkel.';
  static const filterJudul = 'Saring hasil';
  static const filterIsi = 'Atur urutan, mode, dan mata kuliah di sini.';
  static const kartuJudul = 'Gabung sirkel';
  static const kartuIsi = 'Buka kartu sirkel, lalu ketuk Gabung.';

  // Langkah 5 — Materi
  static const materiJudul = 'Ruang materi';
  static const materiIsi = 'Ringkasan materi per mata kuliah ada di tab ini.';

  // Langkah 6 — Profil
  static const mentorJudul = 'Jadi mentor';
  static const mentorIsi =
      'Sudah semester 3 dengan nilai A-? Ajukan diri jadi mentor di sini.';
  static const profilJudul = 'Profil';
  static const profilIsi =
      'Status mentor, lencana, dan simpananmu ada di sini.';
}
