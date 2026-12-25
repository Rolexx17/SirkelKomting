import '../../core/constants/app_assets.dart';
import '../models/app_user.dart';
import '../models/sesi.dart';
import '../models/sirkel.dart';
import 'akun_data.dart';
import 'kurikulum_data.dart';

/// Rancangan sirkel per prodi: mata kuliah + judul + deskripsi. Waktu, kuota,
/// mode, dan anggota dihitung di [SirkelData.buat].
typedef _Rancangan = (String mataKuliah, String judul, String deskripsi);

/// 9-E21: waktu sirkel generator, tersebar tidak berpola 1–42 hari ke depan,
/// pukul 08.00–20.00, menit 00 atau 30.
///
/// Benihnya tetap, jadi urutannya selalu sama. Bilangan acaknya dihitung sendiri
/// (Lehmer) karena urutan `Random(benih)` tidak dijamin sama di versi Dart lain.
/// Benih [_benih] dipilih agar setiap minggu berisi, hari-hari awal paling rapat,
/// dan rekomendasi Beranda Nadia tetap r1, r2, s6 (diperiksa test 9-E21).
class _PengacakJadwal {
  /// [tetap]: sirkel yang waktunya ditulis langsung; mentor dan pesertanya sudah
  /// terisi pada waktu itu.
  _PengacakJadwal(this._pada, List<Sirkel> tetap) {
    for (final s in tetap) {
      for (final orang in [s.mentor, ...s.anggota]) {
        _catat(orang, s.waktuMulai);
      }
    }
  }

  final DateTime Function(int hari, int jam, [int menit]) _pada;

  /// Id pengguna → waktu mulai sesinya.
  final Map<String, List<DateTime>> _terisi = {};

  static const _benih = 23;
  static const _pengali = 48271;
  static const _modulus = 2147483647;
  int _nilai = _benih;

  static const _hariTerakhir = 42;
  static const _hariDekat = 7;
  static const _jamAwal = 8;

  /// Setengah jam dari pukul 08.00 sampai 20.00.
  static const _jumlahSlot = 25;
  static const _ketelitian = 1000;

  int _acak(int batas) {
    _nilai = _nilai * _pengali % _modulus;
    return _nilai % batas;
  }

  /// Hari 1–42, makin ke depan makin jarang: rata-rata garis lurus dan parabola
  /// dari satu bilangan acak.
  int _hari() {
    final u = _acak(_ketelitian);
    return 1 +
        _hariTerakhir *
            u *
            (_ketelitian + u) ~/
            (2 * _ketelitian * _ketelitian);
  }

  void _catat(AppUser orang, DateTime mulai) =>
      (_terisi[orang.id] ??= []).add(mulai);

  /// Waktu berikutnya untuk sesi [mentor] yang tidak bertabrakan dengan sesinya
  /// yang lain. [dekat] = dalam 7 hari pertama.
  DateTime berikutnya(AppUser mentor, {bool dekat = false}) {
    while (true) {
      final hari = dekat ? 1 + _acak(_hariDekat) : _hari();
      final slot = _acak(_jumlahSlot);
      final mulai = _pada(hari, _jamAwal + slot ~/ 2, slot.isOdd ? 30 : 0);
      final bentrok = (_terisi[mentor.id] ?? const []).any(
        (lain) => mulai.difference(lain).abs() < Sesi.durasiBawaan,
      );
      if (bentrok) continue;
      _catat(mentor, mulai);
      return mulai;
    }
  }
}

/// Data sirkel contoh. Tanggal sesi RELATIF terhadap waktu acuan (saat data
/// dibuat/di-reset), jadi demo selalu punya sesi mendatang.
///
/// s1–s8 ditulis langsung (dipakai banyak test). Sirkel lain dibentuk dari
/// [_rancanganProdi]: untuk tiap prodi, rancangan ke-0 SUDAH SELESAI dan
/// rancangan ke-1 PENUH (masih akan datang). Sejak 7-E1, [_rancanganLanjut]
/// menambah sirkel mendatang semester 5–8 (dan tambalan semester 2) setelahnya.
class SirkelData {
  SirkelData._();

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

  /// Id sirkel contoh yang sudah selesai dan diikuti Nadia (belum dinilai).
  static const idSelesaiNadia = 's8';

  /// Sirkel yang diikuti Nadia sejak awal: 3 mendatang + 1 selesai.
  static const diikutiNadia = ['s1', 's2', 's3', idSelesaiNadia];

  /// Sirkel mendatang di mata kuliah KRS Nadia (SI semester 1) yang BELUM ia
  /// ikuti, agar Rekomendasi Beranda akun demo tidak kosong (6-E4 a).
  static const idRekomendasiNadia = ['r1', 'r2'];

  /// 9-E13: sirkel contoh mendatang berkuota 40 dengan 12 peserta.
  static const idKursiBanyak = 'k1';

  /// Peserta yang mengisi sirkel buatan generator. 9.2b: hanya mahasiswa
  /// contoh TANPA AKUN ([PesertaContoh]); akun yang bisa masuk (termasuk Nadia)
  /// tidak pernah menjadi peserta generator, sehingga jadwalnya tidak
  /// bertabrakan dengan sesi yang ia pandu atau ikuti. Pool berisi ≥ 9 orang,
  /// jadi jumlah peserta tiap sirkel sama seperti sebelumnya.
  static const _calonPeserta = PesertaContoh.semua;

