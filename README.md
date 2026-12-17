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
  <img src="https://img.shields.io/badge/tests-378-brightgreen" alt="378 test">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License">
</p>

---

## 📖 Tentang Sirkel

*"Belajar bareng, nggak ada yang ketinggalan."*

Banyak mahasiswa kesulitan di mata kuliah tertentu tetapi sungkan bertanya ke dosen. **Sirkel** mempertemukan mereka dengan **kakak tingkat (mentor sebaya)** dalam kelompok belajar kecil per mata kuliah yang disebut *sirkel*, online atau offline, gratis. Pengguna bisa:

- 🎓 **Mendaftar dengan NIM**: program studi, angkatan, semester, KRS, dan transkrip diambil dari data akademik kampus (simulasi SIAKAD)
- 🔍 **Menemukan sirkel per tanggal**: cari, chip cepat (Online, Offline, Hari ini, Minggu ini), filter mata kuliah, mode, tanggal, jam mulai, dan kursi tersisa
- ✅ **Belajar dengan mentor terverifikasi**: mentor hanya bisa membuka sirkel untuk mata kuliah bernilai minimal A- dan sudah semester 3 ke atas
- 🗺️ **Menemukan ruang belajar** lewat denah gedung per lantai untuk sesi offline
- 📅 **Mengatur jadwal** di Sirkel Saya (Jadwal, Diikuti, Riwayat), lalu menilai mentor setelah sesi
- 📚 **Membaca materi asli** untuk 49 mata kuliah, dengan progres baca dan filter "KRS saya"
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

### Pembagian task Iterasi 6 (UAS)

| Anggota | Butir |
|---|---|
| Richie | **6-R1** AuthProvider, masuk hanya akun terdaftar · **6-R2** NIM/email unik di Daftar, layar akun aman keyboard & landscape · **6-R3** Pengajuan mentor 2 tahap (data → verifikasi → pilih mata kuliah) · **6-R4** Tur pengenalan akun baru · **6-R5** Simpanan TabBar & dialog Keluar bersama · **6-R6** Konsistensi tampilan bagian akun & profil |
| Cherish | **6-C1** MultiProvider, NotifikasiProvider & PengaturanProvider · **6-C2** Drawer, Pengaturan, Bantuan & FAQ, Tentang · **6-C3** Sirkel Saya dengan TabBar · **6-C4** Beranda: menu Drawer, rekomendasi KRS, rail khusus mentor, sheet sesi → denah · **6-C5** Sheet penilaian aman keyboard · **6-C6** Konsistensi tampilan bagian shell, Beranda, Sirkel Saya |
| Justin | **6-J1** SirkelProvider, sirkel per tanggal di Jelajah · **6-J2** SheetForm aman keyboard, ketuk luar menutup keyboard, tema gelap · **6-J3** Detail & Jelajah per tanggal, filter tanggal & jam, FAB khusus mentor · **6-J4** Denah lokasi (CustomPainter, TabBar lantai) · **6-J5** Konsistensi tampilan bagian sirkel (LabelStatus, BarAksiBawah, SliverAppBar Detail) |
| Ethan | **6-E1** Kurikulum 6 prodi, pemetaan NIM 9 digit, akun terdaftar · **6-E2** Sirkel per tanggal, data per prodi, MateriProvider · **6-E3** Buat Sirkel per tanggal (DatePicker, TimePicker, durasi, validasi bentrok) · **6-E4** Materi berkonten asli 49 mata kuliah · **6-E5** Konsistensi tampilan bagian materi & Buat Sirkel · **6-E6** README & Peta rubrik UAS |

<details>
<summary>Iterasi sebelumnya (1–5)</summary>

