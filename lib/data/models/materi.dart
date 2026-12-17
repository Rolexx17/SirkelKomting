import 'bagian_materi.dart';

/// Materi belajar (rangkuman) yang disediakan aplikasi per mata kuliah.
/// Sejak Iterasi 6 materi tidak mencantumkan pengunggah; isinya konten asli per
/// bagian (6-E4) yang disimpan di `lib/data/konten/`.
class Materi {
  const Materi({
    required this.id,
    required this.judul,
    required this.mataKuliah,
    required this.prodi,
    required this.format,
    required this.halaman,
    required this.cover,
    required this.bagian,
    required this.ringkasan,
  });

  final String id;
  final String judul;
  final String mataKuliah;

  /// Prodi penyusun materi (nama prodi atau `MataKuliah.prodiUmum`); dipakai
  /// mencari semester bila mata kuliah tidak ada di prodi pengguna.
  final String prodi;

  /// Jenis berkas: "PDF" atau "PPT".
  final String format;

  /// Jumlah halaman (PDF) atau slide (PPT) berkas aslinya.
  final int halaman;
  final String cover;
  final List<BagianMateri> bagian;

  /// Poin penting di akhir materi (3–5 butir).
  final List<String> ringkasan;

  /// Kecepatan baca rata-rata untuk teks pelajaran (kata per menit).
  static const kataPerMenit = 180;

  /// Banyak bagian di Pembaca Materi (minimal 1).
  int get jumlahBagian => bagian.isEmpty ? 1 : bagian.length;

  /// Semua teks materi (judul bagian, paragraf, contoh, kode, tabel, ringkasan).
  Iterable<String> get semuaTeks => [
    for (final b in bagian) ...b.semuaTeks,
    ...ringkasan,
  ];

  /// Perkiraan waktu baca dalam menit, dihitung dari jumlah kata isi asli
  /// (dibulatkan ke atas, minimal 1) sehingga selalu sesuai panjang materi.
  int get menitBaca {
    var kata = 0;
    for (final teks in semuaTeks) {
      kata += teks.split(RegExp(r'\s+')).where((k) => k.isNotEmpty).length;
    }
    final menit = (kata / kataPerMenit).ceil();
    return menit < 1 ? 1 : menit;
  }

  /// true bila ada potongan kode (materi pemrograman).
  bool get adaKode => bagian.any((b) => b.kode != null);

  /// Rentang halaman asli untuk bagian ke-[bagian] (mulai 0). Halaman dibagi rata,
  /// misalnya 12 halaman / 4 bagian → 1–3, 4–6, 7–9, 10–12. Bila halaman lebih
  /// sedikit dari bagian, beberapa bagian berbagi halaman yang sama.
  ({int awal, int akhir}) rentangHalaman(int bagian) {
    final awal = (bagian * halaman) ~/ jumlahBagian + 1;
    final akhir = ((bagian + 1) * halaman) ~/ jumlahBagian;
    return (awal: awal, akhir: akhir < awal ? awal : akhir);
  }
}
