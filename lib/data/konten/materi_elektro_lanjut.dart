import '../../core/constants/app_assets.dart';
import '../dummy/kurikulum_data.dart';
import '../models/bagian_materi.dart';
import '../models/materi.dart';

/// Konten materi asli mata kuliah Teknik Elektro semester 5–8 yang punya
/// sirkel (7-E2).
class MateriElektroLanjut {
  MateriElektroLanjut._();

  static const daftar = <Materi>[
    // ---------------- Sistem Kendali ----------------
    Materi(
      id: 'm-te501',
      judul: 'Kendali PID pada Motor DC',
      mataKuliah: 'Sistem Kendali',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 14,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Sistem Kendali Lup Tertutup',
          paragraf: [
            'Sistem kendali lup tertutup membandingkan keluaran yang diukur dengan nilai yang diinginkan (setpoint), lalu memakai selisihnya untuk mengatur masukan plant. Pada pengendalian kecepatan motor DC, setpoint adalah kecepatan target dalam rpm, sensornya encoder atau tachometer, plant-nya motor beserta beban, dan aktuatornya driver motor yang mengatur tegangan.',
            'Selisih setpoint dan keluaran disebut error: e(t) = r(t) − y(t). Pengendali bertugas mengubah error menjadi sinyal kendali u(t) sehingga error mengecil secepat mungkin tanpa membuat sistem berosilasi. Kualitas respons biasanya dinilai dari waktu naik (rise time), lewatan maksimum (overshoot), waktu menetap (settling time), dan error keadaan tunak (steady-state error).',
          ],
          rumus: ['e(t) = r(t) − y(t)'],
        ),
        BagianMateri(
          judul: 'Aksi Proporsional, Integral, dan Derivatif',
          paragraf: [
            'Pengendali PID menjumlahkan tiga aksi. Aksi proporsional (P) sebanding dengan error saat ini: makin besar Kp, makin cepat respons, tetapi overshoot membesar dan error tunak tidak hilang sepenuhnya. Aksi integral (I) menjumlahkan error dari waktu ke waktu, sehingga error kecil yang menetap terus diperbesar sampai hilang; Ki yang terlalu besar membuat sistem berosilasi.',
            'Aksi derivatif (D) sebanding dengan laju perubahan error dan bekerja seperti peredam: bila error turun cepat, aksi D mengerem agar keluaran tidak melewati setpoint terlalu jauh. Aksi D peka terhadap derau sensor, sehingga sering disertai filter lolos-rendah.',
          ],
          rumus: ['u(t) = Kp·e(t) + Ki·∫e(t)dt + Kd·de(t)/dt'],
          tabel: TabelMateri(
            kolom: ['Menaikkan', 'Waktu naik', 'Overshoot', 'Error tunak'],
            baris: [
              ['Kp', 'Turun', 'Naik', 'Berkurang'],
              ['Ki', 'Turun', 'Naik', 'Hilang'],
              ['Kd', 'Sedikit berubah', 'Turun', 'Hampir tidak berubah'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'PID Diskrit di Mikrokontroler',
          paragraf: [
            'Di mikrokontroler, PID dihitung setiap periode sampling Δt. Integral didekati dengan menjumlahkan error × Δt, dan derivatif didekati dengan selisih error sekarang dan sebelumnya dibagi Δt. Periode sampling harus tetap, misalnya memakai timer, karena Δt yang berubah-ubah membuat aksi I dan D tidak konsisten.',
            'Sinyal kendali juga dibatasi sesuai kemampuan aktuator, misalnya 0–255 untuk PWM 8-bit. Bila sinyal sudah mentok tetapi integral terus bertambah, terjadi integral windup yang menyebabkan overshoot besar; pencegahannya adalah menghentikan penjumlahan integral saat sinyal kendali berada di batas.',
          ],
          rumus: [
            'I(k) = I(k−1) + e(k)·Δt',
            'D(k) = (e(k) − e(k−1)) / Δt',
            'u(k) = Kp·e(k) + Ki·I(k) + Kd·D(k)',
          ],
          contoh: ContohSoal(
            soal: 'Kp = 2, Ki = 0,5, Kd = 0,1, dan Δt = 0,1 s. Error pada sampel ke-0 = 10 rpm dan sampel ke-1 = 8 rpm. Hitung u pada sampel ke-1.',
            pembahasan:
                'I(1) = (10 + 8) × 0,1 = 1,8.\n'
                'D(1) = (8 − 10) / 0,1 = −20.\n'
                'u(1) = 2 × 8 + 0,5 × 1,8 + 0,1 × (−20) = 16 + 0,9 − 2 = 14,9.\n'
                'Aksi D bernilai negatif karena error sedang turun, sehingga mengerem sinyal kendali.',
          ),
        ),
        BagianMateri(
          judul: 'Penalaan Ziegler–Nichols',
          paragraf: [
            'Metode penalaan Ziegler–Nichols lup tertutup memberi titik awal parameter PID tanpa model matematis plant. Atur Ki dan Kd = 0, lalu naikkan Kp sampai keluaran berosilasi dengan amplitudo tetap. Nilai Kp saat itu disebut penguatan kritis Ku, dan periode osilasinya Tu.',
            'Parameter dihitung dengan Kp = 0,6·Ku, Ti = Tu/2, dan Td = Tu/8, lalu Ki = Kp/Ti dan Kd = Kp·Td. Hasil metode ini cenderung agresif dengan overshoot cukup besar, sehingga biasanya disetel ulang secara halus. Misalnya Ku = 10 dan Tu = 0,8 s menghasilkan Kp = 6, Ti = 0,4 s, Td = 0,1 s, Ki = 15, dan Kd = 0,6.',
          ],
          rumus: [
            'Kp = 0,6·Ku;  Ti = Tu/2;  Td = Tu/8',
            'Ki = Kp / Ti;  Kd = Kp·Td',
          ],
        ),
      ],
      ringkasan: [
        'Lup tertutup memakai error = setpoint − keluaran untuk mengatur plant.',
        'P mempercepat respons, I menghilangkan error tunak, D meredam overshoot.',
        'PID diskrit memakai periode sampling tetap dan perlu pencegah integral windup.',
        'Ziegler–Nichols memberi parameter awal dari Ku dan Tu, lalu disetel ulang.',
      ],
    ),

    // ---------------- Sistem Tertanam ----------------
    Materi(
      id: 'm-te505',
      judul: 'Mikrokontroler: Membaca Sensor Suhu dan Mengendalikan Kipas',
      mataKuliah: 'Sistem Tertanam',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Sistem Tertanam dan Mikrokontroler',
          paragraf: [
            'Sistem tertanam (embedded system) adalah sistem komputer kecil yang dibuat untuk satu fungsi khusus di dalam perangkat yang lebih besar, misalnya pengatur suhu ruangan, mesin cuci, atau pemantau ketinggian air. Intinya adalah mikrokontroler: satu chip berisi CPU, memori program, RAM, dan periferal masukan/keluaran.',
            'Periferal yang paling sering dipakai adalah GPIO (pin digital masukan atau keluaran), ADC (pengubah tegangan analog menjadi angka), PWM (sinyal digital dengan lebar pulsa yang bisa diatur untuk meniru tegangan rata-rata), timer, dan antarmuka komunikasi seperti UART, I2C, dan SPI.',
            'Program mikrokontroler umumnya punya dua bagian: inisialisasi yang dijalankan sekali saat perangkat menyala, dan lup utama yang berjalan terus: membaca sensor, mengolah, lalu menggerakkan aktuator.',
          ],
        ),
        BagianMateri(
          judul: 'Membaca Sensor Analog dengan ADC',
          paragraf: [
            'Sensor suhu analog yang umum menghasilkan tegangan 10 mV untuk setiap derajat Celsius. ADC 10-bit mengubah tegangan 0 sampai Vref menjadi angka 0 sampai 1023. Untuk mendapatkan suhu, angka ADC diubah dulu menjadi tegangan, lalu dibagi faktor sensor.',
            'Resolusi ADC 10-bit dengan Vref 5 V adalah sekitar 4,9 mV per langkah, atau hampir 0,5 °C. Bila perlu lebih teliti, gunakan Vref yang lebih kecil sesuai rentang sensor atau rata-ratakan beberapa pembacaan untuk mengurangi derau.',
          ],
          rumus: ['V = ADC × Vref / 1023', 'Suhu (°C) = V / 0,01 V'],
          contoh: ContohSoal(
            soal: 'ADC 10-bit dengan Vref 5 V membaca nilai 62 dari sensor suhu 10 mV/°C. Berapa suhunya?',
            pembahasan:
                'V = 62 × 5 / 1023 = 0,303 V.\n'
                'Suhu = 0,303 / 0,01 = 30,3 °C.',
          ),
        ),
        BagianMateri(
          judul: 'Program Kipas Otomatis dengan Histeresis',
          paragraf: [
            'Kipas dinyalakan saat suhu mencapai 30 °C. Bila kipas langsung dimatikan begitu suhu turun sedikit di bawah 30 °C, kipas akan menyala dan mati berulang kali karena suhu berfluktuasi di sekitar batas. Solusinya adalah histeresis: kipas menyala pada 30 °C dan baru mati setelah suhu turun ke 28 °C.',
            'Pin mikrokontroler tidak boleh langsung menggerakkan kipas karena arusnya terlalu kecil. Gunakan transistor atau modul relay sebagai saklar, serta dioda flyback di kumparan motor untuk melindungi transistor dari tegangan balik.',
          ],
          kode: KodeMateri(
            bahasa: 'C++ (Arduino)',
            isi: r'''
const int PIN_SENSOR = A0;      // sensor suhu analog 10 mV/°C
const int PIN_KIPAS = 9;        // basis transistor penggerak kipas
const float BATAS_NYALA = 30.0;
const float BATAS_MATI = 28.0;
bool kipasMenyala = false;

void setup() {
  pinMode(PIN_KIPAS, OUTPUT);
  Serial.begin(9600);
}

void loop() {
  int adc = analogRead(PIN_SENSOR);        // 0..1023
  float tegangan = adc * 5.0 / 1023.0;     // volt
  float suhu = tegangan / 0.01;            // 10 mV per °C
  if (!kipasMenyala && suhu >= BATAS_NYALA) kipasMenyala = true;
  if (kipasMenyala && suhu <= BATAS_MATI) kipasMenyala = false;
  digitalWrite(PIN_KIPAS, kipasMenyala ? HIGH : LOW);
  Serial.println(suhu);
  delay(500);
}''',
          ),
        ),
        BagianMateri(
          judul: 'Mengatur Kecepatan dengan PWM',
          paragraf: [
            'Selain menyala dan mati, kecepatan kipas DC bisa diatur dengan PWM. Duty cycle adalah persentase waktu sinyal bernilai tinggi dalam satu periode. Pada PWM 8-bit, nilai 0 berarti 0%, nilai 255 berarti 100%, dan duty cycle 60% kira-kira bernilai 0,6 × 255 = 153.',
            'Kecepatan dapat dibuat bertingkat menurut suhu, misalnya 40% pada 30 °C, 70% pada 33 °C, dan 100% pada 36 °C. Perhatikan juga kebutuhan daya: jumlahkan arus mikrokontroler, sensor, dan kipas untuk memilih catu daya, dan pisahkan jalur daya kipas dari jalur sensor agar derau motor tidak mengganggu pembacaan ADC.',
          ],
          rumus: [
            'Duty cycle = t_tinggi / T × 100%',
            'Nilai PWM 8-bit = duty cycle × 255',
          ],
        ),
      ],
      ringkasan: [
        'Mikrokontroler berisi CPU, memori, dan periferal GPIO, ADC, PWM, timer, serta komunikasi.',
        'Suhu dari ADC: V = ADC × Vref / 1023, lalu dibagi 10 mV/°C.',
        'Histeresis mencegah kipas menyala-mati berulang di sekitar batas suhu.',
        'Gunakan transistor atau relay sebagai penggerak dan PWM untuk mengatur kecepatan.',
      ],
    ),