| Anggota | Iterasi 5 | Iterasi 1–4 |
|---|---|---|
| Richie | 5-R1 Lencana fleksibel · 5-R2 Ubah profil & kata sandi · 5-R3 Status & manfaat mentor · 5-R4 Daftar dengan NIM · 5-R5 Pengajuan mentor per mata kuliah · 5-R6 Detail interaksi akun & profil | Autentikasi responsif, validasi & kekuatan sandi, profil interaktif, lencana dinamis, Simpanan |
| Cherish | 5-C1 Hierarki kartu sesi · 5-C2 `SesiCard` seragam · 5-C3 Jadwal per hari · 5-C4 KRS & chip Notifikasi · 5-C5 Sesi offline & penilaian · 5-C6 Bahasa Indonesia widget bawaan · 5-C7 Detail interaksi | Navigasi adaptif, Beranda, Notifikasi, jadwal Sirkel Saya |
| Justin | 5-J1 Hierarki `SirkelCard` · 5-J2 Urutan filter · 5-J3 Dialog Gabung landscape · 5-J4 Detail Sirkel tepercaya · 5-J5 Laporkan sirkel · 5-J6 Pola gerak `AppMotion` | Tema Material 3, Jelajah responsif, pencarian & filter, gabung & keluar sirkel |
| Ethan | 5-E1 Data akademik, mentor, ulasan · 5-E2 `MateriCard` & Detail Materi · 5-E3 Buat Sirkel lengkap · 5-E4 Pratinjau langsung | Lapisan data dinamis, pembaca materi, Buat Sirkel khusus mentor |

</details>

## 📱 Tampilan

| Beranda | Jelajah | Detail Sirkel | Profil |
|---|---|---|---|
| <img src="docs/screenshots/beranda.png" width="200" alt="Beranda"> | <img src="docs/screenshots/jelajah.png" width="200" alt="Jelajah"> | <img src="docs/screenshots/detail_sirkel.png" width="200" alt="Detail Sirkel"> | <img src="docs/screenshots/profil.png" width="200" alt="Profil"> |

| Tablet | HP landscape |
|---|---|
| <img src="docs/screenshots/tablet.png" width="420" alt="Tampilan tablet"> | <img src="docs/screenshots/landscape.png" width="420" alt="Tampilan HP landscape"> |

## 🆕 Fitur Iterasi 6

| Bagian | Yang baru |
|---|---|
| **Akun** | Aplikasi dibuka dalam keadaan belum masuk; hanya akun terdaftar yang bisa masuk (pesan "Email belum terdaftar"/"Kata sandi salah" di kolomnya). Daftar menolak NIM/email yang sudah dipakai. Akun baru langsung mendapat **tur pengenalan** 6 langkah |
| **Mentor** | **Pengajuan mentor 2 tahap** di halaman sendiri: data akademik (hanya-baca), hari & jam ketersediaan, mode, alasan, unggah transkrip → verifikasi (±3 detik) → pilih mata kuliah bernilai minimal A- + syarat & ketentuan. Status "Menunggu tinjauan" berubah menjadi mentor setelah 30 detik |
| **Sirkel per tanggal** | Satu sirkel = satu sesi pada tanggal & jam tertentu. Jelajah punya chip **Hari ini/Minggu ini**, Filter berisi urutan, mata kuliah ringkas ("+N lainnya"), mode, tanggal (DatePicker), jam mulai (RangeSlider), dan kursi (Switch) |
| **Detail Sirkel** | `SliverAppBar` ber-pin: sampul ber-Hero saat terbuka, judul sirkel tampil di AppBar saat diciutkan. Jadwal lengkap + keterangan relatif, anggota tanpa mentor, **Lihat denah** untuk sesi offline |
| **Denah lokasi** | Denah Gedung Utama per lantai (TabBar), ruang tujuan disorot, titik "Kamu di sini", rute putus-putus, bisa di-zoom (`CustomPainter` + `InteractiveViewer`) |
| **Navigasi** | **Drawer** (Sirkel saya, Simpanan, Pengaturan, Panduan aplikasi, Bantuan & FAQ, Tentang, Keluar), **TabBar** di Sirkel Saya (Jadwal · Diikuti · Riwayat), Simpanan, dan Denah |
| **Pengaturan** | Tema terang/gelap/ikuti sistem (Radio), pengingat sesi (Switch + Slider 5–60 menit) |
| **Materi** | Konten asli 49 mata kuliah (paragraf, rumus, contoh soal, kode, tabel), chip **KRS saya**, progres baca "Lanjut baca (Bagian N)", pembaca per bagian |
| **Buat Sirkel** | DatePicker (besok s.d. 60 hari), TimePicker 24 jam, durasi 60/90/120 menit, validasi bentrok dengan jadwal mentor |
| **Konsistensi (6.5)** | Label status bersama (`LabelStatus`: Penuh, Selesai, Sedang berlangsung, Terverifikasi, Menunggu tinjauan), bar aksi bawah bersama (`BarAksiBawah`), tombol aksi sesi bersama (`TombolAksiSesi`), format tanggal & jam satu sumber (`waktu_data.dart`), ilustrasi berbingkai di tema gelap (`BingkaiIlustrasi`), semua kolom isian berikon awalan, semua halaman ber-AppBar berjudul (kecuali Splash, Onboarding, Masuk, Daftar, dan tab utama yang memakai judul halaman) |
| **Keyboard & tema gelap** | Semua sheet berisi kolom memakai `showSheetForm`/`SheetFormBody` (kolom terfokus tetap di atas keyboard), ketuk area kosong menutup keyboard, tema gelap `AppTheme.dark()` |

