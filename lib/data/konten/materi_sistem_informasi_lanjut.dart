import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Sistem Informasi semester 5–8 yang punya
/// sirkel (7-E2).
class MateriSistemInformasiLanjut {
  MateriSistemInformasiLanjut._();

  static const daftar = <Materi>[
    // ---------------- Manajemen Proyek SI ----------------
    Materi(
      id: 'm-si501',
      judul: 'Penjadwalan Proyek dengan Gantt Chart dan CPM',
      mataKuliah: 'Manajemen Proyek SI',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Work Breakdown Structure dan Estimasi Durasi',
          paragraf: [
            'Jadwal proyek sistem informasi dimulai dari Work Breakdown Structure (WBS), yaitu pemecahan seluruh lingkup proyek menjadi paket kerja yang cukup kecil untuk diperkirakan dan ditugaskan. Proyek aplikasi pendaftaran sirkel, misalnya, dipecah menjadi analisis kebutuhan, perancangan basis data, perancangan antarmuka, pemrograman, pengujian, dan pelatihan pengguna.',
            'Setiap paket kerja diberi perkiraan durasi. Bila pengalaman sebelumnya sedikit, gunakan estimasi tiga titik: optimis (a), paling mungkin (m), dan pesimis (b), lalu hitung rata-rata berbobot. Cara ini mengurangi kecenderungan menulis durasi terlalu optimis.',
          ],
          rumus: ['Estimasi tiga titik (PERT): te = (a + 4m + b) / 6'],
        ),
        BagianMateri(
          judul: 'Gantt Chart dan Ketergantungan Tugas',
          paragraf: [
            'Gantt chart menampilkan tugas sebagai batang horizontal pada garis waktu. Panjang batang menunjukkan durasi, dan anak panah antarbatang menunjukkan ketergantungan. Jenis ketergantungan yang paling umum adalah finish-to-start: tugas B baru boleh dimulai setelah tugas A selesai, misalnya pemrograman setelah rancangan basis data disetujui.',
            'Gantt chart mudah dibaca oleh pemangku kepentingan, tetapi tidak langsung memperlihatkan tugas mana yang boleh terlambat dan mana yang tidak. Untuk itu jadwal dianalisis dengan Critical Path Method (CPM), lalu hasilnya ditandai di Gantt chart, misalnya batang kritis diberi warna berbeda.',
          ],
        ),
        BagianMateri(
          judul: 'Jalur Kritis dengan CPM',
          paragraf: [
            'CPM menghitung empat nilai untuk setiap tugas. Forward pass dari awal menghasilkan Early Start (ES) dan Early Finish (EF = ES + durasi); ES sebuah tugas adalah EF terbesar dari pendahulunya. Backward pass dari akhir menghasilkan Late Finish (LF) dan Late Start (LS = LF − durasi); LF sebuah tugas adalah LS terkecil dari penerusnya.',
            'Slack (float) = LS − ES, yaitu berapa lama tugas boleh tertunda tanpa memundurkan proyek. Tugas dengan slack nol membentuk jalur kritis, jalur terpanjang di jaringan. Keterlambatan satu hari pada jalur kritis langsung memundurkan tanggal selesai proyek.',
          ],
          tabel: TabelMateri(
            kolom: [
              'Tugas',
              'Durasi',
              'Pendahulu',
              'ES',
              'EF',
              'LS',
              'LF',
              'Slack',
            ],
            baris: [
              ['A Analisis', '3', '-', '0', '3', '0', '3', '0'],
              ['B Basis data', '4', 'A', '3', '7', '3', '7', '0'],
              ['C Desain UI', '2', 'A', '3', '5', '7', '9', '4'],
              ['D Pemrograman', '5', 'B', '7', '12', '7', '12', '0'],
              ['E Konten', '3', 'C', '5', '8', '9', '12', '4'],
              ['F Pengujian', '2', 'D, E', '12', '14', '12', '14', '0'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Dari tabel di atas (durasi dalam minggu), tentukan jalur kritis, lama proyek, dan dampak bila Desain UI terlambat 3 minggu.',
            pembahasan:
                'Jalur A–B–D–F = 3 + 4 + 5 + 2 = 14 minggu; jalur A–C–E–F = 3 + 2 + 3 + 2 = 10 minggu.\n'
                'Jalur kritis A–B–D–F, lama proyek 14 minggu.\n'
                'Desain UI punya slack 4 minggu, jadi terlambat 3 minggu tidak memundurkan proyek.',
          ),
        ),
        BagianMateri(
          judul: 'Mengendalikan Jadwal dan Biaya',
          paragraf: [
            'Jadwal yang sudah disetujui menjadi baseline. Selama proyek berjalan, kemajuan dibandingkan dengan baseline memakai Earned Value Management. Planned Value (PV) adalah nilai pekerjaan yang direncanakan selesai, Earned Value (EV) nilai pekerjaan yang benar-benar selesai, dan Actual Cost (AC) biaya yang sudah dikeluarkan.',
            'Indeks kinerja jadwal SPI = EV / PV dan indeks kinerja biaya CPI = EV / AC. Nilai di bawah 1 berarti proyek terlambat atau boros. Misalnya, PV Rp 60 juta, EV Rp 48 juta, dan AC Rp 54 juta memberi SPI 0,80 dan CPI sekitar 0,89: proyek terlambat dan biayanya melebihi rencana untuk pekerjaan yang sudah selesai. Tindakan koreksi dapat berupa menambah orang di jalur kritis (crashing) atau mengerjakan tugas secara paralel (fast tracking).',
          ],
          rumus: ['SPI = EV / PV', 'CPI = EV / AC'],
        ),
      ],
      ringkasan: [
        'WBS memecah lingkup proyek menjadi paket kerja yang bisa diestimasi.',
        'Gantt chart menampilkan durasi dan ketergantungan tugas.',
        'CPM: forward pass (ES, EF), backward pass (LS, LF), slack = LS − ES.',
        'Tugas dengan slack nol membentuk jalur kritis yang menentukan lama proyek.',
        'SPI dan CPI di bawah 1 menandakan proyek terlambat atau boros.',
      ],
    ),

    // ---------------- Business Intelligence ----------------
    Materi(
      id: 'm-si503',
      judul: 'Dari Data Transaksi ke Dashboard: ETL dan OLAP',
      mataKuliah: 'Business Intelligence',
      prodi: KurikulumData.si,
      format: 'PPT',
      halaman: 15,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Arsitektur Business Intelligence',
          paragraf: [
            'Business Intelligence (BI) adalah rangkaian proses dan alat untuk mengubah data operasional menjadi informasi yang membantu keputusan. Alurnya dimulai dari sumber data (aplikasi kasir, sistem pemesanan, berkas spreadsheet), lalu ETL, gudang data atau data mart, lapisan analisis, dan akhirnya laporan serta dashboard bagi manajer.',
            'Sistem operasional dirancang untuk mencatat transaksi dengan cepat, sedangkan sistem BI dirancang untuk membaca dan meringkas data dalam jumlah besar. Karena itu data analisis disimpan terpisah agar laporan berat tidak memperlambat kasir yang sedang melayani pelanggan.',
          ],
        ),
        BagianMateri(
          judul: 'Transformasi Data dengan SQL',
          paragraf: [
            'Tahap transform adalah bagian ETL yang paling banyak memakan waktu. Data mentah sering kotor: nama kota ditulis dengan huruf dan spasi yang berbeda, tanggal disimpan sebagai teks, ada baris ganda, dan ada transaksi uji coba bernilai nol. Data seperti ini harus dibersihkan sebelum dimuat, karena laporan yang dihitung dari data kotor akan menyesatkan.',
            'Kueri di bawah memuat data penjualan bersih ke tabel analisis: kota diseragamkan dengan TRIM dan UPPER, jumlah dihitung ulang dari harga dan kuantitas, transaksi tanpa kode pelanggan dibuang, dan baris ganda disatukan dengan GROUP BY pada kunci transaksi.',
          ],
          kode: KodeMateri(
            bahasa: 'SQL',
            isi: r'''
INSERT INTO penjualan_bersih (id_transaksi, tanggal, kota, total)
SELECT id_transaksi,
       CAST(tanggal_teks AS DATE)      AS tanggal,
       UPPER(TRIM(kota))               AS kota,
       MAX(harga * kuantitas)          AS total
FROM penjualan_mentah
WHERE kode_pelanggan IS NOT NULL
  AND harga * kuantitas > 0
GROUP BY id_transaksi, tanggal_teks, UPPER(TRIM(kota));''',
          ),
        ),
        BagianMateri(
          judul: 'Operasi OLAP',
          paragraf: [
            'OLAP (Online Analytical Processing) memandang data sebagai kubus dengan beberapa dimensi, misalnya waktu, cabang, dan produk, serta ukuran seperti total penjualan. Operasi dasarnya adalah roll-up (meringkas ke tingkat lebih tinggi, misalnya dari bulan ke kuartal), drill-down (kebalikannya), slice (memilih satu nilai dimensi, misalnya hanya kuartal 2), dice (memilih beberapa nilai di beberapa dimensi), dan pivot (memutar sudut pandang tabel).',
            'Dalam SQL, roll-up paling sederhana dilakukan dengan GROUP BY pada kolom tingkat yang lebih tinggi. Drill-down dilakukan dengan menambah kolom pengelompokan. Tabel di bawah menunjukkan hasil roll-up penjualan per cabang dan kuartal.',
          ],
          tabel: TabelMateri(
            kolom: ['Cabang', 'Kuartal 1', 'Kuartal 2', 'Total'],
            baris: [
              ['Cabang Kota', 'Rp 70 jt', 'Rp 80 jt', 'Rp 150 jt'],
              ['Cabang Kampus', 'Rp 50 jt', 'Rp 58 jt', 'Rp 108 jt'],
              ['Semua cabang', 'Rp 120 jt', 'Rp 138 jt', 'Rp 258 jt'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'KPI dan Rancangan Dashboard',
          paragraf: [
            'Key Performance Indicator (KPI) adalah ukuran yang langsung terkait tujuan bisnis, misalnya pertumbuhan penjualan per kuartal atau rasio pelanggan yang kembali membeli. KPI yang baik punya definisi rumus yang jelas, sumber data yang pasti, target, dan pemilik yang bertanggung jawab.',
            'Dashboard yang efektif menampilkan sedikit KPI terpenting di bagian atas, tren di bawahnya, lalu rincian bila pengguna ingin menelusuri. Pilih grafik sesuai pesan: garis untuk tren waktu, batang untuk perbandingan antarkelompok, dan tabel untuk angka yang perlu dibaca persis. Hindari grafik tiga dimensi dan warna berlebihan yang menyulitkan pembacaan.',
          ],
          rumus: [
            'Pertumbuhan (%) = (nilai periode ini − nilai periode lalu) / nilai periode lalu × 100',
          ],
          contoh: ContohSoal(
            soal: 'Dari tabel roll-up, hitung pertumbuhan penjualan semua cabang dari kuartal 1 ke kuartal 2, dan cabang mana yang tumbuh lebih cepat.',
            pembahasan:
                'Semua cabang: (138 − 120) / 120 × 100 = 15%.\n'
                'Cabang Kota: (80 − 70) / 70 × 100 ≈ 14,3%.\n'
                'Cabang Kampus: (58 − 50) / 50 × 100 = 16%.\n'
                'Cabang Kampus tumbuh lebih cepat walaupun nilainya lebih kecil.',
          ),
        ),
      ],
      ringkasan: [
        'BI mengalirkan data dari sumber melalui ETL ke gudang data, analisis, dan dashboard.',
        'Transform membersihkan, menyeragamkan, dan menghapus data ganda sebelum dimuat.',
        'OLAP: roll-up, drill-down, slice, dice, dan pivot pada kubus data.',
        'KPI butuh rumus, sumber data, target, dan pemilik yang jelas.',
      ],
    ),

    // ---------------- Tata Kelola TI ----------------
    Materi(
      id: 'm-si601',
      judul: 'Tata Kelola TI dengan Kerangka COBIT',
      mataKuliah: 'Tata Kelola TI',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Tata Kelola Berbeda dengan Manajemen',
          paragraf: [
            'Tata kelola TI memastikan bahwa penggunaan teknologi informasi mendukung tujuan organisasi, risikonya terkendali, dan sumber dayanya dipakai dengan bertanggung jawab. Tata kelola dijalankan oleh pimpinan tertinggi, misalnya rektorat atau dewan direksi, melalui tiga kegiatan: mengevaluasi kebutuhan, memberi arah, dan memantau hasil.',
            'Manajemen TI dijalankan oleh unit pelaksana, misalnya direktorat sistem informasi kampus, yang merencanakan, membangun, menjalankan, dan memantau layanan TI sesuai arah yang ditetapkan. Contohnya, rektorat menetapkan bahwa semua layanan akademik harus tersedia 99% waktu kuliah; direktorat TI yang menyusun cara mencapainya.',
          ],
        ),
        BagianMateri(
          judul: 'Domain dalam COBIT',
          paragraf: [
            'COBIT adalah kerangka tata kelola dan manajemen TI yang disusun asosiasi profesional audit dan tata kelola TI. Pada edisi COBIT 2019, kerangka ini memuat 40 tujuan tata kelola dan manajemen yang dikelompokkan ke lima domain. Satu domain untuk tata kelola, empat domain untuk manajemen.',
            'Setiap tujuan berisi proses, struktur organisasi, informasi, keterampilan, dan budaya yang dibutuhkan. Organisasi tidak harus menjalankan semuanya dengan tingkat yang sama; tujuan dipilih dan diprioritaskan sesuai kebutuhan masing-masing.',
          ],
          tabel: TabelMateri(
            kolom: ['Domain', 'Fokus', 'Contoh di kampus'],
            baris: [
              [
                'EDM',
                'Evaluasi, arahkan, pantau',
                'Rektorat menetapkan prioritas investasi TI',
              ],
              [
                'APO',
                'Selaraskan, rencanakan, atur',
                'Rencana strategis TI lima tahunan',
              ],
              [
                'BAI',
                'Bangun, peroleh, terapkan',
                'Pengembangan sistem informasi akademik baru',
              ],
              [
                'DSS',
                'Kirim, layani, dukung',
                'Layanan bantuan dan pencadangan data',
              ],
              [
                'MEA',
                'Pantau, evaluasi, nilai',
                'Audit internal kinerja layanan TI',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Kaskade Tujuan',
          paragraf: [
            'COBIT menghubungkan kebutuhan pemangku kepentingan dengan proses TI melalui kaskade tujuan. Kebutuhan pemangku kepentingan diterjemahkan menjadi tujuan organisasi, lalu tujuan penyelarasan (tujuan TI), dan akhirnya tujuan tata kelola serta manajemen yang perlu diprioritaskan.',
            'Contohnya, mahasiswa membutuhkan pendaftaran mata kuliah yang lancar. Tujuan organisasi: layanan akademik yang berorientasi mahasiswa. Tujuan penyelarasan: layanan TI tersedia dan andal. Tujuan COBIT yang relevan antara lain pengelolaan ketersediaan dan kapasitas, pengelolaan insiden, dan pengelolaan perubahan, karena gangguan sering terjadi setelah sistem diperbarui tanpa uji coba.',
          ],
        ),
        BagianMateri(
          judul: 'Tingkat Kapabilitas dan Analisis Kesenjangan',
          paragraf: [
            'Kematangan setiap proses dinilai dengan tingkat kapabilitas 0 sampai 5. Tingkat 0 berarti proses tidak berjalan, tingkat 1 dilakukan secara tidak teratur, tingkat 2 sudah terencana dan mencapai tujuan dasarnya, tingkat 3 terdefinisi dan terdokumentasi di seluruh organisasi, tingkat 4 terukur secara kuantitatif, dan tingkat 5 terus dioptimalkan.',
            'Penilaian membandingkan tingkat saat ini dengan target. Selisihnya menjadi dasar rencana perbaikan. Target tidak harus 5; untuk kebanyakan kampus, tingkat 3 sudah memadai bagi proses pendukung, sedangkan proses yang kritis bagi layanan mahasiswa bisa ditargetkan 4.',
          ],
          contoh: ContohSoal(
            soal: 'Pengelolaan insiden di sebuah kampus dinilai pada tingkat 2, dengan target tingkat 4. Susun dua langkah perbaikan.',
            pembahasan:
                'Kesenjangan = 4 − 2 = 2 tingkat.\n'
                'Menuju tingkat 3: tetapkan prosedur baku pelaporan dan penanganan insiden yang dipakai semua unit.\n'
                'Menuju tingkat 4: ukur waktu penyelesaian insiden dan persentase insiden yang selesai sesuai target, lalu laporkan setiap bulan.',
          ),
        ),
      ],
      ringkasan: [
        'Tata kelola: evaluasi, arahkan, pantau; manajemen: rencanakan, bangun, jalankan, pantau.',
        'COBIT 2019 memuat 40 tujuan dalam domain EDM, APO, BAI, DSS, dan MEA.',
        'Kaskade tujuan menghubungkan kebutuhan pemangku kepentingan dengan proses TI.',
        'Tingkat kapabilitas 0–5 dipakai untuk analisis kesenjangan dan rencana perbaikan.',
      ],
    ),

    // ---------------- Sistem Pendukung Keputusan ----------------
    Materi(
      id: 'm-si604',
      judul: 'Metode Simple Additive Weighting (SAW)',
      mataKuliah: 'Sistem Pendukung Keputusan',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Sistem Pendukung Keputusan dan MADM',
          paragraf: [
            'Sistem Pendukung Keputusan (SPK) membantu pengambil keputusan menghadapi masalah semi-terstruktur, bukan menggantikan keputusannya. Komponennya adalah basis data, basis model (metode perhitungan), dan antarmuka pengguna. Hasil SPK berupa peringkat atau rekomendasi yang tetap ditinjau manusia.',
            'Banyak masalah SPK berbentuk Multi-Attribute Decision Making (MADM): memilih alternatif terbaik dari beberapa kriteria sekaligus. Contohnya memilih penerima beasiswa berdasarkan IPK, penghasilan orang tua, dan prestasi. Metode MADM yang paling sederhana dan banyak dipakai adalah Simple Additive Weighting (SAW).',
          ],
        ),
        BagianMateri(
          judul: 'Langkah-langkah SAW',
          paragraf: [
            'Pertama, tentukan kriteria dan bobotnya; jumlah bobot sama dengan 1. Setiap kriteria digolongkan sebagai benefit (makin besar makin baik, seperti IPK) atau cost (makin kecil makin baik, seperti penghasilan orang tua untuk beasiswa).',
            'Kedua, normalisasi nilai agar semua kriteria berskala 0–1 dan bisa dijumlahkan. Ketiga, kalikan setiap nilai ternormalisasi dengan bobot kriterianya, lalu jumlahkan per alternatif. Alternatif dengan nilai preferensi V tertinggi menempati peringkat pertama.',
          ],
          rumus: [
            'Benefit: rij = xij / max(xij)',
            'Cost: rij = min(xij) / xij',
            'Vi = Σ wj × rij',
          ],
        ),
        BagianMateri(
          judul: 'Contoh: Seleksi Penerima Beasiswa',
          paragraf: [
            'Tiga pelamar dinilai dengan kriteria IPK (benefit, bobot 0,40), penghasilan orang tua dalam juta rupiah per bulan (cost, bobot 0,35), dan skor prestasi 0–100 (benefit, bobot 0,25). Data pelamar tercantum di tabel.',
            'Perhatikan bahwa pelamar dengan IPK tertinggi belum tentu menang. Penghasilan orang tua yang lebih tinggi menurunkan nilai pelamar B, sedangkan pelamar C unggul pada dua kriteria lainnya.',
          ],
          tabel: TabelMateri(
            kolom: ['Pelamar', 'IPK', 'Penghasilan (juta)', 'Prestasi'],
            baris: [
              ['A', '3,60', '4', '70'],
              ['B', '3,80', '6', '60'],
              ['C', '3,40', '3', '90'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Hitung nilai preferensi V setiap pelamar dengan SAW dan tentukan peringkatnya.',
            pembahasan:
                'Maks IPK = 3,80; min penghasilan = 3; maks prestasi = 90.\n'
                'A: r = 3,60/3,80 = 0,947; 3/4 = 0,750; 70/90 = 0,778 → V = 0,4(0,947) + 0,35(0,750) + 0,25(0,778) = 0,3788 + 0,2625 + 0,1945 = 0,8358 ≈ 0,836.\n'
                'B: r = 1,000; 3/6 = 0,500; 60/90 = 0,667 → V = 0,400 + 0,175 + 0,167 = 0,742.\n'
                'C: r = 3,40/3,80 = 0,895; 3/3 = 1,000; 90/90 = 1,000 → V = 0,358 + 0,350 + 0,250 = 0,958.\n'
                'Peringkat: C (0,958), A (0,836), B (0,742).',
          ),
        ),
        BagianMateri(
          judul: 'Analisis Sensitivitas dan Keterbatasan',
          paragraf: [
            'Hasil SAW sangat bergantung pada bobot. Analisis sensitivitas mengubah bobot sedikit demi sedikit, misalnya menaikkan bobot IPK dari 0,40 ke 0,50, lalu melihat apakah peringkat berubah. Bila peringkat mudah berubah, keputusan sebaiknya dibahas lagi dengan pemangku kepentingan.',
            'Bobot dapat ditentukan lewat diskusi atau dengan metode perbandingan berpasangan seperti AHP agar lebih konsisten. Keterbatasan SAW adalah asumsi bahwa kriteria saling bebas dan kekurangan pada satu kriteria bisa ditutup kelebihan kriteria lain. Bila ada syarat mutlak, misalnya IPK minimal 3,00, saring alternatif lebih dulu sebelum dihitung.',
          ],
        ),
      ],
      ringkasan: [
        'SPK membantu, bukan menggantikan, pengambil keputusan.',
        'SAW: tentukan bobot, normalisasi benefit dan cost, lalu jumlahkan nilai berbobot.',
        'Kriteria cost dinormalisasi dengan min / nilai, benefit dengan nilai / maks.',
        'Uji sensitivitas bobot dan terapkan syarat mutlak sebelum perhitungan.',
      ],
    ),

    // ---------------- Proyek Sistem Informasi ----------------
    Materi(
      id: 'm-si701',
      judul: 'Analisis Kebutuhan sampai Dokumen Kebutuhan Sistem',
      mataKuliah: 'Proyek Sistem Informasi',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Teknik Menggali Kebutuhan',
          paragraf: [
            'Kebutuhan sistem jarang tersedia dalam bentuk siap pakai; analis harus menggalinya (elisitasi) dari calon pengguna. Teknik yang umum adalah wawancara, observasi cara kerja yang sedang berjalan, kuesioner untuk responden yang banyak, analisis dokumen seperti formulir dan laporan, serta prototipe sederhana untuk memancing tanggapan.',
            'Wawancara efektif bila disiapkan: tentukan tujuan, susun pertanyaan terbuka ("Bagaimana Ibu mencatat peminjaman ruang saat ini?"), lalu lanjutkan dengan pertanyaan rinci. Catat jawaban dengan kata-kata narasumber dan konfirmasi ulang ringkasannya di akhir sesi. Wawancarai lebih dari satu peran, karena admin dan mahasiswa melihat masalah yang berbeda.',
          ],
        ),
        BagianMateri(
          judul: 'Kebutuhan Fungsional dan Nonfungsional',
          paragraf: [
            'Kebutuhan fungsional menyatakan apa yang dilakukan sistem, misalnya "Sistem dapat mencetak bukti peminjaman ruang". Kebutuhan nonfungsional menyatakan seberapa baik sistem melakukannya, seperti kinerja, keamanan, keandalan, dan kemudahan penggunaan. Kebutuhan nonfungsional sering terlupakan, padahal menentukan apakah sistem layak dipakai.',
            'Setiap kebutuhan diberi kode unik, misalnya KF-01 untuk fungsional dan KNF-01 untuk nonfungsional, agar mudah dirujuk di rancangan, kode, dan kasus uji.',
          ],
          tabel: TabelMateri(
            kolom: ['Kode', 'Jenis', 'Pernyataan kebutuhan'],
            baris: [
              [
                'KF-01',
                'Fungsional',
                'Mahasiswa dapat mengajukan peminjaman ruang',
              ],
              [
                'KF-02',
                'Fungsional',
                'Admin dapat menyetujui atau menolak pengajuan',
              ],
              [
                'KNF-01',
                'Kinerja',
                'Daftar ruang tampil dalam 2 detik untuk 100 pengguna serentak',
              ],
              [
                'KNF-02',
                'Keamanan',
                'Hanya admin yang dapat mengubah status pengajuan',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menulis Kebutuhan yang Bisa Diuji',
          paragraf: [
            'Kebutuhan yang baik itu tunggal (satu hal per pernyataan), jelas, layak, dan bisa diuji. Kata-kata seperti "cepat", "mudah", dan "user friendly" tidak bisa diuji sampai diberi ukuran. Ubah "sistem harus cepat" menjadi "halaman daftar ruang tampil dalam 2 detik pada koneksi 4G".',
            'Prioritaskan kebutuhan dengan teknik MoSCoW: Must have (wajib ada di rilis pertama), Should have (penting tetapi bisa ditunda), Could have (bagus bila ada waktu), dan Won\u2019t have this time (disepakati tidak dikerjakan sekarang). Prioritas ini mencegah lingkup proyek membengkak.',
          ],
          contoh: ContohSoal(
            soal: 'Perbaiki kebutuhan berikut agar bisa diuji: "Sistem harus aman dan mudah dipakai mahasiswa baru."',
            pembahasan:
                'Pecah menjadi dua kebutuhan karena berisi dua hal.\n'
                'KNF-03 (keamanan): kata sandi disimpan dalam bentuk hash dan akun terkunci 15 menit setelah 5 kali gagal masuk.\n'
                'KNF-04 (kemudahan): 8 dari 10 mahasiswa baru dapat mengajukan peminjaman ruang tanpa bantuan dalam 3 menit pada uji kegunaan.',
          ),
        ),
        BagianMateri(
          judul: 'Dokumen Kebutuhan dan Keterlacakan',
          paragraf: [
            'Dokumen kebutuhan (Software Requirements Specification) biasanya berisi pendahuluan (tujuan, lingkup, istilah), gambaran umum sistem dan penggunanya, daftar kebutuhan fungsional dan nonfungsional, model pendukung seperti use case atau diagram alur, serta asumsi dan batasan. Dokumen disetujui bersama oleh tim dan pemilik proyek sebelum perancangan dimulai.',
            'Matriks keterlacakan menghubungkan setiap kebutuhan dengan sumbernya (misalnya hasil wawancara admin), rancangan, dan kasus ujinya. Dengan matriks ini, tim bisa memastikan tidak ada kebutuhan yang terlewat dan dapat menilai dampak bila sebuah kebutuhan berubah di tengah proyek.',
          ],
        ),
      ],
      ringkasan: [
        'Elisitasi memakai wawancara, observasi, kuesioner, analisis dokumen, dan prototipe.',
        'Kebutuhan fungsional menyatakan apa; nonfungsional menyatakan seberapa baik.',
        'Tulis kebutuhan tunggal, jelas, dan terukur agar bisa diuji.',
        'Prioritaskan dengan MoSCoW dan lacak kebutuhan sampai ke kasus uji.',
      ],
    ),

    // ---------------- Topik Khusus Sistem Informasi ----------------
    Materi(
      id: 'm-si702',
      judul: 'Technology Acceptance Model (TAM) dan Pengembangannya',
      mataKuliah: 'Topik Khusus Sistem Informasi',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Konstruk dalam TAM',
          paragraf: [
            'Technology Acceptance Model (TAM) diperkenalkan pada akhir 1980-an untuk menjelaskan mengapa pengguna menerima atau menolak sistem informasi baru. Model ini menyatakan bahwa niat memakai sistem terutama dipengaruhi dua keyakinan: persepsi kegunaan (perceived usefulness), yaitu sejauh mana sistem diyakini membantu pekerjaan, dan persepsi kemudahan (perceived ease of use), yaitu sejauh mana sistem diyakini mudah dipakai.',
            'Persepsi kemudahan juga memengaruhi persepsi kegunaan: sistem yang sulit dipakai cenderung dianggap kurang berguna. Kedua persepsi membentuk sikap dan niat perilaku (behavioral intention), yang kemudian mendorong penggunaan nyata (actual use).',
          ],
        ),
        BagianMateri(
          judul: 'Hipotesis dan Kuesioner',
          paragraf: [
            'Penelitian TAM biasanya kuantitatif. Hipotesis disusun dari hubungan antarkonstruk, misalnya H1: persepsi kegunaan berpengaruh positif terhadap niat memakai aplikasi pinjam ruang kampus. Setiap konstruk diukur dengan beberapa indikator berupa pernyataan dalam skala Likert 1–5 (sangat tidak setuju sampai sangat setuju).',
            'Pernyataan harus spesifik pada sistem yang diteliti dan tidak menggiring jawaban. Uji coba kuesioner kepada beberapa responden sebelum disebar luas untuk memastikan kalimatnya dipahami.',
          ],
          tabel: TabelMateri(
            kolom: ['Konstruk', 'Kode', 'Contoh indikator'],
            baris: [
              [
                'Persepsi kegunaan',
                'PU1',
                'Aplikasi ini mempercepat saya meminjam ruang',
              ],
              [
                'Persepsi kemudahan',
                'PEOU1',
                'Saya mudah mempelajari cara memakai aplikasi ini',
              ],
              [
                'Niat memakai',
                'BI1',
                'Saya berniat memakai aplikasi ini setiap meminjam ruang',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Mengolah Data Kuesioner',
          paragraf: [
            'Sebelum menguji hipotesis, instrumen diuji validitas dan reliabilitasnya. Reliabilitas sering diukur dengan Cronbach\u2019s alpha; nilai 0,70 ke atas umumnya dianggap memadai. Hubungan antarkonstruk kemudian diuji dengan regresi atau model persamaan struktural (SEM), misalnya SEM-PLS yang cocok untuk sampel berukuran sedang.',
            'Langkah awal yang sederhana adalah menghitung skor rata-rata setiap konstruk. Skor rata-rata membantu membaca kondisi responden, tetapi belum membuktikan pengaruh antarkonstruk; pembuktian tetap memerlukan uji statistik.',
          ],
          contoh: ContohSoal(
            soal: 'Rata-rata skor tiga indikator persepsi kegunaan adalah 4,2; 4,0; dan 3,8. Hitung skor konstruk dan tafsirkan bila 3,41–4,20 dikategorikan "baik".',
            pembahasan:
                'Skor konstruk = (4,2 + 4,0 + 3,8) / 3 = 12,0 / 3 = 4,0.\n'
                '4,0 berada di rentang 3,41–4,20, jadi persepsi kegunaan tergolong baik.\n'
                'Indikator 3,8 paling rendah dan dapat ditelusuri sebagai bahan perbaikan aplikasi.',
          ),
        ),
        BagianMateri(
          judul: 'Pengembangan TAM dan UTAUT',
          paragraf: [
            'TAM telah dikembangkan menjadi beberapa model. Pengembangan berikutnya menambahkan faktor sosial dan kognitif, seperti norma subjektif dan relevansi pekerjaan, yang memengaruhi persepsi kegunaan. Model UTAUT menyatukan beberapa teori penerimaan teknologi ke dalam empat penentu: ekspektasi kinerja, ekspektasi usaha, pengaruh sosial, dan kondisi pendukung.',
            'Pemilihan model disesuaikan dengan konteks. Untuk aplikasi wajib di kampus, pengaruh sosial dan kondisi pendukung (misalnya ketersediaan internet dan pelatihan) sering lebih menentukan daripada sekadar persepsi kegunaan, karena mahasiswa tidak punya pilihan untuk tidak memakai sistem.',
          ],
        ),
      ],
      ringkasan: [
        'TAM: persepsi kegunaan dan kemudahan memengaruhi niat dan penggunaan nyata.',
        'Hipotesis diturunkan dari hubungan antarkonstruk dan diukur dengan skala Likert.',
        'Uji validitas dan reliabilitas sebelum menguji hubungan dengan regresi atau SEM.',
        'UTAUT menambahkan pengaruh sosial dan kondisi pendukung.',
      ],
    ),

    // ---------------- Seminar Sistem Informasi ----------------
    Materi(
      id: 'm-si801',
      judul: 'Menyiapkan Sidang Proposal Sistem Informasi',
      mataKuliah: 'Seminar Sistem Informasi',
      prodi: KurikulumData.si,
      format: 'PPT',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Isi Proposal Sistem Informasi',
          paragraf: [
            'Proposal di prodi Sistem Informasi umumnya berbentuk salah satu dari dua jenis. Jenis pertama adalah pengembangan sistem untuk organisasi nyata, misalnya sistem inventaris laboratorium; proposalnya menekankan masalah proses bisnis, metode pengembangan (waterfall, prototyping, atau agile), dan rancangan awal. Jenis kedua adalah penelitian kuantitatif, misalnya pengaruh kualitas sistem terhadap kepuasan pengguna, yang menekankan model penelitian, hipotesis, dan teknik sampling.',
            'Apa pun jenisnya, bagian inti proposal sama: latar belakang yang didukung data, rumusan masalah, tujuan, batasan, manfaat, tinjauan pustaka, dan metodologi beserta jadwal. Penguji menilai apakah masalahnya nyata, metodenya tepat, dan rencananya realistis untuk satu semester.',
          ],
        ),
        BagianMateri(
          judul: 'Struktur Presentasi 10 Menit',
          paragraf: [
            'Sidang proposal biasanya memberi waktu sekitar 10 menit presentasi lalu tanya jawab. Waktu yang singkat menuntut slide yang padat: tunjukkan bukti masalah (angka keluhan, waktu proses yang lama), bukan uraian teori panjang. Gambar alur proses saat ini dan rencana perbaikannya sering lebih meyakinkan daripada paragraf.',
            'Latih presentasi dengan pengatur waktu minimal tiga kali. Bila melebihi waktu, potong detail tinjauan pustaka lebih dulu; jangan memotong metode dan jadwal.',
          ],
          tabel: TabelMateri(
            kolom: ['Bagian', 'Isi', 'Waktu'],
            baris: [
              ['Pembuka', 'Judul dan identitas', '0,5 menit'],
              [
                'Masalah',
                'Latar belakang dengan data dan rumusan masalah',
                '2,5 menit',
              ],
              ['Tujuan', 'Tujuan, batasan, manfaat', '1 menit'],
              [
                'Landasan',
                'Teori dan penelitian terkait yang dipakai',
                '1,5 menit',
              ],
              ['Metode', 'Metode, rancangan awal, jadwal', '3,5 menit'],
              ['Penutup', 'Ringkasan dan harapan masukan', '1 menit'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menghadapi Pertanyaan Penguji',
          paragraf: [
            'Pertanyaan penguji umumnya berkisar pada lima hal: keaslian (apa bedanya dengan penelitian sebelumnya), kelayakan (apakah data dan akses ke organisasi sudah pasti), ketepatan metode (mengapa memilih metode itu), batasan (mengapa fitur atau variabel tertentu tidak dimasukkan), dan dampak (apa manfaat nyata bagi organisasi).',
            'Dengarkan pertanyaan sampai selesai, ulangi intinya dengan singkat, lalu jawab langsung dalam dua sampai tiga kalimat dengan merujuk data atau sumber. Bila pertanyaan berupa saran, ucapkan terima kasih dan catat; tidak perlu membela diri. Hindari jawaban panjang yang melebar ke hal yang tidak ditanyakan.',
          ],
        ),
        BagianMateri(
          judul: 'Mengelola Revisi Setelah Sidang',
          paragraf: [
            'Segera setelah sidang, susun catatan masukan sebelum lupa, lalu rapikan menjadi matriks revisi. Matriks ini memudahkan dosen pembimbing dan penguji memeriksa bahwa semua masukan sudah ditangani, sekaligus mencatat bila ada masukan yang tidak dapat dikerjakan beserta alasannya.',
            'Kerjakan revisi yang mengubah metode lebih dulu karena berdampak ke bagian lain, baru revisi penulisan. Konsultasikan matriks revisi kepada pembimbing sebelum diserahkan kepada penguji.',
          ],
          tabel: TabelMateri(
            kolom: ['Penguji', 'Masukan', 'Tanggapan', 'Halaman'],
            baris: [
              [
                'Penguji 1',
                'Tambahkan data waktu proses peminjaman',
                'Ditambahkan tabel waktu proses 3 bulan',
                '3',
              ],
              [
                'Penguji 2',
                'Jelaskan alasan memakai prototyping',
                'Ditambahkan alasan di subbab metode',
                '24',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Proposal SI berupa pengembangan sistem atau penelitian kuantitatif dengan inti yang sama.',
        'Presentasi 10 menit menonjolkan bukti masalah dan metode, bukan teori panjang.',
        'Jawab pertanyaan penguji secara langsung, singkat, dan berbasis data.',
        'Kelola masukan dengan matriks revisi dan dahulukan revisi metode.',
      ],
    ),
  ];
}
