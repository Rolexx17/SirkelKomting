import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../models/app_user.dart';
import '../models/data_akademik.dart';
import '../models/materi.dart';
import '../models/notifikasi.dart';
import '../models/sesi.dart';
import '../models/sirkel.dart';
import '../models/syarat_mentor.dart';
import '../models/ulasan.dart';
import '../util/waktu_data.dart';

/// Data contoh seluruh aplikasi (Bagian 11 brief), disimpan di memori selama aplikasi berjalan.
///
/// Data awal ditulis sebagai konstanta `...Awal`; data yang bisa berubah disimpan di
/// variabel privat dan hanya diubah lewat fungsi di kelas ini, sehingga semua layar
/// membaca sumber yang sama dan selalu sinkron.
class DummyData {
  DummyData._();

  // ---------------- Pengguna ----------------
  static const _nadiaAwal = AppUser(
    id: 'u1',
    nama: 'Nadia Putri',
    prodi: 'Sistem Informasi',
    angkatan: '2026',
    avatar: AppAssets.avatarNadia,
    nim: '261200017',
    email: 'nadia.putri@kampus.ac.id',
  );
  static const _raka = AppUser(
    id: 'u2',
    nama: 'Raka Pratama',
    prodi: 'Teknik Informatika',
    angkatan: '2023',
    avatar: AppAssets.avatarRaka,
    isMentor: true,
    rating: 4.9,
    nim: '231100045',
    email: 'raka.pratama@kampus.ac.id',
  );
  static const _sinta = AppUser(
    id: 'u3',
    nama: 'Sinta Maharani',
    prodi: 'Teknik Informatika',
    angkatan: '2023',
    avatar: AppAssets.avatarSinta,
    isMentor: true,
    rating: 4.8,
    nim: '231100088',
    email: 'sinta.maharani@kampus.ac.id',
  );
  static const _dimas = AppUser(
    id: 'u4',
    nama: 'Dimas Saputra',
    prodi: 'Sistem Informasi',
    angkatan: '2023',
    avatar: AppAssets.avatarDimas,
    isMentor: true,
    rating: 4.7,
    nim: '231200052',
    email: 'dimas.saputra@kampus.ac.id',
  );
  static const _lia = AppUser(
    id: 'u5',
    nama: 'Lia Angelina',
    prodi: 'Manajemen',
    angkatan: '2022',
    avatar: AppAssets.avatarLia,
    isMentor: true,
    rating: 4.8,
    nim: '222100031',
    email: 'lia.angelina@kampus.ac.id',
  );
  static const _kevin = AppUser(
    id: 'u6',
    nama: 'Kevin Halim',
    prodi: 'Sistem Informasi',
    angkatan: '2022',
    avatar: AppAssets.avatarKevin,
    isMentor: true,
    rating: 4.9,
    nim: '221200064',
    email: 'kevin.halim@kampus.ac.id',
  );

  // Peserta tambahan: s2 butuh 6 anggota dan s4 butuh 7 anggota, padahal hanya
  // ada 6 pengguna utama (termasuk mentornya). Mereka memakai ulang gambar
  // avatar yang ada (aset avatar hanya 6).
  static const _bima = AppUser(
    id: 'u7',
    nama: 'Bima Aditya',
    prodi: 'Teknik Informatika',
    angkatan: '2025',
    avatar: AppAssets.avatarDimas,
    nim: '251100073',
    email: 'bima.aditya@kampus.ac.id',
  );
  static const _putri = AppUser(
    id: 'u8',
    nama: 'Putri Ayu',
    prodi: 'Akuntansi',
    angkatan: '2025',
    avatar: AppAssets.avatarSinta,
    nim: '252200019',
    email: 'putri.ayu@kampus.ac.id',
  );
  static const _rizky = AppUser(
    id: 'u9',
    nama: 'Rizky Ramadhan',
    prodi: 'Manajemen',
    angkatan: '2024',
    avatar: AppAssets.avatarKevin,
    nim: '242100026',
    email: 'rizky.ramadhan@kampus.ac.id',
  );

  // ---------------- Mata kuliah ----------------
  // Urutannya sama dengan AppAssets.covers, jadi indeks mata kuliah = indeks sampulnya.
  static const _mataKuliah = [
    'Kalkulus I',
    'Struktur Data',
    'Basis Data',
    'Statistika',
    'Pemrograman Mobile',
    'B. Inggris Akademik',
  ];

  /// Semua pengguna contoh (data awal, sebelum ada perubahan profil).
  static const _penggunaContoh = [
    _nadiaAwal,
    _raka,
    _sinta,
    _dimas,
    _lia,
    _kevin,
    _bima,
    _putri,
    _rizky,
  ];

  // ---------------- Data akademik (SIAKAD simulasi) ----------------
  // Sirkel tidak meminta pengguna mengetik prodi atau mata kuliah. Semuanya
  // dibaca dari data akademik kampus berdasarkan NIM. Karena tanpa backend,
  // data itu disimulasikan di sini.

  /// Kode prodi pada digit ke-3 dan ke-4 NIM.
  static const kodeProdi = {
    '11': 'Teknik Informatika',
    '12': 'Sistem Informasi',
    '21': 'Manajemen',
    '22': 'Akuntansi',
  };

  static const _akademikContoh = <String, DataAkademik>{
    // Nadia: mahasiswa baru (semester 1 pada 2026/2027 Ganjil), belum punya nilai.
    '261200017': DataAkademik(
      nim: '261200017',
      nama: 'Nadia Putri',
      prodi: 'Sistem Informasi',
      angkatan: 2026,
      krs: ['Kalkulus I', 'Struktur Data', 'Basis Data', 'Statistika'],
      transkrip: {},
      ipk: 0,
    ),
    '231100045': DataAkademik(
      nim: '231100045',
      nama: 'Raka Pratama',
      prodi: 'Teknik Informatika',
      angkatan: 2023,
      krs: ['Rekayasa Perangkat Lunak', 'Kecerdasan Buatan'],
      transkrip: {
        'Kalkulus I': 'A',
        'B. Inggris Akademik': 'A',
        'Basis Data': 'A-',
        'Struktur Data': 'B+',
        'Statistika': 'B+',
      },
      ipk: 3.82,
    ),
    '231100088': DataAkademik(
      nim: '231100088',
      nama: 'Sinta Maharani',
      prodi: 'Teknik Informatika',
      angkatan: 2023,
      krs: ['Rekayasa Perangkat Lunak', 'Jaringan Komputer'],
      transkrip: {
        'Struktur Data': 'A',
        'Kalkulus I': 'A-',
        'Pemrograman Mobile': 'A-',
        'Basis Data': 'B+',
        'Statistika': 'B',
      },
      ipk: 3.71,
    ),
    '231200052': DataAkademik(
      nim: '231200052',
      nama: 'Dimas Saputra',
      prodi: 'Sistem Informasi',
      angkatan: 2023,
      krs: ['Analisis Proses Bisnis', 'Manajemen Proyek SI'],
      transkrip: {
        'Pemrograman Mobile': 'A',
        'Basis Data': 'A-',
        'Kalkulus I': 'B+',
        'Struktur Data': 'B+',
      },
      ipk: 3.65,
    ),
    '222100031': DataAkademik(
      nim: '222100031',
      nama: 'Lia Angelina',
      prodi: 'Manajemen',
      angkatan: 2022,
      krs: ['Seminar Manajemen'],
      transkrip: {
        'Statistika': 'A',
        'B. Inggris Akademik': 'A-',
        'Kalkulus I': 'B+',
      },
      ipk: 3.88,
    ),
    '221200064': DataAkademik(
      nim: '221200064',
      nama: 'Kevin Halim',
      prodi: 'Sistem Informasi',
      angkatan: 2022,
      krs: ['Tugas Akhir'],
      transkrip: {
        'Basis Data': 'A',
        'Struktur Data': 'A-',
        'Statistika': 'A-',
        'Pemrograman Mobile': 'B+',
      },
      ipk: 3.76,
    ),
    '251100073': DataAkademik(
      nim: '251100073',
      nama: 'Bima Aditya',
      prodi: 'Teknik Informatika',
      angkatan: 2025,
      krs: ['Struktur Data', 'Statistika', 'Pemrograman Mobile'],
      transkrip: {
        'Kalkulus I': 'B+',
        'B. Inggris Akademik': 'B',
        'Basis Data': 'B+',
      },
      ipk: 3.24,
    ),
    '252200019': DataAkademik(
      nim: '252200019',
      nama: 'Putri Ayu',
      prodi: 'Akuntansi',
      angkatan: 2025,
      krs: ['Statistika', 'Pemrograman Mobile'],
      transkrip: {'Kalkulus I': 'B', 'B. Inggris Akademik': 'B+'},
      ipk: 3.10,
    ),
    '242100026': DataAkademik(
      nim: '242100026',
      nama: 'Rizky Ramadhan',
      prodi: 'Manajemen',
      angkatan: 2024,
      krs: ['Statistika', 'B. Inggris Akademik'],
      transkrip: {'Kalkulus I': 'B', 'B. Inggris Akademik': 'B+'},
      ipk: 3.20,
    ),
  };

