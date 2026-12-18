import '../models/data_akademik.dart';
import '../models/mata_kuliah.dart';

typedef _Mk = (String nama, int sks, RumpunMataKuliah rumpun);

const _mat = RumpunMataKuliah.matematika;
const _sta = RumpunMataKuliah.statistika;
const _alg = RumpunMataKuliah.algoritma;
const _pro = RumpunMataKuliah.pemrograman;
const _dat = RumpunMataKuliah.data;
const _umu = RumpunMataKuliah.umum;

/// Kurikulum 6 prodi, semester 1–8 (SIAKAD simulasi).
///
/// Kode mata kuliah = 2 huruf prodi + semester + nomor urut, misalnya TI101.
/// Mata kuliah umum (kode UM…) dipakai bersama semua prodi dengan nama yang sama.
/// Mata kuliah prodi boleh bernama sama di prodi lain (misalnya Kalkulus I di TI,
/// SI, dan TE) tetapi kodenya berbeda.
class KurikulumData {
  KurikulumData._();

  static const ti = 'Teknik Informatika';
  static const si = 'Sistem Informasi';
  static const bd = 'Bisnis Digital';
  static const te = 'Teknik Elektro';
  static const mn = 'Manajemen';
  static const ak = 'Akuntansi';

  /// Urutan tetap 6 prodi. Dipakai pemetaan kode prodi tidak baku (kode % 6).
  static const daftarProdi = [ti, si, bd, te, mn, ak];

  /// Kode prodi baku pada digit ke-3 dan ke-4 NIM.
  static const kodeProdiBaku = {
    '11': ti,
    '12': si,
    '13': bd,
    '14': te,
    '21': mn,
    '22': ak,
  };

  /// Prodi dari 2 digit kode NIM. Kode baku memakai [kodeProdiBaku]; kode lain
  /// dipetakan deterministik ke `daftarProdi[kode % 6]` (misalnya 99 → indeks 3,
  /// Teknik Elektro) sehingga semua NIM 9 digit punya prodi.
  static String prodiDariKode(String duaDigit) =>
      kodeProdiBaku[duaDigit] ??
      daftarProdi[(int.tryParse(duaDigit) ?? 0) % daftarProdi.length];

  /// Semester terakhir kurikulum; satu sumber dengan
  /// [DataAkademik.semesterKurikulumTerakhir].
  static const semesterAkhir = DataAkademik.semesterKurikulumTerakhir;

  // ---------------- Mata kuliah umum ----------------
  static const _umum = <int, List<_Mk>>{
    1: [('Pendidikan Pancasila', 2, _umu), ('B. Inggris Akademik', 2, _umu)],
    2: [('Pendidikan Kewarganegaraan', 2, _umu), ('Bahasa Indonesia', 2, _umu)],
    3: [('Kewirausahaan', 2, _umu)],
    7: [('Kerja Praktik', 2, _umu)],
    8: [('Skripsi', 6, _umu)],
  };