  /// Mentor per prodi (bergantian bila lebih dari satu) dan rancangan sirkelnya.
  static const _rancanganProdi = <String, (List<AppUser>, List<_Rancangan>)>{
    KurikulumData.ti: (
      [AkunData.raka, AkunData.sinta],
      [
        (
          'Logika Informatika',
          'Tabel Kebenaran',
          'Latihan menyusun tabel kebenaran dan membuktikan ekuivalensi logika langkah demi langkah.',
        ),
        (
          'Pemrograman Berorientasi Objek',
          'Class & Inheritance',
          'Membedah class, object, dan pewarisan lewat contoh kode kecil yang langsung dijalankan.',
        ),
        (
          'Sistem Operasi',
          'Penjadwalan CPU',
          'Menghitung FCFS, SJF, dan Round Robin dengan diagram Gantt sampai lancar.',
        ),
        (
          'Pemrograman Web',
          'HTML & CSS Dasar',
          'Menyusun halaman sederhana dengan HTML semantik lalu merapikannya dengan Flexbox.',
        ),
        (
          'Jaringan Komputer',
          'Subnetting IPv4',
          'Latihan membagi alamat IP dan menghitung host per subnet tanpa kalkulator.',
        ),
        (
          'Rekayasa Perangkat Lunak',
          'Use Case Diagram',
          'Mengubah cerita kebutuhan pengguna menjadi use case diagram yang rapi.',
        ),
      ],
    ),
    KurikulumData.si: (
      [AkunData.dimas, AkunData.kevin],
      [
        (
          'Pengantar Sistem Informasi',
          'Komponen Sistem Informasi',
          'Mengenal manusia, proses, data, dan teknologi dalam sistem informasi lewat studi kasus toko.',
        ),
        (
          'Sistem Informasi Manajemen',
          'SIM untuk Keputusan',
          'Membahas cara laporan SIM membantu manajer mengambil keputusan sehari-hari.',
        ),
        (
          'Analisis dan Perancangan Sistem',
          'Data Flow Diagram',
          'Latihan menggambar DFD level 0 dan level 1 dari kasus sistem pemesanan.',
        ),
        (
          'Manajemen Proses Bisnis',
          'Pemodelan BPMN',
          'Memetakan alur proses bisnis dengan notasi BPMN dan mencari langkah yang bisa dipangkas.',
        ),
        (
          'Data Warehouse',
          'Skema Bintang',
          'Merancang tabel fakta dan dimensi untuk laporan penjualan bulanan.',
        ),
      ],
    ),
    KurikulumData.bd: (
      [AkunData.maya],
      [
        (
          'Pengantar Bisnis Digital',
          'Model Bisnis Digital',
          'Membedah model bisnis marketplace, langganan, dan freemium dari aplikasi yang sering dipakai.',
        ),
        (
          'Pemasaran Digital',
          'Strategi Konten',
          'Menyusun kalender konten media sosial satu bulan untuk usaha kecil.',
        ),
        (
          'Matematika Bisnis',
          'Bunga & Anuitas',
          'Latihan menghitung bunga majemuk dan cicilan pinjaman dengan rumus anuitas.',
        ),
        (
          'Statistika Bisnis',
          'Ukuran Pemusatan Data',
          'Menghitung rata-rata, median, dan modus dari data penjualan lalu menafsirkannya.',
        ),
        (
          'E-Commerce',
          'Alur Checkout',
          'Menganalisis alur checkout toko daring dan mencari titik pembeli sering batal.',
        ),
        (
          'Analitik Bisnis',
          'Dashboard Penjualan',
          'Membaca metrik penjualan dan menyusun dashboard sederhana dari data contoh.',
        ),
        (
          'Manajemen Produk Digital',
          'Menyusun Roadmap',
          'Belajar memprioritaskan fitur produk dengan metode MoSCoW.',
        ),
        (
          'Search Engine Optimization',
          'Riset Kata Kunci',
          'Latihan memilih kata kunci dan menyusun judul halaman yang ramah mesin pencari.',
        ),
      ],
    ),
    KurikulumData.te: (
      [AkunData.fajar],
      [
        (
          'Fisika Dasar I',
          'Kinematika Gerak',
          'Menyelesaikan soal gerak lurus dan gerak parabola dengan langkah yang runtut.',
        ),
        (
          'Rangkaian Listrik I',
          'Hukum Kirchhoff',
          'Latihan analisis rangkaian memakai hukum arus dan tegangan Kirchhoff.',
        ),
        (
          'Pengantar Teknik Elektro',
          'Komponen Elektronika',
          'Mengenal resistor, kapasitor, dan induktor beserta cara membaca kodenya.',
        ),
        (
          'Sistem Digital',
          'Gerbang Logika',
          'Menyederhanakan fungsi logika dengan peta Karnaugh lalu merangkai gerbangnya.',
        ),
        (
          'Elektronika Dasar',
          'Dioda & Transistor',
          'Memahami kurva karakteristik dioda dan transistor sebagai saklar.',
        ),
        (
          'Matematika Teknik',
          'Transformasi Laplace',
          'Latihan transformasi Laplace untuk menyelesaikan persamaan diferensial.',
        ),
        (
          'Sinyal dan Sistem',
          'Konvolusi Sinyal',
          'Menghitung konvolusi sinyal waktu diskrit secara grafis dan tabel.',
        ),
        (
          'Mikroprosesor',
          'Pemrograman Assembly',
          'Menulis program assembly sederhana dan menelusuri isi register tiap langkah.',
        ),
      ],
    ),
    KurikulumData.mn: (
      [AkunData.lia],
      [
        (
          'Pengantar Manajemen',
          'Fungsi POAC',
          'Membahas planning, organizing, actuating, dan controlling lewat contoh organisasi kampus.',
        ),
        (
          'Manajemen Pemasaran',
          'Bauran Pemasaran 4P',
          'Menganalisis product, price, place, dan promotion dari merek lokal favorit.',
        ),
        (
          'Matematika Ekonomi',
          'Fungsi Permintaan',
          'Latihan mencari titik keseimbangan pasar dari fungsi permintaan dan penawaran.',
        ),
        (
          'Manajemen Keuangan',
          'Nilai Waktu Uang',
          'Menghitung nilai sekarang dan nilai masa depan untuk keputusan investasi.',
        ),
        (
          'Manajemen Sumber Daya Manusia',
          'Rekrutmen & Seleksi',
          'Menyusun deskripsi pekerjaan dan simulasi wawancara kerja.',
        ),
        (
          'Manajemen Strategik',
          'Analisis SWOT',
          'Menyusun analisis SWOT perusahaan nyata lalu menurunkannya menjadi strategi.',
        ),
        (
          'Riset Operasi',
          'Program Linear',
          'Menyelesaikan masalah program linear dengan metode grafik dan simpleks.',
        ),
      ],
    ),
    KurikulumData.ak: (
      [AkunData.citra],
      [
        (
          'Pengantar Akuntansi I',
          'Persamaan Akuntansi',
          'Mencatat transaksi ke persamaan akuntansi dan jurnal umum sampai seimbang.',
        ),
        (
          'Pengantar Akuntansi II',
          'Laporan Keuangan',
          'Menyusun laporan laba rugi dan neraca dari neraca saldo.',
        ),
        (
          'Pengantar Ekonomi Mikro',
          'Elastisitas Harga',
          'Menghitung elastisitas permintaan dan menafsirkan pengaruhnya pada pendapatan.',
        ),
        (
          'Sistem Informasi Akuntansi',
          'Siklus Pendapatan',
          'Memetakan dokumen dan pengendalian dalam siklus penjualan kredit.',
        ),
        (
          'Akuntansi Biaya',
          'Harga Pokok Pesanan',
          'Latihan menghitung harga pokok produksi dengan metode pesanan.',
        ),
        (
          'Perpajakan I',
          'PPh Pasal 21',
          'Menghitung PPh 21 karyawan tetap langkah demi langkah.',
        ),
        (
          'Akuntansi Manajemen',
          'Analisis Titik Impas',
          'Menghitung titik impas dan margin keamanan untuk keputusan harga.',
        ),
        (
          'Auditing I',
          'Prosedur Audit',
          'Membahas bukti audit dan prosedur pengujian substantif dengan contoh kasus.',
        ),
      ],
    ),
  };