  // Data untuk NIM yang tidak ada di data contoh (akun baru dari Daftar).
  static const _krsSemesterAwal = ['Kalkulus I', 'B. Inggris Akademik', 'Basis Data'];
  static const _krsLanjutan = ['Struktur Data', 'Statistika', 'Pemrograman Mobile'];

  /// Minimal satu nilai A dan satu nilai B, agar alur syarat mentor bisa dicoba.
  static const _transkripLanjutan = {
    'Kalkulus I': 'A',
    'B. Inggris Akademik': 'A-',
    'Basis Data': 'B',
  };
  static const _ipkLanjutan = 3.45;

  /// NIM yang lebih tua dari ini (dalam tahun) dianggap tidak aktif lagi.
  static const _maksLamaKuliahTahun = 7;
  static final _polaNim = RegExp(r'^\d{9}$');

  /// Mencari data akademik dari NIM. Bila NIM tidak ada di data contoh tetapi
  /// formatnya valid (9 digit, kode prodi dikenal, angkatan masuk akal), data
  /// dibentuk dari NIM itu: angkatan dari 2 digit awal, prodi dari 2 digit berikutnya.
  /// Mengembalikan null bila NIM tidak dikenali.
  static DataAkademik? cariDataAkademik(String nim, {DateTime? sekarang}) {
    final bersih = nim.trim();
    final contoh = _akademikContoh[bersih];
    if (contoh != null) return contoh;
    if (!_polaNim.hasMatch(bersih)) return null;

    final prodi = kodeProdi[bersih.substring(2, 4)];
    if (prodi == null) return null;
    final angkatan = 2000 + int.parse(bersih.substring(0, 2));
    final tahunIni = tahunAkademikMulai(sekarang ?? DateTime.now());
    if (angkatan > tahunIni || angkatan < tahunIni - _maksLamaKuliahTahun) {
      return null;
    }

    // Angkatan tahun ini = mahasiswa baru: KRS semester 1, belum punya nilai.
    final mahasiswaBaru = angkatan == tahunIni;
    return DataAkademik(
      nim: bersih,
      nama: '',
      prodi: prodi,
      angkatan: angkatan,
      krs: mahasiswaBaru ? _krsSemesterAwal : _krsLanjutan,
      transkrip: mahasiswaBaru ? const {} : _transkripLanjutan,
      ipk: mahasiswaBaru ? 0.0 : _ipkLanjutan,
    );
  }

  /// Data akademik pengguna aktif. Bila NIM-nya kosong (data lama), dibentuk
  /// dari profilnya tanpa KRS dan transkrip.
  static DataAkademik get akademikAktif =>
      cariDataAkademik(_aktif.nim) ??
      DataAkademik(
        nim: _aktif.nim,
        nama: _aktif.nama,
        prodi: _aktif.prodi,
        angkatan: int.tryParse(_aktif.angkatan) ?? DateTime.now().year,
        krs: const [],
        transkrip: const {},
        ipk: 0,
      );

  /// KRS pengguna aktif yang ada di Sirkel, dengan urutan [daftarMataKuliah].
  static List<String> get mataKuliahKrs {
    final krs = akademikAktif.krs;
    return [for (final mk in _mataKuliah) if (krs.contains(mk)) mk];
  }

