import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Manajemen yang punya sirkel (6-E4).
class MateriManajemen {
  MateriManajemen._();

  static const daftar = <Materi>[
    // ---------------- Pengantar Manajemen ----------------
    Materi(
      id: 'm-mn101',
      judul: 'Fungsi Manajemen POAC',
      mataKuliah: 'Pengantar Manajemen',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Perencanaan (Planning)',
          paragraf: [
            'Manajemen adalah proses mencapai tujuan organisasi melalui orang lain secara efektif (mencapai sasaran yang tepat) dan efisien (dengan sumber daya seminimal mungkin). George R. Terry merumuskan empat fungsi manajemen yang dikenal sebagai POAC: planning, organizing, actuating, dan controlling. Keempatnya membentuk siklus yang terus berulang.',
            'Perencanaan adalah fungsi pertama: menetapkan tujuan dan memilih cara mencapainya. Tujuan yang baik mengikuti kriteria SMART, yaitu spesifik, terukur, dapat dicapai, relevan, dan berbatas waktu. "Seminar sukses" bukan tujuan SMART; "seminar teknologi dihadiri 200 mahasiswa pada 20 Maret dengan anggaran Rp 15 juta" adalah tujuan SMART.',
            'Rencana kemudian dijabarkan menjadi kegiatan, jadwal, anggaran, dan pembagian tanggung jawab. Rencana juga perlu menyiapkan alternatif bila terjadi hambatan, misalnya pembicara utama berhalangan hadir.',
          ],
        ),
        BagianMateri(
          judul: 'Pengorganisasian (Organizing)',
          paragraf: [
            'Pengorganisasian membagi pekerjaan, mengelompokkannya ke dalam unit, dan menetapkan siapa melapor kepada siapa. Hasilnya adalah struktur organisasi yang biasanya digambarkan dengan bagan. Struktur yang jelas mencegah pekerjaan terlewat atau dikerjakan dua orang sekaligus.',
            'Beberapa konsep penting adalah pembagian kerja (spesialisasi), rantai komando (garis wewenang dari atas ke bawah), rentang kendali (banyaknya bawahan yang dipimpin langsung oleh satu atasan), serta sentralisasi dan desentralisasi keputusan. Rentang kendali yang terlalu lebar membuat atasan kewalahan, sedangkan rentang yang terlalu sempit membuat organisasi berlapis-lapis dan lambat.',
            'Pada kepanitiaan seminar, misalnya, ketua membawahi divisi acara, humas, konsumsi, dan logistik, dan setiap divisi memiliki koordinator yang bertanggung jawab atas hasil divisinya.',
          ],
        ),
        BagianMateri(
          judul: 'Penggerakan (Actuating)',
          paragraf: [
            'Rencana dan struktur tidak berarti apa-apa bila orang di dalamnya tidak bergerak. Penggerakan adalah usaha memimpin, memotivasi, dan berkomunikasi agar anggota organisasi mau bekerja mencapai tujuan bersama. Fungsi ini sering disebut juga leading atau directing.',
            'Pemimpin perlu memahami kebutuhan anggotanya. Teori hierarki kebutuhan Maslow menjelaskan bahwa orang termotivasi oleh kebutuhan bertingkat, mulai dari kebutuhan fisiologis, rasa aman, sosial, penghargaan, sampai aktualisasi diri. Dalam kepanitiaan mahasiswa yang tidak dibayar, motivasi biasanya datang dari kebutuhan sosial, penghargaan, dan kesempatan belajar.',
            'Komunikasi yang jelas, pemberian umpan balik yang spesifik, dan pengakuan atas hasil kerja adalah cara sederhana namun efektif untuk menjaga semangat tim.',
          ],
        ),
        BagianMateri(
          judul: 'Pengawasan (Controlling)',
          paragraf: [
            'Pengawasan memastikan kegiatan berjalan sesuai rencana dan mengambil tindakan bila terjadi penyimpangan. Prosesnya terdiri atas empat langkah: menetapkan standar, mengukur kinerja nyata, membandingkan kinerja dengan standar, lalu melakukan tindakan koreksi bila perlu.',
            'Pengawasan dapat dilakukan sebelum kegiatan (feedforward, misalnya memeriksa kesiapan alat), selama kegiatan (concurrent, misalnya memantau jumlah peserta yang sudah mendaftar ulang), dan sesudah kegiatan (feedback, misalnya evaluasi anggaran dan kepuasan peserta). Hasil pengawasan menjadi masukan bagi perencanaan berikutnya, sehingga siklus POAC berulang. Pengawasan yang baik tidak berarti mencari kesalahan orang, melainkan memastikan masalah ditemukan cukup awal sehingga masih bisa diperbaiki.',
          ],
          tabel: TabelMateri(
            kolom: ['Fungsi', 'Pertanyaan kunci', 'Contoh pada seminar'],
            baris: [
              [
                'Planning',
                'Apa tujuan dan caranya?',
                'Target 200 peserta, anggaran Rp 15 juta',
              ],
              [
                'Organizing',
                'Siapa mengerjakan apa?',
                'Divisi acara, humas, konsumsi, logistik',
              ],
              [
                'Actuating',
                'Bagaimana tim bergerak?',
                'Rapat mingguan dan apresiasi anggota',
              ],
              [
                'Controlling',
                'Apakah sesuai rencana?',
                'Pendaftar baru 120 pada H-7, promosi ditambah',
              ],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Sepekan sebelum acara, pendaftar seminar baru 120 orang dari target 200, sedangkan biaya terpakai sudah 70% anggaran. Jelaskan langkah pengawasan yang tepat.',
            pembahasan:
                'Standar: 200 peserta dan biaya maksimal Rp 15 juta.\n'
                'Ukur dan bandingkan: pendaftar 60% target, biaya 70% anggaran, jadi ada penyimpangan pada pendaftaran.\n'
                'Koreksi: tambah promosi gratis lewat himpunan dan media sosial kampus, lalu tunda pengeluaran yang tidak mendesak.',
          ),
        ),
      ],
      ringkasan: [
        'POAC: perencanaan, pengorganisasian, penggerakan, dan pengawasan.',
        'Tujuan yang baik memenuhi kriteria SMART.',
        'Struktur organisasi mengatur pembagian kerja, rantai komando, dan rentang kendali.',
        'Pengawasan: tetapkan standar, ukur, bandingkan, lalu koreksi.',
      ],
    ),

