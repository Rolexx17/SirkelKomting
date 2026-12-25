import '../../core/constants/app_strings.dart';

/// 9-E14: kalimat & tombol pintasan maskot. Aturan Iterasi 8–9: kalimat pendek,
/// "kamu", tanpa titik, tanpa emoji. Angka 0 tidak pernah ditulis (pemanggilnya
/// memilih kalimat lain).
class MaskotStrings {
  MaskotStrings._();

  // ---- Tombol ----
  static const bukaNotifikasi = 'Buka Notifikasi';
  static const sirkelKrs = 'Sirkel untuk KRS-ku';
  static const simpanan = 'Simpanan';
  static const aturUlangFilter = 'Atur ulang filter';
  static const lanjutBaca = 'Lanjut baca';
  static const lihatSesiItu = 'Lihat sesi itu';
  static const bacaMaterinya = 'Baca materinya';
  static const cariSirkelnya = 'Cari sirkelnya';
  static const cariSirkel = AppStrings.cariSirkel;

  // ---- Tab ----
  static const beranda = 'Mau belajar apa hari ini?';
  static String sirkelMuat(int n) => '$n sirkel KRS-mu masih muat di jadwalmu';
  static const jelajah = 'Cari topik yang bikin kamu penasaran';
  static String sampaiBagian(int bagian, String judul) =>
      'Sampai bagian $bagian di $judul';
  static const ruangMateri = 'Pilih satu materi, baca sedikit dulu';
  static String menujuLencana(int sisa, String nama) =>
      'Tinggal $sisa lagi untuk $nama';
  static const profil = 'Semua kemajuanmu tercatat di sini';

  // ---- Detail sirkel ----
  static String bentrok(String judul, String jam) =>
      'Bentrok dengan $judul, $jam';
  static const jadwalKosong = 'Jadwalmu kosong di jam ini';
  static const siapkanSesi = 'Siapkan pertanyaanmu sebelum sesi';

  /// Untuk mentornya.
  static const siapkanBahan = 'Siapkan bahan sesimu, yuk';
  static const materiSiap = 'Materinya bisa kamu baca kapan saja';
  static const sirkelLain = 'Lihat dulu, siapa tahu cocok';

  // ---- Materi ----
  static String sisaBaca(int bagian, int jumlah, int menit) =>
      'Bagian $bagian dari $jumlah, sisa ±$menit menit';
  static const belumDibaca = 'Baca satu bagian dulu juga boleh';
  static const sudahTuntas = 'Sudah tuntas, bahas bareng teman yuk';

  // ---- Form ----
  /// "Tinggal lokasi", "Tinggal lokasi dan jadwal", "Tinggal judul, lokasi, dan
  /// jadwal".
  static String tinggal(List<String> isian) => 'Tinggal ${daftar(isian)}';
  static String masihKosong(int n) => 'Masih ada $n isian yang kosong';
  static const formLengkap = 'Semua sudah terisi, cek sekali lagi ya';
  static const belumMemenuhi = 'Belum cukup sekarang, coba lagi nanti ya';
  static const kelolaMataKuliah = 'Tambah atau lepas mata kuliahmu di sini';

  static String daftar(List<String> isi) => switch (isi) {
    [] => '',
    [final satu] => satu,
    [final a, final b] => '$a dan $b',
    [...final awal, final akhir] => '${awal.join(', ')}, dan $akhir',
  };

  // Isian Buat Sirkel & Pengajuan mentor: di dalam kalimat (huruf kecil) dan di
  // tombolnya.
  static const isianMataKuliah = 'mata kuliah';
  static const isianJudul = 'judul';
  static const isianDeskripsi = 'deskripsi';
  static const isianLokasi = 'lokasi';
  static const isianTanggal = 'tanggal';
  static const isianJam = 'jam mulai';
  static const isianJadwal = 'jadwal';
  static const isianHari = 'hari mengajar';
  static const isianAlasan = 'alasan';
  static const isianTranskrip = 'transkrip';
  static const isianPersetujuan = 'persetujuan';

  /// Label tombol dari nama isiannya: "lokasi" → "Isi lokasi".
  static String isi(String isian) => 'Isi $isian';

  // ---- Sesi yang segera mulai ----
  static String sesiSegera(String judul, int menit) =>
      '$judul mulai $menit menit lagi';

  // ---- Halaman tanpa pintasan ----
  static const sirkelSaya = 'Semua sesimu berkumpul di sini';
  static const layarSimpanan = 'Yang kamu simpan aman di sini';
  static const notifikasi = 'Kabar lamamu masih ada di sini';
  static const pengaturan = 'Atur Sirkel senyamanmu di sini';
  static const bantuan = 'Bingung? Cari jawabannya di sini';
  static const denah = 'Ikuti garis putus-putusnya ya';

  // ---- 9-R24: tawaran sekali untuk akun baru ----
  static const tawaranAvatar = 'Mau pilih avatarmu dulu?';
  static const pilihAvatar = 'Pilih avatar';
  static const nantiSaja = 'Nanti saja';

  // ---- 9-J20: fakta acak ----
  static const satuLagi = 'Satu lagi';

  // ---- 9-C23: Kenalan dengan maskot ----
  static const kenalan = 'Kenalan dengan maskot';
  static const kenalanSub = 'Ketuk, tarik, atau geser';

  /// Judul & penjelasan setiap baris, urut dari atas.
  static const kenalanKetuk = (
    'Ketuk aku',
    'Ada jalan pintas untuk halaman yang sedang kamu buka',
  );
  static const kenalanKabar = ('Ketuk kabarku', 'Langsung menuju isinya');
  static const kenalanTarik = (
    'Tarik kabarku ke bawah',
    'Baca kabar lengkapnya',
  );
  static const kenalanGeser = ('Geser ke atas', 'Kabarnya langsung tertutup');
  static const kenalanPenutup = 'Aku punya reaksi lain, coba temukan sendiri';
  static const kenalanMati = 'Maskot sedang dimatikan di Pengaturan';
}
