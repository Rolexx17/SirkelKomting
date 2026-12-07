// Parser hari & jam untuk data sirkel. Data menyimpan hari ("Senin & Rabu") dan
// jam ("19.00") sebagai teks, jadi perlu diubah ke angka agar bisa dihitung.
// Sengaja ditulis di folder data/ supaya model tidak bergantung pada file fitur.

/// Kode 3 huruf pertama nama hari, urut Senin (1) … Minggu (7) seperti `DateTime.weekday`.
const _kodeHari = ['sen', 'sel', 'rab', 'kam', 'jum', 'sab', 'min'];

/// Mengubah teks hari menjadi daftar nomor hari ISO, terurut dan tanpa duplikat.
///
/// Contoh: "Kamis" → [4], "Senin & Rabu" → [1, 3], "Senin, Rabu & Jumat" → [1, 3, 5].
/// Pemisah yang dikenali: koma dan "&". Nama yang tidak dikenal dilewati.
List<int> nomorHariDariTeks(String hari) {
  final hasil = <int>{};
  for (final bagian in hari.split(RegExp(r'[,&]'))) {
    final kata = bagian.trim().toLowerCase();
    if (kata.length < 3) continue;
    final i = _kodeHari.indexOf(kata.substring(0, 3));
    if (i != -1) hasil.add(i + 1);
  }
  return hasil.toList()..sort();
}

const _namaHari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _namaBulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Label tanggal sesi relatif terhadap [sekarang]: "Hari ini", "Besok", atau
/// "Rabu, 4 Nov". Hanya tanggal yang dibandingkan, jam diabaikan.
String labelHariSesi(DateTime sesi, DateTime sekarang) {
  // Memakai tanggal UTC agar selisih hari tidak terganggu pergantian jam musim panas.
  final hariSesi = DateTime.utc(sesi.year, sesi.month, sesi.day);
  final hariIni = DateTime.utc(sekarang.year, sekarang.month, sekarang.day);
  final selisih = hariSesi.difference(hariIni).inDays;
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Besok';
  return '${_namaHari[sesi.weekday - 1]}, ${sesi.day} ${_namaBulan[sesi.month - 1]}';
}

/// Membaca jam "19.00" (atau "19:00") menjadi menit sejak tengah malam; null bila format salah.
int? menitDariJam(String jam) {
  final bagian = jam.trim().split(RegExp('[.:]'));
  if (bagian.length != 2) return null;
  final j = int.tryParse(bagian[0]);
  final m = int.tryParse(bagian[1]);
  if (j == null || m == null || j < 0 || j > 23 || m < 0 || m > 59) return null;
  return j * 60 + m;
}

// ---------------- Tahun akademik ----------------
// Semester ganjil berjalan Agustus–Januari, genap Februari–Juli.

/// Tahun awal tahun akademik pada [tanggal]: Agustus–Desember 2026 dan
/// Januari–Juli 2027 sama-sama termasuk tahun akademik 2026/2027 (→ 2026).
int tahunAkademikMulai(DateTime tanggal) =>
    tanggal.month >= 8 ? tanggal.year : tanggal.year - 1;

/// true untuk semester ganjil (Agustus–Januari).
bool semesterGanjil(DateTime tanggal) =>
    tanggal.month >= 8 || tanggal.month == 1;

/// Semester ke berapa mahasiswa angkatan [angkatan] pada [sekarang].
/// Contoh: angkatan 2026 pada Desember 2026 → 1; angkatan 2024 pada Maret 2027 → 6.
/// Mengembalikan 0 bila angkatan itu belum mulai kuliah.
int semesterSaatIni(int angkatan, DateTime sekarang) {
  final selisihTahun = tahunAkademikMulai(sekarang) - angkatan;
  if (selisihTahun < 0) return 0;
  return selisihTahun * 2 + (semesterGanjil(sekarang) ? 1 : 2);
}

/// Label tahun akademik berjalan, misalnya "2026/2027 Ganjil".
String labelTahunAkademik(DateTime sekarang) {
  final mulai = tahunAkademikMulai(sekarang);
  final semester = semesterGanjil(sekarang) ? 'Ganjil' : 'Genap';
  return '$mulai/${mulai + 1} $semester';
}

/// Jumlah jam untuk ditampilkan: 24.0 → "24", 25.5 → "25,5" (koma desimal Indonesia).
String formatJam(double jam) {
  if (jam == jam.roundToDouble()) return jam.toStringAsFixed(0);
  return jam.toStringAsFixed(1).replaceAll('.', ',');
}