    // ---------------- Pengolahan Sinyal Digital ----------------
    Materi(
      id: 'm-te601',
      judul: 'Perancangan Filter FIR Lolos-Rendah',
      mataKuliah: 'Pengolahan Sinyal Digital',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 14,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Sampling dan Aliasing',
          paragraf: [
            'Sinyal analog diubah menjadi sinyal digital dengan mengambil sampel setiap 1/fs detik, dengan fs sebagai frekuensi sampling. Menurut teorema sampling Nyquist, fs harus lebih dari dua kali frekuensi tertinggi sinyal agar sinyal dapat direkonstruksi. Setengah frekuensi sampling, fs/2, disebut frekuensi Nyquist.',
            'Komponen sinyal di atas frekuensi Nyquist akan muncul sebagai frekuensi palsu yang lebih rendah; peristiwa ini disebut aliasing. Dengan fs = 1000 Hz, komponen 700 Hz akan terlihat sebagai 300 Hz. Karena itu, sebelum ADC biasanya dipasang filter analog anti-aliasing.',
          ],
          rumus: ['fs > 2·fmax', 'Frekuensi Nyquist = fs / 2'],
        ),
        BagianMateri(
          judul: 'Filter FIR dan Moving Average',
          paragraf: [
            'Filter FIR (Finite Impulse Response) menghitung keluaran sebagai jumlah berbobot dari sampel masukan sekarang dan beberapa sampel sebelumnya. Bobot h[k] disebut koefisien filter, dan banyaknya koefisien disebut panjang filter N. Karena tidak memakai keluaran sebelumnya, filter FIR selalu stabil.',
            'Filter FIR paling sederhana adalah moving average, yaitu rata-rata N sampel terakhir dengan h[k] = 1/N. Filter ini menghaluskan sinyal dan meredam derau frekuensi tinggi, tetapi pemisahan antara frekuensi yang diloloskan dan diredam kurang tajam.',
          ],
          rumus: ['y[n] = Σ h[k]·x[n − k],  k = 0 … N − 1'],
          contoh: ContohSoal(
            soal: 'Hitung keluaran moving average 3 titik untuk x = [3, 6, 9, 3, 0], dengan sampel sebelum n = 0 dianggap 0.',
            pembahasan:
                'y[0] = (3 + 0 + 0) / 3 = 1.\n'
                'y[1] = (6 + 3 + 0) / 3 = 3.\n'
                'y[2] = (9 + 6 + 3) / 3 = 6.\n'
                'y[3] = (3 + 9 + 6) / 3 = 6.\n'
                'y[4] = (0 + 3 + 9) / 3 = 4.\n'
                'Puncak 9 menjadi 6: lonjakan tajam dihaluskan.',
          ),
        ),
        BagianMateri(
          judul: 'Metode Jendela',
          paragraf: [
            'Filter lolos-rendah ideal memiliki respons impuls berbentuk fungsi sinc yang panjangnya tak terhingga. Metode jendela memotong sinc itu menjadi N koefisien di sekitar pusatnya, lalu mengalikannya dengan fungsi jendela agar potongan di tepi tidak menimbulkan riak besar pada respons frekuensi. Jendela Hamming adalah pilihan umum.',
            'Kode di bawah merancang filter 31 koefisien dengan frekuensi potong 50 Hz pada fs = 1000 Hz, lalu menyaring sinyal 10 Hz yang tercampur derau 200 Hz. Komponen 10 Hz lolos hampir utuh, sedangkan komponen 200 Hz diredam sekitar 55 dB.',
          ],
          rumus: [
            'h[n] = (2fc/fs)·sinc(2fc/fs·(n − (N − 1)/2))·w[n]',
            'Hamming: w[n] = 0,54 − 0,46·cos(2πn / (N − 1))',
          ],
          kode: KodeMateri(
            bahasa: 'Python',
            isi: r'''
import numpy as np

fs = 1000        # frekuensi sampling (Hz)
fc = 50          # frekuensi potong (Hz)
N = 31           # panjang filter (ganjil)

n = np.arange(N) - (N - 1) / 2
h = 2 * fc / fs * np.sinc(2 * fc / fs * n)    # sinc ideal terpotong
h *= np.hamming(N)                            # jendela Hamming
h /= h.sum()                                  # penguatan DC = 1

t = np.arange(0, 0.5, 1 / fs)
x = np.sin(2 * np.pi * 10 * t) + 0.5 * np.sin(2 * np.pi * 200 * t)
y = np.convolve(x, h, mode='same')            # sinyal tersaring''',
          ),
        ),
        BagianMateri(
          judul: 'Panjang Filter dan Fase Linear',
          paragraf: [
            'Makin panjang filter, makin sempit daerah transisi antara frekuensi yang diloloskan dan yang diredam. Namun filter yang panjang membutuhkan lebih banyak perkalian per sampel dan menambah tunda (delay). Filter FIR dengan koefisien simetris mempunyai fase linear, artinya semua komponen frekuensi tertunda sama lama, yaitu (N − 1)/2 sampel, sehingga bentuk gelombang tidak terdistorsi.',
            'Pemilihan jendela juga memengaruhi hasil: jendela persegi (tanpa jendela) memberi transisi paling sempit tetapi riak dan redaman pita henti buruk, sedangkan Hamming dan Blackman memberi redaman lebih besar dengan transisi lebih lebar. Rancangan selalu diperiksa dengan menggambar respons frekuensinya sebelum diterapkan di perangkat.',
          ],
          tabel: TabelMateri(
            kolom: ['Jendela', 'Lebar transisi', 'Redaman pita henti'],
            baris: [
              ['Persegi', 'Paling sempit', 'Sekitar 21 dB'],
              ['Hamming', 'Sedang', 'Sekitar 53 dB'],
              ['Blackman', 'Paling lebar', 'Sekitar 74 dB'],
            ],
          ),
        ),
      ],
      ringkasan: [
        'Sampling harus lebih dari dua kali frekuensi tertinggi agar tidak terjadi aliasing.',
        'FIR menjumlahkan sampel masukan berbobot dan selalu stabil.',
        'Metode jendela memotong sinc ideal lalu mengalikannya dengan jendela seperti Hamming.',
        'Filter lebih panjang memberi transisi lebih tajam dengan tunda lebih besar; koefisien simetris memberi fase linear.',
      ],
    ),

    // ---------------- Energi Terbarukan ----------------
    Materi(
      id: 'm-te604',
      judul: 'Merancang Sistem Panel Surya untuk Rumah',
      mataKuliah: 'Energi Terbarukan',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Komponen dan Jenis Sistem PLTS',
          paragraf: [
            'Pembangkit Listrik Tenaga Surya (PLTS) mengubah cahaya matahari menjadi listrik arus searah melalui panel fotovoltaik. Komponen sistem rumah tangga adalah panel surya, solar charge controller (pengatur pengisian baterai), baterai, dan inverter yang mengubah arus searah menjadi arus bolak-balik 220 V untuk peralatan rumah.',
            'Ada tiga jenis sistem. Sistem on-grid terhubung ke jaringan listrik dan biasanya tanpa baterai; listrik dari panel dipakai langsung dan kekurangannya diambil dari jaringan. Sistem off-grid berdiri sendiri dengan baterai, cocok untuk lokasi tanpa jaringan. Sistem hybrid menggabungkan keduanya sehingga tetap ada cadangan saat listrik jaringan padam.',
          ],
        ),
        BagianMateri(
          judul: 'Menghitung Kebutuhan Energi Harian',
          paragraf: [
            'Langkah pertama adalah mendata beban: daya setiap alat dalam watt dikalikan jumlah alat dan lama pemakaian per hari. Hasilnya adalah energi harian dalam watt-jam (Wh). Untuk alat yang bekerja berselang seperti kulkas, gunakan lama kerja kompresor, bukan 24 jam penuh.',
            'Data beban sebaiknya diambil dari label alat atau pengukuran, bukan perkiraan. Mengganti lampu dan peralatan dengan yang lebih hemat energi sebelum memasang PLTS sering lebih murah daripada menambah panel.',
          ],
          tabel: TabelMateri(
            kolom: ['Beban', 'Jumlah', 'Daya (W)', 'Jam/hari', 'Energi (Wh)'],
            baris: [
              ['Lampu LED', '5', '10', '6', '300'],
              ['Televisi', '1', '80', '4', '320'],
              ['Kipas angin', '2', '40', '8', '640'],
              ['Router', '1', '10', '24', '240'],
              ['Kulkas (kompresor)', '1', '100', '10', '1.000'],
              ['Total', '', '', '', '2.500'],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Menentukan Kapasitas Panel',
          paragraf: [
            'Produksi panel dihitung dengan peak sun hours (PSH), yaitu jumlah jam setara penyinaran 1.000 W/m² per hari. Di sebagian besar wilayah Indonesia, angka 4 jam sering dipakai sebagai perkiraan hati-hati. Kapasitas panel juga dibagi efisiensi sistem untuk menampung rugi-rugi kabel, suhu panas, debu, controller, dan inverter, misalnya 0,8.',
            'Hasil perhitungan dibulatkan ke atas menjadi jumlah panel utuh. Arah dan kemiringan panel memengaruhi produksi; panel sebaiknya tidak tertutup bayangan pohon atau bangunan, terutama antara pukul 09.00 dan 15.00.',
          ],
          rumus: [
            'Kapasitas panel (Wp) = energi harian / (PSH × efisiensi sistem)',
          ],
          contoh: ContohSoal(
            soal: 'Dengan energi harian 2.500 Wh, PSH 4 jam, dan efisiensi sistem 0,8, berapa kapasitas panel dan berapa panel 300 Wp yang dibutuhkan?',
            pembahasan:
                'Kapasitas = 2.500 / (4 × 0,8) = 2.500 / 3,2 = 781,25 Wp.\n'
                'Jumlah panel = 781,25 / 300 = 2,6 → dibulatkan ke atas menjadi 3 panel (900 Wp).',
          ),
        ),
        BagianMateri(
          judul: 'Menentukan Kapasitas Baterai',
          paragraf: [
            'Baterai menyimpan energi untuk malam hari dan hari berawan. Kapasitasnya bergantung pada hari otonomi (berapa hari sistem harus bertahan tanpa matahari), tegangan sistem, kedalaman pengosongan yang diizinkan (Depth of Discharge, DoD), dan efisiensi baterai serta inverter.',
            'Baterai lithium besi fosfat umumnya boleh dikosongkan sampai sekitar 80%, sedangkan baterai asam timbal sebaiknya hanya sekitar 50% agar umurnya panjang. Tegangan sistem 24 V atau 48 V dipilih untuk beban beberapa kilowatt-jam agar arus dan ukuran kabel tidak terlalu besar.',
          ],
          rumus: [
            'Kapasitas (Ah) = energi harian × hari otonomi / (V sistem × DoD × efisiensi)',
          ],
          contoh: ContohSoal(
            soal: 'Hitung kapasitas baterai untuk energi 2.500 Wh, 1 hari otonomi, sistem 24 V, DoD 0,8, dan efisiensi 0,9.',
            pembahasan:
                'Kapasitas = 2.500 × 1 / (24 × 0,8 × 0,9) = 2.500 / 17,28 = 144,7 Ah.\n'
                'Pilih baterai 24 V dengan kapasitas yang tersedia di atasnya, misalnya 150 Ah.',
          ),
        ),
      ],
      ringkasan: [
        'PLTS rumah terdiri atas panel, charge controller, baterai, dan inverter.',
        'Sistem on-grid, off-grid, dan hybrid berbeda pada hubungan dengan jaringan dan baterai.',
        'Energi harian = daya × jumlah × jam pemakaian, dijumlahkan untuk semua beban.',
        'Panel (Wp) = energi / (PSH × efisiensi); baterai (Ah) = energi × otonomi / (V × DoD × efisiensi).',
      ],
    ),

    // ---------------- Perancangan Sistem Elektro ----------------
    Materi(
      id: 'm-te701',
      judul: 'Diagram Blok dan Spesifikasi Alat Pemantau Ketinggian Air',
      mataKuliah: 'Perancangan Sistem Elektro',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverMobile,
      bagian: [
        BagianMateri(
          judul: 'Tahapan Perancangan',
          paragraf: [
            'Perancangan sistem elektro berjalan dari kebutuhan menuju alat yang teruji: identifikasi kebutuhan pengguna, penetapan spesifikasi teknis, pemilihan konsep, diagram blok, rancangan rinci (skematik dan tata letak PCB), pembuatan prototipe, lalu pengujian. Setiap tahap menghasilkan dokumen yang menjadi dasar tahap berikutnya.',
            'Contoh kasus di materi ini adalah alat pemantau ketinggian air tandon setinggi 1,5 m. Kebutuhan pengguna: mengetahui ketinggian air dari jarak jauh dan mendapat peringatan saat air hampir habis atau hampir meluap. Kebutuhan ini lalu diterjemahkan menjadi spesifikasi yang terukur, misalnya ketelitian ±2 cm, pembaruan data setiap 10 detik, dan peringatan pada ketinggian di bawah 20 cm atau di atas 140 cm.',
          ],
        ),
        BagianMateri(
          judul: 'Diagram Blok Sistem',
          paragraf: [
            'Diagram blok menggambarkan sistem sebagai kotak-kotak fungsi yang dihubungkan panah aliran sinyal atau daya, tanpa detail komponen. Pada alat pemantau air, blok masukan berupa sensor jarak ultrasonik, blok pemroses berupa mikrokontroler, blok keluaran berupa layar, buzzer, dan modul komunikasi nirkabel, serta blok catu daya yang memasok semuanya.',
            'Setiap blok diberi spesifikasi antarmuka: tegangan kerja, jenis sinyal, dan arus. Spesifikasi ini memastikan blok yang dirancang oleh anggota tim berbeda dapat disambungkan tanpa masalah.',
          ],
          tabel: TabelMateri(
            kolom: ['Blok', 'Fungsi', 'Spesifikasi'],
            baris: [
              [
                'Sensor ultrasonik',
                'Mengukur jarak ke permukaan air',
                '5 V, jangkauan 2–400 cm',
              ],
              [
                'Mikrokontroler',
                'Menghitung ketinggian dan memutuskan peringatan',
                '5 V, ADC dan timer',
              ],
              [
                'Layar',
                'Menampilkan ketinggian dalam cm',
                '5 V, antarmuka I2C',
              ],
              [
                'Buzzer',
                'Bunyi saat air terlalu rendah atau tinggi',
                '5 V, digital',
              ],
              ['Modul nirkabel', 'Mengirim data ke ponsel', '3,3 V, UART'],
              [
                'Catu daya',
                'Memasok semua blok',
                'Adaptor 12 V ke regulator 5 V dan 3,3 V',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Perhitungan Sensor dan Daya',
          paragraf: [
            'Sensor ultrasonik memancarkan gelombang bunyi dan mengukur waktu pantulannya kembali. Jarak dihitung dari kecepatan bunyi di udara, sekitar 343 m/s pada suhu 20 °C, dikali waktu tempuh lalu dibagi dua karena gelombang berjalan pergi dan pulang. Ketinggian air sama dengan tinggi pemasangan sensor dikurangi jarak terukur.',
            'Anggaran daya dihitung dengan menjumlahkan arus semua blok. Angka ini dipakai untuk memilih regulator dan memperkirakan lama alat bertahan bila memakai baterai cadangan.',
          ],
          rumus: [
            'Jarak = v × t / 2',
            'Ketinggian air = tinggi sensor − jarak',
            'Lama baterai (jam) ≈ kapasitas (mAh) / arus total (mA)',
          ],
          contoh: ContohSoal(
            soal: 'Sensor dipasang 1,5 m di atas dasar tandon dan mengukur waktu pantul 5,83 ms. Arus total alat 80 mA dan baterai cadangan 2.000 mAh. Hitung ketinggian air dan perkiraan lama baterai.',
            pembahasan:
                'Jarak = 343 × 0,00583 / 2 = 1,00 m.\n'
                'Ketinggian air = 1,5 − 1,00 = 0,50 m = 50 cm (di atas batas peringatan 20 cm).\n'
                'Lama baterai ≈ 2.000 / 80 = 25 jam (nilai ideal; kenyataannya lebih singkat karena efisiensi regulator).',
          ),
        ),
        BagianMateri(
          judul: 'Rencana Pengujian dan Verifikasi',
          paragraf: [
            'Setiap spesifikasi harus punya cara uji. Ketelitian ±2 cm diuji dengan membandingkan pembacaan alat dengan meteran pada beberapa ketinggian. Waktu pembaruan 10 detik diuji dengan mencatat waktu data diterima di ponsel. Fungsi peringatan diuji dengan mengisi atau menguras air melewati batas.',
            'Hasil uji dicatat dalam matriks verifikasi yang memuat spesifikasi, metode uji, hasil, dan status lulus atau gagal. Spesifikasi yang gagal ditelusuri penyebabnya, misalnya permukaan air yang beriak membuat pantulan tidak stabil, lalu diperbaiki dengan merata-ratakan beberapa pembacaan.',
          ],
        ),
      ],
      ringkasan: [
        'Perancangan berjalan dari kebutuhan, spesifikasi, konsep, diagram blok, rancangan rinci, prototipe, sampai uji.',
        'Diagram blok menunjukkan fungsi dan aliran sinyal, dilengkapi spesifikasi antarmuka.',
        'Sensor ultrasonik: jarak = v × t / 2; ketinggian air = tinggi sensor − jarak.',
        'Setiap spesifikasi punya metode uji yang dicatat dalam matriks verifikasi.',
      ],
    ),

    // ---------------- Topik Khusus Elektro ----------------
    Materi(
      id: 'm-te702',
      judul: 'Arsitektur Internet of Things: Sensor, Gateway, dan Cloud',
      mataKuliah: 'Topik Khusus Elektro',
      prodi: KurikulumData.te,
      format: 'PDF',
      halaman: 12,
      cover: AppAssets.coverKalkulus,
      bagian: [
        BagianMateri(
          judul: 'Lapisan Arsitektur IoT',
          paragraf: [
            'Internet of Things (IoT) menghubungkan benda fisik yang dilengkapi sensor dan aktuator ke internet sehingga datanya dapat dipantau dan dikendalikan dari jauh. Arsitekturnya biasanya dibagi menjadi empat lapisan: lapisan perangkat (sensor, aktuator, dan mikrokontroler), lapisan jaringan (gateway dan jalur komunikasi), lapisan platform (server atau cloud untuk menyimpan dan mengolah data), dan lapisan aplikasi (dashboard, notifikasi, dan aplikasi ponsel).',
            'Pada pemantauan suhu ruang kelas, node sensor di setiap kelas mengirim data ke gateway di setiap lantai. Gateway meneruskan data ke platform cloud, yang menyimpannya dan memicu peringatan bila suhu melewati batas. Pengelola gedung melihat semuanya di dashboard.',
          ],
        ),
        BagianMateri(
          judul: 'Teknologi Komunikasi Perangkat',
          paragraf: [
            'Pemilihan jalur komunikasi bergantung pada jarak, kebutuhan daya, dan banyaknya data. Perangkat bertenaga baterai yang mengirim sedikit data dari jarak jauh cocok memakai jaringan LPWAN (Low Power Wide Area Network). Perangkat di dalam gedung dengan catu daya listrik cukup memakai Wi-Fi. Perangkat yang berpasangan dengan ponsel dalam jarak dekat cocok memakai Bluetooth Low Energy.',
            'Gateway berperan menerjemahkan protokol: menerima data dari node berprotokol jarak dekat atau LPWAN, lalu meneruskannya ke internet melalui Ethernet, Wi-Fi, atau jaringan seluler.',
          ],
          tabel: TabelMateri(
            kolom: ['Teknologi', 'Jangkauan', 'Konsumsi daya', 'Laju data'],
            baris: [
              [
                'Bluetooth Low Energy',
                'Puluhan meter',
                'Sangat rendah',
                'Sedang',
              ],
              ['Wi-Fi', 'Puluhan meter', 'Tinggi', 'Tinggi'],
              ['LPWAN', 'Beberapa kilometer', 'Sangat rendah', 'Sangat rendah'],
              [
                'Seluler',
                'Luas, sesuai cakupan operator',
                'Sedang sampai tinggi',
                'Tinggi',
              ],
            ],
          ),
        ),
        BagianMateri(
          judul: 'Protokol MQTT',
          paragraf: [
            'MQTT adalah protokol publish/subscribe yang ringan dan banyak dipakai di IoT. Perangkat tidak mengirim data langsung ke penerima, tetapi menerbitkan (publish) pesan ke sebuah topik di broker, misalnya gedung-a/lantai-2/kelas-201/suhu. Aplikasi yang berlangganan (subscribe) topik itu menerima pesan dari broker. Pengirim dan penerima tidak perlu saling mengenal.',
            'MQTT menyediakan tiga tingkat jaminan pengiriman (QoS): 0 dikirim paling banyak sekali tanpa konfirmasi, 1 dikirim minimal sekali sehingga bisa terduplikasi, dan 2 dikirim tepat sekali dengan pertukaran pesan paling banyak. Data suhu berkala cukup QoS 0 atau 1, sedangkan perintah mematikan pompa sebaiknya QoS 1 atau 2.',
          ],
          contoh: ContohSoal(
            soal: 'Satu node sensor mengirim pesan 50 byte setiap 10 detik. Berapa jumlah pesan dan data per hari, serta per bulan (30 hari) untuk satu node?',
            pembahasan:
                'Pesan per hari = 24 × 3.600 / 10 = 8.640 pesan.\n'
                'Data per hari = 8.640 × 50 = 432.000 byte ≈ 432 kB.\n'
                'Data per bulan = 432.000 × 30 = 12.960.000 byte ≈ 13 MB (belum termasuk tambahan header protokol).',
          ),
        ),
        BagianMateri(
          judul: 'Edge Computing dan Keamanan',
          paragraf: [
            'Tidak semua data perlu dikirim ke cloud. Edge computing mengolah data di gateway atau perangkat itu sendiri, misalnya hanya mengirim rata-rata suhu per menit atau hanya mengirim saat terjadi perubahan berarti. Cara ini menghemat bandwidth, menurunkan latensi, dan membuat sistem tetap bekerja sebagian saat internet terputus.',
            'Perangkat IoT sering menjadi titik lemah keamanan. Langkah dasar pengamanannya adalah mengganti kata sandi bawaan, memakai enkripsi TLS antara perangkat dan broker, memberi setiap perangkat identitas dan hak akses topik sendiri, serta menyediakan cara memperbarui firmware dari jauh dengan aman.',
          ],
        ),
      ],
      ringkasan: [
        'IoT berlapis: perangkat, jaringan, platform, dan aplikasi.',
        'Teknologi komunikasi dipilih dari jarak, daya, dan laju data.',
        'MQTT memakai broker dan topik dengan model publish/subscribe serta QoS 0, 1, 2.',
        'Edge computing menghemat bandwidth; keamanan dimulai dari identitas, enkripsi, dan pembaruan firmware.',
      ],
    ),

    // ---------------- Seminar Teknik Elektro ----------------
    Materi(
      id: 'm-te801',
      judul: 'Menyajikan Data Hasil Uji Alat',
      mataKuliah: 'Seminar Teknik Elektro',
      prodi: KurikulumData.te,
      format: 'PPT',
      halaman: 12,
      cover: AppAssets.coverInggris,
      bagian: [
        BagianMateri(
          judul: 'Struktur Seminar Hasil Teknik Elektro',
          paragraf: [
            'Seminar hasil di Teknik Elektro berpusat pada alat atau sistem yang dibuat dan bukti bahwa alat itu bekerja sesuai spesifikasi. Alur presentasinya: masalah dan tujuan, spesifikasi yang ditargetkan, rancangan (diagram blok dan skematik penting), realisasi alat (foto prototipe), hasil pengujian, analisis, lalu kesimpulan dan saran.',
            'Bagian hasil pengujian adalah yang paling diperhatikan penguji. Setiap spesifikasi yang dijanjikan di proposal sebaiknya punya data uji yang menunjukkan tercapai atau tidaknya, termasuk kondisi pengujian seperti suhu ruang, tegangan catu, dan alat ukur pembanding.',
          ],
        ),
        BagianMateri(
          judul: 'Tabel Hasil Uji dan Persentase Galat',
          paragraf: [
            'Data uji ditampilkan dalam tabel yang membandingkan pembacaan alat dengan alat ukur acuan yang lebih teliti, misalnya multimeter terkalibrasi atau termometer acuan. Setiap baris memuat nilai acuan, nilai alat, dan galat. Pengujian dilakukan di beberapa titik yang mewakili seluruh rentang kerja, bukan hanya satu titik.',
            'Galat relatif dalam persen memudahkan perbandingan antartitik. Rata-rata galat dan galat terbesar dilaporkan bersama, karena rata-rata yang kecil bisa menyembunyikan satu titik dengan galat besar.',
          ],
          rumus: [
            'Galat (%) = |nilai alat − nilai acuan| / nilai acuan × 100%',
          ],
          tabel: TabelMateri(
            kolom: ['Acuan (V)', 'Alat (V)', 'Galat (%)'],
            baris: [
              ['10,0', '10,2', '2,00'],
              ['20,0', '20,5', '2,50'],
              ['30,0', '29,4', '2,00'],
              ['40,0', '40,8', '2,00'],
              ['50,0', '50,6', '1,20'],
            ],
          ),
          contoh: ContohSoal(
            soal: 'Dari tabel uji voltmeter buatan di atas, hitung rata-rata galat dan tentukan apakah spesifikasi galat maksimum 3% tercapai.',
            pembahasan:
                'Rata-rata galat = (2,00 + 2,50 + 2,00 + 2,00 + 1,20) / 5 = 9,70 / 5 = 1,94%.\n'
                'Galat terbesar = 2,50% pada 20 V.\n'
                'Semua titik di bawah 3%, jadi spesifikasi tercapai.',
          ),
        ),
        BagianMateri(
          judul: 'Memilih dan Merapikan Grafik',
          paragraf: [
            'Grafik garis cocok untuk hubungan dua besaran kontinu, seperti nilai alat terhadap nilai acuan atau suhu terhadap waktu. Grafik batang cocok untuk membandingkan beberapa kondisi uji. Pada grafik alat terhadap acuan, tambahkan garis ideal y = x agar penyimpangan langsung terlihat.',
            'Setiap sumbu wajib berlabel lengkap dengan satuan, skala dimulai dari nilai yang wajar, dan legenda jelas bila ada lebih dari satu seri. Bila pengukuran diulang beberapa kali, tampilkan rata-rata dengan error bar simpangan baku. Satu grafik sebaiknya menyampaikan satu pesan yang ditulis sebagai judul, misalnya "Galat voltmeter di bawah 3% pada 10–50 V".',
          ],
        ),
        BagianMateri(
          judul: 'Menjelaskan Sumber Galat',
          paragraf: [
            'Penguji hampir selalu menanyakan mengapa hasil tidak sempurna. Siapkan analisis sumber galat: toleransi komponen (misalnya resistor pembagi tegangan 1%), resolusi ADC, derau dari catu daya, pengaruh suhu, dan keterbatasan alat acuan. Kaitkan setiap sumber dengan besar pengaruhnya bila bisa dihitung.',
            'Tunjukkan juga apa yang sudah dilakukan untuk mengurangi galat, seperti kalibrasi dengan dua titik atau merata-ratakan beberapa pembacaan, dan apa yang disarankan untuk pengembangan berikutnya. Jawaban yang didukung data dan perhitungan lebih meyakinkan daripada jawaban umum seperti "karena komponen kurang bagus".',
          ],
        ),
      ],
      ringkasan: [
        'Seminar hasil menunjukkan bukti alat memenuhi setiap spesifikasi yang dijanjikan.',
        'Bandingkan pembacaan alat dengan acuan di beberapa titik dan hitung galat relatif.',
        'Laporkan rata-rata galat bersama galat terbesar.',
        'Grafik berlabel lengkap dengan satuan; analisis sumber galat dengan data.',
      ],
    ),
  ];
}
