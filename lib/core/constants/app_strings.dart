import '../../data/models/data_akademik.dart';

/// Teks global aplikasi. Teks khusus satu layar disimpan di `<fitur>_strings.dart`.
class AppStrings {
  AppStrings._();

  static const appName = 'Sirkel';
  static const tagline = 'Belajar bareng, nggak ada yang ketinggalan.';
  static const sdgLabel = 'Mendukung SDG 4 · Pendidikan Berkualitas';

  /// 9-R6: angka di kotak merah kecil pil SDG 4 (Splash).
  static const sdgAngka = '4';

  /// Label pembaca layar LogoSirkel (8-R1).
  static const logoSirkel = 'Logo Sirkel';

  // Tooltip tombol mata di kolom kata sandi (AppTextField).
  static const tampilkanSandi = 'Tampilkan kata sandi';
  static const sembunyikanSandi = 'Sembunyikan kata sandi';

  /// 9-J2: aksi SnackBar setelah menghapus dari simpanan (Detail Sirkel,
  /// Detail Materi, Simpanan). Satu konstanta agar teksnya seragam.
  static const urungkan = 'Urungkan';

  /// 9-C4: aksi ke Jelajah dari Beranda (kartu ajakan), Sirkel saya (keadaan
  /// kosong), dan detail lencana. Satu konstanta agar teksnya seragam.
  static const cariSirkel = 'Cari sirkel';

  /// 9-J9: keadaan TombolProses untuk pembaca layar (label tombolnya sedang
  /// diganti indikator atau centang).
  static String tombolMemproses(String label) => '$label, sedang diproses';
  static String tombolBerhasil(String label) => '$label, berhasil';

  // 7.5b: semester berjalan pengguna. Semester 1–8 → "Semester N"; semester
  // 9–14 (melewati kurikulum S1) → "Tingkat akhir". Semester mata kuliah atau
  // materi tidak memakai helper ini.
  static const tingkatAkhir = 'Tingkat akhir';
  static String labelSemester(int semester) =>
      DataAkademik.semesterTingkatAkhir(semester)
      ? tingkatAkhir
      : 'Semester $semester';
}
