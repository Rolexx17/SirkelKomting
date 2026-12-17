import '../../core/constants/app_assets.dart';
import '../models/bagian_materi.dart';
import '../models/mata_kuliah.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah umum (lintas prodi) yang punya sirkel (6-E4).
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
  ];
}
