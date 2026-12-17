import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Teknik Elektro yang punya sirkel (6-E4).
class MateriElektro {
  MateriElektro._();

  static const daftar = <Materi>[
    // ---------------- Fisika Dasar I ----------------
    Materi(
      id: 'm-te102',
      judul: 'Kinematika Gerak Lurus dan Gerak Parabola',
      mataKuliah: 'Fisika Dasar I',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Besaran-besaran Gerak',
          paragraf: [
            'Kinematika mempelajari gerak benda tanpa memperhatikan penyebabnya. Besaran pertamanya adalah posisi, yaitu letak benda terhadap titik acuan. Perpindahan adalah perubahan posisi dari titik awal ke titik akhir, sedangkan jarak adalah panjang lintasan yang benar-benar ditempuh. Pelari yang mengelilingi lapangan 400 m satu putaran menempuh jarak 400 m, tetapi perpindahannya nol.',
            'Perbedaan serupa berlaku untuk kecepatan dan kelajuan. Kecepatan adalah perpindahan per satuan waktu dan memiliki arah (besaran vektor), sedangkan kelajuan adalah jarak per satuan waktu dan hanya memiliki besar (besaran skalar). Percepatan adalah perubahan kecepatan per satuan waktu, dengan satuan m/s².',
            'Dalam soal satu dimensi, arah dinyatakan dengan tanda. Tetapkan dulu arah positif, misalnya ke kanan atau ke atas, lalu konsisten memakai tanda itu untuk semua besaran vektor.',
          ],
        ),
        BagianMateri(
          judul: 'Gerak Lurus Beraturan dan Berubah Beraturan',
          paragraf: [
            'Pada gerak lurus beraturan (GLB), kecepatan tetap sehingga percepatannya nol dan perpindahan sebanding dengan waktu: s = v · t. Grafik posisi terhadap waktu berupa garis lurus dengan kemiringan sama dengan kecepatan.',
            'Pada gerak lurus berubah beraturan (GLBB), percepatan tetap. Tiga persamaan di bawah ini cukup untuk hampir semua soal GLBB. Pilih persamaan yang tidak memuat besaran yang tidak diketahui dan tidak ditanyakan; misalnya bila waktu tidak diketahui dan tidak ditanyakan, gunakan persamaan ketiga.',
            'Grafik kecepatan terhadap waktu pada GLBB berupa garis lurus. Kemiringannya adalah percepatan, dan luas daerah di bawah grafik adalah perpindahan. Cara grafik ini berguna untuk memeriksa jawaban hitungan.',
          ],
          rumus: [
            'v = v0 + a · t',
            's = v0 · t + ½ · a · t²',
            'v² = v0² + 2 · a · s',
          ],
          contoh: ContohSoal(
            soal: 'Sebuah motor bergerak 10 m/s lalu dipercepat 2 m/s² selama 5 s. Tentukan kecepatan akhir dan jarak yang ditempuh selama dipercepat.',
            pembahasan:
                'v = 10 + 2 · 5 = 20 m/s.\n'
                's = 10 · 5 + ½ · 2 · 5² = 50 + 25 = 75 m.\n'
                'Cek dengan persamaan ketiga: 20² = 10² + 2 · 2 · 75 → 400 = 100 + 300. Cocok.',
          ),
        ),
        BagianMateri(
          judul: 'Gerak Vertikal',
          paragraf: [
            'Gerak jatuh bebas dan gerak vertikal ke atas adalah GLBB dengan percepatan gravitasi g ≈ 9,8 m/s² yang selalu mengarah ke bawah, bila hambatan udara diabaikan. Dengan arah ke atas sebagai positif, percepatannya ditulis a = −g, baik saat benda naik maupun turun.',
            'Di titik tertinggi, kecepatan benda sesaat bernilai nol, tetapi percepatannya tetap −g. Kesalahan umum adalah menganggap percepatan di puncak juga nol. Waktu naik ke puncak sama dengan waktu turun kembali ke ketinggian awal, dan benda kembali dengan kelajuan yang sama seperti saat dilempar.',
            'Banyak soal ujian bisa diselesaikan lebih cepat dengan memanfaatkan simetri ini, misalnya waktu di udara sama dengan dua kali waktu naik.',
          ],
          rumus: ['t puncak = v0 / g', 'h maks = v0² / (2g)'],
          contoh: ContohSoal(
            soal: 'Bola dilempar vertikal ke atas dengan kecepatan 19,6 m/s. Tentukan waktu mencapai puncak, tinggi maksimum, dan lama bola di udara (g = 9,8 m/s²).',
            pembahasan:
                't puncak = 19,6 / 9,8 = 2 s.\n'
                'h maks = 19,6² / (2 · 9,8) = 384,16 / 19,6 = 19,6 m.\n'
                'Lama di udara = 2 × 2 s = 4 s.',
          ),
        ),
        BagianMateri(
          judul: 'Gerak Parabola',
          paragraf: [
            'Benda yang dilempar miring dengan sudut θ bergerak melengkung membentuk parabola. Kuncinya adalah memisahkan gerak menjadi dua arah yang saling bebas. Arah horizontal tidak mendapat percepatan sehingga berupa GLB dengan vx = v0 cos θ. Arah vertikal berupa gerak vertikal dengan kecepatan awal v0 sin θ dan percepatan −g.',
            'Waktu menghubungkan kedua arah tersebut: benda mencapai puncak saat komponen vertikalnya nol, dan jarak horizontal dihitung dari vx dikali waktu di udara. Untuk kecepatan awal yang sama, jangkauan terjauh dicapai pada sudut 45°, sedangkan sudut yang saling berpenyiku, misalnya 30° dan 60°, menghasilkan jangkauan yang sama. Hambatan udara diabaikan dalam semua rumus ini; pada bola sungguhan, jangkauan nyata sedikit lebih pendek.',
          ],
          rumus: [
            'vx = v0 cos θ ;  vy = v0 sin θ − g · t',
            'H = v0² sin² θ / (2g)',
            'R = v0² sin 2θ / g',
          ],
          contoh: ContohSoal(
            soal: 'Bola ditendang dengan kecepatan 20 m/s pada sudut 30°. Tentukan tinggi maksimum dan jarak mendatar terjauh (g = 10 m/s²).',
            pembahasan:
                'v0 sin 30° = 20 · 0,5 = 10 m/s, sehingga t puncak = 10 / 10 = 1 s.\n'
                'H = 10² / (2 · 10) = 5 m.\n'
                'R = 20² · sin 60° / 10 = 40 · 0,866 ≈ 34,6 m.',
          ),
        ),
      ],
      ringkasan: [
        'Perpindahan dan kecepatan adalah vektor; jarak dan kelajuan adalah skalar.',
        'GLB: kecepatan tetap; GLBB: percepatan tetap dengan tiga persamaan utama.',
        'Gerak vertikal memakai a = −g; di puncak kecepatannya nol, percepatannya tidak.',
        'Gerak parabola = GLB horizontal + gerak vertikal yang dihubungkan oleh waktu.',
      ],
    ),

    // ---------------- Rangkaian Listrik I ----------------
    Materi(
      id: 'm-te203',
      judul: 'Hukum Ohm dan Hukum Kirchhoff',
      mataKuliah: 'Rangkaian Listrik I',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Tegangan, Arus, Hambatan, dan Daya',
          paragraf: [
            'Arus listrik (I) adalah laju aliran muatan, diukur dalam ampere. Tegangan (V) adalah beda potensial yang mendorong muatan mengalir, diukur dalam volt. Hambatan (R) menyatakan seberapa kuat suatu komponen menahan arus, diukur dalam ohm (Ω).',
            'Hukum Ohm menyatakan bahwa pada resistor linier, tegangan sebanding dengan arus: V = I · R. Daya yang diserap komponen adalah P = V · I. Dengan mensubstitusi hukum Ohm, daya juga dapat ditulis I²R atau V²/R, sehingga kita bisa memilih bentuk yang sesuai dengan data yang diketahui.',
            'Perhatikan rating daya komponen. Resistor 1/4 watt yang dialiri daya 1 watt akan panas berlebihan dan rusak, walaupun nilai hambatannya benar.',
          ],
          rumus: ['V = I · R', 'P = V · I = I² · R = V² / R'],
          tabel: TabelMateri(
            kolom: ['Besaran', 'Simbol', 'Satuan'],
            baris: [
              ['Tegangan', 'V', 'volt (V)'],
              ['Arus', 'I', 'ampere (A)'],
              ['Hambatan', 'R', 'ohm (Ω)'],
              ['Daya', 'P', 'watt (W)'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Rangkaian Seri dan Paralel',
          paragraf: [
            'Pada rangkaian seri, semua komponen dialiri arus yang sama dan tegangan sumber terbagi di antara komponen. Hambatan totalnya adalah jumlah semua hambatan. Prinsip pembagi tegangan menyatakan bahwa tegangan pada sebuah resistor sebanding dengan nilai hambatannya.',
            'Pada rangkaian paralel, semua cabang mendapat tegangan yang sama dan arus terbagi di antara cabang. Kebalikan hambatan total adalah jumlah kebalikan setiap hambatan, sehingga hambatan total paralel selalu lebih kecil daripada hambatan terkecilnya. Untuk dua resistor, rumus praktisnya Rp = R1·R2/(R1 + R2).',
            'Rangkaian campuran diselesaikan bertahap: sederhanakan bagian seri atau paralel paling dalam, lalu ulangi sampai tersisa satu hambatan ekuivalen.',
          ],
          rumus: [
            'Seri: Rtotal = R1 + R2 + … + Rn',
            'Paralel: 1/Rtotal = 1/R1 + 1/R2 + … + 1/Rn',
            'Pembagi tegangan: V1 = Vs · R1 / (R1 + R2)',
          ],
          contoh: ContohSoal(
            soal: 'Resistor 4 Ω dan 6 Ω dipasang seri pada sumber 12 V. Tentukan arus dan tegangan pada setiap resistor.',
            pembahasan:
                'Rtotal = 4 + 6 = 10 Ω, sehingga I = 12 / 10 = 1,2 A.\n'
                'V1 = 1,2 · 4 = 4,8 V dan V2 = 1,2 · 6 = 7,2 V.\n'
                'Cek: 4,8 + 7,2 = 12 V, sama dengan tegangan sumber.',
          ),
        ),
        BagianMateri(
          judul: 'Hukum Arus dan Tegangan Kirchhoff',
          paragraf: [
            'Hukum Arus Kirchhoff (KCL) menyatakan bahwa jumlah arus yang masuk ke suatu simpul sama dengan jumlah arus yang keluar, atau jumlah aljabar arus pada simpul sama dengan nol. Hukum ini adalah konsekuensi kekekalan muatan: muatan tidak menumpuk di titik sambungan.',
            'Hukum Tegangan Kirchhoff (KVL) menyatakan bahwa jumlah aljabar tegangan di sepanjang satu lintasan tertutup (loop) sama dengan nol. Kenaikan tegangan pada sumber diimbangi oleh penurunan tegangan pada komponen. Hukum ini konsekuensi kekekalan energi.',
            'Kunci keberhasilan memakai kedua hukum adalah konsistensi tanda. Tetapkan arah arus pada setiap cabang lebih dulu, walaupun hanya tebakan. Bila hasil perhitungan bernilai negatif, artinya arus sebenarnya berlawanan dengan arah yang ditebak, dan jawaban tetap benar.',
          ],
          rumus: [
            'KCL: Σ I masuk = Σ I keluar',
            'KVL: Σ V dalam satu loop = 0',
          ],
        ),
        BagianMateri(
          judul: 'Analisis Tegangan Simpul',
          paragraf: [
            'Untuk rangkaian dengan beberapa sumber, analisis tegangan simpul (nodal) adalah cara yang sistematis. Pilih satu simpul sebagai referensi (ground, 0 V), beri nama tegangan pada simpul lainnya, lalu tulis KCL pada setiap simpul dengan arus cabang dinyatakan sebagai beda tegangan dibagi hambatan.',
            'Dengan n simpul selain referensi, diperoleh n persamaan linier. Setelah tegangan simpul diketahui, semua arus cabang dapat dihitung dengan hukum Ohm. Selalu periksa hasil dengan KCL: arus yang masuk harus sama dengan arus yang keluar.',
            'Contoh rangkaian: sumber 10 V terhubung ke simpul A melalui R1 = 2 Ω, simpul A terhubung ke ground melalui R2 = 4 Ω, dan simpul A terhubung ke sumber 6 V melalui R3 = 4 Ω.',
          ],
          contoh: ContohSoal(
            soal: 'Tentukan tegangan simpul A dan arus pada setiap resistor untuk rangkaian di atas.',
            pembahasan:
                'KCL di A (arus keluar positif): (VA − 10)/2 + VA/4 + (VA − 6)/4 = 0.\n'
                'Kalikan 4: 2VA − 20 + VA + VA − 6 = 0 → 4VA = 26 → VA = 6,5 V.\n'
                'I1 = (10 − 6,5)/2 = 1,75 A menuju A; I2 = 6,5/4 = 1,625 A ke ground; I3 = (6,5 − 6)/4 = 0,125 A ke sumber 6 V.\n'
                'Cek KCL: 1,75 = 1,625 + 0,125.',
          ),
        ),
      ],
      ringkasan: [
        'Hukum Ohm V = IR; daya P = VI = I²R = V²/R.',
        'Seri: arus sama, hambatan dijumlah; paralel: tegangan sama, kebalikan hambatan dijumlah.',
        'KCL berasal dari kekekalan muatan; KVL dari kekekalan energi.',
        'Analisis simpul: pilih ground, tulis KCL di setiap simpul, lalu cek hasilnya.',
      ],
    ),

    // ---------------- Pengantar Teknik Elektro ----------------
    Materi(
      id: 'm-te103',
      judul: 'Komponen Pasif: Resistor, Kapasitor, dan Induktor',
      mataKuliah: 'Pengantar Teknik Elektro',
      prodi: KurikulumData.te,
      format: 'PPT',
      halaman: 16,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Resistor dan Kode Warna',
          paragraf: [
            'Resistor membatasi arus dan membagi tegangan. Nilainya sering ditandai dengan gelang warna. Pada resistor empat gelang, gelang pertama dan kedua adalah digit, gelang ketiga adalah pengali (jumlah nol), dan gelang keempat adalah toleransi. Bacalah dari ujung yang berlawanan dengan gelang emas atau perak.',
            'Toleransi menunjukkan rentang nilai sebenarnya. Resistor 1 kΩ dengan toleransi ±5% dapat bernilai antara 950 Ω dan 1.050 Ω. Karena itu, nilai resistor dibuat dalam deret standar seperti E12 (10, 12, 15, 18, 22, 27, 33, 39, 47, 56, 68, 82) dan perancang memilih nilai standar terdekat dari hasil hitungan. Resistor lima gelang memakai tiga digit sebelum pengali sehingga nilainya lebih presisi, misalnya untuk toleransi ±1%.',
          ],
          tabel: TabelMateri(
            kolom: ['Warna', 'Digit', 'Warna', 'Digit'],
            baris: [
              ['Hitam', '0', 'Hijau', '5'],
              ['Cokelat', '1', 'Biru', '6'],
              ['Merah', '2', 'Ungu', '7'],
              ['Jingga', '3', 'Abu-abu', '8'],
              ['Kuning', '4', 'Putih', '9'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Tentukan nilai resistor bergelang cokelat–hitam–merah–emas.',
            pembahasan:
                'Digit: cokelat = 1, hitam = 0 → 10. Pengali merah = 10².\n'
                'Nilai = 10 × 100 = 1.000 Ω = 1 kΩ. Emas = toleransi ±5%, jadi rentangnya 950–1.050 Ω.',
          ),
        ),
        BagianMateri(
          judul: 'Kapasitor',
          paragraf: [
            'Kapasitor menyimpan energi dalam medan listrik di antara dua pelat yang dipisahkan bahan isolator (dielektrik). Kapasitansi C = Q/V menyatakan banyak muatan yang tersimpan per volt, diukur dalam farad. Nilai yang umum dipakai jauh lebih kecil: mikrofarad (µF), nanofarad (nF), dan pikofarad (pF).',
            'Kapasitor keramik kecil biasanya diberi kode tiga angka dalam pikofarad: dua angka pertama adalah digit dan angka ketiga adalah jumlah nol. Kode 104 berarti 10 diikuti empat nol, yaitu 100.000 pF = 100 nF. Kapasitor elektrolit memiliki kutub positif dan negatif; memasangnya terbalik dapat membuatnya menggembung atau meledak.',
            'Kapasitor dipakai untuk menyaring riak tegangan catu daya, menahan arus DC sambil meloloskan sinyal AC, dan membentuk rangkaian pewaktu bersama resistor.',
          ],
          rumus: ['C = Q / V', 'Energi tersimpan: W = ½ · C · V²'],
        ),
        BagianMateri(
          judul: 'Induktor',
          paragraf: [
            'Induktor adalah kumparan kawat yang menyimpan energi dalam medan magnet ketika dialiri arus. Besarannya disebut induktansi dengan satuan henry (H). Sifat terpentingnya adalah melawan perubahan arus: makin cepat arus berubah, makin besar tegangan induksi yang muncul pada kumparan.',
            'Karena sifat itu, arus pada induktor tidak dapat berubah seketika. Saat arus ke kumparan relai diputus tiba-tiba, induktor menghasilkan lonjakan tegangan tinggi yang dapat merusak transistor pengendalinya. Itulah sebabnya relai biasanya dipasangi dioda pelindung (flyback) secara paralel.',
            'Induktor banyak dipakai pada filter, catu daya switching, transformator, dan rangkaian penala radio bersama kapasitor. Pada catu daya switching, induktor menyimpan energi saat transistor menyala dan melepaskannya saat transistor mati.',
          ],
          rumus: ['V = L · (Δi / Δt)', 'Energi tersimpan: W = ½ · L · I²'],
        ),
        BagianMateri(
          judul: 'Perilaku pada Arus Searah dan Bolak-balik',
          paragraf: [
            'Ketiga komponen berperilaku berbeda terhadap frekuensi. Resistor menahan arus sama besar pada semua frekuensi. Kapasitor memiliki reaktansi XC yang mengecil saat frekuensi naik, sehingga pada DC (frekuensi nol) dalam keadaan tunak kapasitor bertindak seperti rangkaian terbuka. Induktor memiliki reaktansi XL yang membesar saat frekuensi naik, sehingga pada DC tunak induktor bertindak seperti kawat penghubung.',
            'Sifat inilah yang dimanfaatkan untuk membuat filter: kapasitor seri meloloskan frekuensi tinggi, sedangkan induktor seri meloloskan frekuensi rendah.',
            'Saat saklar baru ditutup, keadaannya belum tunak. Tegangan kapasitor naik secara eksponensial dengan konstanta waktu τ = R·C, dan setelah sekitar 5τ kapasitor dianggap penuh. Arus induktor juga naik secara eksponensial dengan τ = L/R. Peristiwa peralihan ini dipelajari lebih lanjut di mata kuliah Rangkaian Listrik.',
          ],
          rumus: ['XC = 1 / (2π · f · C)', 'XL = 2π · f · L'],
          tabel: TabelMateri(
            kolom: ['Komponen', 'DC tunak', 'Frekuensi naik'],
            baris: [
              ['Resistor', 'Hambatan R', 'Tetap R'],
              ['Kapasitor', 'Seperti terbuka', 'Reaktansi mengecil'],
              ['Induktor', 'Seperti terhubung singkat', 'Reaktansi membesar'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Berapa reaktansi kapasitor 100 nF pada frekuensi 1 kHz?',
            pembahasan:
                'XC = 1 / (2π · 1.000 · 100 × 10⁻⁹) = 1 / (6,283 × 10⁻⁴) ≈ 1.592 Ω.\n'
                'Pada 10 kHz, nilainya sepuluh kali lebih kecil, sekitar 159 Ω.',
          ),
        ),
      ],
      ringkasan: [
        'Kode warna resistor: dua digit, pengali, lalu toleransi.',
        'Kapasitor menyimpan energi dalam medan listrik; kode 104 = 100 nF.',
        'Induktor melawan perubahan arus; relai perlu dioda flyback.',
        'Pada DC tunak, kapasitor seperti terbuka dan induktor seperti terhubung singkat.',
      ],
    ),

    // ---------------- Sistem Digital ----------------
    Materi(
      id: 'm-te205',
      judul: 'Gerbang Logika dan Peta Karnaugh',
      mataKuliah: 'Sistem Digital',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Gerbang Logika Dasar',
          paragraf: [
            'Rangkaian digital bekerja dengan dua tingkat tegangan yang dibaca sebagai logika 1 (tinggi) dan 0 (rendah). Gerbang logika adalah rangkaian kecil yang menghasilkan keluaran dari satu atau lebih masukan menurut aturan aljabar Boolean.',
            'Gerbang AND menghasilkan 1 hanya jika semua masukan 1. OR menghasilkan 1 jika minimal satu masukan 1. NOT membalik masukan. NAND dan NOR adalah AND dan OR yang keluarannya dibalik. XOR menghasilkan 1 jika jumlah masukan bernilai 1 ganjil; untuk dua masukan, artinya keduanya berbeda.',
            'NAND dan NOR disebut gerbang universal karena setiap fungsi logika dapat dibuat hanya dari salah satunya. Misalnya NOT A dapat dibuat dari NAND dengan kedua masukan disambung ke A.',
          ],
          tabel: TabelMateri(
            kolom: ['A', 'B', 'AND', 'OR', 'NAND', 'XOR'],
            baris: [
              ['0', '0', '0', '0', '1', '0'],
              ['0', '1', '0', '1', '1', '1'],
              ['1', '0', '0', '1', '1', '1'],
              ['1', '1', '1', '1', '0', '0'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Fungsi Boolean dan Bentuk SOP',
          paragraf: [
            'Fungsi logika dapat dinyatakan dengan tabel kebenaran, ekspresi Boolean, atau diagram gerbang. Dari tabel kebenaran, cara termudah membentuk ekspresi adalah sum of products (SOP): ambil setiap baris yang keluarannya 1, tulis sebagai perkalian (AND) semua variabel, lalu jumlahkan (OR) semua baris tersebut.',
            "Setiap baris bernilai 1 disebut minterm dan diberi nomor sesuai nilai biner masukannya. Untuk tiga variabel A, B, C, baris A = 1, B = 0, C = 1 adalah minterm 5 dan ditulis AB'C (B ditulis B' karena bernilai 0). Fungsi dapat ditulis ringkas sebagai F = Σm(daftar minterm).",
            'Ekspresi SOP langsung dari tabel biasanya belum sederhana. Ekspresi yang lebih sederhana berarti gerbang lebih sedikit, biaya lebih murah, dan rangkaian lebih cepat.',
          ],
          rumus: [
            'A + A·B = A (absorpsi)',
            "A·B + A·B' = A",
            "De Morgan: (A·B)' = A' + B'",
          ],
        ),
        BagianMateri(
          judul: 'Penyederhanaan dengan Peta Karnaugh',
          paragraf: [
            'Peta Karnaugh (K-map) menyusun tabel kebenaran dalam kotak sehingga minterm yang hanya berbeda satu variabel letaknya bersebelahan. Untuk itu urutan baris dan kolom memakai kode Gray: 00, 01, 11, 10. Tepi kiri bersebelahan dengan tepi kanan, dan tepi atas dengan tepi bawah.',
            'Aturan pengelompokan: kelompokkan angka 1 dalam persegi panjang berukuran 1, 2, 4, atau 8 sel; buat kelompok sebesar mungkin; setiap 1 minimal masuk satu kelompok; kelompok boleh bertumpang tindih. Setiap kelompok menjadi satu suku, dan variabel yang nilainya berubah di dalam kelompok dihilangkan.',
            'Untuk empat variabel, K-map berukuran 4 × 4 dan keempat sudutnya saling bersebelahan, sehingga minterm 0, 2, 8, dan 10 dapat menjadi satu kelompok. Kondisi don’t care, yaitu kombinasi masukan yang tidak pernah terjadi, ditandai X dan boleh dianggap 1 bila membantu membentuk kelompok yang lebih besar.',
          ],
          contoh: ContohSoal(
            soal: 'Sederhanakan F(A, B, C) = Σm(0, 2, 4, 5, 6).',
            pembahasan:
                "Minterm 0, 2, 4, 6 semuanya memiliki C = 0 dan membentuk kelompok empat sel (kolom kiri dan kanan bersebelahan) → suku C'.\n"
                "Minterm 5 (101) dipasangkan dengan minterm 4 (100): A = 1, B = 0 tetap, C berubah → suku AB'.\n"
                "Hasil: F = C' + AB'.",
          ),
        ),
        BagianMateri(
          judul: 'Dari Ekspresi ke Rangkaian',
          paragraf: [
            "Ekspresi hasil penyederhanaan langsung diterjemahkan menjadi gerbang. F = C' + AB' membutuhkan dua gerbang NOT (untuk B dan C), satu AND dua masukan, dan satu OR dua masukan. Bandingkan dengan bentuk SOP awal yang memerlukan lima gerbang AND tiga masukan dan satu OR lima masukan.",
            'Di industri, rangkaian digital jarang digambar gerbang demi gerbang. Perancang menulisnya dalam bahasa deskripsi perangkat keras seperti Verilog atau VHDL, lalu perangkat lunak sintesis menyederhanakan dan memetakannya ke FPGA atau chip. Walaupun begitu, kemampuan menyederhanakan secara manual tetap penting untuk memeriksa hasil dan memahami biaya rangkaian. Dengan cara ini, satu kode yang sama dapat diuji lewat simulasi sebelum dibuat menjadi perangkat keras.',
          ],
          kode: KodeMateri(
            bahasa: 'Verilog',
            isi: r'''
module fungsi_f (
    input  wire a, b, c,
    output wire f
);
    // F = C' + A·B'
    assign f = ~c | (a & ~b);
endmodule''',
          ),
        ),
      ],
      ringkasan: [
        'AND, OR, NOT adalah gerbang dasar; NAND dan NOR adalah gerbang universal.',
        'SOP dibentuk dari minterm, yaitu baris tabel kebenaran yang bernilai 1.',
        'K-map memakai urutan kode Gray; kelompok berukuran 1, 2, 4, atau 8.',
        'Ekspresi yang lebih sederhana berarti gerbang lebih sedikit dan rangkaian lebih murah.',
      ],
    ),

    // ---------------- Elektronika Dasar ----------------
    Materi(
      id: 'm-te302',
      judul: 'Dioda dan Transistor sebagai Saklar',
      mataKuliah: 'Elektronika Dasar',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Semikonduktor dan Sambungan PN',
          paragraf: [
            'Semikonduktor seperti silikon memiliki daya hantar di antara konduktor dan isolator. Daya hantarnya dapat diatur dengan doping, yaitu menambahkan sedikit atom lain. Doping dengan unsur bervalensi lima (misalnya fosfor) menghasilkan semikonduktor tipe-n yang kelebihan elektron bebas, sedangkan doping dengan unsur bervalensi tiga (misalnya boron) menghasilkan tipe-p yang kelebihan hole.',
            'Ketika tipe-p dan tipe-n disambung, elektron dan hole di sekitar sambungan saling bergabung dan membentuk daerah deplesi yang tidak memiliki pembawa muatan bebas. Daerah ini menimbulkan potensial penghalang sekitar 0,7 V untuk silikon.',
            'Sambungan PN inilah dasar dioda, sedangkan dua sambungan yang disusun berdekatan membentuk transistor bipolar.',
          ],
        ),
        BagianMateri(
          judul: 'Karakteristik Dioda',
          paragraf: [
            'Dioda mengalirkan arus terutama dalam satu arah. Pada bias maju (anoda lebih positif daripada katoda), arus mulai mengalir deras setelah tegangan melewati tegangan ambang, kira-kira 0,7 V untuk dioda silikon. Pada bias mundur, hanya arus bocor yang sangat kecil mengalir, sampai tegangan mencapai batas tembus (breakdown).',
            'Untuk analisis cepat, dioda silikon yang menghantar dimodelkan sebagai sumber tegangan 0,7 V, dan dioda yang tidak menghantar dimodelkan sebagai rangkaian terbuka. Model ini cukup akurat untuk sebagian besar perhitungan rangkaian.',
            'LED juga dioda, tetapi tegangan majunya lebih besar, sekitar 1,8–3,3 V bergantung pada warnanya. LED wajib diberi resistor seri agar arusnya tidak melebihi batas.',
          ],
          rumus: ['R seri LED = (Vsumber − Vf) / I LED'],
          contoh: ContohSoal(
            soal: 'LED merah (Vf = 2 V, arus 15 mA) akan dinyalakan dari sumber 5 V. Berapa resistor serinya?',
            pembahasan:
                'R = (5 − 2) / 0,015 = 200 Ω.\n'
                'Pilih nilai standar terdekat yang lebih besar, yaitu 220 Ω, sehingga arus ≈ 13,6 mA dan LED tetap aman.',
          ),
        ),
        BagianMateri(
          judul: 'Transistor Bipolar (BJT)',
          paragraf: [
            'Transistor bipolar NPN memiliki tiga kaki: basis, kolektor, dan emitor. Arus basis yang kecil mengendalikan arus kolektor yang jauh lebih besar. Perbandingan keduanya disebut penguatan arus β (atau hFE), yang nilainya biasanya 50 sampai 300.',
            'BJT memiliki tiga daerah kerja. Pada daerah cut-off, tegangan basis–emitor di bawah 0,7 V sehingga transistor mati dan arus kolektor hampir nol. Pada daerah aktif, IC = β · IB dan transistor bekerja sebagai penguat. Pada daerah saturasi, arus basis sudah cukup besar sehingga transistor menghantar penuh dan tegangan kolektor–emitor tinggal sekitar 0,2 V.',
            'Untuk penguat, transistor diatur di daerah aktif. Untuk saklar, transistor dibuat berpindah antara cut-off (mati) dan saturasi (nyala).',
          ],
          rumus: ['IC = β · IB', 'IE = IB + IC'],
        ),
        BagianMateri(
          judul: 'Merancang Transistor sebagai Saklar',
          paragraf: [
            'Mikrokontroler hanya mampu memberi arus beberapa miliampere, padahal beban seperti relai atau lampu membutuhkan ratusan miliampere. Transistor NPN dipakai sebagai saklar sisi bawah: beban dipasang antara catu daya dan kolektor, emitor dihubungkan ke ground, dan pin mikrokontroler mengendalikan basis melalui resistor.',
            'Langkah perancangan: hitung arus kolektor yang dibutuhkan beban, hitung arus basis minimum IB = IC/β, lalu kalikan 2–5 kali agar transistor pasti saturasi meskipun β bervariasi. Resistor basis dihitung dari tegangan pin dikurangi 0,7 V dibagi arus basis.',
            'Setelah dirancang, periksa daya yang hilang pada transistor: saat saturasi, P ≈ VCE(sat) × IC = 0,2 V × 0,1 A = 20 mW, jauh di bawah batas transistor kecil seperti BC547 atau 2N2222. Untuk beban di atas sekitar 500 mA, gunakan transistor daya atau MOSFET yang dikendalikan tegangan sehingga arus dari pin hampir nol.',
          ],
          contoh: ContohSoal(
            soal: 'Relai 12 V membutuhkan 100 mA dan dikendalikan pin 5 V. Transistor memiliki β minimum 100. Tentukan resistor basis.',
            pembahasan:
                'IB minimum = 100 mA / 100 = 1 mA; dengan faktor aman 5 → IB = 5 mA.\n'
                'RB = (5 − 0,7) / 0,005 = 860 Ω → pilih nilai standar 820 Ω.\n'
                'Pasang dioda flyback paralel dengan kumparan relai (katoda ke +12 V) untuk meredam lonjakan tegangan saat transistor mati.',
          ),
        ),
      ],
      ringkasan: [
        'Doping menghasilkan tipe-n dan tipe-p; sambungannya membentuk daerah deplesi.',
        'Dioda silikon menghantar setelah ±0,7 V; LED wajib memakai resistor seri.',
        'BJT: cut-off, aktif (IC = β·IB), dan saturasi.',
        'Saklar transistor: hitung IB dari IC/β lalu beri faktor aman agar saturasi.',
      ],
    ),

    // ---------------- Matematika Teknik ----------------
    Materi(
      id: 'm-te303',
      judul: 'Transformasi Laplace untuk Persamaan Diferensial',
      mataKuliah: 'Matematika Teknik',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Definisi Transformasi Laplace',
          paragraf: [
            'Transformasi Laplace mengubah fungsi waktu f(t) menjadi fungsi F(s) dengan variabel kompleks s. Tujuannya praktis: operasi turunan dan integral di domain waktu berubah menjadi perkalian dan pembagian dengan s, sehingga persamaan diferensial berubah menjadi persamaan aljabar yang lebih mudah diselesaikan.',
            'Transformasi ini bersifat linier, artinya transformasi dari a·f(t) + b·g(t) sama dengan a·F(s) + b·G(s). Sifat linier membuat kita cukup menghafal transformasi fungsi-fungsi dasar, lalu menggabungkannya.',
            'Contoh langsung dari definisi: untuk f(t) = 1, integralnya menghasilkan F(s) = 1/s, dan untuk f(t) = e^(at) hasilnya 1/(s − a), keduanya berlaku untuk s yang cukup besar agar integral konvergen.',
          ],
          rumus: ['F(s) = ∫₀^∞ f(t) · e^(−st) dt'],
        ),
        BagianMateri(
          judul: 'Tabel Transformasi dan Sifat Turunan',
          paragraf: [
            'Dalam praktik, transformasi jarang dihitung dari integral. Kita memakai tabel pasangan transformasi dan beberapa sifat penting. Sifat yang paling sering dipakai adalah transformasi turunan, karena sifat inilah yang mengubah persamaan diferensial menjadi persamaan aljabar.',
            'Perhatikan bahwa transformasi turunan langsung memuat nilai awal y(0) dan y\u2032(0). Inilah keunggulan metode Laplace dibanding cara klasik: syarat awal masuk sejak awal perhitungan, sehingga tidak perlu mencari konstanta integrasi di akhir.',
            'Sifat pergeseran juga berguna: mengalikan f(t) dengan e^(at) menggeser F(s) menjadi F(s − a). Sifat ini muncul pada respons rangkaian yang teredam. Tabel di bawah memuat pasangan yang paling sering dipakai di soal rangkaian dan sistem kendali.',
          ],
          tabel: TabelMateri(
            kolom: ['f(t)', 'F(s)'],
            baris: [
              ['1', '1/s'],
              ['t', '1/s²'],
              ['e^(at)', '1/(s − a)'],
              ['sin ωt', 'ω/(s² + ω²)'],
              ['cos ωt', 's/(s² + ω²)'],
              ['y\u2032(t)', 'sY(s) − y(0)'],
              ['y\u2033(t)', 's²Y(s) − s·y(0) − y\u2032(0)'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Invers dengan Pecahan Parsial',
          paragraf: [
            'Setelah Y(s) diperoleh, kita perlu kembali ke domain waktu. Bila Y(s) berbentuk pecahan dengan penyebut berupa perkalian faktor linier, uraikan menjadi pecahan parsial yang masing-masing ada di tabel, misalnya A/(s + a) yang inversnya A·e^(−at).',
            'Untuk faktor linier yang berbeda, konstanta dapat dicari cepat dengan metode penutupan (cover-up): untuk mencari A pada faktor (s + a), tutup faktor itu di penyebut, lalu substitusikan s = −a ke sisa ekspresi. Metode ini jauh lebih cepat daripada menyamakan koefisien.',
            'Bila penyebut memuat faktor berulang, misalnya (s + 1)², uraiannya memuat A/(s + 1) + B/(s + 1)², dan B/(s + 1)² berpasangan dengan B·t·e^(−t). Bila penyebut memuat faktor kuadrat yang tidak bisa difaktorkan, lengkapkan kuadrat lalu gunakan pasangan sinus dan kosinus yang telah digeser.',
          ],
          contoh: ContohSoal(
            soal: 'Tentukan invers Laplace dari F(s) = (s + 5) / [(s + 1)(s + 2)].',
            pembahasan:
                'Tulis F(s) = A/(s + 1) + B/(s + 2).\n'
                'A: tutup (s + 1), substitusi s = −1 → (−1 + 5)/(−1 + 2) = 4.\n'
                'B: tutup (s + 2), substitusi s = −2 → (−2 + 5)/(−2 + 1) = −3.\n'
                'f(t) = 4e^(−t) − 3e^(−2t).',
          ),
        ),
        BagianMateri(
          judul: 'Menyelesaikan Persamaan Diferensial',
          paragraf: [
            'Alur penyelesaiannya selalu sama: transformasikan kedua ruas persamaan diferensial, masukkan nilai awal, selesaikan Y(s) secara aljabar, uraikan menjadi pecahan parsial, lalu lakukan invers. Cara ini dipakai luas di teknik elektro, misalnya untuk menghitung tegangan kapasitor pada rangkaian RC setelah saklar ditutup.',
            'Selalu periksa jawaban dengan dua cara: substitusikan t = 0 untuk mencocokkan nilai awal, dan substitusikan solusi ke persamaan aslinya.',
            'Persamaan pada contoh di bawah sebenarnya model rangkaian RC yang dihubungkan ke sumber tegangan: suku 2 − e^(−2t) menunjukkan tegangan yang naik dari nilai awal menuju nilai tunak 2 dengan konstanta waktu 0,5. Bagian eksponensial disebut respons transien, sedangkan konstanta 2 adalah respons tunak. Membaca solusi seperti ini membantu menafsirkan arti fisis jawaban.',
          ],
          contoh: ContohSoal(
            soal: 'Selesaikan y\u2032 + 2y = 4 dengan y(0) = 1.',
            pembahasan:
                'Transformasi: sY − 1 + 2Y = 4/s → Y(s + 2) = (s + 4)/s.\n'
                'Y = (s + 4) / [s(s + 2)] = A/s + B/(s + 2), dengan A = 4/2 = 2 dan B = (−2 + 4)/(−2) = −1.\n'
                'y(t) = 2 − e^(−2t).\n'
                'Cek: y(0) = 2 − 1 = 1; y\u2032 + 2y = 2e^(−2t) + 4 − 2e^(−2t) = 4.',
          ),
        ),
      ],
      ringkasan: [
        'Laplace mengubah persamaan diferensial menjadi persamaan aljabar dalam s.',
        'Transformasi turunan memuat nilai awal secara langsung.',
        'Invers dicari dengan pecahan parsial; metode cover-up mempercepat perhitungan.',
        'Selalu cek solusi dengan nilai awal dan substitusi ke persamaan asli.',
      ],
    ),

    // ---------------- Sinyal dan Sistem ----------------
    Materi(
      id: 'm-te401',
      judul: 'Konvolusi Sinyal Waktu Diskrit',
      mataKuliah: 'Sinyal dan Sistem',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Sinyal Waktu Diskrit',
          paragraf: [
            'Sinyal waktu diskrit x[n] hanya terdefinisi pada bilangan bulat n, misalnya hasil pencuplikan suara setiap 1/44.100 detik. Sinyal ditulis sebagai deretan nilai beserta penanda posisi n = 0, misalnya x[n] = {1, 2, 1} untuk n = 0, 1, 2 dan nol di luarnya.',
            'Dua sinyal dasar sangat penting. Impuls satuan δ[n] bernilai 1 hanya pada n = 0 dan nol di tempat lain. Tangga satuan u[n] bernilai 1 untuk n ≥ 0 dan nol untuk n < 0. Setiap sinyal diskrit dapat ditulis sebagai jumlah impuls yang digeser dan diberi bobot, misalnya x[n] = δ[n] + 2δ[n − 1] + δ[n − 2].',
            'Penulisan sebagai jumlah impuls inilah yang menjadi dasar konvolusi pada bagian berikutnya.',
          ],
        ),
        BagianMateri(
          judul: 'Sistem LTI dan Respons Impuls',
          paragraf: [
            'Sistem linier dan tak berubah terhadap waktu (LTI) memenuhi dua sifat. Linier berarti masukan yang dijumlahkan dan diberi bobot menghasilkan keluaran yang juga dijumlahkan dan diberi bobot sama. Tak berubah terhadap waktu berarti masukan yang digeser menghasilkan keluaran yang digeser dengan jumlah sama.',
            'Keluaran sistem LTI ketika masukannya impuls δ[n] disebut respons impuls h[n]. Karena setiap masukan adalah jumlah impuls tergeser, dan sistem bersifat linier serta tak berubah terhadap waktu, keluaran untuk masukan apa pun adalah jumlah respons impuls yang digeser dan diberi bobot. Operasi ini disebut konvolusi dan ditulis y[n] = x[n] * h[n].',
            'Artinya, respons impuls sepenuhnya mencirikan sistem LTI: bila h[n] diketahui, keluaran untuk masukan apa pun dapat dihitung.',
          ],
          rumus: ['y[n] = Σ x[k] · h[n − k], dijumlahkan untuk semua k'],
        ),
        BagianMateri(
          judul: 'Menghitung Konvolusi',
          paragraf: [
            'Cara grafis dikenal dengan langkah balik–geser–kali–jumlah: balik h[k] menjadi h[−k], geser sejauh n, kalikan dengan x[k] titik demi titik, lalu jumlahkan. Ulangi untuk setiap n. Untuk deret pendek, cara tabel lebih cepat: tulis setiap nilai x dikali seluruh deret h dalam baris yang digeser satu kolom, lalu jumlahkan per kolom.',
            'Bila x memiliki panjang N dan h memiliki panjang M, hasil konvolusi memiliki panjang N + M − 1. Indeks awal hasil adalah jumlah indeks awal kedua sinyal. Kedua aturan ini berguna untuk memeriksa jawaban.',
            'Untuk n di luar rentang hasil, tidak ada nilai x[k] dan h[n − k] yang tumpang tindih sehingga y[n] = 0. Saat mengerjakan dengan cara grafis, gambarlah x[k] dan h[n − k] berdampingan untuk setiap n agar mudah melihat titik mana saja yang tumpang tindih.',
          ],
          tabel: TabelMateri(
            kolom: ['', 'n = 0', 'n = 1', 'n = 2', 'n = 3'],
            baris: [
              ['x[0]·h = 1·{1, 1}', '1', '1', '', ''],
              ['x[1]·h = 2·{1, 1}', '', '2', '2', ''],
              ['x[2]·h = 1·{1, 1}', '', '', '1', '1'],
              ['y[n]', '1', '3', '3', '1'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Hitung y[n] = x[n] * h[n] untuk x[n] = {1, 2, 1} dan h[n] = {1, 1}, keduanya mulai n = 0.',
            pembahasan:
                'Dari tabel: y[n] = {1, 3, 3, 1} untuk n = 0 sampai 3.\n'
                'Cek panjang: 3 + 2 − 1 = 4. Cek jumlah: (1 + 2 + 1) × (1 + 1) = 8 = 1 + 3 + 3 + 1.',
          ),
        ),
        BagianMateri(
          judul: 'Sifat dan Penerapan Konvolusi',
          paragraf: [
            'Konvolusi bersifat komutatif (x * h = h * x), asosiatif ((x * h1) * h2 = x * (h1 * h2)), dan distributif (x * (h1 + h2) = x * h1 + x * h2). Sifat asosiatif berarti dua sistem yang dipasang berurutan setara dengan satu sistem yang respons impulsnya h1 * h2. Sifat distributif berarti dua sistem paralel setara dengan satu sistem berrespons h1 + h2.',
            'Penerapannya ada di mana-mana. Filter rata-rata bergerak tiga titik dengan h[n] = {1/3, 1/3, 1/3} menghaluskan data sensor yang berisik. Efek gema pada audio adalah konvolusi suara dengan respons impuls ruangan. Pengaburan gambar adalah konvolusi dua dimensi piksel dengan sebuah kernel. Bila konvolusi terasa lambat untuk sinyal panjang, perhitungannya dipindahkan ke domain frekuensi, tempat konvolusi menjadi perkalian.',
          ],
        ),
      ],
      ringkasan: [
        'Setiap sinyal diskrit adalah jumlah impuls yang digeser dan diberi bobot.',
        'Sistem LTI sepenuhnya dicirikan oleh respons impulsnya h[n].',
        'y[n] = Σ x[k]·h[n − k]; panjang hasil N + M − 1.',
        'Konvolusi komutatif, asosiatif, dan distributif; dipakai pada filter dan audio.',
      ],
    ),

    // ---------------- Mikroprosesor ----------------
    Materi(
      id: 'm-te403',
      judul: 'Dasar Pemrograman Assembly 8086',
      mataKuliah: 'Mikroprosesor',
      prodi: KurikulumData.te,
      format: 'PPT',
      halaman: 18,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Register pada 8086',
          paragraf: [
            'Intel 8086 adalah mikroprosesor 16 bit yang arsitekturnya menjadi dasar keluarga x86. Data diolah di register, yaitu tempat penyimpanan berkecepatan tinggi di dalam prosesor. Register umum AX, BX, CX, dan DX berukuran 16 bit dan masing-masing dapat dipakai sebagai dua register 8 bit, misalnya AX terdiri atas AH (byte atas) dan AL (byte bawah).',
            'Setiap register umum punya peran kebiasaan: AX sebagai akumulator untuk aritmetika, BX sebagai basis alamat, CX sebagai penghitung perulangan, dan DX untuk data tambahan pada perkalian atau pembagian. Register IP menunjuk instruksi berikutnya, SP menunjuk puncak stack, dan SI serta DI dipakai sebagai indeks.',
            'Register flag mencatat hasil operasi terakhir. Yang paling sering dipakai adalah ZF (zero, hasil nol), CF (carry, ada bawaan), SF (sign, hasil negatif), dan OF (overflow).',
          ],
        ),
        BagianMateri(
          judul: 'Instruksi Dasar dan Mode Pengalamatan',
          paragraf: [
            'MOV menyalin data dari sumber ke tujuan dengan format MOV tujuan, sumber. ADD dan SUB menjumlahkan dan mengurangkan, sedangkan INC dan DEC menambah atau mengurangi satu. CMP membandingkan dua nilai dengan cara mengurangkannya tanpa menyimpan hasil; yang berubah hanya flag, sebagai persiapan lompatan bersyarat.',
            'Mode pengalamatan menentukan dari mana operand diambil. Mode immediate memakai konstanta langsung (MOV AX, 5), mode register memakai isi register (MOV BX, AX), dan mode direct memakai isi memori pada alamat tertentu (MOV AL, [0200h]). Kedua operand harus berukuran sama, dan instruksi MOV tidak boleh memindahkan data langsung dari memori ke memori.',
          ],
          kode: KodeMateri(
            bahasa: 'Assembly 8086',
            isi: r'''
MOV AX, 0005h     ; immediate: AX = 5
MOV BX, AX        ; register:  BX = 5
ADD AX, 0003h     ; AX = 8
SUB AX, BX        ; AX = 3
MOV [0200h], AL   ; direct: simpan 03h ke memori 0200h
INC AX            ; AX = 4''',
          ),
        ),
        BagianMateri(
          judul: 'Lompatan dan Perulangan',
          paragraf: [
            'Program tidak selalu berjalan lurus. JMP melompat tanpa syarat ke sebuah label. Lompatan bersyarat membaca flag hasil CMP atau operasi sebelumnya: JE/JZ melompat bila sama atau hasil nol, JNE/JNZ bila tidak sama, serta JG dan JL untuk perbandingan bilangan bertanda.',
            'Instruksi LOOP adalah cara ringkas membuat perulangan: LOOP mengurangi CX satu, lalu melompat ke label bila CX belum nol. Karena itu CX diisi jumlah pengulangan sebelum perulangan dimulai. Hati-hati bila CX bernilai nol di awal: LOOP akan menguranginya menjadi FFFFh dan mengulang 65.536 kali.',
            'Lompatan bersyarat juga dipakai untuk membuat percabangan seperti if-else: CMP AX, BX diikuti JG lebih_besar akan melompat ke label lebih_besar hanya bila AX lebih besar daripada BX; jika tidak, instruksi berikutnya dijalankan. Pemberian nama label yang jelas sangat membantu membaca alur program.',
          ],
          kode: KodeMateri(
            bahasa: 'Assembly 8086',
            isi: r'''
; Menjumlahkan 5 + 4 + 3 + 2 + 1, hasil di AX
        MOV AX, 0
        MOV CX, 5
ulang:  ADD AX, CX
        LOOP ulang      ; CX = CX - 1, lompat bila CX != 0
; AX = 15 (000Fh)''',
          ),
        ),
        BagianMateri(
          judul: 'Menelusuri Isi Register',
          paragraf: [
            'Seperti pada algoritma, program assembly paling mudah dipahami dengan menelusuri isi register setiap langkah. Buat tabel berisi register yang berubah, lalu isi satu baris setiap kali instruksi dijalankan. Debugger seperti emu8086 atau DOSBox dengan debug menampilkan isi register yang sama sehingga hasil tabel dapat dicocokkan.',
            'Pada program penjumlahan di bagian sebelumnya, perhatikan bahwa LOOP mengurangi CX sebelum memeriksanya. Pada putaran terakhir, CX berubah dari 1 menjadi 0 dan lompatan tidak lagi dilakukan, sehingga ADD dijalankan tepat lima kali dengan nilai CX 5, 4, 3, 2, dan 1.',
            'Penelusuran juga berguna untuk menemukan kesalahan yang sering terjadi, seperti lupa mengisi CX sebelum LOOP, menimpa register yang masih dipakai, atau salah urutan operand pada MOV. Biasakan menuliskan komentar di setiap baris program assembly karena kodenya sulit dibaca tanpa penjelasan.',
          ],
          tabel: TabelMateri(
            kolom: ['Langkah', 'Instruksi', 'AX', 'CX'],
            baris: [
              ['1', 'MOV AX, 0 / MOV CX, 5', '0', '5'],
              ['2', 'ADD, LOOP', '5', '4'],
              ['3', 'ADD, LOOP', '9', '3'],
              ['4', 'ADD, LOOP', '12', '2'],
              ['5', 'ADD, LOOP', '14', '1'],
              ['6', 'ADD, LOOP (selesai)', '15', '0'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'AX, BX, CX, DX adalah register 16 bit yang dapat dipecah menjadi dua register 8 bit.',
        'CMP hanya mengubah flag sebagai dasar lompatan bersyarat.',
        'LOOP mengurangi CX lalu melompat bila CX belum nol.',
        'Tabel penelusuran register membantu memahami dan memeriksa program.',
      ],
    ),
  ];
}
