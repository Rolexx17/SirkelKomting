import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Manajemen semester 5–8 yang punya sirkel
/// (7-E2).
class MateriManajemenLanjut {
  MateriManajemenLanjut._();

  static const daftar = <Materi>[
    // ---------------- Manajemen Investasi ----------------
    Materi(
      id: 'm-mn501',
      judul: 'Return, Risiko, dan Diversifikasi Portofolio',
      mataKuliah: 'Manajemen Investasi',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 14,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Return Realisasi',
          paragraf: [
            'Return adalah hasil yang diperoleh dari investasi, terdiri atas capital gain (selisih harga jual dan harga beli) dan pendapatan berkala seperti dividen. Return realisasi dihitung dari data yang sudah terjadi dan dinyatakan dalam persen terhadap harga awal, sehingga investasi dengan harga berbeda dapat dibandingkan.',
            'Misalnya saham dibeli Rp 2.000 per lembar, setahun kemudian harganya Rp 2.200, dan selama setahun dibagikan dividen Rp 50 per lembar. Return realisasinya (2.200 − 2.000 + 50) / 2.000 = 12,5%. Return negatif terjadi bila penurunan harga lebih besar daripada dividen yang diterima.',
          ],
          rumus: ['R = (P1 − P0 + D) / P0'],
        ),
        BagianMateri(
          judul: 'Return yang Diharapkan dan Risiko',
          paragraf: [
            'Untuk keputusan investasi, yang dibutuhkan adalah return yang diharapkan (expected return), yaitu rata-rata berbobot return pada berbagai kemungkinan kondisi ekonomi. Risiko diukur dengan simpangan baku: makin lebar sebaran return di sekitar rata-ratanya, makin besar ketidakpastiannya.',
            'Dua saham dengan return harapan hampir sama bisa memiliki risiko sangat berbeda. Koefisien variasi (simpangan baku dibagi return harapan) membantu membandingkan risiko per satuan return.',
          ],
          rumus: [
            'E(R) = Σ pᵢ·Rᵢ',
            'σ = √( Σ pᵢ·(Rᵢ − E(R))² )',
            'Koefisien variasi = σ / E(R)',
          ],
          tabel: TabelMateri(
            kolom: ['Kondisi', 'Peluang', 'Saham X', 'Saham Y'],
            baris: [
              ['Baik', '0,3', '20%', '12%'],
              ['Normal', '0,5', '10%', '8%'],
              ['Buruk', '0,2', '−10%', '2%'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Dari tabel, hitung return harapan, simpangan baku, dan koefisien variasi Saham X dan Saham Y.',
            pembahasan:
                'E(X) = 0,3(20) + 0,5(10) + 0,2(−10) = 6 + 5 − 2 = 9%.\n'
                'σX² = 0,3(11)² + 0,5(1)² + 0,2(−19)² = 36,3 + 0,5 + 72,2 = 109 → σX ≈ 10,44%.\n'
                'E(Y) = 0,3(12) + 0,5(8) + 0,2(2) = 3,6 + 4 + 0,4 = 8%.\n'
                'σY² = 0,3(4)² + 0,5(0)² + 0,2(−6)² = 4,8 + 0 + 7,2 = 12 → σY ≈ 3,46%.\n'
                'KV X = 10,44 / 9 ≈ 1,16; KV Y = 3,46 / 8 ≈ 0,43. Saham Y jauh lebih rendah risikonya per satuan return.',
          ),
        ),
        BagianMateri(
          judul: 'Diversifikasi Portofolio',
          paragraf: [
            'Portofolio adalah kumpulan investasi. Return harapan portofolio cukup dihitung sebagai rata-rata berbobot return harapan setiap aset, tetapi risikonya tidak demikian. Risiko portofolio dipengaruhi korelasi antaraset: makin rendah korelasinya, makin banyak risiko yang saling meniadakan.',
            'Inilah dasar diversifikasi. Risiko yang khas satu perusahaan (risiko tidak sistematis) dapat dikurangi dengan memegang banyak aset dari sektor berbeda, sedangkan risiko pasar (risiko sistematis), seperti perubahan suku bunga dan kondisi ekonomi, tetap ada.',
          ],
          rumus: [
            'E(Rp) = w1·E(R1) + w2·E(R2)',
            'σp² = w1²σ1² + w2²σ2² + 2·w1·w2·ρ·σ1·σ2',
          ],
          contoh: ContohSoal(
            soal: 'Saham A: E = 12%, σ = 20%. Saham B: E = 8%, σ = 10%. Korelasi ρ = 0,2 dan bobot masing-masing 50%. Hitung return dan risiko portofolio, lalu bandingkan dengan ρ = 1.',
            pembahasan:
                'E(Rp) = 0,5(12) + 0,5(8) = 10%.\n'
                'σp² = 0,25(0,04) + 0,25(0,01) + 2(0,5)(0,5)(0,2)(0,2)(0,1) = 0,0100 + 0,0025 + 0,0020 = 0,0145.\n'
                'σp = √0,0145 ≈ 12,04%.\n'
                'Bila ρ = 1: σp = 0,5(20) + 0,5(10) = 15%. Korelasi rendah menurunkan risiko tanpa mengurangi return harapan.',
          ),
        ),
        BagianMateri(
          judul: 'Risiko Sistematis dan CAPM',
          paragraf: [
            'Karena risiko tidak sistematis bisa didiversifikasi, pasar hanya memberi imbalan untuk risiko sistematis. Ukurannya adalah beta (β), yaitu kepekaan return saham terhadap return pasar. Beta 1 berarti saham bergerak seiring pasar, beta di atas 1 lebih bergejolak, dan beta di bawah 1 lebih tenang.',
            'Capital Asset Pricing Model (CAPM) menghitung return yang disyaratkan dari tingkat bebas risiko, beta, dan premi risiko pasar. Bila return harapan sebuah saham lebih tinggi daripada return yang disyaratkan CAPM, saham itu dinilai terlalu murah (undervalued). Misalnya dengan return bebas risiko 6%, return pasar 12%, dan β = 1,2, return yang disyaratkan adalah 6% + 1,2 × (12% − 6%) = 13,2%.',
          ],
          rumus: ['E(Ri) = Rf + βi·(Rm − Rf)'],
        ),
      ],
      ringkasan: [
        'Return realisasi = (P1 − P0 + D) / P0.',
        'Return harapan adalah rata-rata berbobot; risiko diukur dengan simpangan baku.',
        'Korelasi rendah antaraset menurunkan risiko portofolio.',
        'Diversifikasi mengurangi risiko tidak sistematis; CAPM menghargai risiko sistematis lewat beta.',
      ],
    ),

    // ---------------- Bisnis Internasional ----------------
    Materi(
      id: 'm-mn503',
      judul: 'Strategi Memasuki Pasar Internasional',
      mataKuliah: 'Bisnis Internasional',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Alasan dan Analisis Negara Tujuan',
          paragraf: [
            'Perusahaan masuk ke pasar internasional untuk mencari pertumbuhan ketika pasar dalam negeri jenuh, memanfaatkan skala produksi, mendekati sumber bahan baku, atau mengikuti pelanggan yang sudah berekspansi. Namun pasar luar negeri membawa risiko baru: perbedaan budaya, peraturan, nilai tukar, dan persaingan dengan pemain lokal.',
            'Calon negara tujuan dianalisis dengan kerangka PESTEL (politik, ekonomi, sosial, teknologi, lingkungan, hukum) dan dengan mengukur "jarak" antara negara asal dan tujuan: jarak budaya (bahasa, kebiasaan), administratif (perjanjian dagang, aturan impor), geografis (ongkos kirim), dan ekonomi (daya beli). Negara yang dekat dalam banyak dimensi biasanya menjadi pilihan pertama.',
          ],
        ),
        BagianMateri(
          judul: 'Mode Masuk Pasar',
          paragraf: [
            'Mode masuk berbeda pada besar investasi, kendali atas operasi, dan risiko. Ekspor adalah cara paling ringan: produk dibuat di dalam negeri dan dijual ke luar lewat distributor. Lisensi dan waralaba memberi hak kepada mitra lokal untuk memakai merek atau resep dengan imbalan royalti, sehingga ekspansi cepat tanpa modal besar tetapi kendali mutu lebih lemah.',
            'Joint venture membagi modal, risiko, dan kendali dengan mitra lokal yang memahami pasar. Investasi langsung, baik membangun anak perusahaan baru (greenfield) maupun mengakuisisi perusahaan lokal, memberi kendali penuh tetapi membutuhkan modal terbesar dan menanggung risiko paling tinggi.',
          ],
          tabel: TabelMateri(
            kolom: ['Mode', 'Investasi', 'Kendali', 'Risiko'],
            baris: [
              ['Ekspor', 'Rendah', 'Rendah–sedang', 'Rendah'],
              ['Lisensi', 'Sangat rendah', 'Rendah', 'Rendah'],
              ['Waralaba', 'Rendah', 'Sedang', 'Sedang'],
              ['Joint venture', 'Sedang', 'Dibagi', 'Sedang'],
              ['Anak perusahaan/akuisisi', 'Tinggi', 'Penuh', 'Tinggi'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Pengaruh Nilai Tukar',
          paragraf: [
            'Eksportir menerima pembayaran dalam mata uang asing, sehingga pendapatan dalam rupiah berubah bila nilai tukar bergerak. Rupiah yang melemah membuat produk Indonesia lebih murah di luar negeri atau menambah pendapatan rupiah eksportir, tetapi menaikkan biaya bahan baku impor.',
            'Perusahaan mengelola risiko ini dengan kontrak berjangka (forward), menetapkan harga dalam mata uang yang stabil, atau menyeimbangkan pendapatan dan biaya dalam mata uang yang sama.',
          ],
          contoh: ContohSoal(
            soal: 'Kopi kemasan fiktif "Kopi Nusa" dijual Rp 50.000 per bungkus. Misalkan kurs Rp 16.000 per dolar AS, lalu rupiah melemah menjadi Rp 17.000. Berapa harga dalam dolar sebelum dan sesudah, bila harga rupiah tetap?',
            pembahasan:
                'Sebelum: 50.000 / 16.000 = 3,125 → sekitar USD 3,13.\n'
                'Sesudah: 50.000 / 17.000 ≈ 2,94 → sekitar USD 2,94.\n'
                'Produk menjadi lebih murah bagi pembeli luar negeri; atau, bila harga dolar dipertahankan USD 3,13, pendapatan rupiah eksportir naik.',
          ),
        ),
        BagianMateri(
          judul: 'Standardisasi atau Adaptasi',
          paragraf: [
            'Setelah masuk, perusahaan memutuskan seberapa banyak produk dan pemasarannya disesuaikan dengan pasar lokal. Standardisasi menghemat biaya dan menjaga citra merek yang seragam. Adaptasi meningkatkan kecocokan dengan selera, kebiasaan, dan aturan setempat, misalnya ukuran kemasan, tingkat kemanisan, sertifikasi halal, atau bahasa label.',
            'Banyak perusahaan memilih jalan tengah: inti produk dan merek distandardisasi, sedangkan rasa, kemasan, harga, dan promosi diadaptasi. Pendekatan ini sering disebut glocalization, yaitu berpikir global dan bertindak lokal.',
          ],
        ),
      ],
      ringkasan: [
        'Analisis negara tujuan memakai PESTEL dan jarak budaya, administratif, geografis, serta ekonomi.',
        'Mode masuk dari ekspor sampai anak perusahaan berbeda pada investasi, kendali, dan risiko.',
        'Nilai tukar memengaruhi harga jual luar negeri dan pendapatan rupiah eksportir.',
        'Strategi umum: inti produk distandardisasi, unsur lokal diadaptasi.',
      ],
    ),

    // ---------------- Manajemen Kualitas ----------------
    Materi(
      id: 'm-mn603',
      judul: 'Diagram Fishbone dan Diagram Pareto',
      mataKuliah: 'Manajemen Kualitas',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Kualitas dan Siklus PDCA',
          paragraf: [
            'Kualitas berarti kesesuaian produk atau jasa dengan kebutuhan pelanggan secara konsisten. Manajemen kualitas berusaha mencegah masalah, bukan hanya memeriksa hasil akhir. Pendekatan perbaikan yang paling dasar adalah siklus PDCA: Plan (identifikasi masalah dan rencana perbaikan), Do (uji coba perbaikan), Check (ukur hasilnya), dan Act (bakukan bila berhasil, atau ulangi dengan rencana baru).',
            'Untuk menjalankan PDCA, tim memakai alat sederhana yang dikenal sebagai alat dasar kualitas, antara lain lembar periksa, histogram, diagram sebab-akibat (fishbone), diagram Pareto, diagram pencar, dan peta kendali. Materi ini membahas dua alat yang paling sering dipakai bersama: fishbone untuk mencari penyebab dan Pareto untuk menentukan prioritas.',
          ],
        ),
        BagianMateri(
          judul: 'Diagram Fishbone',
          paragraf: [
            'Diagram fishbone (diagram Ishikawa atau sebab-akibat) menaruh masalah di kepala ikan dan kelompok penyebab di tulang-tulangnya. Di manufaktur, kelompok yang umum adalah 6M: manusia, mesin, metode, material, pengukuran, dan lingkungan. Untuk jasa, kelompok dapat disesuaikan, misalnya orang, proses, kebijakan, dan fasilitas.',
            'Diagram disusun dalam diskusi tim. Setiap penyebab ditanya lagi "mengapa" beberapa kali sampai ditemukan akar penyebab yang bisa ditindaklanjuti. Pada kedai dengan keluhan "pesanan lama", penyebab di kelompok metode bisa berupa urutan pesanan tidak jelas, lalu ditelusuri lagi sampai ditemukan bahwa pesanan daring dan pesanan di tempat dicatat di dua tempat berbeda.',
          ],
          tabel: TabelMateri(
            kolom: ['Kelompok', 'Contoh penyebab "pesanan lama"'],
            baris: [
              ['Manusia', 'Barista baru belum hafal resep'],
              [
                'Mesin',
                'Mesin kopi hanya satu dan sering dibersihkan saat ramai',
              ],
              ['Metode', 'Pesanan daring dan di tempat dicatat terpisah'],
              ['Material', 'Susu habis dan harus diambil ke gudang'],
              ['Pengukuran', 'Waktu penyajian tidak pernah dicatat'],
              ['Lingkungan', 'Area kasir sempit saat jam makan siang'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Diagram Pareto',
          paragraf: [
            'Diagram Pareto mengurutkan kategori masalah dari frekuensi terbesar ke terkecil dalam bentuk batang, ditambah garis persentase kumulatif. Prinsipnya, sebagian kecil penyebab biasanya menimbulkan sebagian besar masalah, sering disebut aturan 80/20. Dengan Pareto, tim memusatkan tenaga pada beberapa kategori yang paling berdampak.',
            'Data diambil dari lembar periksa selama periode tertentu, misalnya satu bulan keluhan pelanggan. Kategori kecil boleh digabung menjadi "lainnya" dan diletakkan paling akhir.',
          ],
          tabel: TabelMateri(
            kolom: ['Keluhan', 'Jumlah', 'Persen', 'Kumulatif'],
            baris: [
              ['Pesanan lama', '48', '48%', '48%'],
              ['Rasa tidak konsisten', '22', '22%', '70%'],
              ['Salah pesanan', '12', '12%', '82%'],
              ['Kemasan bocor', '10', '10%', '92%'],
              ['Lainnya', '8', '8%', '100%'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Dari tabel 100 keluhan, kategori mana yang diprioritaskan agar sekitar 80% keluhan tertangani?',
            pembahasan:
                'Kumulatif tiga kategori teratas = 48% + 22% + 12% = 82%.\n'
                'Prioritaskan pesanan lama, rasa tidak konsisten, dan salah pesanan.\n'
                'Pesanan lama saja sudah hampir separuh keluhan, jadi analisis fishbone dimulai dari masalah ini.',
          ),
        ),
        BagianMateri(
          judul: 'Mengukur Hasil Perbaikan',
          paragraf: [
            'Setelah perbaikan dijalankan, hasilnya diukur dengan indikator yang sama agar perbandingan adil, misalnya jumlah keluhan per 1.000 pesanan atau rata-rata waktu penyajian. Pendekatan Six Sigma memakai ukuran Defects Per Million Opportunities (DPMO), yaitu banyaknya cacat per sejuta peluang cacat.',
            'Bila perbaikan terbukti berhasil, bakukan menjadi prosedur tertulis dan latih seluruh karyawan, lalu pantau dengan peta kendali agar kualitas tidak kembali turun. Ini adalah tahap Act dalam siklus PDCA.',
          ],
          rumus: [
            'DPMO = jumlah cacat / (jumlah unit × peluang cacat per unit) × 1.000.000',
          ],
          contoh: ContohSoal(
            soal: 'Dari 1.200 pesanan, setiap pesanan memiliki 3 peluang cacat (menu, suhu, kemasan), dan ditemukan 18 cacat. Hitung DPMO.',
            pembahasan:
                'Peluang total = 1.200 × 3 = 3.600.\n'
                'DPMO = 18 / 3.600 × 1.000.000 = 5.000.',
          ),
        ),
      ],
      ringkasan: [
        'PDCA: rencanakan, lakukan, periksa, lalu bakukan atau ulangi.',
        'Fishbone mengelompokkan penyebab dan menelusuri akar penyebab dengan bertanya "mengapa".',
        'Pareto mengurutkan masalah dan menunjukkan kategori yang paling berdampak.',
        'Ukur hasil perbaikan dengan indikator yang sama, misalnya DPMO.',
      ],
    ),

    // ---------------- Kepemimpinan ----------------
    Materi(
      id: 'm-mn604',
      judul: 'Gaya Kepemimpinan Transformasional dan Situasional',
      mataKuliah: 'Kepemimpinan',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Kepemimpinan dan Sumber Kekuasaan',
          paragraf: [
            'Kepemimpinan adalah kemampuan memengaruhi orang lain agar mau bekerja mencapai tujuan bersama. Manajemen menekankan perencanaan, pengorganisasian, dan pengendalian, sedangkan kepemimpinan menekankan arah, motivasi, dan perubahan. Organisasi membutuhkan keduanya.',
            'Pengaruh pemimpin bersumber dari beberapa jenis kekuasaan: kekuasaan sah karena jabatan, kekuasaan memberi imbalan, kekuasaan memaksa atau menghukum, kekuasaan keahlian, dan kekuasaan rujukan karena dikagumi dan dipercaya. Dalam organisasi mahasiswa yang tidak memberi gaji, kekuasaan keahlian dan rujukan biasanya paling efektif.',
          ],
        ),
        BagianMateri(
          judul: 'Kepemimpinan Transaksional dan Transformasional',
          paragraf: [
            'Kepemimpinan transaksional bekerja dengan pertukaran: anggota yang mencapai target mendapat imbalan, dan yang tidak mencapai target mendapat koreksi. Gaya ini efektif untuk pekerjaan rutin dengan ukuran yang jelas, tetapi jarang membuat anggota bekerja melampaui yang diminta.',
            'Kepemimpinan transformasional mengubah cara anggota memandang pekerjaannya sehingga mereka termotivasi oleh tujuan yang lebih besar. Ciri-cirinya sering diringkas menjadi empat unsur yang saling melengkapi.',
          ],
          tabel: TabelMateri(
            kolom: ['Unsur', 'Arti', 'Contoh di organisasi mahasiswa'],
            baris: [
              [
                'Pengaruh ideal',
                'Menjadi teladan yang dipercaya',
                'Ketua datang paling awal saat persiapan acara',
              ],
              [
                'Motivasi inspirasional',
                'Menyampaikan visi yang menggugah',
                'Menjelaskan manfaat acara bagi mahasiswa baru',
              ],
              [
                'Stimulasi intelektual',
                'Mendorong ide baru dan berpikir kritis',
                'Meminta usulan format acara dari setiap divisi',
              ],
              [
                'Perhatian individual',
                'Memperhatikan kebutuhan tiap anggota',
                'Membimbing anggota yang baru pertama kali menjadi panitia',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Kepemimpinan Situasional',
          paragraf: [
            'Model kepemimpinan situasional menyatakan tidak ada satu gaya terbaik; gaya harus disesuaikan dengan kesiapan anggota untuk tugas tertentu. Kesiapan dinilai dari dua hal: kemampuan (pengetahuan dan keterampilan) dan kemauan (motivasi dan rasa percaya diri). Orang yang sama bisa sangat siap di satu tugas dan belum siap di tugas lain.',
            'Model ini memetakan empat tingkat kesiapan ke empat gaya. Makin siap anggota, makin sedikit arahan tugas yang dibutuhkan dan makin besar wewenang yang dapat diberikan.',
          ],
          tabel: TabelMateri(
            kolom: ['Kesiapan anggota', 'Gaya', 'Perilaku pemimpin'],
            baris: [
              [
                'R1: belum mampu, belum mau atau ragu',
                'S1 Mengarahkan',
                'Memberi instruksi rinci dan mengawasi dekat',
              ],
              [
                'R2: belum mampu, tetapi mau',
                'S2 Menjual (melatih)',
                'Menjelaskan alasan dan membimbing',
              ],
              [
                'R3: mampu, tetapi ragu',
                'S3 Berpartisipasi',
                'Mendukung dan mengambil keputusan bersama',
              ],
              [
                'R4: mampu dan mau',
                'S4 Mendelegasikan',
                'Menyerahkan tanggung jawab dan memantau hasil',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menerapkan pada Studi Kasus',
          paragraf: [
            'Dalam praktik, pemimpin perlu menilai kesiapan setiap anggota untuk setiap tugas, lalu menyesuaikan gaya dan mengubahnya ketika anggota berkembang. Kesalahan umum adalah memakai satu gaya untuk semua orang, misalnya mendelegasikan tugas besar kepada anggota baru atau terus mengawasi ketat anggota senior yang sudah sangat mampu.',
            'Kepemimpinan transformasional dan situasional dapat dipakai bersama: visi dan teladan menjaga semangat tim, sedangkan gaya situasional mengatur seberapa banyak arahan yang diberikan kepada setiap anggota.',
          ],
          contoh: ContohSoal(
            soal: 'Divisi dokumentasi berisi dua anggota: Anggota P sudah tiga kali memimpin dokumentasi acara dan antusias, sedangkan Anggota Q baru bergabung, semangat, tetapi belum pernah memakai kamera. Gaya apa yang tepat untuk masing-masing?',
            pembahasan:
                'Anggota P: mampu dan mau (R4) → mendelegasikan (S4); beri target hasil dan biarkan mengatur caranya.\n'
                'Anggota Q: belum mampu tetapi mau (R2) → menjual/melatih (S2); jelaskan langkah, beri contoh, dan dampingi pada acara pertama.',
          ),
        ),
      ],
      ringkasan: [
        'Kepemimpinan memengaruhi orang lain; sumber kekuasaan keahlian dan rujukan paling kuat tanpa imbalan materi.',
        'Transaksional berbasis pertukaran; transformasional mengubah motivasi lewat empat unsur.',
        'Kepemimpinan situasional mencocokkan gaya S1–S4 dengan kesiapan R1–R4.',
        'Gaya disesuaikan per anggota dan per tugas, lalu berubah seiring perkembangan anggota.',
      ],
    ),

    // ---------------- Seminar Manajemen ----------------
    Materi(
      id: 'm-mn701',
      judul: 'Menyusun Makalah Seminar Manajemen',
      mataKuliah: 'Seminar Manajemen',
      prodi: KurikulumData.mn,
      format: 'PPT',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Memilih Topik',
          paragraf: [
            'Topik seminar manajemen yang baik relevan dengan bidang konsentrasi (pemasaran, keuangan, sumber daya manusia, atau operasional), didukung teori yang jelas, dan datanya bisa diperoleh. Contohnya pengaruh kompensasi dan lingkungan kerja terhadap kinerja karyawan di sebuah koperasi, atau pengaruh ulasan daring terhadap minat beli di toko pakaian daring.',
            'Sebelum memilih, periksa tiga hal: adakah akses ke responden atau data perusahaan, adakah penelitian terdahulu sebagai pembanding, dan apakah lingkupnya bisa diselesaikan dalam satu semester. Topik yang terlalu luas, seperti "strategi bisnis di era digital", perlu dipersempit menjadi variabel dan objek yang jelas.',
          ],
        ),
        BagianMateri(
          judul: 'Kerangka Makalah',
          paragraf: [
            'Makalah seminar umumnya lebih ringkas daripada skripsi tetapi memakai alur yang sama. Pendahuluan berisi latar belakang dan rumusan masalah, kajian pustaka berisi teori dan penelitian terdahulu yang menurunkan hipotesis, metode menjelaskan populasi, sampel, pengukuran variabel, dan teknik analisis, lalu hasil dan pembahasan, serta kesimpulan.',
            'Kerangka pemikiran sebaiknya digambarkan sebagai diagram panah dari variabel bebas ke variabel terikat, misalnya kompensasi (X1) dan lingkungan kerja (X2) menuju kinerja (Y). Diagram ini memudahkan pembahas memahami model penelitian dalam sekali lihat.',
          ],
          tabel: TabelMateri(
            kolom: ['Bagian', 'Isi utama', 'Perkiraan panjang'],
            baris: [
              ['Pendahuluan', 'Latar belakang, rumusan, tujuan', '2–3 halaman'],
              [
                'Kajian pustaka',
                'Teori, penelitian terdahulu, hipotesis',
                '4–5 halaman',
              ],
              ['Metode', 'Populasi, sampel, variabel, analisis', '2–3 halaman'],
              [
                'Hasil dan pembahasan',
                'Uji data dan penafsiran',
                '4–6 halaman',
              ],
              ['Kesimpulan', 'Jawaban rumusan masalah dan saran', '1 halaman'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Membaca Hasil Regresi',
          paragraf: [
            'Penelitian seminar manajemen sering memakai regresi linear berganda. Koefisien regresi menunjukkan perubahan Y bila satu variabel bebas naik satu satuan sementara variabel lain tetap. Nilai signifikansi (p-value) di bawah 0,05 umumnya berarti pengaruhnya signifikan secara statistik pada tingkat kepercayaan 95%.',
            'Koefisien determinasi R² menunjukkan proporsi variasi Y yang dijelaskan model. Sisanya dijelaskan variabel lain di luar penelitian, dan hal ini perlu disebut di pembahasan sebagai keterbatasan sekaligus saran penelitian lanjutan.',
          ],
          contoh: ContohSoal(
            soal: 'Hasil regresi: Y = 1,20 + 0,45 X1 + 0,30 X2, dengan p-value X1 = 0,001, X2 = 0,020, dan R² = 0,52 (skala Likert 1–5). Tafsirkan hasilnya.',
            pembahasan:
                'Kenaikan skor kompensasi (X1) 1 poin menaikkan skor kinerja 0,45 poin bila lingkungan kerja tetap; signifikan (0,001 < 0,05).\n'
                'Kenaikan skor lingkungan kerja (X2) 1 poin menaikkan kinerja 0,30 poin; signifikan (0,020 < 0,05).\n'
                'R² = 0,52: 52% variasi kinerja dijelaskan kedua variabel; 48% oleh faktor lain.',
          ),
        ),
        BagianMateri(
          judul: 'Presentasi dan Menanggapi Pembahas',
          paragraf: [
            'Dalam seminar, setiap penyaji biasanya mendapat pembahas yang membaca makalah lebih dulu dan menyiapkan kritik. Presentasi dibuat ringkas: masalah, model penelitian, hasil utama, dan implikasi manajerial, yaitu saran konkret bagi perusahaan berdasarkan hasil, misalnya meninjau skema insentif karena kompensasi berpengaruh paling besar.',
            'Tanggapi pembahas dengan berterima kasih, menjawab pokok kritiknya secara langsung, dan merujuk data atau teori. Bila kritik menunjukkan kekurangan yang nyata, akui dan sampaikan rencana perbaikan. Catat semua masukan untuk revisi makalah.',
          ],
        ),
      ],
      ringkasan: [
        'Topik dipersempit menjadi variabel dan objek yang jelas dengan data yang bisa diperoleh.',
        'Kerangka makalah: pendahuluan, kajian pustaka, metode, hasil dan pembahasan, kesimpulan.',
        'Koefisien regresi dibaca bersama p-value; R² menunjukkan proporsi variasi yang dijelaskan.',
        'Sampaikan implikasi manajerial dan tanggapi pembahas dengan data.',
      ],
    ),

    // ---------------- Analisis Kasus Bisnis ----------------
    Materi(
      id: 'm-mn702',
      judul: 'Langkah Menganalisis Kasus Bisnis',
      mataKuliah: 'Analisis Kasus Bisnis',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Membaca Kasus dan Menemukan Masalah Inti',
          paragraf: [
            'Kasus bisnis menggambarkan situasi nyata atau rekaan sebuah perusahaan yang menghadapi keputusan. Baca kasus dua kali: pertama untuk memahami cerita secara utuh, kedua untuk mencatat fakta, angka, dan pihak yang terlibat. Pisahkan fakta dari pendapat tokoh dalam kasus, karena pendapat bisa saja keliru.',
            'Langkah terpenting adalah membedakan gejala dari masalah inti. Penjualan turun adalah gejala; masalah intinya bisa berupa produk yang tidak lagi sesuai kebutuhan, harga yang kalah bersaing, atau layanan yang memburuk. Rumuskan masalah inti dalam satu kalimat berbentuk keputusan, misalnya "Bagaimana PT Rasa Nusantara mengembalikan pelanggan kantor yang beralih ke pesaing?".',
          ],
        ),
        BagianMateri(
          judul: 'Menganalisis Situasi',
          paragraf: [
            'Analisis situasi memakai kerangka yang sesuai masalah, misalnya analisis pelanggan, pesaing, dan perusahaan sendiri untuk masalah pemasaran, rasio keuangan untuk masalah kesehatan keuangan, atau rantai nilai untuk masalah biaya dan operasi. Gunakan angka dari kasus untuk mendukung setiap temuan, bukan opini umum.',
            'Telusuri akar penyebab dengan bertanya "mengapa" berulang kali sampai menemukan penyebab yang dapat dikendalikan perusahaan. Analisis yang kuat menghubungkan temuan-temuan menjadi satu penjelasan yang utuh tentang mengapa masalah terjadi.',
          ],
        ),
        BagianMateri(
          judul: 'Alternatif dan Matriks Keputusan',
          paragraf: [
            'Susun dua sampai empat alternatif solusi yang benar-benar berbeda dan realistis bagi perusahaan dalam kasus. Setiap alternatif dinilai dengan kriteria yang sama, misalnya dampak terhadap laba, biaya dan kemudahan pelaksanaan, serta risiko. Kriteria diberi bobot sesuai prioritas perusahaan.',
            'Matriks keputusan berbobot membuat pilihan lebih transparan, tetapi angka bukan pengganti penalaran. Jelaskan alasan setiap skor dan periksa apakah alternatif terbaik tetap unggul bila bobot sedikit diubah.',
          ],
          tabel: TabelMateri(
            kolom: [
              'Alternatif',
              'Dampak laba (0,40)',
              'Kemudahan (0,35)',
              'Risiko rendah (0,25)',
            ],
            baris: [
              ['Buka cabang baru', '3', '2', '4'],
              ['Layanan pesan antar kantor', '4', '4', '3'],
              ['Menu premium', '2', '3', '2'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Hitung skor berbobot setiap alternatif pada tabel (skala 1–5) dan tentukan alternatif terpilih.',
            pembahasan:
                'Buka cabang = 0,40(3) + 0,35(2) + 0,25(4) = 1,20 + 0,70 + 1,00 = 2,90.\n'
                'Pesan antar = 0,40(4) + 0,35(4) + 0,25(3) = 1,60 + 1,40 + 0,75 = 3,75.\n'
                'Menu premium = 0,40(2) + 0,35(3) + 0,25(2) = 0,80 + 1,05 + 0,50 = 2,35.\n'
                'Alternatif terpilih: layanan pesan antar kantor (3,75).',
          ),
        ),
        BagianMateri(
          judul: 'Rekomendasi dan Rencana Pelaksanaan',
          paragraf: [
            'Rekomendasi menyatakan dengan tegas alternatif yang dipilih dan alasannya, lalu dilengkapi rencana pelaksanaan: langkah, penanggung jawab, jadwal, biaya, dan ukuran keberhasilan. Rekomendasi tanpa rencana pelaksanaan sulit dipercaya karena tidak terlihat apakah mungkin dijalankan.',
            'Sertakan juga risiko utama dan rencana cadangan, misalnya bila permintaan pesan antar lebih rendah dari perkiraan dalam tiga bulan pertama. Presentasi kasus biasanya mengikuti urutan masalah inti, analisis, alternatif, rekomendasi, dan rencana pelaksanaan.',
          ],
        ),
      ],
      ringkasan: [
        'Pisahkan fakta dari pendapat dan gejala dari masalah inti.',
        'Analisis situasi memakai kerangka yang sesuai dan didukung angka dari kasus.',
        'Bandingkan alternatif dengan matriks keputusan berbobot dan jelaskan setiap skor.',
        'Rekomendasi tegas disertai rencana pelaksanaan, risiko, dan rencana cadangan.',
      ],
    ),

    // ---------------- Kapita Selekta Manajemen ----------------
    Materi(
      id: 'm-mn801',
      judul: 'Mengelola Tim Hibrida',
      mataKuliah: 'Kapita Selekta Manajemen',
      prodi: KurikulumData.mn,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Model Kerja Hibrida',
          paragraf: [
            'Kerja hibrida menggabungkan kerja di kantor dan kerja jarak jauh. Modelnya beragam: berpusat di kantor dengan beberapa hari kerja dari rumah, jadwal tetap (misalnya Senin dan Kamis wajib di kantor untuk seluruh tim), atau fleksibel penuh yang menyerahkan pilihan kepada tim. Pilihan model bergantung pada jenis pekerjaan, kebutuhan kolaborasi, dan pelanggan.',
            'Manfaat yang sering dirasakan adalah waktu perjalanan berkurang, fokus lebih baik untuk pekerjaan individual, dan peluang merekrut dari wilayah yang lebih luas. Tantangannya adalah koordinasi, rasa keterhubungan antaranggota, dan penilaian kinerja yang adil.',
          ],
        ),
        BagianMateri(
          judul: 'Komunikasi Sinkron dan Asinkron',
          paragraf: [
            'Komunikasi sinkron terjadi pada waktu yang sama, seperti rapat tatap muka dan rapat video. Komunikasi asinkron tidak menuntut semua orang hadir bersamaan, seperti dokumen bersama, pesan di kanal tim, dan rekaman. Tim hibrida yang efektif memindahkan pembaruan status ke saluran asinkron dan menyisakan rapat untuk diskusi dan keputusan.',
            'Kesepakatan tim (team charter) menuliskan aturan main: saluran mana untuk hal mendesak, berapa lama pesan wajar dibalas, jam inti ketika semua anggota bisa dihubungi, dan di mana keputusan dicatat. Aturan tertulis mencegah anggota jarak jauh tertinggal informasi yang hanya dibicarakan di kantor.',
          ],
          tabel: TabelMateri(
            kolom: ['Kebutuhan', 'Saluran yang cocok'],
            baris: [
              [
                'Pembaruan status harian',
                'Pesan singkat di kanal tim (asinkron)',
              ],
              [
                'Keputusan penting',
                'Rapat singkat, lalu dicatat di dokumen bersama',
              ],
              ['Masalah mendesak', 'Panggilan langsung'],
              ['Ide dan masukan', 'Dokumen bersama yang bisa dikomentari'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Mengukur Kinerja Berbasis Hasil',
          paragraf: [
            'Dalam tim hibrida, kehadiran fisik bukan ukuran kinerja yang baik. Kinerja diukur dari hasil, misalnya memakai OKR (Objectives and Key Results). Objective adalah tujuan kualitatif yang memberi arah, sedangkan key results adalah dua sampai empat hasil terukur yang menunjukkan tujuan tercapai.',
            'Setiap key result dinilai dengan membandingkan capaian dengan target. Skor 0,7 sampai 1,0 umumnya dianggap baik untuk target yang menantang. OKR ditinjau secara berkala, misalnya setiap bulan, dan dibahas terbuka agar setiap anggota tahu kontribusinya.',
          ],
          rumus: ['Skor key result = capaian / target (maksimal 1,0)'],
          contoh: ContohSoal(
            soal: 'Objective: "Pelanggan korporat puas dengan layanan tim". KR1: 20 kunjungan klien (capai 15). KR2: 4 laporan kepuasan (capai 3). KR3: skor kepuasan 1,0 dari skala 0–1 (capai 0,9). Hitung skor objective.',
            pembahasan:
                'KR1 = 15 / 20 = 0,75; KR2 = 3 / 4 = 0,75; KR3 = 0,9 / 1,0 = 0,90.\n'
                'Skor objective = (0,75 + 0,75 + 0,90) / 3 = 2,40 / 3 = 0,80.\n'
                'Skor 0,80 tergolong baik untuk target yang menantang.',
          ),
        ),
        BagianMateri(
          judul: 'Keadilan dan Kesejahteraan Tim',
          paragraf: [
            'Risiko khas tim hibrida adalah bias kedekatan: anggota yang lebih sering terlihat di kantor dinilai lebih positif dan lebih sering mendapat tugas penting, walaupun hasil kerjanya sama. Manajer mengurangi bias ini dengan menilai berdasarkan hasil yang tercatat, memberi kesempatan bicara yang sama dalam rapat hibrida, dan membagi tugas penting secara bergiliran.',
            'Kesejahteraan juga perlu diperhatikan. Batas antara jam kerja dan waktu pribadi mudah kabur saat bekerja dari rumah. Kesepakatan tentang jam kerja, hak untuk tidak membalas pesan di luar jam kerja kecuali darurat, dan pertemuan langsung secara berkala membantu menjaga keterikatan tim.',
          ],
        ),
      ],
      ringkasan: [
        'Model hibrida berkisar dari berpusat di kantor sampai fleksibel penuh.',
        'Pindahkan pembaruan status ke saluran asinkron; rapat untuk diskusi dan keputusan.',
        'Ukur kinerja dari hasil, misalnya dengan OKR.',
        'Cegah bias kedekatan dan jaga batas jam kerja.',
      ],
    ),
  ];
}
