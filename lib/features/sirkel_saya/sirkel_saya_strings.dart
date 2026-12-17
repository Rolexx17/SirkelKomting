/// Teks statis layar Sirkel Saya, termasuk nama hari dan bulan untuk format tanggal.
class SirkelSayaStrings {
  SirkelSayaStrings._();

  static const judul = 'Sirkel saya';
  static const jadwal = 'Jadwal';
  static String diikuti(int jumlah) => 'Diikuti ($jumlah)';
  static String riwayat(int jumlah) => 'Riwayat ($jumlah)';
  static const kamuMentor = 'Kamu mentor';
  static const nilaimu = 'Nilaimu';
  static String nilaimuSemantik(int bintang) =>
      'Nilaimu $bintang dari 5 bintang';
  static const riwayatKosongJudul = 'Belum ada riwayat';
  static const riwayatKosongPesan =
      'Sesi yang sudah selesai akan muncul di sini.';

  // Navigasi minggu pada strip hari
  static const mingguSebelumnya = 'Minggu sebelumnya';
  static const mingguBerikutnya = 'Minggu berikutnya';
  static String rentangMinggu(String awal, String akhir) => '$awal – $akhir';

  // Tanggal terpilih tanpa sesi
  static const tidakAdaSesiJudul = 'Tidak ada sesi';
  static const tidakAdaSesiPesan = 'Belum ada jadwal di tanggal ini.';

  /// Contoh: "Sesi berikutnya: Kamis, 5 Nov".
  static String sesiBerikutnya(String tanggal) => 'Sesi berikutnya: $tanggal';

  // Keterangan waktu mulai sesi terdekat
  static String mulaiMenit(int menit) => 'Mulai dalam $menit menit';
  static String mulaiJam(int jam) => 'Mulai dalam $jam jam';
  static String besokJam(String jam) => 'Besok, $jam';
  static String mulaiHari(int hari) => 'Mulai $hari hari lagi';
  static const sedangBerlangsung = 'Sedang berlangsung';

  // Tombol sesi: "Masuk sesi" bila sudah waktunya, selain itu "Detail sesi".
  static const masukSesi = 'Masuk sesi';
  static const detailSesi = 'Detail sesi';

  // Sheet detail sesi
  static const waktu = 'Waktu';
  static const lokasi = 'Lokasi';
  static String rentangJam(String mulai, String selesai) => '$mulai–$selesai';
  static String waktuSesi(String tanggal, String jam) => '$tanggal · $jam';

  /// Contoh: "Rabu, 4 Nov".
  static String hariTanggal(String hari, String tanggal) => '$hari, $tanggal';

  /// Tautan rapat simulasi (tanpa server).
  static String tautanOnline(String sirkelId) => 'meet.sirkel.app/$sirkelId';
  static const salinTautan = 'Salin tautan';
  static const tautanDisalin = 'Tautan disalin';
  static String bantuanMasuk(int menit) =>
      'Bisa masuk $menit menit sebelum sesi dimulai';
  static String membuka(String lokasi) => 'Membuka $lokasi… (simulasi)';

  // Sirkel offline: tombol utama sheet membuka lokasi, bukan rapat online.
  static const lihatLokasi = 'Lihat lokasi';
  static const lihatDenah = 'Lihat denah';
  static const lihatDetailSirkel = 'Lihat detail sirkel';

  // Penilaian mentor setelah sesi
  /// Contoh: "Bagaimana sesi Kalkulus I kemarin?".
  static String tanyaPenilaian(String mataKuliah, String kapan) =>
      'Bagaimana sesi $mataKuliah $kapan?';
  static const hariIni = 'hari ini';
  static const kemarin = 'kemarin';
  static String hariLalu(String hari) => '$hari lalu';
  static const beriNilai = 'Beri nilai';
  static const beriNilaiJudul = 'Beri nilai sesi';
  static String labelBintang(int n) => '$n bintang';
  static const komentarOpsional = 'Komentar (opsional)';
  static const kirim = 'Kirim';
  static const terimaKasihPenilaian = 'Terima kasih atas penilaianmu';

  static const jadwalKosongJudul = 'Belum ada jadwal';
  static const jadwalKosongPesan = 'Gabung sirkel untuk melihat jadwal sesimu.';
  static const sirkelKosongJudul = 'Belum ikut sirkel';
  static const sirkelKosongPesan = 'Temukan sirkel di tab Jelajah.';

  // Format tanggal Indonesia tanpa paket intl. Urutan mengikuti DateTime.weekday
  // (Senin = 1) dan DateTime.month (Januari = 1), jadi indeksnya dikurangi 1.
  static const namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static const namaHariSingkat = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];
  static const namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  static const namaBulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Contoh: "Kamis, 9 Oktober".
  static String tanggal(String hari, int tanggal, String bulan) =>
      '$hari, $tanggal $bulan';

  /// Contoh: "5 Nov".
  static String tanggalBulan(int tanggal, String bulan) => '$tanggal $bulan';
}