  /// Rancangan tambahan Iterasi 7 (7-E1): mentor + rancangan. Dibentuk SETELAH
  /// [_rancanganProdi] dengan urutan ke-g yang berlanjut, sehingga id, tanggal,
  /// kuota, dan anggota sirkel lama tidak berubah. Isinya per prodi: satu
  /// tambalan semester 2, dua mata kuliah semester 5, dua semester 6, dua
  /// semester 7, satu semester 8; lalu Kerja Praktik dan Skripsi (mata kuliah
  /// umum, berlaku untuk semua prodi). Hasilnya setiap prodi × semester 1–8
  /// punya ≥ 2 sirkel mendatang yang masih ada kursi.
  ///
  /// Mentor harus sudah lulus mata kuliahnya (semester berjalannya lebih
  /// tinggi), jadi mata kuliah semester 7–8 dipandu mentor angkatan 2022.
  /// Mata kuliah tambalan semester 2 dipilih yang sudah punya materi.
  static const _rancanganLanjut = <(AppUser, _Rancangan)>[
    // ---------------- Teknik Informatika ----------------
    (
      AkunData.raka,
      (
        'Struktur Data',
        'Stack & Queue',
        'Mensimulasikan push, pop, enqueue, dan dequeue di papan tulis lalu menulis kodenya dengan array.',
      ),
    ),
    (
      AkunData.raka,
      (
        'Kecerdasan Buatan',
        'Pencarian A*',
        'Menelusuri pencarian jalur terpendek dengan fungsi heuristik pada peta kota sederhana.',
      ),
    ),
    (
      AkunData.sinta,
      (
        'Sistem Terdistribusi',
        'Replikasi & Konsistensi',
        'Membandingkan konsistensi kuat dan eventual lewat contoh aplikasi chat yang berjalan di banyak server.',
      ),
    ),
    (
      AkunData.sinta,
      (
        'Pembelajaran Mesin',
        'Regresi Linear',
        'Menghitung garis regresi dan nilai error dari data harga rumah dengan metode kuadrat terkecil.',
      ),
    ),
    (
      AkunData.raka,
      (
        'Komputasi Awan',
        'IaaS, PaaS, dan SaaS',
        'Memetakan layanan cloud yang sering dipakai ke model IaaS, PaaS, dan SaaS beserta tanggung jawab penggunanya.',
      ),
    ),
    (
      AkunData.teguh,
      (
        'Proyek Perangkat Lunak',
        'Sprint Planning Scrum',
        'Memecah fitur proyek menjadi user story, memberi story point, lalu menyusun backlog sprint pertama.',
      ),
    ),
    (
      AkunData.teguh,
      (
        'Topik Khusus Informatika',
        'Membaca Paper Ilmiah',
        'Membedah abstrak, metode, dan hasil satu paper informatika lalu meringkasnya dalam satu halaman.',
      ),
    ),
    (
      AkunData.teguh,
      (
        'Seminar Informatika',
        'Slide Seminar Hasil',
        'Menyusun alur slide seminar hasil dan berlatih menjawab pertanyaan penguji lewat simulasi tanya jawab.',
      ),
    ),
    // ---------------- Sistem Informasi ----------------
    (
      AkunData.dimas,
      (
        'Basis Data',
        'Query SQL Dasar',
        'Latihan SELECT, WHERE, JOIN, dan GROUP BY pada tabel penjualan sampai hasilnya sesuai soal.',
      ),
    ),
    (
      AkunData.dimas,
      (
        'Manajemen Proyek SI',
        'Gantt Chart & Jalur Kritis',
        'Menyusun jadwal proyek dengan Gantt chart lalu mencari jalur kritisnya memakai metode CPM.',
      ),
    ),
    (
      AkunData.kevin,
      (
        'Business Intelligence',
        'Proses ETL',
        'Menelusuri extract, transform, dan load dari data transaksi mentah sampai menjadi tabel siap dianalisis.',
      ),
    ),
    (
      AkunData.dimas,
      (
        'Tata Kelola TI',
        'Kerangka COBIT',
        'Mengenal domain COBIT dan memetakan proses TI di kampus ke tujuan tata kelolanya.',
      ),
    ),
    (
      AkunData.kevin,
      (
        'Sistem Pendukung Keputusan',
        'Metode SAW',
        'Menghitung pembobotan Simple Additive Weighting untuk memilih penerima beasiswa dari beberapa kriteria.',
      ),
    ),
    (
      AkunData.kevin,
      (
        'Proyek Sistem Informasi',
        'Dokumen Kebutuhan Sistem',
        'Menyusun kebutuhan fungsional dan nonfungsional dari hasil wawancara dengan calon pengguna.',
      ),
    ),
    (
      AkunData.kevin,
      (
        'Topik Khusus Sistem Informasi',
        'Model Penerimaan Teknologi',
        'Membahas model TAM untuk menjelaskan alasan pengguna menerima atau menolak sistem baru.',
      ),
    ),
    (
      AkunData.kevin,
      (
        'Seminar Sistem Informasi',
        'Latihan Sidang Proposal',
        'Simulasi presentasi proposal 10 menit lengkap dengan tanya jawab dan masukan dari peserta.',
      ),
    ),
    // ---------------- Bisnis Digital ----------------
    (
      AkunData.maya,
      (
        'Basis Data',
        'ERD Toko Daring',
        'Merancang entitas, atribut, dan relasi untuk toko daring lalu mengubahnya menjadi tabel.',
      ),
    ),
    (
      AkunData.maya,
      (
        'Startup Digital',
        'Lean Canvas',
        'Mengisi lean canvas untuk ide startup sendiri lalu menguji asumsi yang paling berisiko.',
      ),
    ),
    (
      AkunData.maya,
      (
        'Desain UI/UX',
        'Wireframe Aplikasi',
        'Membuat wireframe tiga layar aplikasi dan menguji alurnya bersama teman satu sirkel.',
      ),
    ),
    (
      AkunData.maya,
      (
        'Transformasi Digital',
        'Kematangan Digital UMKM',
        'Menilai tingkat kematangan digital sebuah UMKM lalu menyusun langkah transformasinya.',
      ),
    ),
    (
      AkunData.maya,
      (
        'Analisis Media Sosial',
        'Metrik Engagement',
        'Menghitung engagement rate dari data unggahan dan membandingkan performa beberapa akun.',
      ),
    ),
    (
      AkunData.hendra,
      (
        'Proyek Bisnis Digital',
        'Rencana Bisnis Digital',
        'Menyusun ringkasan rencana bisnis: masalah, solusi, pasar sasaran, dan proyeksi pendapatan.',
      ),
    ),
    (
      AkunData.hendra,
      (
        'Seminar Bisnis Digital',
        'Pitch Deck 5 Menit',
        'Berlatih menyampaikan pitch deck singkat dan menjawab pertanyaan calon investor.',
      ),
    ),
    (
      AkunData.hendra,
      (
        'Kapita Selekta Bisnis Digital',
        'Ekonomi Kreator',
        'Membahas sumber pendapatan kreator konten, seperti iklan, sponsor, dan langganan, dari contoh nyata.',
      ),
    ),
    // ---------------- Teknik Elektro ----------------
    (
      AkunData.fajar,
      (
        'Algoritma dan Pemrograman',
        'Array & Fungsi',
        'Menyimpan data sensor dalam array lalu mengolahnya dengan fungsi rata-rata dan nilai maksimum.',
      ),
    ),
    (
      AkunData.fajar,
      (
        'Sistem Kendali',
        'Kendali PID',
        'Memahami peran parameter P, I, dan D lewat simulasi kendali kecepatan motor DC.',
      ),
    ),
    (
      AkunData.fajar,
      (
        'Sistem Tertanam',
        'Pemrograman Arduino',
        'Membaca sensor suhu dan menyalakan kipas otomatis dengan Arduino langkah demi langkah.',
      ),
    ),
    (
      AkunData.fajar,
      (
        'Pengolahan Sinyal Digital',
        'Filter FIR',
        'Merancang filter FIR lolos-rendah dan melihat pengaruhnya pada sinyal yang bercampur derau.',
      ),
    ),
    (
      AkunData.fajar,
      (
        'Energi Terbarukan',
        'Panel Surya Rumah',
        'Menghitung kebutuhan panel surya dan baterai untuk beban listrik sebuah rumah.',
      ),
    ),
    (
      AkunData.fajar,
      (
        'Perancangan Sistem Elektro',
        'Diagram Blok Sistem',
        'Menyusun diagram blok dan spesifikasi teknis untuk rancangan alat pemantau ketinggian air.',
      ),
    ),
    (
      AkunData.fajar,
      (
        'Topik Khusus Elektro',
        'Arsitektur IoT',
        'Membahas alur Internet of Things dari sensor, gateway, sampai dashboard pemantauan.',
      ),
    ),
    (
      AkunData.fajar,
      (
        'Seminar Teknik Elektro',
        'Menyajikan Data Uji Alat',
        'Menyusun tabel dan grafik hasil pengujian alat agar mudah dibaca saat seminar.',
      ),
    ),
    // ---------------- Manajemen ----------------
    (
      AkunData.lia,
      (
        'Akuntansi Manajemen',
        'Biaya Tetap & Variabel',
        'Memisahkan biaya tetap dan variabel dengan metode titik tertinggi-terendah dari data produksi.',
      ),
    ),
    (
      AkunData.lia,
      (
        'Manajemen Investasi',
        'Return & Risiko Saham',
        'Menghitung return dan simpangan baku beberapa saham untuk membandingkan risikonya.',
      ),
    ),
    (
      AkunData.lia,
      (
        'Bisnis Internasional',
        'Strategi Masuk Pasar',
        'Membandingkan ekspor, lisensi, waralaba, dan joint venture lewat contoh merek lokal yang go internasional.',
      ),
    ),
    (
      AkunData.lia,
      (
        'Manajemen Kualitas',
        'Diagram Fishbone',
        'Mencari akar penyebab keluhan pelanggan dengan diagram fishbone dan diagram Pareto.',
      ),
    ),
    (
      AkunData.lia,
      (
        'Kepemimpinan',
        'Gaya Kepemimpinan',
        'Membedah gaya kepemimpinan transformasional dan situasional lewat studi kasus organisasi mahasiswa.',
      ),
    ),
    (
      AkunData.lia,
      (
        'Seminar Manajemen',
        'Kerangka Makalah Seminar',
        'Memilih topik seminar lalu menyusun kerangka makalah manajemen yang siap dipresentasikan.',
      ),
    ),
    (
      AkunData.lia,
      (
        'Analisis Kasus Bisnis',
        'Langkah Analisis Kasus',
        'Membedah satu kasus bisnis mulai dari identifikasi masalah, alternatif solusi, sampai rekomendasi.',
      ),
    ),
    (
      AkunData.lia,
      (
        'Kapita Selekta Manajemen',
        'Mengelola Tim Hibrida',
        'Membahas cara mengatur tim yang bekerja dari kantor dan dari rumah beserta ukuran kinerjanya.',
      ),
    ),
    // ---------------- Akuntansi ----------------
    (
      AkunData.citra,
      (
        'Statistika',
        'Distribusi Frekuensi',
        'Menyusun tabel distribusi frekuensi dan histogram dari data nilai ujian satu kelas.',
      ),
    ),
    (
      AkunData.citra,
      (
        'Akuntansi Keuangan Lanjutan',
        'Laporan Konsolidasi',
        'Menyusun kertas kerja konsolidasi induk dan anak perusahaan lalu mengeliminasi transaksi antarperusahaan.',
      ),
    ),
    (
      AkunData.citra,
      (
        'Penganggaran',
        'Anggaran Kas',
        'Menyusun anggaran kas tiga bulan dari rencana penjualan, pembelian, dan biaya operasional.',
      ),
    ),
    (
      AkunData.citra,
      (
        'Akuntansi Forensik',
        'Segitiga Kecurangan',
        'Membahas tekanan, kesempatan, dan rasionalisasi dalam kasus kecurangan laporan keuangan.',
      ),
    ),
    (
      AkunData.citra,
      (
        'Akuntansi Syariah',
        'Akad Murabahah',
        'Mencatat transaksi jual beli murabahah dari pengakuan awal sampai pelunasan angsuran.',
      ),
    ),
    (
      AkunData.yosua,
      (
        'Audit Sistem Informasi',
        'Pengendalian Akses',
        'Menguji pengendalian hak akses dan log aktivitas pada sistem akuntansi berbasis komputer.',
      ),
    ),
    (
      AkunData.yosua,
      (
        'Topik Khusus Akuntansi',
        'Laporan Keberlanjutan',
        'Membaca laporan keberlanjutan perusahaan dan mengenali pengungkapan lingkungan serta sosialnya.',
      ),
    ),
    (
      AkunData.yosua,
      (
        'Kapita Selekta Akuntansi',
        'Konvergensi PSAK & IFRS',
        'Membahas penyesuaian PSAK terhadap IFRS dan dampaknya pada penyajian laporan keuangan.',
      ),
    ),
    // ---------------- Mata kuliah umum (semua prodi) ----------------
    (
      AkunData.teguh,
      (
        'Kerja Praktik',
        'Menyusun Laporan KP',
        'Menyusun kerangka laporan kerja praktik dari bab pendahuluan sampai kesimpulan beserta lampirannya.',
      ),
    ),
    (
      AkunData.yosua,
      (
        'Skripsi',
        'Bab 1 Proposal Skripsi',
        'Latihan menulis latar belakang, rumusan masalah, dan batasan penelitian untuk bab 1 proposal.',
      ),
    ),
  ];

