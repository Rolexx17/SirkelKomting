// Fungsi bantu tanggal untuk data: label tanggal sesi dan tahun akademik.
// Sengaja ditulis di folder data/ supaya model tidak bergantung pada file fitur.

const _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];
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

const _namaBulanPanjang = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Nama hari lengkap dari tanggal, misalnya "Kamis".
String namaHari(DateTime tanggal) => _namaHari[tanggal.weekday - 1];

/// Tiga huruf pertama nama hari, misalnya "Kam" (Jumat → "Jum").
String namaHariSingkat(DateTime tanggal) => namaHari(tanggal).substring(0, 3);

/// Nama bulan singkat, misalnya "Des" (blok tanggal SesiCard, 8-C3).
String namaBulanSingkat(DateTime tanggal) => _namaBulan[tanggal.month - 1];

/// Tanggal dan bulan singkat, misalnya "24 Des" (rentang minggu Sirkel Saya).
String formatTanggalBulan(DateTime tanggal) =>
    '${tanggal.day} ${_namaBulan[tanggal.month - 1]}';

/// Tanggal singkat, misalnya "Kamis, 24 Des".
String formatTanggal(DateTime tanggal) =>
    '${namaHari(tanggal)}, ${formatTanggalBulan(tanggal)}';

/// Jam "HH.mm" dari angka jam dan menit, misalnya (7, 0) → "07.00". Dipakai
/// juga untuk nilai TimeOfDay dan label RangeSlider jam, agar semua jam di
/// aplikasi berformat sama.
String formatJamMenitDari(int jam, int menit) =>
    '${jam.toString().padLeft(2, '0')}.${menit.toString().padLeft(2, '0')}';

/// Jam "HH.mm", misalnya "19.00".
String formatJamMenit(DateTime waktu) =>
    formatJamMenitDari(waktu.hour, waktu.minute);

/// Tanggal ringkas untuk kartu, misalnya "Kam, 24 Des".
String formatTanggalSingkat(DateTime tanggal) =>
    '${namaHariSingkat(tanggal)}, ${formatTanggalBulan(tanggal)}';

/// Tanggal lengkap untuk Detail Sirkel, misalnya "Kamis, 24 Desember 2026".
String formatTanggalPanjang(DateTime tanggal) =>
    '${namaHari(tanggal)}, ${tanggal.day} '
    '${_namaBulanPanjang[tanggal.month - 1]} ${tanggal.year}';

/// Rentang jam sesi, misalnya "19.00–20.30".
String formatRentangJam(DateTime mulai, DateTime selesai) =>
    '${formatJamMenit(mulai)}–${formatJamMenit(selesai)}';

/// Tanggal ringkas dan jam mulai, misalnya "Kam, 24 Des · 19.00" (SirkelCard).
String formatTanggalJamSingkat(DateTime waktu) =>
    '${formatTanggalSingkat(waktu)} · ${formatJamMenit(waktu)}';

/// Selisih hari kalender dari [sekarang] ke [tanggal] (jam diabaikan):
/// 0 = hari ini, 1 = besok, negatif = sudah lewat.
int jumlahHariMenuju(DateTime tanggal, DateTime sekarang) {
  // Memakai tanggal UTC agar selisih hari tidak terganggu pergantian jam musim panas.
  final a = DateTime.utc(tanggal.year, tanggal.month, tanggal.day);
  final b = DateTime.utc(sekarang.year, sekarang.month, sekarang.day);
  return a.difference(b).inDays;
}

/// true bila [a] dan [b] jatuh pada tanggal kalender yang sama.
bool tanggalSama(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Label tanggal sesi relatif terhadap [sekarang]: "Hari ini", "Besok", atau
/// "Rabu, 4 Nov". Hanya tanggal yang dibandingkan, jam diabaikan.
String labelHariSesi(DateTime sesi, DateTime sekarang) {
  final selisih = jumlahHariMenuju(sesi, sekarang);
  if (selisih == 0) return 'Hari ini';
  if (selisih == 1) return 'Besok';
  return formatTanggal(sesi);
}

/// 9-E13: hari & jam sependek mungkin untuk pesan maskot: "hari ini 19.00",
/// "besok 19.00", "Kamis 19.00" (dalam enam hari), selebihnya
/// "Kam, 24 Des 19.00".
String labelKapanSingkat(DateTime waktu, DateTime sekarang) {
  final selisih = jumlahHariMenuju(waktu, sekarang);
  final hari = switch (selisih) {
    0 => 'hari ini',
    1 => 'besok',
    > 1 && < 7 => namaHari(waktu),
    _ => formatTanggalSingkat(waktu),
  };
  return '$hari ${formatJamMenit(waktu)}';
}

// ---------------- Tahun akademik ----------------
// Semester ganjil berjalan September–Februari, genap Maret–Agustus.

/// Tahun awal tahun akademik pada [tanggal]: September–Desember 2026 dan
/// Januari–Agustus 2027 sama-sama termasuk tahun akademik 2026/2027 (→ 2026).
int tahunAkademikMulai(DateTime tanggal) =>
    tanggal.month >= 9 ? tanggal.year : tanggal.year - 1;

/// true untuk semester ganjil (September–Februari).
bool semesterGanjil(DateTime tanggal) =>
    tanggal.month >= 9 || tanggal.month <= 2;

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
