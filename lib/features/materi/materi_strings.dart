/// Teks statis Ruang Materi, Detail Materi, Pembaca Materi, dan MateriCard.
class MateriStrings {
  MateriStrings._();

  // Ruang Materi
  static const judul = 'Ruang materi';
  static const subjudul = 'Rangkuman materi per mata kuliah.';
  static const semua = 'Semua';
  static const krsSaya = 'KRS saya';

  /// DropdownMenu mata kuliah (7-E3): bisa diketik untuk mencari.
  static const labelMataKuliah = 'Mata kuliah';
  static const kosongJudul = 'Belum ada materi';
  static const kosongPesan = 'Materi untuk mata kuliah ini belum tersedia.';
  static const kosongKrsPesan = 'Belum ada materi untuk mata kuliah KRS-mu.';
  static const lihatSemuaMateri = 'Lihat semua materi';

  // Detail Materi
  static const judulDetail = 'Detail materi';

  /// Satu baris info sekunder, contoh: "Semester 1 · PDF · 12 halaman · 9 menit baca".
  /// [semester] null (mata kuliah tidak ada di kurikulum) → tanpa semester.
  static String infoMateri(
    int? semester,
    String format,
    int halaman,
    int menit,
  ) =>
      '${semester == null ? '' : 'Semester $semester · '}'
      '$format · $halaman halaman · $menit menit baca';

  /// Info singkat di MateriCard, contoh: "PDF · 12 hlm · 9 mnt".
  static String infoKartu(String format, int halaman, int menit) =>
      '$format · $halaman hlm · $menit mnt';

  /// Info MateriCard untuk materi yang sudah selesai dibaca (tanpa waktu
  /// baca), contoh: "PDF · 12 hlm".
  static String infoKartuSelesai(String format, int halaman) =>
      '$format · $halaman hlm';
  static const tersimpan = 'Tersimpan';
  static const tooltipSimpan = 'Simpan materi';
  static const tooltipBatalSimpan = 'Hapus dari simpanan';
  static const disimpan = 'Materi disimpan';
  static const dihapusDariSimpanan = 'Materi dihapus dari simpanan';
  static const mulaiBaca = 'Mulai baca';

  /// Status & tombol setelah materi selesai dibaca (7-E3).
  static const selesaiDibaca = 'Selesai dibaca';
  static const bacaLagi = 'Baca lagi';
  static const materiSelesaiDibaca = 'Materi selesai dibaca';

  /// Tombol utama setelah materi pernah dibuka, contoh: "Lanjut baca (Bagian 2)".
  static String lanjutBaca(int bagian) => 'Lanjut baca (Bagian $bagian)';
  static const daftarIsi = 'Daftar isi';
  static const terakhirDibaca = 'Terakhir dibaca';

  /// Contoh: "hlm 1–3" (atau "hlm 1" bila satu halaman).
  static String rentang(int awal, int akhir) =>
      'hlm ${awal == akhir ? '$awal' : '$awal–$akhir'}';
  static const tidakDitemukan = 'Materi tidak ditemukan';
  static const tidakDitemukanPesan =
      'Materi ini mungkin sudah dihapus. Silakan kembali dan pilih materi lain.';
  static const kembaliKeRuangMateri = 'Kembali ke Ruang Materi';

  // Pembaca Materi
  /// Contoh: "Bagian 1 dari 4 · hlm 1–3" (atau "hlm 1" bila satu halaman).
  static String subjudulPembaca(int ke, int total, int awal, int akhir) =>
      'Bagian $ke dari $total · ${rentang(awal, akhir)}';
  static String labelBagian(int ke) => 'Bagian $ke';
  static const rumus = 'Rumus';
  static const contohSoal = 'Contoh soal';
  static const pembahasan = 'Pembahasan';
  static const ringkasan = 'Ringkasan';
  static const sebelumnya = 'Sebelumnya';
  static const berikutnya = 'Berikutnya';
  static const selesai = 'Selesai';
}