## 🗺️ Peta rubrik UAS

Komponen di bawah ini benar-benar ada di kode (dicek dengan `grep` di `lib/`).

### Navigasi & routing

| Komponen | Layar | File | Pemilik |
|---|---|---|---|
| `AppBar` | Sirkel Saya, Notifikasi, Pengaturan, Bantuan, Tentang | `sirkel_saya_screen.dart`, `notifikasi_screen.dart`, `pengaturan/*_screen.dart` | Cherish |
| `AppBar` / `SliverAppBar` | Detail Sirkel (SliverAppBar ber-pin), Denah | `sirkel/detail_sirkel_screen.dart`, `sirkel/denah_screen.dart` | Justin |
| `AppBar` | Simpanan, Pengajuan mentor | `profil/simpanan_screen.dart`, `profil/pengajuan_mentor_screen.dart` | Richie |
| `AppBar` | Detail Materi, Pembaca materi, Buat Sirkel | `materi/detail_materi_screen.dart`, `materi/pembaca_materi_screen.dart`, `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `NavigationBar` (BottomNav M3) | Shell di HP (< 600 px) | `shell/main_shell.dart` | Cherish |
| `NavigationRail` | Shell di tablet & desktop (≥ 600 px), FAB Buat sirkel khusus mentor | `shell/main_shell.dart` | Cherish |
| `Drawer` (`NavigationDrawer`) | Menu dari Beranda/rail | `shell/app_drawer.dart` | Cherish |
| `TabBar` + `TabBarView` | Sirkel Saya (Jadwal · Diikuti · Riwayat) | `sirkel_saya/sirkel_saya_screen.dart` | Cherish |
| `TabBar` + `TabBarView` | Simpanan (Sirkel · Materi) | `profil/simpanan_screen.dart` | Richie |
| `TabBar` + `TabBarView` | Denah per lantai | `sirkel/denah_screen.dart` | Justin |
| Named routes + argumen | 17 route di `AppRoutes` (argumen: id/`DetailSirkelArgumen`, `DetailMateriArgumen`, `DenahArgumen`, `PembacaMateriArgumen`) | `routes/app_routes.dart` | Cherish (route Pembaca: Ethan) |

### State management

| Komponen | Contoh | File | Pemilik |
|---|---|---|---|
| `setState` (state lokal UI) | Isian & pilihan Filter | `jelajah/filter_sheet.dart` | Justin |
| `setState` | Form Daftar, tahap pengajuan mentor | `auth/daftar_screen.dart`, `profil/pengajuan_mentor_screen.dart` | Richie |
| `setState` | Tanggal terpilih & minggu di Sirkel Saya | `sirkel_saya/sirkel_saya_screen.dart` | Cherish |
| `setState` | Form & pratinjau Buat Sirkel | `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `Provider` (`MultiProvider` di atas `MaterialApp`) | `ChangeNotifierProvider` & `ChangeNotifierProxyProvider` | `state/provider_aplikasi.dart` | Cherish |
| `AuthProvider` | Masuk/daftar/keluar, status mentor, pengajuan | `state/auth_provider.dart` | Richie |
| `SirkelProvider` | Gabung/keluar, simpan, laporan, penilaian, Buat Sirkel | `state/sirkel_provider.dart` | Justin |
| `MateriProvider` | Filter, simpan, progres baca | `state/materi_provider.dart` | Ethan |
| `NotifikasiProvider`, `PengaturanProvider` | Badge lonceng, tandai dibaca; tema & pengingat | `state/notifikasi_provider.dart`, `state/pengaturan_provider.dart` | Cherish |

