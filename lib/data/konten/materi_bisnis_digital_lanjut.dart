import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Bisnis Digital semester 5–8 yang punya
/// sirkel (7-E2).
class MateriBisnisDigitalLanjut {
  MateriBisnisDigitalLanjut._();

  static const daftar = <Materi>[
    // ---------------- Startup Digital ----------------
    Materi(
      id: 'm-bd501',
      judul: 'Lean Canvas dan Validasi Asumsi Startup',
      mataKuliah: 'Startup Digital',
      prodi: KurikulumData.bd,
      format: 'PPT',
      halaman: 14,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Pendekatan Lean Startup',
          paragraf: [
            'Startup adalah organisasi sementara yang mencari model bisnis yang bisa diulang dan diperbesar. Karena hampir semua hal masih berupa dugaan, pendekatan lean startup menyarankan siklus bangun–ukur–belajar: bangun produk seminimal mungkin untuk menguji dugaan (Minimum Viable Product, MVP), ukur respons pengguna nyata, lalu putuskan untuk melanjutkan, mengubah arah (pivot), atau berhenti.',
            'MVP tidak harus aplikasi lengkap. Halaman pendaftaran, prototipe yang bisa diklik, atau layanan yang dijalankan manual di belakang layar sering cukup untuk menguji apakah orang benar-benar mau memakai atau membayar. Tujuannya belajar secepat dan semurah mungkin sebelum menghabiskan waktu berbulan-bulan membangun fitur.',
          ],
        ),
        BagianMateri(
          judul: 'Sembilan Blok Lean Canvas',
          paragraf: [
            'Lean canvas adalah ringkasan model bisnis dalam satu halaman yang diadaptasi dari business model canvas untuk startup tahap awal. Kanvas ini menekankan masalah dan solusi, karena kebanyakan startup gagal bukan karena tidak bisa membangun produk, melainkan karena membangun produk yang tidak dibutuhkan.',
            'Isi kanvas dengan kalimat pendek dan spesifik. Blok masalah dan segmen pelanggan diisi lebih dulu, lalu proposisi nilai unik, solusi, dan seterusnya. Kanvas diperbarui setiap kali hasil eksperimen mengubah pemahaman tim.',
          ],
          tabel: TabelMateri(
            kolom: [
              'Blok',
              'Pertanyaan',
              'Contoh aplikasi titip jasa antarmahasiswa',
            ],
            baris: [
              [
                'Masalah',
                'Masalah apa yang paling dirasakan?',
                'Sulit membeli makanan saat jadwal kuliah padat',
              ],
              [
                'Segmen pelanggan',
                'Siapa yang paling merasakannya?',
                'Mahasiswa yang tinggal di asrama kampus',
              ],
              [
                'Proposisi nilai unik',
                'Mengapa memilih kita?',
                'Titip beli oleh sesama mahasiswa, tiba dalam 30 menit',
              ],
              [
                'Solusi',
                'Fitur inti apa?',
                'Pesan, pilih penitip, lacak status',
              ],
              [
                'Saluran',
                'Bagaimana menjangkau pelanggan?',
                'Grup himpunan dan papan pengumuman asrama',
              ],
              [
                'Arus pendapatan',
                'Dari mana uang masuk?',
                'Biaya layanan Rp 3.000 per pesanan',
              ],
              [
                'Struktur biaya',
                'Biaya apa yang utama?',
                'Server, promosi, insentif penitip',
              ],
              [
                'Metrik kunci',
                'Angka apa yang dipantau?',
                'Pesanan per minggu dan pelanggan yang kembali',
              ],
              [
                'Keunggulan tak tertiru',
                'Apa yang sulit disalin?',
                'Jaringan penitip tepercaya di setiap asrama',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menguji Asumsi Paling Berisiko',
          paragraf: [
            'Setiap blok kanvas adalah asumsi. Urutkan asumsi menurut risiko: asumsi yang bila salah membuat bisnis runtuh, dan yang paling sedikit buktinya, diuji lebih dulu. Untuk aplikasi titip jasa, asumsi paling berisiko biasanya "mahasiswa mau membayar biaya layanan", bukan "aplikasi bisa dibangun".',
            'Rancang eksperimen dengan hipotesis yang bisa salah, metrik, dan kriteria lulus yang ditetapkan sebelum eksperimen dimulai, misalnya "minimal 5% pengunjung halaman mendaftar daftar tunggu". Menetapkan kriteria lebih dulu mencegah tim menafsirkan hasil apa pun sebagai keberhasilan.',
          ],
          contoh: ContohSoal(
            soal: 'Halaman pendaftaran dikunjungi 1.200 orang dan 84 di antaranya mendaftar daftar tunggu. Kriteria lulus adalah konversi minimal 5%. Apakah asumsi lolos?',
            pembahasan:
                'Konversi = 84 / 1.200 × 100% = 7%.\n'
                '7% ≥ 5%, jadi asumsi minat awal lolos.\n'
                'Langkah berikutnya menguji kesediaan membayar, misalnya dengan pesanan berbayar pertama.',
          ),
        ),
        BagianMateri(
          judul: 'Unit Economics: CAC dan LTV',
          paragraf: [
            'Setelah ada pelanggan, startup perlu memastikan setiap pelanggan menguntungkan. Customer Acquisition Cost (CAC) adalah biaya rata-rata mendapatkan satu pelanggan baru, yaitu total biaya pemasaran dibagi jumlah pelanggan baru. Lifetime Value (LTV) adalah laba kotor yang diharapkan dari satu pelanggan selama berlangganan.',
            'Untuk layanan berlangganan, umur pelanggan rata-rata dapat diperkirakan sebagai 1 dibagi tingkat churn bulanan. Rasio LTV terhadap CAC sekitar 3 atau lebih sering dipakai sebagai patokan sehat; rasio di bawah 1 berarti startup rugi setiap mendapatkan pelanggan baru.',
          ],
          rumus: [
            'CAC = biaya pemasaran / jumlah pelanggan baru',
            'Umur pelanggan (bulan) ≈ 1 / churn bulanan',
            'LTV = ARPU × margin kotor × umur pelanggan',
          ],
          contoh: ContohSoal(
            soal: 'ARPU Rp 50.000 per bulan, margin kotor 60%, churn bulanan 5%, dan CAC Rp 150.000. Hitung LTV dan rasio LTV/CAC.',
            pembahasan:
                'Umur pelanggan = 1 / 0,05 = 20 bulan.\n'
                'LTV = 50.000 × 0,6 × 20 = Rp 600.000.\n'
                'LTV / CAC = 600.000 / 150.000 = 4, di atas patokan 3.',
          ),
        ),
      ],
      ringkasan: [
        'Lean startup memakai siklus bangun–ukur–belajar dengan MVP.',
        'Lean canvas merangkum model bisnis dalam sembilan blok, dimulai dari masalah dan pelanggan.',
        'Uji asumsi paling berisiko dengan kriteria lulus yang ditetapkan lebih dulu.',
        'Unit economics sehat bila LTV jauh di atas CAC.',
      ],
    ),

    // ---------------- Desain UI/UX ----------------
    Materi(
      id: 'm-bd503',
      judul: 'Dari Wireframe ke Uji Kegunaan',
      mataKuliah: 'Desain UI/UX',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'UX, UI, dan Proses Desain',
          paragraf: [
            'User experience (UX) mencakup seluruh pengalaman pengguna saat memakai produk: apakah tujuannya tercapai, seberapa mudah, dan bagaimana perasaannya. User interface (UI) adalah bagian yang terlihat dan disentuh: tata letak, warna, tipografi, ikon, dan komponen. UI yang indah tidak menolong bila alurnya membingungkan.',
            'Proses desain yang umum mengikuti tahap memahami pengguna (wawancara, observasi), mendefinisikan masalah, mencari ide, membuat prototipe, dan menguji. Tahap-tahap ini berulang: hasil uji sering mengirim tim kembali ke tahap definisi atau ide.',
          ],
        ),
        BagianMateri(
          judul: 'Wireframe dan Hierarki Visual',
          paragraf: [
            'Wireframe adalah kerangka tata letak layar tanpa warna dan gambar asli. Wireframe low-fidelity cukup berupa kotak dan garis di kertas untuk mencoba banyak susunan dengan cepat. Wireframe high-fidelity sudah memakai ukuran, teks, dan komponen yang mendekati aslinya, lalu disambungkan menjadi prototipe yang bisa diklik.',
            'Hierarki visual menuntun mata pengguna ke hal terpenting lebih dulu, memakai ukuran, ketebalan, warna, dan jarak. Setiap layar sebaiknya punya satu aksi utama yang paling menonjol, misalnya tombol "Bayar" di layar checkout, sementara aksi lain tampil lebih tenang.',
            'Untuk tiga layar aplikasi pesan makanan, misalnya daftar menu, detail menu, dan keranjang, gambar dulu alur perpindahannya, baru isi setiap layar. Cara ini memastikan tidak ada layar buntu tanpa jalan kembali atau lanjut.',
          ],
        ),
        BagianMateri(
          judul: 'Heuristik Kegunaan',
          paragraf: [
            'Heuristik kegunaan adalah prinsip umum untuk menilai antarmuka tanpa harus langsung melibatkan pengguna. Sepuluh heuristik yang banyak dipakai mencakup antara lain visibilitas status sistem, kesesuaian dengan dunia nyata, kendali dan kebebasan pengguna, konsistensi, pencegahan kesalahan, dan pesan kesalahan yang membantu.',
            'Evaluasi heuristik dilakukan oleh beberapa penilai secara terpisah, lalu temuan digabungkan dan diberi tingkat keparahan. Cara ini murah dan cepat menemukan masalah yang jelas, tetapi tidak menggantikan uji dengan pengguna nyata.',
          ],
          tabel: TabelMateri(
            kolom: ['Heuristik', 'Contoh pelanggaran', 'Perbaikan'],
            baris: [
              [
                'Visibilitas status',
                'Tombol bayar ditekan tanpa tanda proses',
                'Tampilkan indikator memuat',
              ],
              [
                'Kendali pengguna',
                'Pesanan tidak bisa dibatalkan',
                'Sediakan tombol batal sebelum diproses',
              ],
              [
                'Pencegahan kesalahan',
                'Alamat kosong baru ditolak setelah bayar',
                'Periksa alamat sebelum ke pembayaran',
              ],
              [
                'Konsistensi',
                'Ikon keranjang berbeda di tiap layar',
                'Pakai satu ikon yang sama',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Uji Kegunaan dan Skor SUS',
          paragraf: [
            'Uji kegunaan meminta pengguna nyata menyelesaikan tugas tertentu dengan prototipe sambil berpikir lantang, sementara penguji mengamati tanpa membantu. Lima peserta biasanya sudah menemukan sebagian besar masalah utama. Ukuran yang dicatat antara lain tingkat keberhasilan tugas, waktu penyelesaian, dan jumlah kesalahan.',
            'Setelah uji, kepuasan diukur dengan System Usability Scale (SUS), kuesioner 10 pernyataan berskala 1–5. Butir ganjil bernada positif dan butir genap bernada negatif. Skor akhir 0–100; nilai di atas sekitar 68 biasanya dianggap di atas rata-rata.',
          ],
          rumus: [
            'Butir ganjil: skor − 1;  butir genap: 5 − skor',
            'SUS = jumlah kontribusi × 2,5',
          ],
          contoh: ContohSoal(
            soal: 'Seorang peserta menjawab 10 butir SUS: 4, 2, 5, 1, 4, 2, 5, 2, 4, 1. Hitung skornya.',
            pembahasan:
                'Ganjil (butir 1, 3, 5, 7, 9): (4−1) + (5−1) + (4−1) + (5−1) + (4−1) = 3 + 4 + 3 + 4 + 3 = 17.\n'
                'Genap (butir 2, 4, 6, 8, 10): (5−2) + (5−1) + (5−2) + (5−2) + (5−1) = 3 + 4 + 3 + 3 + 4 = 17.\n'
                'SUS = (17 + 17) × 2,5 = 85, di atas rata-rata.',
          ),
        ),
      ],
      ringkasan: [
        'UX adalah keseluruhan pengalaman; UI adalah bagian yang terlihat dan disentuh.',
        'Wireframe dimulai dari alur antarlayar, lalu isi setiap layar dengan satu aksi utama.',
        'Evaluasi heuristik murah dan cepat, tetapi tetap perlu uji dengan pengguna nyata.',
        'SUS: ganjil skor − 1, genap 5 − skor, jumlahkan lalu kali 2,5.',
      ],
    ),

    // ---------------- Transformasi Digital ----------------
    Materi(
      id: 'm-bd601',
      judul: 'Menilai Kematangan Digital UMKM',
      mataKuliah: 'Transformasi Digital',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Digitisasi, Digitalisasi, dan Transformasi',
          paragraf: [
            'Ketiga istilah ini sering tertukar. Digitisasi mengubah informasi analog menjadi digital, misalnya memotret nota dan menyimpannya sebagai berkas. Digitalisasi memakai teknologi digital untuk menjalankan proses yang sudah ada dengan lebih efisien, misalnya pencatatan penjualan di aplikasi kasir. Transformasi digital mengubah cara bisnis menciptakan nilai, misalnya warung yang mulai menjual paket langganan lewat pesan antar dan memakai data pembelian untuk menentukan menu.',
            'Transformasi digital bukan sekadar membeli aplikasi. Perubahan menyentuh strategi, cara melayani pelanggan, proses kerja, dan kebiasaan orang di dalam usaha. Karena itu langkah pertama adalah mengetahui posisi usaha saat ini.',
          ],
        ),
        BagianMateri(
          judul: 'Dimensi dan Tingkat Kematangan',
          paragraf: [
            'Model kematangan digital menilai usaha pada beberapa dimensi, misalnya strategi, pelanggan, operasi, teknologi, serta sumber daya manusia dan budaya. Setiap dimensi diberi tingkat 1 sampai 5, dari belum digital sampai digital menjadi inti bisnis. Penilaian dilakukan lewat wawancara pemilik, observasi, dan pemeriksaan alat yang dipakai.',
            'Hasil penilaian per dimensi lebih berguna daripada satu angka total, karena menunjukkan dimensi mana yang tertinggal. Usaha bisa saja sudah aktif di media sosial (dimensi pelanggan tinggi) tetapi masih mencatat stok di buku tulis (dimensi operasi rendah).',
          ],
          tabel: TabelMateri(
            kolom: ['Tingkat', 'Sebutan', 'Ciri pada UMKM'],
            baris: [
              ['1', 'Belum digital', 'Semua transaksi dan catatan manual'],
              [
                '2',
                'Mulai',
                'Memakai pesan instan dan media sosial untuk promosi',
              ],
              [
                '3',
                'Terhubung',
                'Aplikasi kasir, pembayaran nontunai, toko daring',
              ],
              [
                '4',
                'Terintegrasi',
                'Stok, penjualan, dan keuangan saling terhubung',
              ],
              [
                '5',
                'Berbasis data',
                'Keputusan menu, harga, dan promosi berdasarkan data',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menghitung Indeks Kematangan',
          paragraf: [
            'Indeks kematangan dihitung sebagai rata-rata berbobot tingkat setiap dimensi. Bobot mencerminkan pentingnya dimensi bagi jenis usaha; untuk usaha makanan, dimensi pelanggan dan operasi biasanya berbobot lebih besar. Jumlah bobot harus 1.',
            'Indeks membantu membandingkan kondisi sebelum dan sesudah program pendampingan. Namun indeks yang naik tidak otomatis berarti usaha lebih untung; tetap pantau ukuran bisnis seperti omzet, margin, dan pelanggan yang kembali.',
          ],
          rumus: ['Indeks = Σ (tingkat dimensi × bobot dimensi)'],
          contoh: ContohSoal(
            soal: 'Kedai kopi dinilai: strategi 2 (bobot 0,20), pelanggan 3 (0,25), operasi 2 (0,20), teknologi 3 (0,20), dan SDM 1 (0,15). Hitung indeksnya dan tentukan dimensi yang paling perlu ditingkatkan.',
            pembahasan:
                'Indeks = 2(0,20) + 3(0,25) + 2(0,20) + 3(0,20) + 1(0,15).\n'
                '= 0,40 + 0,75 + 0,40 + 0,60 + 0,15 = 2,30.\n'
                'Dimensi SDM paling rendah (tingkat 1): karyawan perlu dilatih memakai aplikasi kasir agar teknologi yang ada benar-benar dipakai.',
          ),
        ),
        BagianMateri(
          judul: 'Menyusun Peta Jalan Transformasi',
          paragraf: [
            'Peta jalan (roadmap) menyusun langkah dari kondisi sekarang menuju target dalam beberapa tahap. Tahap pertama sebaiknya berisi langkah cepat yang murah dan langsung terasa manfaatnya (quick win), misalnya menerima pembayaran kode QR dan mencatat penjualan harian di aplikasi kasir gratis. Keberhasilan kecil membangun kepercayaan pemilik dan karyawan.',
            'Tahap berikutnya menghubungkan proses, misalnya stok yang otomatis berkurang saat penjualan dicatat, lalu memanfaatkan data untuk keputusan. Setiap tahap punya ukuran keberhasilan, pemilik tugas, dan perkiraan biaya. Hindari melompat ke teknologi rumit sebelum dasar pencatatan rapi.',
          ],
        ),
      ],
      ringkasan: [
        'Digitisasi mengubah format, digitalisasi mengefisienkan proses, transformasi mengubah cara menciptakan nilai.',
        'Kematangan dinilai per dimensi pada tingkat 1–5.',
        'Indeks kematangan = rata-rata berbobot tingkat setiap dimensi.',
        'Peta jalan dimulai dari quick win, lalu integrasi proses, lalu keputusan berbasis data.',
      ],
    ),

    // ---------------- Analisis Media Sosial ----------------
    Materi(
      id: 'm-bd604',
      judul: 'Metrik Engagement dan Analisis Sentimen',
      mataKuliah: 'Analisis Media Sosial',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Metrik Dasar Media Sosial',
          paragraf: [
            'Analisis media sosial dimulai dari memahami arti setiap angka. Reach adalah jumlah akun unik yang melihat konten, sedangkan impressions adalah jumlah total tayangan; satu akun yang melihat tiga kali dihitung satu reach dan tiga impressions. Engagement adalah interaksi aktif seperti suka, komentar, bagikan, dan simpan.',
            'Jumlah pengikut yang besar tidak selalu berarti akun efektif. Metrik yang lebih bermakna adalah seberapa banyak audiens berinteraksi dan apakah interaksi itu berujung pada tujuan bisnis, misalnya kunjungan ke toko daring atau pembelian.',
          ],
        ),
        BagianMateri(
          judul: 'Menghitung Engagement Rate',
          paragraf: [
            'Engagement rate (ER) menyatakan interaksi sebagai persentase. Ada dua cara umum: dibagi reach, yang menunjukkan seberapa menarik konten bagi orang yang melihatnya, atau dibagi jumlah pengikut, yang mudah dihitung untuk membandingkan akun pesaing karena jumlah pengikut terlihat publik. Gunakan satu cara secara konsisten dalam satu laporan.',
            'Bandingkan akun atau konten pada periode dan jenis konten yang sama. Video pendek, foto, dan siaran langsung punya pola interaksi berbeda sehingga lebih adil dibandingkan dengan sesamanya.',
          ],
          rumus: [
            'ER per reach = (suka + komentar + bagikan + simpan) / reach × 100%',
            'ER per pengikut = total interaksi / jumlah pengikut × 100%',
          ],
          tabel: TabelMateri(
            kolom: [
              'Akun',
              'Suka',
              'Komentar',
              'Bagikan',
              'Simpan',
              'Reach',
              'Pengikut',
            ],
            baris: [
              ['Kedai A', '450', '60', '30', '60', '12.000', '20.000'],
              ['Kedai B', '380', '90', '50', '80', '8.000', '15.000'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Hitung ER per reach dan ER per pengikut untuk unggahan Kedai A dan Kedai B pada tabel.',
            pembahasan:
                'Total interaksi A = 450 + 60 + 30 + 60 = 600; B = 380 + 90 + 50 + 80 = 600.\n'
                'ER per reach: A = 600 / 12.000 = 5,0%; B = 600 / 8.000 = 7,5%.\n'
                'ER per pengikut: A = 600 / 20.000 = 3,0%; B = 600 / 15.000 = 4,0%.\n'
                'Interaksi sama, tetapi Kedai B lebih efektif karena audiensnya lebih kecil.',
          ),
        ),
        BagianMateri(
          judul: 'Analisis Sentimen Komentar',
          paragraf: [
            'Analisis sentimen menggolongkan komentar menjadi positif, netral, atau negatif. Cara paling sederhana memakai kamus kata (leksikon): kata seperti "enak", "ramah", dan "cepat" diberi skor positif, sedangkan "lama", "basi", dan "kecewa" diberi skor negatif. Untuk data besar, dipakai model pembelajaran mesin yang dilatih dengan komentar berlabel.',
            'Analisis berbasis kamus mudah dibuat tetapi sering salah membaca sarkasme, kata negasi ("tidak enak"), dan bahasa gaul. Karena itu ambil sampel komentar dan periksa secara manual untuk mengetahui seberapa akurat hasilnya.',
          ],
          rumus: [
            'Net sentiment = (positif − negatif) / total komentar × 100%',
          ],
          contoh: ContohSoal(
            soal: 'Dari 200 komentar, 120 positif, 50 netral, dan 30 negatif. Hitung net sentiment.',
            pembahasan:
                'Net sentiment = (120 − 30) / 200 × 100% = 90 / 200 × 100% = 45%.\n'
                'Nilai positif, tetapi 30 komentar negatif tetap perlu dibaca untuk mencari keluhan berulang.',
          ),
        ),
        BagianMateri(
          judul: 'Etika dan Keterbatasan Data',
          paragraf: [
            'Data media sosial yang terlihat publik tetap menyangkut orang sungguhan. Laporan analisis sebaiknya menyajikan data secara agregat, tidak menampilkan nama atau foto pengguna tanpa izin, dan mematuhi ketentuan platform tentang pengambilan data. Perlindungan data pribadi juga diatur dalam peraturan perundang-undangan.',
            'Keterbatasan lain adalah akun palsu dan interaksi berbayar yang menggelembungkan angka, serta algoritma platform yang berubah sehingga angka antarperiode tidak selalu sebanding. Lengkapi metrik media sosial dengan data bisnis seperti penjualan dan kunjungan toko.',
          ],
        ),
      ],
      ringkasan: [
        'Reach menghitung akun unik, impressions menghitung total tayangan.',
        'Engagement rate dihitung per reach atau per pengikut secara konsisten.',
        'Net sentiment = (positif − negatif) / total komentar.',
        'Sajikan data secara agregat dan lengkapi dengan data bisnis.',
      ],
    ),

    // ---------------- Proyek Bisnis Digital ----------------
    Materi(
      id: 'm-bd701',
      judul: 'Menyusun Rencana Bisnis Digital',
      mataKuliah: 'Proyek Bisnis Digital',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 14,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Ringkasan Eksekutif, Masalah, dan Solusi',
          paragraf: [
            'Rencana bisnis digital menjelaskan masalah yang diselesaikan, solusi, pasar, model pendapatan, rencana operasional, dan kebutuhan dana. Ringkasan eksekutif ditulis paling akhir tetapi diletakkan paling depan: satu halaman yang membuat pembaca memahami seluruh rencana dan tertarik membaca lebih lanjut.',
            'Bagian masalah harus didukung bukti, misalnya hasil wawancara 30 calon pengguna dan data survei. Solusi dijelaskan dari manfaatnya bagi pengguna, bukan daftar fitur. Contoh proyek di materi ini adalah aplikasi catatan kuliah berlangganan Rp 25.000 per bulan yang merangkum rekaman perkuliahan.',
          ],
        ),
        BagianMateri(
          judul: 'Ukuran Pasar: TAM, SAM, dan SOM',
          paragraf: [
            'Total Addressable Market (TAM) adalah nilai pasar bila seluruh calon pengguna membeli. Serviceable Available Market (SAM) adalah bagian TAM yang dapat dijangkau model bisnis dan saluran kita. Serviceable Obtainable Market (SOM) adalah bagian SAM yang realistis direbut dalam beberapa tahun, dengan mempertimbangkan pesaing dan kemampuan tim.',
            'Hitung dari bawah ke atas (bottom-up) dengan jumlah pengguna dikali harga, bukan dari persentase angka pasar besar yang tidak jelas sumbernya. Sebutkan sumber dan asumsi setiap angka agar pembaca dapat menilainya.',
          ],
          contoh: ContohSoal(
            soal: 'Misalkan ada 8 juta mahasiswa, 25% di antaranya tinggal di kota yang dijangkau, dan target 3 tahun adalah 2% dari pasar terjangkau. Dengan harga Rp 25.000 per bulan, hitung TAM, SAM, dan SOM per tahun.',
            pembahasan:
                'TAM = 8.000.000 × 25.000 × 12 = Rp 2,4 triliun per tahun.\n'
                'SAM = 25% × 8.000.000 = 2.000.000 mahasiswa → 2.000.000 × 25.000 × 12 = Rp 600 miliar per tahun.\n'
                'SOM = 2% × 2.000.000 = 40.000 pelanggan → 40.000 × 25.000 × 12 = Rp 12 miliar per tahun.',
          ),
        ),
        BagianMateri(
          judul: 'Model Pendapatan dan Titik Impas',
          paragraf: [
            'Model pendapatan menjelaskan siapa yang membayar, untuk apa, dan berapa. Bisnis digital umumnya memakai langganan, biaya transaksi, iklan, freemium, atau gabungannya. Pilih model yang sesuai dengan nilai yang dirasakan pengguna; mahasiswa lebih mudah membayar langganan murah di masa ujian daripada biaya besar di awal.',
            'Titik impas (break-even point) menunjukkan berapa pelanggan yang dibutuhkan agar pendapatan menutup semua biaya. Biaya tetap meliputi gaji tim, sewa server dasar, dan pemasaran rutin. Biaya variabel per pelanggan meliputi biaya pemrosesan dan penyimpanan tambahan.',
          ],
          rumus: [
            'BEP (pelanggan) = biaya tetap / (harga − biaya variabel per pelanggan)',
          ],
          contoh: ContohSoal(
            soal: 'Biaya tetap Rp 30 juta per bulan, harga paket Rp 50.000 per bulan, dan biaya variabel Rp 20.000 per pelanggan. Berapa pelanggan untuk impas?',
            pembahasan:
                'Margin kontribusi = 50.000 − 20.000 = Rp 30.000 per pelanggan.\n'
                'BEP = 30.000.000 / 30.000 = 1.000 pelanggan per bulan.',
          ),
        ),
        BagianMateri(
          judul: 'Rencana Operasional dan Kebutuhan Dana',
          paragraf: [
            'Rencana operasional menjelaskan siapa mengerjakan apa: struktur tim, tahapan pengembangan produk, saluran pemasaran, dan layanan pelanggan. Tonggak (milestone) ditulis dengan tanggal dan ukuran keberhasilan, misalnya "1.000 pelanggan berbayar pada bulan ke-9".',
            'Kebutuhan dana dihitung dari selisih pengeluaran dan pendapatan sampai bisnis mencapai titik impas, ditambah cadangan. Jelaskan penggunaan dana per kelompok, seperti pengembangan produk, pemasaran, dan operasional, serta risiko utama dan cara menanganinya. Investor dan juri lebih percaya pada rencana yang jujur menyebut risiko.',
          ],
        ),
      ],
      ringkasan: [
        'Ringkasan eksekutif ditulis terakhir dan diletakkan paling depan.',
        'TAM, SAM, dan SOM dihitung bottom-up dengan asumsi yang jelas.',
        'BEP = biaya tetap / (harga − biaya variabel).',
        'Rencana operasional memuat tonggak terukur; kebutuhan dana dihitung sampai titik impas.',
      ],
    ),

    // ---------------- Seminar Bisnis Digital ----------------
    Materi(
      id: 'm-bd702',
      judul: 'Menyampaikan Pitch Deck 5 Menit',
      mataKuliah: 'Seminar Bisnis Digital',
      prodi: KurikulumData.bd,
      format: 'PPT',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Susunan Pitch Deck',
          paragraf: [
            'Pitch deck adalah presentasi singkat untuk meyakinkan investor, juri kompetisi, atau calon mitra. Dalam lima menit, setiap slide hanya punya waktu sekitar setengah menit, sehingga isinya harus satu pesan per slide. Urutan yang lazim mengikuti alur cerita: masalah, solusi, pasar, produk, model bisnis, traksi, persaingan, tim, keuangan, dan permintaan dana.',
            'Mulailah dengan cerita masalah yang konkret, misalnya seorang mahasiswa yang tertinggal materi karena sakit, lalu tunjukkan bahwa masalah itu dialami banyak orang. Pembukaan yang kuat membuat pendengar peduli sebelum melihat angka.',
          ],
          tabel: TabelMateri(
            kolom: ['Slide', 'Isi', 'Waktu'],
            baris: [
              ['1–2', 'Masalah dan solusi', '60 detik'],
              ['3', 'Ukuran pasar', '30 detik'],
              ['4', 'Produk (demo singkat)', '45 detik'],
              ['5', 'Model bisnis', '30 detik'],
              ['6', 'Traksi', '30 detik'],
              ['7', 'Persaingan dan keunggulan', '30 detik'],
              ['8', 'Tim', '25 detik'],
              ['9', 'Keuangan', '30 detik'],
              ['10', 'Permintaan dana', '20 detik'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Narasi dan Data',
          paragraf: [
            'Investor menilai apakah tim memahami bisnisnya. Setiap slide sebaiknya punya satu angka kunci yang mudah diingat, misalnya "1.200 pengguna dalam 8 minggu tanpa iklan berbayar". Tampilkan grafik sederhana untuk traksi dan hindari tabel padat yang tidak sempat dibaca.',
            'Slide traksi adalah bukti paling kuat: pengguna aktif, pendapatan, pertumbuhan per bulan, atau surat minat dari calon mitra. Bila belum ada pendapatan, tunjukkan hasil eksperimen validasi. Gunakan angka yang bisa dipertanggungjawabkan; satu angka yang dibesar-besarkan dapat merusak kepercayaan pada seluruh presentasi.',
          ],
        ),
        BagianMateri(
          judul: 'Permintaan Dana dan Valuasi',
          paragraf: [
            'Slide terakhir menyebut jumlah dana yang dicari, porsi kepemilikan yang ditawarkan, dan penggunaan dananya. Dari keduanya dapat dihitung valuasi. Post-money valuation adalah nilai perusahaan setelah dana masuk, sedangkan pre-money valuation adalah nilai sebelum dana masuk.',
            'Penggunaan dana dijelaskan dalam persentase dan dikaitkan dengan tonggak yang akan dicapai, misalnya 50% untuk pengembangan produk, 35% untuk pemasaran, dan 15% untuk operasional sampai mencapai 5.000 pelanggan berbayar.',
          ],
          rumus: [
            'Post-money = dana investasi / porsi kepemilikan investor',
            'Pre-money = post-money − dana investasi',
          ],
          contoh: ContohSoal(
            soal: 'Tim meminta Rp 500 juta untuk 10% saham. Berapa valuasi post-money dan pre-money?',
            pembahasan:
                'Post-money = 500 juta / 0,10 = Rp 5 miliar.\n'
                'Pre-money = 5 miliar − 500 juta = Rp 4,5 miliar.',
          ),
        ),
        BagianMateri(
          judul: 'Menjawab Pertanyaan dan Berlatih',
          paragraf: [
            'Pertanyaan yang hampir selalu muncul adalah: siapa pesaing dan mengapa kalian akan menang, bagaimana mendapatkan pelanggan dengan biaya rendah, mengapa tim ini yang tepat, dan apa risiko terbesar. Siapkan jawaban singkat untuk masing-masing, didukung data, serta slide cadangan untuk rincian keuangan.',
            'Berlatihlah dengan pengatur waktu dan minta teman berperan sebagai investor yang kritis. Rekam latihan untuk memeriksa kecepatan bicara dan kata pengisi. Pembagian peran juga perlu diatur bila presentasi dilakukan bersama tim, termasuk siapa yang menjawab pertanyaan jenis tertentu.',
          ],
        ),
      ],
      ringkasan: [
        'Pitch deck 5 menit: satu pesan per slide dengan alur masalah sampai permintaan dana.',
        'Satu angka kunci per slide; traksi adalah bukti paling kuat.',
        'Post-money = dana / porsi investor; pre-money = post-money − dana.',
        'Siapkan jawaban pertanyaan umum dan berlatih dengan pengatur waktu.',
      ],
    ),

    // ---------------- Kapita Selekta Bisnis Digital ----------------
    Materi(
      id: 'm-bd801',
      judul: 'Ekonomi Kreator dan Model Pendapatan Kreator Konten',
      mataKuliah: 'Kapita Selekta Bisnis Digital',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Ekosistem Ekonomi Kreator',
          paragraf: [
            'Ekonomi kreator adalah kegiatan ekonomi yang berpusat pada individu yang membuat dan mendistribusikan konten, seperti video edukasi, ulasan produk, atau tulisan, lalu memperoleh pendapatan dari audiensnya. Pelakunya terdiri atas kreator, platform tempat konten diunggah, audiens, dan merek yang ingin menjangkau audiens itu.',
            'Berbeda dengan media tradisional, kreator membangun hubungan langsung dengan audiens yang spesifik, misalnya mahasiswa akuntansi atau pecinta kopi. Audiens yang kecil tetapi setia sering lebih bernilai bagi merek daripada audiens besar yang tidak terlibat.',
          ],
        ),
        BagianMateri(
          judul: 'Sumber Pendapatan Kreator',
          paragraf: [
            'Kreator yang mapan jarang bergantung pada satu sumber pendapatan. Bagi hasil iklan dari platform dihitung per seribu tayangan dan sangat dipengaruhi topik konten serta musim iklan. Sponsor dan endorsement dibayar per kesepakatan, afiliasi dibayar per penjualan yang terjadi lewat tautan kreator, dan langganan atau keanggotaan memberi pendapatan bulanan yang lebih stabil.',
            'Kreator juga bisa menjual produk sendiri, seperti kelas daring, templat, atau buku elektronik. Produk sendiri memberi margin tertinggi, tetapi menuntut kepercayaan audiens yang kuat dan kemampuan melayani pembeli.',
          ],
          tabel: TabelMateri(
            kolom: ['Sumber', 'Dasar perhitungan', 'Kestabilan'],
            baris: [
              [
                'Bagi hasil iklan',
                'Pendapatan per 1.000 tayangan (RPM)',
                'Berubah-ubah',
              ],
              [
                'Sponsor',
                'Nilai kontrak per konten atau kampanye',
                'Tidak tetap',
              ],
              ['Afiliasi', 'Komisi per penjualan lewat tautan', 'Sedang'],
              ['Langganan/keanggotaan', 'Biaya bulanan per anggota', 'Stabil'],
              [
                'Produk digital sendiri',
                'Penjualan kelas, templat, atau buku elektronik',
                'Bergantung peluncuran',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menghitung Pendapatan Bulanan',
          paragraf: [
            'Untuk merencanakan usaha, kreator perlu memperkirakan pendapatan dari setiap sumber. Bagi hasil iklan dihitung dari tayangan dikali RPM per seribu tayangan. Afiliasi dihitung dari klik tautan, tingkat konversi pembelian, dan komisi per penjualan.',
            'Angka-angka ini adalah ilustrasi; RPM dan komisi berbeda antarplatform, negara audiens, dan topik. Catat angka nyata setiap bulan untuk memperbaiki perkiraan.',
          ],
          rumus: [
            'Iklan = tayangan / 1.000 × RPM',
            'Afiliasi = klik × konversi × komisi per penjualan',
          ],
          contoh: ContohSoal(
            soal: 'Misalkan sebulan kreator mendapat 200.000 tayangan dengan RPM Rp 15.000, 400 klik afiliasi dengan konversi 5% dan komisi Rp 20.000, serta satu sponsor Rp 2.500.000. Hitung total pendapatan dan porsi sponsor.',
            pembahasan:
                'Iklan = 200.000 / 1.000 × 15.000 = Rp 3.000.000.\n'
                'Afiliasi = 400 × 0,05 × 20.000 = Rp 400.000.\n'
                'Total = 3.000.000 + 400.000 + 2.500.000 = Rp 5.900.000.\n'
                'Porsi sponsor = 2.500.000 / 5.900.000 ≈ 42%.',
          ),
        ),
        BagianMateri(
          judul: 'Risiko dan Keberlanjutan',
          paragraf: [
            'Risiko terbesar kreator adalah ketergantungan pada algoritma satu platform: perubahan aturan rekomendasi bisa menurunkan tayangan secara drastis dalam semalam. Cara menguranginya adalah hadir di lebih dari satu platform dan membangun saluran milik sendiri, seperti daftar surel atau komunitas, sehingga hubungan dengan audiens tidak sepenuhnya dikendalikan platform.',
            'Keberlanjutan juga bergantung pada kepercayaan. Konten bersponsor harus diberi tanda jelas sesuai aturan platform dan etika periklanan, dan produk yang dipromosikan sebaiknya benar-benar diuji. Pendapatan kreator juga termasuk penghasilan yang wajib dilaporkan sesuai ketentuan perpajakan yang berlaku.',
          ],
        ),
      ],
      ringkasan: [
        'Ekonomi kreator melibatkan kreator, platform, audiens, dan merek.',
        'Sumber pendapatan: iklan, sponsor, afiliasi, langganan, dan produk sendiri.',
        'Iklan = tayangan / 1.000 × RPM; afiliasi = klik × konversi × komisi.',
        'Kurangi ketergantungan pada satu platform dan jaga kepercayaan dengan transparansi.',
      ],
    ),
  ];
}