  // ---------------- Mata kuliah per prodi (indeks 0 = semester 1) ----------------
  static const _perProdi = <String, (String, List<List<_Mk>>)>{
    ti: (
      'TI',
      [
        [
          ('Kalkulus I', 4, _mat),
          ('Algoritma dan Pemrograman', 4, _alg),
          ('Logika Informatika', 3, _mat),
          ('Pengantar Teknologi Informasi', 2, _dat),
          ('Fisika Dasar', 3, _mat),
        ],
        [
          ('Struktur Data', 4, _alg),
          ('Kalkulus II', 3, _mat),
          ('Matematika Diskrit', 3, _mat),
          ('Pemrograman Berorientasi Objek', 4, _pro),
          ('Sistem Digital', 3, _pro),
        ],
        [
          ('Basis Data', 4, _dat),
          ('Statistika', 3, _sta),
          ('Aljabar Linear', 3, _mat),
          ('Organisasi dan Arsitektur Komputer', 3, _pro),
          ('Pemrograman Web', 3, _pro),
          ('Sistem Operasi', 3, _pro),
        ],
        [
          ('Pemrograman Mobile', 3, _pro),
          ('Jaringan Komputer', 3, _pro),
          ('Analisis dan Desain Algoritma', 3, _alg),
          ('Rekayasa Perangkat Lunak', 3, _pro),
          ('Interaksi Manusia dan Komputer', 3, _umu),
          ('Metode Numerik', 3, _mat),
        ],
        [
          ('Kecerdasan Buatan', 3, _alg),
          ('Sistem Terdistribusi', 3, _pro),
          ('Keamanan Informasi', 3, _pro),
          ('Grafika Komputer', 3, _mat),
          ('Manajemen Proyek TI', 3, _umu),
          ('Basis Data Lanjut', 3, _dat),
        ],
        [
          ('Pembelajaran Mesin', 3, _sta),
          ('Komputasi Awan', 3, _pro),
          ('Metodologi Penelitian', 2, _umu),
          ('Pengolahan Citra Digital', 3, _mat),
          ('Etika Profesi', 2, _umu),
          ('Pemrograman Game', 3, _pro),
        ],
        [
          ('Proyek Perangkat Lunak', 4, _pro),
          ('Topik Khusus Informatika', 3, _alg),
        ],
        [('Seminar Informatika', 2, _umu)],
      ],
    ),
    si: (
      'SI',
      [
        [
          ('Kalkulus I', 3, _mat),
          ('Pengantar Sistem Informasi', 3, _dat),
          ('Algoritma dan Pemrograman', 4, _alg),
          ('Pengantar Bisnis', 3, _umu),
          ('Matematika Diskrit', 3, _mat),
        ],
        [
          ('Basis Data', 4, _dat),
          ('Struktur Data', 3, _alg),
          ('Statistika', 3, _sta),
          ('Sistem Informasi Manajemen', 3, _dat),
          ('Akuntansi Dasar', 3, _sta),
        ],
        [
          ('Analisis dan Perancangan Sistem', 3, _dat),
          ('Pemrograman Web', 3, _pro),
          ('Pemrograman Berorientasi Objek', 4, _pro),
          ('Jaringan Komputer', 3, _pro),
          ('Manajemen Proses Bisnis', 3, _umu),
        ],
        [
          ('Pemrograman Mobile', 3, _pro),
          ('Rekayasa Perangkat Lunak', 3, _pro),
          ('Interaksi Manusia dan Komputer', 3, _umu),
          ('Data Warehouse', 3, _dat),
          ('Enterprise Resource Planning', 3, _dat),
          ('Riset Operasi', 3, _sta),
        ],
        [
          ('Manajemen Proyek SI', 3, _umu),
          ('Audit Sistem Informasi', 3, _dat),
          ('Business Intelligence', 3, _sta),
          ('E-Business', 3, _umu),
          ('Keamanan Informasi', 3, _pro),
          ('Arsitektur Enterprise', 3, _dat),
        ],
        [
          ('Tata Kelola TI', 3, _umu),
          ('Analitik Data', 3, _sta),
          ('Metodologi Penelitian', 2, _umu),
          ('Sistem Pendukung Keputusan', 3, _dat),
          ('Etika Profesi', 2, _umu),
        ],
        [
          ('Proyek Sistem Informasi', 4, _dat),
          ('Topik Khusus Sistem Informasi', 3, _dat),
        ],
        [('Seminar Sistem Informasi', 2, _umu)],
      ],
    ),
    bd: (
      'BD',
      [
        [
          ('Pengantar Bisnis Digital', 3, _umu),
          ('Matematika Bisnis', 3, _mat),
          ('Pengantar Manajemen', 3, _umu),
          ('Dasar Pemrograman', 3, _pro),
          ('Pengantar Ekonomi', 3, _sta),
        ],
        [
          ('Statistika Bisnis', 3, _sta),
          ('Pemasaran Digital', 3, _umu),
          ('Basis Data', 3, _dat),
          ('Akuntansi Dasar', 3, _sta),
          ('Desain Grafis Digital', 3, _pro),
        ],
        [
          ('E-Commerce', 3, _pro),
          ('Perilaku Konsumen', 3, _umu),
          ('Analitik Bisnis', 3, _sta),
          ('Pemrograman Web', 3, _pro),
          ('Manajemen Keuangan', 3, _sta),
        ],
        [
          ('Manajemen Produk Digital', 3, _umu),
          ('Search Engine Optimization', 3, _dat),
          ('Sistem Pembayaran Digital', 3, _pro),
          ('Manajemen Rantai Pasok', 3, _umu),
          ('Riset Pemasaran', 3, _sta),
          ('Hukum Bisnis Digital', 2, _umu),
        ],
        [
          ('Startup Digital', 3, _umu),
          ('Big Data untuk Bisnis', 3, _dat),
          ('Desain UI/UX', 3, _pro),
          ('Customer Relationship Management', 3, _dat),
          ('Manajemen Inovasi', 3, _umu),
        ],
        [
          ('Transformasi Digital', 3, _umu),
          ('Metodologi Penelitian', 2, _umu),
          ('Etika Bisnis', 2, _umu),
          ('Analisis Media Sosial', 3, _dat),
          ('Manajemen Risiko', 3, _sta),
        ],
        [
          ('Proyek Bisnis Digital', 4, _umu),
          ('Seminar Bisnis Digital', 2, _umu),
        ],
        [('Kapita Selekta Bisnis Digital', 2, _umu)],
      ],
    ),
    te: (
      'TE',
      [
        [
          ('Kalkulus I', 4, _mat),
          ('Fisika Dasar I', 3, _mat),
          ('Pengantar Teknik Elektro', 2, _umu),
          ('Kimia Dasar', 2, _mat),
          ('Menggambar Teknik', 2, _umu),
        ],
        [
          ('Kalkulus II', 3, _mat),
          ('Fisika Dasar II', 3, _mat),
          ('Rangkaian Listrik I', 3, _mat),
          ('Algoritma dan Pemrograman', 3, _alg),
          ('Sistem Digital', 3, _pro),
        ],
        [
          ('Rangkaian Listrik II', 3, _mat),
          ('Elektronika Dasar', 3, _pro),
          ('Matematika Teknik', 3, _mat),
          ('Medan Elektromagnetik', 3, _mat),
          ('Pengukuran Listrik', 3, _sta),
        ],
        [
          ('Sinyal dan Sistem', 3, _mat),
          ('Elektronika Analog', 3, _pro),
          ('Mikroprosesor', 3, _pro),
          ('Mesin Listrik', 3, _mat),
          ('Probabilitas dan Statistika', 3, _sta),
          ('Dasar Sistem Kendali', 3, _mat),
        ],
        [
          ('Sistem Kendali', 3, _mat),
          ('Sistem Tenaga Listrik', 3, _mat),
          ('Telekomunikasi', 3, _pro),
          ('Elektronika Daya', 3, _pro),
          ('Sistem Tertanam', 3, _pro),
        ],
        [
          ('Pengolahan Sinyal Digital', 3, _mat),
          ('Instrumentasi', 3, _sta),
          ('Metodologi Penelitian', 2, _umu),
          ('Energi Terbarukan', 3, _mat),
          ('Etika Profesi', 2, _umu),
        ],
        [
          ('Perancangan Sistem Elektro', 4, _pro),
          ('Topik Khusus Elektro', 3, _mat),
        ],
        [('Seminar Teknik Elektro', 2, _umu)],
      ],
    ),
    mn: (
      'MN',
      [
        [
          ('Pengantar Manajemen', 3, _umu),
          ('Pengantar Ekonomi Mikro', 3, _sta),
          ('Matematika Ekonomi', 3, _mat),
          ('Pengantar Akuntansi', 3, _sta),
          ('Pengantar Bisnis', 3, _umu),
        ],
        [
          ('Statistika', 3, _sta),
          ('Ekonomi Makro', 3, _sta),
          ('Manajemen Pemasaran', 3, _umu),
          ('Perilaku Organisasi', 3, _umu),
          ('Akuntansi Manajemen', 3, _sta),
        ],
        [
          ('Manajemen Keuangan', 3, _sta),
          ('Manajemen Sumber Daya Manusia', 3, _umu),
          ('Manajemen Operasional', 3, _umu),
          ('Sistem Informasi Manajemen', 3, _dat),
          ('Hukum Bisnis', 2, _umu),
        ],
        [
          ('Riset Operasi', 3, _sta),
          ('Manajemen Strategik', 3, _umu),
          ('Perilaku Konsumen', 3, _umu),
          ('Ekonomi Manajerial', 3, _sta),
          ('Komunikasi Bisnis', 2, _umu),
          ('Studi Kelayakan Bisnis', 3, _sta),
        ],
        [
          ('Manajemen Investasi', 3, _sta),
          ('Manajemen Risiko', 3, _sta),
          ('Bisnis Internasional', 3, _umu),
          ('Manajemen Perubahan', 3, _umu),
          ('Pemasaran Digital', 3, _umu),
        ],
        [
          ('Metodologi Penelitian', 2, _umu),
          ('Etika Bisnis', 2, _umu),
          ('Manajemen Kualitas', 3, _sta),
          ('Kepemimpinan', 3, _umu),
          ('Manajemen Proyek', 3, _umu),
        ],
        [('Seminar Manajemen', 2, _umu), ('Analisis Kasus Bisnis', 3, _umu)],
        [('Kapita Selekta Manajemen', 2, _umu)],
      ],
    ),
    ak: (
      'AK',
      [
        [
          ('Pengantar Akuntansi I', 3, _sta),
          ('Pengantar Manajemen', 3, _umu),
          ('Matematika Ekonomi', 3, _mat),
          ('Pengantar Ekonomi Mikro', 3, _sta),
          ('Pengantar Bisnis', 3, _umu),
        ],
        [
          ('Pengantar Akuntansi II', 3, _sta),
          ('Statistika', 3, _sta),
          ('Ekonomi Makro', 3, _sta),
          ('Hukum Bisnis', 2, _umu),
          ('Sistem Informasi Akuntansi', 3, _dat),
        ],
        [
          ('Akuntansi Keuangan Menengah I', 3, _sta),
          ('Akuntansi Biaya', 3, _sta),
          ('Perpajakan I', 3, _sta),
          ('Manajemen Keuangan', 3, _sta),
          ('Aplikasi Komputer Akuntansi', 3, _pro),
        ],
        [
          ('Akuntansi Keuangan Menengah II', 3, _sta),
          ('Akuntansi Manajemen', 3, _sta),
          ('Perpajakan II', 3, _sta),
          ('Auditing I', 3, _dat),
          ('Akuntansi Sektor Publik', 3, _sta),
          ('Analisis Laporan Keuangan', 3, _sta),
        ],
        [
          ('Akuntansi Keuangan Lanjutan', 3, _sta),
          ('Auditing II', 3, _dat),
          ('Sistem Pengendalian Manajemen', 3, _umu),
          ('Penganggaran', 3, _sta),
          ('Teori Akuntansi', 3, _umu),
        ],
        [
          ('Metodologi Penelitian', 2, _umu),
          ('Etika Profesi Akuntan', 2, _umu),
          ('Akuntansi Forensik', 3, _dat),
          ('Seminar Akuntansi', 2, _umu),
          ('Akuntansi Syariah', 3, _sta),
        ],
        [
          ('Audit Sistem Informasi', 3, _dat),
          ('Topik Khusus Akuntansi', 3, _sta),
        ],
        [('Kapita Selekta Akuntansi', 2, _umu)],
      ],
    ),
  };