Layar membaca state dengan `context.watch`/`context.select` dan mengubahnya lewat `context.read`.

### Seleksi

| Komponen | Layar | File | Pemilik |
|---|---|---|---|
| `Checkbox` | Persetujuan ketentuan di Daftar | `auth/daftar_screen.dart` | Richie |
| `CheckboxListTile` | Mata kuliah & S&K di Pengajuan mentor | `profil/pengajuan_mentor_screen.dart` | Richie |
| `FilterChip` | Chip cepat Jelajah, mata kuliah di Filter | `jelajah/jelajah_screen.dart`, `jelajah/filter_sheet.dart` | Justin |
| `FilterChip` | Semua/KRS saya/mata kuliah di Ruang Materi | `materi/ruang_materi_screen.dart` | Ethan |
| `FilterChip` | Atur mata kuliah Beranda | `beranda/widgets/atur_mata_kuliah_sheet.dart` | Cherish |
| `FilterChip` | Hari ketersediaan mentor | `profil/pengajuan_mentor_screen.dart` | Richie |
| `ChoiceChip` | Urutan & tanggal di Filter | `jelajah/filter_sheet.dart` | Justin |
| `ChoiceChip` | Kategori Notifikasi | `notifikasi/notifikasi_screen.dart` | Cherish |
| `InputChip` | Riwayat pencarian, tanggal terpilih di Filter | `jelajah/jelajah_screen.dart`, `jelajah/filter_sheet.dart` | Justin |
| `ActionChip` | "+N lainnya" di Filter & profil mentor | `jelajah/filter_sheet.dart`, `sirkel/profil_mentor_sheet.dart` | Justin |
| `ActionChip` | "+N lainnya" di Ruang Materi | `materi/ruang_materi_screen.dart` | Ethan |
| `Radio` (`RadioGroup` + `RadioListTile`) | Tema di Pengaturan | `pengaturan/pengaturan_screen.dart` | Cherish |
| `Radio` (`RadioGroup` + `RadioListTile`) | Alasan Laporkan sirkel | `sirkel/laporan_sheet.dart` | Justin |
| `Slider` | Pengingat sesi 5–60 menit | `pengaturan/pengaturan_screen.dart` | Cherish |
| `RangeSlider` | Jam mulai 07.00–21.00 di Filter | `jelajah/filter_sheet.dart` | Justin |
| `Switch` (`SwitchListTile`) | Pengingat sesi | `pengaturan/pengaturan_screen.dart` | Cherish |
| `Switch` | "Hanya yang masih ada kursi" | `jelajah/filter_sheet.dart` | Justin |
| Menu (`PopupMenuButton`) | ⋮ Lainnya → Laporkan sirkel | `sirkel/detail_sirkel_screen.dart` | Justin |
| Menu (`DropdownMenu`) | Mata kuliah & lokasi | `buat_sirkel/buat_sirkel_screen.dart` | Ethan |

