/// Teks statis fitur sirkel: SirkelCard, ModeBadge, Detail Sirkel, dan dialog Gabung.
class SirkelStrings {
  SirkelStrings._();

  // Mode belajar (ModeBadge, chip, segmen filter).
  static const online = 'Online';
  static const offline = 'Offline';

  // SirkelCard
  static String sisaKursi(int n) => 'Sisa $n kursi';
  static const penuh = 'Penuh';

  // Label status sesi (seragam di semua layar).
  static const selesai = 'Selesai';
  static const sedangBerlangsung = 'Sedang berlangsung';
  static const hariIni = 'Hari ini';
  static const besok = 'Besok';
  static String hariLagi(int n) => '$n hari lagi';
  static const tandaDisimpan = 'Disimpan';

  // Detail Sirkel
  static const simpan = 'Simpan';
  static const hapusSimpanan = 'Hapus dari simpanan';
  static const lainnya = 'Lainnya';
  static const disimpan = 'Sirkel disimpan.';
  static const dihapusDariSimpanan = 'Sirkel dihapus dari simpanan.';
  static String terverifikasi(String nilai, String mataKuliah) =>
      'Terverifikasi · Nilai $nilai $mataKuliah';
  static String ratingUlasan(String rating, int jumlah) =>
      '$rating ($jumlah ulasan)';
  static String angkaRating(double r) =>
      r.toStringAsFixed(1).replaceAll('.', ',');
  static const lihatProfilMentor = 'Lihat profil mentor';
  static const tentang = 'Tentang sirkel';
  static const jadwal = 'Jadwal';
  static const lokasi = 'Lokasi';
  static String jadwalLengkap(String tanggal, String jam) => '$tanggal · $jam';
  static const lihatDenah = 'Lihat denah';
  static const areaKampus = 'Di area kampus';
  static const tautanSetelahGabung = 'Tautan muncul setelah kamu bergabung';
  static const tautanDariMentor =
      'Tautan dibagikan mentor sebelum sesi dimulai';
  static const tautanUntukMentor =
      'Bagikan tautan ke anggota sebelum sesi dimulai';
  static String anggota(int jumlah, int kuota) => 'Anggota ($jumlah/$kuota)';
  static const lihat = 'Lihat';

  // Sheet daftar anggota (hanya peserta; mentor tampil di kartu mentor)
  static String prodiAngkatan(String prodi, String angkatan) =>
      '$prodi · $angkatan';
  static const belumAdaAnggota = 'Belum ada anggota';
  static const belumAdaAnggotaPesan =
      'Anggota yang bergabung akan muncul di sini.';

  static const kuota = 'Kuota';
  static const gabung = 'Gabung sirkel';
  static const kamuMentor = 'Kamu mentor sirkel ini';
  static const kamuAnggota = 'Kamu anggota sirkel ini';
  static const keluarSirkel = 'Keluar sirkel';
  static const sudahSelesai = 'Sudah selesai';
  static const gabungPenuh = 'Sirkel sudah penuh';
  static const gabungLewat = 'Sesi sirkel ini sudah dimulai';
  static const keluarBerhasil = 'Kamu keluar dari sirkel';

  // Sheet profil mentor
  static const mataKuliahTerverifikasi = 'Mata kuliah terverifikasi';

  /// Chip mata kuliah terverifikasi di profil mentor, contoh "Kalkulus I · A".
  static String mataKuliahNilai(String mataKuliah, String huruf) =>
      '$mataKuliah · $huruf';
  static String chipLainnya(int n) => '+$n lainnya';
  static const sesiDipandu = 'Sesi dipandu';
  static const rating = 'Rating';
  static const tandaKosong = '–';
  static const ulasan = 'Ulasan';
  static const belumAdaUlasan = 'Belum ada ulasan';
  static String bintang(int n) => '$n dari 5 bintang';

  // Laporkan sirkel
  static const laporkan = 'Laporkan sirkel';
  static const laporkanPesan =
      'Laporanmu dirahasiakan dan ditinjau tim Sirkel.';
  static const komentarOpsional = 'Keterangan (opsional)';
  static const kirimLaporan = 'Kirim laporan';
  static const laporanTerkirim = 'Laporan terkirim';

  // Dialog konfirmasi keluar
  static String keluarJudul(String judul) => 'Keluar dari $judul?';
  static const keluarPesan = 'Jadwal sirkel ini akan dihapus dari Sirkel saya.';
  static const batal = 'Batal';

  // Dialog jadwal bentrok
  static const bentrokJudul = 'Jadwal bentrok';
  static String bentrokPesan({
    required String judul,
    required String jadwal,
    required String judulBentrok,
    required String jadwalBentrok,
  }) =>
      '$judul ($jadwal) bertabrakan dengan $judulBentrok ($jadwalBentrok) '
      'yang sudah kamu ikuti. Pilih sirkel lain atau keluar dari sirkel itu dulu.';
  static const mengerti = 'Mengerti';
  static const keluar = 'Keluar';
  static const judulDetail = 'Detail sirkel';
  static const tidakDitemukan = 'Sirkel tidak ditemukan';
  static const tidakDitemukanPesan =
      'Sirkel ini mungkin sudah dihapus. Silakan kembali dan pilih sirkel lain.';
  static const kembaliKeJelajah = 'Kembali ke Jelajah';

  // Dialog Gabung Berhasil
  static const gabungJudul = 'Kamu resmi gabung!';
  static const sesiPada = 'Sesinya ';
  static String infoOnline(String lokasi) =>
      '. Tautan $lokasi dibagikan mentor sebelum sesi, jadwalnya sudah ada di Sirkel saya.';
  static String infoOffline(String lokasi) =>
      '. Lokasinya di $lokasi, jadwalnya sudah ada di Sirkel saya.';
  static const nanti = 'Nanti';
  static const lihatJadwal = 'Lihat jadwal';

  // Denah lokasi (6-J4)
  static const denahJudul = 'Denah lokasi';
  static String lantai(int n) => 'Lt. $n';
  static const gedungUtama = 'Gedung Utama';
  static const areaLuar = 'Area luar Gedung Utama';
  static String gedungLantai(String gedung, int lantai) =>
      '$gedung · Lt. $lantai';
  static const gedungDanLantai = 'Gedung & lantai';
  static const petunjuk = 'Petunjuk';
  static const jadwalSesi = 'Jadwal sesi';
  static const kamuDiSini = 'Kamu di sini';
  static String semantikDenah(int lantai, String? tujuan) => tujuan == null
      ? 'Denah lantai $lantai'
      : 'Denah lantai $lantai, ruang tujuan $tujuan';
  static const ruangTidakDikenal = 'Ruang ini belum ada di denah.';
}
