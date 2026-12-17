<p align="center">
  <img src="assets/images/logo.png" alt="Logo Sirkel" width="120">
</p>

<h1 align="center">Sirkel</h1>

<p align="center">
  Aplikasi mobile untuk belajar bareng mentor sebaya. Proyek ini mendukung <b>SDG 4: Pendidikan Berkualitas</b>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart" alt="Dart">
  <img src="https://img.shields.io/badge/Material-3-757575?logo=materialdesign" alt="Material 3">
  <img src="https://img.shields.io/badge/tests-242-brightgreen" alt="242 test">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License">
</p>

---

## 📖 Tentang Sirkel

Banyak mahasiswa kesulitan di mata kuliah tertentu tapi sungkan bertanya ke dosen. **Sirkel** mempertemukan mereka dengan **kakak tingkat (mentor sebaya)** dalam kelompok belajar kecil yang disebut *sirkel*. Pengguna bisa:

- 🎓 **Mendaftar dengan NIM**: program studi, angkatan, dan KRS diambil dari data akademik kampus (simulasi SIAKAD), bukan diinput manual
- 🔍 **Menemukan sirkel** sesuai mata kuliah, jadwal, dan mode belajar (online/offline)
- ✅ **Belajar dengan mentor terverifikasi**: mentor hanya bisa membuka sirkel untuk mata kuliah yang nilainya minimal A- dan sudah semester 3 ke atas
- ⭐ **Mengenal mentor sebelum bergabung** lewat profil mentor, nilai, jumlah sesi, rating, dan ulasan peserta
- 📅 **Mengatur jadwal** per hari seperti kalender, lalu menilai mentor setelah sesi
- 📚 **Membaca dan menyimpan materi** yang dibagikan mentor
- 🏅 **Memantau progres** lewat statistik dan lencana yang terbuka sesuai aktivitas
- 🏆 **Mendapat manfaat sebagai mentor**: jam membimbing tercatat, rating, dan Sertifikat Mentor Sebaya

