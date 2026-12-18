import '../../core/constants/app_assets.dart';
import '../models/bagian_materi.dart';
import '../models/mata_kuliah.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah umum (lintas prodi) yang punya sirkel (6-E4;
/// Kerja Praktik dan Skripsi sejak 7-E2).
/// Contoh ungkapan bahasa Inggris sengaja ditulis dalam bahasa Inggris karena
/// itulah yang dipelajari; penjelasannya tetap berbahasa Indonesia.
class MateriUmum {
  MateriUmum._();

  static const daftar = <Materi>[
    // ---------------- B. Inggris Akademik ----------------
    Materi(
      id: 'm-um102',
      judul: 'Menyusun Presentasi Akademik dalam Bahasa Inggris',
      mataKuliah: 'B. Inggris Akademik',
      prodi: MataKuliah.prodiUmum,
      format: 'PPT',
      halaman: 14,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Struktur Presentasi',
          paragraf: [
            'Presentasi akademik yang baik mengikuti pola sederhana: sampaikan apa yang akan dibahas, bahas, lalu simpulkan apa yang sudah dibahas. Pengulangan ini bukan pemborosan; pendengar tidak bisa membaca ulang seperti pembaca tulisan, sehingga mereka perlu peta yang jelas.',
            'Pembukaan berisi salam, perkenalan diri, topik, tujuan, dan garis besar. Isi biasanya dibagi menjadi dua sampai empat poin utama, masing-masing dengan bukti atau contoh. Penutup merangkum poin utama, menyampaikan pesan akhir, dan membuka sesi tanya jawab.',
            'Untuk presentasi lima menit, alokasi yang wajar adalah sekitar satu menit pembukaan, tiga menit isi, dan satu menit penutup. Berlatihlah dengan pengatur waktu agar tidak terburu-buru di akhir. Siapkan juga satu kalimat inti yang ingin diingat pendengar setelah presentasi selesai.',
          ],
        ),
        BagianMateri(
          judul: 'Ungkapan Pembuka',
          paragraf: [
            'Kalimat pembuka menentukan kesan pertama. Gunakan ungkapan baku yang singkat dan mudah diucapkan, lalu sesuaikan isinya dengan topikmu. Hafalkan dua atau tiga kalimat pertama agar tidak gugup di awal.',
            'Hindari membuka dengan permintaan maaf seperti "Sorry, my English is not good". Kalimat itu membuat pendengar fokus pada kekurangan, bukan pada isi presentasi.',
            'Setelah garis besar, sampaikan perkiraan lama presentasi dan kapan pendengar boleh bertanya, misalnya "My presentation will take about five minutes, and there will be time for questions at the end." Kalimat ini membuat pendengar merasa dihargai dan membantu kamu mengatur waktu. Ucapkan dengan pelan dan jelas sambil menatap pendengar, bukan layar.',
          ],
          tabel: TabelMateri(
            kolom: ['Tujuan', 'Contoh ungkapan'],
            baris: [
              ['Menyapa', 'Good morning, everyone. Thank you for coming.'],
              [
                'Memperkenalkan diri',
                "My name is Nadia, and I'm a first-year Information Systems student.",
              ],
              [
                'Menyebut topik',
                "Today, I'd like to talk about peer tutoring on campus.",
              ],
              [
                'Menyebut garis besar',
                "First, I'll explain the problem. Then, I'll show our data. Finally, I'll suggest a solution.",
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Penanda Transisi dan Menjelaskan Grafik',
          paragraf: [
            'Signposting adalah ungkapan penanda yang memberi tahu pendengar posisi mereka dalam presentasi, misalnya "Let\u2019s move on to the second point", "This brings me to", dan "To give you an example". Penanda ini membuat perpindahan antarbagian terasa mulus.',
            'Saat menjelaskan grafik, sebutkan dulu apa yang ditampilkan ("This chart shows the number of students who joined study circles"), lalu jelaskan tren utamanya, baru detail yang penting. Gunakan kata kerja tren yang tepat dan kata keterangan yang menunjukkan besar perubahan.',
            'Hindari membacakan angka satu per satu dari grafik. Pilih dua atau tiga angka terpenting, lalu sampaikan maknanya, misalnya "This means that more students join study circles before the exams." Kata keterangan seperti sharply, steadily, dan slightly menunjukkan seberapa besar perubahan terjadi.',
          ],
          tabel: TabelMateri(
            kolom: ['Tren', 'Kata kerja', 'Contoh kalimat'],
            baris: [
              [
                'Naik',
                'increase, rise, grow',
                'The number rose sharply in March.',
              ],
              [
                'Turun',
                'decrease, fall, drop',
                'Attendance fell slightly after the exams.',
              ],
              [
                'Tetap',
                'remain stable, level off',
                'Participation remained stable in May.',
              ],
              [
                'Puncak',
                'peak, reach a high',
                'Sign-ups peaked at 120 in April.',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Penutup dan Sesi Tanya Jawab',
          paragraf: [
            'Penutup memberi tanda jelas bahwa presentasi akan berakhir, misalnya "To sum up" atau "In conclusion", lalu mengulang dua atau tiga poin utama. Akhiri dengan ucapan terima kasih dan ajakan bertanya: "Thank you for listening. I\u2019m happy to take any questions."',
            'Saat menerima pertanyaan, dengarkan sampai selesai, ucapkan terima kasih, dan jawab dengan singkat. Bila pertanyaannya kurang jelas, minta diulang dengan sopan: "Could you repeat the question, please?" Bila tidak tahu jawabannya, akui dengan jujur dan tawarkan untuk mencari tahu, misalnya "That\u2019s a good question. I\u2019m not sure, but I\u2019ll check and get back to you."',
            'Latihan adalah kunci. Rekam presentasimu, dengarkan kembali pelafalan kata-kata penting, dan perhatikan kebiasaan seperti "umm" yang terlalu sering. Berlatih di depan teman juga melatih menjawab pertanyaan yang tidak terduga.',
          ],
          contoh: ContohSoal(
            soal: 'Susun kalimat penutup untuk presentasi tentang manfaat belajar kelompok yang memuat penanda penutup, ringkasan dua poin, dan ajakan bertanya.',
            pembahasan:
                'Contoh jawaban:\n'
                '"To sum up, study circles help students understand difficult topics and make them more confident to ask questions. Thank you for listening. Are there any questions?"\n'
                'Penanda penutup: "To sum up"; ringkasan: dua manfaat; ajakan: "Are there any questions?"',
          ),
        ),
      ],
      ringkasan: [
        'Pola presentasi: sampaikan rencana, bahas, lalu simpulkan.',
        'Buka dengan salam, perkenalan, topik, dan garis besar; hindari meminta maaf.',
        'Signposting membuat perpindahan antarbagian jelas.',
        'Jelaskan grafik dari gambaran umum ke tren utama, lalu detail.',
        'Tutup dengan ringkasan, terima kasih, dan ajakan bertanya.',
      ],
    ),

    // ---------------- Kerja Praktik (7-E2) ----------------
    Materi(
      id: 'm-um701',
      judul: 'Menyusun Laporan Kerja Praktik',
      mataKuliah: 'Kerja Praktik',
      prodi: MataKuliah.prodiUmum,
      format: 'PDF',
      halaman: 10,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Tujuan Kerja Praktik dan Logbook',
          paragraf: [
            'Kerja praktik (KP) memberi kesempatan menerapkan ilmu kuliah di organisasi nyata selama beberapa minggu. Tempat KP sebaiknya dipilih berdasarkan kecocokan pekerjaan dengan bidang prodi, misalnya bagian TI sebuah rumah sakit untuk mahasiswa informatika atau bagian keuangan perusahaan untuk mahasiswa akuntansi. Sebelum mulai, sepakati dengan pembimbing lapangan tugas apa yang akan dikerjakan dan hasil apa yang diharapkan.',
            'Kebiasaan terpenting selama KP adalah mengisi logbook setiap hari: tanggal, kegiatan, hasil, kendala, dan siapa yang membimbing. Logbook menjadi bahan utama laporan dan bukti kehadiran. Catatan yang ditulis belakangan biasanya tidak lengkap dan sulit dipertanggungjawabkan.',
          ],
          tabel: TabelMateri(
            kolom: ['Tanggal', 'Kegiatan', 'Hasil', 'Kendala'],
            baris: [
              [
                'Senin, minggu 1',
                'Mempelajari alur pengadaan barang',
                'Diagram alur 6 langkah',
                'Formulir lama belum terdokumentasi',
              ],
              [
                'Selasa, minggu 1',
                'Wawancara staf gudang',
                'Daftar 8 masalah pencatatan',
                '-',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Struktur Laporan',
          paragraf: [
            'Format laporan mengikuti panduan fakultas masing-masing, tetapi strukturnya umumnya serupa. Bab pendahuluan menjelaskan latar belakang, tujuan, serta waktu dan tempat KP. Bab gambaran organisasi berisi profil singkat, struktur organisasi, dan unit tempat KP. Bab inti menjelaskan pekerjaan yang dilakukan, dan bab penutup berisi kesimpulan serta saran.',
            'Lampiran memuat logbook, surat keterangan selesai KP, lembar penilaian pembimbing lapangan, dan bukti hasil kerja seperti tangkapan layar atau dokumen. Informasi rahasia organisasi tidak dicantumkan tanpa izin; samarkan angka atau nama pelanggan bila perlu.',
          ],
          tabel: TabelMateri(
            kolom: ['Bab', 'Isi utama'],
            baris: [
              ['I Pendahuluan', 'Latar belakang, tujuan, waktu dan tempat KP'],
              [
                'II Gambaran organisasi',
                'Profil, struktur organisasi, unit tempat KP',
              ],
              [
                'III Pelaksanaan',
                'Tugas, metode kerja, dan hasil yang dicapai',
              ],
              [
                'IV Pembahasan',
                'Kaitan pekerjaan dengan teori kuliah, kendala, solusi',
              ],
              ['V Penutup', 'Kesimpulan dan saran bagi organisasi dan kampus'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menulis Uraian Pekerjaan',
          paragraf: [
            'Uraian pekerjaan yang baik menjelaskan masalah, apa yang dikerjakan, cara mengerjakannya, dan hasilnya, sebaiknya dengan ukuran. Kalimat "Saya membantu bagian gudang" terlalu umum. Kalimat "Saya merancang formulir digital penerimaan barang yang memangkas waktu pencatatan dari 10 menit menjadi 4 menit per transaksi" jauh lebih jelas.',
            'Kaitkan pekerjaan dengan teori dari mata kuliah, misalnya diagram alur dari Analisis dan Perancangan Sistem atau pengendalian internal dari Sistem Informasi Akuntansi. Bagian ini menunjukkan bahwa KP bukan sekadar bekerja, melainkan menerapkan ilmu.',
          ],
          contoh: ContohSoal(
            soal: 'Perbaiki kalimat laporan berikut: "Selama KP saya mengerjakan banyak hal di bagian keuangan."',
            pembahasan:
                'Sebutkan tugas yang spesifik, cara, dan hasil terukur.\n'
                'Contoh: "Selama empat minggu saya merekonsiliasi 320 transaksi bank dengan buku kas memakai lembar kerja, dan menemukan 5 selisih yang kemudian dikoreksi bagian keuangan."',
          ),
        ),
        BagianMateri(
          judul: 'Presentasi dan Penilaian',
          paragraf: [
            'Nilai KP biasanya gabungan penilaian pembimbing lapangan (kedisiplinan, sikap, dan hasil kerja) dan dosen pembimbing (laporan dan presentasi). Mintalah umpan balik dari pembimbing lapangan di pertengahan KP, bukan hanya di akhir, agar masih ada waktu memperbaiki.',
            'Presentasi KP cukup 10–15 menit: profil singkat organisasi, masalah yang ditemukan, pekerjaan dan hasil, pelajaran yang diperoleh, serta saran. Tampilkan bukti hasil kerja seperti tangkapan layar sistem atau contoh dokumen yang dibuat, karena bukti nyata lebih meyakinkan daripada daftar kegiatan.',
          ],
        ),
      ],
      ringkasan: [
        'Pilih tempat KP yang sesuai bidang prodi dan sepakati tugasnya di awal.',
        'Isi logbook setiap hari sebagai bahan laporan dan bukti kegiatan.',
        'Uraikan pekerjaan dengan masalah, cara, dan hasil yang terukur.',
        'Kaitkan pekerjaan dengan teori kuliah dan tampilkan bukti hasil saat presentasi.',
      ],
    ),

    // ---------------- Skripsi (7-E2) ----------------
    Materi(
      id: 'm-um801',
      judul: 'Menulis Bab 1 Proposal Skripsi',
      mataKuliah: 'Skripsi',
      prodi: MataKuliah.prodiUmum,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Latar Belakang Masalah',
          paragraf: [
            'Latar belakang menjawab mengapa penelitian ini perlu dilakukan. Pola yang mudah diikuti adalah piramida terbalik: mulai dari konteks umum, persempit ke kondisi di objek penelitian, tunjukkan kesenjangan antara kondisi ideal dan kenyataan, lalu tutup dengan pernyataan masalah dan rencana penelitian.',
            'Setiap klaim didukung data atau rujukan. "Banyak mahasiswa kesulitan belajar Kalkulus" masih lemah; misalnya "35% mahasiswa angkatan 2025 mengulang Kalkulus I menurut data prodi", jauh lebih kuat. Cantumkan pula penelitian terdahulu secara singkat untuk menunjukkan apa yang belum diteliti.',
            'Hindari latar belakang yang terlalu panjang menceritakan sejarah teknologi atau teori umum. Dua sampai tiga halaman yang padat data biasanya lebih baik daripada enam halaman yang berputar-putar.',
          ],
        ),
        BagianMateri(
          judul: 'Rumusan Masalah dan Tujuan',
          paragraf: [
            'Rumusan masalah ditulis sebagai pertanyaan yang akan dijawab penelitian. Rumusan yang baik spesifik, menyebut variabel atau objek yang jelas, dan bisa dijawab dengan data. Jumlahnya cukup dua sampai tiga pertanyaan.',
            'Tujuan penelitian harus sejajar satu per satu dengan rumusan masalah: setiap pertanyaan punya satu tujuan yang menjawabnya. Ketidaksejajaran ini termasuk kesalahan yang paling sering ditemukan penguji.',
          ],
          tabel: TabelMateri(
            kolom: ['Rumusan masalah', 'Tujuan penelitian'],
            baris: [
              [
                'Bagaimana tingkat partisipasi mahasiswa dalam kelompok belajar sebaya?',
                'Mengukur tingkat partisipasi mahasiswa dalam kelompok belajar sebaya',
              ],
              [
                'Apakah partisipasi kelompok belajar berpengaruh terhadap nilai Kalkulus I?',
                'Menguji pengaruh partisipasi kelompok belajar terhadap nilai Kalkulus I',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Batasan dan Manfaat Penelitian',
          paragraf: [
            'Batasan masalah menjelaskan ruang lingkup agar penelitian bisa diselesaikan tepat waktu, misalnya objek (mahasiswa semester 1 satu fakultas), waktu (satu semester), dan variabel atau fitur yang diteliti. Batasan bukan alasan untuk menutupi kelemahan, melainkan keputusan yang disertai alasan.',
            'Manfaat penelitian dibagi menjadi manfaat teoretis (sumbangan bagi ilmu, misalnya memperkaya kajian pembelajaran sebaya) dan manfaat praktis (bagi pihak tertentu, misalnya bahan prodi menyusun program pendampingan). Tulis manfaat yang realistis sesuai hasil yang mungkin dicapai.',
          ],
        ),
        BagianMateri(
          judul: 'Kesalahan Umum dan Daftar Periksa',
          paragraf: [
            'Kesalahan yang sering muncul di Bab 1 antara lain latar belakang tanpa data, rumusan masalah yang terlalu luas ("bagaimana meningkatkan kualitas pendidikan?"), tujuan yang tidak sejajar dengan rumusan, dan judul yang tidak memuat variabel atau objek penelitian. Kesalahan lain adalah menyalin kalimat sumber tanpa sitasi.',
            'Sebelum menyerahkan draf ke pembimbing, periksa lima hal: setiap klaim didukung data atau rujukan, rumusan masalah spesifik, tujuan sejajar dengan rumusan, batasan disertai alasan, dan semua kutipan bersitasi. Draf yang rapi membuat waktu bimbingan dipakai untuk membahas isi, bukan memperbaiki hal-hal dasar.',
          ],
          contoh: ContohSoal(
            soal: 'Periksa rumusan masalah berikut: "Bagaimana pengaruh teknologi terhadap mahasiswa?" Apa kekurangannya dan bagaimana perbaikannya?',
            pembahasan:
                'Kekurangan: "teknologi" dan "mahasiswa" terlalu luas, tidak ada variabel terukur, dan tidak jelas objeknya.\n'
                'Perbaikan: "Apakah intensitas penggunaan aplikasi kelompok belajar berpengaruh terhadap nilai Kalkulus I mahasiswa semester 1 Fakultas Informatika?"',
          ),
        ),
      ],
      ringkasan: [
        'Latar belakang mengikuti piramida terbalik dan didukung data.',
        'Rumusan masalah spesifik, terukur, dan berjumlah dua sampai tiga pertanyaan.',
        'Setiap tujuan sejajar dengan satu rumusan masalah.',
        'Batasan menjaga penelitian selesai tepat waktu; manfaat ditulis realistis.',
        'Periksa data, rumusan, tujuan, batasan, dan sitasi sebelum bimbingan.',
      ],
    ),
  ];
}