    // ---------------- Manajemen Pemasaran ----------------
    Materi(
      id: 'm-mn203',
      judul: 'Segmentasi dan Bauran Pemasaran 4P',
      mataKuliah: 'Manajemen Pemasaran',
      prodi: KurikulumData.mn,
      format: 'PPT',
      halaman: 15,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Segmentasi, Target, dan Posisi (STP)',
          paragraf: [
            'Sebelum menyusun bauran pemasaran, perusahaan harus tahu untuk siapa produknya dibuat. Segmentasi membagi pasar menjadi kelompok pembeli dengan kebutuhan serupa berdasarkan variabel geografis (kota, wilayah), demografis (usia, pendapatan), psikografis (gaya hidup, nilai), dan perilaku (frekuensi membeli, manfaat yang dicari).',
            'Targeting memilih satu atau beberapa segmen yang paling menarik berdasarkan ukuran pasar, pertumbuhan, persaingan, dan kecocokan dengan kemampuan perusahaan. Positioning menentukan citra yang ingin ditanamkan di benak target dibandingkan pesaing, misalnya "kopi enak dengan harga mahasiswa" atau "kopi spesialti untuk penikmat".',
            'Positioning yang jelas memudahkan keputusan 4P, karena setiap unsur bauran harus mendukung citra yang sama. Kopi berposisi premium yang dijual murah dan dipromosikan dengan diskon besar akan membingungkan pembeli.',
          ],
        ),
        BagianMateri(
          judul: 'Produk dan Harga',
          paragraf: [
            'Produk (product) mencakup barang atau jasa beserta kualitas, desain, merek, kemasan, dan layanan pendukungnya. Konsumen tidak membeli fisik produk semata, tetapi manfaat inti yang ditawarkan: mahasiswa membeli kopi untuk tetap terjaga saat belajar dan untuk suasana berkumpul, bukan hanya minuman berkafein.',
            'Harga (price) adalah satu-satunya unsur bauran yang menghasilkan pendapatan. Tiga pendekatan dasarnya adalah berbasis biaya (biaya ditambah markup), berbasis pesaing (mengikuti harga pasar), dan berbasis nilai (sesuai persepsi manfaat bagi pelanggan). Harga juga memberi sinyal kualitas: harga yang terlalu murah dapat membuat produk dianggap berkualitas rendah.',
            'Strategi lain yang umum adalah harga psikologis (Rp 19.900), harga paket, dan harga penetrasi yang rendah di awal untuk merebut pasar.',
          ],
          rumus: ['Harga jual = biaya per unit × (1 + persentase markup)'],
          contoh: ContohSoal(
            soal: 'Biaya per gelas kopi susu Rp 12.000. Pemilik menginginkan markup 25% dari biaya. Berapa harga jualnya, dan berapa margin terhadap harga jual?',
            pembahasan:
                'Harga jual = 12.000 × 1,25 = Rp 15.000.\n'
                'Laba per gelas = Rp 3.000, sehingga margin terhadap harga jual = 3.000 / 15.000 = 20%.\n'
                'Markup dihitung dari biaya, margin dari harga jual; keduanya sering tertukar.',
          ),
        ),
        BagianMateri(
          judul: 'Tempat (Distribusi)',
          paragraf: [
            'Tempat (place) mengatur bagaimana produk sampai ke tangan konsumen: lokasi toko, saluran distribusi, persediaan, dan pengiriman. Saluran bisa langsung (produsen menjual sendiri, termasuk melalui toko daring atau layanan pesan antar) atau tidak langsung melalui perantara seperti distributor, grosir, dan pengecer.',
            'Saluran yang lebih panjang menjangkau pasar lebih luas, tetapi setiap perantara mengambil margin dan perusahaan kehilangan sebagian kendali atas harga serta cara produk ditampilkan. Tingkat distribusi juga perlu dipilih: intensif (dijual di sebanyak mungkin tempat, cocok untuk barang kebutuhan sehari-hari), selektif (beberapa toko terpilih), atau eksklusif (hanya satu penjual di suatu wilayah, cocok untuk barang mewah).',
            'Untuk usaha di sekitar kampus, lokasi yang dekat dengan arus mahasiswa dan jam buka yang mengikuti jadwal kuliah sering lebih menentukan daripada luas toko.',
          ],
        ),
        BagianMateri(
          judul: 'Promosi dan Perluasan Bauran',
          paragraf: [
            'Promosi (promotion) mengomunikasikan nilai produk kepada target. Bauran promosi terdiri atas periklanan, promosi penjualan (diskon, kupon, beli satu gratis satu), hubungan masyarakat, penjualan personal, dan pemasaran langsung termasuk media sosial. Pesan promosi harus konsisten dengan positioning yang telah dipilih.',
            'Untuk bisnis jasa, 4P biasanya diperluas menjadi 7P dengan menambahkan orang (people), proses (process), dan bukti fisik (physical evidence). Pada kedai kopi, keramahan barista, kecepatan penyajian, dan kenyamanan ruangan sama pentingnya dengan rasa kopi. Pada akhirnya, keberhasilan bauran pemasaran dinilai dari kepuasan dan loyalitas pelanggan, bukan dari kreativitas setiap unsurnya secara terpisah.',
          ],
          tabel: TabelMateri(
            kolom: ['Unsur', 'Keputusan', 'Contoh kedai kopi kampus'],
            baris: [
              [
                'Product',
                'Menu, kualitas, kemasan',
                'Kopi susu gula aren, gelas bisa dipakai ulang',
              ],
              [
                'Price',
                'Strategi dan besar harga',
                'Rp 15.000, paket hemat saat ujian',
              ],
              [
                'Place',
                'Lokasi dan saluran',
                'Dekat gedung kuliah, pesan antar daring',
              ],
              [
                'Promotion',
                'Komunikasi',
                'Konten media sosial, kartu stempel loyalitas',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'STP menentukan untuk siapa produk dibuat dan citra apa yang ingin dibangun.',
        'Markup dihitung dari biaya; margin dihitung dari harga jual.',
        'Saluran distribusi dan tingkat distribusi memengaruhi jangkauan dan kendali.',
        'Semua unsur 4P (atau 7P untuk jasa) harus konsisten dengan positioning.',
      ],
    ),

    // ---------------- Matematika Ekonomi ----------------
    Materi(
      id: 'm-mn103',
      judul: 'Fungsi Permintaan, Penawaran, dan Keseimbangan Pasar',
      mataKuliah: 'Matematika Ekonomi',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Fungsi Permintaan',
          paragraf: [
            'Fungsi permintaan menyatakan hubungan antara harga suatu barang (P) dan jumlah yang diminta konsumen (Qd), dengan faktor lain dianggap tetap (ceteris paribus). Hukum permintaan menyatakan bahwa makin tinggi harga, makin sedikit jumlah yang diminta, sehingga kemiringan fungsi permintaan bernilai negatif.',
            'Bentuk linier yang paling sering dipakai adalah Qd = a − bP, dengan a menunjukkan jumlah yang diminta bila harga nol dan b menunjukkan besar penurunan permintaan setiap kenaikan harga satu satuan. Fungsi dapat dibentuk dari dua titik data dengan rumus persamaan garis melalui dua titik.',
            'Perubahan harga menggeser titik di sepanjang kurva permintaan, sedangkan perubahan faktor lain seperti pendapatan, selera, atau harga barang lain menggeser seluruh kurva.',
          ],
          rumus: [
            'Qd = a − b·P',
            'Dua titik: (Q − Q1)/(Q2 − Q1) = (P − P1)/(P2 − P1)',
          ],
          contoh: ContohSoal(
            soal: 'Saat harga Rp 10 ribu, permintaan 80 unit; saat harga Rp 20 ribu, permintaan 60 unit. Tentukan fungsi permintaannya (P dalam ribuan rupiah).',
            pembahasan:
                '(Q − 80)/(60 − 80) = (P − 10)/(20 − 10)\n'
                '(Q − 80)/(−20) = (P − 10)/10 → Q − 80 = −2(P − 10)\n'
                'Qd = 100 − 2P.',
          ),
        ),
        BagianMateri(
          judul: 'Fungsi Penawaran',
          paragraf: [
            'Fungsi penawaran menyatakan hubungan antara harga dan jumlah yang ditawarkan produsen (Qs). Hukum penawaran menyatakan bahwa makin tinggi harga, makin banyak barang yang ingin dijual produsen karena keuntungannya lebih besar. Karena itu, kemiringan fungsi penawaran bernilai positif.',
            'Bentuk liniernya Qs = −c + dP. Konstanta negatif berarti ada harga minimum tertentu sebelum produsen bersedia menawarkan barang; pada contoh Qs = −20 + 4P, produsen baru mau menjual bila harga lebih dari 5. Faktor yang menggeser kurva penawaran antara lain biaya bahan baku, teknologi produksi, dan kebijakan pajak atau subsidi.',
            'Dalam soal, perhatikan satuan harga dan jumlah agar konsisten. Bila harga ditulis dalam ribuan rupiah, jawaban harga juga dalam ribuan rupiah.',
          ],
          rumus: ['Qs = −c + d·P'],
        ),
        BagianMateri(
          judul: 'Keseimbangan Pasar',
          paragraf: [
            'Keseimbangan pasar terjadi ketika jumlah yang diminta sama dengan jumlah yang ditawarkan. Harga dan jumlah pada titik ini disebut harga dan jumlah keseimbangan (Pe dan Qe). Secara grafis, titik keseimbangan adalah perpotongan kurva permintaan dan penawaran.',
            'Bila harga di atas keseimbangan, jumlah yang ditawarkan melebihi jumlah yang diminta sehingga terjadi kelebihan penawaran (surplus) yang mendorong harga turun. Bila harga di bawah keseimbangan, terjadi kelebihan permintaan (kekurangan barang) yang mendorong harga naik. Mekanisme inilah yang membuat pasar bergerak menuju keseimbangan.',
            'Setelah memperoleh Pe, substitusikan ke kedua fungsi untuk memeriksa bahwa Qd dan Qs benar-benar sama.',
          ],
          rumus: ['Keseimbangan: Qd = Qs'],
          contoh: ContohSoal(
            soal: 'Qd = 100 − 2P dan Qs = −20 + 4P. Tentukan harga dan jumlah keseimbangan.',
            pembahasan:
                '100 − 2P = −20 + 4P → 120 = 6P → Pe = 20.\n'
                'Qd = 100 − 2(20) = 60 dan Qs = −20 + 4(20) = 60, jadi Qe = 60.',
          ),
        ),
        BagianMateri(
          judul: 'Pengaruh Pajak per Unit',
          paragraf: [
            'Pajak per unit sebesar t yang dikenakan kepada produsen menaikkan biaya setiap unit, sehingga kurva penawaran bergeser ke atas sebesar t. Secara aljabar, P pada fungsi penawaran diganti dengan (P − t), karena produsen hanya menerima harga dikurangi pajak.',
            'Harga keseimbangan baru naik, tetapi kenaikannya biasanya lebih kecil daripada pajaknya. Artinya beban pajak dibagi antara konsumen (kenaikan harga yang mereka bayar) dan produsen (penurunan harga bersih yang mereka terima). Pembagian beban bergantung pada kemiringan kurva: pihak yang kurvanya lebih tidak elastis menanggung beban lebih besar. Subsidi bekerja sebaliknya, yaitu P diganti dengan (P + s).',
          ],
          rumus: [
            'Penawaran setelah pajak: Qs = −c + d·(P − t)',
            'Penerimaan pajak = t × Q baru',
          ],
          contoh: ContohSoal(
            soal: 'Dari fungsi di atas, pemerintah mengenakan pajak 3 per unit kepada produsen. Tentukan keseimbangan baru, beban pajak masing-masing pihak, dan penerimaan pajak.',
            pembahasan:
                'Qs = −20 + 4(P − 3) = −32 + 4P.\n'
                '100 − 2P = −32 + 4P → 132 = 6P → P = 22; Q = 100 − 44 = 56.\n'
                'Beban konsumen = 22 − 20 = 2 per unit; beban produsen = 3 − 2 = 1 per unit.\n'
                'Penerimaan pajak = 3 × 56 = 168.',
          ),
        ),
      ],
      ringkasan: [
        'Permintaan berkemiringan negatif (Qd = a − bP); penawaran positif (Qs = −c + dP).',
        'Keseimbangan terjadi saat Qd = Qs; selalu cek dengan substitusi.',
        'Harga di atas keseimbangan menimbulkan surplus, di bawahnya kekurangan.',
        'Pajak per unit mengganti P dengan (P − t) dan bebannya dibagi konsumen–produsen.',
      ],
    ),

