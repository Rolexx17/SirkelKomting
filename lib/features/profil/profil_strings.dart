import '../../core/constants/app_strings.dart';
import '../materi/materi_strings.dart';
import '../sirkel/sirkel_strings.dart';

/// Teks statis halaman Profil.
class ProfilStrings {
  ProfilStrings._();

  static const judul = 'Profil';
  static const peranPeserta = 'Peserta';
  static const peranMentor = 'Mentor';
  // 9-R4 (T2): satu kosakata pengajuan — status menunggu "Sedang ditinjau",
  // proses "Memeriksa data…", status akhir "Terverifikasi". Dipakai label
  // peran Profil & Drawer serta teks bawaan LabelStatus menunggu.
  static const peranMenunggu = 'Sedang ditinjau';

  /// 9-R12: judul info singkat selama pengajuan pertama ditinjau.
  static const pengajuanMentor = 'Pengajuan mentor';

  /// 8-R2: kepala Profil, contoh "Sistem Informasi · Semester 1".
  static String prodiSemester(String prodi, String semester) =>
      '$prodi · $semester';

  // 8-R2: kartu sorotan peserta (ajakan mentor) & mentor (status)
  static const ajakanMentorJudul = 'Jago di satu mata kuliah?';
  static const ajakanMentorManfaat =
      'Bantu adik tingkat, kumpulkan jam membimbing, dan dapatkan sertifikat mentor.';
  static const statusMentorJudul = 'Kamu mentor sebaya';

  // Statistik (angkanya dibaca dari DummyData)
  static const statSirkel = 'Sirkel';
  static const statJamBelajar = 'Jam belajar';
  static const statMateriDisimpan = 'Materi disimpan';

  // Lencana
  static const lencanaJudul = 'Lencana';
  static const semua = 'Semua';
  static const semuaLencanaJudul = 'Semua lencana';
  static String lencanaTerkumpul(int didapat, int total) =>
      '$didapat dari $total lencana didapat';
  static String progres(int nilai, int target) => '$nilai/$target';

  /// 8-R2: label pembaca layar cincin lencana belum didapat.
  static String semantikProgresLencana(String nama, int nilai, int target) =>
      'Lencana $nama: $nilai dari $target';
  static const didapat = 'Sudah didapat';
  static const belumDidapat = 'Belum didapat';
  static const syaratLabel = 'Syarat';
  // 9-R3: "Tinggal N lagi" (sama dengan Beranda; T3 dikerjakan lebih awal).
  static String sisaMenujuLencana(int sisa) => 'Tinggal $sisa lagi';

  // 9-R3 (F6): aksi detail lencana yang belum didapat.
  // 9-C4: teks sama dengan Beranda & Sirkel saya (satu sumber).
  static const aksiCariSirkel = AppStrings.cariSirkel;
  static const aksiLihatJadwal = 'Lihat jadwal';
  static const aksiLihatMateri = 'Lihat materi';
  static const aksiJelajahiSirkel = 'Jelajahi sirkel';

  // 9-R3: kartu status mentor.
  static String memanduSirkel(int n) => 'Memandu $n sirkel mendatang';

  // Nama dan syarat lencana (target dihitung di lencana_progres.dart)
  // 9-R2 (L6): "Sesi Pertama" → "Sirkel Pertama", sesuai syaratnya (didapat
  // saat bergabung, bukan setelah mengikuti sesi).
  static const lencanaSirkelPertama = 'Sirkel Pertama';
  static const syaratSirkelPertama = 'Bergabung ke 1 sirkel';
  static const lencanaRajinHadir = 'Rajin Hadir';
  static String syaratRajinHadir(int jam) => 'Mengumpulkan $jam jam belajar';
  static const lencanaAnggotaAktif = 'Anggota Aktif';
  static String syaratAnggotaAktif(int n) => 'Mengikuti $n sirkel sekaligus';
  static const lencanaKolektorMateri = 'Kolektor Materi';
  static String syaratKolektorMateri(int n) => 'Menyimpan $n materi';
  static const lencanaPenjelajah = 'Penjelajah';
  static String syaratPenjelajah(int n) => 'Menyimpan $n sirkel';
  static const lencanaMentorSebaya = 'Mentor Sebaya';
  static const syaratMentorSebaya = 'Pengajuan mentor disetujui';

