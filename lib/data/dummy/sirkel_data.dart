import '../../core/constants/app_assets.dart';
import '../models/app_user.dart';
import '../models/sirkel.dart';
import 'akun_data.dart';
import 'kurikulum_data.dart';

/// Rancangan sirkel per prodi: mata kuliah + judul + deskripsi. Waktu, kuota,
/// mode, dan anggota dihitung di [SirkelData.buat].
typedef _Rancangan = (String mataKuliah, String judul, String deskripsi);

/// Data sirkel contoh. Tanggal sesi RELATIF terhadap waktu acuan (saat data
/// dibuat/di-reset), jadi demo selalu punya sesi mendatang.
///
/// s1–s8 ditulis langsung (dipakai banyak test). Sirkel lain dibentuk dari
/// [_rancanganProdi]: untuk tiap prodi, rancangan ke-0 SUDAH SELESAI dan
/// rancangan ke-1 PENUH (masih akan datang).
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

  /// Peserta yang bisa mengisi sirkel buatan generator (Nadia tidak termasuk,
  /// agar daftar sirkel yang ia ikuti tetap seperti di atas).
  static const _calonPeserta = [
    AkunData.raka,
    AkunData.sinta,
    AkunData.dimas,
    AkunData.lia,
    AkunData.kevin,
    AkunData.bima,
    AkunData.putri,
    AkunData.rizky,
    AkunData.maya,
    AkunData.fajar,
    AkunData.citra,
  ];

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

  /// Semua sirkel contoh dengan tanggal relatif terhadap [acuan].
  static List<Sirkel> buat(DateTime acuan) {
    DateTime pada(int hari, int jam, [int menit = 0]) =>
        DateTime(acuan.year, acuan.month, acuan.day + hari, jam, menit);

    return [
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
        anggota: const [
          AkunData.nadia,
          AkunData.sinta,
          AkunData.dimas,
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
        anggota: const [
          AkunData.nadia,
          AkunData.raka,
          AkunData.dimas,
          AkunData.lia,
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
        anggota: const [AkunData.nadia, AkunData.lia, AkunData.dimas],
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
      ..._buatDariRancangan(pada),
    ];
  }

  /// Sirkel dari [_rancanganProdi]. Angka diturunkan dari urutan ke-[g] agar
  /// hasilnya selalu sama: tanggal 1–21 hari ke depan, jam 08.00–20.00.
  static List<Sirkel> _buatDariRancangan(
    DateTime Function(int hari, int jam, [int menit]) pada,
  ) {
    final hasil = <Sirkel>[];
    var g = 0;
    for (final MapEntry(key: prodi, value: (mentor, daftar))
        in _rancanganProdi.entries) {
      for (final (i, (mataKuliah, judul, deskripsi)) in daftar.indexed) {
        final selesai = i == 0;
        final penuh = i == 1;
        final kuota = selesai
            ? 6
            : penuh
            ? 4
            : const [6, 8, 10][g % 3];
        final jumlahPeserta = selesai
            ? 3
            : penuh
            ? kuota
            : 1 + (g * 3) % (kuota - 2);
        final jam = 8 + (g * 5) % 13;
        final waktu = selesai
            ? pada(-1 - g % 3, 10)
            : pada(1 + (g * 7) % 21, jam, jam < 20 && g.isOdd ? 30 : 0);
        final pemandu = mentor[i % mentor.length];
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
            anggota: _pilihPeserta(pemandu, jumlahPeserta, g),
            mode: online ? ModeBelajar.online : ModeBelajar.offline,
            kuota: kuota,
          ),
        );
        g++;
      }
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