    // ---------------- Manajemen Keuangan ----------------
    Materi(
      id: 'm-mn301',
      judul: 'Nilai Waktu Uang dan Keputusan Investasi',
      mataKuliah: 'Manajemen Keuangan',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 11,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Konsep Nilai Waktu Uang',
          paragraf: [
            'Nilai waktu uang (time value of money) menyatakan bahwa uang yang diterima hari ini lebih berharga daripada jumlah yang sama di masa depan. Alasannya, uang hari ini dapat diinvestasikan untuk menghasilkan bunga, nilainya dapat tergerus inflasi, dan uang di masa depan selalu mengandung ketidakpastian.',
            'Karena itu, arus kas pada waktu yang berbeda tidak boleh langsung dijumlahkan atau dibandingkan. Arus kas harus dibawa ke titik waktu yang sama lebih dulu, biasanya ke masa kini. Tingkat bunga yang dipakai untuk membawa arus kas ke masa kini disebut tingkat diskonto, dan bagi perusahaan biasanya sama dengan biaya modal, yaitu imbal hasil minimum yang diminta pemilik dana.',
            'Konsep ini adalah dasar hampir semua keputusan keuangan: menilai investasi, memilih sumber pendanaan, menghitung cicilan, hingga menentukan harga saham dan obligasi.',
          ],
        ),
        BagianMateri(
          judul: 'Nilai Masa Depan dan Nilai Sekarang',
          paragraf: [
            'Nilai masa depan (future value, FV) adalah nilai uang hari ini setelah berbunga majemuk selama n periode. Nilai sekarang (present value, PV) adalah kebalikannya: nilai hari ini dari uang yang akan diterima n periode lagi. Faktor 1/(1 + r)ⁿ disebut faktor diskonto dan nilainya selalu lebih kecil dari 1 untuk r positif.',
            'Untuk serangkaian arus kas yang sama besar setiap periode (anuitas), PV dapat dihitung dengan rumus anuitas agar tidak perlu mendiskontokan satu per satu. Rumus ini dipakai misalnya untuk menilai sewa toko yang dibayar tahunan atau arus kas proyek yang stabil.',
            'Perhatikan bahwa r dan n harus memakai periode yang sama: bila arus kas bulanan, gunakan suku bunga bulanan dan jumlah bulan.',
          ],
          rumus: [
            'FV = PV × (1 + r)ⁿ',
            'PV = FV / (1 + r)ⁿ',
            'PV anuitas = A × [1 − (1 + r)^(−n)] / r',
          ],
          contoh: ContohSoal(
            soal: 'Berapa nilai sekarang dari Rp 40 juta yang diterima setiap akhir tahun selama 3 tahun dengan tingkat diskonto 10%?',
            pembahasan:
                'Faktor diskonto: 1/1,1 = 0,909091; 1/1,21 = 0,826446; 1/1,331 = 0,751315; jumlahnya 2,486852.\n'
                'PV = 40.000.000 × 2,486852 ≈ Rp 99.474.080.\n'
                'Hasilnya sama dengan rumus anuitas: 40 juta × (1 − 1,1⁻³) / 0,1.',
          ),
        ),
        BagianMateri(
          judul: 'Net Present Value (NPV)',
          paragraf: [
            'Net Present Value adalah selisih antara nilai sekarang semua arus kas masuk proyek dan investasi awalnya. NPV positif berarti proyek menghasilkan imbal hasil di atas biaya modal dan menambah nilai perusahaan, sehingga layak diterima. NPV negatif berarti proyek tidak mampu menutup biaya modalnya dan sebaiknya ditolak.',
            'NPV dianggap metode penilaian investasi yang paling baik karena memperhitungkan nilai waktu uang, seluruh arus kas selama umur proyek, dan risiko melalui tingkat diskonto. Bila harus memilih satu di antara beberapa proyek yang saling meniadakan, pilih proyek dengan NPV terbesar.',
          ],
          rumus: ['NPV = Σ [CFt / (1 + r)ᵗ] − investasi awal'],
          contoh: ContohSoal(
            soal: 'Mesin seharga Rp 100 juta menghasilkan arus kas Rp 40 juta per tahun selama 3 tahun. Biaya modal 10%. Apakah layak? Bagaimana bila arus kasnya Rp 45 juta per tahun?',
            pembahasan:
                'Arus kas 40 juta: PV = 99.474.080, sehingga NPV ≈ −Rp 525.920. Proyek ditolak walaupun total arus kas nominalnya 120 juta.\n'
                'Arus kas 45 juta: PV = 45.000.000 × 2,486852 ≈ 111.908.340, sehingga NPV ≈ +Rp 11.908.340. Proyek diterima.',
          ),
        ),
        BagianMateri(
          judul: 'Payback Period dan IRR',
          paragraf: [
            'Payback period adalah lama waktu sampai investasi awal kembali dari arus kas. Pada mesin dengan arus kas Rp 40 juta per tahun, investasi Rp 100 juta kembali dalam 2,5 tahun. Metode ini mudah dipahami dan berguna untuk menilai risiko likuiditas, tetapi mengabaikan nilai waktu uang dan arus kas setelah masa pengembalian. Contoh tadi menunjukkan bahayanya: payback terlihat cepat, padahal NPV-nya negatif.',
            'Internal Rate of Return (IRR) adalah tingkat diskonto yang membuat NPV sama dengan nol. Proyek diterima bila IRR lebih besar daripada biaya modal. IRR mudah dibandingkan karena berbentuk persentase, tetapi untuk proyek yang saling meniadakan dengan ukuran berbeda, keputusan akhir sebaiknya tetap mengikuti NPV.',
          ],
          tabel: TabelMateri(
            kolom: ['Metode', 'Diterima bila', 'Kelemahan utama'],
            baris: [
              ['NPV', 'NPV > 0', 'Perlu menentukan tingkat diskonto'],
              [
                'IRR',
                'IRR > biaya modal',
                'Bisa menyesatkan untuk proyek berbeda ukuran',
              ],
              [
                'Payback',
                'Lebih cepat dari batas yang ditetapkan',
                'Mengabaikan nilai waktu uang',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Uang hari ini lebih berharga daripada jumlah yang sama di masa depan.',
        'Bawa semua arus kas ke nilai sekarang sebelum dibandingkan.',
        'Terima proyek dengan NPV positif; pilih NPV terbesar bila saling meniadakan.',
        'Payback mudah dipahami tetapi dapat menyesatkan; IRR dibandingkan dengan biaya modal.',
      ],
    ),

    // ---------------- Manajemen Sumber Daya Manusia ----------------
    Materi(
      id: 'm-mn302',
      judul: 'Analisis Jabatan, Rekrutmen, dan Seleksi',
      mataKuliah: 'Manajemen Sumber Daya Manusia',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Analisis Jabatan',
          paragraf: [
            'Proses mendapatkan karyawan yang tepat dimulai dari analisis jabatan, yaitu pengumpulan informasi tentang tugas suatu jabatan dan kemampuan yang dibutuhkan untuk menjalankannya. Informasi dikumpulkan melalui wawancara dengan pemegang jabatan, kuesioner, observasi, atau catatan kerja harian.',
            'Hasil analisis jabatan dituangkan dalam dua dokumen. Deskripsi jabatan (job description) menjelaskan apa yang dikerjakan: nama jabatan, tujuan, tugas dan tanggung jawab, atasan langsung, dan kondisi kerja. Spesifikasi jabatan (job specification) menjelaskan siapa yang cocok: pendidikan, pengalaman, keterampilan, dan sifat yang diperlukan.',
            'Kedua dokumen ini menjadi acuan untuk menulis iklan lowongan, menyusun pertanyaan wawancara, menilai kinerja, dan menentukan gaji, sehingga keputusan SDM lebih objektif dan adil.',
          ],
          tabel: TabelMateri(
            kolom: ['Dokumen', 'Contoh untuk staf media sosial'],
            baris: [
              [
                'Deskripsi jabatan',
                'Menyusun kalender konten, membuat unggahan, membalas pesan pelanggan, melaporkan kinerja bulanan',
              ],
              [
                'Spesifikasi jabatan',
                'Minimal D3 semua jurusan, mahir desain grafis dasar, komunikatif, terbiasa membaca data analitik',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Rekrutmen',
          paragraf: [
            'Rekrutmen adalah proses menarik pelamar yang memenuhi syarat sebanyak mungkin agar perusahaan dapat memilih yang terbaik. Sumbernya dapat internal, yaitu promosi atau mutasi karyawan yang sudah ada, atau eksternal, yaitu pelamar dari luar perusahaan melalui situs lowongan, media sosial, bursa kerja kampus, rekomendasi karyawan, atau perusahaan penyalur.',
            'Iklan lowongan yang baik menyebutkan tugas utama, syarat yang benar-benar wajib, lokasi, cara melamar, dan batas waktu. Syarat yang berlebihan, misalnya batas usia atau penampilan yang tidak berkaitan dengan pekerjaan, justru mempersempit pilihan dan dapat bersifat diskriminatif. Biaya per perekrutan dan lama waktu mengisi lowongan dapat dipakai untuk menilai sumber rekrutmen mana yang paling efektif.',
          ],
          tabel: TabelMateri(
            kolom: ['Sumber', 'Kelebihan', 'Kekurangan'],
            baris: [
              [
                'Internal',
                'Cepat, murah, memotivasi karyawan',
                'Pilihan terbatas, ide baru kurang',
              ],
              [
                'Eksternal',
                'Pilihan luas, membawa keahlian baru',
                'Lebih mahal dan butuh waktu adaptasi',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Tahapan Seleksi',
          paragraf: [
            'Seleksi adalah proses memilih pelamar yang paling sesuai dengan spesifikasi jabatan. Tahapan umumnya adalah penyaringan berkas, tes (kemampuan dasar, keterampilan teknis, atau psikotes), wawancara, pemeriksaan referensi, tes kesehatan bila diperlukan, lalu keputusan dan penawaran kerja.',
            'Setiap alat seleksi harus valid, yaitu benar-benar memprediksi kinerja di pekerjaan, dan reliabel, yaitu memberi hasil konsisten. Tes praktik yang mirip pekerjaan sebenarnya, misalnya meminta calon staf media sosial membuat satu desain unggahan dalam 30 menit, biasanya lebih valid daripada sekadar menilai kesan dalam percakapan.',
            'Seluruh pelamar sebaiknya melalui tahapan dan kriteria penilaian yang sama agar proses adil dan dapat dipertanggungjawabkan.',
          ],
        ),
        BagianMateri(
          judul: 'Wawancara Terstruktur',
          paragraf: [
            'Wawancara tidak terstruktur, yang pertanyaannya mengalir begitu saja, mudah dipengaruhi bias seperti kesan pertama dan kemiripan latar belakang. Wawancara terstruktur memakai daftar pertanyaan yang sama untuk semua pelamar dan skala penilaian yang jelas, sehingga hasilnya lebih dapat dibandingkan.',
            'Pertanyaan perilaku meminta pelamar menceritakan pengalaman nyata, karena perilaku masa lalu adalah prediktor yang baik bagi perilaku masa depan. Jawaban dinilai dengan kerangka STAR: Situation (situasinya), Task (tugas yang harus diselesaikan), Action (tindakan yang ia ambil), dan Result (hasilnya). Jawaban yang hanya berisi pendapat umum tanpa contoh tindakan nyata mendapat skor rendah.',
          ],
          contoh: ContohSoal(
            soal: 'Susun satu pertanyaan perilaku untuk menilai kemampuan bekerja di bawah tekanan, beserta ciri jawaban yang baik.',
            pembahasan:
                'Pertanyaan: "Ceritakan saat Anda harus menyelesaikan beberapa tugas dengan tenggat yang sama. Apa yang Anda lakukan?"\n'
                'Jawaban baik memuat situasi yang jelas, tugas yang harus diselesaikan, tindakan konkret (misalnya membuat skala prioritas dan berkomunikasi dengan atasan), serta hasil yang terukur.',
          ),
        ),
      ],
      ringkasan: [
        'Analisis jabatan menghasilkan deskripsi jabatan dan spesifikasi jabatan.',
        'Rekrutmen internal cepat dan murah; eksternal memberi pilihan lebih luas.',
        'Alat seleksi harus valid dan reliabel, dengan kriteria yang sama untuk semua pelamar.',
        'Wawancara terstruktur dengan pertanyaan perilaku dinilai memakai kerangka STAR.',
      ],
    ),

    // ---------------- Manajemen Strategik ----------------
    Materi(
      id: 'm-mn402',
      judul: 'Analisis SWOT dan Matriks TOWS',
      mataKuliah: 'Manajemen Strategik',
      prodi: KurikulumData.mn,
      format: 'PPT',
      halaman: 14,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Proses Manajemen Strategik',
          paragraf: [
            'Manajemen strategik adalah proses merumuskan, menerapkan, dan mengevaluasi keputusan jangka panjang agar organisasi mencapai tujuannya. Prosesnya dimulai dari visi (gambaran masa depan yang ingin dicapai) dan misi (alasan keberadaan organisasi serta cara mencapainya), lalu dilanjutkan analisis lingkungan, perumusan strategi, implementasi, dan evaluasi.',
            'Analisis lingkungan dibagi dua. Lingkungan internal mencakup sumber daya dan kemampuan perusahaan, seperti keuangan, sumber daya manusia, teknologi, dan merek. Lingkungan eksternal mencakup faktor di luar kendali perusahaan, seperti kondisi ekonomi, regulasi, perubahan selera konsumen, teknologi baru, dan pesaing. Alat seperti analisis PESTEL membantu memetakan faktor eksternal secara sistematis.',
            'Hasil analisis kedua lingkungan inilah yang dirangkum dalam SWOT.',
          ],
        ),
        BagianMateri(
          judul: 'Menyusun SWOT',
          paragraf: [
            'SWOT merangkum kekuatan (strengths) dan kelemahan (weaknesses) yang berasal dari dalam perusahaan, serta peluang (opportunities) dan ancaman (threats) yang berasal dari luar. Kesalahan paling umum adalah menempatkan faktor di kotak yang salah, misalnya menulis "persaingan ketat" sebagai kelemahan, padahal itu ancaman eksternal.',
            'Setiap poin sebaiknya spesifik dan didukung data, bukan kata umum. "Pelayanan baik" kurang berguna; "rating pelanggan 4,8 dari 1.200 ulasan" jauh lebih kuat. Kekuatan juga sebaiknya dibandingkan dengan pesaing: sesuatu yang dimiliki semua pesaing bukanlah kekuatan yang membedakan. Batasi setiap kotak pada tiga sampai lima poin terpenting agar analisis tetap fokus dan mudah diturunkan menjadi strategi.',
          ],
          tabel: TabelMateri(
            kolom: ['Faktor', 'Contoh kedai kopi dekat kampus'],
            baris: [
              [
                'Kekuatan (S)',
                'Lokasi 50 m dari gedung kuliah, harga terjangkau',
              ],
              [
                'Kelemahan (W)',
                'Tempat duduk hanya 20 kursi, belum ada aplikasi pesan',
              ],
              ['Peluang (O)', 'Mahasiswa baru bertambah, tren belajar di kafe'],
              ['Ancaman (T)', 'Jaringan kopi besar akan buka di dekat kampus'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Matriks TOWS',
          paragraf: [
            'SWOT baru bermanfaat bila diturunkan menjadi strategi. Matriks TOWS memasangkan faktor internal dan eksternal sehingga menghasilkan empat jenis strategi. Strategi SO memakai kekuatan untuk meraih peluang. Strategi WO memperbaiki kelemahan dengan memanfaatkan peluang. Strategi ST memakai kekuatan untuk menghadapi ancaman. Strategi WT meminimalkan kelemahan sekaligus menghindari ancaman.',
            'Setiap strategi harus menyebut faktor yang dipasangkan, misalnya S1–O2, agar alasannya dapat ditelusuri. Dari daftar strategi tersebut, manajemen memilih beberapa yang paling realistis berdasarkan sumber daya dan dampaknya. Strategi yang baik juga harus dapat diukur keberhasilannya, misalnya target jumlah pelanggan langganan dalam tiga bulan.',
          ],
          tabel: TabelMateri(
            kolom: ['Strategi', 'Contoh'],
            baris: [
              [
                'SO',
                'Paket langganan kopi khusus mahasiswa baru (lokasi + jumlah mahasiswa baru)',
              ],
              [
                'WO',
                'Bekerja sama dengan aplikasi pesan antar agar kapasitas kursi tidak membatasi penjualan',
              ],
              [
                'ST',
                'Program loyalitas dan menu khas lokal yang sulit ditiru jaringan besar',
              ],
              [
                'WT',
                'Menata ulang ruang agar muat lebih banyak kursi sebelum pesaing buka',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Memilih dan Mengevaluasi Strategi',
          paragraf: [
            'Tidak semua strategi TOWS dapat dijalankan sekaligus. Strategi dipilih dengan mempertimbangkan kesesuaian dengan visi dan misi, kebutuhan biaya, waktu pelaksanaan, risiko, dan dampaknya terhadap keunggulan bersaing. Alat seperti matriks IFE dan EFE memberi bobot dan skor pada setiap faktor sehingga prioritas tidak hanya berdasarkan perasaan.',
            'Strategi yang terpilih diterjemahkan menjadi sasaran, program kerja, anggaran, dan indikator kinerja. Evaluasi dilakukan berkala: apakah faktor lingkungan berubah, apakah sasaran tercapai, dan apakah strategi perlu disesuaikan. SWOT bukan dokumen sekali jadi, karena peluang dan ancaman dapat berubah cepat, misalnya ketika pesaing baru benar-benar membuka cabang.',
          ],
          contoh: ContohSoal(
            soal: 'Faktor "jaringan kopi besar akan buka di dekat kampus" ditulis seorang mahasiswa sebagai kelemahan. Apakah tepat? Strategi apa yang dapat diturunkan?',
            pembahasan:
                'Tidak tepat. Faktor itu berasal dari luar perusahaan, jadi termasuk ancaman (T).\n'
                'Strategi ST: memakai kekuatan harga terjangkau dan kedekatan dengan pelanggan untuk program loyalitas sebelum pesaing buka.\n'
                'Strategi WT: memperbaiki keterbatasan kursi agar pelanggan tidak berpindah.',
          ),
        ),
      ],
      ringkasan: [
        'Manajemen strategik: visi dan misi, analisis lingkungan, perumusan, implementasi, evaluasi.',
        'S dan W berasal dari dalam; O dan T berasal dari luar organisasi.',
        'Matriks TOWS menurunkan strategi SO, WO, ST, dan WT.',
        'Pilih strategi dengan kriteria jelas dan evaluasi secara berkala.',
      ],
    ),

    // ---------------- Riset Operasi ----------------
    Materi(
      id: 'm-mn401',
      judul: 'Program Linear: Metode Grafik dan Simpleks',
      mataKuliah: 'Riset Operasi',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Merumuskan Model',
          paragraf: [
            'Program linear adalah teknik matematis untuk mengalokasikan sumber daya terbatas agar mencapai hasil terbaik, misalnya laba maksimum atau biaya minimum. Model terdiri atas tiga bagian: variabel keputusan (apa yang diputuskan), fungsi tujuan (apa yang dimaksimumkan atau diminimumkan), dan kendala (batasan sumber daya), ditambah syarat nonnegatif.',
            'Contoh yang dipakai sepanjang materi: sebuah usaha membuat meja (x) dan kursi (y). Laba per meja Rp 40 ribu dan per kursi Rp 30 ribu. Setiap meja memerlukan 2 jam mesin dan setiap kursi 1 jam mesin, dengan kapasitas 100 jam mesin per minggu. Setiap produk memerlukan 1 jam tenaga kerja, dengan kapasitas 80 jam per minggu.',
            'Langkah merumuskan yang rapi: tulis definisi variabel lengkap dengan satuannya, lalu terjemahkan setiap kalimat soal menjadi satu persamaan atau pertidaksamaan.',
          ],
          rumus: [
            'Maksimumkan Z = 40x + 30y (ribu rupiah)',
            'Kendala mesin: 2x + y ≤ 100',
            'Kendala tenaga kerja: x + y ≤ 80',
            'x ≥ 0, y ≥ 0',
          ],
        ),
        BagianMateri(
          judul: 'Metode Grafik',
          paragraf: [
            'Untuk dua variabel, solusi dapat dicari dengan grafik. Gambar setiap kendala sebagai garis, misalnya 2x + y = 100 melalui titik (50, 0) dan (0, 100), lalu arsir daerah yang memenuhi pertidaksamaan. Irisan semua daerah adalah daerah layak (feasible region).',
            'Teorema dasar program linear menyatakan bahwa solusi optimal, bila ada, selalu berada di salah satu titik sudut daerah layak. Karena itu, cukup hitung nilai Z di setiap titik sudut dan pilih yang terbesar untuk kasus maksimasi. Cara lain adalah menggeser garis selidik 40x + 30y = k menjauhi titik asal sampai menyentuh titik terakhir daerah layak.',
            'Titik potong dua kendala dicari dengan eliminasi: dari 2x + y = 100 dan x + y = 80, dikurangkan menghasilkan x = 20, lalu y = 60.',
          ],
          tabel: TabelMateri(
            kolom: ['Titik sudut', 'Z = 40x + 30y'],
            baris: [
              ['(0, 0)', '0'],
              ['(50, 0)', '2.000'],
              ['(20, 60)', '2.600 (maksimum)'],
              ['(0, 80)', '2.400'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Metode Simpleks',
          paragraf: [
            'Metode grafik tidak praktis untuk lebih dari dua variabel. Metode simpleks menyelesaikannya secara aljabar dengan berpindah dari satu titik sudut ke titik sudut lain yang lebih baik sampai tidak ada perbaikan lagi. Langkah pertama adalah mengubah setiap kendala ≤ menjadi persamaan dengan menambahkan variabel slack yang menyatakan sumber daya tidak terpakai: 2x + y + s1 = 100 dan x + y + s2 = 80.',
            'Pada setiap iterasi, pilih kolom kunci dengan nilai paling negatif di baris Z (variabel yang masuk basis), lalu pilih baris kunci dengan rasio RHS terhadap kolom kunci yang terkecil dan positif (variabel yang keluar). Lakukan operasi baris sampai kolom kunci menjadi kolom satuan. Iterasi berhenti ketika tidak ada lagi nilai negatif di baris Z.',
            'Pada contoh ini, x masuk lebih dulu (koefisien −40) dan s1 keluar (rasio 100/2 = 50 lebih kecil dari 80/1). Setelah dua iterasi diperoleh x = 20, y = 60, dan Z = 2.600, sama dengan hasil metode grafik.',
          ],
          tabel: TabelMateri(
            kolom: ['Basis', 'x', 'y', 's1', 's2', 'RHS'],
            baris: [
              ['s1', '2', '1', '1', '0', '100'],
              ['s2', '1', '1', '0', '1', '80'],
              ['Z', '−40', '−30', '0', '0', '0'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Interpretasi dan Harga Bayangan',
          paragraf: [
            'Solusi optimal berarti usaha sebaiknya membuat 20 meja dan 60 kursi per minggu dengan laba Rp 2,6 juta. Pada titik ini kedua kendala terpakai penuh: jam mesin 2(20) + 60 = 100 dan jam kerja 20 + 60 = 80, sehingga kedua variabel slack bernilai nol. Kendala yang terpakai penuh disebut kendala mengikat (binding).',
            'Harga bayangan (shadow price) menunjukkan tambahan laba bila kapasitas satu sumber daya ditambah satu satuan. Nilainya terbaca di baris Z tabel simpleks akhir pada kolom slack, atau dihitung dari sistem 2u1 + u2 = 40 dan u1 + u2 = 30. Informasi ini membantu manajer memutuskan sumber daya mana yang paling layak ditambah, misalnya apakah lembur karyawan sepadan dengan biayanya.',
          ],
          contoh: ContohSoal(
            soal: 'Hitung harga bayangan jam mesin (u1) dan jam tenaga kerja (u2). Apakah layak membayar lembur Rp 15 ribu per jam?',
            pembahasan:
                'Dari 2u1 + u2 = 40 dan u1 + u2 = 30: u1 = 10 dan u2 = 20 (ribu rupiah).\n'
                'Cek: 100(10) + 80(20) = 2.600 = Z optimal.\n'
                'Satu jam kerja tambahan menambah laba Rp 20 ribu, lebih besar daripada biaya lembur Rp 15 ribu, jadi lembur layak (selama harga bayangan masih berlaku).',
          ),
        ),
      ],
      ringkasan: [
        'Model program linear: variabel keputusan, fungsi tujuan, kendala, dan syarat nonnegatif.',
        'Solusi optimal berada di titik sudut daerah layak.',
        'Simpleks memakai variabel slack dan memilih kolom kunci dari nilai Z paling negatif.',
        'Harga bayangan menunjukkan nilai tambahan satu satuan sumber daya.',
      ],
    ),
  ];
}
