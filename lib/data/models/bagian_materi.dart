/// Satu bagian isi materi; Pembaca Materi menampilkan satu bagian per halaman.
///
/// Setiap bagian berisi judul dan 2–3 paragraf penjelasan, lalu (bila relevan)
/// rumus, contoh soal + pembahasan, potongan kode, atau tabel kecil.
class BagianMateri {
  const BagianMateri({
    required this.judul,
    required this.paragraf,
    this.rumus = const [],
    this.contoh,
    this.kode,
    this.tabel,
  });

  final String judul;
  final List<String> paragraf;

  /// Rumus penting, ditulis sebagai teks biasa (misalnya "v = s / t").
  /// Ditampilkan dalam kotak tersendiri, satu rumus per baris.
  final List<String> rumus;
  final ContohSoal? contoh;
  final KodeMateri? kode;
  final TabelMateri? tabel;

  /// Semua teks bagian ini (untuk menghitung waktu baca dan pemeriksaan isi).
  /// Sel tabel yang kosong tidak ikut dihitung: sel kosong memang diizinkan,
  /// misalnya pojok kiri atas dan sel tanpa nilai pada tabel konvolusi.
  Iterable<String> get semuaTeks => [
    judul,
    ...paragraf,
    ...rumus,
    if (contoh case final c?) ...[c.soal, c.pembahasan],
    if (kode case final k?) k.isi,
    if (tabel case final t?)
      for (final sel in [...t.kolom, for (final b in t.baris) ...b])
        if (sel.trim().isNotEmpty) sel,
  ];
}

/// Contoh soal beserta pembahasannya. [pembahasan] boleh berisi beberapa baris
/// (dipisah "\n") untuk langkah pengerjaan.
class ContohSoal {
  const ContohSoal({required this.soal, required this.pembahasan});

  final String soal;
  final String pembahasan;
}

/// Potongan kode untuk mata kuliah pemrograman; tampil monospace dalam kotak.
class KodeMateri {
  const KodeMateri({required this.bahasa, required this.isi});

  /// Nama bahasa yang ditampilkan di atas kotak, misalnya "Dart" atau "SQL".
  final String bahasa;
  final String isi;
}

/// Tabel kecil: [kolom] = judul kolom, [baris] = isi per baris (panjang sama).
class TabelMateri {
  const TabelMateri({required this.kolom, required this.baris});

  final List<String> kolom;
  final List<List<String>> baris;
}