  /// 9-R2 (U5): teks notifikasi lencana baru (tampil juga sebagai banner).
  /// Penanda ** menebalkan nama lencana.
  static String kabarLencanaBaru(String nama, String syarat) =>
      'Lencana baru: **$nama**! $syarat.';

  // Ubah profil
  static const ubahProfil = 'Ubah profil';
  static const simpan = 'Simpan';
  static const profilDiperbarui = 'Profil diperbarui';

  // 9-R24: avatar yang bisa diganti.
  static const ubahAvatar = 'Ubah avatar';
  static const pilihAvatar = 'Pilih avatar';
  static const fotoAsal = 'Foto akunmu';
  static const inisialNama = 'Inisial namamu';
  static const avatarDiperbarui = 'Avatar diperbarui';
  static const labelEmail = 'Email kampus';
  static const emailTerhubung = 'Terhubung dengan akun kampus';
  static const dataAkademik = 'Dari data akademik';
  static const labelNim = 'NIM';
  static const labelProdi = 'Program studi';
  static const labelAngkatan = 'Angkatan';
  static const ubahSandi = 'Ubah kata sandi';

  // Ubah kata sandi
  static const sandiLama = 'Kata sandi lama';
  static const sandiBaru = 'Kata sandi baru';
  static const sandiKonfirmasi = 'Ulangi kata sandi baru';
  static const sandiLamaSalah = 'Kata sandi lama salah';
  static const sandiHarusBeda = 'Kata sandi baru harus berbeda';
  static const sandiTidakSama = 'Konfirmasi kata sandi tidak sama';
  static const sandiDiperbarui = 'Kata sandi diperbarui';

  // Status & manfaat mentor (kepala Profil)
  static const jadiMentor = 'Jadi mentor';
  static String membimbing(List<String> mataKuliah) => mataKuliah.isEmpty
      ? 'Belum membimbing mata kuliah'
      : 'Membimbing ${mataKuliah.join(', ')}';
  static String menungguMataKuliah(List<String> mataKuliah) =>
      '$peranMenunggu: ${mataKuliah.join(', ')}';
  static const manfaatMentor = 'Manfaat mentor';
  static const statSesiDipandu = 'Sesi dipandu';
  // 9-E18: di ubin & kolom sempit "membimbing" terpotong di 360 px.
  static const statJamMembimbing = 'Jam memandu';
  static const statRating = 'Rating';
  static const tandaKosong = '–';
  static String angkaRating(double r) =>
      r.toStringAsFixed(1).replaceAll('.', ',');
  static const sertifikat = 'Sertifikat Mentor Sebaya';
  static String progresSertifikat(int jam, int target) => '$jam/$target jam';
  static const lihatSertifikat = 'Lihat sertifikat';
  static const catatanSertifikat =
      'Jam membimbing tercatat untuk sertifikat kegiatan.';
  static const unduhSertifikat = 'Unduh';
  static const sertifikatDiunduh = 'Sertifikat diunduh (simulasi)';
  static String isiSertifikat(String nama, int jam) =>
      'Diberikan kepada $nama atas $jam jam membimbing sebagai mentor sebaya.';
  static const tutup = 'Tutup';

  // Pengajuan mentor — tahap 1 "Data pengajuan mentor"
  static const pengajuanJudul = 'Data pengajuan mentor';
  static const bagianAkademik = 'Data akademik';
  static const labelSemester = 'Semester';
  static const labelIpk = 'IPK';
  static String angkaIpk(double ipk) =>
      ipk.toStringAsFixed(2).replaceAll('.', ',');
  static const bagianKetersediaan = 'Ketersediaan membimbing';