  /// Semua sirkel contoh dengan tanggal relatif terhadap [acuan].
  static List<Sirkel> buat(DateTime acuan) {
    DateTime pada(int hari, int jam, [int menit = 0]) =>
        DateTime(acuan.year, acuan.month, acuan.day + hari, jam, menit);

    final tetap = [
      Sirkel(
        id: 's1',
        mataKuliah: 'Kalkulus I',
        judul: 'Limit & Turunan',
        deskripsi: 'Bahas konsep limit sampai aturan turunan lewat contoh soal UTS tahun lalu. Bawa soal yang bikin bingung, kita kupas bareng.',
        cover: AppAssets.coverKalkulus,
        waktuMulai: pada(2, 19),
        lokasi: 'Google Meet',
        level: levelBawaan,
        mentor: AkunData.raka,
        // 9.2b: Dimas diganti peserta tanpa akun karena ia memandu s7 pada jam
        // yang sama (s7 tetap bentrok dengan s1 untuk demo dialog Nadia).
        anggota: const [
          AkunData.nadia,
          AkunData.sinta,
          PesertaContoh.galih,
          AkunData.lia,
          AkunData.kevin,
        ],
        mode: ModeBelajar.online,
        kuota: 8,
      ),
      Sirkel(
        id: 's2',
        mataKuliah: 'Struktur Data',
        judul: 'Tree & Graph',
        deskripsi: 'Latihan traversal tree dan graph langsung di papan tulis. Cocok untuk yang masih bingung membedakan BFS dan DFS.',
        cover: AppAssets.coverStrukdat,
        waktuMulai: pada(4, 10),
        lokasi: 'Perpustakaan Lt. 2',
        level: levelBawaan,
        mentor: AkunData.sinta,
        // 9.2b: Lia diganti peserta tanpa akun (ia memandu sesi pada jam yang
        // bertabrakan).
        anggota: const [
          AkunData.nadia,
          AkunData.raka,
          AkunData.dimas,
          PesertaContoh.salsabila,
          AkunData.kevin,
          AkunData.bima,
        ],
        mode: ModeBelajar.offline,
        kuota: 10,
      ),
      Sirkel(
        id: 's3',
        mataKuliah: 'Basis Data',
        judul: 'Normalisasi 1NF–3NF',
        deskripsi: 'Kupas normalisasi tabel dari 1NF sampai 3NF memakai studi kasus sederhana. Bawa laptop kalau ada.',
        cover: AppAssets.coverBasisData,
        waktuMulai: pada(1, 16),
        lokasi: 'Ruang Diskusi B',
        level: levelBawaan,
        mentor: AkunData.kevin,
        // 9.2b: Lia diganti peserta tanpa akun (bentrok dengan sesi yang ia
        // pandu).
        anggota: const [AkunData.nadia, PesertaContoh.reza, AkunData.dimas],
        mode: ModeBelajar.offline,
        kuota: 6,
      ),
      Sirkel(
        id: 's4',
        mataKuliah: 'Statistika',
        judul: 'Uji Hipotesis',
        deskripsi: 'Belajar menentukan H0 dan H1 lalu memilih uji yang tepat. Kita kerjakan soal latihan bareng sampai paham.',
        cover: AppAssets.coverStatistika,
        waktuMulai: pada(5, 20),
        lokasi: 'Zoom',
        level: levelBawaan,
        mentor: AkunData.lia,
        anggota: const [
          AkunData.raka,
          AkunData.sinta,
          AkunData.dimas,
          AkunData.kevin,
          AkunData.bima,
          AkunData.putri,
          AkunData.rizky,
        ],
        mode: ModeBelajar.online,
        kuota: 8,
      ),
      Sirkel(
        id: 's5',
        mataKuliah: 'Pemrograman Mobile',
        judul: 'Layout di Flutter',
        deskripsi: 'Praktik menyusun Row, Column, dan Stack sampai tampilan rapi di berbagai ukuran layar.',
        cover: AppAssets.coverMobile,
        waktuMulai: pada(3, 18, 30),
        lokasi: 'Discord',
        level: levelBawaan,
        mentor: AkunData.dimas,
        anggota: const [
          AkunData.sinta,
          AkunData.kevin,
          AkunData.bima,
          AkunData.putri,
        ],
        mode: ModeBelajar.online,
        kuota: 8,
      ),
      Sirkel(
        id: 's6',
        mataKuliah: 'B. Inggris Akademik',
        judul: 'Latihan Presentasi',
        deskripsi: 'Latihan presentasi singkat dalam bahasa Inggris dengan suasana santai. Salah ucap itu wajar, yang penting berani mencoba.',
        cover: AppAssets.coverInggris,
        waktuMulai: pada(6, 15),
        lokasi: 'Taman Kampus',
        level: levelBawaan,
        mentor: AkunData.raka,
        anggota: const [AkunData.lia, AkunData.rizky],
        mode: ModeBelajar.offline,
        kuota: 6,
      ),
      // Sengaja di hari yang sama dengan s1 pukul 19.30, bertabrakan dengan
      // s1 (19.00–20.30) yang sudah diikuti Nadia, untuk peringatan bentrok.
      Sirkel(
        id: 's7',
        mataKuliah: 'Pemrograman Mobile',
        judul: 'State Management',
        deskripsi: 'Memahami setState, mengangkat state ke induk, dan kapan widget dibangun ulang.',
        cover: AppAssets.coverMobile,
        waktuMulai: pada(2, 19, 30),
        lokasi: 'Zoom',
        level: levelBawaan,
        mentor: AkunData.dimas,
        anggota: const [AkunData.bima, AkunData.rizky],
        mode: ModeBelajar.online,
        kuota: 6,
      ),
      // Sudah selesai 2 hari lalu dan belum dinilai Nadia (untuk Beri nilai).
      Sirkel(
        id: idSelesaiNadia,
        mataKuliah: 'Algoritma dan Pemrograman',
        judul: 'Flowchart & Pseudocode',
        deskripsi: 'Menerjemahkan soal cerita menjadi flowchart lalu pseudocode sebelum menulis kode.',
        cover: AppAssets.coverStrukdat,
        waktuMulai: pada(-2, 13),
        lokasi: 'Lab Komputer 3',
        level: levelBawaan,
        mentor: AkunData.kevin,
        anggota: const [AkunData.nadia, AkunData.bima, AkunData.putri],
        mode: ModeBelajar.offline,
        kuota: 6,
      ),
      // Rekomendasi Beranda Nadia: mata kuliah KRS SI semester 1 yang sudah
      // punya sirkel (jumlah materi tetap), mentor SI angkatan lebih tua.
      // Jadwal tidak bentrok dengan s1–s3 milik Nadia maupun sesi lain mentornya.
      Sirkel(
        id: 'r1',
        mataKuliah: 'Pengantar Sistem Informasi',
        judul: 'Siklus Pengolahan Data',
        deskripsi: 'Menelusuri input, proses, output, dan umpan balik pada sistem kasir kantin sampai menjadi laporan harian.',
        cover: KurikulumData.sampul('Pengantar Sistem Informasi'),
        waktuMulai: pada(3, 13),
        lokasi: 'Google Meet',
        level: levelBawaan,
        mentor: AkunData.dimas,
        anggota: const [AkunData.bima, AkunData.putri, AkunData.rizky],
        mode: ModeBelajar.online,
        kuota: 8,
      ),
      Sirkel(
        id: 'r2',
        mataKuliah: 'Algoritma dan Pemrograman',
        judul: 'Percabangan & Perulangan',
        deskripsi: 'Latihan if-else, for, dan while dari soal sehari-hari, lalu menelusuri nilai variabel di setiap langkah.',
        cover: KurikulumData.sampul('Algoritma dan Pemrograman'),
        waktuMulai: pada(5, 10),
        lokasi: 'Lab Komputer 3',
        level: levelBawaan,
        mentor: AkunData.kevin,
        anggota: const [AkunData.lia, AkunData.maya],
        mode: ModeBelajar.offline,
        kuota: 6,
      ),
      // 9-E13: contoh sirkel berkursi banyak. Pesertanya semua mahasiswa tanpa
      // akun, jadi jadwal akun terdaftar tidak bertambah; jamnya tidak bentrok
      // dengan sesi lain Sinta.
      Sirkel(
        id: idKursiBanyak,
        mataKuliah: 'Pemrograman Web',
        judul: 'Bedah Soal UAS',
        deskripsi: 'Mengerjakan soal UAS tahun lalu dari HTML, CSS, sampai JavaScript dasar, lalu membahas bagian yang paling sering salah.',
        cover: KurikulumData.sampul('Pemrograman Web'),
        waktuMulai: pada(10, 10),
        lokasi: 'Zoom',
        level: levelBawaan,
        mentor: AkunData.sinta,
        anggota: PesertaContoh.semua,
        mode: ModeBelajar.online,
        kuota: 40,
      ),
    ];
    // 9-E21: sirkel generator mencari tempat di antara jadwal di atas, jadi
    // pengacaknya dipakai bersama dan urutannya tidak boleh berubah.
    final acak = _PengacakJadwal(pada, tetap);
    return [
      ...tetap,
      ..._buatDariRancangan(pada, acak),
      ..._buatDariRancanganLanjut(acak),
    ];
  }

