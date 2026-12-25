<p align="center">
  <img src="assets/images/logo.png" alt="Logo Sirkel" width="120">
</p>

<h1 align="center">Sirkel</h1>

<p align="center">
  Aplikasi mobile untuk belajar bareng mentor sebaya. Proyek ini mendukung <b>SDG 4: Pendidikan Berkualitas</b> (target 4.3).
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/Material-3-757575?logo=materialdesign" alt="Material 3">
  <img src="https://img.shields.io/badge/state-Provider-6E56CF" alt="Provider">
  <img src="https://img.shields.io/badge/tests-1187-brightgreen" alt="1187 test">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License">
</p>

---

## 📖 Tentang Sirkel

*"Belajar bareng, nggak ada yang ketinggalan."*

Banyak mahasiswa kesulitan di mata kuliah tertentu tetapi sungkan bertanya ke dosen. **Sirkel** mempertemukan mereka dengan **kakak tingkat (mentor sebaya)** dalam kelompok belajar kecil per mata kuliah yang disebut *sirkel*, online atau offline, gratis. Sirkel ditujukan untuk mahasiswa S1: mata kuliah dan mentor mengikuti kurikulum S1. Pengguna bisa:

- 🎓 **Mendaftar dengan NIM**: program studi, angkatan, semester, KRS, dan transkrip diambil dari data akademik kampus (simulasi SIAKAD)
- 🔍 **Menemukan sirkel per tanggal**: cari, chip cepat (KRS saya, Mode, Waktu), filter mata kuliah, mode, tanggal, jam mulai, dan kursi tersisa
- ✅ **Belajar dengan mentor terverifikasi**: mentor hanya bisa membuka sirkel untuk mata kuliah bernilai minimal A- dan sudah semester 3 ke atas
- 🗺️ **Menemukan ruang belajar** lewat denah gedung per lantai untuk sesi offline
- 📅 **Mengatur jadwal** di Sirkel Saya (Jadwal, Diikuti, Riwayat), lalu menilai mentor setelah sesi
- 📚 **Membaca materi asli** untuk 93 mata kuliah (semua mata kuliah bersirkel, semester 1–8), dengan progres baca dan filter "KRS saya"
- 🏅 **Memantau progres** lewat statistik dan lencana, serta manfaat & Sertifikat Mentor Sebaya untuk mentor