> Aplikasi ini berfokus pada **front-end**. Semua data berupa *dummy data* di memori (`lib/data/dummy/`) dan belum terhubung ke backend. Aksi yang membutuhkan server disimulasikan (lihat [Simulasi tanpa backend](#-simulasi-tanpa-backend)).

## 👥 Tim Pengembang

Tim **SirkelKomting**, mata kuliah Mobile Front-End.

| Nama | NIM | Bagian |
|---|---|---|
| Richie Sanjiro | 241110236 | Aset, Splash & Onboarding, Masuk & Daftar, Profil, Lencana, Simpanan |
| Cherish Evangeline | 241110597 | Navigasi adaptif, Beranda, Notifikasi, Sirkel Saya & detail sesi |
| Justin Wisely | 241110868 | Tema Material 3, Jelajah & Filter, Detail Sirkel, Gabung & Keluar sirkel |
| Ethan Wilbert | 241110939 | Lapisan data, Ruang & Detail Materi, Pembaca materi, Buat Sirkel |

### Pembagian task

**Iterasi 5 (UAS, perbaikan dari masukan dosen)**

| Anggota | Butir | Test |
|---|---|---|
| Richie | 5-R1 Lencana fleksibel · 5-R2 Ubah profil lengkap & ubah kata sandi · 5-R3 Status & manfaat mentor di kepala Profil · 5-R4 Daftar dengan NIM · 5-R5 Pengajuan mentor per mata kuliah · 5-R6 Detail interaksi akun & profil | `auth_test.dart` |
| Cherish | 5-C1 Hierarki kartu sesi Beranda · 5-C2 `SesiCard` seragam · 5-C3 Jadwal per hari · 5-C4 Mata kuliah dari KRS & chip Notifikasi · 5-C5 Sheet sesi offline & penilaian mentor · 5-C6 Bahasa Indonesia widget bawaan · 5-C7 Detail interaksi Beranda, jadwal, notifikasi | `shell_test.dart` |
| Justin | 5-J1 Hierarki `SirkelCard`, anggota & sisa kursi · 5-J2 Urutan filter & chip Jelajah · 5-J3 Dialog Gabung landscape · 5-J4 Detail Sirkel: label statis, mentor terverifikasi, profil mentor · 5-J5 Laporkan sirkel · 5-J6 Pola gerak bersama (`AppMotion`) & detail interaksi Jelajah/Detail Sirkel | `jelajah_test.dart` |
| Ethan | 5-E1 Lapisan data akademik, mentor, ulasan, jam belajar · 5-E2 `MateriCard` & Detail Materi · 5-E3 Buat Sirkel lengkap · 5-E4 Pratinjau langsung Buat Sirkel & detail interaksi materi | `buat_sirkel_test.dart` |

**Iterasi sebelumnya**

| Anggota | Task 1 | Task 2 | Task 3 |
|---|---|---|---|
| Richie | Responsif & orientasi autentikasi (dua panel, RichText), validasi & kekuatan sandi | Profil interaktif: lencana dinamis, status mentor, Simpanan (geser hapus & Urungkan) | Pengujian & perbaikan (`auth_test.dart`) |
| Cherish | Navigasi adaptif & Beranda (carousel, kartu sesi, sheet detail sesi) | Notifikasi (filter kategori, geser tandai dibaca) & jadwal Sirkel Saya dinamis | Pengujian & perbaikan (`shell_test.dart`) |
| Justin | Responsif & orientasi Jelajah dan Detail Sirkel, tema Material 3 | Pencarian, filter, urutan & riwayat; gabung (deteksi jadwal bentrok) & keluar sirkel | Pengujian & perbaikan (`jelajah_test.dart`) |
| Ethan | Lapisan data dinamis: jadwal, notifikasi otomatis, persetujuan mentor | Pembaca materi, Detail Materi responsif, Buat Sirkel khusus mentor | Pengujian & perbaikan (`buat_sirkel_test.dart`) |

## 📱 Tampilan

| Beranda | Jelajah | Detail Sirkel | Profil |
|---|---|---|---|
| <img src="docs/screenshots/beranda.png" width="200" alt="Beranda"> | <img src="docs/screenshots/jelajah.png" width="200" alt="Jelajah"> | <img src="docs/screenshots/detail_sirkel.png" width="200" alt="Detail Sirkel"> | <img src="docs/screenshots/profil.png" width="200" alt="Profil"> |

| Tablet | HP landscape |
|---|---|
| <img src="docs/screenshots/tablet.png" width="420" alt="Tampilan tablet"> | <img src="docs/screenshots/landscape.png" width="420" alt="Tampilan HP landscape"> |

## ✨ Fitur

### Akun & data akademik
| Fitur | Keterangan |
|---|---|
| **Splash & Onboarding** | Tiga halaman pengenalan bergambar, ilustrasi bergeser sedikit lebih lambat dari teks (parallax ringan), tombol Lewati, tata letak landscape |
| **Masuk** | Validasi email kampus (`.ac.id`) dan kata sandi, sheet **Lupa kata sandi**, teks "Daftar" yang bisa diketuk (RichText) |
| **Daftar dengan NIM** | Nama, **NIM** (9 digit, dicek ke data akademik), email kampus, kata sandi dengan **indikator kekuatan**, persetujuan ketentuan. Begitu NIM dikenali, muncul kartu "Prodi · Angkatan · N mata kuliah di KRS". Semua akun mulai sebagai peserta |
| **Ubah profil** | Nama bisa diubah; email kampus, NIM, prodi, dan angkatan hanya-baca (dari akun kampus & data akademik); **Ubah kata sandi** (sandi lama, sandi baru + indikator, konfirmasi) |
| **Dua panel** | Di layar lebar (≥ 840 px), Masuk dan Daftar tampil berdampingan dengan panel identitas aplikasi |

### Belajar
| Fitur | Keterangan |
|---|---|
| **Beranda** | Sapaan, kartu sesi terdekat, carousel **Mata kuliahmu dari KRS** (keterangan "KRS 2026/2027 Ganjil", bisa dipilih yang tampil), rekomendasi sirkel, lonceng dengan badge belum dibaca |
| **Kartu seragam** | `SirkelCard`, `SesiCard`, kartu Hari ini, dan `MateriCard` memakai hierarki yang sama: MATA KULIAH → judul → avatar + nama mentor → waktu/lokasi. Anggota tampil maksimal 3 avatar + "+N", kursi ditulis "Sisa N kursi" atau "Penuh" |
| **Jelajah** | Pencarian langsung, chip cepat (Online, Offline, Minggu ini), jumlah hasil, sheet Filter (mata kuliah urut abjad, mode, hari, kursi tersisa), **urutkan** (paling sesuai, jadwal terdekat, kursi terbanyak, rating mentor), dan **riwayat 5 pencarian terakhir** |
| **Detail Sirkel** | Label mode & level statis, kartu mentor dengan **"Terverifikasi · Nilai A Kalkulus I"** dan rating dari ulasan, **profil mentor** (mata kuliah terverifikasi + nilai, sesi dipandu, ulasan), jadwal & lokasi ("Di area kampus" untuk offline), anggota, simpan, gabung dengan **peringatan jadwal bentrok**, keluar sirkel, menu ⋮ **Laporkan sirkel** |
| **Sirkel Saya** | Jadwal **per hari** seperti kalender (selalu satu tanggal terpilih, tombol "Sesi berikutnya" bila kosong), sesi 14 hari ke depan dari sirkel yang diikuti; kartu **"Bagaimana sesi … kemarin?"** untuk memberi nilai mentor; tab daftar sirkel |
| **Detail sesi** | Waktu, lokasi, mentor, salin tautan; "Masuk sesi" (online) aktif 15 menit sebelum mulai sampai sesi selesai; "Lihat lokasi" (offline) bisa kapan saja |
| **Penilaian mentor** | 5 bintang (wajib) dan komentar opsional; ulasan langsung masuk ke profil mentor |
| **Materi** | Ruang materi berfilter mata kuliah, Detail Materi (MATA KULIAH → judul → format/halaman/waktu → pengunggah), **pembaca materi** dengan bilah progres, penanda tersimpan di kartu |
| **Buat Sirkel** | **Khusus mentor terverifikasi.** **Pratinjau kartu langsung** (ketuk untuk memilih sampul), mata kuliah hanya yang sudah diverifikasi, judul, deskripsi (20–200 karakter), mode, lokasi (platform online atau ruang kampus), hari Sen–Sab, jam (time picker 24 jam), kuota |

### Progres & kabar
| Fitur | Keterangan |
|---|---|
| **Notifikasi otomatis** | Pengingat sesi terdekat, kabar gabung, sirkel diterbitkan, pengajuan dan persetujuan mentor, laporan diterima; **filter kategori** (Semua, Sesi, Sirkel, Akun) dengan **badge angka** belum dibaca, **Tandai semua dibaca**, dan **geser untuk tandai dibaca** |
| **Profil** | Avatar (inisial untuk akun baru), statistik (jam belajar dihitung dari sesi yang diikuti), ubah profil, status mentor tampil sekali di kepala profil, tombol **Jadi mentor** untuk peserta, keluar akun |
| **Manfaat mentor** | Kartu khusus mentor: sesi dipandu, jam membimbing, rating, dan progres **Sertifikat Mentor Sebaya** (minimal 10 jam) dengan pratinjau & unduh (simulasi) |
| **Lencana dinamis** | 6 lencana dengan syarat yang dihitung dari aktivitas, progres "3/4", urutan otomatis, sheet detail; jumlah kolom mengikuti lebar layar (3–6) |
| **Simpanan** | Sirkel dan materi yang disimpan (terakhir disimpan di atas); **geser untuk hapus** dengan **Urungkan** ke posisi semula |

### Validasi mentor per mata kuliah

```mermaid
flowchart LR
    P[Peserta] -->|Jadi mentor di Profil<br/>atau ketuk Buat sirkel| F[Form pengajuan:<br/>pilih mata kuliah<br/>yang lolos syarat]
    F -->|Ajukan| M[Sedang diverifikasi]
    M -->|disetujui otomatis<br/>setelah 30 detik| T[Mentor terverifikasi]
    T -->|hanya untuk mata kuliah<br/>yang diverifikasi| B[Buat Sirkel]
```

Syarat setiap mata kuliah: **nilai minimal A-** di transkrip dan **minimal semester 3**. Di form pengajuan, mata kuliah yang belum lolos tetap tampil tetapi nonaktif dengan alasannya ("Nilai B (minimal A-)", "Belum menempuh mata kuliah ini", "Minimal semester 3").

| Status | Saat mengetuk "Buat sirkel" |
|---|---|
| Peserta | Dialog "Khusus mentor" dengan tombol **Ajukan jadi mentor** yang membuka form pengajuan |
| Sedang diverifikasi | Dialog "Pengajuan sedang ditinjau"; form tidak terbuka |
| Mentor | Form Buat Sirkel terbuka, dropdown hanya berisi mata kuliah terverifikasi |

### Detail interaksi & animasi

Setiap kali pengguna mengubah pilihan, tampilan memberi umpan balik gerak yang halus. Semua durasi dan kurva diambil dari `AppMotion` (150/250/350 ms, `easeOutCubic`) dan otomatis mati bila pengaturan **kurangi gerak** aktif.

| Layar | Umpan balik |
|---|---|
| Jelajah & Detail Sirkel | Sampul kartu terbang ke header Detail (Hero), "Sisa N kursi" berhitung turun saat gabung, avatar muncul/menghilang di baris anggota, ikon simpan berganti dan berdenyut, hasil pencarian memudar masuk |
| Sirkel Saya & Notifikasi | Pil tanggal bergeser ke tanggal terpilih, daftar sesi dan strip minggu bergeser sesuai arah, bintang penilaian terisi berurutan, notifikasi yang dibaca memudar |
| Akun & Profil | Bilah kekuatan sandi memanjang dan berganti warna saat mengetik, kartu data akademik muncul saat NIM dikenali, angka statistik berhitung naik, tombol "Ajukan N mata kuliah" |
| Buat Sirkel & Materi | Pratinjau kartu langsung berubah sesuai isian (sampul, mata kuliah, judul, mode, hari, jam, kuota), kolom lokasi berganti sesuai mode, angka kuota bergeser, sampul materi terbang ke Detail Materi |

## 🧪 Simulasi tanpa backend

| Aksi | Yang terjadi di aplikasi |
|---|---|
| Data akademik (SIAKAD) | Semua NIM 9 digit valid: digit 1–2 = angkatan (20xx), digit 3–4 = prodi (11 TI, 12 SI, 13 Bisnis Digital, 14 Teknik Elektro, 21 Manajemen, 22 Akuntansi; kode lain dipetakan ke `kode % 6`). Semester dihitung dari angkatan & tanggal (Ganjil Sep–Feb, Genap Mar–Agu). KRS = kurikulum prodi semester berjalan; transkrip semester sebelumnya dengan nilai deterministik + IPK. Ditolak bila angkatan belum dimulai atau semester > 14 |
| Akun | Hanya akun terdaftar yang bisa masuk (email kampus `.ac.id`, NIM & email unik). Masuk/daftar disimulasikan ±800 ms |
| Sirkel | Satu sirkel = satu sesi pada tanggal & jam tertentu (90 menit). Tanggal contoh relatif terhadap saat aplikasi dibuka (3 hari lalu–21 hari ke depan) |
| Verifikasi mentor | Syarat nilai & semester dicek di aplikasi; pengajuan disetujui otomatis **30 detik** kemudian (simulasi verifikasi tim akademik), lalu muncul notifikasi |
| Sertifikat Mentor Sebaya | Tersedia setelah 10 jam membimbing; "Unduh" hanya menampilkan SnackBar "Sertifikat diunduh (simulasi)" |
| Penilaian & laporan | Ulasan dan laporan disimpan di memori; laporan memunculkan notifikasi "sudah diterima" |
| Kata sandi | Disimpan di memori (akun demo: `sirkel123`); Ubah kata sandi mengecek sandi lama |
| Kirim tautan Lupa kata sandi | Email divalidasi, lalu SnackBar "tautan terkirim" |
| Masuk sesi / Lihat lokasi | SnackBar "Membuka …" (tanpa membuka aplikasi rapat atau peta) |
| Data (gabung, simpan, notifikasi, profil) | Tersimpan di memori selama aplikasi berjalan; kembali ke awal setelah aplikasi dijalankan ulang |

## 📐 Responsif & orientasi

| Lebar layar | Navigasi | Tata letak |
|---|---|---|
| < 600 px (HP) | `NavigationBar` di bawah, tombol Buat sirkel di Jelajah | Grid sirkel 1 kolom, grid materi 2 kolom |
| 600–839 px (tablet) | `NavigationRail` di kiri, tombol Buat sirkel di rail | Grid sirkel 2 kolom, materi 3 kolom |
| ≥ 840 px (desktop) | `NavigationRail` di kiri, tombol Buat sirkel di rail | Grid sirkel 3 kolom, materi 4 kolom, Masuk/Daftar dua panel |

Di **HP landscape** (lebar besar tetapi tinggi < 600 px), header Detail Sirkel dipendekkan, dialog Gabung disusun berdampingan (ilustrasi di kiri, teks di kanan), statistik dan lencana Profil berdampingan dengan tinggi yang sama, dan thumbnail pembaca materi disembunyikan agar konten tetap terbaca. Di layar lebar, Buat Sirkel menampilkan form di kiri dan pratinjau kartu di kanan. Ukuran yang diuji: 360×800, 932×430, 768×1024, dan 1280×800.

## 🧩 Materi pertemuan 1–7 di proyek ini

| Materi | Contoh penerapan |
|---|---|
| Scaffold & widget dasar | Semua layar; `Text`, `Icon`, `Image.asset`, `CircleAvatar` (`UserAvatar`) |
| RichText | Teks "Daftar" yang bisa diketuk, notifikasi dengan bagian tebal (`Text.rich`) |
| Reusable widget | `SirkelCard`, `MateriCard`, `UserAvatar`, `InfoRow`, `EmptyState`, `CoverImage`, `SectionHeader` |
| Material 3 | `ColorScheme.fromSeed`, `SegmentedButton`, `FilterChip`/`ChoiceChip`/`InputChip`, `Badge.count`, `SearchBar`, `CarouselView`, `NavigationBar`/`NavigationRail`, `showTimePicker`, `LinearProgressIndicator` |
| Layout single-child | `Container`, `Padding`, `SizedBox`, `Center`, `Align`, `ConstrainedBox` |
| Layout multi-child | `Row`, `Column`, `Stack` + `Positioned`, `Wrap`, `ListView`, `GridView`/`SliverGrid`, `PageView`, `Expanded`, `OverflowBar`, `Dismissible` |
| Responsif | `MediaQuery`, `LayoutBuilder`, breakpoint 600/840, orientasi, konten dan sheet dengan lebar maksimum di layar lebar, jumlah kolom lencana dari lebar |
| Animasi implisit | `AnimatedSwitcher`, `AnimatedContainer`, `AnimatedAlign`, `AnimatedSize`, `AnimatedScale`, `AnimatedOpacity`, `TweenAnimationBuilder`, `Hero` (pola bersama di `AppMotion`) |

## 🛠️ Teknologi

- **Flutter** 3.47 dan **Dart** 3.13
- **Material 3** dengan tema kustom (seed `#4355B9`)
- Font **Plus Jakarta Sans** (lisensi OFL)
- Tanpa package pihak ketiga, hanya `cupertino_icons` dan `flutter_localizations` (bagian Flutter SDK) agar tooltip, time picker, dan teks bawaan berbahasa Indonesia
- Pengujian dengan `flutter_test` (unit dan widget test)

## 🚀 Cara Menjalankan

**Prasyarat:** Flutter SDK 3.47+ sudah terpasang. Cek dengan `flutter doctor`.

```bash
git clone https://github.com/Rolexx17/SirkelKomting.git
cd SirkelKomting
flutter pub get
flutter run
```

Pilih device saat diminta: emulator Android, HP lewat USB, Chrome, atau Windows. Di Chrome, gunakan **mode perangkat** (F12 → Ctrl+Shift+M) agar tampilan HP terlihat.

**Akun demo:** aplikasi dibuka dalam keadaan belum masuk (Splash → Onboarding → Masuk). Semua akun demo memakai kata sandi `sirkel123`.

| Peran | Email | NIM | Keterangan |
|---|---|---|---|
| Peserta (mahasiswa baru) | `nadia.putri@kampus.ac.id` | `261200017` | Sistem Informasi 2026, semester 1; mengikuti 3 sirkel mendatang + 1 sirkel selesai yang belum dinilai |
| Kakak tingkat (calon mentor) | `andi.wijaya@kampus.ac.id` | `231100001` | Teknik Informatika 2023; Kalkulus I A, B. Inggris Akademik A-, Basis Data B → bisa mengajukan diri sebagai mentor |
| Mentor | `raka.pratama@kampus.ac.id` | `231100045` | Mentor Teknik Informatika (Kalkulus I dkk.). Mentor lain: `sinta.maharani@…`, `dimas.saputra@…`, `kevin.halim@…`, `lia.angelina@…`, `maya.lestari@…`, `fajar.nugroho@…`, `citra.ayuningtyas@…` (semua `@kampus.ac.id`) |

Untuk akun baru, daftar dengan NIM yang belum terdaftar, misalnya `261200123` (Sistem Informasi 2026).

> Data disimpan di variabel `static`. Setelah mengubah kode di `lib/data/`, hentikan aplikasi lalu jalankan ulang (bukan *hot reload*). Bila tampilan terlihat versi lama, jalankan `flutter clean` lalu `flutter pub get`.

## ✅ Pengujian

```bash
flutter analyze
flutter test
```

| File test | Pemilik | Jumlah | Yang diuji |
|---|---|---|---|
| `test/auth_test.dart` | Richie | 68 | Masuk hanya akun terdaftar (pesan per kolom, spinner), Masuk/Daftar/Atur ulang sandi aman keyboard di landscape, tur pengenalan akun baru, pengajuan mentor 2 tahap (data → verifikasi → pilih mata kuliah + S&K), Onboarding & parallax, validasi Masuk/Daftar, NIM/email terdaftar ditolak, Daftar dengan NIM, kekuatan sandi beranimasi, Lupa sandi, dua panel, ubah profil & kata sandi, label peran statis, status & manfaat mentor, pengajuan mentor per mata kuliah, lencana fleksibel, Simpanan |
| `test/shell_test.dart` | Cherish | 56 | Sheet penilaian aman keyboard, MultiProvider (badge lewat NotifikasiProvider, themeMode & pengingat di PengaturanProvider, aplikasi mulai belum masuk), navigasi adaptif, bahasa Indonesia, badge notifikasi, carousel KRS, kartu sesi seragam, jadwal per hari & pil tanggal, sheet sesi offline, penilaian mentor, filter & tandai dibaca Notifikasi |
| `test/jelajah_test.dart` | Justin | 72 | Sheet Laporkan aman keyboard, ketuk area kosong menutup keyboard, tema gelap, SirkelProvider (gabung/keluar memperbarui Jelajah & Detail, sirkel selesai tersembunyi, gabung ditolak bila penuh/bentrok/lewat), pencarian & filter, urutan hasil, riwayat, "Minggu ini", jadwal bentrok, `SirkelCard`, Detail Sirkel (mentor terverifikasi, profil mentor dengan chip "+N lainnya", laporkan), dialog Gabung per orientasi, Hero, animasi gabung/keluar, `AppMotion` |
| `test/buat_sirkel_test.dart` | Ethan | 84 | Kurikulum 6 prodi & pemetaan NIM, KRS/transkrip/IPK, akun terdaftar & masuk, sirkel per tanggal (penuh/selesai per prodi, jadwal & riwayat, bentrok tumpang tindih), MateriProvider, data akademik & syarat mentor, ulasan & penilaian, laporan, jam belajar, jadwal & notifikasi otomatis, Buat Sirkel (deskripsi, lokasi, Sabtu, pratinjau langsung), Materi & Pembaca materi |

Total **280 test** (jumlah per file dihitung dari blok `test`/`testWidgets`, termasuk test yang dibuat dalam perulangan ukuran layar).

Setiap test memanggil `DummyData.resetUntukTes()` di `setUp`, jadi data selalu mulai dari kondisi awal. Fungsi yang bergantung pada waktu menerima tanggal sebagai parameter (misalnya `jadwalPengguna`, `notifikasiSejak`, `statusMentorSejak`); tanggal sirkel contoh dibuat relatif terhadap waktu `resetUntukTes()`, sehingga hasil test tidak bergantung pada tanggal saat test dijalankan. Test layar dipasang lewat helper `pasangDenganProvider` (semua provider aplikasi, Nadia sudah masuk).

## 📁 Struktur Folder

```
lib/
├── main.dart              # Entry point
├── app.dart               # SirkelApp: tema dan konfigurasi route
├── core/
│   ├── constants/         # AppAssets, AppSizes, AppStrings, AppMotion
│   ├── theme/             # Tema Material 3
│   └── utils/             # Helper responsif (breakpoint 600/840)
├── data/
│   ├── models/            # AppUser, Sirkel, Materi, Notifikasi, Sesi, Lencana, DataAkademik, SyaratMentor, Ulasan
│   ├── util/              # Parser hari & jam, label tanggal sesi, tahun akademik & semester
│   └── dummy/             # Data contoh di memori + fungsi pengubah data
├── features/              # Satu folder per fitur
│   ├── splash/  onboarding/  auth/      profil/
│   ├── shell/   beranda/     notifikasi/ sirkel_saya/
│   ├── jelajah/ sirkel/
│   └── materi/  buat_sirkel/
├── routes/                # Named routes terpusat (AppRoutes)
└── shared/widgets/        # Widget reusable (SirkelCard, SesiCard, MateriCard, IkonSimpan, UserAvatar, dll.)

assets/                    # Logo, ilustrasi, avatar, sampul, font
docs/screenshots/          # Gambar untuk README
test/                      # auth, shell, jelajah, buat_sirkel
```

Setiap fitur menyimpan teksnya di file `*_strings.dart`, warna diambil dari `Theme.of(context).colorScheme`, dan ukuran dari `AppSizes` (atau konstanta privat bernama di file fitur), sehingga teks dan kode warna tidak ditulis langsung di widget.

## 🌿 Alur Git

- `main`: versi stabil (yang dikumpulkan)
- `dev`: tempat menggabungkan pekerjaan anggota
- Perubahan masuk ke `main` lewat Pull Request dari `dev`, setelah `flutter analyze` dan `flutter test` bersih

## 📄 Lisensi

Dirilis di bawah [MIT License](LICENSE). Font Plus Jakarta Sans menggunakan [SIL Open Font License](assets/fonts/OFL.txt).