  /// Sirkel dari [_rancanganProdi]. Kuota, peserta, dan mode diturunkan dari
  /// urutan ke-[g]; waktu yang mendatang dari [acak] (9-E21), yang sudah selesai
  /// 1–3 hari lalu. Rancangan ke-2 setiap prodi (kursinya masih ada) selalu dalam
  /// 7 hari pertama.
  static List<Sirkel> _buatDariRancangan(
    DateTime Function(int hari, int jam, [int menit]) pada,
    _PengacakJadwal acak,
  ) {
    final hasil = <Sirkel>[];
    var g = 0;
    for (final MapEntry(key: prodi, value: (mentor, daftar))
        in _rancanganProdi.entries) {
      for (final (i, (mataKuliah, judul, deskripsi)) in daftar.indexed) {
        final selesai = i == 0;
        final (:kuota, :peserta) = _aturanProdi(g, i);
        final pemandu = mentor[i % mentor.length];
        final waktu = selesai
            ? pada(-1 - g % 3, 10)
            : acak.berikutnya(pemandu, dekat: i == 2);
        final online = g.isEven;
        final mk = KurikulumData.cari(mataKuliah, prodi: prodi);

        hasil.add(
          Sirkel(
            id: 'g-${mk?.kode.toLowerCase() ?? g}',
            mataKuliah: mataKuliah,
            judul: judul,
            deskripsi: deskripsi,
            cover: KurikulumData.sampul(mataKuliah),
            waktuMulai: waktu,
            lokasi: online
                ? platformOnline[g % platformOnline.length]
                : ruangKampus[g % ruangKampus.length],
            level: levelBawaan,
            mentor: pemandu,
            anggota: _pilihPeserta(pemandu, peserta, g),
            mode: online ? ModeBelajar.online : ModeBelajar.offline,
            kuota: kuota,
          ),
        );
        g++;
      }
    }
    return hasil;
  }

