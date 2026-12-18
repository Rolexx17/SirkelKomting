import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Akuntansi semester 5–8 yang punya sirkel
/// (7-E2). Nomor PSAK memakai penomoran yang berlaku sejak 1 Januari 2024.
class MateriAkuntansiLanjut {
  MateriAkuntansiLanjut._();

  static const daftar = <Materi>[
    // ---------------- Akuntansi Keuangan Lanjutan ----------------
    Materi(
      id: 'm-ak501',
      judul: 'Laporan Keuangan Konsolidasian',
      mataKuliah: 'Akuntansi Keuangan Lanjutan',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 16,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Pengendalian dan Entitas Anak',
          paragraf: [
            'Laporan keuangan konsolidasian menyajikan entitas induk dan entitas anaknya seolah-olah satu entitas ekonomi. Dengan penomoran PSAK yang berlaku sejak 1 Januari 2024, pedoman utamanya adalah PSAK 110 tentang laporan keuangan konsolidasian dan PSAK 103 tentang kombinasi bisnis, yang selaras dengan IFRS 10 dan IFRS 3.',
            'Kunci konsolidasi adalah pengendalian, bukan sekadar persentase saham. Investor mengendalikan investee bila memiliki kekuasaan atas aktivitas relevan, terekspos pada imbal hasil yang bervariasi, dan mampu memakai kekuasaannya untuk memengaruhi imbal hasil itu. Kepemilikan lebih dari 50% hak suara biasanya memberi pengendalian, tetapi perjanjian tertentu dapat membuat kepemilikan di bawah 50% pun mengendalikan.',
          ],
        ),
        BagianMateri(
          judul: 'Eliminasi Investasi, Goodwill, dan Kepentingan Nonpengendali',
          paragraf: [
            'Di kertas kerja konsolidasi, akun investasi pada entitas anak di laporan induk dieliminasi terhadap ekuitas entitas anak, karena keduanya menggambarkan hal yang sama. Selisih antara imbalan yang dibayar ditambah kepentingan nonpengendali (KNP) dengan nilai wajar aset neto entitas anak diakui sebagai goodwill.',
            'KNP adalah bagian ekuitas entitas anak yang tidak dimiliki induk. KNP dapat diukur pada nilai wajar atau pada bagian proporsional atas aset neto teridentifikasi; contoh di bawah memakai cara proporsional dan menganggap nilai wajar aset neto sama dengan nilai bukunya.',
          ],
          rumus: [
            'Goodwill = imbalan dialihkan + KNP − nilai wajar aset neto entitas anak',
          ],
          contoh: ContohSoal(
            soal: 'PT Induk membeli 80% saham PT Anak senilai Rp 900 juta. Nilai wajar aset neto PT Anak Rp 1.000 juta (sama dengan nilai buku). KNP diukur proporsional. Hitung KNP dan goodwill.',
            pembahasan:
                'KNP = 20% × 1.000 = Rp 200 juta.\n'
                'Goodwill = 900 + 200 − 1.000 = Rp 100 juta.\n'
                'Eliminasi: Dr Ekuitas PT Anak 1.000, Dr Goodwill 100; Cr Investasi pada PT Anak 900, Cr KNP 200.',
          ),
        ),
        BagianMateri(
          judul: 'Eliminasi Transaksi Antarperusahaan',
          paragraf: [
            'Dari sudut pandang grup, penjualan dari induk ke anak bukan penjualan ke pihak luar, sehingga pendapatan dan beban pokoknya harus dieliminasi. Bila barang masih ada di persediaan entitas pembeli pada akhir periode, laba atas barang itu belum terealisasi bagi grup dan juga harus dieliminasi dari persediaan.',
            'Laba belum terealisasi dihitung dari margin laba penjualan dikali bagian barang yang belum dijual ke pihak luar. Pada periode berikutnya, ketika barang itu terjual ke pihak luar, laba tersebut diakui.',
          ],
          tabel: TabelMateri(
            kolom: ['Jurnal eliminasi', 'Debit (juta)', 'Kredit (juta)'],
            baris: [
              ['Penjualan', '200', ''],
              ['Beban pokok penjualan', '', '200'],
              ['Beban pokok penjualan (laba belum terealisasi)', '20', ''],
              ['Persediaan', '', '20'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'PT Induk menjual barang seharga Rp 200 juta dengan harga pokok Rp 150 juta kepada PT Anak. Pada akhir tahun, 40% barang masih ada di gudang PT Anak. Hitung laba belum terealisasi.',
            pembahasan:
                'Laba penjualan antarperusahaan = 200 − 150 = Rp 50 juta.\n'
                'Laba belum terealisasi = 50 × 40% = Rp 20 juta.\n'
                'Persediaan konsolidasian dikurangi Rp 20 juta sehingga tercatat pada harga pokok grup.',
          ),
        ),
        BagianMateri(
          judul: 'Kertas Kerja Konsolidasi',
          paragraf: [
            'Kertas kerja konsolidasi memuat kolom saldo induk, saldo anak, eliminasi debit, eliminasi kredit, dan saldo konsolidasian. Saldo konsolidasian setiap akun = saldo induk + saldo anak + debit − kredit untuk akun bersaldo normal debit, dan sebaliknya untuk akun bersaldo normal kredit.',
            'Dalam laporan laba rugi konsolidasian, laba tahun berjalan dibagi menjadi bagian pemilik entitas induk dan bagian KNP. Dalam laporan posisi keuangan, KNP disajikan di ekuitas, terpisah dari ekuitas pemilik entitas induk. Pemeriksaan akhir yang sederhana adalah memastikan akun investasi pada entitas anak dan ekuitas entitas anak tidak lagi muncul di saldo konsolidasian.',
          ],
        ),
      ],
      ringkasan: [
        'Konsolidasi didasarkan pada pengendalian (PSAK 110), bukan hanya persentase saham.',
        'Investasi dieliminasi terhadap ekuitas anak; selisihnya menjadi goodwill dan KNP.',
        'Penjualan antarperusahaan dan laba belum terealisasi dieliminasi.',
        'KNP disajikan terpisah di ekuitas dan dalam pembagian laba.',
      ],
    ),

    // ---------------- Penganggaran ----------------
    Materi(
      id: 'm-ak504',
      judul: 'Menyusun Anggaran Kas',
      mataKuliah: 'Penganggaran',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Anggaran Induk dan Kedudukan Anggaran Kas',
          paragraf: [
            'Anggaran induk (master budget) adalah rangkaian anggaran yang saling terkait untuk satu periode. Penyusunannya dimulai dari anggaran penjualan, karena hampir semua angka lain bergantung pada perkiraan penjualan. Setelah itu disusun anggaran produksi atau pembelian, anggaran biaya, dan akhirnya anggaran kas serta proyeksi laporan keuangan.',
            'Anggaran kas memperlihatkan kapan uang benar-benar masuk dan keluar. Perusahaan yang untung pun bisa kesulitan kas bila penjualan dilakukan secara kredit sementara pemasok harus dibayar tunai. Karena itu anggaran kas dipakai untuk merencanakan pinjaman jangka pendek atau penempatan kelebihan kas.',
          ],
        ),
        BagianMateri(
          judul: 'Skedul Penerimaan Kas',
          paragraf: [
            'Penerimaan kas dari penjualan dihitung dengan pola penagihan. Misalnya 40% penjualan diterima tunai pada bulan penjualan dan 60% diterima bulan berikutnya. Dengan pola ini, penerimaan setiap bulan berasal dari dua sumber: bagian tunai penjualan bulan itu dan penagihan piutang penjualan bulan sebelumnya.',
            'Pola penagihan diperkirakan dari data historis. Bila sebagian piutang biasanya tidak tertagih, bagian itu dikeluarkan dari perkiraan penerimaan.',
          ],
          tabel: TabelMateri(
            kolom: ['Keterangan (juta)', 'Januari', 'Februari', 'Maret'],
            baris: [
              ['Penjualan (Desember: 90)', '100', '120', '150'],
              ['40% tunai bulan ini', '40', '48', '60'],
              ['60% penjualan bulan lalu', '54', '60', '72'],
              ['Total penerimaan', '94', '108', '132'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menyusun Anggaran Kas Tiga Bulan',
          paragraf: [
            'Anggaran kas disusun per bulan: saldo awal ditambah penerimaan, dikurangi pengeluaran (pembayaran pembelian, gaji, sewa, dan biaya operasional tunai lainnya). Penyusutan tidak dimasukkan karena bukan pengeluaran kas. Bila hasilnya di bawah saldo minimum yang ditetapkan, direncanakan pinjaman; bila di atas, kelebihannya dapat dipakai melunasi pinjaman.',
            'Contoh berikut memakai saldo awal Januari Rp 20 juta, saldo minimum Rp 15 juta, pinjaman dalam kelipatan Rp 5 juta, dan bunga diabaikan agar perhitungan mudah diikuti.',
          ],
          contoh: ContohSoal(
            soal: 'Dengan penerimaan dari tabel sebelumnya, pembayaran pembelian Januari–Maret Rp 75, 65, dan 80 juta, serta biaya operasional tunai Rp 30 juta per bulan, susun anggaran kas dan tentukan pinjaman yang dibutuhkan.',
            pembahasan:
                'Januari: 20 + 94 = 114; pengeluaran 75 + 30 = 105; sisa 9 < 15 → pinjam 10 (kelipatan 5) → saldo akhir 19.\n'
                'Februari: 19 + 108 = 127; pengeluaran 65 + 30 = 95; sisa 32; lunasi pinjaman 10 → saldo akhir 22.\n'
                'Maret: 22 + 132 = 154; pengeluaran 80 + 30 = 110 → saldo akhir 44.\n'
                'Pinjaman sementara Rp 10 juta dibutuhkan hanya pada Januari.',
          ),
        ),
        BagianMateri(
          judul: 'Anggaran Fleksibel dan Analisis Varians',
          paragraf: [
            'Anggaran statis disusun untuk satu tingkat kegiatan. Bila penjualan nyata berbeda jauh, membandingkan biaya nyata dengan anggaran statis menyesatkan: biaya bahan pasti naik bila produksi naik. Anggaran fleksibel menyesuaikan biaya variabel dengan tingkat kegiatan nyata, sedangkan biaya tetap tidak berubah.',
            'Varians adalah selisih antara realisasi dan anggaran fleksibel. Varians disebut menguntungkan bila biaya lebih rendah atau pendapatan lebih tinggi daripada anggaran, dan tidak menguntungkan bila sebaliknya. Varians besar ditelusuri penyebabnya, misalnya kenaikan harga bahan atau pemborosan pemakaian, lalu menjadi bahan perbaikan anggaran periode berikutnya.',
          ],
          rumus: [
            'Anggaran fleksibel = biaya tetap + biaya variabel per unit × unit nyata',
          ],
        ),
      ],
      ringkasan: [
        'Anggaran induk dimulai dari anggaran penjualan dan berakhir di anggaran kas serta proyeksi laporan.',
        'Penerimaan kas mengikuti pola penagihan penjualan tunai dan kredit.',
        'Anggaran kas: saldo awal + penerimaan − pengeluaran, lalu atur pinjaman terhadap saldo minimum.',
        'Anggaran fleksibel membuat analisis varians lebih adil.',
      ],
    ),

    // ---------------- Akuntansi Forensik ----------------
    Materi(
      id: 'm-ak603',
      judul: 'Segitiga Kecurangan dan Deteksi Kecurangan',
      mataKuliah: 'Akuntansi Forensik',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Jenis-jenis Kecurangan',
          paragraf: [
            'Akuntansi forensik menerapkan keahlian akuntansi, audit, dan investigasi untuk masalah yang mungkin berujung pada proses hukum. Kecurangan (fraud) dalam organisasi biasanya dikelompokkan menjadi tiga: korupsi (misalnya suap dan konflik kepentingan), penyalahgunaan aset (misalnya penggelapan kas, persediaan, atau pembayaran fiktif), dan kecurangan laporan keuangan (misalnya pendapatan fiktif atau beban yang disembunyikan).',
            'Penyalahgunaan aset paling sering terjadi tetapi kerugian per kasus umumnya kecil, sedangkan kecurangan laporan keuangan lebih jarang tetapi kerugiannya bisa sangat besar karena menyesatkan investor dan kreditur.',
          ],
        ),
        BagianMateri(
          judul: 'Segitiga Kecurangan',
          paragraf: [
            'Teori segitiga kecurangan menjelaskan tiga kondisi yang biasanya ada ketika seseorang berbuat curang. Tekanan adalah motif, misalnya utang pribadi atau target penjualan yang tidak realistis. Kesempatan muncul dari pengendalian internal yang lemah, misalnya satu orang mencatat sekaligus menyimpan kas. Rasionalisasi adalah pembenaran dalam pikiran pelaku, seperti "saya hanya meminjam" atau "perusahaan tidak menghargai kerja saya".',
            'Dari ketiganya, kesempatan adalah unsur yang paling bisa dikendalikan organisasi melalui pemisahan tugas, otorisasi, rekonsiliasi rutin, dan audit mendadak. Pengembangan teori ini menambahkan unsur kemampuan pelaku, seperti jabatan dan keahlian teknis untuk menyembunyikan kecurangan.',
          ],
          tabel: TabelMateri(
            kolom: ['Unsur', 'Contoh tanda', 'Pengendalian'],
            baris: [
              [
                'Tekanan',
                'Bonus manajer bergantung penuh pada laba',
                'Target yang realistis dan ukuran kinerja beragam',
              ],
              [
                'Kesempatan',
                'Kasir juga mencatat jurnal kas',
                'Pemisahan tugas dan rekonsiliasi harian',
              ],
              [
                'Rasionalisasi',
                'Budaya "semua orang juga melakukannya"',
                'Kode etik dan teladan pimpinan',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Tanda Bahaya dan Analisis Data',
          paragraf: [
            'Tanda bahaya (red flags) tidak membuktikan kecurangan, tetapi menunjukkan area yang perlu diperiksa lebih dalam. Contohnya pendapatan naik tajam sementara arus kas operasi turun, piutang tumbuh jauh lebih cepat daripada penjualan, banyak transaksi bernilai bulat tepat di bawah batas otorisasi, atau pemasok baru dengan alamat yang sama dengan alamat karyawan.',
            'Salah satu teknik analisis data adalah hukum Benford. Pada banyak kumpulan data keuangan alami, angka pertama 1 muncul sekitar 30%, sedangkan angka 9 hanya sekitar 4,6%. Bila data pembayaran menyimpang jauh dari pola ini, misalnya terlalu banyak angka yang diawali 4 karena batas otorisasi Rp 5 juta, transaksi tersebut diuji lebih lanjut.',
          ],
          rumus: ['Benford: P(d) = log₁₀(1 + 1/d), d = 1 … 9'],
          contoh: ContohSoal(
            soal: 'Hitung peluang angka pertama 1, 2, dan 9 menurut hukum Benford.',
            pembahasan:
                'P(1) = log₁₀(2) ≈ 0,301 → 30,1%.\n'
                'P(2) = log₁₀(1,5) ≈ 0,176 → 17,6%.\n'
                'P(9) = log₁₀(10/9) ≈ 0,046 → 4,6%.',
          ),
        ),
        BagianMateri(
          judul: 'Investigasi dan Pelaporan',
          paragraf: [
            'Investigasi dimulai dari dugaan yang cukup beralasan, lalu menyusun hipotesis tentang cara kecurangan dilakukan. Bukti dikumpulkan dari dokumen, data elektronik, konfirmasi pihak ketiga, dan wawancara. Bukti elektronik harus dijaga keutuhannya, misalnya dengan menyalin data tanpa mengubahnya dan mencatat siapa yang memegang bukti (chain of custody).',
            'Wawancara biasanya dimulai dari saksi netral dan diakhiri dengan pihak yang diduga terlibat. Laporan investigasi menyajikan fakta dan bukti secara objektif tanpa menyimpulkan kesalahan hukum, karena putusan bersalah adalah wewenang pengadilan. Saluran pelaporan pelanggaran (whistleblowing) yang melindungi pelapor terbukti menjadi salah satu sumber penemuan kecurangan yang paling efektif.',
          ],
        ),
      ],
      ringkasan: [
        'Kecurangan: korupsi, penyalahgunaan aset, dan kecurangan laporan keuangan.',
        'Segitiga kecurangan: tekanan, kesempatan, dan rasionalisasi.',
        'Red flags dan analisis data seperti hukum Benford menunjukkan area yang perlu diperiksa.',
        'Investigasi menjaga keutuhan bukti dan melaporkan fakta secara objektif.',
      ],
    ),

    // ---------------- Akuntansi Syariah ----------------
    Materi(
      id: 'm-ak605',
      judul: 'Akuntansi Akad Murabahah',
      mataKuliah: 'Akuntansi Syariah',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Prinsip Transaksi Syariah',
          paragraf: [
            'Akuntansi syariah mencatat transaksi yang dijalankan sesuai prinsip syariah, yaitu bebas dari riba (tambahan atas pinjaman), gharar (ketidakjelasan objek atau harga), dan maysir (spekulasi untung-untungan). Karena itu lembaga keuangan syariah tidak meminjamkan uang dengan bunga, melainkan memakai akad jual beli, bagi hasil, atau sewa.',
            'Akad jual beli meliputi murabahah, salam, dan istishna. Akad bagi hasil meliputi mudharabah dan musyarakah. Akad sewa disebut ijarah. Setiap akad punya standar akuntansinya; dengan penomoran PSAK yang berlaku sejak 1 Januari 2024, standar akuntansi syariah bernomor 4xx, misalnya PSAK 402 untuk murabahah.',
          ],
        ),
        BagianMateri(
          judul: 'Karakteristik Murabahah',
          paragraf: [
            'Murabahah adalah jual beli barang dengan harga perolehan ditambah margin keuntungan yang disepakati, dan penjual wajib memberitahukan harga perolehannya kepada pembeli. Pada pembiayaan murabahah, bank syariah membeli barang yang dibutuhkan nasabah, lalu menjualnya kepada nasabah dengan pembayaran angsuran.',
            'Setelah akad ditandatangani, harga jual tidak boleh berubah walaupun nasabah membayar lebih cepat atau lebih lambat. Inilah perbedaan utama dengan kredit berbunga, yang jumlah bunganya bisa berubah mengikuti sisa pinjaman dan suku bunga.',
          ],
          contoh: ContohSoal(
            soal: 'Bank syariah membeli sepeda motor Rp 24 juta untuk nasabah, lalu menjualnya dengan margin Rp 3,6 juta, diangsur 12 bulan. Hitung harga jual, angsuran, serta bagian pokok dan margin per bulan bila margin diakui merata.',
            pembahasan:
                'Harga jual = 24 + 3,6 = Rp 27,6 juta.\n'
                'Angsuran = 27,6 / 12 = Rp 2,3 juta per bulan.\n'
                'Pokok = 24 / 12 = Rp 2,0 juta; margin = 3,6 / 12 = Rp 0,3 juta per bulan.',
          ),
        ),
        BagianMateri(
          judul: 'Jurnal Transaksi Murabahah',
          paragraf: [
            'Saat membeli barang, bank mencatat aset murabahah sebesar harga perolehan. Saat akad dengan nasabah, aset itu dihapus dan diganti piutang murabahah sebesar harga jual, sedangkan margin dicatat sebagai margin murabahah tangguhan, yaitu pendapatan yang belum diakui. Penyajian piutang di laporan posisi keuangan adalah piutang dikurangi margin tangguhan.',
            'Setiap angsuran mengurangi piutang dan memindahkan sebagian margin tangguhan menjadi pendapatan. Contoh ini mengakui margin secara merata selama masa angsuran; dalam praktik, metode pengakuan margin mengikuti ketentuan standar dan kebijakan entitas.',
          ],
          tabel: TabelMateri(
            kolom: ['Transaksi', 'Akun', 'Debit (juta)', 'Kredit (juta)'],
            baris: [
              ['Membeli motor', 'Aset murabahah', '24,0', ''],
              ['', 'Kas', '', '24,0'],
              ['Akad dengan nasabah', 'Piutang murabahah', '27,6', ''],
              ['', 'Aset murabahah', '', '24,0'],
              ['', 'Margin murabahah tangguhan', '', '3,6'],
              ['Angsuran ke-1', 'Kas', '2,3', ''],
              ['', 'Piutang murabahah', '', '2,3'],
              ['', 'Margin murabahah tangguhan', '0,3', ''],
              ['', 'Pendapatan margin murabahah', '', '0,3'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Uang Muka, Potongan, dan Denda',
          paragraf: [
            'Bank boleh meminta uang muka dari nasabah sebagai tanda keseriusan. Uang muka dicatat sebagai liabilitas sampai akad terjadi, lalu mengurangi piutang murabahah. Bila nasabah membatalkan pesanan, uang muka dapat dipakai menutup kerugian riil bank dan sisanya dikembalikan.',
            'Bank boleh memberi potongan pelunasan bila nasabah melunasi lebih cepat, tetapi potongan itu tidak boleh diperjanjikan di awal akad. Denda atas nasabah mampu yang sengaja menunda pembayaran tidak boleh diakui sebagai pendapatan bank; denda itu disalurkan sebagai dana kebajikan untuk kepentingan sosial.',
          ],
        ),
      ],
      ringkasan: [
        'Transaksi syariah bebas riba, gharar, dan maysir.',
        'Murabahah: harga perolehan + margin yang disepakati dan diungkapkan; harga jual tetap setelah akad.',
        'Saat akad: piutang murabahah sebesar harga jual dan margin murabahah tangguhan.',
        'Angsuran memindahkan margin tangguhan menjadi pendapatan; denda menjadi dana kebajikan.',
      ],
    ),

    // ---------------- Audit Sistem Informasi ----------------
    Materi(
      id: 'm-ak701',
      judul: 'Audit Pengendalian Akses dan Log Aktivitas',
      mataKuliah: 'Audit Sistem Informasi',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Pengendalian Umum dan Pengendalian Aplikasi',
          paragraf: [
            'Ketika pencatatan akuntansi dilakukan dengan sistem komputer, auditor perlu menilai pengendalian teknologi informasinya. Pengendalian umum TI (IT general controls) berlaku untuk seluruh sistem, terutama pengendalian akses, pengendalian perubahan program, dan pengendalian operasi seperti pencadangan data. Pengendalian aplikasi berlaku di dalam satu aplikasi, misalnya validasi masukan, otorisasi transaksi, dan kelengkapan pemrosesan.',
            'Pengendalian umum adalah fondasi. Bila siapa pun bisa masuk sebagai administrator atau mengubah program tanpa persetujuan, pengendalian aplikasi yang baik pun tidak bisa diandalkan, karena aturan di dalam aplikasi bisa dinonaktifkan.',
          ],
        ),
        BagianMateri(
          judul: 'Prinsip Pengendalian Akses',
          paragraf: [
            'Pengendalian akses memastikan hanya orang yang berwenang yang dapat melihat atau mengubah data, dan hanya sesuai tugasnya. Prinsip utamanya adalah hak akses minimum (least privilege), pemisahan tugas (segregation of duties), autentikasi yang kuat, dan peninjauan hak akses secara berkala, misalnya setiap kuartal.',
            'Pemisahan tugas di sistem dapat dipetakan dengan matriks peran. Kombinasi hak yang berbahaya, seperti membuat data pemasok sekaligus menyetujui pembayaran, harus dicegah karena memungkinkan satu orang membuat pemasok fiktif lalu membayarnya.',
          ],
          tabel: TabelMateri(
            kolom: ['Peran', 'Buat pemasok', 'Catat faktur', 'Setujui bayar'],
            baris: [
              ['Staf pembelian', 'Ya', 'Tidak', 'Tidak'],
              ['Staf utang usaha', 'Tidak', 'Ya', 'Tidak'],
              ['Manajer keuangan', 'Tidak', 'Tidak', 'Ya'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Prosedur Pengujian Akses',
          paragraf: [
            'Prosedur pengujian yang umum adalah: membandingkan daftar akun aktif dengan daftar karyawan dari bagian SDM untuk menemukan akun milik karyawan yang sudah keluar, memeriksa akun dengan hak administrator, menguji apakah kombinasi hak yang dilarang benar-benar diblokir, dan memeriksa bukti peninjauan hak akses oleh atasan.',
            'Log aktivitas (audit trail) diperiksa untuk melihat siapa melakukan apa dan kapan, misalnya transaksi yang dibuat di luar jam kerja, perubahan data induk pemasok, atau masuk dengan akun bersama. Log hanya berguna bila tidak dapat diubah oleh pengguna biasa dan disimpan cukup lama.',
          ],
          contoh: ContohSoal(
            soal: 'Dari 120 akun aktif di sistem akuntansi, 4 akun ternyata milik karyawan yang sudah keluar, dan 1 di antaranya dipakai masuk 2 minggu setelah karyawan itu keluar. Hitung persentase akun tidak sah dan jelaskan maknanya.',
            pembahasan:
                'Persentase = 4 / 120 × 100% ≈ 3,3%.\n'
                'Persentase kecil, tetapi satu akun dipakai setelah karyawan keluar: ada akses tidak sah nyata.\n'
                'Pengendalian penonaktifan akun tidak efektif, sehingga auditor memperluas pengujian ke transaksi yang dibuat dengan akun itu.',
          ),
        ),
        BagianMateri(
          judul: 'Menyusun Temuan Audit',
          paragraf: [
            'Temuan audit disusun dengan lima unsur. Kondisi adalah apa yang ditemukan, kriteria adalah aturan atau standar yang seharusnya, sebab menjelaskan mengapa kondisi terjadi, akibat menjelaskan risiko atau kerugian yang timbul, dan rekomendasi adalah perbaikan yang diusulkan.',
            'Untuk temuan akun karyawan keluar, kondisinya 4 akun masih aktif; kriterianya akun harus dinonaktifkan pada hari terakhir kerja; sebabnya tidak ada pemberitahuan otomatis dari bagian SDM ke bagian TI; akibatnya risiko transaksi tidak sah; dan rekomendasinya menghubungkan proses keluar karyawan dengan penonaktifan akun serta meninjau akses setiap kuartal. Tanggapan manajemen dan batas waktu perbaikan dicantumkan di laporan.',
          ],
        ),
      ],
      ringkasan: [
        'Pengendalian umum TI (akses, perubahan program, operasi) menjadi fondasi pengendalian aplikasi.',
        'Prinsip akses: hak minimum, pemisahan tugas, autentikasi kuat, dan peninjauan berkala.',
        'Uji akses dengan mencocokkan akun aktif dengan data karyawan dan memeriksa log aktivitas.',
        'Temuan audit memuat kondisi, kriteria, sebab, akibat, dan rekomendasi.',
      ],
    ),

    // ---------------- Topik Khusus Akuntansi ----------------
    Materi(
      id: 'm-ak702',
      judul: 'Membaca Laporan Keberlanjutan',
      mataKuliah: 'Topik Khusus Akuntansi',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Dari Laba ke Keberlanjutan',
          paragraf: [
            'Laporan keuangan menjelaskan kinerja ekonomi, tetapi pemangku kepentingan juga ingin tahu dampak perusahaan terhadap lingkungan dan masyarakat. Konsep triple bottom line menilai perusahaan dari tiga sisi: ekonomi (profit), sosial (people), dan lingkungan (planet). Investor sering menyebut aspek nonkeuangan ini sebagai ESG: environmental, social, dan governance.',
            'Laporan keberlanjutan menyajikan kebijakan, kinerja, dan target perusahaan pada isu-isu tersebut, misalnya emisi gas rumah kaca, pemakaian air, keselamatan kerja, dan tata kelola. Di Indonesia, peraturan OJK tentang keuangan berkelanjutan sejak 2017 mewajibkan lembaga jasa keuangan, emiten, dan perusahaan publik menerbitkan laporan keberlanjutan.',
          ],
        ),
        BagianMateri(
          judul: 'Standar dan Materialitas',
          paragraf: [
            'Standar pelaporan keberlanjutan yang banyak dipakai adalah GRI Standards, yang berfokus pada dampak perusahaan terhadap ekonomi, lingkungan, dan masyarakat. Pada 2023, ISSB menerbitkan IFRS S1 dan IFRS S2 yang berfokus pada informasi keberlanjutan yang memengaruhi nilai perusahaan bagi investor, termasuk risiko iklim. Indonesia mengembangkan standar pengungkapan keberlanjutan nasional yang mengacu pada standar internasional tersebut.',
            'Laporan tidak membahas semua isu, melainkan topik yang material. Penilaian materialitas mengidentifikasi topik yang paling penting bagi pemangku kepentingan dan yang paling besar dampaknya. Bagi perusahaan tambang, emisi dan reklamasi lahan material; bagi bank, pembiayaan berkelanjutan dan perlindungan data nasabah lebih material.',
          ],
        ),
        BagianMateri(
          judul: 'Membaca Indikator Lingkungan',
          paragraf: [
            'Emisi gas rumah kaca dilaporkan dalam ton setara CO₂ (tCO₂e) dan dibagi menjadi tiga cakupan. Cakupan 1 adalah emisi langsung dari sumber milik perusahaan, seperti bahan bakar genset dan kendaraan. Cakupan 2 adalah emisi tidak langsung dari listrik yang dibeli. Cakupan 3 adalah emisi lain di rantai nilai, seperti transportasi pemasok dan pemakaian produk oleh pelanggan.',
            'Angka emisi absolut sulit dibandingkan antarperusahaan yang ukurannya berbeda. Karena itu dipakai intensitas emisi, yaitu emisi dibagi ukuran kegiatan seperti pendapatan atau jumlah produksi. Perhatikan juga apakah tahun dasar, batas pelaporan, dan metode perhitungannya konsisten dari tahun ke tahun.',
          ],
          rumus: ['Intensitas emisi = total emisi (tCO₂e) / ukuran kegiatan'],
          contoh: ContohSoal(
            soal: 'PT Hijau Lestari (fiktif) melaporkan emisi cakupan 1 dan 2 sebesar 12.500 tCO₂e dengan pendapatan Rp 2,5 triliun. Hitung intensitas emisi per Rp 1 miliar pendapatan.',
            pembahasan:
                'Rp 2,5 triliun = 2.500 × Rp 1 miliar.\n'
                'Intensitas = 12.500 / 2.500 = 5 tCO₂e per Rp 1 miliar pendapatan.',
          ),
        ),
        BagianMateri(
          judul: 'Menilai Kualitas Laporan',
          paragraf: [
            'Laporan keberlanjutan yang berkualitas menyajikan data kuantitatif yang dapat dibandingkan antartahun, target yang jelas, dan juga kinerja yang buruk, bukan hanya kabar baik. Waspadai greenwashing, yaitu klaim ramah lingkungan yang tidak didukung data, misalnya foto penanaman pohon yang menonjol tetapi data emisi tidak diungkapkan.',
            'Keandalan laporan meningkat bila diverifikasi pihak independen (assurance). Akuntan berperan penting di sini, karena prinsip yang dipakai mirip dengan audit laporan keuangan: bukti yang cukup, pengendalian atas pengumpulan data, dan konsistensi metode.',
          ],
        ),
      ],
      ringkasan: [
        'Triple bottom line dan ESG menilai perusahaan dari sisi ekonomi, sosial, lingkungan, dan tata kelola.',
        'GRI berfokus pada dampak; IFRS S1 dan S2 (2023) berfokus pada informasi bagi investor.',
        'Emisi dibagi cakupan 1, 2, dan 3; intensitas emisi memudahkan perbandingan.',
        'Laporan berkualitas memuat data terbanding, target, dan assurance independen.',
      ],
    ),

    // ---------------- Kapita Selekta Akuntansi ----------------
    Materi(
      id: 'm-ak801',
      judul: 'Konvergensi PSAK dengan IFRS',
      mataKuliah: 'Kapita Selekta Akuntansi',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Mengapa Standar Dikonvergensikan',
          paragraf: [
            'IFRS (International Financial Reporting Standards) adalah standar akuntansi yang dipakai di banyak negara. Konvergensi berarti menyelaraskan standar nasional dengan IFRS agar laporan keuangan perusahaan Indonesia dapat dibandingkan dengan perusahaan di negara lain, sehingga memudahkan investor asing dan perusahaan yang mencari pendanaan internasional.',
            'Indonesia menempuh konvergensi secara bertahap, bukan mengadopsi IFRS secara langsung tanpa penyesuaian. Standar disusun oleh Dewan Standar Akuntansi Keuangan Ikatan Akuntan Indonesia dengan mengacu pada IFRS, tetapi tetap memperhatikan kondisi lokal, misalnya adanya standar akuntansi syariah yang tidak ada padanannya di IFRS.',
          ],
        ),
        BagianMateri(
          judul: 'Penomoran PSAK Sejak 2024',
          paragraf: [
            'Sejak 1 Januari 2024, PSAK memakai penomoran baru agar keterkaitannya dengan IFRS mudah dikenali. PSAK yang mengacu pada IFRS bernomor 1xx, yang mengacu pada IAS bernomor 2xx, dan standar akuntansi syariah bernomor 4xx. Isi standar tidak berubah karena penomoran ini; yang berubah hanya nomornya.',
            'Saat membaca buku atau laporan lama, kenali kedua nomornya agar tidak bingung. Tabel di bawah memuat beberapa contoh yang sering dipakai.',
          ],
          tabel: TabelMateri(
            kolom: ['Topik', 'Nomor sejak 2024', 'Nomor lama', 'Acuan'],
            baris: [
              ['Penyajian laporan keuangan', 'PSAK 201', 'PSAK 1', 'IAS 1'],
              ['Instrumen keuangan', 'PSAK 109', 'PSAK 71', 'IFRS 9'],
              [
                'Laporan keuangan konsolidasian',
                'PSAK 110',
                'PSAK 65',
                'IFRS 10',
              ],
              [
                'Pendapatan dari kontrak dengan pelanggan',
                'PSAK 115',
                'PSAK 72',
                'IFRS 15',
              ],
              ['Sewa', 'PSAK 116', 'PSAK 73', 'IFRS 16'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Dampak pada Penyajian: Contoh Sewa',
          paragraf: [
            'Konvergensi dapat mengubah angka laporan keuangan secara berarti. Contoh yang paling terasa adalah standar sewa (PSAK 116). Dulu, sebagian besar sewa gedung dan kendaraan diperlakukan sebagai sewa operasi dan hanya dicatat sebagai beban sewa. Sekarang, penyewa mengakui aset hak guna dan liabilitas sewa sebesar nilai kini pembayaran sewa untuk hampir semua sewa, kecuali sewa jangka pendek dan aset bernilai rendah.',
            'Akibatnya aset dan liabilitas perusahaan naik, rasio utang memburuk, dan beban sewa digantikan beban penyusutan aset hak guna serta beban bunga liabilitas sewa. Analis harus memperhatikan perubahan ini saat membandingkan rasio keuangan sebelum dan sesudah standar berlaku.',
          ],
          rumus: ['Liabilitas sewa awal = pembayaran × [1 − (1 + i)^−n] / i'],
          contoh: ContohSoal(
            soal: 'Perusahaan menyewa gedung 3 tahun dengan pembayaran Rp 100 juta setiap akhir tahun dan suku bunga diskonto 10%. Hitung liabilitas sewa awal, beban bunga tahun pertama, dan penyusutan aset hak guna per tahun (garis lurus).',
            pembahasan:
                'Liabilitas = 100 × [1 − 1,1^−3] / 0,1 = 100 × 2,4869 = Rp 248,69 juta (aset hak guna sama).\n'
                'Bunga tahun 1 = 10% × 248,69 = Rp 24,87 juta; saldo akhir = 248,69 + 24,87 − 100 = Rp 173,55 juta.\n'
                'Penyusutan = 248,69 / 3 = Rp 82,90 juta per tahun.\n'
                'Beban tahun 1 = 24,87 + 82,90 = Rp 107,77 juta, lebih besar dari beban sewa lama Rp 100 juta.',
          ),
        ),
        BagianMateri(
          judul: 'Pendapatan dengan Model Lima Langkah',
          paragraf: [
            'Standar pendapatan (PSAK 115) memakai model lima langkah: identifikasi kontrak dengan pelanggan, identifikasi kewajiban pelaksanaan, tentukan harga transaksi, alokasikan harga ke setiap kewajiban pelaksanaan, lalu akui pendapatan saat atau selama kewajiban dipenuhi. Model ini berlaku sama untuk penjualan barang, jasa, maupun paket gabungan.',
            'Contohnya, penjualan laptop seharga Rp 15 juta yang sudah termasuk layanan perawatan dua tahun memuat dua kewajiban pelaksanaan. Harga dialokasikan berdasarkan harga jual berdiri sendiri masing-masing; bagian laptop diakui saat diserahkan, sedangkan bagian perawatan diakui bertahap selama dua tahun. Dengan standar lama, seluruh Rp 15 juta mungkin langsung diakui saat penjualan.',
          ],
        ),
      ],
      ringkasan: [
        'Konvergensi menyelaraskan PSAK dengan IFRS dengan tetap memperhatikan kondisi lokal.',
        'Sejak 1 Januari 2024: IFRS → PSAK 1xx, IAS → PSAK 2xx, syariah → PSAK 4xx.',
        'PSAK 116 membuat penyewa mengakui aset hak guna dan liabilitas sewa.',
        'PSAK 115 mengakui pendapatan dengan model lima langkah.',
      ],
    ),
  ];
}
