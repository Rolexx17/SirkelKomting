/// Teks statis halaman Profil.
class ProfilStrings {
  ProfilStrings._();

  static const peranPeserta = 'Peserta';
  static const peranMentor = 'Mentor';
  static const peranMenunggu = 'Menunggu tinjauan';
  static String prodiAngkatan(String prodi, String angkatan) =>
      '$prodi · $angkatan';

  // Statistik (angkanya dibaca dari DummyData)
  static const statSirkel = 'Sirkel';
  static const statJamBelajar = 'Jam belajar';
  static const statLencana = 'Lencana';

  // Lencana
  static const lencanaJudul = 'Lencana';
  static const semua = 'Semua';
  static const semuaLencanaJudul = 'Semua lencana';
  static String lencanaTerkumpul(int didapat, int total) =>
      '$didapat dari $total lencana didapat';
  static String progres(int nilai, int target) => '$nilai/$target';
  static const didapat = 'Sudah didapat';
  static const belumDidapat = 'Belum didapat';
  static const syaratLabel = 'Syarat';
  static String sisaMenujuLencana(int sisa) => 'Kurang $sisa lagi';

  // Nama dan syarat lencana (target dihitung di lencana_progres.dart)
  static const lencanaSesiPertama = 'Sesi Pertama';
  static const syaratSesiPertama = 'Bergabung ke 1 sirkel';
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

  // Ubah profil
  static const ubahProfil = 'Ubah profil';
  static const simpan = 'Simpan';
  static const profilDiperbarui = 'Profil diperbarui';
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
  static const sedangDiverifikasi = 'Sedang diverifikasi';
  static String membimbing(List<String> mataKuliah) =>
      'Membimbing ${mataKuliah.join(', ')}';
  static const manfaatMentor = 'Manfaat mentor';
  static const statSesiDipandu = 'Sesi dipandu';
  static const statJamMembimbing = 'Jam membimbing';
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

  // Sheet pengajuan mentor
  static const ajukanJudul = 'Ajukan jadi mentor';
  static const syaratMentor =
      'Syarat: nilai minimal A- dan minimal semester 3.';
  static const belumMemenuhiJudul = 'Belum memenuhi syarat';
  static const tanpaNilaiCukup = 'Belum ada mata kuliah bernilai minimal A-.';
  static String minimalSemester(int n) => 'Minimal semester $n';
  static const manfaatSertifikat = 'Sertifikat kegiatan untuk poin keaktifan';
  static const manfaatJam = 'Jam membimbing tercatat otomatis';
  static const manfaatRating = 'Rating dan lencana Mentor Sebaya';
  static const ajukan = 'Ajukan';
  static String ajukanJumlah(int n) => 'Ajukan $n mata kuliah';
  static const pengajuanDikirim = 'Pengajuan dikirim untuk diverifikasi';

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
  static const sirkelKosongJudul = 'Belum ada sirkel tersimpan';
  static const sirkelKosongPesan = 'Ketuk ikon simpan di Detail Sirkel.';
  static const materiKosongJudul = 'Belum ada materi tersimpan';
  static const materiKosongPesan = 'Ketuk Simpan di Detail Materi.';
  static const petunjukGeser =
      'Geser kartu ke kiri untuk menghapus dari simpanan.';
  static const sirkelDihapus = 'Sirkel dihapus dari simpanan';
  static const materiDihapus = 'Materi dihapus dari simpanan';
  static const urungkan = 'Urungkan';
}