  /// Sirkel dari [_rancanganLanjut] (7-E1). Urutan ke-[g] melanjutkan
  /// [_buatDariRancangan]; semuanya mendatang (waktunya dari [acak]) dan tidak
  /// penuh: sisa 1 s.d. kuota − 2 kursi, sebagian tinggal 1–2 kursi.
  static List<Sirkel> _buatDariRancanganLanjut(_PengacakJadwal acak) {
    final hasil = <Sirkel>[];
    var g = _rancanganProdi.values.fold<int>(
      0,
      (jumlah, prodi) => jumlah + prodi.$2.length,
    );
    for (final (mentor, (mataKuliah, judul, deskripsi)) in _rancanganLanjut) {
      final (:kuota, :peserta) = _aturanLanjut(g);
      final waktu = acak.berikutnya(mentor);
      final online = g.isEven;
      // Mata kuliah dicari lewat prodi mentor (nama sama di prodi lain tidak dipakai).
      final mk = KurikulumData.cari(mataKuliah, prodi: mentor.prodi);

      hasil.add(
        Sirkel(
          id: 'g-${mk?.kode.toLowerCase() ?? g}',
          mataKuliah: mataKuliah,
          judul: judul,
          deskripsi: deskripsi,
          cover: KurikulumData.sampul(mataKuliah),
          waktuMulai: waktu,
          lokasi: online
              ? platformOnline[g % platformOnline.length]
              : ruangKampus[g % ruangKampus.length],
          level: levelBawaan,
          mentor: mentor,
          anggota: _pilihPeserta(mentor, peserta, g),
          mode: online ? ModeBelajar.online : ModeBelajar.offline,
          kuota: kuota,
        ),
      );
      g++;
    }
    return hasil;
  }

