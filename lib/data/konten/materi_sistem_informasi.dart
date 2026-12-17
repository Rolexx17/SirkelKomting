import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Sistem Informasi yang punya sirkel (6-E4).
class MateriSistemInformasi {
  MateriSistemInformasi._();

  static const daftar = <Materi>[
    // ---------------- Pengantar Sistem Informasi ----------------
    Materi(
      id: 'm-si102',
      judul: 'Komponen dan Jenis Sistem Informasi',
      mataKuliah: 'Pengantar Sistem Informasi',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Data, Informasi, dan Sistem',
          paragraf: [
            'Data adalah fakta mentah yang belum diolah, misalnya "Nasi goreng, 15.000, 12.10". Informasi adalah data yang sudah diolah sehingga bermakna bagi penerimanya, misalnya "Penjualan nasi goreng hari ini 48 porsi, naik 20% dari kemarin". Informasi inilah yang dipakai untuk mengambil keputusan.',
            'Sistem adalah kumpulan komponen yang saling berhubungan dan bekerja sama mencapai tujuan tertentu. Sistem informasi (SI) adalah sistem yang mengumpulkan, mengolah, menyimpan, dan menyebarkan informasi untuk mendukung kegiatan operasional dan pengambilan keputusan organisasi.',
            'Informasi yang berkualitas memiliki tiga ciri utama: akurat (bebas dari kesalahan), tepat waktu (tersedia saat dibutuhkan), dan relevan (sesuai kebutuhan pemakainya). Laporan yang benar tetapi terlambat seminggu sudah kehilangan sebagian besar nilainya. Ciri lain yang sering disebut adalah lengkap dan mudah dipahami.',
          ],
        ),
        BagianMateri(
          judul: 'Komponen Sistem Informasi',
          paragraf: [
            'Sistem informasi bukan hanya komputer. Lima komponen utamanya harus hadir dan selaras agar sistem berjalan. Banyak proyek SI gagal bukan karena teknologinya, melainkan karena prosedur tidak jelas atau pengguna tidak dilatih.',
            'Sebagian buku menambahkan jaringan komunikasi sebagai komponen keenam, karena hampir semua sistem modern menghubungkan banyak perangkat dan lokasi.',
            'Kelima komponen saling bergantung. Aplikasi kasir yang canggih tidak berguna bila kasir tidak tahu prosedur menutup kas, dan data menu yang tidak diperbarui membuat struk mencetak harga yang salah. Saat menganalisis sebuah SI, periksa setiap komponen satu per satu untuk menemukan sumber masalahnya.',
          ],
          tabel: TabelMateri(
            kolom: ['Komponen', 'Contoh pada sistem kasir kantin'],
            baris: [
              ['Perangkat keras', 'Tablet kasir, printer struk, pemindai QR'],
              ['Perangkat lunak', 'Aplikasi kasir dan sistem operasi tablet'],
              ['Data', 'Daftar menu, harga, dan transaksi'],
              ['Prosedur', 'Langkah buka kasir, pembayaran, dan tutup kas'],
              ['Manusia', 'Kasir, pemilik kantin, dan pembeli'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Siklus Pengolahan Data',
          paragraf: [
            'Setiap SI menjalankan siklus yang sama. Input adalah pengumpulan data, misalnya kasir memilih menu yang dibeli. Proses adalah pengolahan data, misalnya menghitung total dan kembalian. Output adalah hasil yang diberikan kepada pengguna, misalnya struk dan laporan harian. Penyimpanan menjaga data agar bisa dipakai kembali.',
            'Umpan balik (feedback) adalah output yang dipakai untuk memperbaiki input atau proses. Contohnya laporan stok menipis membuat pemilik kantin memesan bahan lebih awal, atau laporan menu yang jarang laku membuat harga dan porsinya ditinjau ulang.',
            'Pada sistem yang baik, kendali juga disisipkan di setiap tahap, misalnya validasi input agar harga tidak bernilai negatif dan pencadangan rutin agar data tidak hilang. Kendali mencegah kesalahan kecil di tahap input berlipat ganda menjadi laporan yang menyesatkan.',
          ],
          contoh: ContohSoal(
            soal: 'Klasifikasikan kegiatan berikut ke dalam siklus pengolahan data: (1) pembeli memindai QRIS, (2) sistem menjumlahkan transaksi per jam, (3) grafik penjualan tampil di dasbor pemilik, (4) data transaksi dicadangkan ke cloud setiap malam.',
            pembahasan:
                '(1) Input: data pembayaran masuk ke sistem.\n'
                '(2) Proses: data transaksi diolah menjadi total per jam.\n'
                '(3) Output: informasi disajikan kepada pemilik.\n'
                '(4) Penyimpanan: data disimpan agar aman dan bisa dipakai lagi.',
          ),
        ),
        BagianMateri(
          judul: 'Jenis-jenis Sistem Informasi',
          paragraf: [
            'Jenis SI biasanya dibedakan menurut tingkat manajemen yang dilayaninya. Makin tinggi tingkatannya, makin ringkas dan makin berorientasi masa depan informasi yang dibutuhkan.',
            'Satu organisasi umumnya memakai beberapa jenis SI sekaligus, dan data dari TPS menjadi bahan baku bagi sistem di atasnya.',
            'TPS mencatat transaksi harian secara rinci dan akurat; kegagalannya langsung menghentikan operasional, seperti kasir yang tidak bisa menerima pembayaran. MIS merangkum data TPS menjadi laporan rutin untuk pengendalian. DSS membantu keputusan semiterstruktur dengan model dan simulasi, misalnya "bagaimana jika harga dinaikkan 10%?". EIS menyajikan indikator kunci secara ringkas dan visual bagi pimpinan, dengan kemampuan menelusuri detail bila diperlukan.',
          ],
          tabel: TabelMateri(
            kolom: ['Jenis', 'Pengguna', 'Contoh'],
            baris: [
              [
                'TPS (Transaction Processing System)',
                'Staf operasional',
                'Sistem kasir, KRS daring',
              ],
              [
                'MIS (Management Information System)',
                'Manajer menengah',
                'Laporan penjualan bulanan',
              ],
              [
                'DSS (Decision Support System)',
                'Manajer, analis',
                'Simulasi harga dan stok',
              ],
              [
                'EIS (Executive Information System)',
                'Pimpinan puncak',
                'Dasbor kinerja seluruh cabang',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Data adalah fakta mentah; informasi adalah data yang sudah bermakna.',
        'Informasi berkualitas bersifat akurat, tepat waktu, dan relevan.',
        'Lima komponen SI: perangkat keras, perangkat lunak, data, prosedur, dan manusia.',
        'Siklus pengolahan: input, proses, output, penyimpanan, dan umpan balik.',
        'TPS, MIS, DSS, dan EIS melayani tingkat manajemen yang berbeda.',
      ],
    ),

    // ---------------- Sistem Informasi Manajemen ----------------
    Materi(
      id: 'm-si204',
      judul: 'SIM untuk Pengambilan Keputusan',
      mataKuliah: 'Sistem Informasi Manajemen',
      prodi: KurikulumData.si,
      format: 'PPT',
      halaman: 15,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Tingkatan Manajemen dan Jenis Keputusan',
          paragraf: [
            'Sistem Informasi Manajemen (SIM) menyediakan informasi rutin bagi manajer untuk merencanakan, mengendalikan, dan mengevaluasi kegiatan organisasi. Kebutuhan informasinya berbeda pada setiap tingkatan manajemen.',
            'Manajemen operasional, seperti kepala gudang, membuat keputusan terstruktur yang berulang dengan aturan jelas, misalnya kapan memesan ulang barang. Manajemen taktis, seperti manajer cabang, membuat keputusan semiterstruktur, misalnya mengatur jadwal promosi bulanan. Manajemen strategis, seperti direktur, membuat keputusan tidak terstruktur yang jarang terjadi dan berdampak panjang, misalnya membuka cabang di kota baru.',
            'Makin tinggi tingkatannya, informasi yang dibutuhkan makin ringkas, makin banyak berasal dari luar organisasi, dan makin berorientasi ke masa depan. Karena itu, laporan untuk direktur sebaiknya berupa ringkasan dan tren, bukan daftar transaksi.',
          ],
        ),
        BagianMateri(
          judul: 'Jenis Laporan SIM',
          paragraf: [
            'SIM menyajikan informasi terutama dalam bentuk laporan. Laporan periodik dibuat berkala, misalnya laporan penjualan mingguan. Laporan ikhtisar merangkum data dari banyak transaksi menjadi angka total atau rata-rata.',
            'Laporan eksepsi hanya menampilkan hal yang menyimpang dari batas normal, misalnya produk yang stoknya di bawah batas minimum. Laporan ini menghemat waktu manajer karena tidak perlu membaca ratusan baris normal. Laporan sesuai permintaan (on demand) dibuat saat dibutuhkan, misalnya ketika direktur menanyakan penjualan satu produk di satu cabang.',
            'Laporan yang baik dirancang dari kebutuhan pemakainya. Sebelum membuat laporan, tanyakan keputusan apa yang akan diambil dengan laporan itu, seberapa sering laporan dibutuhkan, dan seberapa rinci isinya. Laporan yang terlalu banyak justru membuat informasi penting tenggelam.',
          ],
          contoh: ContohSoal(
            soal: 'Batas stok minimum 20 unit. Stok akhir: Buku tulis 150, Pulpen 12, Map 45, Spidol 8. Susun laporan eksepsinya.',
            pembahasan:
                'Laporan eksepsi hanya memuat barang dengan stok < 20.\n'
                'Isi laporan: Pulpen (12 unit) dan Spidol (8 unit), disertai saran jumlah pemesanan ulang.\n'
                'Buku tulis dan Map tidak dicantumkan karena masih normal.',
          ),
        ),
        BagianMateri(
          judul: 'Tahapan Pengambilan Keputusan',
          paragraf: [
            'Herbert Simon membagi pengambilan keputusan menjadi tahap intelijen (mengenali masalah atau peluang dari data), desain (menyusun beberapa alternatif solusi), dan pilihan (memilih alternatif terbaik berdasarkan kriteria). Banyak buku menambahkan tahap implementasi, yaitu menjalankan keputusan dan memantau hasilnya.',
            'SIM paling banyak membantu tahap intelijen, karena laporan rutinnya menunjukkan gejala masalah seperti penjualan yang menurun. Untuk tahap desain dan pilihan yang lebih rumit, manajer memerlukan alat analisis tambahan seperti Sistem Pendukung Keputusan.',
            'Kualitas keputusan bergantung pada kualitas informasi di setiap tahap. Data yang terlambat membuat masalah terlambat dikenali, sedangkan alternatif yang sedikit membuat pilihan terbaik mungkin tidak pernah dipertimbangkan. Setelah implementasi, hasilnya dibandingkan dengan target; bila belum tercapai, siklus dimulai lagi dari tahap intelijen.',
          ],
          tabel: TabelMateri(
            kolom: ['Tahap', 'Contoh: penjualan kantin turun'],
            baris: [
              ['Intelijen', 'Laporan menunjukkan penjualan siang turun 25%'],
              [
                'Desain',
                'Alternatif: menu baru, promo paket, atau pemesanan daring',
              ],
              ['Pilihan', 'Promo paket dipilih karena biayanya paling rendah'],
              [
                'Implementasi',
                'Promo dijalankan dan dipantau lewat laporan mingguan',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'SIM menyediakan informasi rutin untuk perencanaan dan pengendalian.',
        'Keputusan terstruktur di tingkat operasional, tidak terstruktur di tingkat strategis.',
        'Jenis laporan: periodik, ikhtisar, eksepsi, dan sesuai permintaan.',
        'Tahapan keputusan Simon: intelijen, desain, pilihan, lalu implementasi.',
      ],
    ),

    // ---------------- Analisis dan Perancangan Sistem ----------------
    Materi(
      id: 'm-si301',
      judul: 'Data Flow Diagram dari Konteks ke Level 1',
      mataKuliah: 'Analisis dan Perancangan Sistem',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Fungsi dan Notasi DFD',
          paragraf: [
            'Data Flow Diagram (DFD) menggambarkan aliran data di dalam sistem: dari mana data datang, proses apa yang mengubahnya, di mana data disimpan, dan ke mana hasilnya pergi. DFD tidak menunjukkan urutan waktu, percabangan, atau perulangan; hal-hal itu digambarkan dengan flowchart atau diagram aktivitas.',
            'Ada dua gaya notasi yang umum, Yourdon/DeMarco dan Gane-Sarson. Keduanya memiliki empat elemen yang sama, hanya bentuk gambarnya yang berbeda. Pilih salah satu dan gunakan secara konsisten dalam satu dokumen.',
            'DFD dibuat bertingkat dari gambaran umum ke rinci. Tingkat atas memudahkan pemangku kepentingan memahami batas sistem, sedangkan tingkat bawah menjadi acuan bagi pemrogram. Entitas dan penyimpanan data diberi nama kata benda, sedangkan proses diberi nama kata kerja diikuti objek, misalnya "Catat Pembayaran".',
          ],
          tabel: TabelMateri(
            kolom: ['Elemen', 'Yourdon/DeMarco', 'Gane-Sarson', 'Fungsi'],
            baris: [
              [
                'Entitas eksternal',
                'Persegi',
                'Persegi',
                'Sumber/tujuan data di luar sistem',
              ],
              [
                'Proses',
                'Lingkaran',
                'Persegi sudut tumpul',
                'Mengubah data masukan menjadi keluaran',
              ],
              [
                'Penyimpanan data',
                'Dua garis sejajar',
                'Persegi terbuka',
                'Tempat data disimpan',
              ],
              [
                'Aliran data',
                'Panah berlabel',
                'Panah berlabel',
                'Perpindahan data',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Diagram Konteks',
          paragraf: [
            'Diagram konteks adalah DFD tingkat paling atas. Seluruh sistem digambarkan sebagai satu proses bernomor 0, dikelilingi entitas eksternal yang berinteraksi dengannya. Diagram ini tidak memuat penyimpanan data, karena penyimpanan berada di dalam sistem.',
            'Pada sistem pemesanan makanan kampus, entitas eksternalnya adalah Pembeli, Penjual, dan Layanan Pembayaran. Pembeli mengirim data pesanan dan menerima status pesanan; Penjual menerima daftar pesanan dan mengirim konfirmasi siap; Layanan Pembayaran menerima tagihan dan mengirim bukti bayar.',
            'Label aliran data berupa kata benda (data pesanan, bukti bayar), bukan kata kerja, karena yang mengalir adalah data. Diagram konteks juga menjadi alat komunikasi awal dengan klien untuk menyepakati batas sistem: apa yang termasuk sistem dan apa yang berada di luar.',
          ],
        ),
        BagianMateri(
          judul: 'DFD Level 0 dan Level 1',
          paragraf: [
            'DFD level 0 memecah proses 0 menjadi proses-proses utama, misalnya 1.0 Kelola Pesanan, 2.0 Kelola Pembayaran, dan 3.0 Buat Laporan. Pada level ini penyimpanan data mulai muncul, misalnya D1 Pesanan dan D2 Pembayaran. Nama proses diawali kata kerja.',
            'Proses yang masih kompleks dipecah lagi menjadi DFD level 1. Proses 1.0 dapat dipecah menjadi 1.1 Terima Pesanan, 1.2 Cek Ketersediaan Menu, dan 1.3 Kirim Pesanan ke Penjual. Penomoran menunjukkan proses induknya.',
            'Aturan penting dalam pemecahan adalah balancing: aliran data yang masuk dan keluar pada diagram anak harus sama dengan aliran data pada proses induknya. Entitas eksternal pada diagram anak tidak boleh bertambah. Pemecahan dihentikan bila setiap proses sudah cukup sederhana untuk dijelaskan dengan satu spesifikasi proses.',
          ],
        ),
        BagianMateri(
          judul: 'Aturan dan Kesalahan Umum',
          paragraf: [
            'Setiap aliran data harus melewati proses. Data tidak boleh mengalir langsung dari entitas eksternal ke penyimpanan data, dari penyimpanan ke penyimpanan, atau dari entitas ke entitas, karena perpindahan itu memerlukan proses yang mengubah atau memindahkan data.',
            'Tiga kesalahan klasik pada proses perlu diwaspadai. Pemeriksaan sederhana: periksa setiap proses satu per satu dan pastikan keluarannya memang bisa dihasilkan dari masukannya.',
            'Kesalahan lain yang sering muncul adalah aliran data tanpa label, proses yang diberi nama kata benda, dan nomor proses yang tidak konsisten antarlevel. Sebelum diserahkan, tinjau diagram bersama rekan; pemeriksa kedua sering menemukan aliran yang hilang atau entitas yang tertukar.',
          ],
          tabel: TabelMateri(
            kolom: ['Kesalahan', 'Ciri', 'Perbaikan'],
            baris: [
              [
                'Black hole',
                'Proses hanya punya aliran masuk',
                'Tambahkan keluaran yang dihasilkan',
              ],
              [
                'Miracle',
                'Proses hanya punya aliran keluar',
                'Tambahkan masukan yang diperlukan',
              ],
              [
                'Gray hole',
                'Masukan tidak cukup untuk keluaran',
                'Lengkapi aliran masukan',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'DFD menggambarkan aliran data, bukan urutan waktu atau logika percabangan.',
        'Empat elemen: entitas eksternal, proses, penyimpanan data, dan aliran data.',
        'Diagram konteks berisi satu proses 0 tanpa penyimpanan data.',
        'Pemecahan ke level berikutnya wajib balancing dengan proses induk.',
        'Hindari black hole, miracle, dan gray hole.',
      ],
    ),

    // ---------------- Manajemen Proses Bisnis ----------------
    Materi(
      id: 'm-si305',
      judul: 'Pemodelan Proses Bisnis dengan BPMN',
      mataKuliah: 'Manajemen Proses Bisnis',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Proses Bisnis dan Siklus BPM',
          paragraf: [
            'Proses bisnis adalah rangkaian aktivitas yang mengubah masukan menjadi keluaran bernilai bagi pelanggan, misalnya proses dari pesanan masuk sampai barang diterima pembeli. Proses biasanya melintasi beberapa bagian organisasi, sehingga sering tidak ada satu orang pun yang memahami alurnya secara utuh.',
            'Business Process Management (BPM) mengelola proses secara berkelanjutan melalui siklus identifikasi, penemuan (memodelkan proses saat ini atau as-is), analisis, perancangan ulang (to-be), implementasi, lalu pemantauan. Hasil pemantauan menjadi bahan siklus berikutnya.',
            'Agar semua pihak memahami model yang sama, dibutuhkan notasi standar. Business Process Model and Notation (BPMN) adalah standar yang paling banyak dipakai. Dengan notasi yang sama, satu model dapat dibaca oleh analis bisnis, manajer, maupun pengembang sistem.',
          ],
        ),
        BagianMateri(
          judul: 'Elemen Dasar BPMN',
          paragraf: [
            'BPMN memiliki banyak simbol, tetapi sebagian besar model cukup memakai elemen pada tabel berikut. Event digambar sebagai lingkaran, aktivitas sebagai persegi sudut tumpul, dan gateway sebagai belah ketupat.',
            'Pool mewakili satu pihak, misalnya Pembeli atau Toko, dan dapat dibagi menjadi lane untuk setiap peran di dalamnya. Sequence flow (garis penuh) hanya menghubungkan elemen di dalam satu pool, sedangkan komunikasi antar-pool memakai message flow (garis putus-putus).',
            'Inclusive gateway (OR), bertanda lingkaran, mengizinkan satu atau lebih jalur dijalankan sesuai kondisi. Beri label gateway berupa pertanyaan dan label setiap jalur keluarnya berupa jawaban, misalnya "Stok tersedia?" dengan jalur "Ya" dan "Tidak". Nama task ditulis dengan kata kerja dan objek, seperti "Periksa stok".',
          ],
          tabel: TabelMateri(
            kolom: ['Elemen', 'Simbol', 'Arti'],
            baris: [
              ['Start event', 'Lingkaran tipis', 'Awal proses'],
              ['End event', 'Lingkaran tebal', 'Akhir proses'],
              ['Task', 'Persegi sudut tumpul', 'Satu aktivitas kerja'],
              [
                'Exclusive gateway (XOR)',
                'Belah ketupat bertanda X',
                'Pilih tepat satu jalur',
              ],
              [
                'Parallel gateway (AND)',
                'Belah ketupat bertanda +',
                'Jalankan semua jalur bersamaan',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Membaca Model Pemesanan',
          paragraf: [
            'Contoh model sederhana pada pool Toko dengan lane Admin dan Gudang: start event "Pesanan diterima", task "Periksa stok" oleh Admin, lalu exclusive gateway "Stok tersedia?". Jalur "Tidak" menuju task "Kirim pemberitahuan habis" dan end event. Jalur "Ya" menuju parallel gateway yang membuka dua cabang bersamaan: "Terbitkan faktur" oleh Admin dan "Kemas barang" oleh Gudang.',
            'Kedua cabang digabung kembali dengan parallel gateway penutup, sehingga task "Kirim barang" baru dimulai setelah faktur terbit dan barang selesai dikemas. Setiap gateway yang membuka cabang sebaiknya ditutup dengan gateway sejenis agar alurnya mudah dibaca dan tidak ambigu.',
            'Membaca model dengan cara ini membantu menemukan pertanyaan yang belum terjawab, misalnya siapa yang menangani pesanan bila Admin berhalangan, atau apa yang terjadi bila pembayaran gagal setelah barang dikemas.',
          ],
        ),
        BagianMateri(
          judul: 'Analisis dan Perbaikan Proses',
          paragraf: [
            'Model as-is dianalisis untuk menemukan pemborosan: menunggu, pekerjaan berulang, persetujuan berlapis, atau perpindahan dokumen yang tidak perlu. Ukuran yang sering dipakai adalah cycle time, yaitu total waktu dari awal sampai akhir proses, termasuk waktu tunggu.',
            'Perbaikan to-be dapat berupa menghapus langkah, menjalankan langkah secara paralel, atau mengotomatiskan langkah dengan sistem informasi. Setiap usulan sebaiknya disertai perkiraan dampaknya agar bisa dibandingkan.',
            'Ukuran lain yang berguna adalah biaya per proses dan tingkat kesalahan. Perbaikan yang memangkas waktu tetapi menambah kesalahan, misalnya menghapus langkah pemeriksaan, belum tentu lebih baik. Karena itu, rancangan to-be sebaiknya diuji lebih dulu pada skala kecil sebelum diterapkan di seluruh organisasi.',
          ],
          contoh: ContohSoal(
            soal: 'Proses as-is: periksa stok 10 menit, terbitkan faktur 15 menit, kemas barang 20 menit, kirim 30 menit, semuanya berurutan. Berapa cycle time sebelum dan sesudah faktur dan pengemasan dijalankan paralel?',
            pembahasan:
                'As-is: 10 + 15 + 20 + 30 = 75 menit.\n'
                'To-be: 10 + maks(15, 20) + 30 = 10 + 20 + 30 = 60 menit.\n'
                'Cycle time turun 15 menit (20%) tanpa menambah pegawai.',
          ),
        ),
      ],
      ringkasan: [
        'Proses bisnis mengubah masukan menjadi keluaran bernilai bagi pelanggan.',
        'Siklus BPM: identifikasi, as-is, analisis, to-be, implementasi, pemantauan.',
        'Elemen inti BPMN: event, task, gateway, sequence flow, pool, dan lane.',
        'XOR memilih satu jalur; AND menjalankan semua jalur bersamaan.',
        'Paralelisasi langkah dapat memangkas cycle time.',
      ],
    ),

    // ---------------- Data Warehouse ----------------
    Materi(
      id: 'm-si404',
      judul: 'Skema Bintang pada Data Warehouse',
      mataKuliah: 'Data Warehouse',
      prodi: KurikulumData.si,
      format: 'PDF',
      halaman: 11,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'OLTP dan OLAP',
          paragraf: [
            'Basis data operasional (OLTP) dirancang untuk mencatat transaksi harian dengan cepat dan aman, sehingga tabelnya dinormalisasi. Analisis yang membaca jutaan baris sekaligus akan membebani sistem ini dan memperlambat transaksi.',
            'Data warehouse dibangun khusus untuk analisis (OLAP). Menurut Bill Inmon, data warehouse berorientasi subjek (misalnya penjualan), terintegrasi dari banyak sumber, memiliki dimensi waktu (menyimpan riwayat), dan tidak mudah berubah (data dimuat, bukan diedit).',
            'Dengan memisahkan keduanya, sistem transaksi tetap cepat sementara analis bebas menjalankan query berat. Data warehouse juga menyatukan data yang tersebar di banyak sistem, sehingga satu laporan dapat menggabungkan penjualan toko fisik dan toko daring dengan definisi yang sama. Bagian warehouse yang khusus melayani satu departemen disebut data mart.',
          ],
          tabel: TabelMateri(
            kolom: ['Aspek', 'OLTP', 'OLAP / data warehouse'],
            baris: [
              ['Tujuan', 'Mencatat transaksi', 'Analisis dan laporan'],
              ['Operasi', 'Insert, update kecil', 'Query baca berskala besar'],
              [
                'Desain tabel',
                'Ternormalisasi',
                'Didenormalisasi (skema bintang)',
              ],
              ['Data', 'Terkini', 'Historis'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Tabel Fakta dan Tabel Dimensi',
          paragraf: [
            'Tabel fakta menyimpan ukuran (measure) yang ingin dianalisis, seperti jumlah terjual dan total penjualan, beserta foreign key ke tabel dimensi. Tabel dimensi menyimpan konteks untuk mengelompokkan dan menyaring fakta: kapan (dimensi waktu), apa (produk), di mana (toko), dan siapa (pelanggan).',
            'Langkah pertama perancangan adalah menentukan grain, yaitu arti satu baris tabel fakta. Contohnya "satu baris = satu produk dalam satu transaksi". Grain yang jelas mencegah penjumlahan ganda.',
            'Measure seperti jumlah dan total bersifat aditif, yaitu boleh dijumlahkan di semua dimensi. Saldo stok bersifat semi-aditif karena tidak boleh dijumlahkan sepanjang waktu, dan rasio seperti persentase margin tidak aditif. Tabel dimensi waktu biasanya dibuat lengkap per tanggal dengan kolom hari, minggu, bulan, kuartal, dan tahun agar mudah dikelompokkan.',
          ],
        ),
        BagianMateri(
          judul: 'Merancang Skema Bintang',
          paragraf: [
            'Pada skema bintang, satu tabel fakta berada di tengah dan setiap tabel dimensi terhubung langsung kepadanya, sehingga diagramnya menyerupai bintang. Tabel dimensi sengaja didenormalisasi: kategori produk disimpan langsung di dim_produk, bukan di tabel terpisah. Akibatnya query hanya membutuhkan sedikit join dan berjalan cepat.',
            'Bila dimensi dinormalisasi lagi, misalnya dim_produk dipecah menjadi produk dan kategori, hasilnya disebut skema snowflake. Snowflake menghemat ruang, tetapi query menjadi lebih rumit.',
            'Tabel dimensi memakai surrogate key, yaitu kunci angka buatan warehouse, bukan kode dari sistem sumber. Dengan begitu, perubahan kode di sistem sumber tidak merusak relasi dan riwayat dimensi dapat disimpan. Tabel fakta biasanya jauh lebih panjang daripada tabel dimensi karena setiap transaksi menambah baris baru.',
          ],
          kode: KodeMateri(
            bahasa: 'SQL',
            isi: r'''
-- Total penjualan per kategori per bulan
SELECT w.tahun, w.bulan, p.kategori,
       SUM(f.total_penjualan) AS total
FROM fakta_penjualan f
JOIN dim_waktu  w ON f.id_waktu  = w.id_waktu
JOIN dim_produk p ON f.id_produk = p.id_produk
GROUP BY w.tahun, w.bulan, p.kategori
ORDER BY w.tahun, w.bulan;''',
          ),
        ),
        BagianMateri(
          judul: 'Proses ETL',
          paragraf: [
            'Data warehouse diisi melalui proses ETL. Extract mengambil data dari sumber seperti basis data kasir, berkas spreadsheet, dan aplikasi pemesanan. Transform membersihkan dan menyeragamkan data, misalnya menyamakan format tanggal, menghapus duplikat, dan mengubah kode cabang menjadi nama cabang. Load memuat data bersih ke tabel dimensi dan fakta, biasanya terjadwal setiap malam.',
            'Perubahan data dimensi ditangani dengan Slowly Changing Dimension (SCD). SCD tipe 1 menimpa nilai lama sehingga riwayat hilang. SCD tipe 2 menambah baris baru dengan tanggal berlaku, sehingga penjualan lama tetap tercatat pada kategori lama dan riwayat analisis tidak berubah.',
            'Kualitas data warehouse sangat ditentukan oleh tahap transform. Data yang kotor, misalnya nama produk yang ditulis berbeda-beda, akan menghasilkan laporan yang salah walaupun skemanya sudah benar.',
          ],
        ),
      ],
      ringkasan: [
        'Data warehouse berorientasi subjek, terintegrasi, historis, dan tidak mudah berubah.',
        'Tabel fakta menyimpan measure; tabel dimensi menyimpan konteks analisis.',
        'Tentukan grain lebih dulu agar tidak terjadi penjumlahan ganda.',
        'Skema bintang memakai dimensi terdenormalisasi agar query cepat.',
        'ETL mengisi warehouse; SCD tipe 2 menjaga riwayat perubahan dimensi.',
      ],
    ),
  ];
}
