/// Teks statis Ruang materi, Detail materi, Pembaca, dan MateriCard.
class MateriStrings {
  MateriStrings._();

  // Ruang Materi
  static const judul = 'Ruang materi';
  // 9-E2 (T10): subjudul tanpa titik.
  static const subjudul = 'Rangkuman materi per mata kuliah';
  static const semua = 'Semua';
  static const krsSaya = 'KRS saya';

  /// DropdownMenu mata kuliah (7-E3): bisa diketik untuk mencari.
  static const labelMataKuliah = 'Mata kuliah';
  static const kosongJudul = 'Belum ada materi, nih';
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

  /// Info singkat di MateriCard, contoh: "9 menit".
  ///
  /// 9-E12: "PPT · 9 menit" masih terpotong di kartu 2 kolom bila huruf HP
  /// sedikit diperbesar, jadi hanya waktu bacanya; format & jumlah halaman ada
  /// di Detail materi ([infoMateri]).
  static String infoKartu(int menit) => '$menit menit';

  /// Info MateriCard untuk materi yang sudah selesai dibaca (waktu baca tidak
  /// relevan lagi), contoh: "12 halaman".
  static String infoKartuSelesai(int halaman) => '$halaman halaman';
  static const tersimpan = 'Tersimpan';

  /// 8-E2: label pembaca layar bar progres baca di MateriCard.
  static String semantikProgresBaca(int persen) => 'Sudah dibaca $persen%';

  /// 8-E2: cincin "N/M" di Detail materi; 9-E12: [bagianKecil] di bawahnya.
  static String bagianDibaca(int n, int m) => '$n/$m';
  static const bagianKecil = 'bagian';
  static String semantikBagianDibaca(int n, int m) =>
      '$n dari $m bagian dibaca';
  static const tooltipSimpan = 'Simpan materi';
  static const tooltipBatalSimpan = 'Hapus dari simpanan';
  static const disimpan = 'Materi disimpan';
  static const dihapusDariSimpanan = 'Materi dihapus dari simpanan';
  static const mulaiBaca = 'Mulai baca';

  /// 9-E7: aksi menu tekan-lama MateriCard; simpan/hapus memakai
  /// [tooltipSimpan] & [tooltipBatalSimpan].
  static const buka = 'Buka';
  static const lanjutBacaMenu = 'Lanjut baca';

  /// Status & tombol setelah materi selesai dibaca (7-E3).
  static const selesaiDibaca = 'Selesai dibaca';
  static const bacaLagi = 'Baca lagi';

  // 8-E2: sheet Materi tuntas (pengganti SnackBar "Materi selesai dibaca").
  static const tuntasJudul = 'Materi tuntas!';
  static String tuntasPesan(String mataKuliah) =>
      'Satu materi $mataKuliah beres. Mau bahas bareng teman biar makin nempel?';
  static const ubinBagian = 'Bagian';
  static const ubinMenitBaca = 'Menit baca';
  static const ubinTotalTuntas = 'Materi tuntas';
  static String cariSirkelMk(String mataKuliah) => 'Cari sirkel $mataKuliah';
  static const jelajahiSirkel = 'Jelajahi sirkel';
  static const kembaliKeMateri = 'Kembali ke materi';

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
  // 9-E2 (T7): nama layar mengikuti judul AppBar "Ruang materi".
  static const kembaliKeRuangMateri = 'Kembali ke Ruang materi';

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

  /// 9-E20: tombol di bagian terakhir selama masih ada bagian yang belum dibaca.
  /// Spasi pertamanya tak terputus, agar dua barisnya "Baca yang" dan
  /// "terlewat".
  static const bacaTerlewat = 'Baca\u00A0yang terlewat';
}
