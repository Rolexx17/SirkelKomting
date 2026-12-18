/// Teks statis layar Beranda, kartu sesi berikutnya, dan sheet Atur mata kuliah.
class BerandaStrings {
  BerandaStrings._();

  // Sapaan sesuai jam.
  static const pagi = 'Selamat pagi,';
  static const siang = 'Selamat siang,';
  static const sore = 'Selamat sore,';
  static const malam = 'Selamat malam,';

  static const tooltipNotifikasi = 'Notifikasi';

  // Label kartu sesi berikutnya: "HARI INI", "BESOK", atau "KAMIS, 5 NOV".
  static const hariIni = 'HARI INI';
  static const besok = 'BESOK';

  /// Tanggal dari waktu_data.dart ("Rabu, 4 Nov") ditulis kapital.
  static String labelTanggal(String tanggal) => tanggal.toUpperCase();

  static String jamMode(String jam, String mode) => '$jam · $mode';
  static const online = 'Online';
  static const offline = 'Offline';
  static String jumlahAnggota(int n) => '$n anggota';

  // Mata kuliah (carousel) dan sheet Atur
  static const mataKuliahmu = 'Mata kuliahmu';
  static String krs(String tahunAkademik) => 'KRS $tahunAkademik';
  static const krsKosong = 'Belum ada mata kuliah di KRS semester ini.';
  static const atur = 'Atur';
  static const aturJudul = 'Atur mata kuliah';
  static const aturPesan =
      'Mata kuliah diambil dari KRS-mu. Pilih yang ingin tampil di Beranda.';
  static const simpan = 'Simpan';
  static const aturTersimpan = 'Mata kuliahmu diperbarui.';

  // 7-C1: ringkasan kartu & sheet mata kuliah (tanpa jalan buntu)
  static String ringkasanMataKuliah(int sirkel, int materi) =>
      '$sirkel sirkel · $materi materi';
  static const belumAdaSirkel = 'Belum ada sirkel';
  static const belumAdaMateri = 'Belum ada materi';
  static String lihatSirkel(int n) => 'Lihat sirkel ($n)';
  static const lihatMateri = 'Lihat materi';
  static const mataKuliahKosongPesan =
      'Belum ada sirkel dan materi untuk mata kuliah ini.';
  static const jelajahiSirkelLain = 'Jelajahi sirkel lain';

  // 7-C2: kartu sambutan akun baru (setelah tur selesai)
  static const panduanSambutan = 'Baru di Sirkel? Lihat panduan singkat';
  static const lihatPanduan = 'Lihat panduan';
  static const tutupPanduan = 'Tutup';

  // Jadwal terdekat (layar lebar ≥ 840)
  static const jadwalTerdekat = 'Jadwal terdekat';

  // Rekomendasi
  static const rekomendasi = 'Rekomendasi untukmu';
  static const rekomendasiKosongJudul = 'Belum ada sirkel baru';
  static const rekomendasiKosongPesan =
      'Sirkel untuk mata kuliah KRS-mu akan muncul di sini.';
  static const lihatSemuaSirkel = 'Lihat semua sirkel';
  static const lihatSemua = 'Lihat semua';
}
