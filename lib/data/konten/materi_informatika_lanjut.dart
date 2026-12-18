import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Teknik Informatika semester 5–8 yang punya
/// sirkel (7-E2).
class MateriInformatikaLanjut {
  MateriInformatikaLanjut._();

  static const daftar = <Materi>[
    // ---------------- Kecerdasan Buatan ----------------
    Materi(
      id: 'm-ti501',
      judul: 'Pencarian Heuristik dengan Algoritma A*',
      mataKuliah: 'Kecerdasan Buatan',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverStrukdat,
      bagian: [
        BagianMateri(
          judul: 'Masalah Pencarian dan Ruang Keadaan',
          paragraf: [
            'Banyak masalah kecerdasan buatan dapat dirumuskan sebagai pencarian: mencari urutan langkah dari keadaan awal menuju keadaan tujuan. Rumusan masalah pencarian terdiri atas keadaan awal, himpunan aksi yang mungkin di setiap keadaan, model transisi (keadaan baru setelah aksi dilakukan), uji tujuan, dan biaya langkah. Semua keadaan yang bisa dicapai membentuk ruang keadaan, yang biasanya digambarkan sebagai graph.',
            'Pada peta kota, keadaan adalah persimpangan tempat kita berada, aksi adalah berjalan ke persimpangan tetangga, dan biaya langkah adalah panjang jalan. Algoritma tanpa informasi (uninformed) seperti BFS dan Uniform Cost Search hanya memakai struktur graph dan biaya yang sudah ditempuh, sehingga menjelajah ke segala arah sama rata.',
            'Algoritma berinformasi (informed) memakai pengetahuan tambahan tentang seberapa dekat sebuah keadaan dengan tujuan. Pengetahuan ini membuat pencarian lebih terarah dan jumlah simpul yang diperiksa jauh lebih sedikit, terutama pada peta yang besar.',
          ],
        ),
        BagianMateri(
          judul: 'Fungsi Heuristik dan Fungsi Evaluasi',
          paragraf: [
            'Heuristik h(n) adalah perkiraan biaya termurah dari simpul n ke tujuan. Pada peta, heuristik yang umum adalah jarak garis lurus; pada kisi berpetak tanpa gerak diagonal, jarak Manhattan. A* memilih simpul dengan nilai f(n) terkecil, yaitu biaya yang sudah ditempuh g(n) ditambah perkiraan sisa h(n).',
            'Heuristik disebut admissible bila tidak pernah melebihi biaya sebenarnya ke tujuan. Jarak garis lurus selalu admissible karena tidak ada jalan yang lebih pendek dari garis lurus. Heuristik disebut konsisten bila untuk setiap sisi dari n ke n\u2032 berlaku h(n) ≤ c(n, n\u2032) + h(n\u2032). Heuristik yang konsisten pasti admissible.',
            'Bila heuristik admissible, A* dijamin menemukan jalur optimal. Makin dekat nilai heuristik dengan biaya sebenarnya, makin sedikit simpul yang perlu dibuka. Heuristik h(n) = 0 tetap admissible, tetapi A* kemudian berperilaku sama dengan Uniform Cost Search.',
          ],
          rumus: [
            'f(n) = g(n) + h(n)',
            'Admissible: h(n) ≤ h*(n) untuk setiap n',
            'Konsisten: h(n) ≤ c(n, n\u2032) + h(n\u2032)',
          ],
        ),
        BagianMateri(
          judul: 'Menelusuri A* Langkah demi Langkah',
          paragraf: [
            'A* menyimpan simpul yang akan diperiksa dalam antrean prioritas (open list) yang diurutkan menurut f. Pada setiap langkah, simpul dengan f terkecil dikeluarkan. Bila simpul itu tujuan, pencarian selesai; bila bukan, semua tetangganya dihitung g dan f-nya, lalu dimasukkan ke antrean bila jalur baru lebih murah daripada jalur yang sudah dikenal.',
            'Graph contoh di bawah memiliki lima persimpangan dengan sisi berarah S→A (1), S→B (4), A→B (2), A→C (5), B→C (1), B→G (6), dan C→G (3). Nilai heuristik tercantum di tabel; semuanya tidak melebihi biaya sebenarnya ke G sehingga admissible.',
          ],
          tabel: TabelMateri(
            kolom: ['Simpul', 'h(n)', 'Biaya sebenarnya ke G'],
            baris: [
              ['S', '5', '7'],
              ['A', '4', '6'],
              ['B', '3', '4'],
              ['C', '2', '3'],
              ['G', '0', '0'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Tentukan urutan simpul yang dibuka A* dari S ke G pada graph di atas beserta jalur dan biayanya.',
            pembahasan:
                'Buka S (g = 0, f = 5): A → g = 1, f = 5; B → g = 4, f = 7.\n'
                'Buka A (f = 5): B lewat A → g = 3, f = 6 (lebih murah dari 4, diperbarui); C → g = 6, f = 8.\n'
                'Buka B (f = 6): C lewat B → g = 4, f = 6 (diperbarui); G → g = 9, f = 9.\n'
                'Buka C (f = 6): G lewat C → g = 7, f = 7 (diperbarui).\n'
                'Buka G (f = 7): tujuan tercapai.\n'
                'Jalur S → A → B → C → G dengan biaya 1 + 2 + 1 + 3 = 7.',
          ),
        ),
        BagianMateri(
          judul: 'Implementasi dan Batasan A*',
          paragraf: [
            'Implementasi A* membutuhkan antrean prioritas dan catatan biaya terbaik ke setiap simpul. Kode di bawah memakai modul heapq Python; setiap isi antrean berupa pasangan (f, g, simpul, jalur) sehingga heap otomatis mengurutkan menurut f. Entri lama yang sudah kalah murah dilewati saat dikeluarkan.',
            'Kelemahan utama A* adalah kebutuhan memori, karena semua simpul di antrean harus disimpan. Pada ruang keadaan yang sangat besar, varian seperti IDA* (iterative deepening A*) menghemat memori dengan mengorbankan waktu. Greedy best-first search yang hanya memakai f(n) = h(n) memang lebih cepat, tetapi tidak menjamin jalur optimal.',
          ],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
import heapq

def a_star(graf, h, awal, tujuan):
    antrean = [(h[awal], 0, awal, [awal])]
    g_terbaik = {awal: 0}
    while antrean:
        f, g, simpul, jalur = heapq.heappop(antrean)
        if simpul == tujuan:
            return jalur, g
        if g > g_terbaik[simpul]:      # entri lama, sudah ada jalur lebih murah
            continue
        for tetangga, biaya in graf[simpul]:
            g_baru = g + biaya
            if g_baru < g_terbaik.get(tetangga, float('inf')):
                g_terbaik[tetangga] = g_baru
                heapq.heappush(antrean, (g_baru + h[tetangga], g_baru,
                                         tetangga, jalur + [tetangga]))
    return None, float('inf')

graf = {'S': [('A', 1), ('B', 4)], 'A': [('B', 2), ('C', 5)],
        'B': [('C', 1), ('G', 6)], 'C': [('G', 3)], 'G': []}
h = {'S': 5, 'A': 4, 'B': 3, 'C': 2, 'G': 0}
print(a_star(graf, h, 'S', 'G'))   # (['S', 'A', 'B', 'C', 'G'], 7)''',
          ),
        ),
      ],
      ringkasan: [
        'Masalah pencarian: keadaan awal, aksi, transisi, uji tujuan, dan biaya langkah.',
        'A* memilih simpul dengan f(n) = g(n) + h(n) terkecil.',
        'Heuristik admissible tidak pernah melebihi biaya sebenarnya; A* lalu menemukan jalur optimal.',
        'Heuristik konsisten selalu admissible.',
        'Kelemahan A* adalah memori; greedy best-first lebih cepat tetapi tidak menjamin optimal.',
      ],
    ),

    // ---------------- Sistem Terdistribusi ----------------
    Materi(
      id: 'm-ti502',
      judul: 'Replikasi Data dan Model Konsistensi',
      mataKuliah: 'Sistem Terdistribusi',
      prodi: KurikulumData.ti,
      format: 'PPT',
      halaman: 16,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Mengapa Data Direplikasi',
          paragraf: [
            'Replikasi berarti menyimpan salinan data yang sama di beberapa server (replika). Tujuannya ada tiga: ketersediaan (layanan tetap berjalan bila satu server mati), latensi rendah (pengguna dilayani replika terdekat), dan kapasitas baca yang lebih besar (beban baca dibagi ke banyak replika). Aplikasi chat yang dipakai di banyak kota, misalnya, menyimpan pesan di beberapa pusat data.',
            'Ada tiga pola utama. Pada leader–follower (primary–backup), semua penulisan masuk ke satu leader lalu diteruskan ke follower. Pada multi-leader, beberapa replika boleh menerima penulisan, sehingga perlu aturan menyelesaikan konflik. Pada leaderless, klien menulis dan membaca ke beberapa replika sekaligus dan memakai kuorum.',
            'Masalah utama replikasi adalah menjaga salinan tetap sama ketika pesan antarserver terlambat atau hilang. Pilihan cara menyamakan salinan menentukan apa yang dilihat pengguna: data terbaru atau data yang mungkin sedikit tertinggal.',
          ],
        ),
        BagianMateri(
          judul: 'Konsistensi Kuat dan Konsistensi Eventual',
          paragraf: [
            'Konsistensi kuat (linearizability) membuat sistem terdistribusi tampak seperti satu salinan: begitu sebuah penulisan selesai, setiap pembacaan berikutnya pasti melihat nilai itu. Cara yang umum adalah replikasi sinkron, yaitu leader menunggu konfirmasi follower sebelum menjawab klien. Akibatnya, setiap penulisan lebih lambat dan sistem bisa menolak permintaan saat sebagian replika tidak terjangkau.',
            'Konsistensi eventual hanya menjamin bahwa bila tidak ada penulisan baru, semua replika pada akhirnya akan sama. Untuk sementara, pengguna bisa membaca data lama. Pada aplikasi chat, hal ini terlihat ketika pesan sudah terkirim di ponsel pengirim tetapi baru muncul beberapa detik kemudian di ponsel penerima.',
            'Di antara keduanya ada jaminan yang lebih ringan namun penting bagi pengalaman pengguna, misalnya read-your-writes (pengguna selalu melihat tulisannya sendiri) dan monotonic reads (pengguna tidak melihat data mundur ke versi yang lebih lama setelah melihat versi baru).',
          ],
          tabel: TabelMateri(
            kolom: ['Model', 'Jaminan', 'Konsekuensi'],
            baris: [
              [
                'Kuat',
                'Selalu membaca nilai terbaru',
                'Penulisan lebih lambat, bisa menolak saat jaringan putus',
              ],
              [
                'Read-your-writes',
                'Pengguna melihat tulisannya sendiri',
                'Pengguna lain mungkin masih melihat data lama',
              ],
              [
                'Eventual',
                'Semua replika akhirnya sama',
                'Cepat dan tersedia, tetapi bisa membaca data lama',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Kuorum Baca dan Tulis',
          paragraf: [
            'Pada replikasi leaderless dengan N replika, penulisan dianggap berhasil bila dikonfirmasi W replika, dan pembacaan mengambil jawaban dari R replika. Bila W + R > N, himpunan replika yang ditulis dan yang dibaca pasti beririsan minimal satu replika, sehingga pembacaan selalu menemukan versi terbaru. Setiap nilai diberi nomor versi agar klien dapat memilih jawaban yang paling baru.',
            'Konfigurasi umum adalah N = 3, W = 2, R = 2: sistem tetap bisa menulis dan membaca walaupun satu replika mati. Konfigurasi W = 1, R = 1 sangat cepat, tetapi W + R = 2 tidak lebih dari 3, sehingga pembacaan bisa mengenai replika yang belum menerima tulisan terbaru.',
          ],
          rumus: ['Kuorum terjamin beririsan bila W + R > N'],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
# Tiga replika menyimpan (versi, nilai); N = 3, W = 2, R = 2
replika = [{'versi': 0, 'nilai': ''} for _ in range(3)]

def tulis(nilai, versi, target):
    for i in target:                     # W replika yang menjawab
        replika[i] = {'versi': versi, 'nilai': nilai}

def baca(target):
    jawaban = [replika[i] for i in target]    # R replika
    return max(jawaban, key=lambda r: r['versi'])['nilai']

tulis('Halo', 1, [0, 1])    # replika 2 tertinggal
print(baca([1, 2]))         # Halo: replika 1 ada di kedua kuorum''',
          ),
        ),
        BagianMateri(
          judul: 'Teorema CAP dan Memilih Kompromi',
          paragraf: [
            'Teorema CAP menyatakan bahwa ketika terjadi partisi jaringan (sebagian server tidak bisa saling berkomunikasi), sistem harus memilih antara konsistensi dan ketersediaan. Sistem yang memilih konsistensi akan menolak sebagian permintaan selama partisi; sistem yang memilih ketersediaan tetap melayani, tetapi replika di sisi berbeda bisa menyimpan nilai yang berbeda untuk sementara.',
            'Di luar partisi pun ada kompromi antara konsistensi dan latensi: menunggu lebih banyak replika berarti data lebih pasti terbaru, tetapi jawaban lebih lambat. Karena itu pilihan model konsistensi bergantung pada kebutuhan bisnis. Saldo rekening dan stok tiket membutuhkan konsistensi kuat, sedangkan jumlah suka pada unggahan atau status daring teman cukup memakai konsistensi eventual.',
          ],
          contoh: ContohSoal(
            soal: 'Sebuah sistem memakai N = 5 replika. Tentukan nilai R minimum agar W = 3 tetap menjamin pembacaan terbaru, dan berapa replika boleh mati agar penulisan tetap berhasil.',
            pembahasan:
                'Syarat W + R > N: 3 + R > 5, jadi R minimum = 3.\n'
                'Penulisan butuh 3 dari 5 replika, sehingga paling banyak 5 − 3 = 2 replika boleh mati.\n'
                'Pembacaan dengan R = 3 juga tahan terhadap 2 replika mati.',
          ),
        ),
      ],
      ringkasan: [
        'Replikasi meningkatkan ketersediaan, menurunkan latensi, dan menambah kapasitas baca.',
        'Pola replikasi: leader–follower, multi-leader, dan leaderless.',
        'Konsistensi kuat selalu terbaru; konsistensi eventual cepat tetapi bisa membaca data lama.',
        'Kuorum menjamin pembacaan terbaru bila W + R > N.',
        'Saat partisi jaringan, sistem memilih antara konsistensi dan ketersediaan (CAP).',
      ],
    ),

    // ---------------- Pembelajaran Mesin ----------------
    Materi(
      id: 'm-ti601',
      judul: 'Regresi Linear dan Gradient Descent',
      mataKuliah: 'Pembelajaran Mesin',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 14,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Model Regresi dan Fungsi Loss',
          paragraf: [
            'Regresi linear adalah model pembelajaran terawasi (supervised learning) yang memprediksi nilai kontinu, misalnya harga rumah dari luasnya. Model sederhana dengan satu fitur berbentuk garis ŷ = w·x + b, dengan w sebagai kemiringan (bobot) dan b sebagai titik potong (bias). Proses belajar berarti mencari w dan b yang membuat prediksi sedekat mungkin dengan data.',
            'Seberapa dekat prediksi diukur dengan fungsi loss. Yang paling umum adalah Mean Squared Error (MSE), yaitu rata-rata kuadrat selisih prediksi dan nilai sebenarnya. Pengkuadratan membuat error positif dan negatif tidak saling menghapus, serta memberi hukuman lebih besar pada error yang besar.',
            'Data contoh di materi ini adalah lima rumah dengan luas x (dalam puluhan m²) dan harga y (dalam ratusan juta rupiah): (3; 3), (4; 5), (5; 6), (6; 7), dan (7; 9).',
          ],
          rumus: ['ŷ = w·x + b', 'MSE = (1/n) Σ (ŷᵢ − yᵢ)²'],
        ),
        BagianMateri(
          judul: 'Metode Kuadrat Terkecil',
          paragraf: [
            'Untuk regresi linear satu fitur, w dan b yang meminimalkan MSE dapat dihitung langsung dengan rumus kuadrat terkecil. Rumus ini memakai rata-rata x̄ dan ȳ, lalu membandingkan bagaimana x dan y bergerak bersama (kovarians) dengan seberapa tersebar x (variansi).',
            'Setelah w dan b diperoleh, model dapat dipakai untuk memprediksi data baru. Pada contoh, setiap tambahan luas 10 m² menaikkan harga sekitar Rp 140 juta. Nilai b negatif tidak perlu ditafsirkan secara harfiah, karena luas nol berada jauh di luar rentang data.',
          ],
          rumus: ['w = Σ (xᵢ − x̄)(yᵢ − ȳ) / Σ (xᵢ − x̄)²', 'b = ȳ − w·x̄'],
          contoh: ContohSoal(
            soal: 'Hitung w, b, dan MSE untuk data lima rumah, lalu prediksi harga rumah seluas 80 m² (x = 8).',
            pembahasan:
                'x̄ = (3 + 4 + 5 + 6 + 7) / 5 = 5; ȳ = (3 + 5 + 6 + 7 + 9) / 5 = 6.\n'
                'Selisih x: −2, −1, 0, 1, 2; selisih y: −3, −1, 0, 1, 3.\n'
                'Σ(x − x̄)(y − ȳ) = 6 + 1 + 0 + 1 + 6 = 14; Σ(x − x̄)² = 4 + 1 + 0 + 1 + 4 = 10.\n'
                'w = 14 / 10 = 1,4; b = 6 − 1,4 × 5 = −1.\n'
                'Prediksi: 3,2; 4,6; 6,0; 7,4; 8,8 → error −0,2; 0,4; 0; −0,4; 0,2.\n'
                'MSE = (0,04 + 0,16 + 0 + 0,16 + 0,04) / 5 = 0,4 / 5 = 0,08.\n'
                'x = 8: ŷ = 1,4 × 8 − 1 = 10,2 → sekitar Rp 1,02 miliar.',
          ),
        ),
        BagianMateri(
          judul: 'Gradient Descent',
          paragraf: [
            'Rumus langsung tidak selalu tersedia, misalnya bila fiturnya sangat banyak atau modelnya bukan linear. Gradient descent mencari minimum loss secara bertahap: hitung turunan (gradien) loss terhadap setiap parameter, lalu geser parameter sedikit ke arah berlawanan dengan gradien. Langkah ini diulang sampai loss tidak lagi turun berarti.',
            'Besar langkah ditentukan learning rate α. Learning rate terlalu kecil membuat proses sangat lambat, sedangkan terlalu besar membuat loss melompat-lompat dan bahkan membesar. Pada data contoh, α = 0,02 dengan beberapa ribu iterasi menghasilkan w ≈ 1,4 dan b ≈ −1, sama dengan hasil kuadrat terkecil.',
          ],
          rumus: [
            '∂MSE/∂w = (2/n) Σ (ŷᵢ − yᵢ)·xᵢ',
            '∂MSE/∂b = (2/n) Σ (ŷᵢ − yᵢ)',
            'w ← w − α·∂MSE/∂w;  b ← b − α·∂MSE/∂b',
          ],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
x = [3, 4, 5, 6, 7]          # luas (puluhan m2)
y = [3, 5, 6, 7, 9]          # harga (ratusan juta)
n = len(x)
w, b, alpha = 0.0, 0.0, 0.02

for _ in range(5000):
    galat = [(w * xi + b) - yi for xi, yi in zip(x, y)]
    grad_w = 2 / n * sum(g * xi for g, xi in zip(galat, x))
    grad_b = 2 / n * sum(galat)
    w -= alpha * grad_w
    b -= alpha * grad_b

print(round(w, 3), round(b, 3))   # 1.4 -1.0''',
          ),
        ),
        BagianMateri(
          judul: 'Evaluasi Model dan Overfitting',
          paragraf: [
            'Model harus dinilai dengan data yang tidak dipakai saat belajar. Data biasanya dibagi menjadi data latih dan data uji, misalnya 80% dan 20%. Model yang sangat baik di data latih tetapi buruk di data uji disebut overfitting: model menghafal derau, bukan pola. Sebaliknya, underfitting terjadi bila model terlalu sederhana sehingga buruk di keduanya.',
            'Selain MSE, ukuran yang mudah ditafsirkan adalah koefisien determinasi R², yaitu proporsi variasi y yang dijelaskan model. Nilai R² mendekati 1 berarti garis regresi menjelaskan hampir seluruh variasi harga. Pada data contoh, jumlah kuadrat total SST = 9 + 1 + 0 + 1 + 9 = 20 dan jumlah kuadrat error SSE = 0,4, sehingga R² = 1 − 0,4 / 20 = 0,98.',
          ],
          rumus: ['R² = 1 − SSE / SST'],
          tabel: TabelMateri(
            kolom: ['Kondisi', 'Error latih', 'Error uji', 'Tindakan'],
            baris: [
              [
                'Underfitting',
                'Tinggi',
                'Tinggi',
                'Tambah fitur atau model lebih kompleks',
              ],
              ['Pas', 'Rendah', 'Rendah', 'Pertahankan dan pantau'],
              [
                'Overfitting',
                'Sangat rendah',
                'Tinggi',
                'Tambah data atau sederhanakan model',
              ],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Regresi linear memodelkan ŷ = w·x + b dan dinilai dengan MSE.',
        'Kuadrat terkecil memberi w dan b secara langsung dari rata-rata data.',
        'Gradient descent menggeser parameter berlawanan arah gradien dengan learning rate α.',
        'Evaluasi memakai data uji; R² menunjukkan proporsi variasi yang dijelaskan model.',
      ],
    ),

    // ---------------- Komputasi Awan ----------------
    Materi(
      id: 'm-ti602',
      judul: 'Model Layanan Cloud dan Penskalaan Otomatis',
      mataKuliah: 'Komputasi Awan',
      prodi: KurikulumData.ti,
      format: 'PPT',
      halaman: 15,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Karakteristik dan Model Penerapan Cloud',
          paragraf: [
            'Komputasi awan adalah penyediaan sumber daya komputasi (server, penyimpanan, jaringan, dan aplikasi) melalui jaringan sesuai kebutuhan. Definisi yang banyak dipakai menyebut lima karakteristik: layanan mandiri sesuai permintaan, akses jaringan luas, pengumpulan sumber daya bersama (resource pooling), elastisitas cepat, dan layanan terukur yang dibayar sesuai pemakaian.',
            'Berdasarkan siapa yang memakai infrastrukturnya, ada empat model penerapan. Public cloud dipakai bersama banyak pelanggan dan dikelola penyedia. Private cloud khusus untuk satu organisasi. Hybrid cloud menggabungkan keduanya, misalnya data sensitif di private cloud dan aplikasi publik di public cloud. Community cloud dipakai bersama beberapa organisasi dengan kebutuhan serupa, seperti kumpulan kampus.',
          ],
        ),
        BagianMateri(
          judul: 'IaaS, PaaS, dan SaaS',
          paragraf: [
            'Model layanan menentukan lapisan mana yang dikelola penyedia dan mana yang tetap menjadi tanggung jawab pengguna. Pada IaaS (Infrastructure as a Service), pengguna menyewa mesin virtual, penyimpanan, dan jaringan, lalu mengurus sistem operasi dan aplikasinya sendiri. Pada PaaS (Platform as a Service), pengguna cukup mengunggah kode; sistem operasi dan runtime diurus penyedia. Pada SaaS (Software as a Service), pengguna langsung memakai aplikasi jadi lewat peramban, seperti surel atau pengolah dokumen daring.',
            'Pembagian ini disebut model tanggung jawab bersama (shared responsibility). Apa pun modelnya, data dan pengaturan akses pengguna tetap tanggung jawab pengguna. Banyak kebocoran data di cloud terjadi bukan karena penyedia diretas, tetapi karena pengguna salah mengatur hak akses penyimpanan.',
          ],
          tabel: TabelMateri(
            kolom: ['Lapisan', 'IaaS', 'PaaS', 'SaaS'],
            baris: [
              ['Data & hak akses', 'Pengguna', 'Pengguna', 'Pengguna'],
              ['Aplikasi', 'Pengguna', 'Pengguna', 'Penyedia'],
              ['Runtime & middleware', 'Pengguna', 'Penyedia', 'Penyedia'],
              ['Sistem operasi', 'Pengguna', 'Penyedia', 'Penyedia'],
              ['Virtualisasi & server', 'Penyedia', 'Penyedia', 'Penyedia'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Penskalaan Horizontal dan Otomatis',
          paragraf: [
            'Elastisitas cloud dimanfaatkan lewat penskalaan. Penskalaan vertikal (scale up) memperbesar satu mesin, misalnya menambah CPU dan memori, tetapi ada batas atasnya dan biasanya butuh restart. Penskalaan horizontal (scale out) menambah jumlah mesin atau kontainer yang sama, lalu membagi permintaan dengan load balancer. Agar bisa diskalakan horizontal, aplikasi sebaiknya stateless: data sesi disimpan di basis data atau cache bersama, bukan di memori satu server.',
            'Penskalaan otomatis (autoscaling) menghitung jumlah replika yang dibutuhkan dari metrik seperti rata-rata pemakaian CPU. Rumus yang lazim membandingkan pemakaian saat ini dengan target, lalu membulatkan ke atas. Batas minimum dan maksimum replika dipasang agar biaya tidak membengkak saat lonjakan tak wajar.',
          ],
          rumus: [
            'replika baru = bulatkan ke atas (replika sekarang × pemakaian sekarang / target)',
          ],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
import math

def replika_dibutuhkan(sekarang, cpu_rata2, target=60, minimal=2, maksimal=10):
    perlu = math.ceil(sekarang * cpu_rata2 / target)
    return max(minimal, min(maksimal, perlu))

print(replika_dibutuhkan(4, 90))   # 6: beban naik, tambah 2 replika
print(replika_dibutuhkan(6, 20))   # 2: beban turun, dibatasi minimum''',
          ),
        ),
        BagianMateri(
          judul: 'Biaya Bayar Sesuai Pemakaian',
          paragraf: [
            'Cloud mengubah belanja modal (membeli server di awal) menjadi biaya operasional yang dibayar per jam atau per detik pemakaian. Keuntungannya terasa pada beban yang naik turun: sistem pendaftaran kuliah yang ramai hanya beberapa hari per semester tidak perlu memiliki server besar sepanjang tahun.',
            'Biaya tetap perlu dipantau. Sumber pemborosan yang umum adalah mesin yang lupa dimatikan, ukuran mesin yang terlalu besar untuk bebannya, dan biaya transfer data keluar. Penanda (tag) per proyek dan batas anggaran membantu tim mengetahui siapa memakai apa.',
          ],
          contoh: ContohSoal(
            soal: 'Misalkan satu mesin virtual berbiaya Rp 1.500 per jam. Situs pendaftaran butuh 8 mesin selama 3 hari sibuk dan 2 mesin selama 27 hari biasa dalam sebulan. Bandingkan biaya autoscaling dengan menyalakan 8 mesin sebulan penuh (30 hari).',
            pembahasan:
                'Autoscaling: (8 × 24 × 3) + (2 × 24 × 27) = 576 + 1.296 = 1.872 jam-mesin.\n'
                'Biaya autoscaling = 1.872 × Rp 1.500 = Rp 2.808.000.\n'
                'Tanpa autoscaling: 8 × 24 × 30 = 5.760 jam-mesin × Rp 1.500 = Rp 8.640.000.\n'
                'Penghematan = Rp 5.832.000, atau sekitar 67,5%.',
          ),
        ),
      ],
      ringkasan: [
        'Cloud bersifat swalayan, elastis, berbagi sumber daya, dan dibayar sesuai pemakaian.',
        'Model penerapan: public, private, hybrid, dan community cloud.',
        'IaaS, PaaS, dan SaaS berbeda pada lapisan yang dikelola penyedia; data tetap tanggung jawab pengguna.',
        'Penskalaan horizontal butuh aplikasi stateless; autoscaling menghitung replika dari metrik.',
        'Pantau biaya: matikan sumber daya yang tidak dipakai dan sesuaikan ukuran mesin.',
      ],
    ),

    // ---------------- Proyek Perangkat Lunak ----------------
    Materi(
      id: 'm-ti701',
      judul: 'Scrum: User Story, Story Point, dan Sprint Planning',
      mataKuliah: 'Proyek Perangkat Lunak',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Peran, Artefak, dan Acara Scrum',
          paragraf: [
            'Scrum adalah kerangka kerja agile yang membagi pengembangan menjadi siklus pendek bernama sprint, biasanya satu sampai empat minggu. Setiap sprint menghasilkan increment, yaitu bagian produk yang sudah berfungsi dan bisa didemonstrasikan. Pada proyek tugas akhir mata kuliah, sprint dua minggu cocok dengan jadwal bimbingan.',
            'Tim Scrum terdiri atas Product Owner yang menentukan prioritas fitur, Scrum Master yang menjaga proses dan menyingkirkan hambatan, serta Developers yang mengerjakan produk. Artefaknya adalah product backlog (daftar semua kebutuhan terurut prioritas), sprint backlog (pekerjaan yang dipilih untuk satu sprint), dan increment.',
            'Acara dalam satu sprint adalah sprint planning di awal, daily scrum singkat setiap hari untuk menyelaraskan pekerjaan, sprint review untuk menunjukkan hasil kepada pemangku kepentingan, dan sprint retrospective untuk memperbaiki cara kerja tim.',
          ],
        ),
        BagianMateri(
          judul: 'Menulis User Story',
          paragraf: [
            'Kebutuhan di product backlog ditulis sebagai user story dari sudut pandang pengguna: "Sebagai <peran>, saya ingin <tujuan>, agar <manfaat>". Contohnya, "Sebagai mahasiswa, saya ingin memfilter sirkel berdasarkan mata kuliah, agar cepat menemukan kelompok belajar yang sesuai". Format ini menjaga tim tetap fokus pada nilai bagi pengguna, bukan pada detail teknis.',
            'User story yang baik memenuhi kriteria INVEST: independent (tidak bergantung pada story lain), negotiable (detail bisa dibicarakan), valuable (bernilai bagi pengguna), estimable (bisa diperkirakan), small (muat dalam satu sprint), dan testable (bisa diuji). Setiap story dilengkapi kriteria penerimaan, misalnya dengan pola "Diberikan …, ketika …, maka …".',
          ],
          tabel: TabelMateri(
            kolom: ['Bagian', 'Contoh'],
            baris: [
              [
                'Story',
                'Sebagai mahasiswa, saya ingin memfilter sirkel per mata kuliah',
              ],
              [
                'Kriteria 1',
                'Diberikan filter Basis Data aktif, maka hanya sirkel Basis Data tampil',
              ],
              [
                'Kriteria 2',
                'Ketika filter dihapus, maka semua sirkel tampil kembali',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Story Point, Velocity, dan Sprint Planning',
          paragraf: [
            'Story point mengukur ukuran relatif pekerjaan (kerumitan, jumlah pekerjaan, dan ketidakpastian), bukan jam kerja. Tim biasanya memakai deret mirip Fibonacci: 1, 2, 3, 5, 8, 13. Story yang bernilai 13 atau lebih sebaiknya dipecah karena terlalu besar dan tidak pasti. Estimasi dilakukan bersama, misalnya dengan planning poker, agar semua anggota menyampaikan sudut pandangnya.',
            'Velocity adalah rata-rata story point yang selesai per sprint. Saat sprint planning, tim mengambil story teratas dari backlog sampai kapasitas mendekati velocity. Story yang tidak muat ditunda ke sprint berikutnya; story kecil di bawahnya boleh diambil bila Product Owner setuju.',
          ],
          contoh: ContohSoal(
            soal: 'Tiga sprint terakhir selesai 18, 22, dan 20 poin. Backlog terurut prioritas: Login (8), Filter (5), Gabung sirkel (5), Notifikasi (3), Profil (2). Story mana yang diambil untuk sprint berikutnya?',
            pembahasan:
                'Velocity = (18 + 22 + 20) / 3 = 20 poin.\n'
                'Login + Filter + Gabung = 8 + 5 + 5 = 18 poin.\n'
                'Notifikasi (3) membuat total 21 > 20, jadi ditunda.\n'
                'Profil (2) masih muat: total 20 poin, diambil bila Product Owner setuju.',
          ),
        ),
        BagianMateri(
          judul: 'Definition of Done dan Retrospektif',
          paragraf: [
            'Definition of Done (DoD) adalah daftar syarat yang berlaku untuk semua story sebelum dianggap selesai, misalnya kode sudah di-review, test otomatis lulus, tidak ada peringatan analyzer, dan sudah digabung ke branch utama. Tanpa DoD, "selesai" bisa berarti berbeda bagi setiap anggota, dan masalah baru ketahuan saat demo.',
            'Kemajuan sprint dipantau dengan burndown chart, yaitu grafik sisa story point per hari. Garis yang mendatar menandakan pekerjaan macet. Di akhir sprint, retrospektif menjawab tiga pertanyaan: apa yang berjalan baik, apa yang perlu diperbaiki, dan satu atau dua tindakan konkret untuk sprint berikutnya. Tindakan itu dicatat agar bisa dicek pada retrospektif selanjutnya.',
          ],
        ),
      ],
      ringkasan: [
        'Scrum bekerja dalam sprint pendek yang masing-masing menghasilkan increment.',
        'Peran: Product Owner, Scrum Master, dan Developers.',
        'User story ditulis dari sudut pandang pengguna dan memenuhi INVEST.',
        'Sprint planning mengambil story teratas sampai kapasitas mendekati velocity.',
        'Definition of Done dan retrospektif menjaga kualitas dan perbaikan proses.',
      ],
    ),

    // ---------------- Topik Khusus Informatika ----------------
    Materi(
      id: 'm-ti702',
      judul: 'Membaca dan Meringkas Paper Ilmiah Informatika',
      mataKuliah: 'Topik Khusus Informatika',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverStrukdat,
      bagian: [
        BagianMateri(
          judul: 'Struktur Paper Informatika',
          paragraf: [
            'Sebagian besar paper informatika mengikuti struktur yang mirip: abstrak, pendahuluan, penelitian terkait (related work), metode atau rancangan sistem, eksperimen dan evaluasi, pembahasan, kesimpulan, dan daftar pustaka. Pendahuluan biasanya ditutup dengan daftar kontribusi, yaitu hal baru yang ditawarkan paper. Bagian ini paling penting untuk dipahami lebih dulu.',
            'Abstrak meringkas masalah, pendekatan, dan hasil utama dalam satu paragraf. Bagian evaluasi menjelaskan dataset, pembanding (baseline), metrik, dan hasil dalam tabel atau grafik. Pembahasan menafsirkan hasil dan sering memuat keterbatasan penelitian, yang berguna sebagai ide penelitian lanjutan.',
          ],
        ),
        BagianMateri(
          judul: 'Strategi Membaca Tiga Tahap',
          paragraf: [
            'Membaca paper dari awal sampai akhir sekaligus jarang efektif. Strategi tiga tahap lebih hemat waktu. Tahap pertama (5–10 menit): baca judul, abstrak, pendahuluan, judul subbagian, dan kesimpulan untuk menjawab apa masalahnya dan apa kontribusinya. Dari tahap ini kita bisa memutuskan apakah paper relevan.',
            'Tahap kedua (sekitar satu jam): baca isi dengan saksama, perhatikan gambar, tabel, dan grafik, lalu tandai istilah atau rujukan yang belum dipahami. Tahap ketiga hanya untuk paper yang sangat penting: coba susun ulang metode dan eksperimennya di kepala atau di kode, lalu kritisi asumsinya.',
            'Selama membaca, catat jawaban atas lima pertanyaan: masalah apa yang diselesaikan, mengapa penting, bagaimana caranya, seberapa baik hasilnya dibanding pembanding, dan apa keterbatasannya.',
          ],
        ),
        BagianMateri(
          judul: 'Membaca Tabel Hasil Eksperimen',
          paragraf: [
            'Paper klasifikasi biasanya melaporkan precision, recall, dan F1-score. Precision menjawab "dari yang diprediksi positif, berapa yang benar", sedangkan recall menjawab "dari yang benar-benar positif, berapa yang berhasil ditemukan". F1 adalah rata-rata harmonik keduanya dan berguna ketika jumlah data positif dan negatif tidak seimbang.',
            'Saat membandingkan dengan baseline, periksa apakah dataset dan pembagian datanya sama, apakah selisihnya cukup besar, dan apakah hasil dirata-ratakan dari beberapa kali percobaan. Kenaikan 0,5 poin pada satu kali percobaan belum tentu berarti metode baru lebih baik.',
          ],
          rumus: [
            'Precision = TP / (TP + FP)',
            'Recall = TP / (TP + FN)',
            'F1 = 2 × Precision × Recall / (Precision + Recall)',
          ],
          contoh: ContohSoal(
            soal: 'Model pendeteksi spam menghasilkan TP = 40, FP = 10, dan FN = 20. Hitung precision, recall, dan F1.',
            pembahasan:
                'Precision = 40 / (40 + 10) = 0,80.\n'
                'Recall = 40 / (40 + 20) = 0,667.\n'
                'F1 = 2 × 0,80 × 0,667 / (0,80 + 0,667) = 1,067 / 1,467 ≈ 0,727.\n'
                'Model jarang salah menandai spam, tetapi masih melewatkan sepertiga spam.',
          ),
        ),
        BagianMateri(
          judul: 'Menulis Ringkasan Satu Halaman',
          paragraf: [
            'Ringkasan satu halaman memakai kata-kata sendiri dan disusun ulang menurut kebutuhan kita, bukan menyalin abstrak. Susunan yang mudah dipakai adalah: identitas paper, masalah, kontribusi, metode singkat, hasil utama dengan angka, keterbatasan, dan relevansi dengan topik kita.',
            'Bila mengutip kalimat asli, beri tanda petik dan sumbernya. Simpan ringkasan bersama data sitasi lengkap di pengelola referensi agar mudah dipakai saat menulis tinjauan pustaka. Kebiasaan ini mencegah plagiarisme yang tidak disengaja dan menghemat waktu ketika menyusun proposal.',
          ],
          tabel: TabelMateri(
            kolom: ['Bagian ringkasan', 'Isi'],
            baris: [
              [
                'Masalah',
                'Satu sampai dua kalimat tentang masalah yang diselesaikan',
              ],
              ['Kontribusi', 'Hal baru yang ditawarkan paper'],
              ['Metode', 'Pendekatan inti tanpa detail rumus'],
              ['Hasil', 'Angka utama dan pembandingnya'],
              ['Keterbatasan', 'Hal yang belum dijawab paper'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Pahami kontribusi paper di akhir pendahuluan lebih dulu.',
        'Baca dalam tiga tahap: sekilas, saksama, lalu kritis untuk paper penting.',
        'Precision, recall, dan F1 dibaca bersama; bandingkan dengan baseline secara adil.',
        'Ringkasan ditulis dengan kata-kata sendiri dan disertai sitasi lengkap.',
      ],
    ),

    // ---------------- Seminar Informatika ----------------
    Materi(
      id: 'm-ti801',
      judul: 'Proposal Penelitian, Tinjauan Pustaka, dan Slide Seminar',
      mataKuliah: 'Seminar Informatika',
      prodi: KurikulumData.ti,
      format: 'PPT',
      halaman: 14,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Dari Masalah ke Rumusan Penelitian',
          paragraf: [
            'Penelitian informatika berangkat dari masalah nyata yang bisa diukur. Contohnya, pesan penipuan lewat SMS berbahasa Indonesia masih lolos dari penyaring yang dilatih dengan data berbahasa Inggris. Masalah ini kemudian dipersempit menjadi pertanyaan yang bisa dijawab dengan eksperimen, misalnya "seberapa akurat model klasifikasi teks mendeteksi SMS penipuan berbahasa Indonesia dibanding metode berbasis kata kunci?".',
            'Rumusan masalah yang baik spesifik, punya variabel yang terukur, dan mungkin diselesaikan dalam satu semester dengan sumber daya yang tersedia. Tujuan penelitian menjawab rumusan secara langsung, sedangkan batasan menjelaskan apa yang tidak dikerjakan, misalnya hanya teks tanpa tautan dan gambar.',
          ],
        ),
        BagianMateri(
          judul: 'Tinjauan Pustaka dan Matriks Literatur',
          paragraf: [
            'Tinjauan pustaka bukan daftar ringkasan paper satu per satu, melainkan peta penelitian yang sudah ada dan celah yang akan diisi. Cara praktis menyusunnya adalah matriks literatur: setiap baris satu studi, kolomnya metode, data, hasil, dan keterbatasan. Dari matriks itu terlihat pola, misalnya sebagian besar studi memakai data berbahasa Inggris atau belum membandingkan beberapa model.',
            'Utamakan sumber primer dari jurnal dan prosiding bereputasi dalam lima tahun terakhir, ditambah rujukan klasik untuk teori dasar. Tulis tinjauan per tema, lalu tutup dengan paragraf yang menyatakan posisi penelitianmu terhadap studi-studi tersebut.',
          ],
          tabel: TabelMateri(
            kolom: ['Studi', 'Metode', 'Data', 'Celah'],
            baris: [
              [
                'Studi A',
                'Naive Bayes',
                'SMS bahasa Inggris',
                'Belum bahasa Indonesia',
              ],
              [
                'Studi B',
                'Kata kunci',
                'SMS bahasa Indonesia',
                'Tanpa pembelajaran mesin',
              ],
              [
                'Studi C',
                'Model transformer',
                'Surel bahasa Indonesia',
                'Belum diuji pada SMS',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Metodologi dan Rancangan Evaluasi',
          paragraf: [
            'Bab metodologi menjelaskan langkah penelitian secara berurutan sehingga orang lain bisa mengulanginya: pengumpulan data, pelabelan, praproses teks, pembagian data latih dan uji, pemilihan model, pelatihan, dan evaluasi. Setiap langkah disertai alasan pemilihannya, misalnya mengapa data dibagi 80:20 atau mengapa memakai validasi silang lima lipatan.',
            'Rancangan evaluasi harus menyebut baseline dan metrik sejak awal. Untuk data yang tidak seimbang, F1-score lebih jujur daripada akurasi. Tuliskan juga ancaman validitas, misalnya label yang dibuat satu orang saja, agar penguji melihat bahwa keterbatasan sudah dipikirkan.',
          ],
        ),
        BagianMateri(
          judul: 'Alur Slide Seminar Hasil',
          paragraf: [
            'Seminar hasil biasanya berdurasi 10–15 menit. Alur slide yang lazim: judul, latar belakang dan masalah, tujuan, metode, hasil, pembahasan, kesimpulan, dan saran. Satu slide sebaiknya memuat satu gagasan dengan teks singkat; detail dibiarkan di naskah laporan. Tabel hasil cukup menampilkan angka terpenting dengan penanda pada hasil terbaik.',
            'Siapkan juga slide cadangan berisi detail yang mungkin ditanyakan, seperti parameter model dan contoh kesalahan prediksi. Saat tanya jawab, ulangi inti pertanyaan, jawab langsung, lalu rujuk data. Bila belum tahu jawabannya, akui dengan jujur dan catat sebagai masukan.',
          ],
          tabel: TabelMateri(
            kolom: ['Slide', 'Isi', 'Waktu'],
            baris: [
              ['1–2', 'Judul, latar belakang, masalah', '2 menit'],
              ['3', 'Tujuan dan batasan', '1 menit'],
              ['4–5', 'Metode dan data', '2 menit'],
              ['6–8', 'Hasil dan pembahasan', '4 menit'],
              ['9', 'Kesimpulan dan saran', '1 menit'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Rumusan masalah spesifik, terukur, dan bisa diselesaikan dalam waktu yang tersedia.',
        'Matriks literatur membantu menemukan pola dan celah penelitian.',
        'Metodologi ditulis berurutan dengan baseline dan metrik yang jelas.',
        'Slide seminar: satu gagasan per slide, siapkan slide cadangan untuk tanya jawab.',
      ],
    ),
  ];
}
