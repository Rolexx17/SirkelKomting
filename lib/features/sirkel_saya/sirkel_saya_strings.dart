import '../../core/constants/app_strings.dart';

/// Teks statis layar Sirkel saya. Nama hari/bulan dan format tanggal ada di
/// waktu_data.dart.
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
  // 8-C3: teks santai di keadaan kosong.
  static const riwayatKosongJudul = 'Riwayatmu masih kosong';
  static const riwayatKosongPesan =
      'Sesi yang sudah kamu ikuti nanti muncul di sini.';

  // Navigasi minggu pada strip hari
  static const mingguSebelumnya = 'Minggu sebelumnya';
  static const mingguBerikutnya = 'Minggu berikutnya';
  static String rentangMinggu(String awal, String akhir) => '$awal – $akhir';

  // Tanggal terpilih tanpa sesi
  static const tidakAdaSesiJudul = 'Tanggal ini masih kosong';
  static const tidakAdaSesiPesan = 'Belum ada jadwal di tanggal ini.';

  /// Contoh: "Sesi berikutnya: Kamis, 5 Nov".
  static String sesiBerikutnya(String tanggal) => 'Sesi berikutnya: $tanggal';

  // Keterangan waktu mulai sesi terdekat
  static String mulaiMenit(int menit) => 'Mulai dalam $menit menit';
  static String mulaiJam(int jam) => 'Mulai dalam $jam jam';
  static String besokJam(String jam) => 'Besok, $jam';
  static String mulaiHari(int hari) => 'Mulai $hari hari lagi';

  // Tombol sesi: "Masuk sesi" bila sudah waktunya, selain itu "Detail sesi".
  static const masukSesi = 'Masuk sesi';
  static const detailSesi = 'Detail sesi';

  // Sheet detail sesi
  static const waktu = 'Waktu';
  static const lokasi = 'Lokasi';
  static String waktuSesi(String tanggal, String jam) => '$tanggal · $jam';

  /// Tautan rapat simulasi (tanpa server).
  static String tautanOnline(String sirkelId) => 'meet.sirkel.app/$sirkelId';
  static const salinTautan = 'Salin tautan';
  static const tautanDisalin = 'Tautan disalin';
  static String bantuanMasuk(int menit) =>
      'Bisa masuk $menit menit sebelum sesi dimulai';
  static String membuka(String lokasi) => 'Membuka $lokasi… (simulasi)';

  // Sirkel offline: tombol utama (sheet & SesiCard) membuka denah lokasi.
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

  /// Tooltip & label pembaca layar setiap bintang: "4 dari 5 bintang".
  static String labelBintang(int n) => '$n dari 5 bintang';

  /// 9-C2 (U3): makna nilai di bawah bintang (bukan sekadar "4 bintang").
  static const _maknaBintang = [
    'Kurang membantu',
    'Lumayan',
    'Cukup membantu',
    'Membantu',
    'Sangat membantu',
  ];
  static String maknaBintang(int n) =>
      _maknaBintang[(n < 1 ? 1 : (n > 5 ? 5 : n)) - 1];
  static const komentarOpsional = 'Komentar (opsional)';
  // 9-C5 (V1): galat saat Kirim ditekan tanpa bintang.
  static const bintangWajib = 'Pilih bintang dulu';
  static const kirim = 'Kirim';
  static const terimaKasihPenilaian = 'Terima kasih atas penilaianmu';

  static const jadwalKosongJudul = 'Jadwalmu masih lowong';
  static const jadwalKosongPesan =
      'Gabung sirkel, nanti jadwal sesimu muncul di sini.';
  static const sirkelKosongJudul = 'Kamu belum ikut sirkel';
  static const sirkelKosongPesan = 'Yuk, cari sirkel yang cocok di Jelajah.';
  // 7-C4: aksi lanjutan keadaan kosong (tidak ada jalan buntu).
  static const cariSirkel = AppStrings.cariSirkel;
  static const lihatJadwal = 'Lihat jadwal';
}