  /// Kuota & jumlah peserta sirkel [_rancanganProdi] ke-[g] (rancangan ke-[i]
  /// dalam prodinya): ke-0 sudah selesai (3 dari 6), ke-1 penuh (4 dari 4),
  /// selebihnya kuota 6/8/10 dengan sisa ≥ 2 kursi.
  static ({int kuota, int peserta}) _aturanProdi(int g, int i) {
    if (i == 0) return (kuota: 6, peserta: 3);
    if (i == 1) return (kuota: 4, peserta: 4);
    final kuota = const [6, 8, 10][g % 3];
    return (kuota: kuota, peserta: 1 + (g * 3) % (kuota - 2));
  }

  /// Kuota & jumlah peserta sirkel [_rancanganLanjut] ke-[g]: sisa 1 s.d.
  /// kuota − 2 kursi (sebagian tinggal 1–2 kursi).
  static ({int kuota, int peserta}) _aturanLanjut(int g) {
    final kuota = const [6, 8, 10][g % 3];
    final sisa = 1 + (g * 3) % (kuota - 2);
    return (kuota: kuota, peserta: kuota - sisa);
  }

  /// 9.2b: kuota & jumlah peserta yang DIMINTA aturan untuk setiap sirkel
  /// generator, berurutan sama dengan sirkel generator di [buat]. Dipakai test
  /// untuk memastikan pool [_calonPeserta] cukup (jumlah anggota tidak
  /// berkurang setelah peserta diganti mahasiswa tanpa akun).
  static List<({int kuota, int peserta})> get aturanGenerator {
    final hasil = <({int kuota, int peserta})>[];
    var g = 0;
    for (final (_, daftar) in _rancanganProdi.values) {
      for (var i = 0; i < daftar.length; i++) {
        hasil.add(_aturanProdi(g++, i));
      }
    }
    for (var j = 0; j < _rancanganLanjut.length; j++) {
      hasil.add(_aturanLanjut(g++));
    }
    return hasil;
  }

  /// [jumlah] peserta berbeda dari [_calonPeserta], mulai dari posisi [mulai],
  /// tanpa mentornya sendiri.
  static List<AppUser> _pilihPeserta(AppUser mentor, int jumlah, int mulai) {
    final hasil = <AppUser>[];
    for (var i = 0; hasil.length < jumlah && i < _calonPeserta.length; i++) {
      final calon = _calonPeserta[(mulai + i) % _calonPeserta.length];
      if (calon.id != mentor.id) hasil.add(calon);
    }
    return hasil;
  }
}
