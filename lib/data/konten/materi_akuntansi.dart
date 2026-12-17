import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Akuntansi yang punya sirkel (6-E4).
class MateriAkuntansi {
  MateriAkuntansi._();

  static const daftar = <Materi>[
    // ---------------- Pengantar Akuntansi I ----------------
    Materi(
      id: 'm-ak101',
      judul: 'Persamaan Akuntansi dan Jurnal Umum',
      mataKuliah: 'Pengantar Akuntansi I',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Persamaan Dasar Akuntansi',
          paragraf: [
            'Akuntansi mencatat, mengelompokkan, dan melaporkan transaksi keuangan agar pemilik, kreditur, dan pihak lain dapat mengambil keputusan. Seluruh pencatatan berpijak pada satu persamaan: aset sama dengan liabilitas ditambah ekuitas. Aset adalah sumber daya yang dikuasai usaha, seperti kas, perlengkapan, dan peralatan. Liabilitas adalah kewajiban kepada pihak lain, seperti utang usaha. Ekuitas adalah hak pemilik atas aset setelah dikurangi liabilitas.',
            'Ekuitas bertambah karena setoran pemilik dan pendapatan, serta berkurang karena prive (pengambilan pribadi pemilik) dan beban. Karena itu persamaan dapat diperluas seperti rumus kedua di bawah.',
            'Setiap transaksi selalu memengaruhi minimal dua akun, dan persamaan harus tetap seimbang setelah transaksi dicatat. Inilah dasar sistem pencatatan berpasangan (double entry).',
          ],
          rumus: [
            'Aset = Liabilitas + Ekuitas',
            'Aset = Liabilitas + Modal + Pendapatan − Beban − Prive',
          ],
        ),
        BagianMateri(
          judul: 'Menganalisis Transaksi',
          paragraf: [
            'Untuk menganalisis transaksi, tanyakan akun apa yang terpengaruh, apakah bertambah atau berkurang, dan apakah persamaan tetap seimbang. Contoh berikut adalah usaha jasa fotokopi milik Rina pada bulan pertama: (1) Rina menyetor kas Rp 20.000.000 sebagai modal; (2) membeli mesin fotokopi tunai Rp 8.000.000; (3) membeli kertas dan tinta secara kredit Rp 1.500.000; (4) menerima pendapatan jasa tunai Rp 3.000.000; (5) membayar listrik Rp 500.000.',
            'Perhatikan bahwa transaksi (2) hanya menukar satu aset dengan aset lain sehingga total aset tidak berubah, sedangkan pendapatan dan beban mengubah ekuitas. Pada akhir bulan, total aset Rp 24.000.000 sama dengan liabilitas Rp 1.500.000 ditambah ekuitas Rp 22.500.000.',
          ],
          tabel: TabelMateri(
            kolom: [
              'No',
              'Kas',
              'Perlengkapan',
              'Peralatan',
              'Utang',
              'Ekuitas',
            ],
            baris: [
              ['1', '+20.000.000', '', '', '', '+20.000.000 (modal)'],
              ['2', '−8.000.000', '', '+8.000.000', '', ''],
              ['3', '', '+1.500.000', '', '+1.500.000', ''],
              ['4', '+3.000.000', '', '', '', '+3.000.000 (pendapatan)'],
              ['5', '−500.000', '', '', '', '−500.000 (beban)'],
              [
                'Saldo',
                '14.500.000',
                '1.500.000',
                '8.000.000',
                '1.500.000',
                '22.500.000',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Aturan Debit dan Kredit',
          paragraf: [
            'Dalam pembukuan, setiap akun memiliki sisi kiri (debit) dan sisi kanan (kredit). Debit dan kredit hanyalah nama sisi, bukan berarti bertambah atau berkurang. Apakah suatu akun bertambah di debit atau di kredit bergantung pada kelompok akunnya. Saldo normal adalah sisi tempat akun itu bertambah.',
            'Cara mudah mengingatnya: akun di sisi kiri persamaan (aset) bertambah di debit, sedangkan akun di sisi kanan (liabilitas dan ekuitas) bertambah di kredit. Beban dan prive mengurangi ekuitas sehingga bertambah di debit, sedangkan pendapatan menambah ekuitas sehingga bertambah di kredit. Dalam setiap transaksi, total debit harus sama dengan total kredit.',
          ],
          tabel: TabelMateri(
            kolom: ['Kelompok akun', 'Bertambah', 'Berkurang', 'Saldo normal'],
            baris: [
              ['Aset', 'Debit', 'Kredit', 'Debit'],
              ['Liabilitas', 'Kredit', 'Debit', 'Kredit'],
              ['Modal', 'Kredit', 'Debit', 'Kredit'],
              ['Pendapatan', 'Kredit', 'Debit', 'Kredit'],
              ['Beban dan prive', 'Debit', 'Kredit', 'Debit'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Jurnal Umum',
          paragraf: [
            'Jurnal umum mencatat transaksi secara kronologis sebelum dipindahkan (diposting) ke buku besar. Setiap entri memuat tanggal, nama akun yang didebit (ditulis lebih dulu, rata kiri), nama akun yang dikredit (ditulis menjorok ke kanan), jumlah, dan keterangan singkat. Penulisan yang konsisten memudahkan pemeriksaan dan penelusuran kembali.',
            'Setelah diposting, saldo setiap akun di buku besar dirangkum dalam neraca saldo. Bila total debit dan kredit neraca saldo tidak sama, pasti ada kesalahan pencatatan, misalnya jumlah tertukar atau akun hanya dicatat di satu sisi. Namun neraca saldo yang seimbang belum menjamin pencatatan benar, karena kesalahan memilih akun tidak terdeteksi oleh keseimbangan.',
          ],
          contoh: ContohSoal(
            soal: 'Buat jurnal umum untuk transaksi (2), (3), dan (4) usaha fotokopi Rina.',
            pembahasan:
                '(2) Peralatan — debit 8.000.000; Kas — kredit 8.000.000.\n'
                '(3) Perlengkapan — debit 1.500.000; Utang usaha — kredit 1.500.000.\n'
                '(4) Kas — debit 3.000.000; Pendapatan jasa — kredit 3.000.000.\n'
                'Setiap entri seimbang: total debit sama dengan total kredit.',
          ),
        ),
      ],
      ringkasan: [
        'Aset = Liabilitas + Ekuitas dan selalu seimbang setelah setiap transaksi.',
        'Pendapatan menambah ekuitas; beban dan prive menguranginya.',
        'Aset, beban, dan prive bertambah di debit; liabilitas, modal, dan pendapatan di kredit.',
        'Jurnal umum mencatat transaksi kronologis sebelum diposting ke buku besar.',
      ],
    ),

    // ---------------- Pengantar Akuntansi II ----------------
    Materi(
      id: 'm-ak201',
      judul: 'Penyesuaian dan Penyusunan Laporan Keuangan',
      mataKuliah: 'Pengantar Akuntansi II',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Dari Neraca Saldo ke Penyesuaian',
          paragraf: [
            'Laporan keuangan disusun dengan dasar akrual: pendapatan diakui saat jasa diberikan dan beban diakui saat manfaatnya dipakai, bukan saat kas diterima atau dibayar. Karena itu, pada akhir periode beberapa saldo di neraca saldo belum menggambarkan keadaan sebenarnya dan perlu jurnal penyesuaian.',
            'Penyesuaian yang paling umum adalah perlengkapan yang terpakai, beban dibayar di muka yang sudah lewat masanya, penyusutan aset tetap, beban yang masih harus dibayar (misalnya gaji yang belum dibayar), dan pendapatan yang masih harus diterima.',
            'Contoh di materi ini memakai usaha jasa dengan neraca saldo akhir bulan: Kas Rp 24.500.000, Perlengkapan Rp 1.000.000, Peralatan Rp 12.000.000, Utang usaha Rp 2.000.000, Modal Rp 30.000.000, Prive Rp 1.000.000, Pendapatan jasa Rp 12.000.000, Beban gaji Rp 4.000.000, dan Beban sewa Rp 1.500.000. Total debit dan kredit masing-masing Rp 44.000.000.',
          ],
        ),
        BagianMateri(
          judul: 'Jurnal Penyesuaian',
          paragraf: [
            'Data penyesuaian akhir bulan: hasil hitung fisik menunjukkan perlengkapan tersisa Rp 400.000, dan penyusutan peralatan bulan ini Rp 400.000. Perlengkapan yang terpakai adalah selisih saldo buku dan sisa fisik, yaitu Rp 600.000.',
            'Penyusutan dicatat ke akun kontra aset Akumulasi Penyusutan, bukan langsung mengurangi akun Peralatan, agar harga perolehan aset tetap terlihat di neraca. Setiap jurnal penyesuaian selalu melibatkan satu akun neraca dan satu akun laba rugi, dan tidak pernah melibatkan akun kas.',
            'Setelah penyesuaian diposting, disusun neraca saldo setelah penyesuaian yang menjadi sumber langsung penyusunan laporan keuangan.',
          ],
          tabel: TabelMateri(
            kolom: ['Akun', 'Debit', 'Kredit'],
            baris: [
              ['Beban perlengkapan', '600.000', ''],
              ['     Perlengkapan', '', '600.000'],
              ['Beban penyusutan peralatan', '400.000', ''],
              ['     Akumulasi penyusutan peralatan', '', '400.000'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Laporan Laba Rugi dan Perubahan Ekuitas',
          paragraf: [
            'Laporan laba rugi disusun lebih dulu karena hasilnya dibutuhkan laporan lain. Laporan ini memuat pendapatan dikurangi semua beban selama periode, termasuk beban hasil penyesuaian. Bila pendapatan lebih besar daripada beban, hasilnya laba bersih; bila sebaliknya, rugi bersih.',
            'Laporan perubahan ekuitas menunjukkan bagaimana modal awal berubah menjadi modal akhir: ditambah setoran tambahan dan laba bersih, dikurangi prive. Prive tidak termasuk beban, karena pengambilan pribadi pemilik bukan biaya untuk memperoleh pendapatan usaha.',
            'Format laporan laba rugi yang paling sederhana adalah bentuk satu langkah: semua pendapatan dijumlahkan, lalu dikurangi jumlah semua beban. Perusahaan dagang biasanya memakai bentuk bertahap yang memisahkan laba kotor (penjualan dikurangi harga pokok penjualan) dari laba usaha. Apa pun formatnya, judul laporan wajib memuat nama usaha, nama laporan, dan periode, misalnya "untuk bulan yang berakhir 31 Januari".',
          ],
          contoh: ContohSoal(
            soal: 'Susun laba bersih dan modal akhir dari data di atas.',
            pembahasan:
                'Beban: gaji 4.000.000 + sewa 1.500.000 + perlengkapan 600.000 + penyusutan 400.000 = 6.500.000.\n'
                'Laba bersih = 12.000.000 − 6.500.000 = Rp 5.500.000.\n'
                'Modal akhir = 30.000.000 + 5.500.000 − 1.000.000 = Rp 34.500.000.',
          ),
        ),
        BagianMateri(
          judul: 'Laporan Posisi Keuangan',
          paragraf: [
            'Laporan posisi keuangan (neraca) menyajikan aset, liabilitas, dan ekuitas pada tanggal akhir periode. Aset disajikan dengan saldo setelah penyesuaian: perlengkapan sesuai sisa fisik, dan peralatan dikurangi akumulasi penyusutan sehingga terlihat nilai bukunya. Ekuitas diambil dari modal akhir pada laporan perubahan ekuitas.',
            'Total aset harus sama dengan total liabilitas ditambah ekuitas. Bila tidak sama, telusuri kembali: apakah ada penyesuaian yang belum diposting, apakah prive tercatat sebagai beban, atau apakah laba bersih salah dipindahkan. Setelah laporan selesai, akun pendapatan, beban, dan prive ditutup ke modal agar periode berikutnya dimulai dari nol.',
          ],
          tabel: TabelMateri(
            kolom: ['Pos', 'Jumlah (Rp)'],
            baris: [
              ['Kas', '24.500.000'],
              ['Perlengkapan', '400.000'],
              [
                'Peralatan − akumulasi penyusutan',
                '12.000.000 − 400.000 = 11.600.000',
              ],
              ['Total aset', '36.500.000'],
              ['Utang usaha', '2.000.000'],
              ['Modal akhir', '34.500.000'],
              ['Total liabilitas dan ekuitas', '36.500.000'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Dasar akrual mengharuskan penyesuaian di akhir periode.',
        'Jurnal penyesuaian selalu melibatkan akun neraca dan akun laba rugi, tanpa kas.',
        'Urutan laporan: laba rugi, perubahan ekuitas, lalu posisi keuangan.',
        'Prive bukan beban; ia mengurangi modal di laporan perubahan ekuitas.',
      ],
    ),

    // ---------------- Pengantar Ekonomi Mikro ----------------
    Materi(
      id: 'm-ak104',
      judul: 'Elastisitas Harga Permintaan',
      mataKuliah: 'Pengantar Ekonomi Mikro',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Konsep Elastisitas',
          paragraf: [
            'Hukum permintaan menyatakan bahwa jumlah yang diminta turun ketika harga naik, tetapi tidak menjelaskan seberapa besar penurunannya. Elastisitas harga permintaan mengukur kepekaan jumlah yang diminta terhadap perubahan harga, yaitu persentase perubahan jumlah diminta dibagi persentase perubahan harga.',
            'Karena memakai persentase, elastisitas tidak bergantung pada satuan. Elastisitas permintaan beras dalam kilogram dan elastisitas permintaan pulsa dalam gigabita dapat dibandingkan langsung. Nilainya hampir selalu negatif karena harga dan jumlah bergerak berlawanan, sehingga dalam pembahasan biasanya dipakai nilai mutlaknya.',
            'Metode titik tengah (midpoint) dianjurkan karena hasilnya sama, baik harga naik maupun turun. Persentase perubahan dihitung terhadap rata-rata nilai awal dan akhir, bukan terhadap nilai awal saja.',
          ],
          rumus: [
            'Ed = %ΔQ / %ΔP',
            '%ΔQ = (Q2 − Q1) / [(Q1 + Q2)/2] × 100%',
            '%ΔP = (P2 − P1) / [(P1 + P2)/2] × 100%',
          ],
        ),
        BagianMateri(
          judul: 'Kategori Elastisitas',
          paragraf: [
            'Permintaan disebut elastis bila nilai mutlak elastisitas lebih dari 1, artinya jumlah diminta berubah lebih besar daripada perubahan harga. Barang yang memiliki banyak pengganti, seperti satu merek minuman tertentu, biasanya elastis. Permintaan inelastis (nilai mutlak kurang dari 1) terjadi pada kebutuhan pokok atau barang tanpa pengganti dekat, seperti beras, obat, dan bensin dalam jangka pendek.',
            'Elastis uniter (tepat 1) berarti persentase perubahan jumlah sama dengan persentase perubahan harga. Dua kasus ekstrem adalah inelastis sempurna (jumlah tidak berubah sama sekali, kurvanya tegak) dan elastis sempurna (kenaikan harga sedikit saja membuat permintaan hilang, kurvanya mendatar).',
          ],
          tabel: TabelMateri(
            kolom: ['Nilai |Ed|', 'Kategori', 'Contoh'],
            baris: [
              ['> 1', 'Elastis', 'Minuman kemasan merek tertentu'],
              ['= 1', 'Elastis uniter', 'Kasus batas'],
              ['< 1', 'Inelastis', 'Beras, obat-obatan'],
              ['0', 'Inelastis sempurna', 'Obat penyelamat nyawa (mendekati)'],
              [
                '∞',
                'Elastis sempurna',
                'Produk identik di pasar persaingan sempurna',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Elastisitas dan Pendapatan Total',
          paragraf: [
            'Pendapatan total (TR) adalah harga dikali jumlah terjual. Elastisitas menentukan arah perubahan TR ketika harga berubah. Bila permintaan elastis, kenaikan harga menurunkan TR karena penurunan jumlah lebih besar daripada kenaikan harga. Bila permintaan inelastis, kenaikan harga justru menaikkan TR.',
            'Hubungan ini sangat penting bagi keputusan harga. Penjual barang elastis lebih untung dengan menurunkan harga atau memberi diskon untuk menaikkan volume, sedangkan penjual barang inelastis memiliki ruang menaikkan harga. Pemerintah juga memakai konsep ini: cukai lebih efektif menambah penerimaan bila dikenakan pada barang yang permintaannya inelastis.',
          ],
          contoh: ContohSoal(
            soal: 'Harga segelas minuman naik dari Rp 10.000 menjadi Rp 12.000, dan penjualan turun dari 100 menjadi 80 gelas per hari. Hitung elastisitas dengan metode titik tengah dan perubahan pendapatan total.',
            pembahasan:
                '%ΔQ = (80 − 100) / 90 × 100% ≈ −22,2%.\n'
                '%ΔP = 2.000 / 11.000 × 100% ≈ 18,2%.\n'
                'Ed ≈ −22,2 / 18,2 ≈ −1,22, jadi |Ed| > 1 (elastis).\n'
                'TR turun dari 10.000 × 100 = Rp 1.000.000 menjadi 12.000 × 80 = Rp 960.000, sesuai sifat permintaan elastis.',
          ),
        ),
        BagianMateri(
          judul: 'Faktor Penentu Elastisitas',
          paragraf: [
            'Ada empat faktor utama yang menentukan elastisitas. Pertama, ketersediaan barang pengganti: makin banyak pengganti, makin elastis. Kedua, porsi pengeluaran dalam anggaran: barang yang menyita porsi besar pendapatan, seperti sewa rumah, lebih elastis daripada barang murah seperti garam. Ketiga, sifat kebutuhan: barang pokok cenderung inelastis, sedangkan barang mewah cenderung elastis.',
            'Keempat, jangka waktu: permintaan lebih elastis dalam jangka panjang karena konsumen sempat mencari pengganti atau mengubah kebiasaan. Saat harga bensin naik, orang tetap membeli dalam minggu pertama, tetapi dalam beberapa tahun sebagian beralih ke kendaraan yang lebih hemat atau transportasi umum. Definisi pasar juga berpengaruh: permintaan "minuman" secara umum inelastis, tetapi permintaan satu merek minuman tertentu elastis.',
          ],
        ),
      ],
      ringkasan: [
        'Elastisitas = %ΔQ / %ΔP; gunakan metode titik tengah.',
        '|Ed| > 1 elastis, < 1 inelastis, = 1 uniter.',
        'Permintaan elastis: harga naik, pendapatan total turun; inelastis: sebaliknya.',
        'Penentu: barang pengganti, porsi anggaran, sifat kebutuhan, dan jangka waktu.',
      ],
    ),

    // ---------------- Sistem Informasi Akuntansi ----------------
    Materi(
      id: 'm-ak205',
      judul: 'Siklus Pendapatan dan Pengendalian Internal',
      mataKuliah: 'Sistem Informasi Akuntansi',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Siklus Transaksi dalam SIA',
          paragraf: [
            'Sistem informasi akuntansi (SIA) mengumpulkan, mengolah, dan menyimpan data transaksi untuk menghasilkan informasi keuangan yang andal. Transaksi perusahaan dikelompokkan ke dalam lima siklus: siklus pendapatan (menjual dan menerima kas), siklus pengeluaran (membeli dan membayar), siklus produksi (mengubah bahan menjadi produk), siklus sumber daya manusia (penggajian), serta siklus buku besar dan pelaporan.',
            'Setiap siklus memiliki aktivitas, dokumen, dan risiko masing-masing. Data dari empat siklus pertama mengalir ke siklus buku besar untuk disusun menjadi laporan keuangan. Memahami siklus membantu merancang sistem dan pengendalian yang tepat di setiap titik.',
            'Materi ini berfokus pada siklus pendapatan penjualan kredit, karena siklus inilah yang paling langsung memengaruhi piutang dan kas perusahaan.',
          ],
        ),
        BagianMateri(
          judul: 'Aktivitas dan Dokumen Siklus Pendapatan',
          paragraf: [
            'Siklus pendapatan terdiri atas empat aktivitas utama. Pertama, menerima pesanan pelanggan, termasuk memeriksa ketersediaan barang dan batas kredit pelanggan. Kedua, mengirim barang beserta surat jalan. Ketiga, menagih pelanggan dengan faktur dan mencatat piutang. Keempat, menerima pembayaran dan mencatatnya untuk mengurangi piutang.',
            'Setiap aktivitas didukung dokumen yang menjadi bukti dan jejak audit. Dokumen bernomor urut tercetak memungkinkan perusahaan memeriksa apakah ada dokumen yang hilang atau dipakai dua kali. Pada sistem modern, dokumen ini berbentuk catatan digital di sistem ERP, tetapi fungsinya tetap sama. Dokumen yang sama juga dipakai auditor untuk menelusuri transaksi dari awal sampai tercatat di laporan keuangan.',
          ],
          tabel: TabelMateri(
            kolom: ['Aktivitas', 'Dokumen', 'Bagian yang bertanggung jawab'],
            baris: [
              [
                'Menerima pesanan',
                'Pesanan penjualan',
                'Penjualan, dengan persetujuan kredit',
              ],
              ['Mengirim barang', 'Surat jalan', 'Gudang dan pengiriman'],
              [
                'Menagih',
                'Faktur penjualan',
                'Penagihan dan akuntansi piutang',
              ],
              ['Menerima kas', 'Bukti penerimaan kas', 'Kasir'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Pengendalian Internal',
          paragraf: [
            'Pengendalian internal adalah proses yang dirancang untuk memberi keyakinan memadai bahwa aset terjaga, laporan keuangan andal, dan aturan dipatuhi. Kerangka COSO membagi pengendalian internal menjadi lima komponen: lingkungan pengendalian, penilaian risiko, aktivitas pengendalian, informasi dan komunikasi, serta pemantauan.',
            'Aktivitas pengendalian yang paling penting adalah pemisahan tugas. Tiga fungsi tidak boleh dipegang orang yang sama: otorisasi transaksi, pencatatan transaksi, dan penyimpanan aset. Bila satu orang dapat menyetujui kredit, mencatat piutang, sekaligus menerima uang dari pelanggan, ia dapat menggelapkan pembayaran dan menutupinya dengan menghapus piutang.',
            'Pengendalian lain antara lain otorisasi berjenjang, dokumen bernomor urut, rekonsiliasi berkala, serta pembatasan akses fisik dan akses sistem sesuai jabatan.',
          ],
        ),
        BagianMateri(
          judul: 'Ancaman dan Pengendaliannya',
          paragraf: [
            'Setiap aktivitas siklus pendapatan memiliki ancaman khas. Menjual kepada pelanggan yang tidak mampu membayar menimbulkan piutang tak tertagih. Mengirim barang tanpa pesanan sah atau dalam jumlah salah merugikan perusahaan dan pelanggan. Faktur yang tidak dibuat untuk barang yang sudah dikirim membuat pendapatan hilang. Penerimaan kas bisa dicuri sebelum dicatat.',
            'Pengendalian dirancang untuk mencegah atau mendeteksi ancaman tersebut. Sistem terkomputerisasi memudahkan banyak pengendalian, misalnya menolak otomatis pesanan yang melampaui batas kredit atau mencocokkan pesanan, surat jalan, dan faktur sebelum piutang dicatat. Pengendalian sebaiknya dipilih dengan membandingkan biayanya terhadap besar kerugian yang dapat dicegah, karena pengendalian yang terlalu banyak juga memperlambat pelayanan.',
          ],
          tabel: TabelMateri(
            kolom: ['Ancaman', 'Pengendalian'],
            baris: [
              [
                'Piutang tak tertagih',
                'Pemeriksaan batas kredit sebelum pesanan disetujui',
              ],
              [
                'Barang dikirim tanpa pesanan sah',
                'Gudang hanya mengirim berdasarkan pesanan yang disetujui',
              ],
              [
                'Barang dikirim tetapi tidak ditagih',
                'Pencocokan surat jalan dengan faktur bernomor urut',
              ],
              [
                'Pencurian kas',
                'Pemisahan kasir dan pencatat piutang; setoran harian ke bank; rekonsiliasi bank',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'SIA terdiri atas lima siklus transaksi yang bermuara di buku besar.',
        'Siklus pendapatan: pesanan, pengiriman, penagihan, penerimaan kas.',
        'COSO: lingkungan, risiko, aktivitas pengendalian, informasi-komunikasi, pemantauan.',
        'Pisahkan otorisasi, pencatatan, dan penyimpanan aset.',
      ],
    ),

    // ---------------- Akuntansi Biaya ----------------
    Materi(
      id: 'm-ak302',
      judul: 'Harga Pokok Pesanan',
      mataKuliah: 'Akuntansi Biaya',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Unsur Biaya Produksi',
          paragraf: [
            'Biaya produksi terdiri atas tiga unsur. Biaya bahan baku langsung (BBB) adalah bahan yang menjadi bagian utama produk dan mudah ditelusuri ke produk tertentu, misalnya kayu untuk meja. Biaya tenaga kerja langsung (BTKL) adalah upah pekerja yang langsung mengerjakan produk, misalnya tukang kayu. Biaya overhead pabrik (BOP) adalah semua biaya produksi lain yang sulit ditelusuri ke satu produk, seperti listrik pabrik, penyusutan mesin, bahan penolong, dan gaji mandor.',
            'Gabungan BBB dan BTKL disebut biaya utama (prime cost), sedangkan gabungan BTKL dan BOP disebut biaya konversi. Biaya pemasaran dan administrasi tidak termasuk biaya produksi; biaya tersebut diperlakukan sebagai beban periode.',
            'Ketepatan menghitung harga pokok produksi sangat penting karena menjadi dasar penentuan harga jual, penilaian persediaan, dan perhitungan laba.',
          ],
          rumus: ['Harga pokok produksi = BBB + BTKL + BOP'],
        ),
        BagianMateri(
          judul: 'Metode Pesanan dan Metode Proses',
          paragraf: [
            'Metode harga pokok pesanan (job order costing) dipakai bila produk dibuat berdasarkan pesanan dengan spesifikasi berbeda-beda, misalnya percetakan, mebel sesuai pesanan, konveksi seragam, dan jasa konstruksi. Biaya dikumpulkan per pesanan pada kartu biaya pesanan, sehingga setiap pesanan diketahui biayanya sendiri.',
            'Metode harga pokok proses (process costing) dipakai bila produk dibuat massal dan seragam secara terus-menerus, misalnya pabrik air minum kemasan atau semen. Biaya dikumpulkan per departemen dan per periode, lalu dibagi rata ke seluruh unit yang dihasilkan.',
            'Pemilihan metode mengikuti karakter produksi, bukan selera. Perusahaan yang menerima pesanan seragam sekolah dari beberapa sekolah dengan desain berbeda lebih tepat memakai metode pesanan.',
          ],
          tabel: TabelMateri(
            kolom: ['Aspek', 'Metode pesanan', 'Metode proses'],
            baris: [
              [
                'Produk',
                'Berbeda-beda sesuai pesanan',
                'Seragam, produksi massal',
              ],
              [
                'Pengumpulan biaya',
                'Per pesanan',
                'Per departemen per periode',
              ],
              [
                'Dokumen utama',
                'Kartu biaya pesanan',
                'Laporan biaya produksi',
              ],
              [
                'Contoh',
                'Percetakan, mebel pesanan',
                'Air minum kemasan, semen',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Tarif BOP Ditentukan di Muka',
          paragraf: [
            'BBB dan BTKL dapat langsung dicatat ke pesanan, tetapi BOP aktual baru diketahui di akhir periode, misalnya tagihan listrik bulanan. Padahal harga pokok pesanan sering dibutuhkan segera untuk menentukan harga jual. Karena itu, BOP dibebankan ke pesanan memakai tarif yang ditentukan di muka berdasarkan anggaran.',
            'Tarif dihitung dari estimasi BOP setahun dibagi estimasi dasar pembebanan, misalnya jam mesin, jam tenaga kerja langsung, atau biaya tenaga kerja langsung. Dasar pembebanan dipilih yang paling berkaitan dengan timbulnya overhead; pada pabrik yang banyak memakai mesin, jam mesin biasanya paling tepat.',
          ],
          rumus: [
            'Tarif BOP = estimasi BOP / estimasi dasar pembebanan',
            'BOP dibebankan = tarif × dasar aktual pesanan',
          ],
          contoh: ContohSoal(
            soal: 'Estimasi BOP setahun Rp 60.000.000 dengan estimasi 2.000 jam mesin. Pesanan #12 (200 kursi) memakai BBB Rp 4.000.000, BTKL Rp 2.500.000, dan 50 jam mesin. Hitung harga pokok per kursi dan harga jual dengan markup 25% dari harga pokok.',
            pembahasan:
                'Tarif BOP = 60.000.000 / 2.000 = Rp 30.000 per jam mesin.\n'
                'BOP dibebankan = 50 × 30.000 = Rp 1.500.000.\n'
                'Harga pokok pesanan = 4.000.000 + 2.500.000 + 1.500.000 = Rp 8.000.000, atau Rp 40.000 per kursi.\n'
                'Harga jual = 40.000 × 1,25 = Rp 50.000 per kursi.',
          ),
        ),
        BagianMateri(
          judul: 'Selisih BOP',
          paragraf: [
            'Karena tarif berasal dari estimasi, BOP yang dibebankan ke pesanan hampir pasti berbeda dengan BOP aktual. Bila BOP dibebankan lebih besar daripada aktual, terjadi kelebihan pembebanan (overapplied). Bila lebih kecil, terjadi kekurangan pembebanan (underapplied).',
            'Selisih yang kecil biasanya ditutup ke harga pokok penjualan pada akhir periode: kekurangan pembebanan menambah harga pokok penjualan, sedangkan kelebihan pembebanan menguranginya. Selisih yang besar dialokasikan secara proporsional ke persediaan barang dalam proses, persediaan barang jadi, dan harga pokok penjualan. Selisih yang terus-menerus besar menandakan anggaran perlu diperbaiki. Analisis lebih lanjut dapat memecah selisih menjadi selisih anggaran (pengeluaran) dan selisih kapasitas (volume) untuk mengetahui penyebabnya.',
          ],
          contoh: ContohSoal(
            soal: 'Pada akhir tahun, BOP aktual Rp 62.000.000 dan jam mesin aktual 2.100 jam. Tentukan selisih BOP-nya.',
            pembahasan:
                'BOP dibebankan = 2.100 × 30.000 = Rp 63.000.000.\n'
                'Selisih = 63.000.000 − 62.000.000 = Rp 1.000.000 kelebihan pembebanan (overapplied).\n'
                'Bila ditutup ke harga pokok penjualan, harga pokok penjualan dikurangi Rp 1.000.000.',
          ),
        ),
      ],
      ringkasan: [
        'Biaya produksi = bahan baku langsung + tenaga kerja langsung + overhead pabrik.',
        'Metode pesanan untuk produk sesuai pesanan; metode proses untuk produk massal seragam.',
        'BOP dibebankan dengan tarif ditentukan di muka berdasarkan anggaran.',
        'Selisih BOP (overapplied atau underapplied) ditutup ke harga pokok penjualan.',
      ],
    ),

    // ---------------- Perpajakan I ----------------
    Materi(
      id: 'm-ak303',
      judul: 'Menghitung PPh Pasal 21 Pegawai Tetap',
      mataKuliah: 'Perpajakan I',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Subjek, Objek, dan PTKP',
          paragraf: [
            'PPh Pasal 21 adalah pajak atas penghasilan orang pribadi dari pekerjaan, seperti gaji, upah, tunjangan, honorarium, dan bonus. Pajak ini dipotong oleh pemberi kerja, lalu disetor dan dilaporkan ke Direktorat Jenderal Pajak. Pegawai tetap menerima bukti potong yang dipakai saat mengisi SPT Tahunan.',
            'Tidak semua penghasilan dikenai pajak. Penghasilan Tidak Kena Pajak (PTKP) adalah batas penghasilan setahun yang dibebaskan, besarnya bergantung pada status perkawinan dan jumlah tanggungan. Tanggungan adalah keluarga sedarah atau semenda dalam garis lurus yang menjadi tanggungan penuh, paling banyak tiga orang. Status ditulis seperti TK/0 (tidak kawin tanpa tanggungan) atau K/1 (kawin dengan satu tanggungan).',
            'Besaran pada tabel berlaku untuk tahun pajak 2026 (PMK 101/PMK.010/2016). Aturan pajak dapat berubah, jadi selalu periksa ketentuan terbaru di laman resmi pajak.go.id sebelum menghitung kasus nyata.',
          ],
          tabel: TabelMateri(
            kolom: ['Status', 'PTKP setahun (Rp)'],
            baris: [
              ['TK/0', '54.000.000'],
              ['K/0', '58.500.000'],
              ['K/1', '63.000.000'],
              ['K/2', '67.500.000'],
              ['K/3', '72.000.000'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Penghasilan Neto dan PKP',
          paragraf: [
            'Penghitungan tahunan dimulai dari penghasilan bruto setahun, yaitu seluruh gaji, tunjangan, dan penghasilan lain dari pekerjaan. Bruto dikurangi biaya jabatan sebesar 5% dari penghasilan bruto, paling banyak Rp 6.000.000 setahun, serta iuran pensiun atau jaminan hari tua yang dibayar sendiri oleh pegawai. Hasilnya adalah penghasilan neto.',
            'Penghasilan Kena Pajak (PKP) adalah penghasilan neto dikurangi PTKP, lalu dibulatkan ke bawah hingga ribuan rupiah penuh. Bila hasilnya nol atau negatif, pegawai tidak terutang PPh Pasal 21. Perhatikan bahwa iuran yang dibayar pemberi kerja tidak menjadi pengurang di sisi pegawai.',
          ],
          rumus: [
            'Neto = bruto − biaya jabatan − iuran pensiun/JHT pegawai',
            'PKP = neto − PTKP (dibulatkan ke bawah ribuan)',
          ],
          contoh: ContohSoal(
            soal: 'Andi berstatus K/1 dengan gaji Rp 10.000.000 per bulan dan membayar iuran JHT 2% serta jaminan pensiun 1% dari gaji. Hitung PKP dan PPh 21 setahun.',
            pembahasan:
                'Bruto setahun = 10.000.000 × 12 = 120.000.000.\n'
                'Biaya jabatan = 5% × 120.000.000 = 6.000.000 (tepat batas maksimum).\n'
                'Iuran = 3% × 10.000.000 × 12 = 3.600.000.\n'
                'Neto = 120.000.000 − 6.000.000 − 3.600.000 = 110.400.000.\n'
                'PKP = 110.400.000 − 63.000.000 = 47.400.000.\n'
                'PPh 21 setahun = 5% × 47.400.000 = Rp 2.370.000.',
          ),
        ),
        BagianMateri(
          judul: 'Tarif Progresif Pasal 17',
          paragraf: [
            'PKP setahun dikenai tarif progresif Pasal 17 ayat (1) huruf a UU PPh sebagaimana diubah UU Harmonisasi Peraturan Perpajakan. Progresif berarti tarif yang lebih tinggi hanya berlaku untuk bagian penghasilan di atas batas lapisan, bukan untuk seluruh penghasilan. Kenaikan gaji yang melewati batas lapisan tidak membuat seluruh pajak melonjak.',
            'Cara menghitungnya adalah memotong PKP per lapisan dari bawah, mengalikan setiap potongan dengan tarifnya, lalu menjumlahkan hasilnya. Kesalahan paling umum adalah mengalikan seluruh PKP dengan tarif lapisan tertinggi yang dicapai. Lapisan tarif ini juga dipakai untuk menghitung pajak orang pribadi yang menyusun SPT Tahunan dari penghasilan lain.',
          ],
          tabel: TabelMateri(
            kolom: ['Lapisan PKP setahun', 'Tarif'],
            baris: [
              ['s.d. Rp 60 juta', '5%'],
              ['> Rp 60 juta s.d. Rp 250 juta', '15%'],
              ['> Rp 250 juta s.d. Rp 500 juta', '25%'],
              ['> Rp 500 juta s.d. Rp 5 miliar', '30%'],
              ['> Rp 5 miliar', '35%'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Sari berstatus TK/0 dengan gaji Rp 25.000.000 per bulan dan iuran JHT 2% yang dibayar sendiri. Hitung PPh 21 setahun.',
            pembahasan:
                'Bruto = 300.000.000; biaya jabatan = 6.000.000 (5% = 15 juta, dibatasi 6 juta); iuran JHT = 6.000.000.\n'
                'Neto = 288.000.000; PKP = 288.000.000 − 54.000.000 = 234.000.000.\n'
                'Lapisan 1: 5% × 60.000.000 = 3.000.000.\n'
                'Lapisan 2: 15% × (234.000.000 − 60.000.000) = 15% × 174.000.000 = 26.100.000.\n'
                'PPh 21 setahun = Rp 29.100.000 (bukan 15% × 234 juta = 35,1 juta).',
          ),
        ),
        BagianMateri(
          judul: 'Pemotongan Bulanan dengan TER',
          paragraf: [
            'Sejak 2024, pemotongan PPh 21 pegawai tetap setiap bulan memakai Tarif Efektif Rata-rata (TER) berdasarkan PP 58 Tahun 2023 dan PMK 168 Tahun 2023. Pada Januari sampai November, PPh 21 bulan berjalan cukup dihitung dari penghasilan bruto bulan itu dikali tarif TER, tanpa menghitung biaya jabatan dan PTKP setiap bulan. Tarif TER dibagi tiga kategori: A untuk TK/0, TK/1, dan K/0; B untuk TK/2, TK/3, K/1, dan K/2; serta C untuk K/3.',
            'Pada masa pajak terakhir, biasanya Desember, pajak setahun dihitung ulang dengan tarif Pasal 17 seperti pada bagian sebelumnya. Potongan Desember adalah pajak setahun dikurangi total potongan Januari–November. Bila total potongan TER ternyata lebih besar, kelebihannya dikembalikan kepada pegawai. Jadi TER hanya mempermudah pemotongan bulanan; besar pajak setahun tetap ditentukan tarif progresif.',
          ],
          contoh: ContohSoal(
            soal: 'Pajak setahun Andi (K/1) adalah Rp 2.370.000. Misalkan total potongan TER Januari–November Rp 2.200.000. Berapa potongan Desember?',
            pembahasan:
                'Andi termasuk kategori TER B.\n'
                'Potongan Desember = 2.370.000 − 2.200.000 = Rp 170.000.\n'
                'Angka potongan Januari–November di soal ini hanya permisalan; dalam praktik diambil dari tabel TER sesuai penghasilan bruto bulanan.',
          ),
        ),
      ],
      ringkasan: [
        'PTKP bergantung pada status kawin dan tanggungan (maksimal tiga).',
        'Neto = bruto − biaya jabatan (5%, maks Rp 6 juta setahun) − iuran pensiun/JHT pegawai.',
        'Tarif Pasal 17 progresif per lapisan, bukan dikalikan ke seluruh PKP.',
        'TER dipakai Januari–November; Desember dihitung ulang dengan tarif Pasal 17.',
      ],
    ),

    // ---------------- Akuntansi Manajemen ----------------
    Materi(
      id: 'm-ak402',
      judul: 'Analisis Biaya–Volume–Laba dan Titik Impas',
      mataKuliah: 'Akuntansi Manajemen',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Biaya Tetap, Biaya Variabel, dan Margin Kontribusi',
          paragraf: [
            'Analisis biaya–volume–laba (CVP) mempelajari bagaimana laba berubah ketika volume penjualan, harga, dan biaya berubah. Dasarnya adalah pemisahan biaya menurut perilakunya. Biaya variabel berubah sebanding dengan volume, misalnya bahan baku per unit. Biaya tetap tidak berubah dalam rentang volume tertentu, misalnya sewa tempat dan gaji pegawai tetap.',
            'Margin kontribusi adalah harga jual dikurangi biaya variabel per unit. Angka ini menunjukkan berapa yang disumbangkan setiap unit terjual untuk menutup biaya tetap; setelah biaya tetap tertutup, margin kontribusi menjadi laba. Rasio margin kontribusi menyatakan margin kontribusi sebagai persentase harga jual.',
            'Contoh di materi ini: kedai menjual minuman seharga Rp 25.000 dengan biaya variabel Rp 15.000 per gelas dan biaya tetap Rp 20.000.000 per bulan. Margin kontribusinya Rp 10.000 per gelas, atau rasio 40%.',
          ],
          rumus: [
            'Margin kontribusi per unit = harga − biaya variabel per unit',
            'Rasio margin kontribusi = margin kontribusi / harga',
          ],
        ),
        BagianMateri(
          judul: 'Titik Impas',
          paragraf: [
            'Titik impas (break-even point, BEP) adalah volume penjualan ketika total pendapatan sama dengan total biaya, sehingga laba nol. Di bawah titik impas usaha rugi, di atasnya usaha laba. BEP dalam unit dihitung dari biaya tetap dibagi margin kontribusi per unit, sedangkan BEP dalam rupiah dihitung dari biaya tetap dibagi rasio margin kontribusi.',
            'BEP berguna untuk menilai kelayakan usaha baru dan menetapkan target minimum penjualan. Bila BEP jauh di atas kapasitas yang realistis, misalnya kedai harus menjual 3.000 gelas per hari padahal hanya punya 20 kursi, rencana harga atau biaya harus diubah.',
          ],
          rumus: [
            'BEP (unit) = biaya tetap / margin kontribusi per unit',
            'BEP (rupiah) = biaya tetap / rasio margin kontribusi',
          ],
          contoh: ContohSoal(
            soal: 'Hitung BEP kedai dalam gelas dan rupiah per bulan.',
            pembahasan:
                'BEP (unit) = 20.000.000 / 10.000 = 2.000 gelas per bulan.\n'
                'BEP (rupiah) = 20.000.000 / 40% = Rp 50.000.000.\n'
                'Cek: 2.000 × 25.000 = 50.000.000 pendapatan; biaya = 20.000.000 + 2.000 × 15.000 = 50.000.000.',
          ),
        ),
        BagianMateri(
          judul: 'Target Laba dan Margin Keamanan',
          paragraf: [
            'Rumus titik impas mudah diperluas untuk mencari volume yang dibutuhkan agar mencapai laba tertentu: tambahkan target laba ke biaya tetap sebelum dibagi margin kontribusi. Dengan cara ini, pemilik usaha dapat menerjemahkan target laba menjadi target penjualan harian yang konkret.',
            'Margin keamanan (margin of safety) adalah selisih antara penjualan yang dianggarkan atau aktual dengan penjualan pada titik impas. Angka ini menunjukkan seberapa jauh penjualan boleh turun sebelum usaha mulai rugi. Margin keamanan yang tipis menandakan risiko tinggi, misalnya bila ada pesaing baru atau musim libur kuliah.',
          ],
          rumus: [
            'Unit untuk target laba = (biaya tetap + target laba) / margin kontribusi per unit',
            'Margin keamanan = penjualan aktual − penjualan BEP',
          ],
          contoh: ContohSoal(
            soal: 'Berapa gelas yang harus terjual agar laba Rp 10.000.000 per bulan? Bila penjualan rata-rata 2.500 gelas, berapa margin keamanannya?',
            pembahasan:
                'Unit = (20.000.000 + 10.000.000) / 10.000 = 3.000 gelas per bulan (sekitar 100 gelas per hari).\n'
                'Margin keamanan = 2.500 − 2.000 = 500 gelas, atau 500 / 2.500 = 20% dari penjualan.',
          ),
        ),
        BagianMateri(
          judul: 'Analisis Bagaimana Jika',
          paragraf: [
            'Kekuatan analisis CVP adalah menjawab pertanyaan "bagaimana jika" dengan cepat. Bila harga dinaikkan menjadi Rp 27.000, margin kontribusi naik menjadi Rp 12.000 dan BEP turun menjadi sekitar 1.667 gelas, asalkan jumlah pembeli tidak turun terlalu banyak. Bila sewa naik Rp 4.000.000, BEP naik menjadi 2.400 gelas.',
            'Analisis CVP memakai beberapa asumsi: harga jual dan biaya variabel per unit tetap, biaya tetap tidak berubah dalam rentang volume yang relevan, dan bauran produk konstan bila menjual lebih dari satu produk. Dalam kenyataan, diskon jumlah, lembur, atau penambahan kapasitas dapat mengubah biaya, sehingga hasil analisis sebaiknya diperlakukan sebagai perkiraan dan diperbarui ketika kondisi berubah.',
          ],
          tabel: TabelMateri(
            kolom: ['Perubahan', 'Margin kontribusi', 'BEP (gelas)'],
            baris: [
              ['Kondisi awal', 'Rp 10.000', '2.000'],
              ['Harga naik menjadi Rp 27.000', 'Rp 12.000', '±1.667'],
              ['Sewa naik Rp 4 juta', 'Rp 10.000', '2.400'],
              ['Biaya bahan naik Rp 2.000/gelas', 'Rp 8.000', '2.500'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Pisahkan biaya tetap dan biaya variabel; margin kontribusi = harga − biaya variabel.',
        'BEP unit = biaya tetap / margin kontribusi per unit.',
        'Target laba ditambahkan ke biaya tetap untuk mencari volume yang dibutuhkan.',
        'Margin keamanan menunjukkan seberapa jauh penjualan boleh turun sebelum rugi.',
      ],
    ),

    // ---------------- Auditing I ----------------
    Materi(
      id: 'm-ak404',
      judul: 'Asersi, Bukti Audit, dan Prosedur Substantif',
      mataKuliah: 'Auditing I',
      prodi: KurikulumData.ak,
      format: 'PDF',
      halaman: 11,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Tujuan Audit dan Asersi Manajemen',
          paragraf: [
            'Audit atas laporan keuangan bertujuan memberikan opini apakah laporan keuangan disajikan wajar, dalam semua hal yang material, sesuai standar akuntansi yang berlaku. Auditor tidak memeriksa setiap transaksi, tetapi mengumpulkan bukti yang cukup untuk memberi keyakinan memadai bahwa laporan bebas dari salah saji material.',
            'Ketika menyajikan laporan keuangan, manajemen secara tersirat membuat pernyataan yang disebut asersi. Misalnya, angka piutang Rp 500 juta di neraca menyatakan bahwa piutang itu benar-benar ada, seluruh piutang sudah dicatat, piutang memang hak perusahaan, nilainya wajar setelah dikurangi cadangan kerugian, dan penyajiannya sesuai standar. Tugas auditor adalah menguji asersi-asersi tersebut.',
          ],
          tabel: TabelMateri(
            kolom: ['Asersi', 'Pertanyaan auditor'],
            baris: [
              [
                'Keberadaan atau keterjadian',
                'Apakah aset benar ada dan transaksi benar terjadi?',
              ],
              [
                'Kelengkapan',
                'Apakah semua transaksi dan saldo sudah dicatat?',
              ],
              [
                'Hak dan kewajiban',
                'Apakah aset milik perusahaan dan utang kewajibannya?',
              ],
              ['Penilaian dan alokasi', 'Apakah nilainya tepat?'],
              [
                'Penyajian dan pengungkapan',
                'Apakah disajikan dan diungkapkan sesuai standar?',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Bukti Audit yang Cukup dan Tepat',
          paragraf: [
            'Opini auditor harus didukung bukti audit yang cukup (jumlahnya memadai) dan tepat (relevan dengan asersi yang diuji serta andal). Kecukupan dipengaruhi oleh risiko: makin tinggi risiko salah saji, makin banyak bukti yang dibutuhkan.',
            'Keandalan bukti mengikuti beberapa pedoman umum. Bukti dari pihak luar yang independen, seperti konfirmasi bank, lebih andal daripada bukti dari dalam perusahaan. Bukti yang diperoleh langsung oleh auditor, seperti hasil observasi atau perhitungan ulang, lebih andal daripada bukti yang diperoleh secara tidak langsung. Dokumen asli lebih andal daripada fotokopi, dan bukti dari perusahaan dengan pengendalian internal yang baik lebih andal daripada yang pengendaliannya lemah.',
            'Relevansi juga penting: menelusuri dari dokumen pengiriman ke catatan penjualan menguji kelengkapan, sedangkan arah sebaliknya, dari catatan ke dokumen, menguji keterjadian.',
          ],
        ),
        BagianMateri(
          judul: 'Jenis Prosedur Audit',
          paragraf: [
            'Bukti dikumpulkan melalui prosedur audit. Prosedur dapat berupa pengujian pengendalian, yang menilai apakah pengendalian internal berjalan efektif, atau prosedur substantif, yang langsung mencari salah saji dalam angka. Prosedur substantif terdiri atas pengujian rinci transaksi dan saldo serta prosedur analitis.',
            'Prosedur analitis membandingkan angka laporan dengan ekspektasi, misalnya rasio laba kotor tahun ini dengan tahun lalu atau dengan rata-rata industri. Perubahan yang tidak wajar menjadi petunjuk area yang perlu diperiksa lebih dalam. Konfirmasi piutang kepada pelanggan adalah contoh pengujian rinci saldo yang kuat untuk asersi keberadaan.',
          ],
          tabel: TabelMateri(
            kolom: ['Prosedur', 'Contoh'],
            baris: [
              ['Inspeksi', 'Memeriksa faktur, kontrak, dan dokumen pendukung'],
              ['Observasi', 'Menyaksikan perhitungan fisik persediaan'],
              ['Konfirmasi', 'Meminta pelanggan menegaskan saldo piutangnya'],
              ['Perhitungan ulang', 'Menghitung kembali penyusutan dan bunga'],
              ['Prosedur analitis', 'Membandingkan rasio antarperiode'],
              [
                'Permintaan keterangan',
                'Bertanya kepada manajemen dan karyawan',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Risiko Audit dan Luas Pengujian',
          paragraf: [
            'Risiko audit adalah risiko auditor memberi opini yang tidak tepat ketika laporan keuangan mengandung salah saji material. Model risiko audit membaginya menjadi tiga unsur. Risiko bawaan adalah kerentanan suatu akun terhadap salah saji sebelum mempertimbangkan pengendalian. Risiko pengendalian adalah risiko salah saji tidak dicegah atau dideteksi oleh pengendalian internal. Risiko deteksi adalah risiko prosedur auditor gagal menemukan salah saji.',
            'Auditor tidak dapat mengubah risiko bawaan dan risiko pengendalian, tetapi dapat mengatur risiko deteksi melalui sifat, waktu, dan luas prosedur substantif. Bila risiko bawaan dan pengendalian tinggi, risiko deteksi yang dapat diterima harus rendah, sehingga auditor memperluas sampel dan memakai prosedur yang lebih andal.',
          ],
          rumus: [
            'Risiko audit = risiko bawaan × risiko pengendalian × risiko deteksi',
            'Risiko deteksi = risiko audit / (risiko bawaan × risiko pengendalian)',
          ],
          contoh: ContohSoal(
            soal: 'Auditor menetapkan risiko audit yang dapat diterima 5%, risiko bawaan piutang 100%, dan risiko pengendalian 50%. Berapa risiko deteksi yang direncanakan, dan apa artinya?',
            pembahasan:
                'Risiko deteksi = 0,05 / (1,00 × 0,50) = 0,10 atau 10%.\n'
                'Auditor hanya boleh menanggung 10% kemungkinan gagal menemukan salah saji, jadi prosedur substantif piutang harus cukup luas, misalnya konfirmasi kepada sebagian besar saldo piutang yang besar.',
          ),
        ),
      ],
      ringkasan: [
        'Audit memberi keyakinan memadai atas kewajaran laporan keuangan.',
        'Asersi: keberadaan, kelengkapan, hak dan kewajiban, penilaian, penyajian.',
        'Bukti harus cukup dan tepat; bukti dari pihak luar lebih andal.',
        'Risiko audit = bawaan × pengendalian × deteksi; auditor mengatur risiko deteksi.',
      ],
    ),
  ];
}