> Aplikasi ini berfokus pada **front-end**. Semua data berupa *dummy data* di memori (`lib/data/`) dan tidak terhubung ke server, database, maupun Firebase. Aksi yang membutuhkan server disimulasikan (lihat [Simulasi tanpa backend](#-simulasi-tanpa-backend)).

## 👥 Tim Pengembang

Tim **SirkelKomting**, mata kuliah Mobile Front-End (Flutter).

| Nama | NIM | Bagian | File test |
|---|---|---|---|
| Richie Sanjiro | 241110236 | Aset, Splash & Onboarding, Masuk & Daftar, Profil, Lencana, Simpanan, pengajuan mentor, tur pengenalan | `test/auth_test.dart` |
| Cherish Evangeline | 241110597 | App & routes, navigasi adaptif (shell), Drawer, Beranda, Notifikasi, Sirkel Saya & sesi, Pengaturan, provider aplikasi/notifikasi/pengaturan | `test/shell_test.dart` |
| Justin Wisely | 241110868 | Tema, ukuran & gerak, Jelajah & Filter, Detail Sirkel, Gabung/Keluar, profil mentor, laporan, denah, SirkelProvider | `test/jelajah_test.dart` |
| Ethan Wilbert | 241110939 | Lapisan data (model, dummy, akademik, kurikulum, akun, sirkel), Materi, Buat Sirkel, MateriProvider | `test/buat_sirkel_test.dart` |

### Pembagian task

**UAS (Iterasi 5–7)**

| Anggota | Butir | File test |
|---|---|---|
| Richie | 5-R1 Lencana fleksibel · 5-R2 Ubah profil & kata sandi · 5-R3 Status & manfaat mentor · 5-R4 Daftar dengan NIM · 5-R5 Pengajuan mentor per mata kuliah · 5-R6 Detail interaksi akun & profil<br>6-R1 AuthProvider, masuk hanya akun terdaftar · 6-R2 NIM/email unik di Daftar, layar akun aman keyboard & landscape · 6-R3 Pengajuan mentor 2 tahap (data → verifikasi → pilih mata kuliah) · 6-R4 Tur pengenalan akun baru · 6-R5 Simpanan TabBar & dialog Keluar bersama · 6-R6 Konsistensi tampilan akun & profil<br>7-R1 Ketentuan penggunaan (halaman + tautan di Daftar & Tentang) · 7-R2 Tur pengenalan ramah pengguna baru · 7-R3 Kelola mata kuliah mentor (tambah & lepas) · 7-R4 Audit akhir akun, profil & Simpanan · 7-R5 Sheet detail lencana & dialog akun aman di HP landscape | `auth_test.dart` |
| Cherish | 5-C1 Hierarki kartu sesi · 5-C2 `SesiCard` seragam · 5-C3 Jadwal per hari · 5-C4 KRS & chip Notifikasi · 5-C5 Sesi offline & penilaian · 5-C6 Bahasa Indonesia widget bawaan · 5-C7 Detail interaksi<br>6-C1 MultiProvider, NotifikasiProvider & PengaturanProvider · 6-C2 Drawer, Pengaturan, Bantuan & FAQ, Tentang · 6-C3 Sirkel Saya dengan TabBar · 6-C4 Beranda: menu Drawer, rekomendasi KRS, rail khusus mentor, sheet sesi → denah · 6-C5 Sheet penilaian aman keyboard · 6-C6 Konsistensi tampilan shell, Beranda, Sirkel Saya<br>7-C1 Kartu Mata kuliahmu tanpa jalan buntu · 7-C2 Panduan pengguna baru bergambar · 7-C3 Consumer & Selector Notifikasi · 7-C4 Audit akhir shell, Beranda & Sirkel Saya · 7-C5 Sheet Panduan aplikasi & sheet sesi aman di HP landscape | `shell_test.dart` |
| Justin | 5-J1 Hierarki `SirkelCard` · 5-J2 Urutan filter · 5-J3 Dialog Gabung landscape · 5-J4 Detail Sirkel tepercaya · 5-J5 Laporkan sirkel · 5-J6 Pola gerak `AppMotion`<br>6-J1 SirkelProvider, sirkel per tanggal di Jelajah · 6-J2 SheetForm aman keyboard, ketuk luar menutup keyboard, tema gelap · 6-J3 Detail & Jelajah per tanggal, filter tanggal & jam, FAB khusus mentor · 6-J4 Denah lokasi (CustomPainter, TabBar lantai) · 6-J5 Konsistensi tampilan sirkel (LabelStatus, BarAksiBawah, SliverAppBar Detail)<br>7-J1 FAB Buat sirkel di semua ukuran · 7-J2 Chip satu baris, filter mata kuliah (InputChip), keadaan kosong beraksi · 7-J3 Selector di Detail Sirkel · 7-J4 Audit akhir Jelajah & Detail Sirkel · 7-J5 `showSheetPilihan` & uji render seukuran HP nyata | `jelajah_test.dart` |
| Ethan | 5-E1 Data akademik, mentor, ulasan · 5-E2 `MateriCard` & Detail Materi · 5-E3 Buat Sirkel lengkap · 5-E4 Pratinjau langsung<br>6-E1 Kurikulum 6 prodi, pemetaan NIM 9 digit, akun terdaftar · 6-E2 Sirkel per tanggal, data per prodi, MateriProvider · 6-E3 Buat Sirkel per tanggal (DatePicker, TimePicker, durasi, validasi bentrok) · 6-E4 Materi berkonten asli 49 mata kuliah · 6-E5 Konsistensi tampilan materi & Buat Sirkel · 6-E6 README & dokumentasi komponen<br>7-E1 Sirkel semester 1–8 untuk semua prodi, mentor angkatan 2022 · 7-E2 Materi asli semester 5–8 (93 materi) · 7-E3 Selesai dibaca & DropdownMenu Ruang Materi · 7-E4 Audit akhir materi & Buat Sirkel · 7-E5 Dialog Buat Sirkel aman di HP landscape, uji DatePicker & TimePicker | `buat_sirkel_test.dart` |

<details>
<summary>Iterasi 1–4</summary>

| Anggota | Task |
|---|---|
| Richie | Autentikasi responsif, validasi & kekuatan sandi, profil interaktif, lencana dinamis, Simpanan |
| Cherish | Navigasi adaptif, Beranda, Notifikasi, jadwal Sirkel Saya |
| Justin | Tema Material 3, Jelajah responsif, pencarian & filter, gabung & keluar sirkel |
| Ethan | Lapisan data dinamis, pembaca materi, Buat Sirkel khusus mentor |

</details>

## 📱 Tampilan

| Beranda | Jelajah | Detail Sirkel | Profil |
|---|---|---|---|
| <img src="docs/screenshots/beranda.png" width="200" alt="Beranda"> | <img src="docs/screenshots/jelajah.png" width="200" alt="Jelajah"> | <img src="docs/screenshots/detail_sirkel.png" width="200" alt="Detail Sirkel"> | <img src="docs/screenshots/profil.png" width="200" alt="Profil"> |

| Tablet | HP landscape |
|---|---|
| <img src="docs/screenshots/tablet.png" width="420" alt="Tampilan tablet"> | <img src="docs/screenshots/landscape.png" width="420" alt="Tampilan HP landscape"> |

### Sistem desain

Gaya tampilan *clean-playful*: tanpa gradasi hias; tampilan dibangun dari blok warna, bahan kaca di atas gambar yang nyata, tipografi tebal, sudut membulat, dan gerak berpegas yang berhenti sendiri.

| Bagian | Isi |
|---|---|
| **Warna** | Diturunkan dari logo Sirkel (cincin 3 ruas indigo · kuning · ungu muda). Indigo menjadi seed `ColorScheme.fromSeed`; kuning dan ungu muda disimpan di `WarnaSirkel` (`ThemeExtension`, `core/theme/warna_sirkel.dart`) dan dibaca lewat `context.warna`: `aksen` (kuning, untuk aksi utama yang jarang seperti **Jadi mentor**), `aksenContainer`, `lembut` & `lembutContainer` (ungu muda), `sorotan` (kartu sorotan). Setiap pasangan teks–latar berkontras minimal 4,5:1 di tema terang dan gelap |
| **Tipografi** | Plus Jakarta Sans. Judul ExtraBold (w800) dengan jarak huruf −2%: `displaySmall` 36, `headlineMedium` 28, `headlineSmall` 24, `titleLarge` 22; `titleMedium` 16 w700; `labelSmall` 11 w700 renggang untuk label kapital kecil (mis. nama mata kuliah di atas judul) |
| **Bentuk** | Kartu bersudut 24 (`AppSizes.radiusM`), kartu sorotan/sheet/dialog 28, kolom isian 16; chip, tombol, kolom cari, TabBar, dan indikator navigasi berbentuk pil; semua elevation 0 |
| **Gerak** (`AppMotion`) | Masuk bertahap (memudar + geser 20 px, jeda 40 ms per item, maks 6), efek tekan (kartu 0,97, tombol 0,94, ikon 0,88) yang dilepas dengan satu pantulan, cincin progres terisi 900 ms, konfeti sekali 700 ms. Gerak berhenti sendiri dan menjadi 0 ms pada mode gerak **Kurangi**. Sejak Iterasi 9 gerak perpindahan memakai kurva melambat dan pegas (lihat [Gerak & rasa](#gerak--rasa)). Durasi animasi di layar selalu diambil dari `AppMotion` (tanpa angka durasi sendiri) |
| **Aksesibilitas** | Animasi menjadi 0 ms pada mode gerak **Kurangi**; perpindahan halaman (onboarding, Panduan, Pembaca) dan thumbnail langsung melompat tanpa animasi. `LogoSirkel`, `CincinProgres`, dan `LingkaranKursi` punya label pembaca layar, sedangkan ilustrasi keadaan kosong bersifat dekoratif karena judulnya sudah menjelaskan keadaan. Tombol ikon bertooltip, target sentuh minimal 48, dan teks di atas warna aksen memakai pasangan warna `on…` dari `WarnaSirkel` |

#### Dasar desain

Setiap keputusan tampilan berangkat dari prinsip berikut (ditulis juga singkat di komentar kode bagian terkait, mis. `// Dasar: goal-gradient — …`):

| Prinsip | Penerapan |
|---|---|
| Identitas dari logo | Cincin 3 ruas logo menjadi motif untuk progres nyata saja (hitung mundur sesi, cincin avatar, lencana, lingkaran kursi, bagian materi); warna aksen diambil dari logo |
| Self-Determination Theory | Rasa mampu (progres terlihat di ubin angka dan cincin), otonomi (pilihan tetap di tangan pengguna), keterhubungan (wajah mentor dan teman tampil di kartu) |
| Goal-gradient | Lencana terdekat menulis "Tinggal N lagi" (sama di Beranda dan detail lencana); cincin hitung mundur makin penuh saat sesi makin dekat |
| Peak–end rule | Dua momen dibuat paling berkesan: gabung sirkel (lingkaran kursi + konfeti) dan materi tuntas (sheet perayaan) |
| Aesthetic–usability | Tampilan rapi dan seragam membuat aplikasi terasa lebih mudah dipakai |
| Von Restorff | Aksi utama yang jarang (FAB Buat sirkel, ajakan jadi mentor) memakai warna aksen kuning agar menonjol |
| Show, don't tell | Kursi kosong digambar, keterisian berupa bar tipis, progres baca berupa bar/cincin |
| Tanpa dark pattern | Tanpa streak, rasa bersalah, hitungan palsu, atau rasa takut ketinggalan buatan; "Sisa N kursi" selalu dari data asli |

#### Widget bersama

| Widget | File | Kegunaan | Pemilik |
|---|---|---|---|
| `WarnaSirkel` + `context.warna` | `core/theme/warna_sirkel.dart` | Warna aksen dari logo (`ThemeExtension`) untuk tema terang & gelap | Justin |
| `BahanIsi` + `context.kacaIsi`, `BentukKaca` | `core/theme/bahan_isi.dart`, `shared/widgets/kaca_buram.dart` | Bahan "kaca isi" untuk kartu, tombol, chip, dan kolom: warna tembus pandang dengan satu garis cahaya yang digambar bentuknya sendiri, tanpa blur (Iterasi 9) | Justin |
| `KetukMengecil` | `shared/widgets/ketuk_mengecil.dart` | Efek tekan pada semua yang bisa diketuk (kartu, tombol, chip, sakelar, ikon): mengecil saat ditekan dan membal sekali saat dilepas; memakai `Listener` sehingga `onTap` di dalamnya tetap berjalan | Justin |
| `MasukBertahap` / `ItemMasukBertahap` / `MasukHalus` | `shared/widgets/masuk_bertahap.dart` | Isi layar muncul bertahap saat pertama tampil; `MasukHalus` untuk kartu hasil yang berganti karena filter | Justin |
| `LingkaranKursi` | `features/sirkel/widgets/lingkaran_kursi.dart` | Kursi sirkel disusun melingkar: kursi terisi berisi wajah anggota, kursi kosong putus-putus, angka "n/kuota" di tengah; kursi pengguna yang baru gabung "mendarat" berbingkai aksen. Kuota di atas 10: delapan wajah anggota terbaru dan satu titik untuk setiap kursi lainnya (`PelukisTitikKursi`, Iterasi 9) | Justin, Ethan |
| `LogoSirkel` | `shared/widgets/logo_sirkel.dart` | Logo digambar dengan `CustomPainter` (Splash, Masuk/Daftar, Drawer, Tentang, tur, dan NavigationRail saat maskotnya tidak di sana), bisa tergambar beruas saat tampil | Richie |
| `KartuKaca`, `WadahKaca`, `AlasTombol` | `shared/widgets/kartu_kaca.dart` | Kartu, wadah berhiasan, dan latar tombol yang tepinya membelokkan latar halaman; menggantikan `Card` di semua layar (Iterasi 9) | Ethan |
| `AlasKaca`, `AlasBelakang` | `shared/widgets/alas_kaca.dart` | Alas ber-shader di belakang isi kartu, atau di belakang chip, kolom cari & dropdown; kembali ke `BahanIsi` bila tidak didukung (Iterasi 9) | Justin |
| `KacaIsi` | `shared/widgets/kaca_isi.dart`, `shaders/kaca_isi.frag` | Memuat shader alas kaca, memeriksa arah gambarnya sekali, dan mengisi nilainya (Iterasi 9) | Justin |
| `LingkupLatar`, `LatarMatang` | `shared/widgets/lingkup_latar.dart` | Membagikan gambar latar halaman dan geserannya ke semua alas kaca di atasnya (Iterasi 9) | Justin |
| `PelukisCincinLatar` | `shared/widgets/cincin_latar.dart` | Dua cincin besar logo di latar halaman (Iterasi 9) | Justin |
| `MaskotSirkel`, `PelukisMaskot` | `shared/widgets/maskot_sirkel.dart` | Maskot: cincin logo dengan wajah di tengahnya, digambar dengan `CustomPainter`; dua belas raut yang berpindah halus dan lima tanda kecil di sekitar kepalanya (Iterasi 9) | Richie |
| `RumahMaskot`, `KendaliMaskot` | `shared/widgets/rumah_maskot.dart`, `kendali_maskot.dart` | Tempat maskot di judul setiap halaman (atau di rail), dan pengendali yang menjaga hanya satu yang hidup: kedip, lirik, tidur, keluar menyampaikan pesan, dan reaksi (Iterasi 9) | Cherish, Richie |
| `RumahRail`, `MaskotDiRail` | `features/shell/rumah_rail.dart`, `shared/widgets/rumah_maskot.dart` | Rumah maskot di rail untuk keempat tab, dan keputusan MainShell yang dibaca rail & judul tab dari sumber yang sama (Iterasi 9) | Cherish |
| `ReaksiMaskot`, `TampilanMaskot` | `shared/widgets/reaksi_maskot.dart` | Daftar reaksi maskot beserta raut, tanda, dan prioritasnya (Iterasi 9) | Richie |
| `BingkaiMaskot` | `shared/widgets/bingkai_maskot.dart` | Tiga ruas cincin maskot yang melebar menjadi bingkai kapsul pesannya (Iterasi 9) | Richie |
| `CincinProgres` | `shared/widgets/cincin_progres.dart` | Cincin progres (utuh atau bersegmen) dengan isi di tengah, untuk progres nyata: hitung mundur sesi, lencana, bagian materi | Richie |
| `PageIndicator` | `shared/widgets/page_indicator.dart` | Titik halaman; titik aktif berupa satu pil yang meluncur ke titik berikutnya | Richie |
| `UbinStat` | `shared/widgets/ubin_stat.dart` | Ubin angka (label, nilai besar, keterangan) untuk ringkasan progres | Cherish |
| `UserAvatar` (`cincin`), `AvatarStack`, `SectionHeader` | `shared/widgets/user_avatar.dart`, `avatar_stack.dart`, `section_header.dart` | Avatar bercincin progres, deretan avatar berbingkai warna latar, judul bagian | Cherish |
| `Konfeti` | `shared/widgets/konfeti.dart` | Ledakan konfeti sekali untuk momen berhasil | Ethan |
| `EmptyState` + `IlustrasiKursi` | `shared/widgets/empty_state.dart`, `ilustrasi_kursi.dart` | Keadaan kosong dengan ilustrasi lingkaran kursi yang digambar dari kode (ikut warna tema) | Ethan |
| `MateriTuntasSheet` | `features/materi/widgets/materi_tuntas_sheet.dart` | Sheet "Materi tuntas!" setelah materi selesai dibaca: konfeti, cincin bercentang, tiga ubin angka, ajakan mencari sirkel mata kuliah yang sama | Ethan |
| `KacaBuram`, `GrupKaca` | `shared/widgets/kaca_buram.dart` | Bahan kaca buram (tipis, tebal, lembar) bertepi cahaya untuk kapsul navigasi, kapsul judul, bar aksi, tombol, sheet, dialog, dan menu; `KacaBuram.permukaan` untuk yang berisi teks panjang; `KacaTetesan` di bar tab; `NadaKaca` menyesuaikan terang isi di baliknya agar teks terbaca; `GrupKaca` membuat kaca yang tampil bersamaan berbagi satu pemburaman (Iterasi 9) | Justin |
| `KacaCair`, `CahayaKaca` | `shared/widgets/kaca_cair.dart`, `shaders/kaca_cair.frag` | Shader yang membelokkan gambar di tepi kaca, dipakai `KacaBuram` dengan `cair: true`, dan cahaya tepi semua kaca (arah, garis, kilau); bila shadernya tidak didukung, kacanya bernada, bertepi, dan berbayangan sama tanpa pembelokan (Iterasi 9) | Justin |
| `BayanganKaca`, `BayanganTombol`, `KilauKaca` | `shared/widgets/kaca_buram.dart` | Bayangan lembut di belakang kartu & tombol, dan kilau kaca di belakang isinya (Iterasi 9) | Justin |
| `MembukaHalus`, `PotongBayangan`, `PotongSamping` | `shared/widgets/potong_bayangan.dart` | Kartu & deretan yang membuka atau bergeser tanpa memotong bayangannya (Iterasi 9) | Justin |
| `PanelMenuKaca`, `IsiMenuKaca` | `shared/widgets/menu_kaca.dart` | Bahan kaca bersama untuk menu Jelajah dan menu ⋮ Detail sirkel (Iterasi 9) | Justin |
| `LatarHalaman`, `LatarBuram`, `PanelKacaGambar` | `shared/widgets/latar_buram.dart`, `routes/gambar_latar.dart` | Sampul atau ilustrasi yang diburamkan besar sebagai latar satu layar penuh (dipasang pembungkus route), dan panel di atas gambarnya sendiri (Iterasi 9) | Justin |
| `SampulSisipan`, `PilKaca` | `shared/widgets/cover_image.dart`, `pil_kaca.dart` | Sampul yang disisipkan 8 px di dalam kartu kaca, dan pil kaca untuk teks berwarna di atas latar halaman (Iterasi 9) | Ethan |
| `TombolKaca` | `shared/widgets/tombol_kaca.dart` | Tombol bulat 44 berbahan kaca yang mengambang di bagian atas halaman (Iterasi 9) | Justin |
| `SisihPesan` | `shared/widgets/sisih_pesan.dart` | Tombol di bar yang menyingkir selama pesan maskot menutupi tempatnya (Iterasi 9) | Justin |
| `KapsulJudul`, `TombolBar`, `TabTersegmen`, `AmbangBar` | `shared/widgets/bar_mengambang.dart` | Bagian atas halaman yang mengambang: judul ringkas di kapsul kaca, tombol yang menjadi kaca saat digulir, TabBar di dalam wadah pil, dan batas muncul & hilangnya yang berbeda supaya tidak berkedip (Iterasi 9) | Cherish |
| `JalurStatus` | `shared/widgets/jalur_status.dart` | Latar halaman yang digambar lagi di balik bagian atas halaman lalu memudar di bawahnya, supaya isi yang digulir larut sebelum sampai ke tombol, kolom cari, jam, dan baterai (Iterasi 9) | Cherish |
| `KataUtuh` | `shared/widgets/kata_utuh.dart` | Teks yang mengecil bila satu katanya lebih lebar daripada ruangnya, sehingga tidak terpotong di tengah kata (Iterasi 9) | Ethan |
| `RuteZoom`, `bukaDenganZoom` | `core/theme/rute_zoom.dart` | Kartu membesar menjadi halaman detail; ditarik ke bawah atau digeser dari tepi kiri untuk kembali (Iterasi 9) | Justin |
| `PegasTerpilih` | `shared/widgets/pegas_terpilih.dart` | Chip, bintang, dan ikon kolom membal sekali saat nilainya berganti (Iterasi 9) | Justin |
| `PilMeleleh`, `PilKolom`, `PilTerukur`, `IndikatorKaca` | `shared/widgets/pil_meleleh.dart` | Pil penanda yang meluncur sambil melebar (rail, tanggal, titik halaman), dan indikator TabBar berbahan kaca (Iterasi 9) | Cherish |
| `TetesanTab` | `features/shell/tetesan_tab.dart` | Penanda tab bawah: kaca biru muda yang warnanya menipis dan berlensa selama berpindah atau diseret (Iterasi 9) | Cherish |
| `TransisiHalamanSirkel`, `PerilakuGulirSirkel` | `core/theme/transisi_halaman.dart`, `perilaku_gulir.dart` | Transisi halaman gaya iOS dan gulir yang memantul di ujung, di semua platform (Iterasi 9) | Justin |
| `SliverJudulBesar` + `SliverIsiHalaman` | `shared/widgets/judul_besar.dart` | Judul halaman besar yang berganti kapsul judul saat digulir, dan isi halaman 560 px di bawahnya (Iterasi 9) | Cherish |
| `HalamanJudulBesar`, `HalamanTabJudulBesar` | `shared/widgets/judul_besar.dart` | Halaman berjudul besar dengan satu isi di tengah, dan halaman ber-TabBar yang menempel di kepala halaman (Iterasi 9) | Justin |
| `SliverTarikSegarkan` | `shared/widgets/tarik_segarkan.dart` | Tarik ke bawah untuk menyegarkan, di bawah judul besar, dengan cincin logo sebagai indikator (Iterasi 9) | Justin |
| `MenuKonteks` | `shared/widgets/menu_konteks.dart` | Menu tekan-lama kartu berisi pratinjau dan aksi (Iterasi 9) | Justin |
| `toggleSimpanSirkel`, `toggleSimpanMateri` | `features/sirkel/simpan_sirkel.dart`, `features/materi/simpan_materi.dart` | Simpan/hapus simpanan beserta konfirmasinya (pulau aksi, atau SnackBar **Urungkan** saat dihapus), dipakai Detail dan menu konteks (Iterasi 9) | Justin, Ethan |
| `GerakAplikasi`, `BindingSirkel` | `features/pengaturan/widgets/gerak_aplikasi.dart`, `core/utils/binding_sirkel.dart` | Menerapkan pengaturan Gerak & animasi ke seluruh aplikasi (Iterasi 9) | Cherish |
| `CentangTergambar` | `shared/widgets/momen_sukses.dart` | Centang yang tergambar sekali, dipakai `TombolProses` (Iterasi 9) | Richie |
| `TombolProses` | `shared/widgets/tombol_proses.dart` | Tombol utama yang menyusut menjadi lingkaran berindikator selama proses, lalu bercentang (Iterasi 9) | Justin |
| `ReaksiGulir`, `ParallaxSampul` | `shared/widgets/reaksi_gulir.dart` | Kartu yang membesar masuk di tepi layar saat digulir, dan sampul yang bergeser di dalam bingkainya (Iterasi 9) | Justin |
| `GerakDiam` | `shared/widgets/gerak_diam.dart` | Gerak pelan saat layar diam (hanyut, apung, jam pasir, "z" maskot) beserta syarat berhentinya (Iterasi 9) | Justin |
| `IkonJamPasir` | `shared/widgets/ikon_jam_pasir.dart` | Jam pasir yang mengalir dan berbalik selama pengajuan ditinjau (Iterasi 9) | Cherish |
| `IsiDariBawah` | `shared/widgets/isi_dari_bawah.dart` | Ikon garis yang terisi dari bawah: ikon simpan dan ikon tab (Iterasi 9) | Justin |
| `PulauAksi` | `shared/widgets/pulau_aksi.dart` | Konfirmasi singkat yang disampaikan maskot (Iterasi 9) | Cherish |
| `SusunanMaskot`, `KapsulPesan`, `SentuhPesan` | `shared/widgets/susunan_maskot.dart` | Lapisan pesan di atas halaman: maskot di dalam kapsulnya, isi yang berganti, dan sentuhannya (tekan, tarik, lempar) (Iterasi 9) | Cherish |
| `GerakPesan`, `TahapPesan`, `LetakPesan`, `WaktuPesan` | `shared/widgets/gerak_pesan.dart` | Tahap lompat & mekar, atau tumbuh dari kapsul judul, yang bisa disela; letak & ukuran kapsul, dan waktu tampil yang berhenti selama ditekan (Iterasi 9) | Cherish |
| `KartuMaskot`, `KerangkaPesan` | `shared/widgets/kartu_maskot.dart` | Bahan pesan maskot dan isi kartu yang terbuka di bawah kapsulnya (Iterasi 9) | Cherish |
| `LuarKartu` | `shared/widgets/luar_kartu.dart` | Area di luar kartu maskot yang terbuka: ketukannya hanya menutup kartu, geserannya menutup kartu sambil menggulir halaman (Iterasi 9) | Cherish |
| `LingkupPintasan` | `shared/widgets/lingkup_pintasan.dart` | Menyediakan pintasan sebuah halaman untuk maskotnya dan memeriksa apakah ada yang perlu disampaikan sendiri (Iterasi 9) | Justin |
| `PintasanMaskot`, `jalankanTujuan` | `features/maskot/pintasan_maskot.dart`, `jalankan_pintasan.dart` | Satu kalimat dan paling banyak tiga aksi untuk setiap layar sebagai fungsi murni, dan tempat tujuannya (Iterasi 9) | Ethan |
| `FaktaMaskot`, `KocokanFakta` | `features/maskot/fakta_maskot.dart` | 24 fakta singkat dan pemilih acak tanpa pengulangan (Iterasi 9) | Ethan |
| `JadwalFakta` | `features/maskot/jadwal_fakta.dart` | Menentukan kapan fakta acak disampaikan saat layarnya didiamkan (Iterasi 9) | Justin |
| `KenalanMaskot`, `BarisKenalanMaskot` | `features/maskot/kenalan_sheet.dart` | Sheet yang memperagakan cara memakai maskot, dan baris pembukanya di Bantuan & FAQ (Iterasi 9) | Cherish |
| `SembunyikanMaskot` | `shared/widgets/sembunyikan_maskot.dart` | Penanda Drawer & tur, agar maskot di halaman diam atau disembunyikan selama keduanya terbuka (Iterasi 9) | Cherish |
| `snackBarUrungkan` | `shared/widgets/snack_bar_urungkan.dart` | Satu-satunya pembuat SnackBar bertombol **Urungkan** (Iterasi 9) | Ethan |
| `LingkaranTema` | `features/pengaturan/widgets/lingkaran_tema.dart` | Tema baru membesar sebagai lingkaran dari titik sentuh (Iterasi 9) | Cherish |
| `KolomBergoyang` | `shared/widgets/kolom_bergoyang.dart` | Goyangan singkat untuk isian yang ditolak, lencana yang belum didapat, batas kuota, dan tombol Lanjut tur (Iterasi 9) | Richie |
| `IsiTombolProses` | `shared/widgets/spinner_tombol.dart` | Label tombol yang berganti halus menjadi spinner (Iterasi 9) | Richie |
| `tampilkanDialog` | `shared/widgets/dialog_sirkel.dart` | Satu pintu dialog: latar meredup dan mengabur bertahap, dialog kaca memudar masuk sambil membesar dengan satu pantulan (Iterasi 9) | Richie |
| `DialogProses` | `shared/widgets/dialog_proses.dart` | Dialog proses singkat: cincin berputar dan teksnya di tengah kartu selebar isinya (Iterasi 9) | Cherish |
| `AngkaBerjalan` | `shared/widgets/angka_berjalan.dart` | Angka yang berhitung ke nilainya dengan kolom digit yang bergulir; lebar digit tetap dan pembaca layar langsung membaca nilai akhir (Iterasi 9) | Richie |
| `UkuranHalus` | `shared/widgets/ukuran_halus.dart` | Ukuran isi yang berubah halus (pengganti `AnimatedSize`); langsung ke ukuran akhir bila animasi dimatikan (Iterasi 9) | Justin |
| `BannerKabar` | `features/notifikasi/widgets/banner_kabar.dart` | Antrean semua pesan maskot: kabar baru, konfirmasi singkat, panel pintasan, dan sapaan; juga tombol kembali yang menutup kartunya dulu. Dipasang lewat `MaterialApp.builder` (Iterasi 9) | Cherish |
| `PesanSingkat` | `data/models/pesan_singkat.dart` | Dua baris pendek setiap notifikasi untuk pesan maskot: inti (maks 26 huruf) dan tentang apa (Iterasi 9) | Ethan |
| `KeAtas` | `features/shell/ke_atas.dart` | Menggulir halaman tab ke puncak saat tab yang sedang terbuka diketuk (Iterasi 9) | Cherish |
| `PemantauInfo`, `KapsulInfo` | `features/shell/kapsul_info.dart` | Info singkat di atas kapsul tab: menghitung isinya dari provider dan jam, dan menggambar kapsul kacanya yang melebur menjadi lingkaran saat digulir (Iterasi 9) | Cherish |
| `InfoSingkat`, `pilihInfoSingkat` | `features/shell/info_singkat.dart` | Pemilihan satu info menurut urutan prioritas dan tab aktif, sebagai fungsi murni (Iterasi 9) | Ethan |
| `infoPengajuanMentor`, `infoLencana` | `features/profil/info_profil.dart` | Kandidat info singkat dari pengajuan mentor dan lencana (Iterasi 9) | Richie |
| `CentangWajib`, `TeksGalat` | `shared/widgets/centang_wajib.dart`, `teks_galat.dart` | Baris persetujuan wajib dengan galat; teks galat untuk bagian selain kolom + `gulirKeGalatPertama` (Iterasi 9) | Richie |
| `SliverDaftarKartu` | `shared/widgets/sliver_daftar_kartu.dart` | Daftar kartu: tinggi mengikuti isi di 1 kolom, sama tinggi di grid (Iterasi 9) | Justin |
| `ChipMenu`, `MenuPilihan` | `features/jelajah/menu_pilihan.dart` | Chip/tombol pembuka menu pilihan tunggal bertombol radio (Iterasi 9) | Justin |
| `AjakanSesiCard`, `AjakanPenilaianCard`, `LanjutBacaCard` | `features/beranda/widgets/ajakan_sesi_card.dart`, `ajakan_penilaian_card.dart`, `lanjut_baca_card.dart` | Kartu Beranda: ajakan saat jadwal kosong, penilaian sesi selesai dengan bintang langsung, dan lanjutkan bacaan materi terakhir (Iterasi 9) | Cherish |
| `PemantauLencana` | `features/profil/pemantau_lencana.dart` | Satu tempat pemeriksaan lencana baru (mendengarkan Auth, Sirkel, Materi) yang menambah kabar "Lencana baru" (Iterasi 9) | Richie |
| `AppHaptik`, `salinKeClipboard` | `core/constants/app_haptik.dart`, `features/sirkel/ajak_teman.dart` | Satu pintu getar halus (`ringan`, `berhasil`) dan satu pintu Clipboard (Ajak teman, Salin tautan sesi) (Iterasi 9) | Justin |
| `Suara`, `NadaSuara` | `core/utils/suara.dart` | Satu pintu suara pendek: kapan berbunyi, kapan diam, dan satu `MethodChannel` ke `SoundPool` di `MainActivity.kt` (Iterasi 9) | Justin |
| `PilihAvatarSheet`, `ubahAvatar` | `features/profil/widgets/pilih_avatar_sheet.dart` | Memilih avatar dengan pratinjau, dari Profil, Ubah profil, dan tawaran maskot untuk akun baru (Iterasi 9) | Richie |
| `TautanAkun` | `features/auth/widgets/tautan_akun.dart` | Tautan Daftar/Masuk di dalam kartu form (Iterasi 9) | Richie |
| `showTemaSheet`, `showGerakSheet`, `showPengingatSheet` | `features/pengaturan/widgets/pengaturan_sheet.dart` | Sheet pilihan dari baris Pengaturan; pilihannya langsung berlaku (Iterasi 9) | Cherish |

Navigasi utama memakai ikon outlined untuk tab yang tidak terpilih dan ikon terisi untuk tab terpilih, di atas indikator pil kaca berwarna primaryContainer.

Penerapan di layar inti:

| Layar | Tampilan |
|---|---|
| **Beranda** | Avatar bercincin progres lencana terdekat; kartu sorotan sesi berikutnya (pil waktu kuning, cincin hitung mundur yang makin penuh saat sesi makin dekat, wajah anggota "Kamu + N teman"); dua ubin **Materi tuntas** (ketuk → tab Materi) dan **Lencana berikutnya** dengan bar progres "Tinggal N lagi!" (ketuk → tab Profil) |
| **Jelajah** | Judul + subjudul, kolom cari pil dan tombol filter bulat dengan badge jumlah filter aktif, baris "N sirkel" + menu urutan; `SirkelCard` dengan pil mode & lokasi di sampul, pil merah "Sisa N kursi" bila sisa ≤ 2, dan bar keterisian kursi |
| **Detail Sirkel** | Isi berupa lembar yang menumpuk di atas sampul; sampulnya penuh sampai ke balik status bar di HP; bagian anggota memakai `LingkaranKursi`; kartu mentor dengan label Terverifikasi; jadwal & lokasi sebagai dua ubin; dialog gabung berisi `LingkaranKursi` + konfeti |
| **Materi** | Kartu materi dengan bar progres baca dan label Selesai dibaca berlatar kuning; Detail Materi dengan cincin "N/M bagian" dan daftar isi bercentang bulat; Pembaca dengan bilah progres dan thumbnail berbingkai |
| **Profil** | Avatar dalam cincin bersegmen (satu ruas per lencana didapat, warna bergiliran seperti logo), tiga ubin (sirkel diikuti, jam belajar, materi disimpan), lencana bulat (belum didapat = cincin progres "nilai/target"), kartu sorotan ajakan mentor atau status mentor |

Penerapan di layar pendukung:

| Layar | Tampilan |
|---|---|
| **Splash, Onboarding, Masuk & Daftar** | `LogoSirkel` yang tergambar di atas latar primary lalu berubah menjadi maskot, wordmark "Sirkel" tebal, pil SDG 4; onboarding potret rata kiri dengan judul besar dan deskripsi paling banyak tiga baris; maskot + wordmark di atas form Masuk dan di panel kiri layar lebar, maskot di samping judul Daftar |
| **Ketentuan & tur** | Delapan poin ketentuan bernomor dalam satu kartu bergrup; kartu sambutan & ringkasan tur bersudut 28 dengan maskot (logo kecil bila maskot dimatikan), garis sorotan kuning, lubang sorotan mengikuti bentuk elemen (kartu bersudut, kolom cari/tombol/tab berbentuk pil) |
| **Pengajuan mentor & Simpanan** | Indikator tahap "1 / 2"; setiap bagian form dalam kartu; daftar syarat bercentang bulat; manfaat mentor berikon dalam lingkaran kuning lembut; keadaan kosong Simpanan berikon per tab |
| **Drawer, Notifikasi, Sirkel Saya** | Kepala Drawer berisi logo, avatar, prodi · semester; ikon notifikasi dalam lingkaran berwarna per kategori; `SesiCard` dengan blok tanggal besar (kuning bila hari ini), pil mode & lokasi, wajah mentor & anggota; tab Sirkel Saya dalam wadah pil (tinggi tab 48) |
| **Penilaian, Pengaturan, Bantuan, Tentang** | Bintang penilaian membesar dengan kurva pegas + label nilai; pengaturan, FAQ, dan info Tentang dalam kartu bergrup; Tentang memakai `LogoSirkel` |
| **Filter, profil mentor, laporan, denah** | Badge jumlah filter aktif di judul sheet Filter (sama dengan badge tombol filter); avatar mentor dalam cincin rating ÷ 5 (tanpa cincin bila belum ada ulasan), tiga ubin angka, ulasan dalam kartu; alasan laporan dalam kartu bergrup; pin ruang tujuan denah berwarna kuning; `InfoRow` berikon dalam lingkaran; ikon simpan memantul sekali |
| **Buat Sirkel** | Form dalam lima kartu bagian (mata kuliah & judul, isi sesi, mode & tempat, jadwal, kuota) di bawah pratinjau `SirkelCard`; sampul terpilih berbingkai dengan centang yang muncul memantul; dialog Khusus mentor & Sedang ditinjau berikon dalam lingkaran |

## ✨ Fitur

### Akun & data akademik
| Fitur | Keterangan |
|---|---|
| **Splash & Onboarding** | Splash 3,6 detik yang bisa dilewati dengan satu ketukan, setiap langkah ceritanya berbunyi (lihat [Suara](#suara)); tiga halaman pengenalan bergambar, ilustrasi bergeser sedikit lebih lambat dari teks (parallax ringan), tombol Lewati, tata letak landscape |
| **Masuk** | Hanya akun terdaftar yang bisa masuk; pesan "Email belum terdaftar"/"Kata sandi salah" tampil di kolomnya, spinner di tombol selama proses, sheet **Lupa kata sandi**, tautan **Daftar** di dalam kartu form, di bawah tombolnya |
| **Daftar dengan NIM** | Nama, **NIM 9 digit** mahasiswa S1 (dicek ke data akademik, hanya angka; keterangan di bawah kolom), email kampus `.ac.id`, kata sandi dengan **indikator kekuatan**, persetujuan dengan tautan **ketentuan penggunaan**. NIM dan email yang sudah terdaftar ditolak. Begitu NIM dikenali muncul kartu "Prodi · Angkatan · Semester N · N mata kuliah KRS"; semester berjalan 9–14 tampil "Tingkat akhir". Semua akun mulai sebagai peserta |
| **Ketentuan penggunaan** | Halaman 8 poin singkat berikon (Sirkel untuk mahasiswa S1, data akademik, sirkel gratis, etika, sesi offline di kampus, laporan, privasi, penonaktifan akun). Dibuka dari tautan di Daftar (tombol **Saya mengerti** sekaligus mencentang persetujuan) atau dari Tentang |
| **Tur pengenalan** | Akun baru langsung mendapat kartu sambutan (ilustrasi + apa itu Sirkel + **Mulai tur**), lalu tur 8 langkah yang menyorot elemen penting. Setiap langkah berisi judul dan satu kalimat manfaat; langkah tab navigasi meminta "Ketuk tab Jelajah/Materi/Profil" (mengetuknya memang memindah tab), langkah lain memakai tombol **Lanjut** dan tab tidak pernah berpindah sendiri; elemen yang disorot melakukan aksinya atau menjelaskan bahwa ia bisa dicoba setelah tur; indikator titik dengan label pembaca layar "Langkah 2 dari 8"; tombol **Lewati** di setiap kartu dan **Kembali** mulai langkah 2; sorotan berdenyut dua kali lalu diam, kecuali di langkah tab yang berdenyut sampai tabnya diketuk. Penutup berupa kartu ringkasan 3 poin + **Mulai belajar**. Bisa diputar lagi dari Drawer → Panduan aplikasi → Tur interaktif |
| **Panduan pengguna** | Halaman 5 langkah bergambar (route `/panduan`): Kenali Sirkel, Cari & gabung sirkel, Ikuti jadwal & lihat denah, Baca materi, Jadi mentor. Gambar memakai cuplikan komponen asli (kartu sirkel, kartu sesi, kartu materi, label Terverifikasi); **Coba sekarang** membuka layar terkait. Dibuka dari Drawer → Panduan aplikasi → Panduan bergambar, Bantuan & FAQ, atau kartu "Baru di Sirkel?" di Beranda (akun baru setelah tur, bisa ditutup) |
| **Avatar** | Sheet **Pilih avatar** berisi 12 avatar hewan, foto asal akunnya (bila ada), dan inisial nama, dengan pratinjau besar; berubah di semua layar setelah **Simpan**. Dibuka dari avatar di Profil, dari Ubah profil, atau dari tawaran maskot untuk akun baru setelah turnya selesai |
| **Ubah profil** | Nama dan avatar bisa diubah; email, NIM, prodi, dan angkatan hanya-baca; **Ubah kata sandi** (sandi lama, sandi baru + indikator, konfirmasi) |
| **Dua panel** | Di layar lebar (≥ 840 px) Masuk dan Daftar tampil berdampingan dengan panel identitas aplikasi |

### Jelajah & sirkel per tanggal
| Fitur | Keterangan |
|---|---|
| **Sirkel per tanggal** | Satu sirkel = satu sesi pada tanggal & jam tertentu (60/90/120 menit), online atau offline (ruang kampus). Jadwalnya tersebar 1–42 hari ke depan, paling rapat di minggu pertama |
| **Sirkel semester 1–8** | Setiap prodi × semester 1–8 punya minimal 2 sirkel mendatang yang masih ada kursi, termasuk Kerja Praktik (semester 7) dan Skripsi (semester 8). Mentor sudah lulus mata kuliah yang dipandu: semester berjalannya lebih tinggi dan nilainya A/A-; mata kuliah semester 7–8 dipandu mentor angkatan 2022. Tidak ada mentor dengan dua sesi yang tumpang tindih |
| **Jelajah** | Pencarian langsung, chip cepat **KRS saya**, **Mode** (Semua/Online/Offline), dan **Waktu** (Kapan saja/Hari ini/Minggu ini/tanggal dari Filter) dalam satu baris yang bisa digeser, filter mata kuliah sebagai chip yang bisa dihapus (dari Filter atau dari kartu **Mata kuliahmu** di Beranda), jumlah hasil, **riwayat 5 pencarian terakhir**; sirkel yang sudah selesai tidak tampil |
| **Keadaan kosong** | Selalu dengan aksi lanjutan: mata kuliah tanpa sirkel → **Lihat semua sirkel** (+ **Buat sirkel** untuk mentor mata kuliah itu atau **Jadi mentor** untuk peserta yang lolos syarat); pilihan waktu → **Lihat semua tanggal**; kata kunci/filter → **Atur ulang filter** |
| **Filter** | Urutkan (paling sesuai, jadwal terdekat, kursi terbanyak, rating mentor), mata kuliah ringkas ("+N lainnya"), mode belajar, tanggal (DatePicker), jam mulai 07.00–21.00 (RangeSlider), hanya yang masih ada kursi (Switch); tombol menampilkan jumlah hasil |
| **Kartu seragam** | `SirkelCard`, `SesiCard`, kartu sesi Beranda, dan `MateriCard` memakai hierarki yang sama: MATA KULIAH → judul → avatar + nama mentor → waktu/lokasi. Anggota tampil maksimal 3 avatar + "+N", kursi ditulis "Sisa N kursi" atau label **Penuh** |
| **Gabung & keluar** | Gabung ditolak bila penuh, sesi sudah dimulai, atau waktunya **bentrok** dengan sirkel yang diikuti (dialog "Jadwal bentrok"); dialog "Kamu resmi gabung!"; keluar sirkel dengan konfirmasi |

### Detail Sirkel & denah
| Fitur | Keterangan |
|---|---|
| **Detail Sirkel** | AppBar yang menciut: sampul besar saat dibuka, judul sirkel tampil di AppBar saat digulir. Label mode & level, kartu mentor **"Terverifikasi · Nilai A Kalkulus I"** dan rating dari ulasan, jadwal lengkap + keterangan relatif ("3 hari lagi", "Sedang berlangsung"), lokasi, anggota (tanpa mentor), simpan, menu ⋮ **Laporkan sirkel** |
| **Profil mentor** | Mata kuliah terverifikasi + nilai (chip ringkas "+N lainnya"), sesi dipandu, rating, dan ulasan peserta |
| **Denah lokasi** | Untuk sesi offline: denah Gedung Utama per lantai (TabBar), ruang tujuan disorot, titik "Kamu di sini", rute putus-putus, petunjuk singkat. Denahnya diam: setiap lantai sebesar mungkin dan tepat di tengah ruangnya, tulisannya terbaca tanpa diperbesar |

### Jadwal & Sirkel Saya
| Fitur | Keterangan |
|---|---|
| **Beranda** | Sapaan, kartu sesi terdekat yang membuka Detail sirkelnya saat diketuk, deretan **Mata kuliahmu dari KRS** yang bisa digeser sampai ke tepi layar (keterangan "KRS 2026/2027 Ganjil", bisa dipilih yang tampil; setiap kartu menampilkan "N sirkel · M materi"; ketuk untuk sheet **Lihat sirkel (N)** / **Lihat materi**, atau bila keduanya kosong **Jelajahi sirkel lain** + aksi sesuai peran), rekomendasi sirkel sesuai KRS (kosong → **Lihat semua sirkel**), lonceng dengan badge belum dibaca |
| **Sirkel Saya** | TabBar **Jadwal** (strip tanggal per minggu, selalu satu tanggal terpilih, tombol "Sesi berikutnya" bila kosong), **Diikuti** (termasuk "Kamu mentor"), dan **Riwayat** (sesi selesai dengan Beri nilai atau nilai yang diberikan). Tab kosong memberi aksi lanjutan: **Cari sirkel** (ke Jelajah) atau **Lihat jadwal** (Riwayat kosong, jadwal ada) |
| **Aksi sesi** | Sesi online: "Masuk sesi" aktif 15 menit sebelum mulai sampai selesai, selain itu "Detail sesi"; sesi offline: **Lihat denah**. Aksi sama di kartu Beranda, Sirkel Saya, dan sheet detail sesi |
| **Detail sesi** | Waktu, lokasi, mentor, salin tautan rapat (online), tombol ke Detail Sirkel |
| **Penilaian mentor** | 5 bintang (wajib) dan komentar opsional; ulasan langsung masuk ke profil mentor |

### Mentor
| Fitur | Keterangan |
|---|---|
| **Pengajuan mentor** | Ketiga syaratnya (semester ≥ 3, IPK ≥ 3,00, dan minimal satu nilai A- ke atas) diperiksa saat halamannya dibuka. Bila ada yang kurang, langsung tampil **Belum memenuhi syarat** berisi nilai saat ini dan batasnya di setiap baris, tanpa formulir. Bila lolos: halaman 2 tahap. Tahap 1: ringkasan akademik (hanya-baca), hari & jam ketersediaan, mode, alasan (30–300 karakter), unggah transkrip, persetujuan → verifikasi data. Tahap 2: pilih mata kuliah bernilai minimal A-, syarat & ketentuan, manfaat mentor → "Ajukan N mata kuliah" |
| **Buat Sirkel** | **Khusus mentor terverifikasi.** Dibuka dari tombol mengambang **Buat sirkel** di kanan bawah Jelajah (semua ukuran layar). Pratinjau kartu langsung (ketuk untuk memilih sampul), mata kuliah terverifikasi, judul, deskripsi (20–200 karakter), mode, lokasi (platform online atau ruang kampus), tanggal (besok s.d. 60 hari), jam mulai 24 jam, durasi, kuota 2–50 (slider dan tombol −/+), validasi bentrok dengan jadwal mentor |
| **Kelola mata kuliah** | Tombol **Kelola mata kuliah** di Profil mentor membuka halaman pengajuan mode kelola (tanpa tahap 1): daftar mata kuliah yang dibimbing (Terverifikasi + **Lepas**, atau Sedang ditinjau) dan mata kuliah yang bisa ditambahkan → "Ajukan N mata kuliah". Tambahan ditinjau 30 detik lalu terverifikasi (notifikasi). Mata kuliah yang masih punya sirkel mendatang tidak bisa dilepas (dialog **Mengerti**); yang dilepas tidak lagi tampil di Buat Sirkel dan profil mentor, dan boleh diajukan lagi |
| **Manfaat mentor** | Kartu khusus mentor di Profil: sesi dipandu, jam membimbing, rating, dan progres **Sertifikat Mentor Sebaya** (minimal 10 jam) dengan pratinjau & unduh (simulasi) |

```mermaid
flowchart LR
    P[Peserta] -->|Jadi mentor di Profil<br/>atau ketuk Buat sirkel| S{Semester ≥ 3,<br/>IPK ≥ 3,00,<br/>ada nilai A-?}
    S -->|belum| H[Belum memenuhi syarat:<br/>nilai saat ini & batasnya]
    S -->|ya| D[Tahap 1: data &<br/>verifikasi akademik]
    D --> F[Tahap 2: pilih mata kuliah<br/>bernilai minimal A-]
    F -->|Ajukan| M[Sedang ditinjau]
    M -->|disetujui otomatis<br/>setelah 30 detik| T[Mentor terverifikasi]
    T -->|hanya mata kuliah<br/>yang diverifikasi| B[Buat Sirkel]
```

| Status | Saat mengetuk "Buat sirkel" |
|---|---|
| Peserta | Dialog "Khusus mentor" dengan tombol **Ajukan jadi mentor** yang membuka halaman pengajuan |
| Sedang ditinjau | Dialog "Pengajuan sedang ditinjau"; form tidak terbuka |
| Mentor | Form Buat Sirkel terbuka, pilihan mata kuliah hanya yang terverifikasi |

### Materi
| Fitur | Keterangan |
|---|---|
| **Ruang Materi** | Materi asli untuk 93 mata kuliah bersirkel semester 1–8 (satu materi per mata kuliah); chip **Semua** dan **KRS saya**, lalu **DropdownMenu Mata kuliah** yang bisa diketik untuk mencari (hanya satu filter aktif); penanda tersimpan (kanan atas sampul) dan **Selesai dibaca** (kiri atas sampul; baris info berganti dari waktu baca menjadi jumlah halaman) di kartu. Saat keyboard terbuka, kolom dropdown digulir ke atas dan menu selalu di atas keyboard. KRS tanpa materi menampilkan aksi **Lihat semua materi** |
| **Detail Materi** | MATA KULIAH → judul → semester, format, halaman, waktu baca → daftar isi dari bagian materi (centang hanya untuk bagian yang sudah dibuka, tanpa bergantung urutannya); simpan di AppBar; tombol **Mulai baca** / **Lanjut baca (Bagian N)**; setelah selesai: label **Selesai dibaca**, semua bagian bercentang, tombol **Baca lagi** (mulai Bagian 1) |
| **Pembaca materi** | Isi per bagian (paragraf, rumus, contoh soal, kode, tabel) yang digeser, thumbnail bagian (CarouselView), bilah progres, ringkasan di bagian terakhir. Progresnya adalah kumpulan bagian yang sudah dibuka: selama ada yang dilompati, tombol di bagian terakhir berbunyi **Baca yang terlewat** dan menuju bagian itu; setelah semuanya dibuka menjadi **Selesai**, yang menandai materinya selesai dibaca dan membuka sheet **Materi tuntas!** (jumlah bagian, menit baca, total materi tuntas) dengan pilihan **Cari sirkel** + nama mata kuliah (tab Jelajah terfilter; **Jelajahi sirkel** bila belum ada sirkel mendatang) atau **Kembali ke materi** |

### Profil & progres
| Fitur | Keterangan |
|---|---|
| **Profil** | Avatar (inisial untuk akun baru) dalam cincin lencana, prodi · semester, label peran (Peserta, Sedang ditinjau, Mentor), statistik (sirkel diikuti, jam belajar, materi disimpan), ubah profil, kartu **Jadi mentor** untuk peserta atau kartu status mentor dengan **Kelola mata kuliah**, keluar akun |
| **Lencana dinamis** | 6 lencana dengan syarat yang dihitung dari aktivitas, progres "3/4", urutan otomatis, sheet detail; jumlah kolom mengikuti lebar layar (3–6) |
| **Simpanan** | TabBar Sirkel & Materi (terakhir disimpan di atas); **geser untuk hapus** dengan **Urungkan** ke posisi semula; tab kosong → **Jelajahi sirkel** atau **Lihat materi** |

### Notifikasi & pengaturan
| Fitur | Keterangan |
|---|---|
| **Notifikasi otomatis** | Pengingat sesi terdekat, kabar gabung, sirkel diterbitkan, pengajuan dan persetujuan mentor, laporan diterima; **filter kategori** (Semua, Sesi, Sirkel, Akun) dengan badge angka, **Tandai semua dibaca**, dan **geser untuk tandai dibaca**; kosong → **Jelajahi sirkel**, kategori kosong → **Lihat semua notifikasi** |
| **Pengaturan** | Tiga kartu dalam satu layar. **Tampilan**: baris **Tema** (Terang, Gelap, Ikuti sistem) dan **Gerak dan kaca** (Selalu tampil, Ikuti sistem, Kurangi, serta sakelar **Kurangi transparansi**). **Maskot**: sakelar **Tampilkan maskot**, **Sapaan dan fakta acak**, dan **Suara**. **Notifikasi**: baris **Pengingat sesi** (nyala/mati dan 5–60 menit sebelum sesi). Baris yang punya beberapa pilihan menulis nilainya dan membuka sheet; pilihannya langsung berlaku tanpa tombol simpan |
| **Bantuan & Tentang** | Panduan pengguna baru, **Kenalan dengan maskot**, dan pertanyaan umum yang bisa dibuka satu per satu (termasuk pemakaian oleh mahasiswa S2/S3: saat ini khusus S1); informasi aplikasi (untuk mahasiswa S1), SDG 4, dan tim |

### Navigasi
| Fitur | Keterangan |
|---|---|
| **Navigasi adaptif** | `NavigationBar` di HP, `NavigationRail` di tablet & desktop; tombol Buat sirkel hanya untuk mentor |
| **Drawer** | Kepala akun dengan label peran, Sirkel saya, Simpanan, Pengaturan, Panduan aplikasi (sheet: Tur interaktif atau Panduan bergambar), Bantuan & FAQ, Tentang, Keluar |
| **TabBar** | Sirkel Saya (Jadwal · Diikuti · Riwayat), Simpanan (Sirkel · Materi), Denah (per lantai) |

### Tampilan, keyboard & tema gelap
| Fitur | Keterangan |
|---|---|
| **Tampilan seragam** | Widget bersama untuk label status (`LabelStatus`: Penuh, Selesai, Sedang berlangsung, Terverifikasi, Sedang ditinjau, Dibatalkan), bar aksi bawah (`BarAksiBawah`), tombol aksi sesi (`TombolAksiSesi`), kolom isian berikon (`AppTextField`), dan keadaan kosong (`EmptyState`); format tanggal & jam dari satu sumber (`waktu_data.dart`); setiap halaman berjudul |
| **Aman keyboard** | Sheet berisi kolom memakai `showSheetForm`/`SheetFormBody`, sehingga kolom yang difokuskan tetap terlihat di atas keyboard, juga di HP landscape; ketuk area kosong menutup keyboard |
| **Tema gelap** | `AppTheme.dark()` dengan seed yang sama dan `WarnaSirkel` versi gelap; ilustrasi PNG (onboarding, Panduan bergambar, kartu sambutan tur) diberi bingkai dari colorScheme (`BingkaiIlustrasi`) agar tidak terlalu kontras, sedangkan ilustrasi yang digambar dari kode (`IlustrasiKursi`, `LingkaranKursi`, `LogoSirkel`) langsung mengikuti warna tema |

### Detail interaksi & animasi

Setiap kali pengguna mengubah pilihan, tampilan memberi umpan balik gerak yang halus. Semua durasi dan kurva diambil dari `AppMotion` dan menjadi 0 ms pada mode **Kurangi** di Pengaturan → **Gerak dan kaca** (atau **Ikuti sistem** saat animasi HP dimatikan).

| Layar | Umpan balik |
|---|---|
| Jelajah & Detail Sirkel | Kartu membesar menjadi Detail, judul memudar masuk ke AppBar saat digulir, "Sisa N kursi" berhitung turun saat gabung, avatar muncul/menghilang di baris anggota, ikon simpan berganti dan berdenyut, hasil pencarian memudar masuk |
| Sirkel Saya & Notifikasi | Pil tanggal meluncur ke tanggal terpilih, daftar sesi dan strip minggu bergeser sesuai arah, bintang penilaian terisi berurutan, notifikasi yang dibaca memudar |
| Akun & Profil | Bilah kekuatan sandi memanjang dan berganti warna, kartu data akademik muncul saat NIM dikenali, angka statistik berhitung naik, label tombol "Ajukan N mata kuliah" berganti |
| Buat Sirkel & Materi | Pratinjau kartu berubah sesuai isian (sampul, mata kuliah, judul, mode, tanggal, jam, kuota), angka kuota bergeser, kartu materi membesar menjadi Detail Materi, nomor daftar isi berganti centang |

### Gerak & rasa

Gerak terjadi sebagai jawaban atas sentuhan dan guliran, atau sekali saat isi tampil, lalu diam. Beberapa latar dan ilustrasi juga bergerak pelan saat layar diam (lihat [Gerak diam](#gerak-diam)). Pengaturan → **Gerak dan kaca** mengatur semuanya sekaligus:

| Pilihan | Arti |
|---|---|
| **Selalu tampil** (bawaan) | Gerak berjalan walau animasi di HP dimatikan |
| **Ikuti sistem** | Mengikuti pengaturan animasi HP |
| **Kurangi** | Tanpa geser dan pantul; semua langsung berada di keadaan akhir |

`GerakAplikasi` (di `MaterialApp.builder`) menimpa `MediaQuery.disableAnimations`, dan `BindingSirkel` menimpa nilai yang sama untuk `AnimationController`.

| Bagian | Perilaku |
|---|---|
| **Pindah halaman** | Halaman baru meluncur dari kanan dan halaman lama bergeser pelan; geser dari tepi kiri untuk kembali (kecuali halaman pertama dan halaman yang sedang melarang kembali) |
| **Gulir & tekan** | Daftar memantul di ujungnya. Semua yang bisa diketuk mengecil saat ditekan dan membal sekali saat dilepas, tanpa efek riak; bila jari berubah menjadi menggulir, ukurannya kembali tanpa pantulan |
| **Pegas** | `AppMotion.membal` merancang pantulan dari puncaknya: kartu 1,015, tombol & chip 1,04, ikon 1,05, ikon tab 1,07; satu lonjakan, lalu diam dalam ±0,4 detik. Yang memantul hanya skala, posisi, dan bentuk; teks dan opasitas tidak |
| **Reaksi gulir** | Kartu di Jelajah, rekomendasi Beranda, Ruang materi, dan Simpanan membesar 0,94 → 1 dalam 80 px dari tepi layar; sampulnya bergeser paling jauh 10 px di dalam bingkainya |
| **Tombol proses** | Gabung sirkel, Masuk, Buat akun, Kirim data, Ajukan, dan Terbitkan menyusut menjadi lingkaran selama proses, lalu bercentang. Isian yang salah tidak mengubah bentuk tombol |
| **Bar mengambang** | Tidak ada bar selebar layar. Setelah digulir, tombol & kapsul judul mengambang sendiri-sendiri, dan isi halaman larut ke dalam latarnya di balik keduanya. Halaman yang punya kolom cari, filter, atau TabBar menempel (Jelajah, Ruang materi, Sirkel saya, Simpanan) kepalanya menyatu dengan halaman: kolomnya tampak sama sebelum & sesudah digulir, dan isinya larut sebelum sampai ke sana. Judul ringkas & tombolnya tetap kapsul dan kaca yang sama dengan halaman lain, dan tidak menyentuh kolom di bawahnya. Bar aksi bawah berupa kapsul sejauh kapsul tab dari tepi layar (lihat [Bahan kaca & gerak khas](#bahan-kaca--gerak-khas)) |
| **Navigasi & pindah tab** | Bar navigasi berupa kapsul kaca yang mengambang; penandanya kaca biru muda. Selama meluncur ke tab yang dipilih warnanya menipis dan ikon di baliknya membesar seperti di balik lensa, lalu menebal lagi saat mendarat. Penandanya bisa diseret dengan jari dan mendarat di tab terdekat, dengan satu getar halus setiap melewati tab. Kapsul mengecil saat isi digulir ke bawah dan penuh lagi saat digulir ke atas; tab baru memudar masuk, ikonnya terisi dari bawah sambil membal, dan ponsel bergetar halus. Mengetuk tab yang sedang terbuka (juga di rail) menggulir halamannya ke puncak, paling lama 520 ms: saringan dan isiannya tetap, sentuhan menghentikannya, dan di puncak tidak terjadi apa-apa. Tab lain dibuka di posisi gulir terakhirnya |
| **Info singkat** | Di ponsel, satu kapsul kecil di atas kapsul tab menampilkan hal terdekat; saat kapsul tab mengecil ia melebur menjadi lingkaran di kanannya (lihat [Info singkat](#info-singkat)) |
| **Judul besar** | Semua halaman kecuali Splash, Onboarding, Masuk, Daftar, Detail sirkel, Detail materi, Pembaca, dan Denah: saat digulir judul besar menghilang dan judul ringkasnya membal keluar di kapsul kaca di tengah atas; saat ditarik ia sedikit membesar. Beranda memakai sapaan + nama yang berganti avatar kecil + "Beranda". Kolom cari & chip Jelajah, filter Ruang materi, serta TabBar Sirkel saya & Simpanan menempel di bawahnya, dan judul ringkasnya memakai kapsul yang sama. Pembaca layar selalu menemukan satu judul |
| **Tarik untuk menyegarkan** | Jelajah, Beranda, dan Notifikasi: daftar yang ditarik ke bawah membaca ulang data di memori dan memeriksa kabar baru (simulasi). Cincin logo terisi sesuai jauhnya tarikan |
| **Tekan-lama kartu** | `SirkelCard` dan `MateriCard` membuka menu konteks: Buka, Simpan/Hapus dari simpanan, Ajak teman (sirkel) atau Lanjut baca (materi yang sudah mulai dibaca). Pada mode Kurangi menu tampil sebagai bottom sheet. Semua aksinya juga ada di halaman Detail |
| **Momen berhasil** | Pengajuan mentor dikirim dan sirkel terbit: centang tergambar di tombolnya (±260 ms) disertai getar (sirkel terbit: juga suara), lalu halaman berpindah. Pada mode Kurangi tanpa centangnya |
| **Layar kosong** | Kursi ilustrasi masuk satu per satu dengan pantulan, teks dan tombol menyusul, lalu ilustrasinya mengapung pelan |
| **Dialog & sheet** | Dialog, sheet, dan menu berbahan kaca. Dialog memudar masuk sambil membesar dengan satu pantulan (Keluar: tanpa pantulan); sheet masuk melambat dan keluar lebih cepat, dan isinya masuk bertahap |
| **Onboarding & Splash** | Di Splash logo berubah menjadi maskot, tiga avatar duduk di celah cincinnya, lalu logonya terbang ke rumah maskot di kiri atas sementara Onboarding memudar masuk; ilustrasi dan teks onboarding mengikuti geseran jari |
| **Masuk & Profil** | Kolom email/sandi yang ditolak bergoyang singkat; ikon kolom membal saat difokuskan; angka statistik dan jumlah lencana berhitung ke nilainya |
| **Pengajuan mentor** | Pindah tahap bergeser mendatar searah: maju dari kanan |
| **Denah** | Pin ruang tujuan jatuh sekali disertai getar halus; pindah lantai bergeser searah |
| **Pembaca materi** | Judul & tombol di atas dan bar bawah menyingkir saat dibaca ke bawah, lalu kembali saat digulir ke atas sedikit atau sampai di ujung; bilah progres selalu terlihat. Bar tetap tampil bila animasi dimatikan atau pembaca layar aktif |
| **Detail materi** | Pratinjau melar saat ditarik dan bergerak lebih pelan daripada isi saat digulir, dan judul halamannya mendapat kapsul kaca. Daftar isi masuk bertahap |
| **Buat sirkel** | Teks, sampul, dan pil mode di kartu pratinjau berganti dengan pudar silang mengikuti isian; angka kuota bergulir sesuai arah dan bergoyang kecil di batasnya |
| **Ganti tema** | Tema baru membesar sebagai lingkaran dari titik yang disentuh (460 ms) |

#### Gerak diam

`GerakDiam` adalah satu-satunya gerak yang berulang selain denyut tur, paling banyak dua per layar, ditambah "z" maskot selama ia tidur, dan tidak pernah di isi daftar.

| Ragam | Gerak | Dipakai di |
|---|---|---|
| **Hanyut** | Bergeser ≤ 8 px, satu putaran 16 detik | Latar kepala Beranda, latar Detail sirkel dan Detail materi, kartu identitas Profil |
| **Apung** | Naik-turun ≤ 6 px, 5 detik | Ilustrasi Onboarding dan layar kosong |
| **Jam pasir** | Pasir mengalir 2 detik, lalu jamnya berbalik dengan satu pantulan | Status "Sedang ditinjau" (Profil, Drawer, pengajuan, info singkat, dialog Buat sirkel) |
| **Mendengkur** | Dua "z" yang bergantian naik, membesar, lalu memudar, satu putaran 3 detik | Maskot yang tidur di rumahnya |

Geraknya berhenti pada mode **Kurangi**, saat pembaca layar aktif, saat aplikasi tidak di depan, saat halaman tertutup halaman lain atau tab-nya tidak tampil, selama isi digulir, dan setelah 20 detik tanpa sentuhan (berjalan lagi saat disentuh; jam pasir tidak memakai batas ini karena tinjauannya 30 detik, begitu juga "z" maskot karena ia tidur saat layarnya didiamkan). Pembaca materi tidak memakainya. `GerakDiam.diizinkan` hanya dinyalakan di `main.dart`, sehingga test tidak menunggu gerak yang tidak selesai.

Maskot berkedip sekali setiap 4–6 detik lewat `Timer` sekali-jalan, tidur setelah 12 detik tanpa sentuhan, dan bangun saat layar disentuh. Selama tidur hanya "z"-nya yang berulang (`GerakDiam` ragam mendengkur). Tanda lain di kepalanya (hati, percikan, tanda tanya, keringat) diputar paling banyak dua kali selama rautnya masih tampil. Syarat berhentinya sama dengan `GerakDiam`.

#### Maskot dan pesannya

Setiap halaman punya rumah maskot (`RumahMaskot`): 44 px di samping judul besar, atau 28 px di kiri judul ringkas setelah halamannya digulir. Karena bagian dari halamannya, ia tergulir dan bertransisi bersamanya. Hanya satu yang hidup, yaitu di halaman teratas dan tab yang tampil.

Di layar ber-rail (lebar ≥ 600 px, termasuk HP mendatar), Beranda, Jelajah, Ruang materi, dan Profil berbagi satu rumah 40 px di rail, di bawah tombol menu (`RumahRail`). Judul keempat tab itu tidak menyediakan tempat untuk maskot, dan maskotnya selalu terlihat walaupun halamannya digulir. Panel, sapaan, dan faktanya milik tab yang sedang tampil. Selama tur, atau bila maskotnya dimatikan, tempat itu berisi `LogoSirkel`. Bila rail terlalu pendek untuk tempat itu, misalnya di layar 800×300, rumahnya kembali di judul. Saat HP diputar, maskotnya pindah ke rumah yang berlaku, juga selagi menyampaikan pesan.

Saat ada pesan ia melompat ke tengah atas layar, cincinnya terbuka menjadi bingkai kapsul, dan pesannya memekar ke kiri dan kanan. Setelah itu ia pulang ke rumah yang sedang tampil.

Bila rumahnya di kapsul judul yang sedang tampil, maskotnya tidak melompat: kapsul itu sendiri yang melebar menjadi pesan, dengan tepi atas yang tetap, lalu menyusut kembali menjadi judul. Selama pesannya tampil kapsul aslinya kosong, tetapi tempatnya tetap dan judulnya tetap dibacakan. Bentuk menutupnya mengikuti rumah yang aktif saat itu: digulir ke puncak ia melompat ke rumah besar, dan dari puncak yang lalu digulir ia menyusut menjadi kapsul. Tombol di bar yang tertutup pesannya memudar dan bergeser ke tepi, lalu kembali saat pesannya menutup.

Bila rumahnya tidak terlihat (tergulir, atau tertutup dialog, sheet, dan Drawer), pesannya muncul dari tengah atas.

| Pesan | Tampil | Diketuk |
|---|---|---|
| Kabar baru | 4 detik | Membuka tujuannya |
| Konfirmasi singkat (pulau aksi) | 2 detik | – |
| Panel pintasan, saat maskotnya diketuk | Sampai ditutup | Menjalankan salah satu tombolnya |
| Sapaan di halaman tanpa pintasan | 4 detik | Membuka Notifikasi bila ada kabar yang belum dibaca |
| Sapaan otomatis | 2,5 detik | Membuka panelnya |
| Fakta acak | 5 detik | Membuka kartunya: teks lengkap dan tombol **Satu lagi** |

Hanya satu pesan yang tampil pada satu waktu, menurut urutan di atas. Satu pengecualian: kabar yang diakibatkan aksi pengguna, yaitu lencana karena menyimpan sirkel atau materi, menunggu konfirmasi aksinya ("Materi disimpan") selesai tampil, jadi sebabnya selalu terbaca lebih dulu. Pesan bisa disentuh: ditekan, waktunya berhenti; digeser atau dilempar ke atas, ia tertutup; kabar atau fakta yang ditarik ke bawah menjadi kartu berisi teks lengkap dan satu tombol. Kartu dan panel tidak menutup sendiri. Keduanya ditutup dengan ketukan di luar, geseran ke atas, tombol kembali, atau dengan menggulir halaman di belakangnya. Guliran itu berlangsung dalam sentuhan yang sama, sedangkan ketukan di luar tidak sampai ke halaman, dan kabar yang datang menunggu sampai itu.

**Pintasan.** Beranda, Jelajah, Ruang materi, Profil, Detail sirkel, Detail materi, Pembaca, Buat sirkel, dan Pengajuan mentor masing-masing punya satu kalimat dan paling banyak tiga tombol, dihitung dari data saat maskotnya diketuk. Sapaan otomatis hanya untuk sirkel yang bentrok dengan jadwal, sesi yang mulai dalam 60 menit dan tidak terlihat di layar itu, dan form yang tinggal satu isian; bentrok sekali setiap Detail sirkelnya dibuka, sesi sekali untuk setiap sesi, dan form sekali setiap dibuka. Catatannya dikosongkan setelah keluar akun.

**Fakta acak.** Di Beranda, Jelajah, Ruang materi, Profil, dan Sirkel saya, maskot menyampaikan satu dari 24 fakta (`FaktaMaskot`) setelah layarnya didiamkan 8 detik. Yang pertama paling cepat 20 detik setelah masuk, berikutnya setelah jeda acak 60–150 detik, atau 5 menit bila faktanya digeser ke atas. Semua fakta tampil sekali sebelum diulang. Prioritasnya paling rendah, dan syarat tampilnya sama dengan sapaan otomatis, termasuk sakelar **Sapaan dan fakta acak**.

**Reaksi** di rumahnya, lewat satu pintu (`KendaliMaskot.reaksi`):

| Yang dilakukan pengguna | Maskot |
|---|---|
| Menggulir, pindah tab, atau menarik untuk menyegarkan | Matanya mengikuti arahnya; senang setelah selesai menyegarkan |
| Berhenti 3 detik setelah menggulir Jelajah atau Ruang materi | Penasaran dengan tanda tanya |
| Mengetik di kolom cari | Melirik ke kolomnya |
| Kolom sandi difokuskan | Menutup mata; satu mata mengintip selama sandinya ditampilkan. Yang dibaca hanya status fokus & tersembunyinya, bukan isinya |
| Isian form atau sandi salah | Cemas dengan setetes keringat |
| Gabung, materi tuntas, sirkel terbit | Bangga dengan percikan |
| Menyimpan sirkel atau materi | Hati, di pesan konfirmasinya |
| Menekan lama maskotnya | Kaget |
| Mengetuk wajahnya tiga kali di pesan atau kartunya | Geli, lalu bingkainya berputar sekali |
| Tidak menyentuh layar selama 12 detik | Tidur dengan "z" di atas kepalanya; kaget lalu bangun saat disentuh |
| Membuka aplikasi pukul 22.00–04.59 | Matanya setengah terpejam |

Paling banyak satu reaksi per 1,2 detik, kecuali hasil yang penting (cemas, bangga), dan hanya bila rumahnya terlihat dan ia tidak sedang di pesan. Bangga yang terjadi selagi dialog terbuka ditunggu paling lama 3 detik. Pada mode **Kurangi** dan dengan pembaca layar, yang tersisa hanya hasil penting dan jawaban atas sentuhan langsung. `KendaliMaskot.reaksiDiizinkan`, `LingkupPintasan.sapaanDiizinkan`, dan `JadwalFakta.diizinkan` hanya dinyalakan di `main.dart`.

Selama tur maskotnya berada di kartu tur: rautnya mengikuti jenis langkah dan matanya ke elemen yang disorot. Pengaturan → **Tampilkan maskot** menghilangkannya dari semua halaman; kabar dan konfirmasi tetap muncul di tengah atas, dan judul halaman mendapat lebarnya kembali. **Sapaan dan fakta acak** hanya mematikan pesan yang disampaikan tanpa diketuk. **Kenalan dengan maskot** (di Bantuan & FAQ) memperagakan cara memakainya. Akun baru yang turnya sudah selesai ditawari memilih avatar satu kali.

#### Suara

Tujuh belas suara pendek (`assets/suara/`, 0,1–1,1 detik) mengikuti gerak pesan maskot dan menandai kejadian yang perlu diketahui:

| Suara | Berbunyi saat |
|---|---|
| `lompat` | Maskot mulai melompat dari rumahnya (tidak ada bila pesannya tumbuh dari kapsul judul); juga sekali saat isi pesannya berganti tanpa menutup, termasuk **Satu lagi** |
| `buka` | Kapsul pesannya mulai melebar |
| `kabar` | Ikon kabar notifikasi muncul, termasuk lencana; satu-satunya pesan yang bernada |
| `tutup` | Kapsulnya mulai menyusut |
| `mendarat` | Maskot sampai kembali di rumahnya; tidak ada bila rumahnya tidak terlihat atau di kapsul judul |
| `berhasil` | Gabung sirkel, materi tuntas, sirkel terbit |
| `peringatan` | Gabung yang bentrok dengan jadwal, isian form yang belum benar, email atau sandi yang salah |
| `pembuka_*` (9 suara) | Splash: tiap ruas cincin tergambar, logo menjadi maskot, tiap teman mendarat, lingkarannya lengkap, dan logonya terbang ke Onboarding |
| `muncul` | Logo Splash mendarat di rumah maskot di Onboarding |

Suara pesan dan Splash dipicu nilai animasinya, bukan `Timer`, sehingga tetap bersama geraknya walau ada frame yang terlambat. Saat-saat gerak pesan ditulis di satu tempat (`TahapPesan`) untuk gerak dan suaranya, dan kecepatan semua gerak maskot diatur satu pengali (`AppMotion.pengaliMaskot`). Gerak yang disela hanya membunyikan yang benar-benar terjadi, dan bila beberapa saat terlewati dalam satu frame (juga pada mode **Kurangi**) hanya yang terpenting yang berbunyi: `kabar`, `buka`, lalu `lompat`; atau `tutup`, lalu `mendarat`. Kabar yang ditahan dialog menghilang dan tampil lagi tanpa suara.

Bila Splash dilewati, yang tersisa tidak diputar; pada mode **Kurangi** hanya "lengkap" yang berbunyi, sekali.

Menggulir, pindah tab, reaksi kecil maskot, dan tombol biasa tidak bersuara. Paling banyak satu suara per 150 ms, di luar rangkaian pesan dan Splash yang jaraknya sudah diatur geraknya; rangkaian itu juga tidak menahan `peringatan` dan `berhasil`. Suara yang baru tidak memotong yang lama. Semuanya diam, tanpa galat, bila:

- sakelar Pengaturan → **Suara** dimatikan (bawaan nyala; menyalakannya memutar satu contoh);
- HP dalam mode senyap atau getar;
- aplikasinya tidak di depan, atau platformnya bukan Android;
- pembaca layar aktif, kecuali `peringatan` dan `berhasil`.

`Suara` (Dart) mengirim nama berkasnya lewat satu `MethodChannel` (`sirkel/suara`) ke `SoundPool` di `MainActivity.kt`, tanpa paket tambahan. Berkasnya dimuat di utas latar belakang sejak aplikasi dibuka; yang belum siap atau gagal dimuat tidak berbunyi dan tidak menunda apa pun. Volumenya mengikuti volume media, dan musik yang sedang diputar tidak berhenti. `Suara.diizinkan` hanya dinyalakan di `main.dart`.

#### Pulau aksi dan SnackBar

| Bentuk | Dipakai untuk |
|---|---|
| **Pulau aksi** (±2 detik, tidak masuk daftar notifikasi) | Konfirmasi berhasil tanpa tombol: sirkel/materi disimpan, tautan disalin, laporan dan penilaian terkirim, profil, avatar, sandi, dan Mata kuliahmu diperbarui, perubahan sirkel disimpan |
| **SnackBar** | Yang punya **Urungkan** (hilang sendiri setelah 4 detik, atau saat berpindah tab/halaman; menetap bila pembaca layar aktif), penolakan dan galat, sirkel terbit atau dibatalkan, keluar sirkel, akun dibuat, tautan atur ulang sandi, tur dilewati, simulasi membuka tautan dan mengunduh sertifikat, perubahan mata kuliah mentor |

Pulau aksi disampaikan maskot di tengah atas layar (lihat [Maskot dan pesannya](#maskot-dan-pesannya)). Kabar notifikasi didahulukan, kecuali lencana yang didapat karena aksi itu sendiri; pulau aksi menunggu gilirannya, dan yang terbaru mengganti yang lama. SnackBar tetap di bawah layar dan boleh tampil bersamaan, kecuali untuk hal yang sama: "disimpan" ditutup saat **Urungkan** muncul, dan sebaliknya.

#### Info singkat

Satu info di atas kapsul tab (hanya layar ber-`NavigationBar`), yang pertama cocok dari urutan ini. Info tidak tampil di tab yang sudah menampilkan isi yang sama.

| Urutan | Info | Diketuk | Tidak tampil di |
|---|---|---|---|
| 1 | Sesi yang sedang berlangsung | Sheet sesi | Beranda |
| 2 | Pengajuan mentor pertama yang sedang ditinjau | Tab Profil | Profil |
| 3 | Sesi berikutnya, paling lama 7 hari lagi | Detail sirkel | Beranda |
| 4 | Materi yang belum selesai dibaca | Pembaca di bagian terakhir | Beranda, Materi |
| 5 | Lencana yang sudah dimulai dan tinggal 1–2 lagi | Tempat memenuhi syaratnya | Beranda, Profil, tab tujuannya |

Digeser ke bawah (atau lewat aksi **Sembunyikan** pembaca layar) info itu tidak tampil lagi selama aplikasi terbuka dan tidak digantikan info di bawah urutannya. Selama tur, dan untuk akun baru sampai turnya selesai, info tidak tampil.

### Bahan kaca & gerak khas

Setiap halaman berlatar satu gambar nyata yang diburamkan (`LatarHalaman`) dengan dua cincin besar logo di atasnya (kecuali Pembaca). Di atas latar itu ada dua keluarga kaca:

- **Kaca isi** (`BahanIsi`, `BentukKaca`) untuk kartu, tombol, chip, kolom isian, dan daftar bergrup: warna permukaan tembus pandang dengan satu garis cahaya tipis, yang tepinya membelokkan latar halaman (`KartuKaca`, `WadahKaca`, latar tombol dari tema). Tanpa `BackdropFilter` atau `saveLayer`, jadi aman dipakai di setiap item daftar. Warnanya dari tema; layar tidak menulis warna atau bingkai kartunya sendiri.
- **Kaca melayang** (`KacaBuram`) untuk yang berada di atas isi yang tergulir: kapsul navigasi & judul, tombol di atas, bar aksi, menu, sheet, dialog, dan pesan maskot. Semuanya mengambang dan tidak saling menempel. Paling banyak enam di antaranya kaca cair ber-shader sekaligus.

Tidak ada gradasi hias. Semua kaca disinari dari kiri atas dengan angka yang sama (`CahayaKaca`): satu garis putih tipis di tepi, dan kilau yang meluruh ke dalam di sisi yang menghadap cahaya. Kaca tidak bergaris abu-abu, kecuali kolom isian dan segmen yang batasnya harus jelas; kartu terpisah dari latarnya lewat bayangan lembut satu lapis di belakangnya:

| Bayangan (`RagamBayangan`) | Blur (sigma) | Turun | Terang | Gelap |
|---|---|---|---|---|
| Kartu, permukaan besar, panel gambar | 11 | 5 | kebiruan 0,10 | hitam 0,30 |
| Tombol & pil | 6 | 2 | kebiruan 0,05 | hitam 0,15 |
| Kaca cair yang kecil | 7 | 3 | hitam 0,12 | hitam 0,25 |

Chip, kolom isian, dan kartu di dalam kartu tidak berbayangan. Jarak antarkartu paling sedikit 12 px.

| Bahan | Dipakai di |
|---|---|
| **Kaca cair** | Kapsul navigasi bawah, info singkat, FAB, tombol bulat di atas (`TombolKaca`), kapsul judul, lensa penanda tab, cakram logo Splash |
| **Permukaan besar** (`KacaBuram.permukaan`) | Sheet, dialog, menu, Drawer, kartu tur, form Masuk & Daftar, bar aksi bawah, panel lantai Denah |
| **Kaca tebal** | Rail, kartu info denah; pesan maskot & kartunya, dengan kaca buram yang sama dari frame pertama sampai terakhir (`KacaBuram.pesan`); yang tumbuh dari kapsul judul berangkat dari kaca kapsul itu |
| **Kaca isi** | Kartu sirkel, materi, sesi, dan mata kuliah (sampul disisipkan 8 px, sudut 16), kartu sorotan & ubin angka Beranda, daftar bergrup Pengaturan/Profil/Bantuan/Notifikasi, FAQ, panel form Masuk, Daftar, Buat sirkel & Pengajuan, kotak rumus & contoh soal, lembar bacaan Pembaca, tombol, chip, kolom cari & isian, segmen, indikator tab, SnackBar, tooltip |
| **Latar halaman** (`LatarHalaman`) | Detail sirkel, Detail materi & Pembaca: sampulnya sendiri; Beranda: sampul sesi terdekat; layar lain: sampul mata kuliah pertama di KRS; Onboarding, Masuk & Daftar: ilustrasi |
| **Panel gambar** (`PanelKacaGambar`) | Kartu identitas Profil (avatar) dan pratinjau Buat sirkel (sampul yang sedang dipilih) |

| Lapisan kaca isi | Terang | Gelap |
|---|---|---|
| Latar halaman (`surface` di atas gambar) | 0,68 | 0,86 |
| Busur cincin di atas latar (`cincinKuning`, `cincinIndigo`, `cincinUngu` di `WarnaSirkel`) | 0,20 | 0,12 |
| Kartu, tombol teks & sekunder | `surfaceContainerLowest` 0,60 | `surfaceContainerHigh` 0,62 |
| Kolom isian, kolom cari, chip tidak terpilih | `surfaceContainerLowest` 0,50 | `surfaceContainerHighest` 0,45 |
| Lembar bacaan Pembaca | 0,78 | 0,78 |
| Kartu & tombol primary, chip terpilih | 0,92 | 0,92 |
| Kartu berwarna container | 0,80 | 0,80 |

Di atas latar yang dibelokkan, warnanya sedikit lebih tipis di tepi dan naik perlahan sampai penuh 22 px ke dalam (`RagamKaca`, tengah / tepi):

| Alas kaca | Terang | Gelap |
|---|---|---|
| Kartu | 0,62 / 0,34 | 0,54 / 0,30 |
| Kartu & tombol primary | 0,93 / 0,84 | 0,90 / 0,80 |
| Kartu berwarna container | 0,66 / 0,48 | 0,66 / 0,48 |
| Tombol sekunder & teks, pil | 0,66 / 0,50 | 0,66 / 0,50 |
| Wadah tab, tombol ikon | 0,50 / 0,50 | 0,50 / 0,50 |
| Lembar bacaan Pembaca | 0,80 / 0,60 | 0,80 / 0,60 |

**Alas kaca.** Tepi selebar 28 px membelokkan latar halaman paling jauh 30 px (lebih kecil di tombol). Geserannya mengikuti kurva pangkat tiga, sehingga lengkungnya landai dan hilang tanpa batas di sisi dalam. Shadernya (`shaders/kaca_isi.frag`) tidak membaca layar, melainkan gambar latar yang sudah matang, sehingga jumlahnya tidak dibatasi; alasnya digambar ulang hanya saat digulir, ditekan, atau berpindah letak. Isi kartu berjarak paling sedikit 12 px dari tepi. `BahanIsi` biasa dipakai di dalam kartu lain, bar aksi, sheet, dialog, dan menu, saat Kurangi transparansi menyala, dan bila shadernya tidak tersedia; ukuran & letaknya sama. `KacaIsi.diizinkan` dan `GambarMatang.diizinkan` hanya dinyalakan di `main.dart`. `KACA_PERIKSA` mewarnai tepinya: hijau = gambar apa adanya, biru = dibalik, merah = di luar latar.

Latar halaman diam di tempat dan hanya bergeser 0,25 × guliran (paling jauh 96 px). Blur, nada, lapisan, dan cincinnya dimatangkan sekali menjadi sepasang gambar, tajam dan lembut (`GambarMatang`, paling banyak enam pasang tersimpan): gambar kecilnya diburamkan sekali lagi setelah diperbesar supaya warnanya rata, lalu cincinnya digambar pada 2 px per piksel logis (sisi terpanjang paling banyak 2048 px). Dengan begitu tidak ada pemburaman latar yang dihitung ulang di setiap frame. Langsung di atasnya hanya teks `onSurface` dan `onSurfaceVariant`; teks primary, error, dan tertiary selalu berada di atas kaca (tombol teks berupa pil kaca setinggi 36 dengan area ketuk 48).

Pengaturan → **Gerak dan kaca** → **Kurangi transparansi** (bawaan mati) mengganti semua kaca dan latar halaman dengan warna solid tanpa cahaya tepi dan bayangan. Lapisan warna kaca paling pekat 0,55; terang-gelap isi di baliknya dipersempit matriks warna (`NadaKaca`), sedangkan warnanya hampir tidak dikurangi. Teks di atas setiap bahan berkontras minimal 4,5:1 di tema terang dan gelap, dihitung di atas putih, hitam, dan sampul paling terang & gelap (diuji). Kaca muncul dan hilang lewat kekuatan blurnya, bukan opasitas. Kaca yang tampil bersamaan berbagi satu pemburaman (`GrupKaca`) dan gambar latar didekode selebar 96 piksel.

**Kaca cair.** Tepi kaca selebar 30 px membelokkan gambar di belakangnya seperti kaca tebal (hukum Snell, geseran paling jauh 46 px) lewat shader (`shaders/kaca_cair.frag`): gambarnya tajam di tepi dan lembut di tengah, garis tepinya paling terang di kiri atas, dan geserannya bertambah saat ditekan lalu membal kembali. Teks dan ikon di atasnya hanya `onSurface`. Shadernya aktif bila mesin gambarnya mendukung (`ImageFilter.isShaderFilterSupported`, yaitu Impeller) dan Kurangi transparansi mati, untuk paling banyak enam kaca bersamaan. Selain itu, dan selama halaman berganti atau Drawer terbuka, dipakai cadangan dengan nada, tepi, dan bayangan yang sama tanpa pembelokan; begitu kacanya diam, tepinya membening dan menekuk dalam 280 ms. `flutter run --dart-define=KACA_PERIKSA=true` mewarnai tepinya untuk pemeriksaan di HP.

**Permukaan besar.** Tepinya kaca cair yang sama, lalu dalam 24 px ke arah tengah menjadi buram dan pekat, sehingga teks panjang serta warna `primary` dan `error` berkontras minimal 4,5:1 mulai 16 px dari tepi. Sheet dan Drawer mengambang 8 px dari tepi layar dengan sudut 32; sheet setinggi layar menempel ke tepi. `--dart-define=KACA_RINGAN=true` mematikan shader permukaan besar saja, untuk membandingkan kelancarannya.

**Menu.** Popup menu, `MenuAnchor`, dan `DropdownMenu` memakai satu bentuk dari `AppTheme.bentukMenu`: sudut 24, tanpa bayangan, garis tepi tipis.

| Gerak | Perilaku | Mode Kurangi |
|---|---|---|
| **Zoom kartu** | Kartu sirkel (Jelajah, Beranda, Simpanan, Sirkel saya & Riwayat), FAB Buat sirkel, kartu materi (Ruang materi, Simpanan), Lanjut baca, dan pratinjau sirkel yang baru terbit membesar menjadi halamannya. Halaman ditarik ke bawah dari puncak atau digeser dari tepi kiri untuk kembali ke kartu | Halaman langsung tampil |
| **Kapsul judul** | Membal keluar dari tengah saat judul besar hampir lewat, dan menyusut kembali ke sana sedikit lebih awal saat digulir ke atas | Langsung tampil dan hilang |
| **Penanda tab** | Memanjang searah geraknya sambil warnanya menipis (0,85 → 0,10) dan ikon di baliknya membesar 1,15 kali, lalu mendarat dengan satu lonjakan sambil warnanya menebal lagi; garis cahayanya terlihat terus | Langsung berpindah |
| **Pil meleleh** | Penanda rail, tanggal, dan titik Onboarding melebar ke arah tujuan lalu mendarat dengan satu lonjakan | Langsung berpindah |
| **Kabar baru** | Maskot memipih sebentar, melompat ke tengah atas dengan cincin menggelinding, lalu cincinnya menjadi bingkai kapsul yang memekar ke kiri dan kanan; teks dan ikonnya menyusul. Setelah 4 detik gerak itu berbalik. Kabar berikutnya mengganti isi kapsul yang sama, dengan bingkai yang berputar sekali | Langsung tampil dan hilang |
| **Pesan dari kapsul judul** | Judulnya memudar, kapsulnya melebar dengan satu pantulan dan meninggi ke bawah, maskotnya membesar ke tempatnya, dan cincinnya menjadi bingkai; menutup kebalikannya sampai sama dengan kapsul judulnya. Tombol di sampingnya menyingkir dan kembali | Langsung tampil dan hilang |
| **Kartu maskot** | Kabar yang ditarik ke bawah melar lalu mekar menjadi kartu; panel pintasan langsung mekar dalam satu gerak dengan lompatannya | Langsung terbuka dan tertutup |
| **Info singkat** | Isi berganti: teks lama naik dan memudar, teks baru naik dari bawah, cincin bergerak ke nilai baru. Digulir: kapsulnya menyempit ke kanan lalu turun menjadi lingkaran di samping kapsul tab | Langsung berganti, tidak melebur |
| **Pulau aksi** | Sama dengan kabar baru, selama 2 detik, dengan raut senang | Langsung tampil dan hilang |
| **Sorot sentuh** | Cahaya lembut di titik jari pada kaca yang ditekan, 300 ms | Tidak ada |
| **Lencana baru** | Saat pertama terlihat di Profil: cincin berputar terisi sekali dengan konfeti kecil | Tidak ada |

### Pembaruan Iterasi 9
| Bagian | Keterangan |
|---|---|
| **Tur pengenalan** | 8 langkah: Beranda → tab Jelajah → kolom cari & filter → kartu sirkel → tab Materi → KRS saya → tab Profil → Jadi mentor/status mentor. Di layar lebar langkah tab memakai destinasi NavigationRail; Kembali membuka lagi tab tempat langkah sebelumnya tampil. Kartunya tidak pernah menutupi yang disorot: di layar pendek ia merapat ke kanan (atau ke dasar layar) dan sorotannya berhenti sebelum kartu |
| **Banner kabar baru** | Kabar yang datang sendiri (mentor disetujui, mata kuliah tambahan terverifikasi, pengingat sesi) muncul dari maskot selama 4 detik (antrean maks 3), bisa digeser ke atas untuk ditutup, ditarik ke bawah untuk dibaca lengkap, dan bila diketuk membuka tujuan yang sama dengan item di layar Notifikasi. Kabar dari aksi yang sudah diberi umpan balik (gabung, terbit, laporan, pengajuan) dan notifikasi yang sudah ada saat masuk tidak dimunculkan; banner juga tidak muncul saat layar Notifikasi terbuka. Maskot menyampaikannya dalam dua baris pendek ("Jadwal sesimu berubah", "Basis Data · besok 16.00"); teks lengkapnya di kartunya dan di layar Notifikasi |
| **Bentrok & terbit** | Satu pemeriksa bentrok (`DummyData.cariBentrokJadwal`) untuk sesi yang diikuti maupun dipandu, dipakai Gabung, validasi Buat Sirkel, dan penyimpanan sirkel baru. Terbit yang ditolak mengembalikan `HasilTerbit` dan pengguna tetap di form dengan pesan bentrok. Data contoh memuat mentor yang memandu lebih dari 3 sirkel mendatang, jadi syarat & ketentuan mentor memakai aturan jadwal tidak bertabrakan |
| **Detail sirkel saat berlangsung** | Anggota melihat **Masuk sesi**/**Lihat denah** tanpa Keluar sirkel; bukan anggota melihat tombol nonaktif **Sedang berlangsung**; keluar ditolak setelah sesi dimulai. Dialog bentrok membedakan sesi yang diikuti dan sesi yang dipandu |
| **Pencarian & navigasi** | Jelajah juga mencari nama mentor dan kode mata kuliah. Tombol kembali Android di tab selain Beranda kembali ke Beranda (drawer yang terbuka ditutup lebih dulu) |
| **Lencana** | Lencana yang sudah didapat tetap didapat walau nilainya turun (keluar sirkel, hapus simpanan). Lencana baru memunculkan kabar "Lencana baru: …" sebagai banner, setelah dialog gabung ditutup bila didapat karena gabung; diketuk membuka tab Profil. "Sesi Pertama" menjadi "Sirkel Pertama". Pemeriksaan ada di satu tempat (`PemantauLencana` → `periksaLencanaBaru`) |
| **Getar halus** | `AppHaptik.ringan()` untuk pilihan kecil (simpan, bintang) dan `AppHaptik.berhasil()` untuk momen puncak (gabung, lencana baru, materi tuntas, sirkel terbit, penilaian terkirim), satu getar per aksi |
| **Urungkan** | Menghapus sirkel/materi dari simpanan di Detail Sirkel dan Detail Materi menampilkan SnackBar dengan **Urungkan** (posisi di Simpanan dipulihkan) |
| **Beranda** | Tanpa sesi mendatang, slot kartu sesi berisi ajakan "Jadwalmu masih kosong" + **Cari sirkel** (Jelajah ber-filter mata kuliah KRS yang punya sirkel). Sesi selesai yang belum dinilai muncul sebagai kartu kecil berbintang di bawah bento; label bintang berisi makna ("Kurang membantu" … "Sangat membantu") |
| **Urus sirkel oleh mentor** | Menu titik tiga di Detail sirkel (mentor, sebelum sesi dimulai): **Ubah sirkel** membuka Buat Sirkel dalam mode ubah (form terisi, mata kuliah terkunci, kuota minimal sejumlah anggota, tombol **Simpan perubahan**) dan **Batalkan sirkel** dengan konfirmasi. Sirkel yang dibatalkan ditandai (`Sirkel.dibatalkan`), tidak dihapus: hilang dari Jelajah, jadwal, rekomendasi, pemeriksaan bentrok, dan jam belajar lewat satu penyaring (`_sirkelAktif`), tetapi tetap bisa dibuka dari notifikasi, Simpanan, dan tab Riwayat dengan label **Dibatalkan** dan tombol **Cari sirkel lain**. Anggota yang punya akun dikabari lewat notifikasi di akunnya |
| **Ajak teman & KRS saya** | **Ajak teman** di AppBar Detail sirkel dan di dialog gabung menyalin tautan sirkel (`Clipboard`, simulasi). Chip **KRS saya** di Jelajah menyaring ke mata kuliah KRS (ikut dihitung di badge filter; bersama filter mata kuliah hasilnya irisan; dimatikan oleh **Atur ulang** di sheet Filter maupun di keadaan kosong) |
| **Beranda: ringkasan & lanjutkan bacaan** | Baris "Minggu ini: N sesi · M jam belajar" di bawah nama (sesi sebagai peserta, Senin–Minggu, aturan sama dengan jam belajar Profil). Kartu **Lanjut baca** untuk materi terakhir dibuka yang belum selesai membuka Pembaca di bagian terakhir. Avatar peserta tanpa foto tampil sebagai inisial dengan warna bergantian |
| **Lencana bisa ditindaklanjuti** | Detail lencana yang belum didapat menampilkan "Tinggal N lagi" dan satu tombol ke tempat syaratnya (Cari sirkel, Lihat jadwal, Lihat materi, Jelajahi sirkel, Jadi mentor). Kartu status mentor menampilkan "Memandu N sirkel mendatang" yang membuka Sirkel saya |
| **Data akun contoh** | Sirkel yang diikuti setiap akun sejak awal diturunkan dari daftar anggota sirkel. Kursi sirkel generator diisi 12 mahasiswa contoh tanpa akun (`PesertaContoh`, tidak bisa masuk); akun yang bisa masuk hanya menjadi peserta sirkel buatan tangan, sehingga tidak ada akun terdaftar yang jadwalnya bertabrakan. Notifikasi lencana contoh Nadia memakai format kabar lencana baru |
| **Teks seragam** | Satu kosakata pengajuan mentor: status menunggu **Sedang ditinjau** (label peran, Drawer, `LabelStatus`), proses **Memeriksa data…**, status akhir **Terverifikasi**; **Manfaat mentor** berisi manfaat yang memang ada fiturnya (mengatur jadwal & ruang kampus sendiri), **Ketersediaan membimbing**. Nama layar di kalimat mengikuti judul AppBar ("Ruang materi", "Detail sirkel", "Sirkel saya"), SnackBar & subjudul tanpa titik, "Tinggal N lagi" sama di Beranda dan Profil, teks yang sama dipakai dari satu konstanta (mis. `AppStrings.cariSirkel`, `AppStrings.urungkan`) |
| **Ukuran teks besar** | Setiap layar, sheet, dan dialog diuji dengan font aplikasi pada skala teks sistem 130% di HP potret 360×800 dan HP landscape 915×412 (tema terang & gelap). Skala teks pengguna tidak dibatasi di mana pun; wadah bertinggi tetap ikut skala (kartu grid Jelajah, Ruang materi, Simpanan, deretan Mata kuliahmu, deretan thumbnail Pembaca, cuplikan Panduan; tinggi kartu materi dari satu sumber `MateriCard.tinggiKartu`) |
| **Tur bisa dilewati** | Tombol **Lewati** di kartu sambutan dan setiap langkah menutup tur dan memberi tahu tempat membukanya lagi (Menu → Panduan aplikasi). Tombol kembali Android = menutup kartu maskot yang terbuka, lalu Kembali mulai langkah 2, Lewati di kartu sambutan & langkah 1. Petunjuk langkah tab berupa perintah berikon jari ("Ketuk tab …") dengan panah ke tab yang disorot; yang bisa diketuk hanya tabnya, dan pembaca layar membacanya sebagai tombol di area sorotan. Di langkah **KRS saya** chipnya sungguh menyala, lalu saringan kembali seperti sebelum tur |
| **Validasi saat ditekan** | Tombol kirim/ajukan/buat selalu aktif; saat isian kurang, semua galat tampil di tempatnya dan layar digulir ke galat pertama (`TeksGalat`, `gulirKeGalatPertama`, `CentangWajib`). Berlaku di Masuk, Daftar, lupa/ubah sandi, ubah profil, pengajuan mentor, Buat sirkel, penilaian, laporan, dan Atur mata kuliah. Galat hilang begitu bagiannya diperbaiki; aturan panjang isian tampil sejak awal |
| **Pengajuan mentor** | Mode yang bisa dilayani berupa tiga kartu bertombol radio (Online, Offline, Keduanya) dengan keterangan singkat; kartu Syarat & ketentuan terbuka sejak awal, berlabel **Wajib dibaca**, dan memuat centang persetujuannya; daftar yang belum memenuhi syarat beraksen merah |
| **Jelajah: chip bermenu & FAB** | **Mode** dan **Waktu** membuka menu bertombol radio dan nilainya sama dengan sheet Filter (Hari ini, Minggu ini, dan tanggal saling menggantikan; dihitung satu di badge). Urutan dipilih langsung dari menu di samping jumlah hasil. FAB **Buat sirkel** mengecil menjadi "+" saat daftar digulir. Di 1 kolom tinggi kartu mengikuti isinya (`SliverDaftarKartu`, juga di Simpanan) |
| **Teks tidak terpotong** | Nama mata kuliah, judul bagian, label ubin, label segmen & chip, jumlah hasil, dan urutan tampil utuh di 360 px pada skala teks 130% (boleh dua baris); kartu Mata kuliahmu lebih lebar dan ikut skala teks |

## 🧩 Komponen Flutter yang dipakai

Ringkasan komponen Flutter yang dipakai dan letaknya di kode, sebagai panduan membaca proyek ini.

### Navigasi & routing

| Komponen | Dipakai untuk | Layar / file | Pemilik |
|---|---|---|---|
| `SliverAppBar` | Header sampul yang menciut menjadi AppBar berjudul; judul besar yang mengecil saat digulir | Detail Sirkel (`sirkel/detail_sirkel_screen.dart`), Detail Materi (`materi/detail_materi_screen.dart`), halaman lain lewat `SliverJudulBesar` (`shared/widgets/judul_besar.dart`) | Justin, Ethan, Cherish |
| `AppBar` | Judul halaman dan aksi kanan di layar tanpa judul besar | Denah (`sirkel/denah_screen.dart`); Detail Materi di HP landscape, Pembaca (`materi/*`) | Justin, Ethan |
| `NavigationBar` | Navigasi utama 4 tab di HP (< 600 px) | Shell (`shell/main_shell.dart`) | Cherish |
| `NavigationRail` | Navigasi utama di tablet & desktop | Shell (`shell/main_shell.dart`) | Cherish |
| `NavigationDrawer` | Menu akun dan halaman tambahan | Drawer (`shell/app_drawer.dart`) | Cherish |
| `TabBar` + `TabBarView` | Membagi isi satu halaman | Sirkel Saya (Cherish), Simpanan (Richie), Denah per lantai (Justin) | Cherish, Richie, Justin |
| Named routes + argumen | 19 route terpusat (termasuk `/panduan`); Detail Sirkel, Detail Materi, Denah, Pembaca, Ketentuan, dan Pengajuan mentor (mode kelola) menerima argumen lewat `RouteSettings.arguments` | `routes/app_routes.dart` | Cherish (route Pembaca: Ethan; route Ketentuan & argumen kelola: Richie) |

### Pengelolaan state (setState & Provider)

| Komponen | Dipakai untuk | Layar / file | Pemilik |
|---|---|---|---|
| `setState` | State lokal: pilihan Filter, mode/tanggal/jam di Buat Sirkel, isian Daftar & tahap pengajuan, tanggal terpilih di Sirkel Saya | `jelajah/filter_sheet.dart`, `buat_sirkel/buat_sirkel_screen.dart`, `auth/daftar_screen.dart`, `profil/pengajuan_mentor_screen.dart`, `sirkel_saya/sirkel_saya_screen.dart` | Justin, Ethan, Richie, Cherish |
| `MultiProvider` | Memasang semua provider di atas `MaterialApp` (`ChangeNotifierProvider` & `ChangeNotifierProxyProvider`) | `state/provider_aplikasi.dart` | Cherish |
| `AuthProvider` | Pengguna aktif, masuk/daftar/keluar, status mentor, pengajuan | `state/auth_provider.dart` | Richie |
| `SirkelProvider` | Gabung/keluar, simpan, laporan, penilaian, sirkel baru | `state/sirkel_provider.dart` | Justin |
| `MateriProvider` | Filter materi, simpan, progres baca, status selesai dibaca | `state/materi_provider.dart` | Ethan |
| `NotifikasiProvider`, `PengaturanProvider` | Notifikasi & badge; tema dan pengingat sesi | `state/notifikasi_provider.dart`, `state/pengaturan_provider.dart` | Cherish |
| `Selector` | Membangun ulang bagian kecil saja: lonceng Beranda (`Selector<NotifikasiProvider, int>`: jumlah belum dibaca), judul Anggota, sisa kursi, dan tombol Gabung/Keluar di Detail Sirkel (`Selector<SirkelProvider, (int, int, bool, bool)>`: jumlah anggota, sisa kursi, status ikut, status dibatalkan) | `beranda/beranda_screen.dart`, `sirkel/detail_sirkel_screen.dart` | Cherish, Justin |
| `Consumer` | Baris chip kategori Notifikasi (Badge.count per kategori) | `notifikasi/notifikasi_screen.dart` | Cherish |

Layar membaca state dengan `context.watch`/`context.select`, `Selector`, atau `Consumer`, dan mengubahnya lewat `context.read`.

### Pilihan & kontrol

| Komponen | Dipakai untuk | Layar / file | Pemilik |
|---|---|---|---|
| `Checkbox` / `CheckboxListTile` | Persetujuan ketentuan (kalimat `Text.rich` dengan tautan yang bisa diketuk); mata kuliah dan S&K pengajuan mentor | `auth/daftar_screen.dart`, `profil/pengajuan_mentor_screen.dart` | Richie |
| `FilterChip` | Pilihan bisa banyak/beralih: chip cepat Jelajah (KRS saya; Mode & Waktu bermenu) & mata kuliah Filter; Atur mata kuliah Beranda; hari ketersediaan mentor | `jelajah/*`, `beranda/widgets/atur_mata_kuliah_sheet.dart`, `profil/pengajuan_mentor_screen.dart` | Justin, Cherish, Richie |
| `ChoiceChip` | Satu pilihan: urutan & waktu di Filter; Semua/KRS saya di Ruang materi; kategori Notifikasi | `jelajah/filter_sheet.dart`, `materi/ruang_materi_screen.dart`, `notifikasi/notifikasi_screen.dart` | Justin, Ethan, Cherish |
| `MenuAnchor` + `RadioMenuButton` | Menu pilihan tunggal: chip Mode & Waktu dan urutan di Jelajah | `jelajah/menu_pilihan.dart` | Justin |
| `InputChip` | Riwayat pencarian, filter mata kuliah aktif di Jelajah, dan tanggal terpilih yang bisa dihapus | `jelajah/jelajah_screen.dart`, `jelajah/filter_sheet.dart` | Justin |
| `ActionChip` | "+N lainnya" untuk membuka daftar chip lengkap | `jelajah/filter_sheet.dart`, `sirkel/profil_mentor_sheet.dart` | Justin |
| `RadioGroup` + `RadioListTile` | Tema aplikasi, gerak & animasi; alasan laporan; mode membimbing (Online, Offline, Keduanya) | `pengaturan/widgets/pengaturan_sheet.dart`, `sirkel/laporan_sheet.dart`, `profil/pengajuan_mentor_screen.dart` | Cherish, Justin, Richie |
| `Slider` / `RangeSlider` | Waktu pengingat 5–60 menit; kuota 2–50; rentang jam mulai 07.00–21.00 | `pengaturan/widgets/pengaturan_sheet.dart`, `buat_sirkel/buat_sirkel_screen.dart`, `jelajah/filter_sheet.dart` | Cherish, Ethan, Justin |
| `Switch` / `SwitchListTile` | Tampilkan maskot; Sapaan dan fakta acak; Suara; Kurangi transparansi; pengingat sesi; "Hanya yang masih ada kursi" | `pengaturan/pengaturan_screen.dart`, `pengaturan/widgets/pengaturan_sheet.dart`, `jelajah/filter_sheet.dart` | Cherish, Justin |
| `PopupMenuButton` | Menu ⋮ Lainnya → Laporkan sirkel | `sirkel/detail_sirkel_screen.dart` | Justin |
| `DropdownMenu` | Mata kuliah dan lokasi sirkel baru; filter mata kuliah Ruang Materi yang bisa diketik untuk mencari (`enableFilter`, `focusNode` sendiri, `menuHeight` dari ruang di atas keyboard) | `buat_sirkel/buat_sirkel_screen.dart`, `materi/ruang_materi_screen.dart` | Ethan |

### Tombol & aksi

| Komponen | Dipakai untuk | Layar / file | Pemilik |
|---|---|---|---|
| `FilledButton` / `OutlinedButton` / `TextButton` | Aksi utama satu per layar dan aksi sekunder; aksi merusak (Keluar, Keluar sirkel) berwarna error. Bar aksi bawah memakai `BarAksiBawah` | Detail Sirkel; Masuk, Daftar, Pengajuan; aksi sesi (`TombolAksiSesi`); Detail Materi, Buat Sirkel | Justin, Richie, Cherish, Ethan |
| `FloatingActionButton` | Buat sirkel (khusus mentor), melayang di kanan bawah Jelajah pada semua ukuran layar; berteks di puncak daftar, bulat "+" setelah digulir | `jelajah/jelajah_screen.dart` | Justin |
| `IconButton` (bertooltip) | Filter, simpan, menu ⋮; lonceng, menu, bintang penilaian, panah minggu; mata kata sandi; stepper kuota | `jelajah/*`, `sirkel/*`, `beranda/*`, `sirkel_saya/*`, `shared/widgets/app_text_field.dart`, `buat_sirkel/*`, `materi/*` | Semua |
| `SegmentedButton` | Mode belajar di Filter; mode & durasi Buat Sirkel | `jelajah/filter_sheet.dart`, `buat_sirkel/buat_sirkel_screen.dart` | Justin, Ethan |

### Isian & pemilih

| Komponen | Dipakai untuk | Layar / file | Pemilik |
|---|---|---|---|
| `TextFormField` + `Form` (`AppTextField`) | Isian dengan validasi: email, NIM 9 digit, kata sandi, alasan pengajuan, judul/deskripsi/lokasi sirkel, keterangan laporan, komentar penilaian | `auth/*`, `profil/*`, `buat_sirkel/*`, `sirkel/laporan_sheet.dart`, `sirkel_saya/widgets/penilaian_sheet.dart`, `shared/widgets/app_text_field.dart` | Richie, Ethan, Justin, Cherish |
| `SearchBar` | Pencarian langsung | `jelajah/jelajah_screen.dart` | Justin |
| `showDatePicker` | Tanggal sesi baru; tanggal di Filter | `buat_sirkel/buat_sirkel_screen.dart`, `jelajah/filter_sheet.dart` | Ethan, Justin |
| `showTimePicker` | Jam mulai sesi (24 jam); jam ketersediaan mentor | `buat_sirkel/buat_sirkel_screen.dart`, `profil/pengajuan_mentor_screen.dart` | Ethan, Richie |

### Umpan balik

| Komponen | Dipakai untuk | Layar / file | Pemilik |
|---|---|---|---|
| `Badge` / `Badge.count` | Lonceng & jumlah belum dibaca per kategori; jumlah Simpanan | `beranda/beranda_screen.dart`, `notifikasi/notifikasi_screen.dart`, `profil/profil_screen.dart` | Cherish, Richie |
| `LinearProgressIndicator` / `CircularProgressIndicator` | Progres baca; unggah transkrip, progres lencana, spinner tombol, dialog "Memeriksa data…" | `materi/pembaca_materi_screen.dart`, `profil/*`, `shared/widgets/spinner_tombol.dart` | Ethan, Richie |
| `SnackBar` | Hapus Simpanan (+ Urungkan), keluar sirkel, sirkel diterbitkan/dibatalkan, akun dibuat, penolakan | `sirkel/*`, `sirkel_saya/widgets/*`, `profil/*`, `buat_sirkel/*`, `materi/*` | Semua |
| `HapticFeedback` (lewat `AppHaptik`) / `Clipboard` (lewat `salinKeClipboard`) | Getar halus satu kali di momen kunci; salin tautan sirkel (Ajak teman) dan tautan sesi online. Keduanya hanya dipanggil dari satu file (dijaga test aturan kode) | `core/constants/app_haptik.dart`, `sirkel/ajak_teman.dart` | Justin |
| `MethodChannel` (lewat `Suara`) | Suara pendek yang diputar `SoundPool` di sisi Android; hanya dibuat di satu file (dijaga test aturan kode) | `core/utils/suara.dart`, `MainActivity.kt` | Justin |
| `AlertDialog` | Konfirmasi dan informasi: keluar sirkel, jadwal bentrok; keluar akun, sertifikat, pemeriksaan data, lepas mata kuliah; khusus mentor. Semua dibuka lewat `tampilkanDialog` (`showGeneralDialog`) dan memakai `scrollable: true` agar isinya bisa digulir di HP landscape | `shared/widgets/dialog_sirkel.dart`, `sirkel/detail_sirkel_screen.dart`, `profil/*`, `buat_sirkel/buka_buat_sirkel.dart` | Justin, Richie, Ethan |
| Bottom sheet (`showSheetForm`, `showSheetPilihan`, `showSheetIsi`) | Filter, anggota, profil mentor, laporan, sesi, penilaian, lencana, ubah profil/sandi, lupa sandi, sampul, Panduan aplikasi, Mata kuliahmu, Kenalan dengan maskot, Pilih avatar, tema, gerak & kaca, pengingat sesi. Setiap sheet memakai `isScrollControlled`, `useSafeArea`, lebar maksimum, dan isi yang bisa digulir; `showSheetForm` untuk sheet berisi kolom, `showSheetPilihan` untuk sheet pilihan/info, `showSheetIsi` untuk sheet yang mengatur gulirnya sendiri | `jelajah/*`, `sirkel/*`, `sirkel_saya/*`, `profil/*`, `auth/*`, `buat_sirkel/*`, `shared/widgets/sheet_form.dart` | Semua |

### Tata letak responsif & tema

| Komponen | Dipakai untuk | Layar / file | Pemilik |
|---|---|---|---|
| `LayoutBuilder` / `MediaQuery` | Breakpoint 600/840, HP landscape, jumlah kolom grid & lencana, tinggi wadah yang ikut skala teks (`MediaQuery.textScalerOf`) | `core/utils/responsive.dart`, `shell/main_shell.dart`, `jelajah/*`, `profil/*`, `materi/*` | Ethan, Cherish, Justin, Richie |
| `ColorScheme.fromSeed` + `ThemeExtension` | Tema terang & gelap dari satu warna dasar, ditambah warna aksen dari logo (`WarnaSirkel`, `context.warna`) | `core/theme/app_theme.dart`, `core/theme/warna_sirkel.dart` | Justin |
| `CustomPainter` (bentuk dari kode) | Logo, maskot beserta tanda & bingkai pesannya, cincin progres, ilustrasi lingkaran kursi, konfeti, jam pasir | `shared/widgets/logo_sirkel.dart`, `maskot_sirkel.dart`, `bingkai_maskot.dart`, `cincin_progres.dart`, `ilustrasi_kursi.dart`, `konfeti.dart`, `ikon_jam_pasir.dart` | Richie, Ethan, Cherish |
| `Hero`, animasi implisit (`AnimatedSwitcher`, `AnimatedSize` lewat `UkuranHalus`, `TweenAnimationBuilder`, dll.) | Umpan balik gerak dengan durasi dari `AppMotion` | `core/constants/app_motion.dart`, layar terkait | Justin (pola bersama), semua |
| `Overlay`, `PopEntry`, `SlottedMultiChildRenderObjectWidget` | Pesan maskot di atas Navigator, tombol kembali yang menutup kartunya, dan kapsul yang ukurannya berpindah dari lingkaran ke kartu | `notifikasi/widgets/banner_kabar.dart`, `shared/widgets/pulau_aksi.dart`, `susunan_maskot.dart` | Cherish |
| `CustomScrollView`, `SliverAppBar`, `BackdropFilter`, `ImageFiltered` | Judul besar, kepala Detail sirkel & Detail materi, bahan kaca, latar buram | `shared/widgets/judul_besar.dart`, `kaca_buram.dart`, `latar_buram.dart`, `sirkel/detail_sirkel_screen.dart`, `materi/detail_materi_screen.dart` | Cherish, Justin, Ethan |
| `CupertinoContextMenu`, `CupertinoSliverRefreshControl` | Menu tekan-lama kartu; tarik untuk menyegarkan | `shared/widgets/menu_konteks.dart`, `tarik_segarkan.dart` | Justin |
| `FragmentProgram`, `ImageFilter.shader`, `Paint.shader` | Tepi kaca yang membelokkan gambar di belakangnya | `shared/widgets/kaca_cair.dart`, `kaca_isi.dart`, `shaders/` | Justin |
| `NestedScrollView` | Judul besar yang tergulir bersama isi tab | `shared/widgets/judul_besar.dart` (Sirkel saya, Simpanan) | Justin |
| `PageTransitionsBuilder`, `ScrollBehavior` | Transisi halaman gaya iOS dan gulir memantul | `core/theme/transisi_halaman.dart`, `core/theme/perilaku_gulir.dart` | Justin |
| `CustomPainter` | Denah gedung per lantai | `sirkel/denah_painter.dart`, `sirkel/denah_screen.dart` | Justin |
| `CarouselView` | Thumbnail bagian Pembaca | `materi/pembaca_materi_screen.dart` | Ethan |
| `ListView` mendatar | Deretan mata kuliah Beranda, yang kartu pertamanya sejajar judul dan tergulir sampai ke tepi layar | `beranda/beranda_screen.dart` | Cherish |
| `PageView` (+ `PageIndicator`) | Halaman yang digeser satu per satu: Onboarding dan Panduan pengguna (5 langkah, tombol Sebelumnya/Berikutnya) dengan indikator titik; Pembaca materi per bagian | `onboarding/onboarding_screen.dart`, `pengaturan/panduan_screen.dart`, `materi/pembaca_materi_screen.dart`, `shared/widgets/page_indicator.dart` | Richie, Cherish, Ethan |
| `Dismissible` | Geser untuk tandai dibaca / hapus dari Simpanan | `notifikasi/notifikasi_screen.dart`, `profil/simpanan_screen.dart` | Cherish, Richie |

## 🧪 Simulasi tanpa backend

| Aksi | Yang terjadi di aplikasi |
|---|---|
| Data akademik (SIAKAD) | **NIM 9 digit**: digit 1–2 = angkatan (20xx), digit 3–4 = prodi (11 TI, 12 SI, 13 Bisnis Digital, 14 Teknik Elektro, 21 Manajemen, 22 Akuntansi; kode lain dipetakan ke `kode % 6`). Semester dihitung dari angkatan & tanggal (Ganjil Sep–Feb, Genap Mar–Agu). KRS = kurikulum prodi semester berjalan (≥ 8 → 8); transkrip & IPK deterministik (semester ≥ 9 → transkrip semester 1–8). Tampilan semester pengguna: semester 1–8 "Semester N", semester 9–14 "Tingkat akhir" (`DataAkademik.tingkatAkhir`, `AppStrings.labelSemester`); semester mata kuliah dan materi tetap "Semester N". Ditolak bila angkatan belum dimulai ("Angkatan pada NIM belum dimulai") atau semester > 14 ("NIM sudah tidak aktif") |
| Akun | Hanya akun terdaftar yang bisa masuk; email wajib `.ac.id`, NIM & email unik. Masuk/daftar disimulasikan ±800 ms (spinner di tombol) |
| Verifikasi data mentor | Syaratnya diperiksa saat halaman pengajuan dibuka; setelah Tahap 1 dikirim, dialog "Memverifikasi data…" ±3 detik |
| Unggah transkrip | Bilah progres ±2 detik, lalu `transkrip_<NIM>.pdf` terunggah (tanpa memilih file sungguhan) |
| Persetujuan mentor | Status "Sedang ditinjau" otomatis menjadi mentor **30 detik** setelah diajukan (Timer di AuthProvider), lalu muncul notifikasi. Mata kuliah tambahan dari Kelola mata kuliah juga ditinjau 30 detik (satu Timer untuk peninjauan terdekat) |
| Sirkel | Satu sirkel = satu sesi pada tanggal & jam tertentu. Tanggalnya relatif terhadap hari ini (3 hari lalu–42 hari ke depan, mulai 08.00–20.00) dari pengacak berbenih tetap, jadi sebarannya selalu sama dan mentor yang sama tidak bertabrakan; tiap prodi punya minimal 1 sirkel penuh dan 1 selesai |
| Denah | Denah Gedung Utama 3 lantai digambar `CustomPainter` dari data ruang di aplikasi (bukan peta sungguhan) |
| Sesi online | "Masuk sesi" aktif 15 menit sebelum mulai sampai selesai; hanya menampilkan SnackBar "Membuka … (simulasi)" |
| Sertifikat, lupa sandi, laporan | Pesan simulasi; laporan dan ulasan disimpan di memori dan memunculkan notifikasi |
| Data (gabung, simpan, notifikasi, profil) | Tersimpan di memori selama aplikasi berjalan; kembali ke awal setelah aplikasi dijalankan ulang |

## 📐 Responsif & orientasi

| Lebar layar | Navigasi | Tata letak |
|---|---|---|
| < 600 px (HP) | `NavigationBar` di bawah, FAB Buat sirkel di Jelajah (mentor) | Grid sirkel 1 kolom, grid materi 2 kolom |
| 600–839 px (tablet) | `NavigationRail` di kiri, FAB Buat sirkel di Jelajah (mentor) | Grid sirkel 2 kolom, materi 3 kolom |
| ≥ 840 px (desktop) | `NavigationRail` di kiri | Grid sirkel 3 kolom, materi 4 kolom, Masuk/Daftar dua panel, Buat Sirkel form + pratinjau berdampingan |

Di **HP landscape** (tinggi < 600 px) header Detail Sirkel dipendekkan, dialog Gabung dan Denah disusun berdampingan, dan thumbnail pembaca materi disembunyikan. Setiap layar, sheet, dan dialog diuji tanpa overflow di **360×800 dan 915×412 (Pixel 8 landscape) dengan padding sistem atas & bawah 24, serta 768×1024 dan 1280×800**, tema terang & gelap, juga 915×412 dengan keyboard terbuka untuk layar berisi kolom.

## 🛠️ Teknologi

- **Flutter** 3.47 dan **Dart** 3.13
- **Material 3** dengan tema kustom (seed `#4355B9`), tema terang & gelap
- **Provider** `^6.1.5` untuk state global
- Font **Plus Jakarta Sans** (lisensi OFL)
- `flutter_localizations` (bagian Flutter SDK, locale `id`) agar teks bawaan, DatePicker, dan TimePicker berbahasa Indonesia; tanpa paket pihak ketiga lain selain `provider` dan `cupertino_icons`
- Pengujian dengan `flutter_test` (unit & widget test)

## 🚀 Cara Menjalankan

**Prasyarat:** Flutter SDK 3.47+ sudah terpasang. Cek dengan `flutter doctor`.

```bash
git clone https://github.com/Rolexx17/SirkelKomting.git
cd SirkelKomting
flutter pub get
flutter run
```

Pilih device saat diminta: emulator Android, HP lewat USB, Chrome, atau Windows. Di Chrome, gunakan **mode perangkat** (F12 → Ctrl+Shift+M) agar tampilan HP terlihat.

**Membangun APK Android:** `flutter build apk --release` → berkas `build\app\outputs\flutter-apk\app-release.apk`. Di HP aplikasi tampil dengan nama **Sirkel** dan ikon logo Sirkel (ikon adaptif di Android 8+).

**Akun demo:** aplikasi dibuka dalam keadaan belum masuk (Splash → Onboarding → Masuk). Semua akun demo memakai kata sandi `sirkel123`.

| Peran | Nama | Email | NIM | Keterangan |
|---|---|---|---|---|
| Peserta (mahasiswa baru) | Nadia Putri | `nadia.putri@kampus.ac.id` | `261200017` | Sistem Informasi 2026, semester 1; mengikuti 3 sirkel mendatang + 1 sirkel selesai yang belum dinilai; punya rekomendasi sirkel KRS |
| Kakak tingkat (calon mentor) | Andi Wijaya | `andi.wijaya@kampus.ac.id` | `231100001` | Teknik Informatika 2023; Kalkulus I A, B. Inggris Akademik A-, Basis Data B → bisa mengajukan diri sebagai mentor |
| Mentor | Raka Pratama | `raka.pratama@kampus.ac.id` | `231100045` | Mentor terverifikasi. Mentor lain: Sinta Maharani, Dimas Saputra, Lia Angelina, Kevin Halim, Maya Lestari, Fajar Nugroho, Citra Ayuningtyas, (`nama.belakang@kampus.ac.id`). Mentor angkatan 2022 (memandu mata kuliah semester 7–8, Kerja Praktik, Skripsi): Lia Angelina (Manajemen), Kevin Halim (Sistem Informasi), Fajar Nugroho (Teknik Elektro), Teguh Firmansyah (Teknik Informatika), Hendra Gunawan (Bisnis Digital), Yosua Tambunan (Akuntansi) |

Untuk akun baru, daftar dengan NIM yang belum terdaftar, misalnya **`261200123`** (Sistem Informasi 2026) dan email berakhiran `.ac.id`. Setelah daftar, tur pengenalan muncul otomatis.

Akun uji semester lanjut (daftar baru; semester dihitung dari tanggal saat aplikasi dijalankan):

| NIM | Email | Prodi & angkatan | Semester (Desember 2026) |
|---|---|---|---|
| `241100123` | `ti2024.uji@kampus.ac.id` | Teknik Informatika 2024 | 5 |
| `232100045` | `mn2023.uji@kampus.ac.id` | Manajemen 2023 | 7 |

> Data disimpan di variabel `static`. Setelah mengubah kode di `lib/data/`, hentikan aplikasi lalu jalankan ulang (bukan *hot reload*).

## ✅ Pengujian

```bash
flutter analyze
flutter test
```

| File test | Pemilik | Jumlah | Yang diuji |
|---|---|---|---|
| `test/auth_test.dart` | Richie | 300 | Masuk hanya akun terdaftar, Daftar (NIM/email unik, spinner, tautan & halaman Ketentuan penggunaan), layar akun aman keyboard, pengajuan mentor 2 tahap & status berubah tepat waktu, kelola mata kuliah mentor (tambah → menunggu → terverifikasi, lepas, ditolak bila masih memandu, dari Jelajah), tur pengenalan (kartu sambutan, Kembali, indikator titik, denyut terbatas, kartu ringkasan; HP & layar lebar), Onboarding, Profil (label status, manfaat mentor), lencana, Simpanan TabBar (tab kosong → Jelajah/Materi) & dialog Keluar, dialog verifikasi pengajuan, "Tingkat akhir" di Daftar, helper NIM & poin Ketentuan S1, bingkai ilustrasi tema gelap, `LogoSirkel` (ruas tergambar berurutan), `CincinProgres` (setengah lingkaran, animasi nilai, segmen), `PageIndicator` pil, Profil (cincin lencana bersegmen, ubin statistik, lencana bercincin, kartu sorotan mentor), Splash (logo, pil SDG 4 & kontras teksnya, timer), Masuk dengan `MerekSirkel`, Ketentuan bernomor, tur (logo, garis sorotan kuning, lubang pil, ikon explore), pengajuan mentor (indikator tahap, syarat bercentang bulat, manfaat), Simpanan kosong, ikon dialog Keluar, lencana berefek tekan, onboarding tanpa animasi (langsung pindah slide), tur 8 langkah (langkah lihat vs langkah tab, Kembali beserta tab, rail, akun mentor), lencana permanen & kabar lencana baru (banner setelah dialog gabung, tidak dobel), aksi detail lencana ke tempat syaratnya, kartu status mentor "Memandu N sirkel mendatang", uji render 4 ukuran × tema terang/gelap, istilah pengajuan "Sedang ditinjau"/"Memeriksa data…" (Profil, Drawer, label status) dan Manfaat mentor, uji font besar 130% (Masuk, Daftar, Profil peserta & mentor, lencana, pengajuan, Simpanan, tur), nama aplikasi "Sirkel" & ikon launcher (ukuran PNG tiap mipmap, ikon adaptif, latar lingkaran putih), tur bisa dilewati & tombol kembali Android, galat Daftar & pengajuan saat ditekan, tiga kartu mode bertombol radio, nilai Data akademik sejajar, kartu S&K, pil SDG 4 tidak terpotong, `tampilkanDialog` (gerak masuk/keluar, ketuk di luar, hasil), `AngkaBerjalan` (nilai akhir, desimal, pembaca layar), kolom Masuk bergoyang saat ditolak, Daftar dengan animasi dimatikan, judul besar Profil, Simpanan (tab menempel) & Ketentuan, `TombolProses.sukses`, onboarding mengikuti geseran, Splash memudar ke Onboarding (juga mode Kurangi), kolom digit `AngkaBerjalan`, kartu identitas Profil di atas avatar buram, dialog kaca, kartu form kaca Masuk & Daftar, pil indikator Onboarding, kartu tur kaca, perayaan lencana baru sekali, `TombolProses` di Masuk (isian salah, sandi salah, berhasil), puncak pantulan dialog, fokus kolom tanpa mengubah tinggi, lencana belum didapat yang bergoyang, onboarding digeser saat gerak diam menyala, penjaga tombol membal, blur dialog yang naik & turun bertahap (juga pada mode Kurangi dan Kurangi transparansi), SnackBar Urungkan Simpanan yang hilang sendiri, kandidat info singkat (lencana hampir didapat, pengajuan mentor), info singkat yang ditiadakan selama tur dan untuk akun baru, Onboarding potret rata kiri & deskripsi paling banyak tiga baris, cerita Splash (logo, maskot, tiga avatar) & melewatinya dengan ketukan, `MaskotSirkel` (raut, kedip, tidur & bangun, mode Kurangi, pembaca layar), tur saat diketuk (perintah "Ketuk tab …" & tombol pembaca layar di area sorotan, panah & lubang di 4 ukuran, penjelasan langkah lihat, saringan KRS menyala & dipulihkan, denyut langkah tab), form yang tidak memvalidasi hasil kirimannya sendiri (Daftar, Ubah kata sandi), raut maskot (wajah di tengah cincin, dihitung dan diperiksa per piksel) & tanda kecilnya, rumah maskot sebelum masuk, reaksi maskot (setiap reaksi, batas 1,2 detik, prioritas, penahanan 3 detik, gulir, kolom sandi, jam malam, tidur dan "z"-nya, tanda yang berulang paling banyak dua kali, letak "z" di setiap halaman, tekan lama, ketuk tiga kali, hati), tur dengan maskot menyala & dimatikan, kartu tur yang tidak menutupi sorotannya (8 langkah, 4 ukuran, skala teks 100% & 130%, peserta & mentor), tautan Masuk & Daftar di dalam kartu form, syarat mentor sebelum formulir, avatar yang bisa diganti (sheet, tawaran maskot, setiap tempat tampil), Splash bersuara (urutan & waktu setiap suara, frame terlambat, dilewati, mode Kurangi, keadaan diam) |
| `test/shell_test.dart` | Cherish | 336 | MultiProvider & Pengaturan, Drawer/Pengaturan/Bantuan/Tentang, Panduan pengguna (sheet pilihan, 5 langkah, Coba sekarang, kartu sambutan akun baru), Beranda (kartu Mata kuliahmu → sheet Lihat sirkel/Lihat materi, akun semester 5, rekomendasi kosong beraksi, rail tanpa tombol Buat sirkel, sheet → denah), Selector lonceng & Consumer chip Notifikasi, Sirkel Saya TabBar & jadwal per tanggal (tab kosong akun baru → Cari sirkel/Lihat jadwal), sheet sesi, sheet Panduan aplikasi utuh di HP landscape, FAQ S2/S3 & Tentang S1, penilaian aman keyboard, Notifikasi, aksi sesi bersama (`TombolAksiSesi`), ikon navigasi outlined/terisi, `UbinStat`, `UserAvatar` bercincin, `AvatarStack`, `SectionHeader`, Beranda (kartu sorotan & cincin hitung mundur, ubin Materi tuntas & Lencana berikutnya), kepala Drawer, ikon kategori Notifikasi & keadaan kosong, `SesiCard` (blok tanggal dari data, pil mode & lokasi), tab Sirkel Saya berwadah pil, bintang penilaian berkurva pegas, kartu bergrup Pengaturan, `LogoSirkel` di NavigationRail saat maskot dimatikan, tombol Coba sekarang Panduan terlihat tanpa gulir di 360×800 & Panduan tanpa animasi, banner kabar baru (kabar asinkron, tanpa banner untuk gabung/notifikasi awal/layar Notifikasi, tujuan ketuk, geser, antrean, tanpa animasi), tombol kembali Android, teks Panduan & FAQ, Beranda tanpa sesi (kartu ajakan → Jelajah ber-filter), ajakan penilaian berbintang & label makna bintang, ringkasan minggu ini, kartu Lanjut baca (Pembaca di bagian terakhir, urutan Beranda), avatar inisial peserta tanpa foto, kabar & Riwayat sirkel dibatalkan, uji render 4 ukuran × tema terang/gelap, konstanta bersama "Cari sirkel" dan "Tinggal N lagi", uji font besar 130% (Beranda, Sirkel saya, sheet sesi & penilaian, Notifikasi, banner kabar, Drawer, Pengaturan, Panduan, Bantuan), galat penilaian & Atur mata kuliah, teks Beranda tidak terpotong, isi tab di belakang bar navigasi kaca (item terakhir & FAB di atas bar), pindah tab (pudar, getar sekali, tanpa animasi), `SliverJudulBesar` (puncak, digulir, ditarik), tiga mode Gerak & animasi, rail kaca, judul besar Beranda, tarik-untuk-segarkan Beranda & Notifikasi, tab Sirkel saya menempel, inisial avatar utuh pada skala teks 130%, kapsul navigasi (mengecil saat digulir, pil penanda, rail), kabar baru yang memekar dari maskot, latar Beranda dari sampul sesi, lonceng berayun, indikator TabBar, Kurangi transparansi di Pengaturan, Drawer kaca, bentuk `KapsulPesan` (lebar mendahului tinggi), kabar beruntun yang berganti isi, pulau aksi (tanpa menambah notifikasi & badge, menunggu kabar), daftar konfirmasi pulau aksi vs SnackBar, seret kapsul navigasi, ganti tema melingkar, zoom Sirkel saya, `CincinTarik`, penjaga tombol membal, rail tanpa gulir di 5 ukuran layar (termasuk iPhone landscape) & skala teks 130%, jarak keempat sudut label tab ke tepi pil, inisial avatar bertumpuk, kabar & konfirmasi singkat terhadap area aman, kapsul tab, bar aksi, dan keyboard, konfirmasi & SnackBar yang tampil bersamaan, pindah tab tanpa lapisan opasitas di atas kaca, info singkat (letak & ruang isi di setiap tab, melebur saat digulir, sentuhan menembus area kosong, sembunyikan, tujuan ketukan, pengajuan yang ditinjau, mode Kurangi), kabar di keempat tab tanpa mengubah info singkat, kabar yang bertahan saat SnackBar muncul atau halaman lain dibuka, rumah maskot (letak di 12 halaman, digulir, dialog, sheet, Drawer & tur, satu yang hidup, sapaan, pesan pada skala teks 130%, sakelar, satu maskot dari Splash ke Onboarding), pesan maskot (bahan, bingkai, tekan, tarik, lempar, kartu, gerak yang disela, berganti isi, waktu yang berhenti, pembaca layar), tombol kembali yang menutup kartu dulu, sheet Kenalan dengan maskot (dari Bantuan & FAQ, peragaan setiap baris, maskot dimatikan), `IkonJamPasir` (satu putaran, syarat berhenti, tempat pakainya, berganti menjadi centang), `DialogProses` (letak & lebar kartu), kapsul judul (batas muncul & hilang, satu judul bagi pembaca layar, tidak menabrak tombol), kepala halaman sebelum & sesudah digulir, jalur di balik bar, penanda tab (ketuk, seret, batal, balik arah, kepekatan, kontras), jumlah kaca cair per layar, menggulir halaman yang menutup kartu maskot (daftar, baris chip, area kosong, roda mouse, trackpad) & ketukan yang tidak menembusnya, kartu sesi Beranda yang membuka Detail sirkel, konfirmasi yang mendahului kabar lencananya, Pengaturan ringkas (tiga sheet, nilai di barisnya, muat tanpa menggulir di 360×800, sakelar Suara), rumah maskot di rail (keempat tab di 4 ukuran, lebar judul, area ketuk, panel per tab, pesan & urutan suaranya, tur, Drawer, HP diputar, rail pendek, reaksi, pembaca layar), kapsul judul di keempat kepala yang menyatu (dua ukuran, terang & gelap, skala teks 130%), ketuk tab yang aktif (bar & rail, daftar panjang, disela sentuhan, saringan, panel maskot, animasi mati), deretan Mata kuliahmu sampai tepi layar |
| `test/jelajah_test.dart` | Justin | 374 | SirkelProvider (gabung/keluar/bentrok/penuh/lewat), Selector Detail Sirkel, Jelajah per tanggal, FAB Buat sirkel di semua ukuran, chip satu baris, filter mata kuliah (InputChip, dari Beranda akun semester 5), keadaan kosong dengan aksi, Filter (tanggal, jam, kursi), Detail Sirkel (SliverAppBar, mentor terverifikasi, profil mentor, laporkan, sirkel tidak ditemukan → Kembali ke Jelajah), dialog Gabung, denah, sheet aman keyboard, `showSheetPilihan`, tema gelap, `LabelStatus` (juga di lebar sempit), `BarAksiBawah`, `AppMotion`, `WarnaSirkel` (kedua tema, kontras ≥ 4,5:1), `KetukMengecil`, `MasukBertahap`, `SirkelCard` (bar keterisian, pil sisa kursi, tanpa overflow di kartu sempit), `LingkaranKursi`, badge filter (juga di judul sheet Filter), profil mentor (cincin rating, tanpa cincin bila belum ada ulasan), laporan, pin denah, `IkonSimpan`, `InfoRow`, `LingkaranKursi` berefek tekan, test penjaga aturan kode, Detail saat sesi berlangsung (anggota/bukan anggota/mentor), dialog bentrok dengan sesi yang dipandu, pencarian nama mentor & kode mata kuliah, getar halus (gabung, simpan), Urungkan simpanan Detail Sirkel, sheet sesi dari Detail tanpa "Lihat detail sirkel", menu mentor Ubah/Batalkan (konfirmasi, hanya sebelum mulai), Ajak teman (Clipboard, juga dari dialog gabung), Detail sirkel dibatalkan & label di Simpanan, chip KRS saya (irisan, badge, keadaan kosong, dimatikan oleh Atur ulang), uji render 4 ukuran × tema terang/gelap, penjaga Getar/Clipboard/skala teks, satu pintu Clipboard, uji font besar 130% (Jelajah, Filter, Detail peserta/mentor/dibatalkan, dialog gabung & bentrok, profil mentor, Laporkan, denah), chip bermenu Mode & Waktu, menu urutan, FAB mengecil, tinggi kartu mengikuti isi, teks Jelajah tidak terpotong, transisi halaman & geser dari tepi kiri, gulir memantul, `KacaBuram`, gaya animasi sheet, `UkuranHalus` (Filter, FAB, dan profil mentor dengan animasi dimatikan), kontras bar kaca, seret dengan mouse, kolom cari & chip menempel, tombol Batal, tarik-untuk-segarkan, menu konteks kartu, jadwal kartu utuh di kartu tersempit, pin & lantai denah, denah yang diam & di tengah (4 ukuran, tulisan utuh di dalam ruangnya, rute kelima tujuan), varian & tepi `KacaBuram`, sorot sentuh, `TombolKaca`, `RuteZoom` (letak awal, tarik untuk menutup, mode Kurangi), sheet & menu kaca, kontras setiap bahan kaca, puncak & lama pegas `AppMotion.membal`, `KurvaMembal`, ketukan cepat & batal saat menggulir, `ReaksiGulir`, `GerakDiam` (bawaan mati, setiap syarat berhenti), urutan bentuk `TombolProses`, FAB membesar menjadi Buat sirkel, penjaga tombol membal, matriks warna & kekuatan kaca, hint kolom cari utuh, penjaga `SnackBarAction` & SnackBar Urungkan (4 detik, pembaca layar, pindah tab/halaman), bentuk menu (titik tiga, Jelajah, dropdown; terang & gelap), kaca cair (aset & shader terdaftar, cadangan tanpa shader & solid, kontras di enam sampul, ukuran optik, cahaya tepi, batas enam kaca, tempat pakainya), sampul Detail sirkel penuh di HP, kaca isi (kepekatan lapisan, kesetaraan tema, `BentukKaca`, kontras di semua sampul & ilustrasi, dua tema) & latar halaman setiap route, cincin latar (letak & warna busur), alas kaca (shader, letak saat digulir, tekan, cadangan, kontras di atas setiap busur), geseran & kepekatan yang tidak melompat, satu garis tepi, bayangan kartu & tombol, kilau bar, ukuran gambar latar matang, panel pintasan maskot (gerak, ukuran, cara menutup, antrean, mode Kurangi) & sapaan otomatis (sekali, syarat, sakelar, akun berganti), fakta acak (jadwal, layar, prioritas, larangan, "Satu lagi"), kaca kapsul tab & info singkat, suara maskot lewat perekam panggilan (aset, urutan & waktu suara setiap pesan terhadap geraknya, gerak yang disela, dilempar, diganti, ditahan dialog, satu frame yang terlambat, jarak 150 ms, semua keadaan diam), pesan yang tumbuh dari kapsul judul (frame pertama & terakhir di sepuluh halaman, suara, disela, rumah yang berganti di tengah gerak, tombol yang menyingkir), satu pengali kecepatan gerak maskot |
| `test/buat_sirkel_test.dart` | Ethan | 291 | Kurikulum & pemetaan NIM, akun terdaftar, KRS/transkrip/IPK, label semester "Tingkat akhir", syarat mentor, sirkel per tanggal & bentrok, sirkel semester 1–8 per prodi (mentor sudah lulus, tanpa sesi tumpang tindih, akun uji semester 5 & 7), notifikasi otomatis, Buat Sirkel (DatePicker, TimePicker termasuk render di HP landscape, durasi, bentrok), materi konten asli semester 1–8 (id `m-<kode>`, kode di materi pemrograman), MateriProvider (termasuk getter progres baca), "KRS saya" akun semester 5 & 7, selesai dibaca, DropdownMenu Ruang Materi, Detail Materi & Pembaca (route `/pembaca-materi`; materi tidak ditemukan → Kembali ke Ruang materi; tabel lebar & kode panjang, thumbnail carousel tanpa overflow saat digeser), `Konfeti`, `EmptyState` dengan `IlustrasiKursi`, sheet Materi tuntas (Cari sirkel / Jelajahi sirkel / Kembali ke materi), bar progres MateriCard, cincin bagian Detail Materi, Buat Sirkel berkartu (urutan kolom, SnackBar terbit, sampul terpilih, keadaan kosong mentor, dialog berikon), ubin sampul berefek tekan, Pembaca tanpa animasi (langsung pindah bagian), bentrok terpadu (sesi diikuti & dipandu), terbit tanpa sukses palsu (`HasilTerbit`), batas sirkel sesuai data, keluar ditolak setelah sesi dimulai, catatan lencana per akun, Urungkan simpanan Detail Materi, teks Materi baku, getar materi tuntas & terbit, keanggotaan akun contoh dari daftar anggota, invarian tanpa bentrok untuk setiap akun terdaftar, peserta generator tanpa akun (jumlah sesuai aturan, tidak bisa masuk, NIM/email unik), notifikasi lencana contoh, ubah sirkel (jadwal & kuota, bentrok, kuota di bawah anggota, sudah dimulai), batalkan sirkel (tersembunyi dari daftar, bentrok, jam belajar; tetap di Simpanan & Riwayat; kabar ke anggota), ringkasan minggu ini, materi terakhir dibaca, Buat Sirkel mode ubah (form terisi, mata kuliah terkunci, aman keyboard), uji render 4 ukuran × tema terang/gelap, teks Buat sirkel & Materi, deretan thumbnail Pembaca dan sel MateriCard ikut skala teks, uji font besar 130% (Ruang materi, Detail materi, Materi tuntas, Pembaca, Buat sirkel mode buat & ubah), galat & gulir Buat sirkel, pilihan tunggal Ruang materi, Pembaca imersif (bar menyingkir/kembali, tetap tampil tanpa animasi atau dengan pembaca layar), kepala Detail materi melar, pratinjau Buat sirkel bersilang pudar, filter Ruang materi menempel, menu konteks kartu materi, judul besar & tanda tekan kolom Buat sirkel, momen terbit, `EmptyState` masuk, kartu materi membesar menjadi Detail materi, latar & tombol kaca Detail materi dan Pembaca, pratinjau Buat sirkel di atas sampul buram, terbit membesar menjadi Detail sirkel, arah & batas angka kuota, terbit yang ditolak tanpa centang, kursi `IlustrasiKursi` masuk satu per satu, layar kosong diam pada mode Kurangi, Pembaca tanpa gerak diam, penjaga tombol membal, SnackBar Urungkan materi yang hilang sendiri, bar kaca Pembaca bergeser tanpa lapisan opasitas, pemilihan info singkat (urutan, aturan per tab, sesi 60 & 120 menit, batas 7 hari, yang disembunyikan), isi `CincinProgres` & teks `LingkaranKursi` yang tidak menyentuh tepi, info MateriCard utuh pada skala teks 130%, slider & stepper kuota 2–50, `LingkaranKursi` berkursi banyak (ukuran titik, wajah terbaru, lama kemunculan), `PesanSingkat` setiap jenis kabar (panjang & tidak terpotong di 360 px pada skala teks 130%), setiap layar berlatar satu gambar tanpa blur di dalam kartunya, alas kaca di setiap layar (4 ukuran × 2 tema, ukuran & letak sama dengan cadangannya, teks ≥ 12 px dari tepi kartu), jarak antarkartu ≥ 12 px & satu garis tepi per kartu, label ubin profil mentor utuh di 360 px, tepi kolom mata kuliah, isi pintasan maskot di setiap layar (kalimat, aksi, tujuan, peserta & mentor), kumpulan fakta maskot (24 fakta, urutan acak tanpa pengulangan, utuh di 360 px), progres materi per bagian (dilompati, "Baca yang terlewat", tuntas), sebaran jadwal sirkel 1–42 hari |

Total **1.301 test** (dihitung dari blok `test`/`testWidgets`, termasuk test yang dibuat dalam perulangan). Uji render memasang setiap layar, sheet, dan dialog (dibuka lewat tombolnya, seperti di aplikasi) di 4 ukuran × tema terang & gelap dan gagal bila ada *BOTTOM/RIGHT OVERFLOWED*. Ukuran HP mengikuti perangkat nyata: 360×800 dan 915×412 (Pixel 8 landscape) dengan padding sistem atas & bawah 24 (status bar dan nav bar); tablet 768×1024 dan desktop 1280×800 tanpa padding. Layar berisi kolom juga diuji di 915×412 dengan keyboard tiruan. Tinggi keyboard tiruan mendekati Gboard di Pixel 8: 300 di HP potret dan 200 di HP landscape; selama keyboard tampil padding bawah (nav bar) tertutup keyboard. **Uji font besar** (grup "font besar", paling akhir di setiap file test) memuat font aplikasi Plus Jakarta Sans, mengatur skala teks sistem 1,3, lalu memasang layar di 360×800 dan 915×412 × tema terang & gelap; isi yang bisa digulir digulir sampai ujung agar item yang dibangun belakangan ikut diperiksa.

**Test penjaga aturan kode** (`jelajah_test.dart`, grup "aturan kode") membaca semua file `lib/**/*.dart` dan gagal, dengan menyebut file dan barisnya, bila ada `Color(0x…)` atau `Colors.<warna>` (selain `Colors.transparent`) di luar `lib/core/theme/`, `BoxShadow`, animasi `.repeat(` di luar `lib/features/tur/` dan `gerak_diam.dart`, atau `Duration(milliseconds: …)` di `lib/features/` dan `lib/shared/` di luar daftar pengecualian bernama yang dicatat di test beserta alasannya. Sejak Iterasi 9 test ini juga memastikan `HapticFeedback` hanya dipanggil di `core/constants/app_haptik.dart`, `Clipboard.setData` hanya di `sirkel/ajak_teman.dart`, `MethodChannel` hanya di `core/utils/suara.dart`, dan skala teks tidak dibatasi (`withClampedTextScaling`/`TextScaler.noScaling` hanya di pengecualian bernama, saat ini tidak ada). Penjaga lain: `BackdropFilter` hanya di `kaca_buram.dart`, `ImageFiltered` hanya di `latar_buram.dart`, `CupertinoPageTransitionsBuilder` hanya di `transisi_halaman.dart`, `splashFactory` hanya di `app_theme.dart`, `AnimatedSize` hanya di `ukuran_halus.dart`, `showModalBottomSheet` hanya di `sheet_form.dart`, `ImageFilter.shader` hanya di `kaca_cair.dart`, bayangan kaca hanya di `kaca_buram.dart`, `cair: true` hanya di berkas yang terdaftar, `LatarHalaman` hanya dipasang `app_routes.dart` & `main_shell.dart`, `Card` hanya di `kartu_kaca.dart` dan tidak berwarna solid sendiri, gaya menu hanya di `lib/core/theme/` dan `menu_kaca.dart`, `AppBar(` hanya di pengecualian bernama (Detail materi, Pembaca, Denah), dan `showDialog` tidak dipanggil langsung (`auth_test.dart`; semua dialog lewat `tampilkanDialog`). **Penjaga tombol membal** (`test/bantuan_gerak.dart`, dipakai keempat file test) memasang layar lalu memastikan setiap tombol, tombol ikon, chip, dan FAB yang aktif berada di dalam `KetukMengecil`. Dengan begitu aturan tampilan tetap terjaga saat kode diubah lagi.

Setiap test memanggil `DummyData.resetUntukTes()` di `setUp`, sehingga data selalu mulai dari kondisi awal. Tanggal sirkel contoh dibuat relatif terhadap waktu reset, jadi hasil test tidak bergantung pada tanggal test dijalankan. Test layar dipasang lewat helper `pasangDenganProvider` (semua provider aplikasi, Nadia sudah masuk).

## 📁 Struktur Folder

```
lib/
├── main.dart              # Entry point
├── app.dart               # SirkelApp: tema terang/gelap, locale id, route
├── core/
│   ├── constants/         # AppAssets, AppSizes, AppStrings, AppMotion
│   ├── theme/             # Tema Material 3 (light & dark), transisi halaman, zoom kartu, perilaku gulir
│   └── utils/             # Helper responsif (breakpoint 600/840), binding gerak, suara
├── data/
│   ├── models/            # AppUser, Akun, Sirkel, Sesi, Materi, BagianMateri, Notifikasi, DataAkademik, ...
│   ├── konten/            # Konten asli materi per prodi (*_lanjut.dart: semester 5–8)
│   ├── util/              # waktu_data.dart: format tanggal & jam (satu sumber), tahun akademik
│   └── dummy/             # Data contoh di memori: akademik, kurikulum, akun, sirkel, dummy_data
├── state/                 # Provider: Auth, Sirkel, Materi, Notifikasi, Pengaturan + ProviderAplikasi
├── features/              # Satu folder per fitur
│   ├── splash/ onboarding/ auth/ profil/ tur/
│   ├── shell/ beranda/ notifikasi/ sirkel_saya/ pengaturan/
│   ├── jelajah/ sirkel/
│   └── materi/ buat_sirkel/ maskot/
├── routes/                # Named routes terpusat (AppRoutes), gambar latar setiap route
└── shared/widgets/        # Widget bersama: SirkelCard, SesiCard, MateriCard, LabelStatus, BarAksiBawah,
                           # BingkaiIlustrasi, AppTextField, SheetForm, EmptyState, IkonSimpan,
                           # KacaBuram, SliverJudulBesar, tampilkanDialog, AngkaBerjalan, dll.

assets/                    # Logo, ilustrasi, avatar, sampul, suara, font
shaders/                   # kaca_cair.frag, kaca_isi.frag
docs/screenshots/          # Gambar untuk README
test/                      # auth, shell, jelajah, buat_sirkel
```

Setiap fitur menyimpan teksnya di `*_strings.dart`, warna diambil dari `Theme.of(context).colorScheme` (tanpa warna tetap di widget), ukuran dari `AppSizes`, durasi animasi dari `AppMotion`, serta format tanggal & jam dari `waktu_data.dart`. Sebagian aturan ini diperiksa otomatis oleh test penjaga aturan kode (lihat Pengujian).

## 🌿 Alur Git

- `main`: versi stabil
- `dev`: tempat menggabungkan pekerjaan anggota; satu commit per butir (`jenis(lingkup): ringkasan [6-X1]`)
- Perubahan masuk ke `main` lewat Pull Request dari `dev`, setelah `flutter analyze` dan `flutter test` bersih

## 📄 Lisensi

Dirilis di bawah [MIT License](LICENSE). Font Plus Jakarta Sans menggunakan [SIL Open Font License](assets/fonts/OFL.txt).
