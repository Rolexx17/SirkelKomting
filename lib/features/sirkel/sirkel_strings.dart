/// Teks statis fitur sirkel: SirkelCard, ModeBadge, Detail Sirkel, dan dialog Gabung.
class SirkelStrings {
  SirkelStrings._();

  // Mode belajar (ModeBadge, chip, segmen filter).
  static const online = 'Online';
  static const offline = 'Offline';

  /// 8-J2: pil sampul SirkelCard, contoh "Online · Google Meet".
  static String modeLokasi(String mode, String lokasi) => '$mode · $lokasi';

  // SirkelCard
  static String sisaKursi(int n) => 'Sisa $n kursi';
  static const penuh = 'Penuh';

  /// 8-J2: label pembaca layar bar keterisian (SirkelCard) & LingkaranKursi.
  static String semantikKeterisian(int terisi, int kuota) =>
      '$terisi dari $kuota kursi terisi';

  // 8-J2: LingkaranKursi (Detail & dialog Gabung)
  static String kursiTerisiAngka(int terisi, int kuota) => '$terisi/$kuota';
  static const kursiTerisi = 'kursi terisi';
  static String kursiKosong(int n) => '$n kursi kosong';
  static const ajakanKursi =
      'Kursi putus-putus akan terisi wajahmu begitu gabung.';

  /// 9-E13: untuk lingkaran berkursi banyak (sisa kursinya berupa titik).
  static const ajakanKursiBanyak =
      'Titik kosong akan terisi begitu ada yang gabung';

  /// Eyebrow Detail, contoh "Kalkulus I · Semester 1" (ditulis kapital).
  static String mataKuliahSemester(String mataKuliah, String semester) =>
      '$mataKuliah · $semester';

  // Label status sesi (seragam di semua layar).
  static const selesai = 'Selesai';
  static const sedangBerlangsung = 'Sedang berlangsung';
  // 9-J3: label status sirkel yang dibatalkan mentor.
  static const dibatalkan = 'Dibatalkan';
  static const hariIni = 'Hari ini';
  static const besok = 'Besok';
  static String hariLagi(int n) => '$n hari lagi';
  static const tandaDisimpan = 'Disimpan';

  // Detail Sirkel
  // 9-J7: aksi pertama menu konteks (tekan-lama SirkelCard).
  static const buka = 'Buka';
  static const simpan = 'Simpan';
  static const hapusSimpanan = 'Hapus dari simpanan';
  static const lainnya = 'Lainnya';
  // 9-J2 (T10): SnackBar tanpa titik, sama dengan Detail Materi & Simpanan.
  static const disimpan = 'Sirkel disimpan';
  static const dihapusDariSimpanan = 'Sirkel dihapus dari simpanan';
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

  static const gratis = 'Gratis';
  static const gabung = 'Gabung sirkel';
  static const kamuMentor = 'Kamu mentor sirkel ini';
  static const kamuAnggota = 'Kamu anggota sirkel ini';
  static const keluarSirkel = 'Keluar sirkel';
  static const sudahSelesai = 'Sudah selesai';
  static const gabungPenuh = 'Sirkel sudah penuh';
  static const gabungLewat = 'Sesi sirkel ini sudah dimulai';
  static const keluarBerhasil = 'Kamu keluar dari sirkel';

  /// 9-J1: SnackBar bila keluar ditolak karena sesi sudah dimulai (lugas).
  static const keluarDitolakDimulai = 'Sesi sudah dimulai, tidak bisa keluar';

  // Sheet profil mentor
  static const mataKuliahTerverifikasi = 'Mata kuliah terverifikasi';

  /// Chip mata kuliah terverifikasi di profil mentor, contoh "Kalkulus I · A".
  static String mataKuliahNilai(String mataKuliah, String huruf) =>
      '$mataKuliah · $huruf';
  static String chipLainnya(int n) => '+$n lainnya';
  static const sesiDipandu = 'Sesi dipandu';
  // 8-J3: ubin & cincin rating di profil mentor.
  // 9-E18: "membimbing" lebih lebar daripada ubinnya di 360 px.
  static const jamMembimbing = 'Jam memandu';
  static String semantikRating(String rating) => 'Rating $rating dari 5';
  static const rating = 'Rating';
  static const tandaKosong = '–';
  static const ulasan = 'Ulasan';
  static const belumAdaUlasan = 'Belum ada ulasan';
  static String bintang(int n) => '$n dari 5 bintang';

  // Laporkan sirkel
  static const laporkan = 'Laporkan sirkel';

  // 9-J3: menu mentor (Ubah/Batalkan) dan Detail sirkel dibatalkan.
  static const ubahSirkel = 'Ubah sirkel';
  static const batalkanSirkel = 'Batalkan sirkel';
  static String batalkanJudul(String judul) => 'Batalkan $judul?';
  static const batalkanPesan =
      'Anggota akan dikabari dan sirkel hilang dari Jelajah.';
  static const kembali = 'Kembali';
  static const batalkanGagal = 'Sirkel ini sudah tidak bisa dibatalkan';
  static const sirkelDibatalkan = 'Sirkel dibatalkan';
  // 9-J4: SnackBar setelah membatalkan = teks tombol nonaktif (satu sumber).
  static const sirkelDibatalkanSnack = sirkelDibatalkan;
  static const cariSirkelLain = 'Cari sirkel lain';

  // 9-J3: ajak teman (salin tautan sirkel, simulasi).
  static const ajakTeman = 'Ajak teman';
  static String tautanSirkel(String id) => 'sirkel.app/s/$id';
  static const tautanDisalin = 'Tautan sirkel disalin';
  static const laporkanPesan =
      'Laporanmu dirahasiakan dan ditinjau tim Sirkel.';
  static const komentarOpsional = 'Keterangan (opsional)';
  // 9-J5 (V1): galat saat Kirim laporan ditekan tanpa alasan.
  static const alasanLaporanWajib = 'Pilih alasan laporan';
  static const kirimLaporan = 'Kirim laporan';
  // 8-J3: SnackBar sukses yang santai.
  static const laporanTerkirim = 'Laporanmu sudah kami terima';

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

  /// 9-J1: varian bila yang bertabrakan adalah sesi yang kamu pandu (mentor
  /// tidak bisa keluar dari sirkelnya sendiri, jadi sarannya berbeda).
  static String bentrokPesanDipandu({
    required String judul,
    required String jadwal,
    required String judulBentrok,
    required String jadwalBentrok,
  }) =>
      '$judul ($jadwal) bertabrakan dengan sesi yang kamu pandu: '
      '$judulBentrok ($jadwalBentrok). Pilih sirkel lain di jam yang berbeda.';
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