  // ---------------- Syarat mentor ----------------
  /// Urutan nilai huruf dari yang tertinggi.
  static const urutanNilai = ['A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'D', 'E'];
  static const nilaiMinimalMentor = 'A-';
  static const semesterMinimalMentor = 3;

  /// true bila [nilai] sama dengan atau lebih tinggi dari [nilaiMinimalMentor].
  static bool _nilaiMemenuhi(String nilai) {
    final posisi = urutanNilai.indexOf(nilai);
    return posisi != -1 && posisi <= urutanNilai.indexOf(nilaiMinimalMentor);
  }

  /// Memeriksa apakah pengguna aktif boleh membimbing [mataKuliah]. Urutan
  /// pemeriksaan: semester dulu, lalu ada/tidaknya nilai, lalu besar nilainya.
  static SyaratMentor cekSyaratMentor(String mataKuliah, {DateTime? sekarang}) {
    final akademik = akademikAktif;
    final semester = semesterSaatIni(akademik.angkatan, sekarang ?? DateTime.now());
    if (semester < semesterMinimalMentor) {
      return const SyaratMentor(
        lolos: false,
        alasan: 'Minimal semester $semesterMinimalMentor',
      );
    }
    final nilai = akademik.transkrip[mataKuliah];
    if (nilai == null) {
      return const SyaratMentor(
        lolos: false,
        alasan: 'Belum menempuh mata kuliah ini',
      );
    }
    if (!_nilaiMemenuhi(nilai)) {
      return SyaratMentor(
        lolos: false,
        alasan: 'Nilai $nilai (minimal $nilaiMinimalMentor)',
      );
    }
    return SyaratMentor(lolos: true, alasan: 'Nilai $nilai');
  }

  /// Mata kuliah Sirkel yang lolos syarat mentor untuk pengguna aktif saat ini.
  static List<String> get mataKuliahBisaDiajukan => [
        for (final mk in _mataKuliah)
          if (cekSyaratMentor(mk).lolos) mk,
      ];

  // ---------------- Sirkel ----------------
  static const levelBawaan = 'Pemula';

  /// Tempat sirkel offline: hanya ruang di area kampus agar peserta merasa aman.
  static const ruangKampus = [
    'Perpustakaan Lt. 2',
    'Ruang Diskusi A',
    'Ruang Diskusi B',
    'Lab Komputer 3',
    'Taman Kampus',
  ];
  static const platformOnline = ['Google Meet', 'Zoom', 'Discord'];

  static const _sirkelAwal = [
    Sirkel(
      id: 's1',
      mataKuliah: 'Kalkulus I',
      judul: 'Limit & Turunan',
      deskripsi:
          'Bahas konsep limit sampai aturan turunan lewat contoh soal UTS tahun lalu. Bawa soal yang bikin bingung, kita kupas bareng.',
      cover: AppAssets.coverKalkulus,
      hari: 'Kamis',
      jam: '19.00',
      lokasi: 'Google Meet',
      level: levelBawaan,
      mentor: _raka,
      anggota: [_nadiaAwal, _sinta, _dimas, _lia, _kevin],
      mode: ModeBelajar.online,
      kuota: 8,
    ),
    Sirkel(
      id: 's2',
      mataKuliah: 'Struktur Data',
      judul: 'Tree & Graph',
      deskripsi:
          'Latihan traversal tree dan graph langsung di papan tulis. Cocok untuk yang masih bingung membedakan BFS dan DFS.',
      cover: AppAssets.coverStrukdat,
      hari: 'Sabtu',
      jam: '10.00',
      lokasi: 'Perpustakaan Lt. 2',
      level: levelBawaan,
      mentor: _sinta,
      anggota: [_nadiaAwal, _raka, _dimas, _lia, _kevin, _bima],
      mode: ModeBelajar.offline,
      kuota: 10,
    ),
    Sirkel(
      id: 's3',
      mataKuliah: 'Basis Data',
      judul: 'Normalisasi 1NF–3NF',
      deskripsi:
          'Kupas normalisasi tabel dari 1NF sampai 3NF memakai studi kasus sederhana. Bawa laptop kalau ada.',
      cover: AppAssets.coverBasisData,
      hari: 'Rabu',
      jam: '16.00',
      lokasi: 'Ruang Diskusi B',
      level: levelBawaan,
      mentor: _kevin,
      anggota: [_nadiaAwal, _lia, _dimas],
      mode: ModeBelajar.offline,
      kuota: 6,
    ),
    Sirkel(
      id: 's4',
      mataKuliah: 'Statistika',
      judul: 'Uji Hipotesis',
      deskripsi:
          'Belajar menentukan H0 dan H1 lalu memilih uji yang tepat. Kita kerjakan soal latihan bareng sampai paham.',
      cover: AppAssets.coverStatistika,
      hari: 'Jumat',
      jam: '20.00',
      lokasi: 'Zoom',
      level: levelBawaan,
      mentor: _lia,
      anggota: [_raka, _sinta, _dimas, _kevin, _bima, _putri, _rizky],
      mode: ModeBelajar.online,
      kuota: 8,
    ),
    Sirkel(
      id: 's5',
      mataKuliah: 'Pemrograman Mobile',
      judul: 'Layout di Flutter',
      deskripsi:
          'Praktik menyusun Row, Column, dan Stack sampai tampilan rapi di berbagai ukuran layar.',
      cover: AppAssets.coverMobile,
      hari: 'Selasa',
      jam: '18.30',
      lokasi: 'Discord',
      level: levelBawaan,
      mentor: _dimas,
      anggota: [_sinta, _kevin, _bima, _putri],
      mode: ModeBelajar.online,
      kuota: 8,
    ),
    Sirkel(
      id: 's6',
      mataKuliah: 'B. Inggris Akademik',
      judul: 'Latihan Presentasi',
      deskripsi:
          'Latihan presentasi singkat dalam bahasa Inggris dengan suasana santai. Salah ucap itu wajar, yang penting berani mencoba.',
      cover: AppAssets.coverInggris,
      hari: 'Senin',
      jam: '15.00',
      lokasi: 'Taman Kampus',
      level: levelBawaan,
      mentor: _raka,
      anggota: [_lia, _rizky],
      mode: ModeBelajar.offline,
      kuota: 6,
    ),
    // Sengaja dijadwalkan Kamis 19.30, bertabrakan dengan Kalkulus I (Kamis
    // 19.00–20.30) yang sudah diikuti, untuk fitur peringatan jadwal bentrok.
    Sirkel(
      id: 's7',
      mataKuliah: 'Pemrograman Mobile',
      judul: 'State Management',
      deskripsi:
          'Memahami setState, mengangkat state ke induk, dan kapan widget dibangun ulang.',
      cover: AppAssets.coverMobile,
      hari: 'Kamis',
      jam: '19.30',
      lokasi: 'Zoom',
      level: levelBawaan,
      mentor: _dimas,
      anggota: [_bima, _rizky],
      mode: ModeBelajar.online,
      kuota: 6,
    ),
  ];

  static const _diikutiAwal = ['s1', 's2', 's3'];

  /// Rentang jadwal sesi yang ditampilkan, mulai sekarang.
  static const rentangJadwalHari = 14;

  // ---------------- Materi ----------------
  static const _materi = [
    Materi(
      id: 'm1',
      judul: 'Rangkuman Limit Fungsi',
      format: 'PDF',
      mataKuliah: 'Kalkulus I',
      cover: AppAssets.coverKalkulus,
      waktu: '2 hari lalu',
      halaman: 12,
      pengunggah: _raka,
      isi: [
        'Definisi limit dan notasinya',
        'Limit kiri & limit kanan',
        'Limit tak hingga',
        '5 contoh soal UTS + pembahasan',
      ],
      catatan: [
        'Limit menyatakan nilai yang didekati f(x) ketika x mendekati suatu bilangan, ditulis lim x→c f(x).',
        'Limit ada bila nilai pendekatan dari kiri dan kanan sama.',
        'Limit tak hingga terjadi bila nilai fungsi membesar atau mengecil tanpa batas saat x mendekati suatu titik.',
        'Soal disusun dari yang mudah ke sulit; coba kerjakan dulu sebelum membaca pembahasannya.',
      ],
    ),
    Materi(
      id: 'm2',
      judul: 'Cheat Sheet Traversal Tree',
      format: 'PNG',
      mataKuliah: 'Struktur Data',
      cover: AppAssets.coverStrukdat,
      waktu: '3 hari lalu',
      halaman: 1,
      pengunggah: _sinta,
      isi: [
        'Preorder, inorder, dan postorder',
        'Level order (BFS)',
        'Contoh tree dan urutan kunjungannya',
      ],
      catatan: [
        'Ketiganya berbeda pada kapan simpul akar dikunjungi: sebelum, di antara, atau sesudah anak-anaknya.',
        'Simpul dikunjungi per tingkat dari atas ke bawah dengan bantuan antrean (queue).',
        'Satu tree yang sama ditelusuri dengan keempat cara agar perbedaannya mudah dibandingkan.',
      ],
    ),
    Materi(
      id: 'm3',
      judul: 'Contoh Soal 3NF',
      format: 'PDF',
      mataKuliah: 'Basis Data',
      cover: AppAssets.coverBasisData,
      waktu: '4 hari lalu',
      halaman: 6,
      pengunggah: _kevin,
      isi: [
        'Ulasan singkat 1NF dan 2NF',
        'Ketergantungan transitif',
        '3 soal normalisasi + pembahasan',
      ],
      catatan: [
        '1NF menghapus nilai berulang dalam satu kolom; 2NF menghapus ketergantungan pada sebagian kunci.',
        'Terjadi bila kolom bukan kunci bergantung pada kolom bukan kunci lain, bukan langsung pada kunci utama.',
        'Setiap soal dimulai dari tabel mentah lalu dipecah bertahap sampai memenuhi 3NF.',
      ],
    ),
    Materi(
      id: 'm4',
      judul: 'Latihan Uji-t',
      format: 'PDF',
      mataKuliah: 'Statistika',
      cover: AppAssets.coverStatistika,
      waktu: '5 hari lalu',
      halaman: 8,
      pengunggah: _lia,
      isi: [
        'Menyusun H0 dan H1',
        'Uji-t satu sampel',
        'Uji-t dua sampel independen',
        '4 soal latihan + kunci jawaban',
      ],
      catatan: [
        'H0 menyatakan tidak ada perbedaan, sedangkan H1 adalah dugaan yang ingin dibuktikan.',
        'Uji ini membandingkan rata-rata satu sampel dengan satu nilai acuan.',
        'Uji ini membandingkan rata-rata dua kelompok yang tidak saling berhubungan.',
        'Kerjakan berurutan: hipotesis, statistik uji, nilai kritis, lalu kesimpulan.',
      ],
    ),
  ];

  // ---------------- Notifikasi ----------------
  // Notifikasi tetap (n1 "dimulai 1 jam lagi" dihapus; pengingat sesi kini dibuat
  // otomatis dari jadwal, lihat [notifikasiSejak]).
  static const _notifikasiStatis = [
    Notifikasi(
      id: 'n2',
      teks: '**Sinta** membagikan materi baru: Cheat Sheet Traversal Tree.',
      waktu: '15.20',
      grup: 'Hari ini',
      jenis: JenisNotifikasi.materi,
      belumDibaca: true,
      gambar: AppAssets.avatarSinta,
      sirkelId: 's2',
    ),
    Notifikasi(
      id: 'n3',
      teks: 'Kamu diterima di sirkel **Basis Data · Normalisasi**.',
      waktu: 'Kemarin',
      grup: 'Minggu ini',
      jenis: JenisNotifikasi.diterima,
      gambar: AppAssets.coverBasisData,
      sirkelId: 's3',
    ),
    Notifikasi(
      id: 'n4',
      teks: 'Lencana baru: **Rajin Hadir**. Kamu hadir 3 sesi berturut-turut.',
      waktu: '2 hari lalu',
      grup: 'Minggu ini',
      jenis: JenisNotifikasi.lencana,
    ),
    Notifikasi(
      id: 'n5',
      teks: '**Kevin** mengubah jadwal sirkel Basis Data menjadi Rabu, 16.00.',
      waktu: '3 hari lalu',
      grup: 'Minggu ini',
      jenis: JenisNotifikasi.jadwal,
      gambar: AppAssets.avatarKevin,
      sirkelId: 's3',
    ),
  ];

  // ---------------- Ulasan mentor ----------------
  static const _ulasanAwal = [
    Ulasan(
      id: 'ul1',
      mentorId: 'u2',
      sirkelId: 's1',
      namaPenulis: 'Dimas Saputra',
      bintang: 5,
      komentar: 'Penjelasan limitnya runtut, contoh soalnya mirip UTS.',
      waktu: '2 hari lalu',
    ),
    Ulasan(
      id: 'ul2',
      mentorId: 'u2',
      sirkelId: 's6',
      namaPenulis: 'Rizky Ramadhan',
      bintang: 5,
      komentar: 'Suasananya santai, jadi berani mencoba presentasi.',
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul3',
      mentorId: 'u2',
      sirkelId: 's1',
      namaPenulis: 'Lia Angelina',
      bintang: 5,
      waktu: '2 minggu lalu',
    ),
    Ulasan(
      id: 'ul4',
      mentorId: 'u3',
      sirkelId: 's2',
      namaPenulis: 'Bima Aditya',
      bintang: 5,
      komentar: 'Latihan di papan tulis bikin BFS dan DFS jadi jelas.',
      waktu: '3 hari lalu',
    ),
    Ulasan(
      id: 'ul5',
      mentorId: 'u3',
      sirkelId: 's2',
      namaPenulis: 'Kevin Halim',
      bintang: 4,
      komentar: 'Materinya padat, semoga waktunya ditambah.',
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul6',
      mentorId: 'u3',
      sirkelId: 's2',
      namaPenulis: 'Lia Angelina',
      bintang: 5,
      waktu: '2 minggu lalu',
    ),
    Ulasan(
      id: 'ul7',
      mentorId: 'u4',
      sirkelId: 's5',
      namaPenulis: 'Putri Ayu',
      bintang: 5,
      komentar: 'Contoh layout-nya langsung bisa dipraktikkan.',
      waktu: '4 hari lalu',
    ),
    Ulasan(
      id: 'ul8',
      mentorId: 'u4',
      sirkelId: 's7',
      namaPenulis: 'Rizky Ramadhan',
      bintang: 4,
      komentar: 'Seru, tapi temponya agak cepat.',
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul9',
      mentorId: 'u4',
      sirkelId: 's5',
      namaPenulis: 'Kevin Halim',
      bintang: 5,
      waktu: '3 minggu lalu',
    ),
    Ulasan(
      id: 'ul10',
      mentorId: 'u5',
      sirkelId: 's4',
      namaPenulis: 'Bima Aditya',
      bintang: 5,
      komentar: 'Cara memilih uji statistiknya mudah diingat.',
      waktu: '2 hari lalu',
    ),
    Ulasan(
      id: 'ul11',
      mentorId: 'u5',
      sirkelId: 's4',
      namaPenulis: 'Putri Ayu',
      bintang: 4,
      waktu: '1 minggu lalu',
    ),
    Ulasan(
      id: 'ul12',
      mentorId: 'u5',
      sirkelId: 's4',
      namaPenulis: 'Rizky Ramadhan',
      bintang: 5,
      komentar: 'Soal latihannya pas, tidak terlalu sulit.',
      waktu: '2 minggu lalu',
    ),
    Ulasan(
      id: 'ul13',
      mentorId: 'u6',
      sirkelId: 's3',
      namaPenulis: 'Dimas Saputra',
      bintang: 5,
      komentar: 'Studi kasus normalisasinya dekat dengan tugas kuliah.',
      waktu: '5 hari lalu',
    ),
    Ulasan(
      id: 'ul14',
      mentorId: 'u6',
      sirkelId: 's3',
      namaPenulis: 'Lia Angelina',
      bintang: 5,
      komentar: 'Penjelasannya sabar dan jelas.',
      waktu: '2 minggu lalu',
    ),
  ];

  // ---------------- Manfaat mentor ----------------
  /// Riwayat sesi yang sudah dipandu mentor contoh (sebelum data aplikasi dimulai).
  static const _sesiDipanduContoh = {
    'u2': 24,
    'u3': 16,
    'u4': 20,
    'u5': 12,
    'u6': 6,
  };

  /// Jam membimbing minimal agar Sertifikat Mentor Sebaya bisa diunduh. Sertifikat
  /// adalah bukti kegiatan yang bisa dilampirkan untuk poin keaktifan/SKPI (simulasi).
  static const jamMinimalSertifikat = 10;

  // ---------------- Laporan sirkel ----------------
  static const alasanLaporan = [
    'Mentor tidak hadir',
    'Materi tidak sesuai',
    'Perilaku tidak pantas',
    'Lokasi tidak aman',
    'Lainnya',
  ];

  // ---------------- Akun & jam belajar ----------------
  /// Kata sandi akun demo Nadia (simulasi, hanya di memori).
  static const kataSandiContoh = 'sirkel123';

  /// Jam belajar Nadia sebelum data aplikasi dimulai. Akun baru mulai dari 0.
  static const _jamRiwayatNadia = 24.0;

  // ---------------- State yang bisa berubah ----------------
  // Diisi dari data awal; resetUntukTes() mengembalikannya ke kondisi ini.
  static AppUser _aktif = _nadiaAwal;
  static List<Sirkel> _sirkel = List.of(_sirkelAwal);
  static List<String> _diikuti = List.of(_diikutiAwal);

  /// Waktu data aplikasi mulai dicatat. Jam belajar sebelum waktu ini sudah
  /// termasuk di [_jamRiwayat]; sesi sesudahnya dihitung dari jadwal.
  static DateTime _awalData = DateTime.now();

  /// Waktu pengguna aktif bergabung/membuat sirkel di aplikasi (id sirkel → waktu).
  /// Sirkel awal Nadia tidak tercatat di sini karena sudah diikuti sejak lama.
  static Map<String, DateTime> _waktuGabung = {};

  static double _jamRiwayat = _jamRiwayatNadia;
  static String _kataSandi = kataSandiContoh;

  /// Mata kuliah yang diajukan (dan setelah disetujui, dibimbing) pengguna aktif.
  static List<String> _mataKuliahDiajukan = [];

  /// Ulasan yang ditulis pengguna aktif; terbaru di indeks 0.
  static List<Ulasan> _ulasanTambahan = [];

  /// Kunci sesi (lihat [_kunciSesi]) yang sudah dinilai pengguna aktif.
  static Set<String> _sesiDinilai = {};
  static List<({String sirkelId, String alasan, String komentar})> _laporan = [];

  /// Nomor id pengguna baru berikutnya (u10, u11, ...).
  static int _nomorPengguna = 10;
  static int _nomorUlasan = 1;

  /// Notifikasi dari aksi pengguna (gabung, terbitkan, ajukan mentor); terbaru di indeks 0.
  static List<Notifikasi> _notifikasiTambahan = [];

  /// Id notifikasi statis/tambahan yang sudah dibaca.
  static Set<String> _notifikasiDibaca = {};

  /// Kunci sesi (sirkel + waktu) yang pengingatnya sudah dibaca. Bila sesi terdekat
  /// berganti, kuncinya berbeda sehingga pengingat baru tampil belum dibaca lagi.
  static String? _pengingatDibaca;

  // List (bukan Set) agar urutan menyimpan tetap tercatat.
  static List<String> _sirkelDisimpan = [];
  static List<String> _materiDisimpan = [];

  /// Waktu pengguna aktif mengajukan diri jadi mentor; null = belum mengajukan.
  static DateTime? _waktuPengajuan;

  /// Nomor id sirkel baru berikutnya (s8, s9, ...).
  static int _nomorBerikut = 8;

  /// Nomor id notifikasi tambahan berikutnya (n-baru-1, n-baru-2, ...).
  static int _nomorNotifikasi = 1;

  // ---------------- Getter (hanya baca) ----------------
  /// Pengguna yang sedang masuk (awalnya Nadia); bisa berubah lewat [ubahProfil].
  static AppUser get penggunaAktif => _aktif;

  /// Lama peninjauan pengajuan mentor (simulasi tanpa backend): setelah waktu ini
  /// pengajuan dianggap disetujui tim Sirkel.
  static const lamaPeninjauanMentor = Duration(seconds: 30);

  static StatusMentor get statusMentor => statusMentorSejak(DateTime.now());

  /// Peserta → menunggu (setelah [ajukanMentor]) → mentor (setelah peninjauan
  /// selesai). Dihitung dari waktu pengajuan, jadi tidak perlu timer dan bisa dites.
  static StatusMentor statusMentorSejak(DateTime sekarang) {
    if (_aktif.isMentor) return StatusMentor.mentor;
    final diajukan = _waktuPengajuan;
    if (diajukan == null) return StatusMentor.peserta;
    return sekarang.difference(diajukan) >= lamaPeninjauanMentor
        ? StatusMentor.mentor
        : StatusMentor.menunggu;
  }

  /// Salinan tak-bisa-diubah; perubahan hanya lewat fungsi di kelas ini.
  static List<Sirkel> get semuaSirkel => List.unmodifiable(_sirkel);

  static List<Sirkel> get sirkelDiikuti =>
      _diikuti.map(cariSirkel).whereType<Sirkel>().toList();

  static List<Materi> get semuaMateri => _materi;
  static List<String> get daftarMataKuliah => _mataKuliah;

  /// Semua pengguna contoh; pengguna aktif memakai data terbarunya.
  static List<AppUser> get pengguna => [
        for (final p in _penggunaContoh) p.id == _aktif.id ? _aktif : p,
      ];

  static AppUser? _cariPengguna(String id) =>
      [_aktif, ..._penggunaContoh].where((p) => p.id == id).firstOrNull;

  /// true selama pengguna aktif adalah akun demo Nadia (bukan akun baru dari Daftar).
  static bool get _akunDemo => _aktif.id == _nadiaAwal.id;

  // ---------------- Jam belajar ----------------
  /// Lama satu sesi dalam jam (90 menit = 1,5 jam).
  static double get jamPerSesi => Sesi.durasi.inMinutes / 60;

  static double get jumlahJamBelajar => jumlahJamBelajarSejak(DateTime.now());

  /// Riwayat awal (Nadia 24 jam, akun baru 0) + [jamPerSesi] untuk setiap sesi
  /// sirkel yang diikuti (bukan sebagai mentor) yang sudah selesai sejak data
  /// dimulai atau sejak bergabung, mana yang lebih akhir.
  static double jumlahJamBelajarSejak(DateTime sekarang) {
    var jumlahSesi = 0;
    for (final sirkel in sirkelDiikuti) {
      if (sirkel.mentor.id == _aktif.id) continue;
      final gabung = _waktuGabung[sirkel.id];
      final mulai =
          gabung != null && gabung.isAfter(_awalData) ? gabung : _awalData;
      jumlahSesi += _sesiSelesaiAntara(sirkel, mulai, sekarang).length;
    }
    return _jamRiwayat + jumlahSesi * jamPerSesi;
  }

  /// Sesi [sirkel] yang mulai pada/sesudah [dari] dan sudah selesai sebelum [sampai].
  static List<Sesi> _sesiSelesaiAntara(
    Sirkel sirkel,
    DateTime dari,
    DateTime sampai,
  ) {
    final menit = menitDariJam(sirkel.jam);
    if (menit == null || !sampai.isAfter(dari)) return const [];
    final hariSesi = sirkel.daftarNomorHari;
    // Selisih hari dihitung dengan tanggal UTC agar tidak terganggu jam musim panas.
    final jumlahHari = DateTime.utc(sampai.year, sampai.month, sampai.day)
        .difference(DateTime.utc(dari.year, dari.month, dari.day))
        .inDays;

    final hasil = <Sesi>[];
    for (var i = 0; i <= jumlahHari; i++) {
      final waktu = DateTime(
        dari.year,
        dari.month,
        dari.day + i,
        menit ~/ 60,
        menit % 60,
      );
      if (!hariSesi.contains(waktu.weekday)) continue;
      if (waktu.isBefore(dari) || waktu.add(Sesi.durasi).isAfter(sampai)) continue;
      hasil.add(Sesi(sirkelId: sirkel.id, waktu: waktu));
    }
    return hasil;
  }

  // ---------------- Jadwal ----------------
  /// Sesi dari semua sirkel yang diikuti yang belum selesai (termasuk yang sedang
  /// berlangsung) sampai 14 hari ke depan.
  /// Dihitung ulang setiap kali dibaca, jadi tanggalnya selalu mengikuti hari ini.
  static List<Sesi> get jadwalSesi => jadwalSesiSejak(DateTime.now());

  /// Versi [jadwalSesi] dengan waktu acuan tertentu (dipakai test agar hasilnya pasti).
  static List<Sesi> jadwalSesiSejak(DateTime sekarang) {
    final batas = sekarang.add(const Duration(days: rentangJadwalHari));
    final hasil = <Sesi>[];

    for (final sirkel in sirkelDiikuti) {
      final menit = menitDariJam(sirkel.jam);
      if (menit == null) continue;
      final hariSesi = sirkel.daftarNomorHari;

      // Periksa setiap tanggal dari kemarin sampai 14 hari ke depan; ambil yang
      // harinya cocok. Kemarin ikut diperiksa karena sesi larut malam (misalnya
      // 23.30) masih berlangsung lewat tengah malam. DateTime otomatis
      // menyesuaikan pergantian bulan/tahun.
      for (var i = -1; i <= rentangJadwalHari; i++) {
        final waktu = DateTime(
          sekarang.year,
          sekarang.month,
          sekarang.day + i,
          menit ~/ 60,
          menit % 60,
        );
        if (!hariSesi.contains(waktu.weekday)) continue;
        // Sesi dibuang hanya bila SUDAH SELESAI (mulai + 90 menit tidak lagi
        // setelah sekarang), jadi sesi yang sedang berlangsung tetap tampil.
        // Sesi yang melewati batas 14 hari juga tidak dihitung.
        final sudahSelesai = !waktu.add(Sesi.durasi).isAfter(sekarang);
        if (sudahSelesai || waktu.isAfter(batas)) continue;
        hasil.add(Sesi(sirkelId: sirkel.id, waktu: waktu));
      }
    }

    return hasil..sort((a, b) => a.waktu.compareTo(b.waktu));
  }

  // ---------------- Notifikasi ----------------
  /// Id tetap untuk notifikasi pengingat sesi.
  static const idPengingatSesi = 'n-sesi';
  static const idMentorDisetujui = 'n-mentor-disetujui';

  static List<Notifikasi> get notifikasi => notifikasiSejak(DateTime.now());

  static bool get adaNotifikasiBaru => notifikasi.any((n) => n.belumDibaca);

  /// Menyusun daftar notifikasi pada waktu [sekarang]: kabar mentor disetujui
  /// (bila ada) → pengingat sesi terdekat (bila ada) → notifikasi tambahan → statis.
  /// Status dibaca diambil dari [_notifikasiDibaca] dan [_pengingatDibaca].
  static List<Notifikasi> notifikasiSejak(DateTime sekarang) {
    return [
      // Null-aware element: item hanya masuk daftar bila tidak null.
      ?_mentorDisetujui(sekarang),
      ?_pengingatSesi(sekarang),
      // Notifikasi statis milik akun demo Nadia, jadi tidak tampil di akun baru.
      for (final n in [
        ..._notifikasiTambahan,
        if (_akunDemo) ..._notifikasiStatis,
      ])
        _notifikasiDibaca.contains(n.id) ? n.copyWith(belumDibaca: false) : n,
    ];
  }

  /// Pengingat untuk sesi pertama di jadwal; null bila tidak ada sesi.
  static Notifikasi? _pengingatSesi(DateTime sekarang) {
    final sesi = jadwalSesiSejak(sekarang).firstOrNull;
    if (sesi == null) return null;
    final sirkel = cariSirkel(sesi.sirkelId);
    if (sirkel == null) return null;

    return Notifikasi(
      id: idPengingatSesi,
      teks: '**Sesi ${sirkel.mataKuliah}** ${labelHariSesi(sesi.waktu, sekarang)} '
          'pukul ${sirkel.jam}. Siapkan soal yang mau dibahas.',
      waktu: _waktuPengingat,
      grup: _grupHariIni,
      jenis: JenisNotifikasi.sesi,
      belumDibaca: _pengingatDibaca != _kunciSesi(sesi),
      gambar: sirkel.mentor.avatar,
      sirkelId: sirkel.id,
    );
  }

  /// Kabar bahwa pengajuan mentor disetujui; null bila belum mengajukan atau
  /// peninjauannya belum selesai.
  static Notifikasi? _mentorDisetujui(DateTime sekarang) {
    if (_waktuPengajuan == null) return null;
    if (statusMentorSejak(sekarang) != StatusMentor.mentor) return null;

    return Notifikasi(
      id: idMentorDisetujui,
      teks: 'Pengajuan mentor **disetujui**. Kamu bisa membuat sirkel untuk: '
          '${_mataKuliahDiajukan.join(', ')}.',
      waktu: _waktuBaru,
      grup: _grupHariIni,
      jenis: JenisNotifikasi.mentor,
      belumDibaca: !_notifikasiDibaca.contains(idMentorDisetujui),
    );
  }

  static String _kunciSesi(Sesi sesi) =>
      '${sesi.sirkelId}@${sesi.waktu.toIso8601String()}';

  static const _grupHariIni = 'Hari ini';
  static const _waktuBaru = 'Baru saja';
  static const _waktuPengingat = 'Pengingat jadwal';

  /// Menambah notifikasi baru di urutan teratas (grup "Hari ini", belum dibaca).
  static void _tambahNotifikasi({
    required String teks,
    required JenisNotifikasi jenis,
    String? gambar,
    String? sirkelId,
  }) {
    _notifikasiTambahan.insert(
      0,
      Notifikasi(
        id: 'n-baru-${_nomorNotifikasi++}',
        teks: teks,
        waktu: _waktuBaru,
        grup: _grupHariIni,
        jenis: jenis,
        belumDibaca: true,
        gambar: gambar,
        sirkelId: sirkelId,
      ),
    );
  }

  static void tandaiNotifikasiDibaca(String id) {
    if (id == idPengingatSesi) {
      final sesi = jadwalSesi.firstOrNull;
      if (sesi != null) _pengingatDibaca = _kunciSesi(sesi);
    } else {
      _notifikasiDibaca.add(id);
    }
  }

  static void tandaiSemuaNotifikasiDibaca() {
    for (final n in notifikasi) {
      tandaiNotifikasiDibaca(n.id);
    }
  }

  // ---------------- Fungsi sirkel ----------------
  static Sirkel? cariSirkel(String id) =>
      _sirkel.where((s) => s.id == id).firstOrNull;

  static Materi? cariMateri(String id) =>
      _materi.where((m) => m.id == id).firstOrNull;

  static bool sudahGabung(String sirkelId) => _diikuti.contains(sirkelId);

  /// true bila pengguna aktif adalah mentor sirkel tersebut (misalnya sirkel buatannya).
  static bool adalahMentorSirkel(String sirkelId) =>
      cariSirkel(sirkelId)?.mentor.id == _aktif.id;

  /// Menambah pengguna aktif ke anggota sirkel dan ke [sirkelDiikuti], sehingga
  /// sesinya otomatis muncul di [jadwalSesi], lalu menambah notifikasi "diterima".
  /// Diabaikan bila id tidak ada, sudah bergabung, atau sirkel penuh.
  static void gabung(String sirkelId) {
    final i = _sirkel.indexWhere((s) => s.id == sirkelId);
    if (i == -1 || sudahGabung(sirkelId) || _sirkel[i].penuh) return;

    final lama = _sirkel[i];
    // Objek Sirkel tidak bisa diubah, jadi diganti dengan salinan berisi anggota baru.
    _sirkel[i] = lama.copyWith(anggota: [...lama.anggota, _aktif]);
    _diikuti.add(sirkelId);
    _waktuGabung[sirkelId] = DateTime.now();
    _tambahNotifikasi(
      teks: 'Kamu bergabung ke sirkel **${lama.mataKuliah} · ${lama.judul}**.',
      jenis: JenisNotifikasi.diterima,
      gambar: lama.cover,
      sirkelId: sirkelId,
    );
  }

  /// Kebalikan [gabung]: menghapus pengguna aktif dari anggota dan dari [sirkelDiikuti],
  /// sehingga sesinya hilang dari [jadwalSesi]. Diabaikan bila belum bergabung atau
  /// bila pengguna adalah mentor sirkel tersebut (mentor tidak bisa meninggalkan sirkelnya).
  static void keluarSirkel(String sirkelId) {
    if (!sudahGabung(sirkelId) || adalahMentorSirkel(sirkelId)) return;

    final i = _sirkel.indexWhere((s) => s.id == sirkelId);
    if (i != -1) {
      final lama = _sirkel[i];
      _sirkel[i] = lama.copyWith(
        anggota: lama.anggota.where((a) => a.id != _aktif.id).toList(),
      );
    }
    _diikuti.remove(sirkelId);
    _waktuGabung.remove(sirkelId);
  }

  /// Membuat sirkel baru dengan pengguna aktif sebagai mentornya, lalu mengembalikan id barunya.
  /// Hanya mentor yang sudah terverifikasi untuk [mataKuliah] yang boleh membuatnya;
  /// selain itu diabaikan dan mengembalikan string kosong. Status peran tidak diubah.
  /// Sirkel diletakkan paling atas di Jelajah, masuk [sirkelDiikuti] (jadwalnya
  /// muncul di Sirkel Saya), dan ada notifikasi "diterbitkan".
  static String tambahSirkel({
    required String mataKuliah,
    required String judul,
    required String deskripsi,
    required ModeBelajar mode,
    required String lokasi,
    required String hari,
    required String jam,
    required int kuota,
    required String cover,
  }) {
    if (!mataKuliahMentorAktif.contains(mataKuliah)) return '';

    final id = 's${_nomorBerikut++}';
    _sirkel.insert(
      0,
      Sirkel(
        id: id,
        mataKuliah: mataKuliah,
        judul: judul,
        deskripsi: deskripsi,
        cover: cover,
        hari: hari,
        jam: jam,
        lokasi: lokasi,
        level: levelBawaan,
        mentor: _aktif,
        anggota: const [],
        mode: mode,
        kuota: kuota,
      ),
    );
    _diikuti.add(id);
    _waktuGabung[id] = DateTime.now();
    _tambahNotifikasi(
      teks: 'Sirkel **$judul** berhasil diterbitkan.',
      jenis: JenisNotifikasi.diterima,
      gambar: cover,
      sirkelId: id,
    );
    return id;
  }

  // ---------------- Akun ----------------
  /// Membuat akun baru dari form Daftar dan menjadikannya pengguna aktif. Prodi dan
  /// angkatan diambil dari data akademik NIM (bukan diketik pengguna). Akun baru
  /// mulai sebagai peserta: tanpa foto (inisial), jam belajar 0, tanpa sirkel,
  /// tanpa simpanan, dan tanpa pengajuan mentor. Mengembalikan false (tanpa
  /// perubahan apa pun) bila NIM tidak dikenali.
  static bool daftarAkun({
    required String nama,
    required String nim,
    required String email,
    required String kataSandi,
  }) {
    final akademik = cariDataAkademik(nim);
    if (akademik == null) return false;

    _aktif = AppUser(
      id: 'u${_nomorPengguna++}',
      nama: nama.trim(),
      prodi: akademik.prodi,
      angkatan: '${akademik.angkatan}',
      avatar: '',
      nim: akademik.nim,
      email: email.trim(),
    );
    _kataSandi = kataSandi;
    _jamRiwayat = 0;
    _diikuti = [];
    _waktuGabung = {};
    _waktuPengajuan = null;
    _mataKuliahDiajukan = [];
    _notifikasiTambahan = [];
    _notifikasiDibaca = {};
    _pengingatDibaca = null;
    _sesiDinilai = {};
    _sirkelDisimpan = [];
    _materiDisimpan = [];
    _riwayatPencarian = [];
    return true;
  }

  static bool cocokKataSandi(String kataSandi) => kataSandi == _kataSandi;

  /// Mengganti kata sandi (simulasi, disimpan di memori). Gagal bila [lama] tidak
  /// cocok, [baru] kosong, atau [baru] sama dengan [lama]. Aturan kekuatan sandi
  /// diperiksa di layar (AuthValidator).
  static bool ubahKataSandi({required String lama, required String baru}) {
    if (!cocokKataSandi(lama) || baru.isEmpty || baru == lama) return false;
    _kataSandi = baru;
    return true;
  }

  /// Mengganti nama pengguna aktif. Prodi dan angkatan berasal dari data
  /// akademik, jadi tidak bisa diubah di sini.
  static void ubahProfil({required String nama}) {
    _gantiPenggunaAktif(_aktif.copyWith(nama: nama));
  }

  // ---------------- Pengajuan mentor ----------------
  /// Mengajukan diri menjadi mentor untuk [mataKuliah]. Hanya mata kuliah yang lolos
  /// [cekSyaratMentor] yang disimpan. Status peserta → menunggu, plus notifikasi.
  /// Disetujui otomatis [lamaPeninjauanMentor] kemudian (simulasi verifikasi tim
  /// akademik). Diabaikan bila tidak ada mata kuliah yang lolos atau status bukan
  /// peserta. [sekarang] bisa diisi untuk test.
  static void ajukanMentor({
    required List<String> mataKuliah,
    DateTime? sekarang,
  }) {
    final waktu = sekarang ?? DateTime.now();
    if (statusMentorSejak(waktu) != StatusMentor.peserta) return;
    final lolos = [
      for (final mk in _mataKuliah)
        if (mataKuliah.contains(mk) && cekSyaratMentor(mk, sekarang: waktu).lolos)
          mk,
    ];
    if (lolos.isEmpty) return;

    _mataKuliahDiajukan = lolos;
    _waktuPengajuan = waktu;
    _tambahNotifikasi(
      teks: 'Pengajuan mentor untuk ${lolos.length} mata kuliah sedang diverifikasi.',
      jenis: JenisNotifikasi.mentor,
    );
  }

  /// Mata kuliah yang sudah terverifikasi untuk pengguna aktif (kosong bila belum mentor).
  static List<String> get mataKuliahMentorAktif =>
      mataKuliahMentorSejak(DateTime.now());

  static List<String> mataKuliahMentorSejak(DateTime sekarang) =>
      statusMentorSejak(sekarang) == StatusMentor.mentor
          ? List.unmodifiable(_mataKuliahDiajukan)
          : const [];

  /// Mata kuliah terverifikasi seorang mentor. Untuk mentor contoh: mata kuliah
  /// sirkel yang ia pandu (semuanya bernilai A atau A- di transkripnya).
  static List<String> mataKuliahTerverifikasi(String userId) {
    if (userId == _aktif.id) return mataKuliahMentorAktif;
    final dipandu = {
      for (final s in _sirkel)
        if (s.mentor.id == userId) s.mataKuliah,
    };
    return [for (final mk in _mataKuliah) if (dipandu.contains(mk)) mk];
  }

  /// Nilai huruf [mataKuliah] di transkrip pengguna [userId]; null bila belum ditempuh.
  static String? nilaiMataKuliah(String userId, String mataKuliah) {
    if (userId == _aktif.id) return akademikAktif.transkrip[mataKuliah];
    final nim = _cariPengguna(userId)?.nim;
    if (nim == null) return null;
    return cariDataAkademik(nim)?.transkrip[mataKuliah];
  }

  // ---------------- Manfaat mentor ----------------
  /// Jumlah sesi yang sudah dipandu. Mentor contoh memakai data riwayat; pengguna
  /// aktif dihitung dari sesi sirkel buatannya yang sudah selesai (mentor baru = 0).
  static int sesiDipandu(String userId, {DateTime? sekarang}) {
    if (userId != _aktif.id) return _sesiDipanduContoh[userId] ?? 0;
    final waktu = sekarang ?? DateTime.now();
    var jumlah = 0;
    for (final sirkel in _sirkel) {
      if (sirkel.mentor.id != _aktif.id) continue;
      final dibuat = _waktuGabung[sirkel.id] ?? _awalData;
      jumlah += _sesiSelesaiAntara(sirkel, dibuat, waktu).length;
    }
    return jumlah;
  }

  /// Jam membimbing = sesi dipandu × 90 menit (dibulatkan ke bawah).
  static int jamMembimbing(String userId, {DateTime? sekarang}) =>
      sesiDipandu(userId, sekarang: sekarang) * Sesi.durasi.inMinutes ~/ 60;

  static bool sertifikatTersedia(String userId, {DateTime? sekarang}) =>
      jamMembimbing(userId, sekarang: sekarang) >= jamMinimalSertifikat;

  // ---------------- Ulasan & penilaian ----------------
  /// Ulasan untuk [mentorId], yang terbaru di atas.
  static List<Ulasan> ulasanMentor(String mentorId) => [
        for (final u in [..._ulasanTambahan, ..._ulasanAwal])
          if (u.mentorId == mentorId) u,
      ];

  static int jumlahUlasan(String mentorId) => ulasanMentor(mentorId).length;

  /// Rata-rata bintang ulasan; bila belum ada ulasan memakai [AppUser.rating].
  static double? ratingMentor(String mentorId) {
    final daftar = ulasanMentor(mentorId);
    if (daftar.isEmpty) return _cariPengguna(mentorId)?.rating;
    final total = daftar.fold<int>(0, (jumlah, u) => jumlah + u.bintang);
    return total / daftar.length;
  }

  /// Sesi sirkel yang diikuti (bukan sebagai mentor) yang selesai dalam 7 hari
  /// terakhir dan belum dinilai, yang terbaru di atas.
  static List<Sesi> sesiPerluDinilaiSejak(DateTime sekarang) {
    final dari = sekarang.subtract(const Duration(days: 7));
    final hasil = <Sesi>[];
    for (final sirkel in sirkelDiikuti) {
      if (sirkel.mentor.id == _aktif.id) continue;
      final gabung = _waktuGabung[sirkel.id];
      final mulai = gabung != null && gabung.isAfter(dari) ? gabung : dari;
      for (final sesi in _sesiSelesaiAntara(sirkel, mulai, sekarang)) {
        if (!_sesiDinilai.contains(_kunciSesi(sesi))) hasil.add(sesi);
      }
    }
    return hasil..sort((a, b) => b.waktu.compareTo(a.waktu));
  }

  /// Menyimpan ulasan pengguna aktif untuk mentor sirkel dari [sesi] dan menandai
  /// sesi itu sudah dinilai. [bintang] dibatasi 1–5.
  static void beriPenilaian({
    required Sesi sesi,
    required int bintang,
    String komentar = '',
  }) {
    final sirkel = cariSirkel(sesi.sirkelId);
    if (sirkel == null) return;
    _ulasanTambahan.insert(
      0,
      Ulasan(
        id: 'ul-baru-${_nomorUlasan++}',
        mentorId: sirkel.mentor.id,
        sirkelId: sirkel.id,
        namaPenulis: _aktif.nama,
        bintang: bintang.clamp(1, 5),
        komentar: komentar.trim(),
        waktu: _waktuBaru,
      ),
    );
    _sesiDinilai.add(_kunciSesi(sesi));
  }

  // ---------------- Laporan sirkel ----------------
  static List<({String sirkelId, String alasan, String komentar})>
      get laporanTerkirim => List.unmodifiable(_laporan);

  /// Menyimpan laporan tentang sirkel (alasan dari [alasanLaporan]) dan memberi
  /// kabar bahwa laporan diterima. Peninjauan disimulasikan, tidak ada tindak lanjut.
  static void laporkanSirkel({
    required String sirkelId,
    required String alasan,
    String komentar = '',
  }) {
    final sirkel = cariSirkel(sirkelId);
    if (sirkel == null) return;
    _laporan.add((sirkelId: sirkelId, alasan: alasan, komentar: komentar.trim()));
    _tambahNotifikasi(
      teks: 'Laporanmu tentang sirkel **${sirkel.mataKuliah} · ${sirkel.judul}** '
          'sudah diterima dan akan ditinjau.',
      jenis: JenisNotifikasi.diterima,
      gambar: sirkel.cover,
      sirkelId: sirkelId,
    );
  }

  /// Mengganti pengguna aktif dan objeknya di `anggota`/`mentor` semua sirkel
  /// (dicocokkan lewat id), karena AppUser immutable dan disimpan sebagai objek.
  static void _gantiPenggunaAktif(AppUser baru) {
    _aktif = baru;
    _sirkel = [
      for (final s in _sirkel)
        s.copyWith(
          mentor: s.mentor.id == baru.id ? baru : s.mentor,
          anggota: [for (final a in s.anggota) a.id == baru.id ? baru : a],
        ),
    ];
  }

  // ---------------- Simpanan (bookmark) ----------------
  static bool sirkelDisimpan(String id) => _sirkelDisimpan.contains(id);

  static void toggleSimpanSirkel(String id) {
    // List.remove mengembalikan false bila id belum ada, jadi saat itu id ditambahkan.
    if (!_sirkelDisimpan.remove(id)) _sirkelDisimpan.add(id);
  }

  /// Sirkel yang disimpan, yang terakhir disimpan paling atas.
  static List<Sirkel> get sirkelTersimpan =>
      _sirkelDisimpan.reversed.map(cariSirkel).whereType<Sirkel>().toList();

  static bool materiDisimpan(String id) => _materiDisimpan.contains(id);

  static void toggleSimpanMateri(String id) {
    if (!_materiDisimpan.remove(id)) _materiDisimpan.add(id);
  }

  /// Materi yang disimpan, yang terakhir disimpan paling atas.
  static List<Materi> get materiTersimpan =>
      _materiDisimpan.reversed.map(cariMateri).whereType<Materi>().toList();

  /// Id yang disimpan sesuai urutan menyimpan (lama → baru). Dipakai halaman
  /// Simpanan untuk menghapus dan mengurungkan hapus di posisi semula.
  static List<String> get idSirkelDisimpan => List.unmodifiable(_sirkelDisimpan);
  static List<String> get idMateriDisimpan => List.unmodifiable(_materiDisimpan);
  static void aturSirkelDisimpan(List<String> ids) => _sirkelDisimpan = List.of(ids);
  static void aturMateriDisimpan(List<String> ids) => _materiDisimpan = List.of(ids);

  // ---------------- Riwayat pencarian Jelajah ----------------
  // Disimpan di sini (bukan di state Jelajah) agar tetap ada walau tab Jelajah
  // dibuat ulang. Aturan isinya ada di fitur Jelajah (perbaruiRiwayat).
  static List<String> _riwayatPencarian = [];
  static List<String> get riwayatPencarian => List.unmodifiable(_riwayatPencarian);
  static void aturRiwayatPencarian(List<String> daftar) =>
      _riwayatPencarian = List.of(daftar);

  // ---------------- Test ----------------
  /// Mengembalikan semua data ke kondisi awal. Data disimpan statis, jadi tanpa ini
  /// perubahan di satu test (misalnya gabung) ikut terbawa ke test berikutnya.
  @visibleForTesting
  static void resetUntukTes() {
    _aktif = _nadiaAwal;
    _sirkel = List.of(_sirkelAwal);
    _diikuti = List.of(_diikutiAwal);
    _notifikasiTambahan = [];
    _notifikasiDibaca = {};
    _pengingatDibaca = null;
    _sirkelDisimpan = [];
    _materiDisimpan = [];
    _riwayatPencarian = [];
    _waktuPengajuan = null;
    _nomorBerikut = 8;
    _nomorNotifikasi = 1;
    _awalData = DateTime.now();
    _waktuGabung = {};
    _jamRiwayat = _jamRiwayatNadia;
    _kataSandi = kataSandiContoh;
    _mataKuliahDiajukan = [];
    _ulasanTambahan = [];
    _sesiDinilai = {};
    _laporan = [];
    _nomorPengguna = 10;
    _nomorUlasan = 1;
  }

  /// Jalan pintas test: menjadikan pengguna aktif mentor yang sudah terverifikasi
  /// untuk [mataKuliah], tanpa melewati syarat nilai dan peninjauan 30 detik.
  @visibleForTesting
  static void jadikanMentorUntukTes({required List<String> mataKuliah}) {
    _mataKuliahDiajukan = List.of(mataKuliah);
    _gantiPenggunaAktif(_aktif.copyWith(isMentor: true));
  }
}