  /// Label FilterChip hari, urut Senin–Sabtu (DateTime.monday = indeks 0).
  static const namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  // 9-R8 (V3): cukup "Mulai"/"Selesai" (ikon jam sudah menjelaskan), agar
  // utuh di kolom setengah lebar 360.
  static const jamMulai = 'Mulai';
  static const jamSelesai = 'Selesai';
  static const pilihHari = 'Pilih minimal 1 hari';
  static const jamTidakValid = 'Jam selesai harus setelah jam mulai';
  static const bagianMode = 'Mode yang bisa dilayani';
  static const modeOnline = 'Online';
  static const modeOffline = 'Offline';
  static const modeKeduanya = 'Keduanya';
  // 9-R8: keterangan kartu pilihan mode.
  static const modeOnlineSub = 'Lewat Google Meet atau Zoom';
  static const modeOfflineSub = 'Di ruang kampus';
  static const modeKeduanyaSub = 'Online dan offline';
  static const labelAlasan = 'Alasan menjadi mentor';
  static const alasanWajib = 'Alasan wajib diisi';
  // 9-R6 (V2): aturan panjang tampil sejak awal di bawah kolom.
  static String alasanBantuan(int n) => 'Minimal $n karakter';
  static String alasanMinimal(int n) => 'Alasan minimal $n karakter';
  static const bagianTranskrip = 'Transkrip nilai';
  static const unggahTranskrip = 'Unggah transkrip';
  static const mengunggah = 'Mengunggah transkrip…';
  static String namaTranskrip(String nim) => 'transkrip_$nim.pdf';
  static String transkripTerunggah(String nama) => '$nama terunggah';
  static const ganti = 'Ganti';
  static const setujuData = 'Data akademik saya boleh dipakai untuk verifikasi';
  // 9-R6 (V1): galat bagian yang bukan kolom teks.
  static const transkripWajib = 'Unggah transkrip dulu';
  static const transkripDiproses = 'Tunggu sampai transkrip selesai diunggah';
  static const setujuDataWajib = 'Centang persetujuan data untuk melanjutkan';
  static const kirimData = 'Kirim data';
  static const memeriksaData = 'Memeriksa data…';

  // Pengajuan mentor — hasil tidak memenuhi syarat umum
  static const hasilJudul = 'Hasil pemeriksaan';
  static const belumMemenuhiJudul = 'Belum memenuhi syarat';

  // 9-R23: nilai pengguna saat ini · batasnya. [semester] sudah berupa teks
  // ("Semester 1" atau "Tingkat akhir").
  static String syaratSemester(String semester, int minimal) =>
      '$semester · minimal semester $minimal';
  static String syaratIpk(String ipk, String minimal) =>
      'IPK $ipk · minimal $minimal';
  static String syaratIpkKosong(String minimal) =>
      'Belum ada IPK · minimal $minimal';
  static String syaratJumlahNilai(int jumlah, String nilai) => jumlah == 0
      ? 'Belum ada nilai $nilai ke atas · minimal 1'
      : '$jumlah mata kuliah bernilai $nilai ke atas · minimal 1';

  // 9-R23: satu kalimat penutup, sesuai syarat pertama yang belum terpenuhi.
  static String bisaMulaiSemester(int minimal) =>
      'Kamu bisa mengajukan mulai semester $minimal';
  static String bisaSetelahIpk(String minimal) =>
      'Kamu bisa mengajukan setelah IPK-mu mencapai $minimal';
  static String bisaSetelahNilai(String nilai) =>
      'Kamu bisa mengajukan setelah ada nilai $nilai ke atas';
  static const kembali = 'Kembali';

  // 8-R3: indikator tahap & daftar syarat bercentang bulat
  static String tahapKe(int ke, int total) => '$ke / $total';
  static String tahapSemantik(int ke, int total) => 'Tahap $ke dari $total';
  static const syaratTerpenuhi = 'Terpenuhi';
  static const syaratBelumTerpenuhi = 'Belum terpenuhi';