### Aksi

| Komponen | Layar | File | Pemilik |
|---|---|---|---|
| Action Button (`FilledButton`/`OutlinedButton`/`TextButton`) | Gabung/Keluar sirkel di `BarAksiBawah` | `sirkel/detail_sirkel_screen.dart`, `shared/widgets/bar_aksi_bawah.dart` | Justin |
| Action Button | Masuk, Daftar, Kirim data/Ajukan | `auth/*`, `profil/pengajuan_mentor_screen.dart` | Richie |
| Action Button | Masuk sesi/Detail sesi/Lihat denah (`TombolAksiSesi`) | `shared/widgets/sesi_card.dart`, `beranda/widgets/hari_ini_card.dart` | Cherish |
| Action Button | Mulai/Lanjut baca, Terbitkan | `materi/detail_materi_screen.dart`, `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `FloatingActionButton` | Buat sirkel di Jelajah (HP, khusus mentor) | `jelajah/jelajah_screen.dart` | Justin |
| `FloatingActionButton` | Buat sirkel di NavigationRail | `shell/main_shell.dart` | Cherish |
| `IconButton` (bertooltip) | Filter, Simpan, ⋮ | `jelajah/jelajah_screen.dart`, `sirkel/detail_sirkel_screen.dart` | Justin |
| `IconButton` | Lonceng & menu Beranda, bintang Penilaian, panah minggu | `beranda/beranda_screen.dart`, `sirkel_saya/*` | Cherish |
| `IconButton` | Mata kata sandi (`AppTextField`), kembali di Daftar | `shared/widgets/app_text_field.dart`, `auth/daftar_screen.dart` | Richie |
| `IconButton` | Simpan materi, stepper kuota | `materi/detail_materi_screen.dart`, `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `SegmentedButton` | Mode belajar di Filter | `jelajah/filter_sheet.dart` | Justin |
| `SegmentedButton` | Mode & durasi Buat Sirkel | `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `SegmentedButton` | Mode mengajar di Pengajuan mentor | `profil/pengajuan_mentor_screen.dart` | Richie |

### Input

| Komponen | Layar | File | Pemilik |
|---|---|---|---|
| `TextField` + validasi (`Form`, `AppTextField`) | Masuk, Daftar (NIM 9 digit), Lupa sandi, Ubah profil, Ubah sandi, alasan pengajuan | `auth/*`, `profil/*`, `shared/widgets/app_text_field.dart` | Richie |
| `TextField` + validasi | Judul, deskripsi, lokasi, tanggal, jam, bentrok di Buat Sirkel | `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `TextField` | Keterangan Laporkan, `SearchBar` Jelajah | `sirkel/laporan_sheet.dart`, `jelajah/jelajah_screen.dart` | Justin |
| `TextField` | Komentar Penilaian | `sirkel_saya/widgets/penilaian_sheet.dart` | Cherish |
| `DatePicker` (`showDatePicker`) | Tanggal sesi Buat Sirkel | `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `DatePicker` | Tanggal di Filter | `jelajah/filter_sheet.dart` | Justin |
| `TimePicker` (`showTimePicker`) | Jam mulai Buat Sirkel (24 jam) | `buat_sirkel/buat_sirkel_screen.dart` | Ethan |
| `TimePicker` | Jam ketersediaan mentor | `profil/pengajuan_mentor_screen.dart` | Richie |

### Feedback

| Komponen | Layar | File | Pemilik |
|---|---|---|---|
| `Badge` | Lonceng Beranda, jumlah belum dibaca per kategori Notifikasi | `beranda/beranda_screen.dart`, `notifikasi/notifikasi_screen.dart` | Cherish |
| `Badge.count` | Jumlah Simpanan di menu Profil | `profil/profil_screen.dart` | Richie |
| Progress Indicator (`LinearProgressIndicator`) | Bilah progres Pembaca materi | `materi/pembaca_materi_screen.dart` | Ethan |
| Progress Indicator (`LinearProgressIndicator`, `CircularProgressIndicator`) | Unggah transkrip, progres lencana, spinner Masuk/Daftar (`SpinnerTombol`), dialog verifikasi | `profil/*`, `shared/widgets/spinner_tombol.dart` | Richie |
| `SnackBar` | Gabung/keluar/simpan/laporan terkirim | `sirkel/detail_sirkel_screen.dart`, `sirkel/laporan_sheet.dart` | Justin |
| `SnackBar` | Penilaian terkirim, membuka sesi online | `sirkel_saya/widgets/*` | Cherish |
| `SnackBar` (+ Urungkan) | Hapus dari Simpanan, profil diperbarui, pengajuan dikirim | `profil/*` | Richie |
| `SnackBar` | Sirkel diterbitkan, materi disimpan | `buat_sirkel/buat_sirkel_screen.dart`, `materi/detail_materi_screen.dart` | Ethan |
| `AlertDialog` | Konfirmasi keluar sirkel, jadwal bentrok | `sirkel/detail_sirkel_screen.dart` | Justin |
| `AlertDialog` | Keluar akun (dipakai Profil & Drawer), sertifikat, verifikasi data | `profil/keluar_akun.dart`, `profil/profil_screen.dart`, `profil/pengajuan_mentor_screen.dart` | Richie |
| `AlertDialog` | "Khusus mentor" & "Pengajuan sedang ditinjau" | `buat_sirkel/buka_buat_sirkel.dart` | Ethan |

## 🧪 Simulasi tanpa backend

| Aksi | Yang terjadi di aplikasi |
|---|---|
| Data akademik (SIAKAD) | **NIM 9 digit**: digit 1–2 = angkatan (20xx), digit 3–4 = prodi (11 TI, 12 SI, 13 Bisnis Digital, 14 Teknik Elektro, 21 Manajemen, 22 Akuntansi; kode lain dipetakan ke `kode % 6`). Semester dihitung dari angkatan & tanggal (Ganjil Sep–Feb, Genap Mar–Agu). KRS = kurikulum prodi semester berjalan (≥ 8 → 8); transkrip & IPK deterministik. Ditolak bila angkatan belum dimulai ("Angkatan pada NIM belum dimulai") atau semester > 14 ("NIM sudah tidak aktif") |
| Akun | Hanya akun terdaftar yang bisa masuk; email wajib `.ac.id`, NIM & email unik. Masuk/daftar disimulasikan ±800 ms (spinner di tombol) |
| Verifikasi data mentor | Tahap 1 pengajuan: dialog "Memverifikasi data…" ±3 detik; lolos bila semester ≥ 3 dan IPK ≥ 3,00 |
| Unggah transkrip | Bilah progres ±2 detik, lalu `transkrip_<NIM>.pdf` terunggah (tanpa memilih file sungguhan) |
| Persetujuan mentor | Status "Menunggu tinjauan" otomatis menjadi mentor **30 detik** setelah diajukan (Timer di AuthProvider), lalu muncul notifikasi |
| Sirkel | Satu sirkel = satu sesi pada tanggal & jam tertentu. ±50 sirkel bertanggal relatif (3 hari lalu–21 hari ke depan, 08.00–20.00); tiap prodi punya minimal 1 sirkel penuh dan 1 selesai |
| Denah | Denah Gedung Utama 3 lantai digambar `CustomPainter` dari data ruang di aplikasi (bukan peta sungguhan) |
| Sesi online | "Masuk sesi" aktif 15 menit sebelum mulai sampai selesai; hanya menampilkan SnackBar "Membuka … (simulasi)" |
| Sertifikat, lupa sandi, laporan | SnackBar simulasi; laporan dan ulasan disimpan di memori dan memunculkan notifikasi |
| Data (gabung, simpan, notifikasi, profil) | Tersimpan di memori selama aplikasi berjalan; kembali ke awal setelah aplikasi dijalankan ulang |

## 📐 Responsif & orientasi

| Lebar layar | Navigasi | Tata letak |
|---|---|---|
| < 600 px (HP) | `NavigationBar` di bawah, FAB Buat sirkel di Jelajah (mentor) | Grid sirkel 1 kolom, grid materi 2 kolom |
| 600–839 px (tablet) | `NavigationRail` di kiri, FAB Buat sirkel di rail (mentor) | Grid sirkel 2 kolom, materi 3 kolom |
| ≥ 840 px (desktop) | `NavigationRail` di kiri | Grid sirkel 3 kolom, materi 4 kolom, Masuk/Daftar dua panel, Buat Sirkel form + pratinjau berdampingan |

Di **HP landscape** (tinggi < 600 px) header Detail Sirkel dipendekkan, dialog Gabung dan Denah disusun berdampingan, dan thumbnail pembaca materi disembunyikan. Setiap layar dan sheet diuji tanpa overflow di **360×800, 932×430, 768×1024, 1280×800**, tema terang & gelap, serta 932×430 dengan keyboard terbuka untuk layar berisi kolom.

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

**Akun demo:** aplikasi dibuka dalam keadaan belum masuk (Splash → Onboarding → Masuk). Semua akun demo memakai kata sandi `sirkel123`.

| Peran | Nama | Email | NIM | Keterangan |
|---|---|---|---|---|
| Peserta (mahasiswa baru) | Nadia Putri | `nadia.putri@kampus.ac.id` | `261200017` | Sistem Informasi 2026, semester 1; mengikuti 3 sirkel mendatang + 1 sirkel selesai yang belum dinilai; punya rekomendasi sirkel KRS |
| Kakak tingkat (calon mentor) | Andi Wijaya | `andi.wijaya@kampus.ac.id` | `231100001` | Teknik Informatika 2023; Kalkulus I A, B. Inggris Akademik A-, Basis Data B → bisa mengajukan diri sebagai mentor |
| Mentor | Raka Pratama | `raka.pratama@kampus.ac.id` | `231100045` | Mentor terverifikasi. Mentor lain: Sinta Maharani, Dimas Saputra, Lia Angelina, Kevin Halim, Maya Lestari, Fajar Nugroho, Citra Ayuningtyas (`nama.belakang@kampus.ac.id`) |

Untuk akun baru, daftar dengan NIM yang belum terdaftar, misalnya **`261200123`** (Sistem Informasi 2026) dan email berakhiran `.ac.id`. Setelah daftar, tur pengenalan muncul otomatis.

> Data disimpan di variabel `static`. Setelah mengubah kode di `lib/data/`, hentikan aplikasi lalu jalankan ulang (bukan *hot reload*).

## ✅ Pengujian

```bash
flutter analyze
flutter test
```

| File test | Pemilik | Jumlah | Yang diuji |
|---|---|---|---|
| `test/auth_test.dart` | Richie | 87 | Masuk hanya akun terdaftar, Daftar (NIM/email unik, spinner), layar akun aman keyboard, pengajuan mentor 2 tahap & status berubah tepat waktu, tur pengenalan (HP & layar lebar), Onboarding, Profil (label status, manfaat mentor), lencana, Simpanan TabBar & dialog Keluar, bingkai ilustrasi tema gelap, **render 6.5** |
| `test/shell_test.dart` | Cherish | 83 | MultiProvider & Pengaturan, Drawer/Pengaturan/Bantuan/Tentang, Beranda (rail khusus mentor, sheet → denah), Sirkel Saya TabBar & jadwal per tanggal, sheet sesi, penilaian aman keyboard, Notifikasi, aksi sesi bersama (`TombolAksiSesi`), **render 6.5** |
| `test/jelajah_test.dart` | Justin | 101 | SirkelProvider (gabung/keluar/bentrok/penuh/lewat), Jelajah per tanggal, Filter (tanggal, jam, kursi), Detail Sirkel (SliverAppBar, mentor terverifikasi, profil mentor, laporkan), dialog Gabung, denah, sheet aman keyboard, tema gelap, `LabelStatus`, `BarAksiBawah`, `AppMotion`, **render 6.5** |
| `test/buat_sirkel_test.dart` | Ethan | 107 | Kurikulum & pemetaan NIM, akun terdaftar, KRS/transkrip/IPK, syarat mentor, sirkel per tanggal & bentrok, notifikasi otomatis, Buat Sirkel (DatePicker, TimePicker, durasi, bentrok), materi konten asli, MateriProvider, Detail Materi & Pembaca (route `/pembaca-materi`), **render 6.5** |

Total **378 test** (dihitung dari blok `test`/`testWidgets`, termasuk test yang dibuat dalam perulangan). Grup **"6.5: render"** memasang setiap layar dan sheet di 4 ukuran × tema terang & gelap dan gagal bila ada *BOTTOM/RIGHT OVERFLOWED*; layar berisi kolom juga diuji di 932×430 dengan keyboard tiruan.

Setiap test memanggil `DummyData.resetUntukTes()` di `setUp`, sehingga data selalu mulai dari kondisi awal. Tanggal sirkel contoh dibuat relatif terhadap waktu reset, jadi hasil test tidak bergantung pada tanggal test dijalankan. Test layar dipasang lewat helper `pasangDenganProvider` (semua provider aplikasi, Nadia sudah masuk).

## 📁 Struktur Folder

```
lib/
├── main.dart              # Entry point
├── app.dart               # SirkelApp: tema terang/gelap, locale id, route
├── core/
│   ├── constants/         # AppAssets, AppSizes, AppStrings, AppMotion
│   ├── theme/             # Tema Material 3 (light & dark)
│   └── utils/             # Helper responsif (breakpoint 600/840)
├── data/
│   ├── models/            # AppUser, Akun, Sirkel, Sesi, Materi, BagianMateri, Notifikasi, DataAkademik, ...
│   ├── konten/            # Konten asli materi per prodi
│   ├── util/              # waktu_data.dart: format tanggal & jam (satu sumber), tahun akademik
│   └── dummy/             # Data contoh di memori: akademik, kurikulum, akun, sirkel, dummy_data
├── state/                 # Provider: Auth, Sirkel, Materi, Notifikasi, Pengaturan + ProviderAplikasi
├── features/              # Satu folder per fitur
│   ├── splash/ onboarding/ auth/ profil/ tur/
│   ├── shell/ beranda/ notifikasi/ sirkel_saya/ pengaturan/
│   ├── jelajah/ sirkel/
│   └── materi/ buat_sirkel/
├── routes/                # Named routes terpusat (AppRoutes)
└── shared/widgets/        # Widget bersama: SirkelCard, SesiCard, MateriCard, LabelStatus, BarAksiBawah,
                           # BingkaiIlustrasi, AppTextField, SheetForm, EmptyState, IkonSimpan, dll.

assets/                    # Logo, ilustrasi, avatar, sampul, font
docs/screenshots/          # Gambar untuk README
test/                      # auth, shell, jelajah, buat_sirkel
```

Setiap fitur menyimpan teksnya di `*_strings.dart`, warna diambil dari `Theme.of(context).colorScheme` (tanpa warna tetap di widget), ukuran dari `AppSizes`, durasi animasi dari `AppMotion`, serta format tanggal & jam dari `waktu_data.dart`.

## 🌿 Alur Git

- `main`: versi stabil (yang dikumpulkan)
- `dev`: tempat menggabungkan pekerjaan anggota; satu commit per butir (`jenis(lingkup): ringkasan [6-X1]`)
- Perubahan masuk ke `main` lewat Pull Request dari `dev`, setelah `flutter analyze` dan `flutter test` bersih

## 📄 Lisensi

Dirilis di bawah [MIT License](LICENSE). Font Plus Jakarta Sans menggunakan [SIL Open Font License](assets/fonts/OFL.txt).
