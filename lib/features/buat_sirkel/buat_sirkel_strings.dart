/// Teks statis layar Buat Sirkel dan bottom sheet pemilih sampul.
class BuatSirkelStrings {
  BuatSirkelStrings._();

  static const judulHalaman = 'Buat sirkel';
  static const pratinjau = 'Pratinjau';
  static const pilihSampul = 'Pilih sampul';
  static const judulPratinjau = 'Judul sirkelmu';
  static const gantiSampul = 'Ketuk kartu untuk mengganti sampul';

  static const mataKuliah = 'Mata kuliah';
  static const mataKuliahWajib = 'Pilih mata kuliah terlebih dahulu';

  static const mataKuliahBantuan = 'Hanya mata kuliah yang sudah diverifikasi.';

  // 7.3b: mentor tanpa mata kuliah terverifikasi
  static const tanpaMataKuliahJudul = 'Belum ada mata kuliah yang kamu bimbing';
  static const tanpaMataKuliahPesan =
      'Tambahkan mata kuliah bernilai minimal A- untuk membuat sirkel.';
  static const kelolaMataKuliah = 'Kelola mata kuliah';

  static const judulSirkel = 'Judul sirkel';
  static const judulWajib = 'Judul sirkel wajib diisi';

  static const deskripsi = 'Deskripsi';
  static const deskripsiPetunjuk =
      'Apa yang dibahas dan apa yang perlu dibawa peserta';
  static const deskripsiWajib = 'Deskripsi wajib diisi';
  static String deskripsiMinimal(int n) => 'Deskripsi minimal $n karakter';

  static const lokasi = 'Lokasi';
  static const lokasiWajib = 'Pilih lokasi sesi';

  static const modeBelajar = 'Mode belajar';
  static const online = 'Online';
  static const offline = 'Offline';

  static const tanggal = 'Tanggal';
  static const tanggalWajib = 'Pilih tanggal sesi';
  static const pilihTanggal = 'Pilih tanggal sesi';
  static String jadwalPratinjau(String tanggal, String jam) =>
      '$tanggal · $jam';

  static const jam = 'Jam mulai';
  static const jamKosong = '--.--';
  static const jamWajib = 'Pilih jam mulai';
  static const pilihJam = 'Pilih jam sesi';

  static const durasi = 'Durasi (menit)';
  static String bentrok(String sirkel, String jadwal) =>
      'Bentrok dengan sesimu: $sirkel ($jadwal)';

  static const kuota = 'Kuota';
  static const kurangiKuota = 'Kurangi kuota';
  static const tambahKuota = 'Tambah kuota';

  static const terbitkan = 'Terbitkan sirkel';
  static const berhasil = 'Sirkel berhasil diterbitkan';

  // Pintu masuk Buat Sirkel (hanya untuk mentor yang sudah disetujui)
  static const khususMentorJudul = 'Khusus mentor';
  static const khususMentorPesan =
      'Hanya mentor yang bisa membuat sirkel. Ajukan diri jadi mentor; '
      'setelah disetujui, kamu bisa langsung membuat sirkel.';
  static const nanti = 'Nanti';
  static const ajukanMentor = 'Ajukan jadi mentor';
  static const ditinjauJudul = 'Pengajuan sedang ditinjau';
  static const ditinjauPesan =
      'Kamu bisa membuat sirkel setelah pengajuan mentor disetujui. '
      'Kabarnya akan muncul di Notifikasi.';
  static const mengerti = 'Mengerti';

  // Bottom sheet pemilih sampul
  static const sheetJudul = 'Pilih sampul';
}
