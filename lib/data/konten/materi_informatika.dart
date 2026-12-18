import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Teknik Informatika yang punya sirkel (6-E4).
///
/// Id m1–m4 dipertahankan dari iterasi sebelumnya (dipakai notifikasi & test);
/// materi lain memakai id `m-<kode mata kuliah>`.
class MateriInformatika {
  MateriInformatika._();

  static const daftar = <Materi>[
    // ---------------- Kalkulus I ----------------
    Materi(
      id: 'm1',
      judul: 'Limit Fungsi dan Sifat-sifatnya',
      mataKuliah: 'Kalkulus I',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Pengertian Limit',
          paragraf: [
            'Limit menjelaskan nilai yang didekati oleh f(x) ketika x bergerak mendekati suatu bilangan c. Notasinya lim x→c f(x) = L, dibaca "limit f(x) untuk x mendekati c sama dengan L". Yang diperhatikan adalah perilaku fungsi di sekitar c, bukan nilai fungsi tepat di c.',
            'Perbedaan ini penting karena sebuah fungsi bisa tidak terdefinisi di c tetapi tetap memiliki limit. Contohnya f(x) = (x² − 4)/(x − 2). Untuk x = 2 penyebutnya nol sehingga f(2) tidak ada. Namun bila x diambil semakin dekat ke 2, baik dari bawah maupun dari atas, nilai f(x) semakin dekat ke 4.',
            'Tabel di bawah menunjukkan pendekatan tersebut secara numerik. Cara ini berguna untuk menebak nilai limit, tetapi jawaban akhir tetap dibuktikan dengan cara aljabar yang dibahas pada bagian berikutnya.',
          ],
          tabel: TabelMateri(
            kolom: ['x', 'f(x) = (x² − 4)/(x − 2)'],
            baris: [
              ['1,9', '3,9'],
              ['1,99', '3,99'],
              ['2,01', '4,01'],
              ['2,1', '4,1'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Limit Kiri dan Limit Kanan',
          paragraf: [
            'Bilangan x dapat mendekati c dari dua arah. Limit kiri, ditulis lim x→c⁻ f(x), memakai nilai x yang lebih kecil dari c. Limit kanan, ditulis lim x→c⁺ f(x), memakai nilai x yang lebih besar dari c. Kedua limit sepihak ini sering dipakai pada fungsi bagian demi bagian dan fungsi nilai mutlak.',
            'Aturan utamanya: lim x→c f(x) = L ada jika dan hanya jika limit kiri dan limit kanan sama-sama ada dan bernilai L. Bila kedua nilainya berbeda, grafik fungsi "melompat" di x = c dan limitnya dikatakan tidak ada.',
            'Saat mengerjakan soal, periksa rumus mana yang berlaku di kiri dan di kanan c, lalu hitung masing-masing. Jangan langsung mensubstitusi c ke satu rumus saja.',
          ],
          contoh: ContohSoal(
            soal: 'Tentukan lim x→0 |x|/x.',
            pembahasan:
                'Untuk x < 0, |x| = −x sehingga |x|/x = −1. Limit kiri = −1.\n'
                'Untuk x > 0, |x| = x sehingga |x|/x = 1. Limit kanan = 1.\n'
                'Karena −1 ≠ 1, lim x→0 |x|/x tidak ada.',
          ),
        ),
        BagianMateri(
          judul: 'Sifat-sifat Limit',
          paragraf: [
            'Bila lim x→c f(x) = A dan lim x→c g(x) = B, limit dari gabungan kedua fungsi dapat dihitung dari A dan B. Sifat-sifat ini membuat kita tidak perlu membuat tabel setiap kali menghitung limit.',
            'Akibatnya, untuk fungsi polinom dan fungsi rasional yang penyebutnya tidak nol di c, limit cukup dihitung dengan substitusi langsung: lim x→c p(x) = p(c). Substitusi langsung juga berlaku untuk fungsi akar selama hasilnya terdefinisi.',
            'Perhatikan syarat pada sifat hasil bagi: limit penyebut harus tidak nol. Jika substitusi menghasilkan bentuk 0/0, sifat ini belum bisa dipakai dan bentuknya perlu diolah lebih dulu. Dua sifat dasar yang melandasi semuanya adalah limit konstanta, lim x→c k = k, dan limit identitas, lim x→c x = c; gabungan keduanya dengan sifat di bawah menjelaskan mengapa substitusi langsung pada polinom selalu benar.',
          ],
          rumus: [
            'lim [f(x) ± g(x)] = A ± B',
            'lim [k · f(x)] = k · A',
            'lim [f(x) · g(x)] = A · B',
            'lim [f(x) / g(x)] = A / B, dengan B ≠ 0',
            'lim [f(x)]ⁿ = Aⁿ',
          ],
          contoh: ContohSoal(
            soal: 'Hitung lim x→3 (2x² − 5x + 1).',
            pembahasan:
                'Fungsinya polinom, jadi substitusi langsung x = 3.\n'
                '2(3)² − 5(3) + 1 = 18 − 15 + 1 = 4.',
          ),
        ),
        BagianMateri(
          judul: 'Bentuk Tak Tentu dan Limit di Tak Hingga',
          paragraf: [
            'Bentuk 0/0 disebut bentuk tak tentu karena nilainya belum bisa dipastikan. Strategi umumnya adalah menyederhanakan fungsi: memfaktorkan lalu mencoret faktor yang sama, atau mengalikan dengan bentuk sekawan bila ada akar. Setelah disederhanakan, substitusi langsung biasanya bisa dilakukan.',
            'Limit di tak hingga, lim x→∞ f(x), menanyakan perilaku fungsi ketika x membesar tanpa batas. Untuk fungsi rasional, bagi pembilang dan penyebut dengan pangkat x tertinggi pada penyebut. Suku berbentuk k/xⁿ akan mendekati 0.',
            'Hasilnya bergantung pada derajat: jika derajat pembilang lebih kecil, limitnya 0; jika sama, limitnya perbandingan koefisien pangkat tertinggi; jika lebih besar, nilainya tumbuh tanpa batas. Bentuk tak tentu lain yang sering muncul adalah ∞/∞ dan ∞ − ∞; keduanya juga harus diolah lebih dulu, misalnya dengan membagi pangkat tertinggi atau mengalikan dengan bentuk sekawan.',
          ],
          contoh: ContohSoal(
            soal: 'Hitung (a) lim x→2 (x² − 4)/(x − 2) dan (b) lim x→∞ (3x² + 1)/(x² − 5).',
            pembahasan:
                '(a) Substitusi menghasilkan 0/0. Faktorkan: (x − 2)(x + 2)/(x − 2) = x + 2 untuk x ≠ 2. Jadi limitnya 2 + 2 = 4.\n'
                '(b) Bagi dengan x²: (3 + 1/x²)/(1 − 5/x²). Saat x → ∞, 1/x² → 0, sehingga limitnya 3/1 = 3.',
          ),
        ),
      ],
      ringkasan: [
        'Limit melihat nilai yang didekati f(x) di sekitar c, bukan nilai f(c).',
        'Limit ada jika limit kiri dan limit kanan ada dan sama.',
        'Polinom cukup dihitung dengan substitusi langsung memakai sifat-sifat limit.',
        'Bentuk 0/0 diselesaikan dengan pemfaktoran atau perkalian sekawan.',
        'Limit fungsi rasional di tak hingga ditentukan oleh derajat pembilang dan penyebut.',
      ],
    ),

    // ---------------- Struktur Data ----------------
    Materi(
      id: 'm2',
      judul: 'Traversal Tree dan Graph',
      mataKuliah: 'Struktur Data',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverStrukdat,
      bagian: [
        BagianMateri(
          judul: 'Istilah pada Pohon Biner',
          paragraf: [
            'Tree adalah struktur data hierarkis yang terdiri atas simpul (node) dan sisi. Simpul paling atas disebut root, simpul tanpa anak disebut leaf, dan tinggi tree adalah banyak sisi pada jalur terpanjang dari root ke leaf. Pada pohon biner, setiap simpul memiliki paling banyak dua anak: anak kiri dan anak kanan.',
            'Karena setiap anak juga merupakan akar dari subtree, banyak operasi tree ditulis secara rekursif: kerjakan simpul saat ini, lalu panggil fungsi yang sama untuk subtree kiri dan kanan. Kasus dasarnya adalah simpul kosong (None), tempat rekursi berhenti.',
            'Contoh tree yang dipakai di seluruh materi ini: root A memiliki anak B (kiri) dan C (kanan); B memiliki anak D dan E; C memiliki anak kanan F.',
          ],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
class Node:
    def __init__(self, data, kiri=None, kanan=None):
        self.data = data
        self.kiri = kiri
        self.kanan = kanan

# Tree contoh: A(B(D, E), C(-, F))
root = Node('A',
            Node('B', Node('D'), Node('E')),
            Node('C', None, Node('F')))''',
          ),
        ),
        BagianMateri(
          judul: 'Preorder, Inorder, dan Postorder',
          paragraf: [
            'Ketiga traversal ini menelusuri tree secara mendalam dan hanya berbeda pada kapan simpul akar dikunjungi. Preorder mengunjungi akar sebelum kedua subtree (akar–kiri–kanan), inorder di antara keduanya (kiri–akar–kanan), dan postorder setelah keduanya (kiri–kanan–akar).',
            'Setiap urutan punya kegunaan. Preorder cocok untuk menyalin struktur tree, inorder pada binary search tree menghasilkan data terurut naik, dan postorder dipakai saat menghapus tree atau menghitung ekspresi aritmetika karena anak harus diproses lebih dulu.',
            'Kompleksitas waktu ketiganya O(n) karena setiap simpul dikunjungi tepat satu kali. Cara cepat mengingatnya: nama traversal menunjukkan posisi akar. Pre berarti akar di depan, in berarti akar di tengah, dan post berarti akar di belakang, sedangkan urutan kiri lalu kanan selalu sama. Saat mengerjakan soal, tulis hasil per subtree lebih dulu, lalu gabungkan sesuai posisi akarnya.',
          ],
          tabel: TabelMateri(
            kolom: ['Traversal', 'Urutan', 'Hasil pada tree contoh'],
            baris: [
              ['Preorder', 'akar–kiri–kanan', 'A B D E C F'],
              ['Inorder', 'kiri–akar–kanan', 'D B E A C F'],
              ['Postorder', 'kiri–kanan–akar', 'D E B F C A'],
            ],
          ),
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
def inorder(node):
    if node is None:          # kasus dasar
        return
    inorder(node.kiri)
    print(node.data, end=' ')
    inorder(node.kanan)

inorder(root)   # D B E A C F''',
          ),
        ),
        BagianMateri(
          judul: 'BFS dan DFS pada Graph',
          paragraf: [
            'Graph lebih umum daripada tree: simpulnya boleh membentuk siklus dan tidak punya akar. Karena itu penelusuran graph wajib mencatat simpul yang sudah dikunjungi (visited) agar tidak berputar tanpa henti.',
            'Breadth-First Search (BFS) memakai antrean (queue) dan mengunjungi simpul lapis demi lapis berdasarkan jarak dari simpul awal. Pada graph tanpa bobot, BFS menghasilkan jalur dengan jumlah sisi paling sedikit. Depth-First Search (DFS) memakai tumpukan (stack) atau rekursi dan menelusuri satu cabang sedalam mungkin sebelum mundur.',
            'Dengan representasi adjacency list, BFS maupun DFS berjalan dalam O(V + E), dengan V banyak simpul dan E banyak sisi. Pilih BFS untuk mencari jarak terpendek atau tingkat pertemanan terdekat, dan DFS untuk mendeteksi siklus, mencari komponen terhubung, atau menyusun urutan topologis.',
          ],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
from collections import deque

def bfs(graph, awal):
    visited = {awal}
    antrean = deque([awal])
    urutan = []
    while antrean:
        u = antrean.popleft()
        urutan.append(u)
        for v in graph[u]:
            if v not in visited:
                visited.add(v)
                antrean.append(v)
    return urutan''',
          ),
          contoh: ContohSoal(
            soal: 'Graph: 1–2, 1–3, 2–4, 3–4, 4–5. Tentukan urutan BFS dan DFS dari simpul 1 (tetangga dikunjungi dari nomor terkecil).',
            pembahasan:
                'BFS: 1, lalu tetangganya 2 dan 3, lalu 4 (dari 2), lalu 5. Urutan: 1 2 3 4 5.\n'
                'DFS: 1 → 2 → 4 → 3 (tetangga 4 yang belum dikunjungi), mundur ke 4 → 5. Urutan: 1 2 4 3 5.',
          ),
        ),
      ],
      ringkasan: [
        'Preorder, inorder, dan postorder berbeda pada kapan akar dikunjungi.',
        'Inorder pada binary search tree menghasilkan data terurut.',
        'BFS memakai queue dan menelusuri per lapis; DFS memakai stack atau rekursi.',
        'Penelusuran graph wajib mencatat simpul visited; kompleksitasnya O(V + E).',
      ],
    ),

    // ---------------- Basis Data ----------------
    Materi(
      id: 'm3',
      judul: 'Normalisasi 1NF sampai 3NF',
      mataKuliah: 'Basis Data',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 8,
      cover: AppAssets.coverBasisData,
      bagian: [
        BagianMateri(
          judul: 'Mengapa Perlu Normalisasi',
          paragraf: [
            'Normalisasi adalah proses memecah tabel agar setiap fakta disimpan di satu tempat saja. Tujuannya mengurangi redundansi data dan mencegah anomali, yaitu keanehan yang muncul saat data ditambah, diubah, atau dihapus.',
            'Perhatikan tabel KRS di bawah. Nama mahasiswa dan nama dosen ditulis berulang. Bila dosen Basis Data berganti, semua barisnya harus diubah (anomali update). Mata kuliah baru tidak bisa dicatat sebelum ada mahasiswa yang mengambilnya (anomali insert). Bila satu-satunya peserta suatu mata kuliah keluar, data dosennya ikut hilang (anomali delete).',
            'Normalisasi dilakukan bertahap. Setiap bentuk normal mensyaratkan bentuk normal sebelumnya sudah terpenuhi. Bentuk normal yang lebih tinggi seperti BCNF dan 4NF juga ada, tetapi untuk sebagian besar kebutuhan kuliah dan aplikasi, sampai 3NF sudah memadai.',
          ],
          tabel: TabelMateri(
            kolom: ['NIM', 'Nama', 'Kode MK', 'Nama MK', 'Dosen'],
            baris: [
              ['101', 'Ani', 'BD01', 'Basis Data', 'Pak Budi'],
              ['101', 'Ani', 'SO02', 'Sistem Operasi', 'Bu Rina'],
              ['102', 'Dodi', 'BD01', 'Basis Data', 'Pak Budi'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Bentuk Normal Pertama (1NF)',
          paragraf: [
            'Sebuah tabel memenuhi 1NF bila setiap sel berisi satu nilai atomik dan tidak ada kelompok kolom yang berulang. Kolom seperti "Mata Kuliah: Basis Data, Sistem Operasi" dalam satu sel melanggar 1NF karena berisi lebih dari satu nilai.',
            'Cara memperbaikinya adalah memecah nilai jamak menjadi beberapa baris, lalu menentukan kunci utama yang membuat setiap baris unik. Pada tabel KRS, kombinasi (NIM, Kode MK) dipilih sebagai kunci utama komposit.',
            'Tabel 1NF sudah bisa diolah dengan SQL, tetapi redundansi dan ketiga anomali tadi masih ada. Karena itu proses dilanjutkan ke 2NF. Perhatikan juga bahwa 1NF melarang kolom berulang seperti MK1, MK2, dan MK3 pada satu baris; pola semacam itu harus diubah menjadi baris-baris terpisah.',
          ],
        ),
        BagianMateri(
          judul: 'Bentuk Normal Kedua (2NF)',
          paragraf: [
            'Dasar 2NF adalah ketergantungan fungsional: A → B berarti setiap nilai A menentukan tepat satu nilai B. Pada tabel KRS, NIM → Nama dan Kode MK → Nama MK, Dosen.',
            'Tabel memenuhi 2NF bila sudah 1NF dan setiap kolom bukan kunci bergantung pada seluruh kunci utama, bukan hanya sebagiannya. Nama hanya bergantung pada NIM, padahal kuncinya (NIM, Kode MK). Ini disebut ketergantungan parsial.',
            'Ketergantungan parsial dihilangkan dengan memindahkan kolom tersebut ke tabel baru bersama bagian kunci yang menentukannya. Hasilnya tiga tabel: Mahasiswa(NIM, Nama), MataKuliah(Kode MK, Nama MK, Dosen), dan KRS(NIM, Kode MK). Tabel yang kunci utamanya hanya satu kolom otomatis memenuhi 2NF bila sudah 1NF, karena tidak mungkin ada ketergantungan pada sebagian kunci.',
          ],
        ),
        BagianMateri(
          judul: 'Bentuk Normal Ketiga (3NF)',
          paragraf: [
            'Tabel memenuhi 3NF bila sudah 2NF dan tidak ada ketergantungan transitif, yaitu kolom bukan kunci yang bergantung pada kolom bukan kunci lain. Misalkan tabel MataKuliah juga menyimpan NIP dan Nama Dosen: Kode MK → NIP dan NIP → Nama Dosen, sehingga Nama Dosen bergantung secara transitif pada Kode MK.',
            'Solusinya memisahkan tabel Dosen(NIP, Nama Dosen) dan menyisakan NIP sebagai foreign key di tabel MataKuliah. Kini nama dosen cukup diubah di satu baris.',
            'Pada praktiknya 3NF sudah cukup untuk sebagian besar aplikasi. Hubungan antartabel dijaga dengan foreign key seperti contoh SQL berikut. Rumusan singkat yang mudah diingat: setiap kolom bukan kunci harus bergantung pada kunci, seluruh kunci, dan tidak pada kolom lain selain kunci.',
          ],
          kode: KodeMateri(
            bahasa: 'SQL',
            isi: r'''
CREATE TABLE dosen (
  nip        CHAR(10) PRIMARY KEY,
  nama_dosen VARCHAR(60) NOT NULL
);

CREATE TABLE mata_kuliah (
  kode_mk CHAR(5) PRIMARY KEY,
  nama_mk VARCHAR(60) NOT NULL,
  nip     CHAR(10) REFERENCES dosen(nip)
);''',
          ),
        ),
      ],
      ringkasan: [
        'Normalisasi mengurangi redundansi dan mencegah anomali insert, update, dan delete.',
        '1NF: setiap sel atomik dan setiap baris punya kunci utama.',
        '2NF: tidak ada kolom yang bergantung hanya pada sebagian kunci komposit.',
        '3NF: tidak ada ketergantungan transitif antarkolom bukan kunci.',
      ],
    ),

    // ---------------- Statistika ----------------
    Materi(
      id: 'm4',
      judul: 'Uji-t untuk Rata-rata',
      mataKuliah: 'Statistika',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverStatistika,
      bagian: [
        BagianMateri(
          judul: 'Menyusun Hipotesis',
          paragraf: [
            'Uji hipotesis dimulai dengan dua pernyataan. Hipotesis nol (H0) menyatakan tidak ada perbedaan atau tidak ada efek, misalnya μ = 68. Hipotesis alternatif (H1) adalah dugaan yang ingin dibuktikan, misalnya μ ≠ 68 (dua arah), μ > 68, atau μ < 68 (satu arah).',
            'Taraf signifikansi α, biasanya 0,05, adalah peluang maksimum menolak H0 padahal H0 benar (kesalahan tipe I). Kesalahan tipe II terjadi bila H0 tidak ditolak padahal H1 benar.',
            'Keputusan diambil dengan membandingkan statistik uji dengan nilai kritis dari tabel, atau membandingkan p-value dengan α. Jika p-value < α, H0 ditolak. Hasil "gagal menolak H0" tidak sama dengan membuktikan H0 benar; artinya bukti belum cukup. Tentukan arah hipotesis dan nilai α sebelum melihat data agar kesimpulan tidak bias.',
          ],
        ),
        BagianMateri(
          judul: 'Uji-t Satu Sampel',
          paragraf: [
            'Uji-t satu sampel membandingkan rata-rata sebuah sampel dengan nilai acuan μ0 ketika simpangan baku populasi tidak diketahui. Uji ini mengasumsikan data berasal dari populasi yang kira-kira berdistribusi normal, terutama bila ukuran sampel kecil.',
            'Statistik uji mengukur seberapa jauh rata-rata sampel dari μ0 dalam satuan galat baku s/√n. Derajat bebasnya n − 1.',
            'Makin besar nilai mutlak t, makin kuat bukti bahwa rata-rata populasi berbeda dari μ0. Nilai kritis bergantung pada derajat bebas dan α: untuk uji dua arah dengan α = 0,05, luas 0,025 diletakkan di setiap ekor distribusi. Bila n besar (misalnya di atas 30), distribusi t sudah sangat mirip distribusi normal baku sehingga nilai kritisnya mendekati 1,96.',
          ],
          rumus: ['t = (x̄ − μ0) / (s / √n)', 'df = n − 1'],
          contoh: ContohSoal(
            soal: 'Rata-rata nilai 16 mahasiswa yang ikut sirkel adalah 72 dengan s = 8. Apakah berbeda dari rata-rata angkatan 68? Gunakan α = 0,05 dua arah.',
            pembahasan:
                'H0: μ = 68, H1: μ ≠ 68.\n'
                't = (72 − 68) / (8 / √16) = 4 / 2 = 2,00; df = 15.\n'
                't tabel (0,025; 15) = 2,131. Karena |2,00| < 2,131, H0 gagal ditolak.\n'
                'Kesimpulan: belum ada bukti cukup bahwa rata-ratanya berbeda dari 68.',
          ),
        ),
        BagianMateri(
          judul: 'Uji-t Dua Sampel Independen',
          paragraf: [
            'Uji ini membandingkan rata-rata dua kelompok yang tidak saling berhubungan, misalnya kelas yang ikut sirkel dan kelas yang tidak. Bila varians kedua populasi dianggap sama, kedua simpangan baku digabung menjadi varians gabungan sp².',
            'Bila varians tidak dapat dianggap sama, gunakan versi Welch yang menghitung galat baku tanpa penggabungan. Untuk data berpasangan, seperti nilai sebelum dan sesudah pada orang yang sama, gunakan uji-t berpasangan, bukan uji ini.',
            'Asumsi uji ini adalah kedua sampel diambil secara acak dan saling bebas, data di setiap kelompok kira-kira berdistribusi normal, dan varians kedua populasi sama. Kesamaan varians dapat diperiksa dengan uji Levene atau dengan aturan praktis: rasio varians terbesar terhadap terkecil tidak lebih dari sekitar 4.',
          ],
          rumus: [
            'sp² = [(n1 − 1)s1² + (n2 − 1)s2²] / (n1 + n2 − 2)',
            't = (x̄1 − x̄2) / [sp · √(1/n1 + 1/n2)]',
            'df = n1 + n2 − 2',
          ],
          contoh: ContohSoal(
            soal: 'Kelompok A: n = 10, x̄ = 78, s = 6. Kelompok B: n = 10, x̄ = 72, s = 8. Uji perbedaan rata-rata dengan α = 0,05 dua arah.',
            pembahasan:
                'sp² = (9·36 + 9·64) / 18 = 900 / 18 = 50, sp ≈ 7,07.\n'
                'Galat baku = 7,07 × √(0,2) ≈ 3,16.\n'
                't = (78 − 72) / 3,16 ≈ 1,90; df = 18; t tabel = 2,101.\n'
                'Karena 1,90 < 2,101, H0 gagal ditolak.',
          ),
        ),
        BagianMateri(
          judul: 'Langkah Pengerjaan dan Pelaporan',
          paragraf: [
            'Agar tidak ada langkah yang terlewat, kerjakan uji-t dengan urutan yang sama setiap kali. Menuliskan langkah secara eksplisit juga memudahkan pemeriksa memberi nilai parsial saat ujian.',
            'Saat melaporkan hasil, sebutkan statistik uji, derajat bebas, dan keputusan, misalnya "t(15) = 2,00; p > 0,05". Tambahkan kesimpulan dalam kalimat yang sesuai konteks soal, bukan hanya "H0 diterima".',
            'Ingat bahwa signifikan secara statistik belum tentu penting secara praktis. Selisih rata-rata 0,5 poin bisa signifikan bila sampelnya sangat besar, tetapi mungkin tidak berarti apa-apa bagi kebijakan perkuliahan. Karena itu, laporkan juga besar selisihnya, bukan hanya keputusan menolak atau tidak menolak H0.',
          ],
          tabel: TabelMateri(
            kolom: ['Langkah', 'Yang dikerjakan'],
            baris: [
              ['1', 'Tulis H0 dan H1 serta tentukan α'],
              ['2', 'Pilih uji: satu sampel, dua sampel, atau berpasangan'],
              ['3', 'Hitung statistik t dan derajat bebas'],
              ['4', 'Bandingkan dengan t tabel atau p-value'],
              ['5', 'Tulis keputusan dan kesimpulan sesuai konteks'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'H0 menyatakan tidak ada perbedaan; H1 adalah dugaan yang ingin dibuktikan.',
        'Uji-t satu sampel: t = (x̄ − μ0)/(s/√n) dengan df = n − 1.',
        'Uji-t dua sampel independen memakai varians gabungan dan df = n1 + n2 − 2.',
        'Tolak H0 bila |t| melebihi t tabel atau p-value < α.',
      ],
    ),

    // ---------------- Pemrograman Mobile ----------------
    Materi(
      id: 'm-ti401',
      judul: 'Layout Flutter dengan Row, Column, dan Stack',
      mataKuliah: 'Pemrograman Mobile',
      prodi: KurikulumData.ti,
      format: 'PPT',
      halaman: 20,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Cara Flutter Menyusun Layout',
          paragraf: [
            'Tampilan Flutter tersusun dari pohon widget. Aturan layout-nya bisa diringkas dalam satu kalimat: constraint turun, ukuran naik, induk menentukan posisi. Induk memberi batas lebar dan tinggi minimum–maksimum kepada anak, anak memilih ukurannya sendiri di dalam batas itu, lalu induk menempatkan anak.',
            'Memahami aturan ini menjelaskan banyak masalah umum. Container tanpa ukuran akan mengikuti constraint induknya, sedangkan teks panjang di dalam Row bisa menyebabkan garis peringatan kuning-hitam "overflowed" karena Row memberi anaknya lebar tak terbatas pada sumbu utamanya.',
            'Sebelum menulis kode, sketsakan tampilan menjadi kotak-kotak: mana yang berjajar mendatar (Row), menurun (Column), atau bertumpuk (Stack). Sketsa ini langsung menjadi struktur widget. Saat layout tidak sesuai harapan, Widget Inspector di DevTools membantu melihat constraint dan ukuran setiap widget.',
          ],
        ),
        BagianMateri(
          judul: 'Row dan Column',
          paragraf: [
            'Row menyusun anak secara horizontal, Column secara vertikal. Keduanya punya sumbu utama (arah susunan) dan sumbu silang (tegak lurus). mainAxisAlignment mengatur sebaran anak di sumbu utama, misalnya start, center, atau spaceBetween, sedangkan crossAxisAlignment mengatur perataan di sumbu silang.',
            'Untuk membagi sisa ruang, bungkus anak dengan Expanded atau Flexible. Expanded memaksa anak mengisi sisa ruang sesuai nilai flex, sehingga dua Expanded dengan flex 2 dan 3 membagi ruang 40% : 60%. Flexible mengizinkan anak lebih kecil dari jatah ruangnya.',
            'Jarak antaranak sebaiknya memakai SizedBox atau properti spacing agar konsisten, bukan padding acak di setiap anak. Bila isi Row bisa lebih lebar dari layar, misalnya deretan chip, bungkus Row dengan SingleChildScrollView horizontal atau ganti dengan Wrap agar anak turun ke baris berikutnya.',
          ],
          kode: KodeMateri(
            bahasa: 'Dart',
            isi: r'''
Row(
  children: [
    const CircleAvatar(radius: 22),
    const SizedBox(width: 12),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Raka Pratama'),
          Text('Mentor Kalkulus I'),
        ],
      ),
    ),
    IconButton(
      tooltip: 'Menu lainnya',
      onPressed: () {},
      icon: const Icon(Icons.more_vert),
    ),
  ],
)''',
          ),
        ),
        BagianMateri(
          judul: 'Stack dan Positioned',
          paragraf: [
            'Stack menumpuk anak-anaknya: anak pertama berada paling bawah dan anak terakhir paling atas. Pola ini dipakai untuk menaruh label di atas gambar, lencana di pojok avatar, atau tombol mengambang di atas konten.',
            'Anak tanpa Positioned diletakkan menurut properti alignment milik Stack. Anak yang dibungkus Positioned ditempatkan dengan jarak dari tepi, misalnya top: 8 dan right: 8 untuk pojok kanan atas. Ukuran Stack mengikuti anak terbesar yang tidak memakai Positioned.',
            'Hindari memakai Stack untuk menyusun elemen yang sebenarnya berurutan, karena posisi absolut mudah bertabrakan ketika ukuran layar atau ukuran huruf berubah. Untuk elemen yang perlu ditengahkan di atas gambar, gunakan Align atau properti alignment pada Stack daripada menghitung jarak secara manual.',
          ],
          kode: KodeMateri(
            bahasa: 'Dart',
            isi: r'''
Stack(
  children: [
    Image.asset('assets/images/sampul.png', fit: BoxFit.cover),
    const Positioned(
      top: 8,
      right: 8,
      child: Chip(label: Text('Online')),
    ),
  ],
)''',
          ),
        ),
        BagianMateri(
          judul: 'Layout Responsif',
          paragraf: [
            'Satu aplikasi bisa dibuka di ponsel tegak, ponsel mendatar, tablet, dan desktop. MediaQuery.sizeOf(context) memberi ukuran layar, sedangkan LayoutBuilder memberi constraint dari induk langsung, sehingga lebih tepat untuk widget yang dipakai di berbagai tempat.',
            'Pola umum Material 3 memakai breakpoint lebar 600 dan 840 piksel: di bawah 600 satu kolom, 600–839 dua kolom, dan 840 ke atas memakai navigasi samping. Pada ponsel mendatar, tinggi layar sangat terbatas, jadi bungkus konten panjang dengan SingleChildScrollView atau ListView.',
            'Selain lebar, perhatikan juga ukuran huruf. Pengguna bisa memperbesar teks lewat pengaturan aksesibilitas, sehingga kartu bertinggi tetap dapat terpotong. Hindari tinggi tetap untuk wadah berisi teks, atau hitung tingginya dengan memperhitungkan skala teks dari MediaQuery.textScalerOf(context). Uji tampilan di beberapa ukuran layar sebelum dianggap selesai.',
          ],
          kode: KodeMateri(
            bahasa: 'Dart',
            isi: r'''
LayoutBuilder(
  builder: (context, constraints) {
    final kolom = constraints.maxWidth >= 840
        ? 3
        : constraints.maxWidth >= 600 ? 2 : 1;
    return GridView.count(
      crossAxisCount: kolom,
      children: const [/* kartu-kartu */],
    );
  },
)''',
          ),
        ),
      ],
      ringkasan: [
        'Constraint turun, ukuran naik, induk menentukan posisi anak.',
        'Row dan Column punya sumbu utama dan sumbu silang; Expanded membagi sisa ruang.',
        'Stack menumpuk widget; Positioned menempatkan anak dari tepi.',
        'Gunakan LayoutBuilder dan breakpoint 600/840 untuk layout responsif.',
      ],
    ),

    // ---------------- Algoritma dan Pemrograman ----------------
    Materi(
      id: 'm-ti102',
      judul: 'Flowchart, Pseudocode, dan Struktur Kontrol',
      mataKuliah: 'Algoritma dan Pemrograman',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverStrukdat,
      bagian: [
        BagianMateri(
          judul: 'Algoritma dan Ciri-cirinya',
          paragraf: [
            'Algoritma adalah urutan langkah logis dan terbatas untuk menyelesaikan suatu masalah. Resep masakan dan petunjuk arah adalah contoh algoritma sehari-hari. Dalam pemrograman, algoritma disusun lebih dulu sebelum diterjemahkan ke bahasa pemrograman tertentu.',
            'Algoritma yang baik memiliki lima ciri: punya masukan (input), menghasilkan keluaran (output), setiap langkahnya jelas dan tidak ambigu (definite), dapat dikerjakan (effective), dan pasti berhenti setelah sejumlah langkah (finite).',
            'Kebiasaan yang membantu: tulis dulu apa masukan dan keluaran yang diminta soal, kemudian pikirkan langkah yang mengubah masukan menjadi keluaran. Banyak kesalahan program berawal dari salah memahami soal, bukan dari salah menulis kode. Satu masalah bisa memiliki banyak algoritma yang benar; algoritma yang lebih baik biasanya memerlukan langkah lebih sedikit atau memori lebih kecil.',
          ],
        ),
        BagianMateri(
          judul: 'Flowchart dan Pseudocode',
          paragraf: [
            'Flowchart menggambarkan algoritma dengan simbol standar yang dihubungkan garis alir. Bentuk visual ini memudahkan melihat percabangan dan perulangan, tetapi menjadi besar untuk algoritma yang panjang.',
            'Pseudocode menuliskan algoritma dengan bahasa semi-formal, misalnya BACA, JIKA, SELAMA, dan TULIS. Pseudocode tidak terikat aturan sintaks bahasa tertentu, sehingga fokus pada logika dan mudah diterjemahkan ke Python, C, atau Java.',
            'Contoh pseudocode untuk menentukan bilangan genap: BACA n; JIKA n mod 2 = 0 MAKA TULIS "genap" SELAIN ITU TULIS "ganjil". Pada flowchart, langkah yang sama digambar dengan jajaran genjang untuk BACA, belah ketupat untuk kondisi n mod 2 = 0 dengan cabang Ya dan Tidak, lalu jajaran genjang untuk TULIS. Setiap flowchart punya tepat satu titik mulai, dan semua jalurnya berakhir di titik selesai.',
          ],
          tabel: TabelMateri(
            kolom: ['Simbol', 'Nama', 'Fungsi'],
            baris: [
              ['Oval', 'Terminator', 'Mulai dan selesai'],
              [
                'Jajaran genjang',
                'Input/output',
                'Membaca atau menampilkan data',
              ],
              ['Persegi panjang', 'Proses', 'Perhitungan atau pengisian nilai'],
              ['Belah ketupat', 'Keputusan', 'Kondisi ya/tidak'],
              ['Panah', 'Garis alir', 'Arah urutan langkah'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Percabangan dan Perulangan',
          paragraf: [
            'Ada tiga struktur kontrol dasar. Runtunan menjalankan langkah satu per satu dari atas ke bawah. Percabangan (if, if-else, elif) memilih langkah berdasarkan kondisi bernilai benar atau salah. Perulangan (for, while) mengulang langkah selama kondisi terpenuhi atau sebanyak jumlah tertentu.',
            'Pilih for bila banyak pengulangan sudah diketahui, misalnya menjumlahkan 1 sampai n. Pilih while bila pengulangan bergantung pada kondisi, misalnya meminta input sampai pengguna mengetik angka yang valid. Pastikan kondisi while suatu saat bernilai salah agar program tidak berputar selamanya.',
            'Struktur kontrol dapat disarangkan, misalnya percabangan di dalam perulangan untuk menghitung banyak bilangan genap dari 1 sampai n. Perhatikan indentasi pada Python: baris yang menjorok ke dalam adalah bagian dari blok if atau for di atasnya, sehingga salah indentasi dapat mengubah logika program tanpa memunculkan pesan kesalahan.',
          ],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
n = int(input('Masukkan n: '))

# Percabangan
if n % 2 == 0:
    print(n, 'genap')
else:
    print(n, 'ganjil')

# Perulangan: jumlah 1 + 2 + ... + n
total = 0
for i in range(1, n + 1):
    total += i
print('Total =', total)''',
          ),
        ),
        BagianMateri(
          judul: 'Menelusuri Algoritma',
          paragraf: [
            'Menelusuri (tracing) berarti menjalankan algoritma secara manual dan mencatat nilai setiap variabel di setiap langkah. Teknik ini sangat berguna untuk menemukan kesalahan logika, misalnya batas perulangan yang kurang satu (off-by-one).',
            'Buat tabel dengan satu kolom untuk setiap variabel, lalu isi satu baris setiap kali nilai berubah. Untuk soal ujian berbentuk "tentukan keluaran program", tabel penelusuran membuat jawaban lebih teliti dan mudah diperiksa.',
            'Selain tabel, gunakan nilai uji yang sederhana dan nilai batas. Untuk program penjumlahan, coba n = 0, n = 1, dan n = 4. Kasus n = 0 sering terlupa, padahal jawabannya harus total = 0. Setelah program ditulis, perintah print sementara atau debugger di editor dapat dipakai untuk mencocokkan nilai variabel dengan tabel penelusuran manual.',
          ],
          tabel: TabelMateri(
            kolom: ['Iterasi', 'i', 'total'],
            baris: [
              ['awal', '–', '0'],
              ['1', '1', '1'],
              ['2', '2', '3'],
              ['3', '3', '6'],
              ['4', '4', '10'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Apa keluaran program penjumlahan di bagian sebelumnya bila n = 4? Bagaimana jika range(1, n) dipakai?',
            pembahasan:
                'Dari tabel penelusuran, total akhir = 10, jadi keluarannya "4 genap" dan "Total = 10".\n'
                'Dengan range(1, n), i hanya bernilai 1 sampai 3 sehingga total = 6. Ini contoh kesalahan off-by-one.',
          ),
        ),
      ],
      ringkasan: [
        'Algoritma punya input, output, langkah jelas, dapat dikerjakan, dan pasti berhenti.',
        'Flowchart memakai simbol standar; pseudocode fokus pada logika tanpa sintaks.',
        'Tiga struktur kontrol: runtunan, percabangan, dan perulangan.',
        'Tabel penelusuran membantu menemukan kesalahan seperti off-by-one.',
      ],
    ),

    // ---------------- Logika Informatika ----------------
    Materi(
      id: 'm-ti103',
      judul: 'Proposisi dan Tabel Kebenaran',
      mataKuliah: 'Logika Informatika',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 8,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Proposisi',
          paragraf: [
            'Proposisi adalah kalimat deklaratif yang bernilai benar (B) atau salah (S), tetapi tidak keduanya. "Jakarta adalah ibu kota Indonesia" dan "7 adalah bilangan genap" sama-sama proposisi; yang pertama benar dan yang kedua salah.',
            'Kalimat tanya, kalimat perintah, dan kalimat yang memuat variabel bebas bukan proposisi. "Tutup pintunya!" tidak bisa dinilai benar atau salah, begitu pula "x + 3 = 5" selama nilai x belum ditentukan.',
            'Proposisi biasanya dilambangkan dengan huruf kecil seperti p, q, dan r. Proposisi yang tidak bisa dipecah lagi disebut proposisi atomik, sedangkan gabungan beberapa proposisi dengan operator logika disebut proposisi majemuk. Nilai benar atau salah sebuah proposisi disebut nilai kebenaran, dan inilah yang dihitung pada tabel kebenaran di bagian berikutnya.',
          ],
        ),
        BagianMateri(
          judul: 'Operator Logika',
          paragraf: [
            'Lima operator dasar dipakai untuk membentuk proposisi majemuk. Negasi ¬p membalik nilai p. Konjungsi p ∧ q benar hanya jika keduanya benar. Disjungsi p ∨ q salah hanya jika keduanya salah.',
            'Implikasi p → q ("jika p maka q") hanya salah ketika p benar dan q salah. Banyak mahasiswa keliru pada baris p salah: implikasi tetap benar, karena janji "jika hujan, saya membawa payung" tidak dilanggar saat tidak hujan. Biimplikasi p ↔ q benar ketika p dan q bernilai sama.',
            'Urutan pengerjaan operator mirip urutan operasi aritmetika: negasi lebih dulu, lalu konjungsi, disjungsi, implikasi, dan terakhir biimplikasi. Jadi ¬p ∧ q berarti (¬p) ∧ q, bukan ¬(p ∧ q). Bila ragu, tulis tanda kurung secara eksplisit agar maksudnya jelas.',
          ],
          tabel: TabelMateri(
            kolom: ['p', 'q', 'p ∧ q', 'p ∨ q', 'p → q', 'p ↔ q'],
            baris: [
              ['B', 'B', 'B', 'B', 'B', 'B'],
              ['B', 'S', 'S', 'B', 'S', 'S'],
              ['S', 'B', 'S', 'B', 'B', 'S'],
              ['S', 'S', 'S', 'S', 'B', 'B'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Tautologi, Kontradiksi, dan Ekuivalensi',
          paragraf: [
            'Tautologi adalah proposisi majemuk yang selalu benar untuk semua kombinasi nilai, misalnya p ∨ ¬p. Kontradiksi selalu salah, misalnya p ∧ ¬p. Proposisi yang kadang benar dan kadang salah disebut kontingensi.',
            'Dua proposisi ekuivalen (≡) bila nilai kebenarannya sama di setiap baris tabel kebenaran. Cara paling pasti untuk membuktikannya adalah menyusun tabel lengkap. Dengan n proposisi atomik, tabel memiliki 2ⁿ baris.',
            'Ekuivalensi juga dipakai untuk membandingkan konvers, invers, dan kontraposisi dari implikasi p → q. Konvers adalah q → p, invers adalah ¬p → ¬q, dan kontraposisi adalah ¬q → ¬p. Hanya kontraposisi yang ekuivalen dengan implikasi asalnya; menganggap konvers setara dengan implikasi adalah kekeliruan penalaran yang sering terjadi.',
          ],
          contoh: ContohSoal(
            soal: 'Buktikan p → q ≡ ¬p ∨ q dengan tabel kebenaran.',
            pembahasan:
                'Baris (p, q) = (B, B): p → q = B; ¬p ∨ q = S ∨ B = B.\n'
                'Baris (B, S): p → q = S; ¬p ∨ q = S ∨ S = S.\n'
                'Baris (S, B): p → q = B; ¬p ∨ q = B ∨ B = B.\n'
                'Baris (S, S): p → q = B; ¬p ∨ q = B ∨ S = B.\n'
                'Keempat baris sama, jadi keduanya ekuivalen.',
          ),
        ),
        BagianMateri(
          judul: 'Hukum-hukum Logika',
          paragraf: [
            'Untuk proposisi yang panjang, tabel kebenaran menjadi besar. Alternatifnya, sederhanakan dengan hukum logika yang sudah terbukti, mirip menyederhanakan bentuk aljabar. Setiap langkah harus menyebut hukum yang dipakai.',
            'Hukum yang paling sering muncul adalah De Morgan, distributif, dan hukum implikasi. Hukum-hukum ini juga menjadi dasar penyederhanaan rangkaian gerbang logika di mata kuliah Sistem Digital.',
            'Hukum lain yang berguna antara lain identitas (p ∧ B ≡ p dan p ∨ S ≡ p), dominasi (p ∨ B ≡ B dan p ∧ S ≡ S), idempoten (p ∨ p ≡ p), dan absorpsi (p ∨ (p ∧ q) ≡ p). Saat menyederhanakan, hilangkan implikasi lebih dulu, lalu dorong negasi ke dalam dengan De Morgan sampai hanya menempel pada proposisi atomik.',
          ],
          rumus: [
            'De Morgan: ¬(p ∧ q) ≡ ¬p ∨ ¬q dan ¬(p ∨ q) ≡ ¬p ∧ ¬q',
            'Distributif: p ∧ (q ∨ r) ≡ (p ∧ q) ∨ (p ∧ r)',
            'Implikasi: p → q ≡ ¬p ∨ q',
            'Negasi ganda: ¬(¬p) ≡ p',
          ],
          contoh: ContohSoal(
            soal: 'Sederhanakan ¬(p ∧ ¬q).',
            pembahasan:
                '¬(p ∧ ¬q) ≡ ¬p ∨ ¬(¬q)   (De Morgan)\n'
                '≡ ¬p ∨ q   (negasi ganda)\n'
                '≡ p → q   (hukum implikasi)',
          ),
        ),
      ],
      ringkasan: [
        'Proposisi bernilai benar atau salah; kalimat tanya dan perintah bukan proposisi.',
        'Implikasi p → q hanya salah ketika p benar dan q salah.',
        'Ekuivalensi dibuktikan dengan tabel kebenaran berisi 2ⁿ baris.',
        'Hukum De Morgan dan hukum implikasi menyederhanakan proposisi tanpa tabel.',
      ],
    ),

    // ---------------- Pemrograman Berorientasi Objek ----------------
    Materi(
      id: 'm-ti204',
      judul: 'Class, Object, dan Pewarisan',
      mataKuliah: 'Pemrograman Berorientasi Objek',
      prodi: KurikulumData.ti,
      format: 'PPT',
      halaman: 18,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Class dan Object',
          paragraf: [
            'Class adalah cetak biru yang mendefinisikan data (atribut) dan perilaku (method) sebuah konsep. Object adalah wujud nyata dari class yang dibuat dengan kata kunci new. Satu class Mahasiswa dapat menghasilkan banyak object, masing-masing dengan nama dan NIM sendiri.',
            'Konstruktor adalah method khusus yang dijalankan saat object dibuat, biasanya untuk mengisi nilai awal atribut. Kata kunci this merujuk pada object yang sedang aktif, berguna untuk membedakan atribut dari parameter yang namanya sama.',
            'Setiap object memiliki salinan atributnya sendiri, sehingga mengubah nama satu object tidak memengaruhi object lain. Sebaliknya, atribut bertanda static dimiliki class dan dipakai bersama oleh semua object, misalnya penghitung jumlah mahasiswa yang sudah dibuat. Konvensi Java: nama class diawali huruf besar (Mahasiswa), sedangkan atribut dan method diawali huruf kecil (nama, perkenalan).',
          ],
          kode: KodeMateri(
            bahasa: 'Java',
            isi: r'''
public class Mahasiswa {
    String nama;
    String nim;

    public Mahasiswa(String nama, String nim) {
        this.nama = nama;
        this.nim = nim;
    }

    public void perkenalan() {
        System.out.println("Halo, saya " + nama);
    }
}

Mahasiswa m = new Mahasiswa("Nadia", "261200017");
m.perkenalan();''',
          ),
        ),
        BagianMateri(
          judul: 'Enkapsulasi',
          paragraf: [
            'Enkapsulasi menyembunyikan detail data di dalam class dan hanya membuka akses melalui method yang terkontrol. Atribut diberi modifier private, lalu disediakan getter untuk membaca dan setter untuk mengubah nilai.',
            'Keuntungannya, aturan validasi cukup ditulis di satu tempat. Misalnya IPK tidak boleh di luar 0–4; setter dapat menolak nilai yang salah sehingga object tidak pernah berada dalam keadaan tidak valid. Class lain juga tidak bergantung pada cara data disimpan, sehingga implementasi dapat diubah tanpa merusak kode pemakainya.',
            'Java menyediakan empat tingkat akses. Public dapat diakses dari mana saja, protected dari package yang sama dan subclass, default (tanpa modifier) dari package yang sama, dan private hanya dari dalam class itu sendiri. Aturan praktisnya: mulai dari akses paling tertutup, lalu buka seperlunya.',
          ],
          kode: KodeMateri(
            bahasa: 'Java',
            isi: r'''
public class Transkrip {
    private double ipk;

    public double getIpk() { return ipk; }

    public void setIpk(double ipk) {
        if (ipk < 0 || ipk > 4) {
            throw new IllegalArgumentException("IPK harus 0-4");
        }
        this.ipk = ipk;
    }
}''',
          ),
        ),
        BagianMateri(
          judul: 'Pewarisan (Inheritance)',
          paragraf: [
            'Pewarisan memungkinkan class anak (subclass) mewarisi atribut dan method class induk (superclass) dengan kata kunci extends. Hubungannya harus bermakna "adalah": Mentor adalah Mahasiswa, sehingga Mentor cukup menambahkan hal yang khusus, misalnya daftar mata kuliah yang dibimbing.',
            'Konstruktor subclass memanggil konstruktor induk dengan super(...) pada baris pertama. Subclass juga dapat menimpa (override) method induk untuk memberi perilaku berbeda; anotasi @Override membantu compiler memeriksa bahwa nama dan parameternya benar-benar sama.',
            'Java hanya mengizinkan satu superclass langsung untuk setiap class (single inheritance); untuk berbagi perilaku dari beberapa sumber, gunakan interface. Hindari pewarisan yang terlalu dalam karena perubahan pada induk dapat merusak banyak subclass. Bila hubungannya lebih tepat disebut "memiliki", misalnya Sirkel memiliki Mentor, gunakan komposisi berupa atribut, bukan pewarisan.',
          ],
          kode: KodeMateri(
            bahasa: 'Java',
            isi: r'''
public class Mentor extends Mahasiswa {
    String mataKuliah;

    public Mentor(String nama, String nim, String mataKuliah) {
        super(nama, nim);
        this.mataKuliah = mataKuliah;
    }

    @Override
    public void perkenalan() {
        System.out.println("Halo, saya mentor " + mataKuliah);
    }
}''',
          ),
        ),
        BagianMateri(
          judul: 'Polimorfisme',
          paragraf: [
            'Polimorfisme berarti satu panggilan method dapat menghasilkan perilaku berbeda bergantung pada jenis object sebenarnya. Variabel bertipe Mahasiswa boleh menyimpan object Mentor; saat perkenalan() dipanggil, Java menjalankan versi milik Mentor. Penentuan ini terjadi saat program berjalan (dynamic binding).',
            'Polimorfisme membuat kode lebih umum: sebuah daftar List<Mahasiswa> bisa berisi peserta dan mentor sekaligus, lalu diproses dengan satu perulangan. Jangan tertukar dengan overloading, yaitu beberapa method bernama sama dengan parameter berbeda dalam satu class.',
            'Polimorfisme sering dipadukan dengan abstract class atau interface. Misalnya interface Pembayaran mendeklarasikan method bayar(), lalu class Tunai dan Qris mengimplementasikannya dengan cara masing-masing. Kode kasir cukup memanggil bayar() tanpa perlu tahu jenis pembayarannya, sehingga menambah metode pembayaran baru tidak mengubah kode yang sudah ada.',
          ],
          tabel: TabelMateri(
            kolom: ['Aspek', 'Overloading', 'Overriding'],
            baris: [
              ['Letak', 'Satu class', 'Superclass dan subclass'],
              ['Parameter', 'Harus berbeda', 'Harus sama'],
              ['Ditentukan saat', 'Kompilasi', 'Program berjalan'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Class adalah cetak biru; object adalah wujudnya yang dibuat dengan new.',
        'Enkapsulasi: atribut private dengan getter/setter yang memvalidasi nilai.',
        'Pewarisan memakai extends dan super(...) untuk hubungan "adalah".',
        'Polimorfisme menjalankan method sesuai jenis object sebenarnya saat runtime.',
      ],
    ),

    // ---------------- Sistem Operasi ----------------
    Materi(
      id: 'm-ti306',
      judul: 'Penjadwalan CPU: FCFS, SJF, dan Round Robin',
      mataKuliah: 'Sistem Operasi',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Istilah dalam Penjadwalan',
          paragraf: [
            'CPU hanya bisa menjalankan satu proses pada satu waktu untuk setiap inti. Proses yang siap dijalankan menunggu di ready queue, dan penjadwal (scheduler) memilih proses berikutnya. Algoritma penjadwalan dinilai dari rata-rata waktu tunggu, waktu penyelesaian, dan keadilannya.',
            'Arrival time (AT) adalah saat proses tiba, burst time (BT) adalah lama proses memakai CPU, dan completion time (CT) adalah saat proses selesai. Turnaround time (TAT) adalah total waktu proses berada di sistem, sedangkan waiting time (WT) adalah waktu yang dihabiskan untuk menunggu di antrean.',
            'Ketiga algoritma pada materi ini memakai data yang sama agar hasilnya mudah dibandingkan: P1 (AT 0, BT 5), P2 (AT 1, BT 3), P3 (AT 2, BT 8), dan P4 (AT 3, BT 6).',
          ],
          rumus: ['TAT = CT − AT', 'WT = TAT − BT'],
        ),
        BagianMateri(
          judul: 'First Come First Served (FCFS)',
          paragraf: [
            'FCFS menjalankan proses sesuai urutan kedatangan, seperti antrean kasir. Algoritma ini non-preemptive: proses yang sedang berjalan tidak bisa disela sampai selesai. Implementasinya paling sederhana, tetapi proses pendek yang datang setelah proses panjang harus menunggu lama (convoy effect).',
            'Diagram Gantt FCFS untuk data contoh: P1 0–5, P2 5–8, P3 8–16, P4 16–22. Hasil perhitungannya ada pada tabel berikut. Rata-rata TAT = 45/4 = 11,25 dan rata-rata WT = 23/4 = 5,75.',
            'FCFS tetap dipakai pada sistem batch dan sebagai aturan pemecah seri pada algoritma lain, misalnya ketika dua proses memiliki burst time sama pada SJF. Kelemahannya terlihat pada data contoh: P4 menunggu 13 satuan waktu karena harus menunggu P3 yang panjang. Bila proses pendek datang lebih dulu, rata-rata waktu tunggu FCFS ikut turun.',
          ],
          tabel: TabelMateri(
            kolom: ['Proses', 'CT', 'TAT', 'WT'],
            baris: [
              ['P1', '5', '5', '0'],
              ['P2', '8', '7', '4'],
              ['P3', '16', '14', '6'],
              ['P4', '22', '19', '13'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Shortest Job First (SJF)',
          paragraf: [
            'SJF memilih proses dengan burst time terkecil di antara proses yang sudah tiba. Versi non-preemptive tidak menyela proses yang sedang berjalan. SJF terbukti memberi rata-rata waktu tunggu minimum, tetapi burst time harus diperkirakan dan proses panjang berisiko terus tertunda (starvation).',
            'Pada data contoh, saat t = 0 hanya P1 yang ada sehingga P1 berjalan 0–5. Pada t = 5, P2, P3, dan P4 sudah tiba; yang terpendek P2 (5–8), lalu P4 (8–14), terakhir P3 (14–22).',
            'Versi preemptive dari SJF disebut Shortest Remaining Time First (SRTF): bila proses baru tiba dengan sisa waktu lebih pendek daripada proses yang sedang berjalan, proses itu disela. SRTF dapat menghasilkan waktu tunggu lebih kecil lagi, tetapi lebih sering berganti proses. Starvation dapat diatasi dengan aging, yaitu menaikkan prioritas proses yang sudah lama menunggu.',
          ],
          contoh: ContohSoal(
            soal: 'Hitung rata-rata WT dengan SJF non-preemptive untuk data contoh.',
            pembahasan:
                'CT: P1 = 5, P2 = 8, P4 = 14, P3 = 22.\n'
                'TAT: P1 = 5, P2 = 7, P3 = 20, P4 = 11 (rata-rata 10,75).\n'
                'WT: P1 = 0, P2 = 4, P3 = 12, P4 = 5.\n'
                'Rata-rata WT = 21/4 = 5,25, lebih kecil daripada FCFS (5,75).',
          ),
        ),
        BagianMateri(
          judul: 'Round Robin (RR)',
          paragraf: [
            'Round Robin memberi setiap proses jatah waktu tetap (quantum). Bila jatah habis sebelum proses selesai, proses disela dan dipindah ke belakang antrean. Proses yang baru tiba selama jatah berjalan masuk antrean lebih dulu daripada proses yang disela. RR adil dan responsif sehingga cocok untuk sistem interaktif.',
            'Dengan quantum 4, Gantt-nya: P1 0–4, P2 4–7, P3 7–11, P4 11–15, P1 15–16, P3 16–20, P4 20–22. Rata-rata WT menjadi 37/4 = 9,25, lebih besar daripada FCFS dan SJF, tetapi tidak ada proses yang menunggu terlalu lama sebelum mendapat giliran pertama.',
            'Pemilihan quantum penting: terlalu besar membuat RR mirip FCFS, terlalu kecil membuat CPU banyak terbuang untuk context switch. Dalam praktik, quantum biasanya bernilai 10–100 milidetik.',
          ],
          tabel: TabelMateri(
            kolom: ['Proses', 'CT', 'TAT', 'WT'],
            baris: [
              ['P1', '16', '16', '11'],
              ['P2', '7', '6', '3'],
              ['P3', '20', '18', '10'],
              ['P4', '22', '19', '13'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'TAT = CT − AT dan WT = TAT − BT berlaku untuk semua algoritma.',
        'FCFS sederhana tetapi rawan convoy effect.',
        'SJF memberi rata-rata waktu tunggu minimum, namun berisiko starvation.',
        'Round Robin adil dan responsif; kinerjanya bergantung pada besar quantum.',
      ],
    ),

    // ---------------- Pemrograman Web ----------------
    Materi(
      id: 'm-ti305',
      judul: 'HTML Semantik dan Tata Letak Flexbox',
      mataKuliah: 'Pemrograman Web',
      prodi: KurikulumData.ti,
      format: 'PPT',
      halaman: 16,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Struktur Dokumen HTML',
          paragraf: [
            'HTML mendeskripsikan struktur dan makna isi halaman, bukan tampilannya. Setiap dokumen diawali deklarasi <!DOCTYPE html>, lalu elemen <html> yang berisi <head> dan <body>. Bagian head memuat informasi untuk browser seperti judul tab, pengodean karakter, dan pengaturan viewport; bagian body memuat konten yang terlihat.',
            'Tag meta viewport wajib ada agar halaman tampil benar di ponsel. Tanpa tag itu, browser ponsel menampilkan halaman seolah-olah selebar layar desktop lalu memperkecilnya.',
            'Elemen ditulis dengan tag pembuka dan penutup, misalnya <p>…</p>, dan dapat memiliki atribut seperti href pada <a> atau src dan alt pada <img>. Atribut alt wajib diisi untuk gambar yang bermakna karena dibacakan oleh pembaca layar. Atribut lang="id" pada elemen html membantu browser dan pembaca layar memakai pelafalan bahasa Indonesia.',
          ],
          kode: KodeMateri(
            bahasa: 'HTML',
            isi: r'''
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Sirkel Belajar</title>
  <link rel="stylesheet" href="gaya.css">
</head>
<body>
  <h1>Halo, Sirkel!</h1>
</body>
</html>''',
          ),
        ),
        BagianMateri(
          judul: 'Elemen Semantik',
          paragraf: [
            'Elemen semantik menyatakan peran sebuah bagian halaman: <header> untuk kepala halaman, <nav> untuk menu navigasi, <main> untuk isi utama, <article> untuk konten yang berdiri sendiri, <section> untuk pengelompokan bertema, dan <footer> untuk kaki halaman.',
            'Dibandingkan menumpuk <div> tanpa makna, elemen semantik membantu pembaca layar memahami struktur halaman, membantu mesin pencari mengenali konten utama, dan membuat kode lebih mudah dirawat. Gunakan juga urutan judul yang runtut: satu <h1> per halaman, lalu <h2> dan <h3> tanpa melompat.',
            'Gunakan <div> dan <span> hanya bila tidak ada elemen semantik yang cocok, misalnya sebagai pembungkus untuk keperluan tata letak. Pastikan juga tombol aksi memakai <button>, bukan <div> yang diberi aksi klik, agar bisa dioperasikan dengan papan ketik dan dikenali pembaca layar.',
          ],
          kode: KodeMateri(
            bahasa: 'HTML',
            isi: r'''
<header>
  <nav>
    <a href="/">Beranda</a>
    <a href="/jelajah">Jelajah</a>
  </nav>
</header>
<main>
  <article>
    <h2>Limit Fungsi</h2>
    <p>Rangkuman materi Kalkulus I.</p>
  </article>
</main>
<footer>© 2026 Sirkel</footer>''',
          ),
        ),
        BagianMateri(
          judul: 'CSS dan Box Model',
          paragraf: [
            'CSS mengatur tampilan elemen melalui selector dan deklarasi properti. Selector dapat memilih elemen berdasarkan nama tag, kelas (.kartu), atau id (#utama). Bila beberapa aturan bertabrakan, yang lebih spesifik atau yang ditulis belakangan yang berlaku.',
            'Setiap elemen digambar sebagai kotak berlapis: content (isi), padding (jarak di dalam bingkai), border (bingkai), dan margin (jarak ke elemen lain). Secara bawaan, width hanya menghitung content. Dengan box-sizing: border-box, width sudah termasuk padding dan border sehingga ukuran lebih mudah diperkirakan.',
            'Margin vertikal dua elemen blok yang bersebelahan dapat bergabung (margin collapse): margin 20px dan 12px menghasilkan jarak 20px, bukan 32px. Untuk melihat box model secara langsung, buka Developer Tools di browser lalu periksa elemen; panel layout menampilkan ukuran content, padding, border, dan margin dalam warna berbeda.',
          ],
          kode: KodeMateri(
            bahasa: 'CSS',
            isi: r'''
*, *::before, *::after {
  box-sizing: border-box;
}

.kartu {
  width: 300px;      /* sudah termasuk padding & border */
  padding: 16px;
  border: 1px solid #ccc;
  margin-bottom: 12px;
  border-radius: 16px;
}''',
          ),
        ),
        BagianMateri(
          judul: 'Tata Letak dengan Flexbox',
          paragraf: [
            'Flexbox menyusun anak-anak elemen dalam satu arah, baris atau kolom. Aktifkan dengan display: flex pada elemen induk. justify-content mengatur sebaran di sumbu utama, align-items mengatur perataan di sumbu silang, dan gap memberi jarak seragam antaranak.',
            'Dengan flex-wrap: wrap, anak yang tidak muat akan turun ke baris berikutnya, sehingga tata letak menyesuaikan lebar layar tanpa banyak media query. Properti flex: 1 pada anak membuatnya mengisi sisa ruang, mirip Expanded di Flutter.',
            'Sumbu utama Flexbox dapat diubah dengan flex-direction: row (bawaan) atau column. Saat arahnya column, justify-content mengatur posisi vertikal dan align-items mengatur posisi horizontal. Untuk tata letak dua dimensi yang mengatur baris dan kolom sekaligus, seperti galeri kartu dengan kolom sejajar, CSS Grid biasanya lebih tepat.',
          ],
          kode: KodeMateri(
            bahasa: 'CSS',
            isi: r'''
nav {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
}

.daftar-kartu {
  display: flex;
  flex-wrap: wrap;
  gap: 12px;
}

.daftar-kartu > .kartu {
  flex: 1 1 260px;   /* tumbuh, menyusut, lebar dasar 260px */
}''',
          ),
        ),
      ],
      ringkasan: [
        'HTML menyatakan struktur; meta viewport wajib untuk tampilan ponsel.',
        'Elemen semantik membantu aksesibilitas, mesin pencari, dan perawatan kode.',
        'Box model: content, padding, border, margin; gunakan border-box.',
        'Flexbox dengan justify-content, align-items, gap, dan flex-wrap untuk layout fleksibel.',
      ],
    ),

    // ---------------- Jaringan Komputer ----------------
    Materi(
      id: 'm-ti402',
      judul: 'Subnetting IPv4',
      mataKuliah: 'Jaringan Komputer',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Alamat IPv4 dan Subnet Mask',
          paragraf: [
            'Alamat IPv4 terdiri atas 32 bit yang ditulis sebagai empat oktet desimal, misalnya 192.168.10.75. Setiap alamat terbagi menjadi bagian network, yang menunjukkan jaringan, dan bagian host, yang menunjukkan perangkat di dalam jaringan itu.',
            'Subnet mask menandai batas kedua bagian tersebut: bit 1 untuk network dan bit 0 untuk host. Mask 255.255.255.0 berarti 24 bit pertama adalah network, sehingga sering ditulis dengan notasi CIDR /24.',
            'Subnetting adalah meminjam sebagian bit host untuk membuat beberapa jaringan yang lebih kecil. Tujuannya menghemat alamat, membatasi lalu lintas broadcast, dan memisahkan bagian organisasi, misalnya jaringan lab dan jaringan administrasi. Rentang alamat privat seperti 10.0.0.0/8, 172.16.0.0/12, dan 192.168.0.0/16 dipakai di jaringan lokal dan tidak diteruskan langsung ke internet.',
          ],
        ),
        BagianMateri(
          judul: 'Menghitung Subnet dan Host',
          paragraf: [
            'Bila n bit host dipinjam, jumlah subnet yang terbentuk adalah 2ⁿ. Bila tersisa h bit host, setiap subnet memiliki 2ʰ alamat, tetapi dua di antaranya tidak bisa dipakai perangkat: alamat network (semua bit host 0) dan alamat broadcast (semua bit host 1).',
            'Tabel di bawah perlu dihafal karena hampir semua soal subnetting kelas C memakainya.',
            'Pada blok /24 yang dipecah menjadi /26, ada 2 bit host yang dipinjam sehingga terbentuk 2² = 4 subnet. Bit host yang tersisa 6, jadi setiap subnet memiliki 2⁶ − 2 = 62 host. Untuk memilih prefix, tentukan kebutuhan host terbanyak, lalu cari h terkecil yang memenuhi 2ʰ − 2 ≥ kebutuhan. Kebutuhan 25 host memerlukan h = 5 (30 host), yaitu prefix /27.',
          ],
          rumus: ['Jumlah subnet = 2ⁿ', 'Host per subnet = 2ʰ − 2'],
          tabel: TabelMateri(
            kolom: ['Prefix', 'Mask oktet terakhir', 'Blok', 'Host'],
            baris: [
              ['/25', '128', '128', '126'],
              ['/26', '192', '64', '62'],
              ['/27', '224', '32', '30'],
              ['/28', '240', '16', '14'],
              ['/29', '248', '8', '6'],
              ['/30', '252', '4', '2'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Network, Broadcast, dan Rentang Host',
          paragraf: [
            'Cara cepat tanpa mengubah ke biner adalah memakai ukuran blok: blok = 256 − nilai mask pada oktet yang tidak penuh. Alamat network adalah kelipatan blok terdekat yang tidak melebihi alamat, dan broadcast adalah satu sebelum kelipatan berikutnya.',
            'Rentang host yang bisa dipakai dimulai satu setelah alamat network dan berakhir satu sebelum broadcast. Gateway biasanya diberi alamat host pertama.',
            'Cara ini juga berlaku untuk prefix di oktet lain. Pada /20, oktet ketiga bermask 240 sehingga bloknya 16 pada oktet ketiga: alamat 10.5.37.9/20 berada di network 10.5.32.0 dengan broadcast 10.5.47.255. Periksa jawaban dengan memastikan alamat network habis dibagi ukuran blok dan alamat yang ditanyakan berada di antara network dan broadcast.',
          ],
          contoh: ContohSoal(
            soal: 'Tentukan network, broadcast, dan rentang host untuk 192.168.10.75/27.',
            pembahasan:
                'Mask /27 = 255.255.255.224, blok = 256 − 224 = 32.\n'
                'Kelipatan 32: 0, 32, 64, 96. Angka 75 berada di antara 64 dan 96.\n'
                'Network = 192.168.10.64, broadcast = 192.168.10.95.\n'
                'Host: 192.168.10.65 sampai 192.168.10.94 (30 host).',
          ),
        ),
        BagianMateri(
          judul: 'VLSM',
          paragraf: [
            'Variable Length Subnet Mask (VLSM) memberi ukuran subnet berbeda sesuai kebutuhan setiap jaringan, sehingga alamat tidak terbuang. Urutkan kebutuhan dari yang terbesar, pilih prefix terkecil yang cukup, lalu alokasikan berurutan mulai dari alamat paling awal.',
            'Misalkan blok 192.168.1.0/24 dibagi untuk LAN A (100 host), LAN B (50 host), LAN C (20 host), dan satu link antar-router (2 host). Hasil alokasinya ada pada tabel. Sisa alamat 192.168.1.228 ke atas masih bisa dipakai untuk kebutuhan berikutnya.',
            'Alokasi dari kebutuhan terbesar mencegah tumpang tindih dan memastikan setiap subnet dimulai pada kelipatan bloknya. Bila urutannya dibalik, subnet kecil dapat menempati posisi yang membuat subnet besar tidak lagi muat pada batas yang benar. Selalu periksa bahwa broadcast satu subnet tepat satu alamat sebelum network subnet berikutnya.',
          ],
          tabel: TabelMateri(
            kolom: ['Jaringan', 'Prefix', 'Network', 'Broadcast'],
            baris: [
              ['LAN A (100)', '/25', '192.168.1.0', '192.168.1.127'],
              ['LAN B (50)', '/26', '192.168.1.128', '192.168.1.191'],
              ['LAN C (20)', '/27', '192.168.1.192', '192.168.1.223'],
              ['Link (2)', '/30', '192.168.1.224', '192.168.1.227'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'IPv4 32 bit terbagi menjadi bagian network dan host menurut subnet mask.',
        'Host per subnet = 2ʰ − 2 karena alamat network dan broadcast tidak dipakai.',
        'Blok = 256 − mask; network adalah kelipatan blok, broadcast satu sebelum kelipatan berikutnya.',
        'VLSM mengalokasikan subnet dari kebutuhan terbesar agar alamat tidak terbuang.',
      ],
    ),

    // ---------------- Rekayasa Perangkat Lunak ----------------
    Materi(
      id: 'm-ti404',
      judul: 'Kebutuhan Perangkat Lunak dan Use Case Diagram',
      mataKuliah: 'Rekayasa Perangkat Lunak',
      prodi: KurikulumData.ti,
      format: 'PDF',
      halaman: 9,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Rekayasa Kebutuhan',
          paragraf: [
            'Rekayasa kebutuhan adalah proses menemukan, menganalisis, menuliskan, dan memeriksa apa yang harus dilakukan sebuah sistem. Kesalahan pada tahap ini paling mahal diperbaiki, karena kebutuhan yang keliru baru ketahuan setelah sistem dibangun.',
            'Prosesnya terdiri atas elisitasi (menggali kebutuhan lewat wawancara, observasi, atau kuesioner), analisis (mengelompokkan dan menyelesaikan kebutuhan yang bertentangan), spesifikasi (menuliskannya dalam dokumen seperti SKPL), dan validasi (memastikan bersama pengguna bahwa kebutuhan itu benar dan lengkap).',
            'Kebutuhan yang baik bersifat jelas, dapat diuji, dan tidak ambigu. "Aplikasi harus cepat" sulit diuji; "halaman Jelajah tampil dalam 2 detik pada koneksi 4G" dapat diuji. Kebutuhan juga sebaiknya diberi prioritas, misalnya dengan metode MoSCoW (Must, Should, Could, Won’t), agar fitur terpenting dikerjakan lebih dulu.',
          ],
        ),
        BagianMateri(
          judul: 'Kebutuhan Fungsional dan Nonfungsional',
          paragraf: [
            'Kebutuhan fungsional menyatakan layanan atau fungsi yang disediakan sistem, biasanya diawali "Sistem dapat ...". Kebutuhan nonfungsional menyatakan batasan atau kualitas layanan tersebut, seperti kinerja, keamanan, kemudahan penggunaan, dan kompatibilitas perangkat.',
            'Keduanya sama penting. Aplikasi yang semua fiturnya lengkap tetapi lambat atau membingungkan tetap gagal memenuhi kebutuhan pengguna.',
            'Kebutuhan nonfungsional sebaiknya dinyatakan dengan ukuran yang dapat diperiksa, misalnya waktu respons, jumlah pengguna bersamaan, atau versi Android minimum. Kebutuhan fungsional ditulis dari sudut pandang hasil, bukan cara teknis: "Peserta dapat melihat jadwal sesi" lebih baik daripada "Sistem membaca tabel jadwal". Beri setiap kebutuhan kode unik, misalnya KF-01 dan KNF-01, agar mudah dilacak sampai ke rancangan dan pengujian.',
          ],
          tabel: TabelMateri(
            kolom: ['Jenis', 'Contoh pada aplikasi Sirkel'],
            baris: [
              [
                'Fungsional',
                'Peserta dapat bergabung ke sirkel yang belum penuh',
              ],
              [
                'Fungsional',
                'Mentor dapat membuat sirkel untuk mata kuliah terverifikasi',
              ],
              [
                'Nonfungsional',
                'Kata sandi minimal 8 karakter dan disimpan terenkripsi',
              ],
              [
                'Nonfungsional',
                'Tampilan rapi pada layar 360 sampai 1280 piksel',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Elemen Use Case Diagram',
          paragraf: [
            'Use case diagram (UML) menggambarkan fungsi sistem dari sudut pandang pengguna. Aktor, digambar sebagai orang lidi, adalah peran yang berinteraksi dengan sistem, bisa manusia maupun sistem lain. Use case, digambar sebagai elips, adalah fungsi yang memberi hasil bernilai bagi aktor. Batas sistem digambar sebagai persegi panjang yang membungkus semua use case.',
            'Relasi include menyatakan use case yang selalu dijalankan sebagai bagian dari use case lain, misalnya "Gabung sirkel" include "Cek bentrok jadwal". Relasi extend menyatakan perilaku tambahan yang hanya terjadi pada kondisi tertentu, misalnya "Tampilkan peringatan bentrok" extend "Gabung sirkel". Generalisasi dipakai bila satu aktor mewarisi peran aktor lain, misalnya Mentor adalah Peserta. Arah panah include menuju use case yang disertakan, sedangkan panah extend menuju use case dasar yang diperluas.',
          ],
        ),
        BagianMateri(
          judul: 'Skenario Use Case',
          paragraf: [
            'Diagram saja tidak cukup menjelaskan bagaimana fungsi berjalan. Setiap use case dilengkapi skenario yang memuat aktor, prasyarat, alur utama langkah demi langkah, alur alternatif, dan kondisi akhir.',
            'Tuliskan alur dalam bentuk interaksi bergantian antara aktor dan sistem. Alur alternatif mencatat percabangan, misalnya ketika sirkel penuh, sehingga penguji tahu kasus apa saja yang perlu diuji.',
            'Skenario yang baik ditulis dengan kalimat aktif dan singkat, satu aksi per langkah, tanpa menyebut detail tampilan seperti warna tombol. Skenario ini kemudian menjadi dasar kasus uji: alur utama menjadi kasus uji positif, sedangkan setiap alur alternatif menjadi kasus uji negatif yang memastikan sistem menangani kondisi tidak normal dengan benar.',
          ],
          tabel: TabelMateri(
            kolom: ['Elemen', 'Isi untuk use case "Gabung sirkel"'],
            baris: [
              ['Aktor', 'Peserta'],
              ['Prasyarat', 'Peserta sudah masuk dan membuka Detail Sirkel'],
              [
                'Alur utama',
                '1. Peserta menekan Gabung. 2. Sistem memeriksa kuota dan jadwal. 3. Sistem menambah peserta dan menampilkan konfirmasi.',
              ],
              [
                'Alur alternatif',
                '2a. Sirkel penuh atau jadwal bentrok: sistem menampilkan pesan dan membatalkan.',
              ],
              ['Kondisi akhir', 'Sirkel muncul di jadwal peserta'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Rekayasa kebutuhan: elisitasi, analisis, spesifikasi, dan validasi.',
        'Kebutuhan harus jelas dan dapat diuji.',
        'Fungsional menyatakan layanan; nonfungsional menyatakan kualitas dan batasan.',
        'Include selalu dijalankan; extend hanya pada kondisi tertentu.',
        'Skenario use case memuat aktor, prasyarat, alur utama, alur alternatif, dan kondisi akhir.',
      ],
    ),
  ];
}
