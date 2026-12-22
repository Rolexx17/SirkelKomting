/// Teks statis layar Buat sirkel / Ubah sirkel dan bottom sheet pemilih sampul.
class BuatSirkelStrings {
  BuatSirkelStrings._();

  static const judulHalaman = 'Buat sirkel';

  // 9-E3: mode ubah (mentor mengubah sirkel buatannya).
  static const judulUbah = 'Ubah sirkel';
  static const simpanPerubahan = 'Simpan perubahan';
  static const perubahanDisimpan = 'Perubahan disimpan';
  static const mataKuliahTerkunci = 'Mata kuliah tidak bisa diubah';
  static String kuotaMinimalAnggota(int n) =>
      'Kuota minimal $n, sesuai jumlah anggota';
  static const jamLewat = 'Jam mulai sudah lewat';
  static const gagalUbah = 'Sirkel ini sudah tidak bisa diubah';
  static const ubahTidakDitemukanJudul = 'Sirkel tidak ditemukan';
  static const ubahTidakDitemukanPesan =
      'Sirkel ini mungkin sudah dibatalkan atau dihapus.';
  static const kembali = 'Kembali';
  static const pratinjau = 'Pratinjau';
  static const pilihSampul = 'Pilih sampul';
  static const judulPratinjau = 'Judul sirkelmu';
  static const gantiSampul = 'Ketuk kartu untuk mengganti sampul';

  static const mataKuliah = 'Mata kuliah';
  static const mataKuliahWajib = 'Pilih mata kuliah terlebih dahulu';

  // 9-E4 (T2, T10): status akhir = "terverifikasi"; teks bantuan kolom tanpa
  // titik (sama dengan helperText lain, mis. NIM).
  static const mataKuliahBantuan = 'Hanya mata kuliah yang sudah terverifikasi';

  // 7.3b: mentor tanpa mata kuliah terverifikasi
  // 8-E3: teks santai di keadaan kosong.
  static const tanpaMataKuliahJudul =
      'Belum ada mata kuliah yang bisa kamu pandu';
  static const tanpaMataKuliahPesan =
      'Tambahkan mata kuliah bernilai minimal A-, lalu buat sirkel pertamamu.';
  static const kelolaMataKuliah = 'Kelola mata kuliah';

  // 8-E3: judul kartu bagian form (berbeda dari label kolom di dalamnya).
  static const bagianMataKuliah = 'Mata kuliah & judul';
  static const bagianDeskripsi = 'Isi sesi';
  static const bagianModeTempat = 'Mode & tempat';
  static const bagianJadwal = 'Jadwal';
  static const bagianKuota = 'Kuota peserta';

  static const judulSirkel = 'Judul sirkel';
  static const judulWajib = 'Judul sirkel wajib diisi';

  static const deskripsi = 'Deskripsi';
  static const deskripsiPetunjuk =
      'Apa yang dibahas dan apa yang perlu dibawa peserta';
  static const deskripsiWajib = 'Deskripsi wajib diisi';
  static String deskripsiMinimal(int n) => 'Deskripsi minimal $n karakter';
  // 9-E5 (V2): aturan panjang tampil sejak awal di bawah kolom.
  static String deskripsiBantuan(int n) => 'Minimal $n karakter';

  static const lokasi = 'Lokasi';
  static const lokasiWajib = 'Pilih lokasi sesi';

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
  // 9-E13: nilai slider kuota (label & pembaca layar).
  static String bacaKuota(int n) => '$n kursi';

  static const terbitkan = 'Terbitkan sirkel';
  // 8-E3: SnackBar sukses yang santai.
  static const berhasil = 'Sirkelmu sudah terbit';
  // 9-E1: terbit ditolak karena mata kuliah belum terverifikasi (galat, lugas).
  static const gagalTidakBerhak =
      'Kamu belum terverifikasi untuk mata kuliah ini';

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
