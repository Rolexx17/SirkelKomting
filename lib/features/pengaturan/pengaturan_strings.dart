import 'package:flutter/material.dart' show ThemeMode;

import '../../state/pengaturan_provider.dart' show ModeGerak;

/// Teks statis layar Pengaturan, Bantuan & FAQ, dan Tentang Sirkel.
class PengaturanStrings {
  PengaturanStrings._();

  // Pengaturan
  static const judul = 'Pengaturan';
  static const tampilan = 'Tampilan';
  static const terang = 'Terang';
  static const gelap = 'Gelap';
  static const ikutiSistem = 'Ikuti sistem';

  // 9-C27: baris yang membuka sheet, dan nilainya saat ini.
  static const tema = 'Tema';
  static String namaTema(ThemeMode mode) => switch (mode) {
    ThemeMode.light => terang,
    ThemeMode.dark => gelap,
    ThemeMode.system => ikutiSistem,
  };
  static const gerakDanKaca = 'Gerak dan kaca';
  static String namaGerak(ModeGerak mode) => switch (mode) {
    ModeGerak.selaluTampil => gerakSelalu,
    ModeGerak.ikutiSistem => gerakSistem,
    ModeGerak.kurangi => gerakKurangi,
  };
  static String nilaiGerakDanKaca(
    ModeGerak mode, {
    required bool kurangiTransparansi,
  }) => '${namaGerak(mode)}${kurangiTransparansi ? ', tanpa kaca' : ''}';

  static const bagianMaskot = 'Maskot';
  // 9-R14: maskot di judul setiap halaman (9-C16).
  static const maskot = 'Tampilkan maskot';
  // 9-J14: maskot menyapa tanpa diketuk; 9-J20: dan bercerita fakta acak.
  static const sapaanMaskot = 'Sapaan dan fakta acak';
  // 9-J22: suara pendek.
  static const suara = 'Suara';
  // 9-C7: gerak & animasi.
  static const gerakSelalu = 'Selalu tampil';
  static const gerakSelaluSub = 'Walau animasi di HP dimatikan';
  static const gerakSistem = ikutiSistem;
  static const gerakSistemSub = 'Sesuai pengaturan animasi HP';
  static const gerakKurangi = 'Kurangi';
  static const gerakKurangiSub =
      'Tanpa geser dan pantul, cocok bila mudah pusing';
  // 9-C8: bahan kaca.
  static const kurangiTransparansi = 'Kurangi transparansi';
  static const kurangiTransparansiSub =
      'Bar, sheet, dan dialog kaca menjadi warna solid';
  static const notifikasi = 'Notifikasi';
  static const pengingatSesi = 'Pengingat sesi';
  static String menitSebelumnya(int menit) => '$menit menit sebelumnya';
  static const mati = 'Mati';
  static const ingatkanSaya = 'Ingatkan saya';
  static const pengingatSesiSub = 'Kabar di Notifikasi sebelum sesi dimulai';
  static String ingatkan(int menit) => 'Ingatkan $menit menit sebelum sesi';
  static String menit(int n) => '$n menit';

  // Bantuan & FAQ
  static const judulBantuan = 'Bantuan & FAQ';

  /// Pertanyaan dan jawaban singkat (ExpansionTile).
  static const faq = [
    (
      'Bagaimana cara bergabung ke sirkel?',
      // 9-C1: bentrok kini mencakup sesi yang kamu pandu (9-E1).
      'Buka Jelajah, buka kartu sirkel, lalu ketuk Gabung sirkel. Jadwalnya '
          'langsung masuk ke Sirkel saya. Sirkel yang penuh, sudah dimulai, atau '
          'bentrok dengan sesi yang kamu ikuti atau pandu tidak bisa digabung.',
    ),
    (
      'Bagaimana cara menjadi mentor?',
      'Di Profil, ketuk Jadi mentor. Syaratnya minimal semester 3, IPK '
          'minimal 3,00, dan nilai mata kuliah minimal A-. Pengajuan ditinjau '
          'sebentar, kabarnya muncul di Notifikasi.',
    ),
    (
      'Di mana lokasi sesi offline?',
      'Di Detail sirkel atau kartu sesi offline di Sirkel saya, ketuk Lihat '
          'denah. Ruang tujuan disorot dan rute dari pintu masuk digambar '
          'putus-putus.',
    ),
    (
      'Bagaimana cara melaporkan sirkel?',
      // 9-C1: nama layar = judul AppBar ("Detail sirkel").
      'Di Detail sirkel, ketuk menu titik tiga lalu Laporkan sirkel. Pilih '
          'alasan dan tambahkan keterangan bila perlu. Laporan dirahasiakan.',
    ),
    (
      'Dari mana data akademik saya?',
      'Prodi, angkatan, mata kuliah KRS, dan IPK dibaca dari NIM-mu di sistem '
          'akademik kampus. Data ini tidak bisa diubah dari aplikasi.',
    ),
    (
      'Bagaimana mengganti kata sandi?',
      // 9-C1: Ubah kata sandi ada di dalam sheet Ubah profil.
      'Di Profil, ketuk Ubah profil, lalu Ubah kata sandi. Masukkan sandi '
          'lama, lalu sandi baru minimal 6 karakter.',
    ),
    (
      'Bagaimana memberi nilai sesi?',
      // 9-C4: sejak 9-C2 penilaian juga bisa langsung dari kartu di Beranda.
      'Setelah sesi selesai, ketuk bintang di kartu penilaian Beranda. Bisa '
          'juga lewat Sirkel saya, tab Riwayat, lalu ketuk Beri nilai.',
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
      // 9-C1: tidak semua materi berisi contoh soal; sebut chip KRS saya.
      'Ringkasan materi tiap mata kuliah ada di tab Materi. Pilih KRS saya '
          'untuk materi semester ini.',
    ),
    (
      'Jadi mentor',
      // 9-C1: rumusan "minimal" sama dengan tur (9-R1).
      'Minimal semester 3 dan nilai mata kuliah minimal A-? Bimbing adik '
          'tingkat dan dapatkan sertifikat kegiatan.',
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
