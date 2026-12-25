import '../../core/constants/app_strings.dart';

/// Teks statis layar Beranda, kartu sesi berikutnya, dan sheet Atur mata kuliah.
class BerandaStrings {
  BerandaStrings._();

  // Sapaan sesuai jam.
  // 9-C3: ringkasan minggu ini di header (tanpa nada menyalahkan bila 0).
  static String ringkasanMinggu(int sesi, String jam) =>
      'Minggu ini: $sesi sesi · $jam jam belajar';
  static const mingguIniKosong = 'Minggu ini belum ada sesi';
  static String semantikRingkasanMinggu(int sesi, String jam) =>
      'Minggu ini $sesi sesi selesai dan $jam jam belajar';

  // 9-C3: kartu lanjutkan bacaan.
  static const lanjutBaca = 'Lanjut baca';
  static String semantikLanjutBaca(
    String judul,
    String mataKuliah,
    int persen,
  ) => 'Lanjut baca $judul, $mataKuliah, $persen persen';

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

  static const online = 'Online';
  static const offline = 'Offline';
  static String jumlahAnggota(int n) => '$n anggota';

  // 8-C2: kartu sorotan sesi berikutnya
  /// Pil waktu, contoh "HARI INI · 16.00" atau "RABU, 4 NOV · 16.00".
  static String labelWaktu(String label, String jam) => '$label · $jam';
  static String barengMentor(String nama) => 'bareng Kak $nama';

  /// Baris anggota: "Kamu + 4 teman", atau "Baru kamu" bila belum ada teman.
  static String kamuDanTeman(int teman) =>
      teman <= 0 ? 'Baru kamu' : 'Kamu + $teman teman';
  static const hariLagi = 'hari lagi';

  /// 9-C25: petunjuk ketuk kartu sesi bagi pembaca layar.
  static const membukaDetailSirkel = 'membuka detail sirkel';
  static const hariIniKecil = 'hari ini';
  static String semantikHariLagi(int n) => 'Sesi $n hari lagi';
  static String semantikHariIni(String jam) => 'Sesi hari ini pukul $jam';

  // 9-C2 (U1): kartu ajakan saat belum ada sesi mendatang.
  static const ajakanSesiJudul = 'Jadwalmu masih kosong';
  static const ajakanSesiPesan =
      'Gabung satu sirkel, nanti sesi berikutnya muncul di sini.';
  static const cariSirkel = AppStrings.cariSirkel;
  static const semantikJadwalKosong = 'Belum ada sesi terjadwal';

  // 8-C2: bento progres
  static const materiTuntas = 'Materi tuntas';

  /// Bagian kecil nilai ubin Materi tuntas: " / 5".
  static String materiDariDibuka(int dibuka) => ' / $dibuka';

  static const dariMateriDibuka = 'dari materi yang kamu buka';
  static const ajakMateriPertama = 'Yuk buka materi pertamamu';
  static const lencanaBerikutnya = 'Lencana berikutnya';
  // 9-C4 (T3): sama dengan detail lencana Profil ("Tinggal N lagi", tanpa
  // tanda seru) agar satu konsep satu rumusan.
  static String tinggalLagi(int n) => 'Tinggal $n lagi';
  static const semuaLencana = 'Semua lencana terkumpul';
  static String semantikCincinLencana(String nama, int nilai, int target) =>
      'Lencana $nama: $nilai dari $target';

  // Mata kuliah (carousel) dan sheet Atur
  static const mataKuliahmu = 'Mata kuliahmu';
  static String krs(String tahunAkademik) => 'KRS $tahunAkademik';
  static const krsKosong = 'Belum ada mata kuliah di KRS semester ini.';
  static const atur = 'Atur';
  static const aturJudul = 'Atur mata kuliah';
  static const aturPesan =
      'Mata kuliah diambil dari KRS-mu. Pilih yang ingin tampil di Beranda.';
  static const simpan = 'Simpan';
  static const aturWajib = 'Pilih minimal 1 mata kuliah';
  static const aturTersimpan = 'Mata kuliahmu sudah diperbarui';

  // 7-C1: ringkasan kartu & sheet mata kuliah (tanpa jalan buntu)
  // 9-C5: ringkasan dipecah dua (masing-masing berikon) agar tidak terpotong.
  static String jumlahSirkel(int n) => '$n sirkel';
  static String jumlahMateri(int n) => '$n materi';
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
  static const rekomendasiKosongJudul = 'Belum ada sirkel baru, nih';
  static const rekomendasiKosongPesan =
      'Sirkel baru untuk mata kuliah KRS-mu nanti muncul di sini.';
  static const lihatSemuaSirkel = 'Lihat semua sirkel';
  static const lihatSemua = 'Lihat semua';
}
