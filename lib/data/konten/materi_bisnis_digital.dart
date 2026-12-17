import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Bisnis Digital yang punya sirkel (6-E4).
class MateriBisnisDigital {
  MateriBisnisDigital._();

  static const daftar = <Materi>[
    // ---------------- Pengantar Bisnis Digital ----------------
    Materi(
      id: 'm-bd101',
      judul: 'Model Bisnis Digital: Marketplace, Langganan, dan Freemium',
      mataKuliah: 'Pengantar Bisnis Digital',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Business Model Canvas',
          paragraf: [
            'Model bisnis menjelaskan bagaimana sebuah usaha menciptakan, menyampaikan, dan menangkap nilai. Business Model Canvas menyusunnya dalam sembilan blok sehingga seluruh model terlihat dalam satu halaman. Bagian kanan kanvas membahas sisi pelanggan dan pendapatan, sedangkan bagian kiri membahas sisi operasional dan biaya.',
            'Kanvas berguna untuk membandingkan beberapa alternatif model dengan cepat. Mulailah dari segmen pelanggan dan proposisi nilai, karena keduanya menentukan isi blok lainnya. Bila satu blok diubah, misalnya saluran penjualan pindah dari toko fisik ke aplikasi, periksa dampaknya pada aktivitas, sumber daya, dan struktur biaya.',
            'Pada bisnis digital, banyak blok berbentuk perangkat lunak dan data, sehingga biaya melayani pelanggan tambahan bisa sangat kecil. Inilah yang memungkinkan bisnis digital tumbuh cepat.',
          ],
          tabel: TabelMateri(
            kolom: ['Blok', 'Pertanyaan kunci'],
            baris: [
              ['Segmen pelanggan', 'Untuk siapa nilai diciptakan?'],
              ['Proposisi nilai', 'Masalah apa yang diselesaikan?'],
              ['Saluran', 'Bagaimana nilai sampai ke pelanggan?'],
              ['Hubungan pelanggan', 'Bagaimana pelanggan dipertahankan?'],
              ['Arus pendapatan', 'Dari mana uang masuk?'],
              [
                'Sumber daya, aktivitas, mitra utama',
                'Apa yang dibutuhkan untuk menjalankannya?',
              ],
              ['Struktur biaya', 'Biaya terbesar apa saja?'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Marketplace dan Efek Jaringan',
          paragraf: [
            'Marketplace adalah platform dua sisi yang mempertemukan penjual dan pembeli. Platform tidak memiliki barang yang dijual; pendapatannya berasal dari komisi transaksi, biaya iklan penjual, atau layanan tambahan seperti logistik dan pembayaran. Persentase pendapatan platform dari nilai transaksi disebut take rate.',
            'Kekuatan marketplace adalah efek jaringan: makin banyak pembeli, makin menarik bagi penjual, dan makin banyak penjual, makin lengkap pilihan bagi pembeli. Tantangannya adalah masalah ayam dan telur di awal, karena kedua sisi menunggu sisi lainnya ramai lebih dulu. Banyak platform mengatasinya dengan subsidi, misalnya gratis ongkos kirim, atau dengan fokus pada satu kota atau satu kategori produk lebih dulu.',
          ],
          rumus: ['Pendapatan platform = GMV × take rate'],
          contoh: ContohSoal(
            soal: 'Nilai transaksi kotor (GMV) sebuah marketplace bulan ini Rp 2 miliar dengan take rate 5%. Berapa pendapatannya?',
            pembahasan:
                'Pendapatan = Rp 2.000.000.000 × 5% = Rp 100.000.000.\n'
                'GMV bukan pendapatan perusahaan; sebagian besar uang itu milik penjual.',
          ),
        ),
        BagianMateri(
          judul: 'Langganan dan Freemium',
          paragraf: [
            'Model langganan menarik biaya berkala, misalnya bulanan, untuk akses produk. Keunggulannya adalah pendapatan berulang yang mudah diperkirakan. Musuh utamanya adalah churn, yaitu persentase pelanggan yang berhenti berlangganan setiap periode. Churn 5% per bulan berarti rata-rata pelanggan bertahan sekitar 1/0,05 = 20 bulan.',
            'Freemium menawarkan versi dasar secara gratis dan fitur premium berbayar. Pengguna gratis menjadi saluran pemasaran yang murah, tetapi hanya sebagian kecil yang menjadi pelanggan berbayar. Tingkat konversi freemium yang umum hanya beberapa persen, sehingga model ini membutuhkan basis pengguna yang besar dan biaya melayani pengguna gratis yang rendah.',
            'Batas antara fitur gratis dan berbayar harus dirancang hati-hati: cukup berguna agar orang mau memakai, tetapi menyisakan alasan kuat untuk membayar.',
          ],
          contoh: ContohSoal(
            soal: 'Aplikasi belajar memiliki 10.000 pengguna gratis. Konversi ke premium 3% dengan harga Rp 50.000 per bulan. Berapa pendapatan bulanan berulangnya?',
            pembahasan:
                'Pelanggan premium = 10.000 × 3% = 300 orang.\n'
                'Pendapatan = 300 × Rp 50.000 = Rp 15.000.000 per bulan.',
          ),
        ),
        BagianMateri(
          judul: 'Unit Economics: CAC dan LTV',
          paragraf: [
            'Pertumbuhan pengguna belum tentu berarti bisnis sehat. Unit economics membandingkan biaya mendapatkan satu pelanggan (Customer Acquisition Cost, CAC) dengan nilai yang dihasilkan pelanggan itu selama menjadi pelanggan (Lifetime Value, LTV). CAC dihitung dari total biaya pemasaran dan penjualan dibagi jumlah pelanggan baru pada periode yang sama.',
            'Aturan praktis yang sering dipakai investor adalah LTV minimal tiga kali CAC. Bila LTV lebih kecil daripada CAC, setiap pelanggan baru justru menambah kerugian, sehingga mempercepat pertumbuhan hanya mempercepat kerugian. Perbaikan dapat dilakukan dengan menurunkan churn, menaikkan harga atau margin, atau mencari saluran akuisisi yang lebih murah. Hitung juga waktu balik modal CAC, yaitu berapa bulan margin pelanggan menutup biaya akuisisinya.',
          ],
          rumus: [
            'LTV = ARPU × margin kotor × (1 / churn)',
            'Rasio sehat: LTV / CAC ≥ 3',
          ],
          contoh: ContohSoal(
            soal: 'ARPU Rp 50.000 per bulan, margin kotor 80%, churn 5% per bulan, dan CAC Rp 200.000. Apakah sehat?',
            pembahasan:
                'Umur rata-rata = 1 / 0,05 = 20 bulan.\n'
                'LTV = 50.000 × 0,8 × 20 = Rp 800.000.\n'
                'LTV / CAC = 800.000 / 200.000 = 4 ≥ 3, jadi tergolong sehat.',
          ),
        ),
      ],
      ringkasan: [
        'Business Model Canvas merangkum model bisnis dalam sembilan blok.',
        'Marketplace hidup dari efek jaringan; pendapatannya GMV × take rate.',
        'Langganan bergantung pada churn; freemium bergantung pada konversi.',
        'Bisnis sehat bila LTV minimal tiga kali CAC.',
      ],
    ),

    // ---------------- Pemasaran Digital ----------------
    Materi(
      id: 'm-bd202',
      judul: 'Strategi Konten Media Sosial',
      mataKuliah: 'Pemasaran Digital',
      prodi: KurikulumData.bd,
      format: 'PPT',
      halaman: 14,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Tujuan, Persona, dan Corong Pemasaran',
          paragraf: [
            'Strategi konten dimulai dari tujuan bisnis, bukan dari ide unggahan. Tujuan yang baik bersifat spesifik dan terukur, misalnya menambah 200 pesanan dari Instagram dalam tiga bulan. Setelah itu tentukan persona, yaitu gambaran rinci calon pelanggan: usia, kebiasaan, masalah yang dihadapi, dan platform yang paling sering dibuka.',
            'Pelanggan biasanya melewati corong pemasaran: kesadaran (mengenal merek), pertimbangan (membandingkan pilihan), dan konversi (membeli), lalu loyalitas (membeli lagi dan merekomendasikan). Setiap tahap membutuhkan konten berbeda. Video singkat yang menghibur cocok untuk kesadaran, ulasan dan perbandingan produk untuk pertimbangan, dan promo terbatas untuk konversi.',
            'Konten yang tidak terhubung dengan tahap corong mana pun biasanya hanya ramai sesaat tanpa berdampak pada penjualan.',
          ],
        ),
        BagianMateri(
          judul: 'Pilar Konten',
          paragraf: [
            'Pilar konten adalah tiga sampai lima tema utama yang terus diulang agar akun konsisten dan mudah dikenali. Untuk usaha kecil, pilar yang umum adalah edukasi, hiburan, promosi, dan interaksi. Setiap ide unggahan baru harus bisa dimasukkan ke salah satu pilar; bila tidak, ide itu kemungkinan tidak relevan bagi audiens.',
            'Banyak pemasar memakai aturan 80/20: sekitar 80% konten memberi nilai bagi audiens (informasi, hiburan, inspirasi) dan hanya sekitar 20% yang berisi ajakan membeli secara langsung. Akun yang hanya berisi promosi cenderung diabaikan dan pertumbuhannya lambat.',
            'Proporsi pilar boleh disesuaikan dengan tujuan. Saat merek baru diluncurkan, porsi hiburan dan edukasi diperbanyak untuk membangun kesadaran; saat promosi besar, porsi konten promosi boleh naik sementara. Yang penting, setiap konten tetap terasa berguna bagi persona yang dituju.',
          ],
          tabel: TabelMateri(
            kolom: ['Pilar', 'Contoh untuk usaha kopi kampus'],
            baris: [
              ['Edukasi', 'Perbedaan arabika dan robusta'],
              ['Hiburan', 'Video lucu suasana ujian di kedai'],
              ['Promosi', 'Paket hemat begadang saat UAS'],
              ['Interaksi', 'Polling menu baru minggu depan'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menyusun Kalender Konten',
          paragraf: [
            'Kalender konten merencanakan apa yang diunggah, kapan, di platform mana, dan oleh siapa. Dengan kalender, tim tidak panik mencari ide setiap hari dan proporsi pilar tetap seimbang. Kalender juga memudahkan menyiapkan konten untuk momen penting, seperti awal semester, Ramadan, atau hari belanja daring nasional.',
            'Frekuensi yang realistis lebih penting daripada frekuensi tinggi yang tidak bisa dipertahankan. Tiga unggahan berkualitas per minggu lebih baik daripada unggahan harian yang asal jadi. Setelah satu bulan, lihat data jam aktif audiens dan sesuaikan jadwal unggahan.',
            'Sisakan juga ruang untuk konten spontan yang mengikuti tren atau peristiwa terkini, karena konten seperti ini sering mendapat jangkauan besar. Simpan semua ide yang belum terpakai di bank ide agar mudah diambil saat kalender kosong.',
          ],
          tabel: TabelMateri(
            kolom: ['Hari', 'Pilar', 'Format', 'Ide'],
            baris: [
              ['Senin', 'Edukasi', 'Carousel', '3 cara menyeduh kopi di kos'],
              [
                'Rabu',
                'Hiburan',
                'Video pendek',
                'Ekspresi mahasiswa saat kopi habis',
              ],
              [
                'Jumat',
                'Promosi',
                'Foto + teks',
                'Diskon 20% khusus akhir pekan',
              ],
              ['Minggu', 'Interaksi', 'Story polling', 'Pilih rasa baru'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Mengukur Kinerja Konten',
          paragraf: [
            'Jangkauan (reach) adalah jumlah akun unik yang melihat konten, sedangkan tayangan (impression) adalah jumlah total konten ditampilkan, termasuk tayangan berulang. Engagement rate menunjukkan seberapa banyak orang yang melihat konten benar-benar berinteraksi. Untuk konten yang mengarahkan ke toko, ukur juga click-through rate (CTR) dan jumlah pesanan.',
            'Bandingkan kinerja antar-pilar dan antar-format, bukan hanya per unggahan. Bila carousel edukasi selalu memiliki engagement rate tertinggi, perbanyak format itu. Hindari terpaku pada jumlah pengikut; pengikut yang tidak pernah berinteraksi atau membeli tidak membantu tujuan bisnis.',
            'Lakukan evaluasi rutin, misalnya setiap akhir bulan: konten mana yang paling banyak disimpan atau dibagikan, pada jam berapa audiens paling aktif, dan format apa yang paling banyak mengarahkan ke pesanan. Hasil evaluasi menjadi dasar kalender bulan berikutnya.',
          ],
          rumus: [
            'Engagement rate = (suka + komentar + bagikan + simpan) / reach × 100%',
            'CTR = klik / tayangan × 100%',
          ],
          contoh: ContohSoal(
            soal: 'Sebuah carousel menjangkau 5.000 akun dengan 280 suka, 30 komentar, 15 bagikan, dan 25 simpan. Berapa engagement rate-nya?',
            pembahasan:
                'Total interaksi = 280 + 30 + 15 + 25 = 350.\n'
                'Engagement rate = 350 / 5.000 × 100% = 7%.',
          ),
        ),
      ],
      ringkasan: [
        'Mulai dari tujuan terukur dan persona, lalu petakan konten ke corong pemasaran.',
        'Gunakan 3–5 pilar konten dan aturan 80/20.',
        'Kalender konten menjaga konsistensi dan keseimbangan pilar.',
        'Ukur reach, engagement rate, CTR, dan pesanan; bukan hanya jumlah pengikut.',
      ],
    ),

    // ---------------- Matematika Bisnis ----------------
    Materi(
      id: 'm-bd102',
      judul: 'Bunga Majemuk dan Anuitas',
      mataKuliah: 'Matematika Bisnis',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Bunga Tunggal dan Bunga Majemuk',
          paragraf: [
            'Pada bunga tunggal, bunga dihitung hanya dari modal awal (pokok), sehingga besar bunga setiap periode selalu sama. Pada bunga majemuk, bunga periode sebelumnya ditambahkan ke pokok dan ikut berbunga pada periode berikutnya. Itulah sebabnya bunga majemuk sering disebut "bunga berbunga".',
            'Untuk jangka pendek perbedaannya kecil, tetapi untuk jangka panjang selisihnya sangat besar. Tabungan, deposito, dan sebagian besar pinjaman memakai bunga majemuk. Memahami rumus ini membantu membandingkan produk keuangan secara adil, bukan hanya dari angka suku bunga yang diiklankan.',
            'Dalam rumus, P adalah pokok, r atau i adalah suku bunga per periode dalam bentuk desimal, t atau n adalah banyak periode, dan F adalah nilai akhir.',
          ],
          rumus: [
            'Bunga tunggal: F = P · (1 + r · t)',
            'Bunga majemuk: F = P · (1 + i)ⁿ',
          ],
          contoh: ContohSoal(
            soal: 'Uang Rp 10.000.000 disimpan 3 tahun dengan bunga 6% per tahun. Bandingkan nilai akhirnya dengan bunga tunggal dan bunga majemuk tahunan.',
            pembahasan:
                'Tunggal: F = 10.000.000 × (1 + 0,06 × 3) = Rp 11.800.000.\n'
                'Majemuk: F = 10.000.000 × 1,06³ = 10.000.000 × 1,191016 = Rp 11.910.160.\n'
                'Selisihnya Rp 110.160 dan akan terus membesar bila jangka waktunya lebih lama.',
          ),
        ),
        BagianMateri(
          judul: 'Frekuensi Pemajemukan dan Bunga Efektif',
          paragraf: [
            'Suku bunga biasanya disebut per tahun (nominal), tetapi pemajemukan bisa terjadi bulanan, triwulanan, atau harian. Bila suku bunga nominal r dimajemukkan m kali setahun, suku bunga per periode adalah r/m dan banyak periode dalam t tahun adalah m · t.',
            'Makin sering pemajemukan, makin besar bunga yang sebenarnya diterima atau dibayar. Bunga efektif tahunan menunjukkan suku bunga setara bila dimajemukkan sekali setahun. Angka inilah yang adil dipakai untuk membandingkan dua produk dengan frekuensi pemajemukan berbeda, misalnya pinjaman 12% per tahun dimajemukkan bulanan dibanding 12,5% per tahun dimajemukkan tahunan. Di Indonesia, informasi ini biasanya tercantum di lembar ringkasan produk yang wajib diberikan bank atau lembaga keuangan.',
          ],
          rumus: ['i = r / m ;  n = m · t', 'Bunga efektif = (1 + r/m)^m − 1'],
          contoh: ContohSoal(
            soal: 'Berapa bunga efektif tahunan dari bunga nominal 12% per tahun yang dimajemukkan bulanan?',
            pembahasan:
                'i = 12% / 12 = 1% per bulan.\n'
                'Bunga efektif = 1,01¹² − 1 = 1,126825 − 1 ≈ 12,68% per tahun.\n'
                'Jadi pinjaman ini sedikit lebih mahal daripada 12,5% yang dimajemukkan tahunan.',
          ),
        ),
        BagianMateri(
          judul: 'Nilai Sekarang',
          paragraf: [
            'Nilai sekarang (present value) menjawab pertanyaan sebaliknya: berapa uang yang harus disimpan hari ini agar mencapai jumlah tertentu di masa depan? Rumusnya diperoleh dengan membalik rumus bunga majemuk. Proses ini disebut diskonto, dan suku bunganya disebut tingkat diskonto.',
            'Konsep ini menjadi dasar banyak keputusan bisnis. Uang Rp 1 juta yang diterima tahun depan bernilai lebih kecil daripada Rp 1 juta hari ini, karena uang hari ini bisa diinvestasikan dan menghasilkan bunga. Karena itu, arus kas dari proyek yang berbeda waktu harus dibawa ke nilai sekarang sebelum dibandingkan. Makin tinggi tingkat diskonto atau makin jauh waktunya, makin kecil nilai sekarang dari uang yang sama.',
          ],
          rumus: ['P = F / (1 + i)ⁿ'],
          contoh: ContohSoal(
            soal: 'Kamu membutuhkan Rp 20.000.000 empat tahun lagi untuk modal usaha. Dengan bunga majemuk 8% per tahun, berapa yang harus disimpan sekarang?',
            pembahasan:
                '1,08⁴ = 1,360489.\n'
                'P = 20.000.000 / 1,360489 ≈ Rp 14.700.597.',
          ),
        ),
        BagianMateri(
          judul: 'Anuitas dan Tabel Angsuran',
          paragraf: [
            'Anuitas adalah rangkaian pembayaran dengan jumlah sama pada setiap periode, seperti cicilan kredit motor atau KPR. Setiap angsuran terdiri atas dua bagian: bunga atas sisa pinjaman dan pelunasan pokok. Di awal masa kredit, porsi bunga besar dan porsi pokok kecil; seiring sisa pinjaman berkurang, porsi pokok makin besar.',
            'Tabel angsuran memperlihatkan pembagian ini setiap periode. Bunga dihitung dari sisa pinjaman dikali suku bunga per periode, pokok yang dibayar adalah angsuran dikurangi bunga, dan sisa pinjaman berkurang sebesar pokok yang dibayar.',
            'Tabel angsuran juga menunjukkan mengapa pelunasan dipercepat menguntungkan: membayar sebagian pokok lebih awal mengurangi sisa pinjaman, sehingga bunga periode-periode berikutnya ikut mengecil. Sebelum melunasi lebih cepat, periksa apakah lembaga keuangan mengenakan penalti pelunasan.',
          ],
          rumus: ['A = P · i / [1 − (1 + i)^(−n)]'],
          tabel: TabelMateri(
            kolom: ['Bulan', 'Angsuran', 'Bunga', 'Pokok', 'Sisa pinjaman'],
            baris: [
              ['0', '–', '–', '–', '12.000.000'],
              ['1', '1.066.185', '120.000', '946.185', '11.053.815'],
              ['2', '1.066.185', '110.538', '955.647', '10.098.168'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Pinjaman Rp 12.000.000 dengan bunga 1% per bulan dilunasi dalam 12 kali angsuran tetap. Berapa angsuran per bulan dan total bunganya?',
            pembahasan:
                '(1,01)^(−12) = 0,887449, sehingga 1 − 0,887449 = 0,112551.\n'
                'A = 12.000.000 × 0,01 / 0,112551 ≈ Rp 1.066.185.\n'
                'Total dibayar = 12 × 1.066.185 = Rp 12.794.220; total bunga = Rp 794.220.',
          ),
        ),
      ],
      ringkasan: [
        'Bunga majemuk: F = P(1 + i)ⁿ; selisihnya dengan bunga tunggal membesar seiring waktu.',
        'Bandingkan produk keuangan dengan bunga efektif, bukan bunga nominal.',
        'Nilai sekarang P = F/(1 + i)ⁿ dipakai untuk membandingkan arus kas berbeda waktu.',
        'Angsuran anuitas tetap; porsi bunga mengecil dan porsi pokok membesar.',
      ],
    ),

    // ---------------- Statistika Bisnis ----------------
    Materi(
      id: 'm-bd201',
      judul: 'Ukuran Pemusatan dan Penyebaran Data',
      mataKuliah: 'Statistika Bisnis',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Rata-rata, Median, dan Modus',
          paragraf: [
            'Ukuran pemusatan meringkas sekumpulan data menjadi satu nilai yang mewakili. Rata-rata (mean) adalah jumlah semua data dibagi banyak data. Median adalah nilai tengah setelah data diurutkan; bila banyak data genap, median adalah rata-rata dua nilai tengah. Modus adalah nilai yang paling sering muncul, dan satu kumpulan data bisa memiliki lebih dari satu modus atau tidak memiliki modus sama sekali.',
            'Sepanjang materi ini dipakai data penjualan harian sebuah kedai selama seminggu (dalam porsi): 12, 15, 11, 15, 18, 14, 13. Jumlahnya 98 dengan n = 7, sehingga rata-ratanya 14. Setelah diurutkan menjadi 11, 12, 13, 14, 15, 15, 18, nilai keempat adalah 14 sehingga median = 14. Nilai 15 muncul dua kali, sehingga modus = 15.',
          ],
          rumus: ['x̄ = Σx / n'],
        ),
        BagianMateri(
          judul: 'Memilih Ukuran Pemusatan',
          paragraf: [
            'Rata-rata memakai semua data, tetapi sangat terpengaruh nilai ekstrem (pencilan). Bila gaji sembilan karyawan sebuah usaha Rp 5 juta dan gaji pemiliknya Rp 55 juta, rata-ratanya Rp 10 juta, padahal tidak ada karyawan yang bergaji sebesar itu. Median tetap Rp 5 juta dan lebih jujur menggambarkan gaji pada umumnya.',
            'Karena itu, laporan pendapatan, harga rumah, dan data lain yang sebarannya miring biasanya memakai median. Modus cocok untuk data kategori, misalnya ukuran baju yang paling laku atau metode pembayaran yang paling sering dipakai, karena data kategori tidak bisa dirata-rata.',
            'Membandingkan rata-rata dan median juga memberi petunjuk bentuk sebaran: rata-rata jauh di atas median menandakan ada nilai sangat besar yang menarik rata-rata ke atas.',
          ],
          tabel: TabelMateri(
            kolom: ['Ukuran', 'Cocok untuk', 'Kelemahan'],
            baris: [
              ['Rata-rata', 'Data numerik simetris', 'Terpengaruh pencilan'],
              [
                'Median',
                'Data miring, ada pencilan',
                'Tidak memakai semua nilai',
              ],
              ['Modus', 'Data kategori', 'Bisa lebih dari satu atau tidak ada'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Jangkauan, Varians, dan Simpangan Baku',
          paragraf: [
            'Dua kedai bisa memiliki rata-rata penjualan sama tetapi kestabilan berbeda. Ukuran penyebaran menunjukkan seberapa jauh data menyebar dari pusatnya. Jangkauan (range) adalah data terbesar dikurangi terkecil; mudah dihitung tetapi hanya memakai dua nilai.',
            'Varians sampel adalah rata-rata kuadrat selisih setiap data terhadap rata-rata, dengan pembagi n − 1 agar menjadi penduga yang tidak bias bagi varians populasi. Simpangan baku adalah akar varians, sehingga satuannya kembali sama dengan data asli dan lebih mudah ditafsirkan. Makin besar simpangan baku, makin tidak stabil datanya.',
            'Bila data adalah seluruh populasi, misalnya penjualan semua hari dalam setahun, pembagi varians adalah N, bukan n − 1. Pada data yang kira-kira berdistribusi normal, sekitar 68% data berada dalam satu simpangan baku dari rata-rata dan sekitar 95% dalam dua simpangan baku.',
          ],
          rumus: [
            'Jangkauan = x maks − x min',
            's² = Σ(x − x̄)² / (n − 1)',
            's = √s²',
          ],
          contoh: ContohSoal(
            soal: 'Hitung jangkauan, varians, dan simpangan baku data penjualan 12, 15, 11, 15, 18, 14, 13.',
            pembahasan:
                'Jangkauan = 18 − 11 = 7.\n'
                'Selisih terhadap 14: −2, 1, −3, 1, 4, 0, −1; kuadratnya 4, 1, 9, 1, 16, 0, 1 dengan jumlah 32.\n'
                's² = 32 / 6 ≈ 5,33 dan s = √5,33 ≈ 2,31 porsi.',
          ),
        ),
        BagianMateri(
          judul: 'Koefisien Variasi dan Kuartil',
          paragraf: [
            'Simpangan baku sulit dibandingkan bila satuan atau besar rata-ratanya berbeda, misalnya penjualan kopi dalam porsi dan pendapatan dalam rupiah. Koefisien variasi (KV) menyatakan simpangan baku sebagai persentase dari rata-rata, sehingga kestabilan dua kumpulan data dapat dibandingkan langsung.',
            'Kuartil membagi data terurut menjadi empat bagian sama banyak. Jarak antarkuartil (IQR = Q3 − Q1) menunjukkan sebaran 50% data tengah dan tidak terpengaruh pencilan. Data yang lebih kecil dari Q1 − 1,5·IQR atau lebih besar dari Q3 + 1,5·IQR biasanya dianggap pencilan dan perlu diperiksa: bisa jadi salah input, bisa juga kejadian khusus seperti hari promosi. Kuartil dan pencilan biasanya divisualkan dengan diagram kotak (box plot) agar mudah dibandingkan antarkelompok.',
          ],
          rumus: ['KV = s / x̄ × 100%', 'IQR = Q3 − Q1'],
          contoh: ContohSoal(
            soal: 'Untuk data 11, 12, 13, 14, 15, 15, 18, hitung KV serta periksa apakah ada pencilan (Q1 di posisi ke-2, Q3 di posisi ke-6).',
            pembahasan:
                'KV = 2,31 / 14 × 100% ≈ 16,5%.\n'
                'Q1 = 12, Q3 = 15, IQR = 3. Batas bawah = 12 − 4,5 = 7,5; batas atas = 15 + 4,5 = 19,5.\n'
                'Semua data berada di antara 7,5 dan 19,5, jadi tidak ada pencilan.',
          ),
        ),
      ],
      ringkasan: [
        'Rata-rata memakai semua data; median tahan pencilan; modus untuk data kategori.',
        'Varians sampel memakai pembagi n − 1; simpangan baku adalah akarnya.',
        'Koefisien variasi membandingkan kestabilan data berbeda satuan.',
        'Pencilan: di luar Q1 − 1,5·IQR atau Q3 + 1,5·IQR.',
      ],
    ),

    // ---------------- E-Commerce ----------------
    Materi(
      id: 'm-bd301',
      judul: 'Alur Checkout dan Konversi Toko Daring',
      mataKuliah: 'E-Commerce',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Model E-Commerce',
          paragraf: [
            'E-commerce adalah kegiatan jual beli barang atau jasa melalui jaringan internet. Model e-commerce dibedakan berdasarkan siapa penjual dan siapa pembelinya. Setiap model membutuhkan fitur yang berbeda: toko B2B memerlukan harga grosir, faktur, dan persetujuan pembelian berjenjang, sedangkan toko B2C mengutamakan proses beli yang cepat dan menarik.',
            'Di Indonesia, banyak usaha memakai beberapa saluran sekaligus: berjualan di marketplace untuk menjangkau banyak pembeli, membuka toko daring sendiri untuk membangun merek dan data pelanggan, serta melayani pesanan lewat aplikasi pesan. Pendekatan ini disebut omnichannel bila stok, harga, dan layanan di semua saluran terhubung dan konsisten. Pilihan model dan saluran ini sebaiknya diputuskan sebelum memilih platform toko daring.',
          ],
          tabel: TabelMateri(
            kolom: ['Model', 'Penjual → pembeli', 'Contoh'],
            baris: [
              ['B2C', 'Bisnis → konsumen', 'Toko daring merek pakaian'],
              ['B2B', 'Bisnis → bisnis', 'Grosir bahan baku untuk kafe'],
              ['C2C', 'Konsumen → konsumen', 'Jual beli barang bekas'],
              [
                'D2C',
                'Produsen langsung → konsumen',
                'Pabrik sepatu dengan toko daring sendiri',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Corong Pembelian dan Tingkat Konversi',
          paragraf: [
            'Perjalanan pembeli di toko daring dapat digambarkan sebagai corong: berkunjung, melihat produk, memasukkan ke keranjang, memulai checkout, lalu membayar. Di setiap tahap sebagian pengunjung berhenti. Menganalisis berapa persen yang lolos dari satu tahap ke tahap berikutnya menunjukkan di mana masalah terbesar berada.',
            'Tingkat konversi adalah persentase pengunjung yang akhirnya membeli. Cart abandonment rate adalah persentase keranjang yang ditinggalkan tanpa pembayaran. Angka ini di banyak toko daring cukup tinggi, sehingga perbaikan kecil di halaman checkout sering memberi kenaikan penjualan yang lebih besar daripada menambah iklan.',
            'Agar angka corong dapat dipercaya, setiap tahap harus dicatat dengan alat analitik yang sama dan periode yang sama. Bandingkan juga corong per perangkat; konversi di ponsel sering lebih rendah daripada di komputer karena formulir terasa lebih sulit diisi.',
          ],
          rumus: [
            'Tingkat konversi = pembeli / pengunjung × 100%',
            'Cart abandonment = (1 − pembayaran / keranjang dibuat) × 100%',
          ],
          contoh: ContohSoal(
            soal: 'Dalam sebulan ada 10.000 kunjungan, 1.200 keranjang dibuat, 480 checkout dimulai, dan 300 pembayaran berhasil. Hitung tingkat konversi dan cart abandonment, lalu tentukan tahap yang paling bocor setelah keranjang.',
            pembahasan:
                'Konversi = 300 / 10.000 = 3%.\n'
                'Cart abandonment = 1 − 300/1.200 = 75%.\n'
                'Keranjang → checkout: 480/1.200 = 40% lolos; checkout → bayar: 300/480 = 62,5% lolos. Kebocoran terbesar ada sebelum checkout dimulai.',
          ),
        ),
        BagianMateri(
          judul: 'Penyebab Batal dan Perbaikan Checkout',
          paragraf: [
            'Alasan pembeli meninggalkan keranjang umumnya dapat diperbaiki. Penyebab terbesar adalah biaya tambahan yang baru muncul di akhir, seperti ongkos kirim dan biaya layanan. Penyebab lain adalah kewajiban membuat akun, formulir yang terlalu panjang, pilihan pembayaran yang terbatas, dan keraguan terhadap keamanan toko.',
            'Perbaikannya antara lain menampilkan perkiraan ongkos kirim sejak halaman produk, menyediakan checkout sebagai tamu, meminta data seminimal mungkin dengan isian otomatis alamat, menampilkan indikator langkah (Alamat → Pengiriman → Pembayaran), dan menyediakan metode pembayaran populer. Setiap perubahan sebaiknya diuji dengan A/B testing, yaitu membandingkan dua versi halaman pada kelompok pengunjung berbeda, agar keputusannya berdasarkan data.',
          ],
        ),
        BagianMateri(
          judul: 'Pembayaran dan Keamanan',
          paragraf: [
            'Metode pembayaran memengaruhi konversi dan biaya. Pembeli Indonesia banyak memakai virtual account, dompet digital, dan QRIS, sementara COD masih dibutuhkan di daerah tertentu walaupun berisiko pesanan ditolak saat barang tiba. Menyediakan metode yang biasa dipakai target pasar lebih penting daripada menyediakan semua metode.',
            'Keamanan transaksi wajib dijaga. Situs harus memakai HTTPS agar data terenkripsi selama dikirim. Pembayaran kartu diproses melalui payment gateway yang memenuhi standar PCI DSS dan memakai verifikasi 3D Secure. Toko sebaiknya tidak menyimpan nomor kartu sendiri, melainkan token dari payment gateway, sehingga kebocoran basis data toko tidak membocorkan data kartu. Kebijakan privasi dan nomor kontak yang jelas juga meningkatkan kepercayaan pembeli baru.',
          ],
          tabel: TabelMateri(
            kolom: ['Metode', 'Kelebihan', 'Perhatian'],
            baris: [
              [
                'Virtual account',
                'Terverifikasi otomatis',
                'Ada batas waktu bayar',
              ],
              [
                'Dompet digital / QRIS',
                'Cepat, populer di ponsel',
                'Ada biaya transaksi per pembayaran',
              ],
              [
                'Kartu kredit',
                'Bisa cicilan',
                'Perlu 3D Secure dan gateway PCI DSS',
              ],
              ['COD', 'Dipercaya pembeli baru', 'Risiko paket ditolak'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Model e-commerce: B2C, B2B, C2C, dan D2C dengan kebutuhan fitur berbeda.',
        'Analisis corong menunjukkan tahap tempat pembeli paling banyak berhenti.',
        'Biaya tersembunyi dan wajib daftar akun adalah penyebab utama keranjang ditinggalkan.',
        'Gunakan HTTPS, payment gateway berstandar PCI DSS, dan tokenisasi kartu.',
      ],
    ),

    // ---------------- Analitik Bisnis ----------------
    Materi(
      id: 'm-bd303',
      judul: 'Metrik Penjualan dan Dashboard',
      mataKuliah: 'Analitik Bisnis',
      prodi: KurikulumData.bd,
      format: 'PPT',
      halaman: 15,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Empat Jenis Analitik',
          paragraf: [
            'Analitik bisnis mengubah data menjadi keputusan. Analitik biasanya dibagi menjadi empat tingkat menurut pertanyaan yang dijawab. Makin tinggi tingkatnya, makin besar nilai keputusannya, tetapi makin banyak data dan keahlian yang dibutuhkan.',
            'Sebagian besar usaha kecil cukup memulai dari analitik deskriptif yang rapi dan konsisten. Analitik diagnostik muncul ketika laporan deskriptif menunjukkan perubahan yang perlu dijelaskan. Prediktif dan preskriptif biasanya membutuhkan data historis yang panjang serta model statistik atau pembelajaran mesin.',
            'Apa pun tingkatnya, analisis dimulai dari pertanyaan bisnis yang jelas, bukan dari data yang kebetulan tersedia. Tanpa pertanyaan, analisis mudah berakhir sebagai tumpukan grafik yang tidak dipakai siapa pun.',
          ],
          tabel: TabelMateri(
            kolom: ['Jenis', 'Pertanyaan', 'Contoh'],
            baris: [
              [
                'Deskriptif',
                'Apa yang terjadi?',
                'Penjualan bulan ini Rp 45 juta',
              ],
              [
                'Diagnostik',
                'Mengapa terjadi?',
                'Turun karena stok produk terlaris habis',
              ],
              [
                'Prediktif',
                'Apa yang akan terjadi?',
                'Perkiraan penjualan saat UAS',
              ],
              [
                'Preskriptif',
                'Apa yang sebaiknya dilakukan?',
                'Rekomendasi jumlah stok per produk',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'KPI Penjualan',
          paragraf: [
            'Key Performance Indicator (KPI) adalah metrik yang paling terkait dengan tujuan bisnis. Untuk penjualan, KPI dasar adalah pendapatan, jumlah pesanan, nilai rata-rata pesanan (Average Order Value, AOV), tingkat konversi, dan pertumbuhan dibanding periode sebelumnya (month over month, MoM).',
            'Satu KPI tidak boleh dibaca sendirian. Pendapatan bisa naik karena jumlah pesanan naik atau karena AOV naik, dan kedua penyebab itu membutuhkan tindakan berbeda. Pendapatan = jumlah pesanan × AOV, sehingga memecah pendapatan menjadi dua komponen ini membantu menemukan penggerak utamanya.',
            'Setiap KPI perlu target dan pembanding, misalnya target bulanan atau periode yang sama tahun lalu, agar angka di dashboard bermakna.',
          ],
          rumus: [
            'AOV = pendapatan / jumlah pesanan',
            'Pertumbuhan MoM = (bulan ini − bulan lalu) / bulan lalu × 100%',
          ],
          contoh: ContohSoal(
            soal: 'Pendapatan bulan ini Rp 45.000.000 dari 600 pesanan; bulan lalu Rp 40.000.000 dari 500 pesanan. Hitung AOV dan pertumbuhan pendapatan, lalu tentukan penggeraknya.',
            pembahasan:
                'AOV bulan ini = 45.000.000 / 600 = Rp 75.000; bulan lalu = Rp 80.000.\n'
                'Pertumbuhan = (45 − 40) / 40 = 12,5%.\n'
                'Penggeraknya jumlah pesanan (naik 20%), sedangkan AOV justru turun 6,25%.',
          ),
        ),
        BagianMateri(
          judul: 'Merancang Dashboard',
          paragraf: [
            'Dashboard yang baik dirancang untuk satu audiens dan satu tujuan. Dashboard pemilik usaha berisi lima sampai tujuh KPI utama dengan tren, sedangkan dashboard staf gudang berisi stok dan pesanan yang harus dikirim hari ini. Letakkan angka terpenting di kiri atas, karena bagian itulah yang pertama dibaca.',
            'Pilih jenis grafik sesuai pesan yang ingin disampaikan. Hindari grafik tiga dimensi, warna berlebihan, dan diagram lingkaran dengan terlalu banyak irisan karena menyulitkan perbandingan. Setiap angka sebaiknya disertai pembanding, misalnya panah naik atau turun terhadap bulan lalu.',
            'Sebelum membangun, buat sketsa di kertas dan tunjukkan kepada calon pemakai. Tanyakan keputusan apa yang akan diambil dari setiap angka; angka yang tidak memicu keputusan sebaiknya dipindah ke laporan rinci. Perbarui data secara otomatis agar dashboard selalu dipercaya.',
          ],
          tabel: TabelMateri(
            kolom: ['Tujuan', 'Grafik yang cocok'],
            baris: [
              ['Tren dari waktu ke waktu', 'Grafik garis'],
              ['Membandingkan kategori', 'Grafik batang'],
              ['Komposisi (sedikit kategori)', 'Batang bertumpuk atau donat'],
              ['Hubungan dua variabel', 'Diagram pencar'],
              ['Satu angka utama', 'Kartu KPI dengan pembanding'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Dari Data ke Wawasan',
          paragraf: [
            'Data penjualan biasanya tersimpan di basis data atau spreadsheet transaksi. Untuk dashboard, data diringkas lebih dulu, misalnya pendapatan dan jumlah pesanan per bulan. Ringkasan dapat dibuat dengan tabel pivot di spreadsheet atau dengan query SQL seperti contoh berikut.',
            'Wawasan (insight) yang baik menjawab "lalu apa?": bukan sekadar "penjualan Juni turun 10%", tetapi "penjualan Juni turun 10% karena libur semester; siapkan promo pesan antar untuk pelanggan yang pulang kampung". Hindari vanity metrics, yaitu angka yang tampak bagus tetapi tidak memengaruhi keputusan, seperti jumlah unduhan aplikasi tanpa melihat berapa yang aktif dan berbelanja. Sajikan wawasan dalam satu atau dua kalimat di bagian atas dashboard agar pembaca langsung tahu tindakan yang disarankan.',
          ],
          kode: KodeMateri(
            bahasa: 'SQL',
            isi: r'''
SELECT DATE_FORMAT(tanggal, '%Y-%m') AS bulan,
       COUNT(*)                     AS jumlah_pesanan,
       SUM(total)                   AS pendapatan,
       SUM(total) / COUNT(*)        AS aov
FROM pesanan
WHERE status = 'dibayar'
GROUP BY bulan
ORDER BY bulan;''',
          ),
        ),
      ],
      ringkasan: [
        'Analitik deskriptif, diagnostik, prediktif, dan preskriptif menjawab pertanyaan berbeda.',
        'Pendapatan = jumlah pesanan × AOV; pecah KPI untuk menemukan penggeraknya.',
        'Dashboard: satu audiens, 5–7 KPI, grafik sesuai pesan, selalu ada pembanding.',
        'Wawasan harus menjawab "lalu apa?" dan menghindari vanity metrics.',
      ],
    ),

    // ---------------- Manajemen Produk Digital ----------------
    Materi(
      id: 'm-bd401',
      judul: 'Prioritas Fitur dan Roadmap Produk',
      mataKuliah: 'Manajemen Produk Digital',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Peran Manajer Produk',
          paragraf: [
            'Manajer produk (product manager) bertanggung jawab memastikan tim membangun produk yang tepat: bernilai bagi pengguna, layak secara bisnis, dan mungkin dibangun secara teknis. Ia tidak menulis kode atau mendesain tampilan sendiri, melainkan menghubungkan pengguna, tim desain, tim teknis, dan pemangku kepentingan bisnis.',
            'Pekerjaan utamanya adalah memahami masalah pengguna lewat wawancara, data penggunaan, dan umpan balik, lalu memutuskan masalah mana yang diselesaikan lebih dulu. Ide fitur selalu lebih banyak daripada kapasitas tim, sehingga kemampuan memilih dan mengatakan "belum sekarang" sama pentingnya dengan kemampuan menemukan ide.',
            'Keberhasilan diukur dari hasil (outcome), misalnya peserta yang kembali belajar setiap minggu naik 15%, bukan dari keluaran (output) seperti jumlah fitur yang dirilis.',
          ],
        ),
        BagianMateri(
          judul: 'Metode MoSCoW',
          paragraf: [
            'MoSCoW mengelompokkan kebutuhan untuk satu rilis atau satu periode ke dalam empat kategori. Must have adalah kebutuhan yang membuat rilis gagal bila tidak ada. Should have penting tetapi masih ada cara sementara bila tertunda. Could have menyenangkan bila sempat dikerjakan. Won’t have (kali ini) sengaja ditunda dan dicatat agar tidak dibahas ulang terus-menerus.',
            'Kesalahan yang umum adalah memasukkan hampir semua fitur ke Must have. Sebagai patokan, Must have sebaiknya tidak lebih dari sekitar 60% kapasitas tim, sehingga masih ada ruang bila ada pekerjaan yang meleset dari perkiraan. Kategori juga perlu ditinjau ulang setiap awal periode karena kebutuhan pengguna dan bisnis dapat berubah.',
          ],
          tabel: TabelMateri(
            kolom: ['Kategori', 'Contoh untuk aplikasi belajar kelompok'],
            baris: [
              ['Must have', 'Daftar, cari sirkel, gabung sirkel'],
              ['Should have', 'Pengingat jadwal sebelum sesi'],
              ['Could have', 'Lencana pencapaian'],
              ['Won’t have (kali ini)', 'Panggilan video di dalam aplikasi'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Skor RICE',
          paragraf: [
            'Bila kandidat fitur banyak, skor RICE membantu membandingkannya dengan angka. Reach adalah perkiraan jumlah pengguna yang terdampak dalam satu periode. Impact adalah besar dampak per pengguna, biasanya diberi skala 0,25 (sangat kecil) sampai 3 (sangat besar). Confidence adalah seberapa yakin tim terhadap perkiraan itu, dalam persen. Effort adalah perkiraan usaha, misalnya dalam orang-minggu.',
            'Skor RICE bukan keputusan otomatis, melainkan alat diskusi. Fitur yang wajib karena regulasi atau masalah keamanan tetap dikerjakan walaupun skornya rendah. Nilai Confidence yang rendah adalah tanda bahwa tim perlu riset atau prototipe lebih dulu sebelum membangun. Gunakan skala impact yang sama untuk semua fitur agar perbandingannya adil.',
          ],
          rumus: ['RICE = (Reach × Impact × Confidence) / Effort'],
          contoh: ContohSoal(
            soal: 'Fitur A: reach 2.000, impact 2, confidence 80%, effort 4. Fitur B: reach 500, impact 3, confidence 100%, effort 1. Mana yang diprioritaskan?',
            pembahasan:
                'A = (2.000 × 2 × 0,8) / 4 = 800.\n'
                'B = (500 × 3 × 1) / 1 = 1.500.\n'
                'Fitur B didahulukan karena dampak per usahanya lebih besar, walaupun jangkauannya lebih kecil.',
          ),
        ),
        BagianMateri(
          judul: 'Roadmap Now–Next–Later dan MVP',
          paragraf: [
            'Roadmap menyampaikan arah produk kepada tim dan pemangku kepentingan. Format Now–Next–Later membagi rencana menjadi apa yang sedang dikerjakan, apa yang berikutnya, dan apa yang direncanakan nanti, tanpa menjanjikan tanggal pasti untuk hal yang masih jauh. Format ini lebih jujur daripada roadmap bertanggal kaku, karena rencana jangka panjang hampir selalu berubah setelah ada data dari pengguna.',
            'Produk baru sebaiknya dimulai dari Minimum Viable Product (MVP), yaitu versi paling sederhana yang sudah bisa menguji asumsi terpenting dengan pengguna sungguhan. Setelah rilis, ukur hasilnya, pelajari, lalu perbarui roadmap. Siklus bangun–ukur–pelajari ini membuat tim tidak menghabiskan berbulan-bulan untuk fitur yang ternyata tidak dibutuhkan.',
          ],
        ),
      ],
      ringkasan: [
        'Manajer produk memastikan produk bernilai, layak bisnis, dan mungkin dibangun.',
        'Ukur keberhasilan dari outcome, bukan jumlah fitur.',
        'MoSCoW untuk kategori prioritas; RICE untuk membandingkan dengan angka.',
        'Roadmap Now–Next–Later dan MVP menjaga produk tetap belajar dari pengguna.',
      ],
    ),

    // ---------------- Search Engine Optimization ----------------
    Materi(
      id: 'm-bd402',
      judul: 'Riset Kata Kunci dan SEO On-Page',
      mataKuliah: 'Search Engine Optimization',
      prodi: KurikulumData.bd,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Cara Kerja Mesin Pencari',
          paragraf: [
            'Mesin pencari bekerja dalam tiga tahap. Crawling adalah proses program perayap (crawler) menjelajahi web dengan mengikuti tautan dan membaca halaman. Indexing adalah proses menyimpan dan memahami isi halaman di basis data mesin pencari. Ranking adalah proses mengurutkan halaman yang paling relevan dan berkualitas ketika seseorang mengetik kata kunci.',
            'Search Engine Optimization (SEO) adalah upaya agar halaman mudah dirayapi, dipahami, dan dinilai layak tampil di urutan atas hasil pencarian tanpa membayar iklan. SEO dibagi menjadi tiga area: SEO teknis (kecepatan, tampilan ponsel, peta situs), SEO on-page (isi dan struktur halaman), dan SEO off-page (tautan dari situs lain dan reputasi merek).',
            'Hasilnya tidak instan; perubahan SEO biasanya baru terlihat dalam beberapa minggu sampai bulan, sehingga perlu dilakukan konsisten.',
          ],
        ),
        BagianMateri(
          judul: 'Riset Kata Kunci dan Search Intent',
          paragraf: [
            'Riset kata kunci mencari kata atau frasa yang benar-benar diketik calon pelanggan. Pertimbangkan tiga hal: volume pencarian (berapa sering dicari), tingkat persaingan (seberapa sulit menembus urutan atas), dan kesesuaian dengan bisnis. Kata kunci pendek seperti "sepatu" bervolume besar tetapi sangat bersaing, sedangkan kata kunci panjang (long-tail) seperti "sepatu lari wanita untuk pemula" bervolume kecil tetapi lebih spesifik dan lebih mudah menghasilkan pembelian.',
            'Hal terpenting adalah memahami search intent, yaitu maksud di balik pencarian. Halaman harus cocok dengan maksud tersebut; artikel panduan sulit menempati urutan atas untuk kata kunci yang maksudnya membeli, dan sebaliknya. Cara termudah mengenali intent adalah mengetik kata kunci itu sendiri dan melihat jenis halaman yang sudah berada di urutan atas.',
          ],
          tabel: TabelMateri(
            kolom: ['Intent', 'Maksud', 'Contoh kata kunci'],
            baris: [
              [
                'Informasional',
                'Mencari pengetahuan',
                'cara menyeduh kopi tubruk',
              ],
              ['Navigasional', 'Menuju situs tertentu', 'masuk siakad kampus'],
              [
                'Komersial',
                'Membandingkan sebelum membeli',
                'grinder kopi terbaik untuk pemula',
              ],
              [
                'Transaksional',
                'Siap membeli',
                'beli biji kopi arabika 250 gram',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Optimasi On-Page',
          paragraf: [
            'Setiap halaman sebaiknya menargetkan satu kata kunci utama. Letakkan kata kunci itu secara wajar di title tag (sekitar 50–60 karakter agar tidak terpotong di hasil pencarian), di judul H1, di awal paragraf pertama, dan di URL yang pendek serta mudah dibaca. Meta description sekitar 150–160 karakter tidak langsung memengaruhi peringkat, tetapi menentukan apakah orang tertarik mengklik.',
            'Gambar diberi atribut alt yang menjelaskan isinya, dan halaman diberi tautan internal ke halaman terkait. Yang terpenting, isi halaman harus benar-benar menjawab kebutuhan pencari dengan lengkap dan mudah dibaca. Menjejalkan kata kunci berulang-ulang (keyword stuffing) justru dapat menurunkan peringkat. Pastikan juga halaman cepat dimuat dan nyaman dibaca di ponsel, karena sebagian besar pencarian dilakukan dari ponsel.',
          ],
          kode: KodeMateri(
            bahasa: 'HTML',
            isi: r'''
<head>
  <title>Cara Menyeduh Kopi Tubruk yang Enak | Kopi Kampus</title>
  <meta name="description"
        content="Panduan menyeduh kopi tubruk: takaran, suhu air, dan
                 waktu tunggu agar ampas turun sempurna.">
</head>
<body>
  <h1>Cara Menyeduh Kopi Tubruk yang Enak</h1>
  <img src="kopi-tubruk.jpg" alt="Kopi tubruk dalam gelas kaca">
</body>''',
          ),
        ),
        BagianMateri(
          judul: 'Mengukur Hasil SEO',
          paragraf: [
            'Kinerja SEO dipantau dengan alat seperti Google Search Console. Metrik utamanya adalah tayangan (berapa kali halaman muncul di hasil pencarian), klik, CTR, dan posisi rata-rata. Tayangan yang tinggi tetapi CTR rendah menandakan judul atau meta description kurang menarik. Posisi yang membaik tetapi klik tidak naik bisa berarti kata kuncinya kurang relevan dengan bisnis.',
            'Selain itu, hubungkan SEO dengan tujuan bisnis melalui analitik situs: berapa pengunjung dari pencarian organik yang mendaftar, menambah keranjang, atau membeli. Lakukan perbaikan bertahap, catat setiap perubahan dan tanggalnya, lalu bandingkan hasilnya setelah beberapa minggu. Ingat bahwa peringkat juga dipengaruhi perubahan algoritma dan pesaing, jadi bandingkan tren jangka panjang, bukan naik turun harian.',
          ],
          rumus: ['CTR = klik / tayangan × 100%'],
          contoh: ContohSoal(
            soal: 'Halaman "cara menyeduh kopi tubruk" mendapat 4.000 tayangan dan 120 klik dengan posisi rata-rata 6. Apa artinya dan apa yang bisa dicoba?',
            pembahasan:
                'CTR = 120 / 4.000 = 3%.\n'
                'Halaman sudah sering muncul di halaman pertama, tetapi jarang diklik.\n'
                'Coba perbaiki title dan meta description agar lebih spesifik dan menarik, lalu tambah isi agar naik ke posisi 1–3.',
          ),
        ),
      ],
      ringkasan: [
        'Mesin pencari bekerja melalui crawling, indexing, dan ranking.',
        'Pilih kata kunci berdasarkan volume, persaingan, kesesuaian, dan search intent.',
        'On-page: satu kata kunci utama di title, H1, URL, dan isi; hindari keyword stuffing.',
        'Pantau tayangan, klik, CTR, dan posisi, lalu hubungkan dengan pembelian.',
      ],
    ),
  ];
}