  /// Semua mata kuliah (umum lebih dulu, lalu per prodi sesuai [daftarProdi]).
  static final List<MataKuliah> semua = [
    for (final MapEntry(key: semester, value: daftar) in _umum.entries)
      for (final (i, (nama, sks, rumpun)) in daftar.indexed)
        MataKuliah(
          kode: _kode('UM', semester, i),
          nama: nama,
          sks: sks,
          semester: semester,
          prodi: MataKuliah.prodiUmum,
          rumpun: rumpun,
        ),
    for (final prodi in daftarProdi)
      for (final (s, daftar) in _perProdi[prodi]!.$2.indexed)
        for (final (i, (nama, sks, rumpun)) in daftar.indexed)
          MataKuliah(
            kode: _kode(_perProdi[prodi]!.$1, s + 1, i),
            nama: nama,
            sks: sks,
            semester: s + 1,
            prodi: prodi,
            rumpun: rumpun,
          ),
  ];

  static String _kode(String awalan, int semester, int i) =>
      '$awalan$semester${(i + 1).toString().padLeft(2, '0')}';

  /// Mata kuliah [prodi] pada [semester] (1–8): mata kuliah prodi lalu mata kuliah umum.
  static List<MataKuliah> mataKuliahSemester(String prodi, int semester) => [
    for (final mk in semua)
      if (mk.prodi == prodi && mk.semester == semester) mk,
    for (final mk in semua)
      if (mk.prodi == MataKuliah.prodiUmum && mk.semester == semester) mk,
  ];

  /// Mencari mata kuliah berdasarkan nama. Bila [prodi] diisi, versi prodi itu
  /// (atau versi umum) didahulukan.
  static MataKuliah? cari(String nama, {String? prodi}) {
    final cocok = [
      for (final mk in semua)
        if (mk.nama == nama) mk,
    ];
    if (cocok.isEmpty) return null;
    if (prodi != null) {
      for (final mk in cocok) {
        if (mk.prodi == prodi || mk.prodi == MataKuliah.prodiUmum) return mk;
      }
    }
    return cocok.first;
  }

  /// Sampul mata kuliah dari rumpunnya; sampul bahasa/umum bila nama tidak dikenal.
  static String sampul(String nama) =>
      cari(nama)?.sampul ?? MataKuliah.sampulRumpun(RumpunMataKuliah.umum);
}