  // Pengajuan mentor — tahap 2 "Pilih mata kuliah"
  static const pilihJudul = 'Pilih mata kuliah';
  static const syaratNilai = 'Pilih mata kuliah bernilai minimal A-.';
  static const pilihMataKuliahWajib = 'Pilih minimal 1 mata kuliah';
  static const tanpaNilaiCukup = 'Belum ada mata kuliah bernilai minimal A-.';
  static const terverifikasi = 'Terverifikasi';
  static String belumMemenuhiJumlah(int n) =>
      '$n mata kuliah belum memenuhi syarat';
  static const skJudul = 'Syarat & ketentuan mentor';
  static const skWajibDibaca = 'Wajib dibaca';
  static const syaratKetentuan = [
    'Hadir tepat waktu dan memandu sesi sampai selesai.',
    'Materi sesuai mata kuliah yang diajukan.',
    // 9-E1: data contoh memuat mentor yang memandu lebih dari 3 sirkel
    // mendatang, jadi aturan "maksimal 3" diganti aturan yang memang dijaga.
    'Jadwal sesi tidak bertabrakan dengan sesi lain yang kamu ikuti atau pandu.',
    'Menjaga etika dan bahasa yang sopan.',
    'Sesi offline hanya di area kampus.',
    'Status mentor dapat dicabut bila dilaporkan dan terbukti melanggar.',
  ];
  static const setujuSk = 'Saya menyetujui syarat & ketentuan';
  static const setujuSkWajib = 'Centang syarat & ketentuan untuk melanjutkan';
  static const manfaatSertifikat = 'Sertifikat kegiatan untuk poin keaktifan';
  static const manfaatJam = 'Jam membimbing tercatat otomatis';
  static const manfaatRating = 'Rating dan lencana Mentor Sebaya';
  // 9-R4 (T5): manfaat yang memang ada fiturnya (Buat Sirkel: tanggal, jam,
  // ruang offline), menggantikan "prioritas memesan ruang" yang tanpa fitur.
  static const manfaatJadwal = 'Atur jadwal dan ruang kampus sesimu sendiri';
  static const ajukan = 'Ajukan';
  static String ajukanJumlah(int n) => 'Ajukan $n mata kuliah';
  static const pengajuanDikirim = 'Pengajuan dikirim untuk ditinjau';

  // Kelola mata kuliah mentor (7-R3)
  static const kelolaMataKuliah = 'Kelola mata kuliah';
  static const bagianDibimbing = 'Mata kuliah yang kamu bimbing';
  static const belumAdaBimbingan = 'Belum ada mata kuliah terverifikasi.';
  static const bagianBisaDitambah = 'Bisa ditambahkan';
  static const tidakAdaTambahanJudul = 'Belum ada mata kuliah lain';
  static const tidakAdaTambahanPesan =
      'Mata kuliah bernilai minimal A- akan muncul di sini.';
  static const lepas = 'Lepas';
  static String lepasJudul(String mataKuliah) => 'Lepas $mataKuliah?';
  static const lepasIsi =
      'Kamu tidak bisa membuat sirkel mata kuliah ini sampai mengajukannya lagi.';
  static String tidakBisaLepasJudul(String mataKuliah) =>
      '$mataKuliah belum bisa dilepas';
  static const tidakBisaLepasIsi =
      'Kamu masih memandu sirkel mendatang untuk mata kuliah ini.';
  static const mengerti = 'Mengerti';
  static String dilepas(String mataKuliah) =>
      'Kamu berhenti memandu $mataKuliah';
  static const tambahanDikirim = 'Mata kuliah diajukan untuk ditinjau';

  // Menu
  static const menuSirkelSaya = 'Sirkel saya';
  static const menuSimpanan = 'Simpanan';
  static const keluar = 'Keluar';
  static const batal = 'Batal';

  // Dialog konfirmasi
  static const keluarJudul = 'Keluar dari akun?';
  static const keluarIsi =
      'Kamu perlu masuk lagi untuk melihat sirkel dan jadwalmu.';

  // Halaman Simpanan
  static const simpananJudul = 'Simpanan';
  static String tabSirkel(int jumlah) => 'Sirkel ($jumlah)';
  static String tabMateri(int jumlah) => 'Materi ($jumlah)';
  // 8-R3: teks santai di keadaan kosong.
  static const sirkelKosongJudul = 'Belum ada sirkel yang kamu simpan';
  static const sirkelKosongPesan =
      'Ketuk ikon simpan di sirkel yang menarik, nanti muncul di sini.';
  static const materiKosongJudul = 'Belum ada materi yang kamu simpan';
  static const materiKosongPesan =
      'Simpan materi favoritmu biar gampang dibuka lagi.';
  // 7-R4: aksi lanjutan tab Simpanan yang kosong.
  static const jelajahiSirkel = 'Jelajahi sirkel';
  static const lihatMateri = 'Lihat materi';
  static const petunjukGeser =
      'Geser kartu ke kiri untuk menghapus dari simpanan.';
  // 9-R4: teks kembar dirujuk ke satu sumber (pola sama dengan urungkan).
  static const sirkelDihapus = SirkelStrings.dihapusDariSimpanan;
  static const materiDihapus = MateriStrings.dihapusDariSimpanan;

  /// 9-J2: sama dengan aksi Urungkan di Detail Sirkel & Detail Materi.
  static const urungkan = AppStrings.urungkan;
}
