/// Teks statis layar Pengaturan, Bantuan & FAQ, dan Tentang Sirkel.
class PengaturanStrings {
  PengaturanStrings._();

  // Pengaturan
  static const judul = 'Pengaturan';
  static const tampilan = 'Tampilan';
  static const terang = 'Terang';
  static const gelap = 'Gelap';
  static const ikutiSistem = 'Ikuti sistem';
  static const notifikasi = 'Notifikasi';
  static const pengingatSesi = 'Pengingat sesi';
  static const pengingatSesiSub = 'Kabar di Notifikasi sebelum sesi dimulai';
  static String ingatkan(int menit) => 'Ingatkan $menit menit sebelum sesi';
  static String menit(int n) => '$n menit';

  // Bantuan & FAQ
  static const judulBantuan = 'Bantuan & FAQ';

  /// Pertanyaan dan jawaban singkat (ExpansionTile).
  static const faq = [
    (
      'Bagaimana cara bergabung ke sirkel?',
      'Buka Jelajah, pilih sirkel, lalu ketuk Gabung sirkel. Jadwalnya langsung '
          'masuk ke Sirkel saya. Sirkel yang penuh, sudah dimulai, atau bentrok '
          'dengan jadwalmu tidak bisa digabung.',
    ),
    (
      'Bagaimana cara menjadi mentor?',
      'Di Profil, ketuk Jadi mentor. Syaratnya minimal semester 3, IPK '
          'minimal 3,00, dan nilai mata kuliah minimal A-. Pengajuan ditinjau '
          'sebentar, kabarnya muncul di Notifikasi.',
    ),
    (
      'Di mana lokasi sesi offline?',
      'Buka detail sirkel atau sesi offline, lalu ketuk Lihat denah. Ruang '
          'tujuan disorot dan rute dari pintu masuk digambar putus-putus.',
    ),
    (
      'Bagaimana cara melaporkan sirkel?',
      'Di Detail Sirkel, ketuk menu titik tiga lalu Laporkan sirkel. Pilih '
          'alasan dan tambahkan keterangan bila perlu. Laporan dirahasiakan.',
    ),
    (
      'Dari mana data akademik saya?',
      'Prodi, angkatan, mata kuliah KRS, dan IPK dibaca dari NIM-mu di sistem '
          'akademik kampus. Data ini tidak bisa diubah dari aplikasi.',
    ),
    (
      'Bagaimana mengganti kata sandi?',
      'Di Profil, ketuk Ubah kata sandi. Masukkan sandi lama, lalu sandi baru '
          'minimal 6 karakter.',
    ),
    (
      'Bagaimana memberi nilai sesi?',
      'Setelah sesi selesai, buka Sirkel saya tab Riwayat lalu ketuk Beri '
          'nilai.',
    ),
    // 7.5b: Sirkel khusus mahasiswa S1.
    (
      'Apakah Sirkel bisa dipakai mahasiswa S2/S3?',
      'Saat ini belum. Sirkel khusus mahasiswa S1: mata kuliah dan mentor '
          'mengikuti kurikulum S1.',
    ),
  ];

  // Panduan pengguna baru (7-C2)
  static const panduanBaru = 'Panduan pengguna baru';
  static const panduanBaruSub = 'Lima langkah singkat bergambar';
  static const judulPanduan = 'Panduan pengguna';
  static const cobaSekarang = 'Coba sekarang';
  static const sebelumnya = 'Sebelumnya';
  static const berikutnya = 'Berikutnya';
  static const selesai = 'Selesai';
  static String langkahPanduan(int ke, int total) => 'Langkah $ke dari $total';

  /// Judul dan isi 5 langkah panduan, urut sesuai halaman.
  static const langkahPanduanIsi = [
    (
      'Kenali Sirkel',
      'Sirkel adalah kelompok belajar kecil per mata kuliah, dipandu kakak '
          'tingkat. Gratis, online atau di kampus.',
    ),
    (
      'Cari & gabung sirkel',
      'Cari mata kuliahmu di Jelajah, buka kartunya, lalu ketuk Gabung sirkel.',
    ),
    (
      'Ikuti jadwal & lihat denah',
      'Sesi yang kamu ikuti masuk ke Sirkel saya. Sesi offline punya denah '
          'ruangnya.',
    ),
    (
      'Baca materi',
      'Ringkasan materi tiap mata kuliah ada di tab Materi, lengkap dengan '
          'contoh soal.',
    ),
    (
      'Jadi mentor',
      'Semester 3 dengan nilai minimal A-? Bimbing adik tingkat dan dapatkan '
          'sertifikat kegiatan.',
    ),
  ];

  // Tentang Sirkel
  static const judulTentang = 'Tentang Sirkel';
  static String versi(String v) => 'Versi $v';
  static const versiAplikasi = '1.0.0';
  static const untukS1 = 'Untuk mahasiswa S1';
  static const masalahJudul = 'Kenapa Sirkel?';
  static const masalahIsi =
      'Banyak mahasiswa tertinggal di mata kuliah tertentu tetapi sungkan '
      'bertanya. Sirkel mempertemukan mereka dengan kakak tingkat yang sudah '
      'menguasai mata kuliah itu dalam kelompok kecil, online atau offline, gratis.';
  static const sdgJudul = 'SDG 4 · Target 4.3';
  static const sdgIsi =
      'Mendukung akses yang setara ke pendidikan tinggi yang berkualitas, '
      'lewat belajar bersama teman sebaya.';
  static const timJudul = 'Tim pengembang';
  static const timNama = 'SirkelKomting';
}
