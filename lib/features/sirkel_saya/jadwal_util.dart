// Fungsi bantu jadwal sesi (Sirkel Saya dan Beranda). Format tanggal & jam
// diambil dari waktu_data.dart (6-C6), jadi tidak ada format buatan sendiri.

import 'dart:math' as math;

import '../../data/models/sesi.dart';
import '../../data/util/waktu_data.dart';
import '../sirkel/sirkel_strings.dart';
import 'sirkel_saya_strings.dart';

/// Sesi terdekat: sesi pertama yang belum lewat dari [sekarang]. Bila semua sudah
/// lewat, dipakai sesi paling awal.
Sesi? sesiTerdekat(List<Sesi> daftar, DateTime sekarang) {
  if (daftar.isEmpty) return null;
  final urut = [...daftar]..sort((a, b) => a.waktu.compareTo(b.waktu));
  for (final sesi in urut) {
    if (!sesi.waktu.isBefore(sekarang)) return sesi;
  }
  return urut.first;
}

/// Tanggal tanpa jam, dipakai untuk membandingkan hari.
DateTime awalHari(DateTime t) => DateTime(t.year, t.month, t.day);

// Perbandingan & selisih tanggal memakai tanggalSama dan jumlahHariMenuju
// dari waktu_data.dart (6-C6), tidak ditulis ulang di sini.

/// Senin pada minggu yang memuat [t]. `weekday` bernilai Senin = 1 … Minggu = 7,
/// jadi mundur (weekday - 1) hari. DateTime otomatis menyesuaikan pergantian bulan.
DateTime seninDari(DateTime t) =>
    DateTime(t.year, t.month, t.day - (t.weekday - 1));

/// Tujuh tanggal Senin–Minggu pada minggu yang memuat [t].
List<DateTime> mingguDari(DateTime t) {
  final senin = seninDari(t);
  return List.generate(
    7,
    (i) => DateTime(senin.year, senin.month, senin.day + i),
  );
}

/// Banyak minggu (dimulai Senin) yang tersentuh rentang [sekarang] sampai
/// [sekarang] + [rentangHari]. Contoh: rentang 14 hari dari hari Rabu menyentuh 3 minggu.
int jumlahMinggu(DateTime sekarang, int rentangHari) {
  final akhir = DateTime(
    sekarang.year,
    sekarang.month,
    sekarang.day + rentangHari,
  );
  return jumlahHariMenuju(seninDari(akhir), seninDari(sekarang)) ~/ 7 + 1;
}

/// Pengguna boleh masuk mulai 15 menit sebelum sesi dimulai.
const batasMasukAwal = Duration(minutes: 15);

/// 9-C2: kapan sesi yang sudah lewat berlangsung, untuk ajakan penilaian
/// (Sirkel saya & Beranda): "hari ini", "kemarin", atau `<hari> lalu`.
String kapanSesiLalu(DateTime waktu, DateTime sekarang) {
  final kemarin = sekarang.subtract(const Duration(days: 1));
  if (tanggalSama(waktu, sekarang)) return SirkelSayaStrings.hariIni;
  if (tanggalSama(waktu, kemarin)) return SirkelSayaStrings.kemarin;
  return SirkelSayaStrings.hariLalu(namaHari(waktu));
}

// 9-C12: mentor bisa membuat sesi 60, 90, atau 120 menit, jadi pemanggil
// mengirim durasi sesinya sendiri ([Sesi.durasi]) ke tiga fungsi di bawah ini.

/// true bila sesi yang mulai pada [waktu] selama [durasi] sedang berjalan pada
/// [sekarang].
bool sesiBerlangsung(
  DateTime waktu,
  DateTime sekarang, {
  Duration durasi = Sesi.durasiBawaan,
}) => !sekarang.isBefore(waktu) && sekarang.isBefore(waktu.add(durasi));

/// true bila [sekarang] berada di rentang 15 menit sebelum mulai sampai sesi
/// selesai ([waktu] + [durasi]).
bool bisaMasukSesi(
  DateTime waktu,
  DateTime sekarang, {
  Duration durasi = Sesi.durasiBawaan,
}) =>
    !sekarang.isBefore(waktu.subtract(batasMasukAwal)) &&
    sekarang.isBefore(waktu.add(durasi));

/// Keterangan kapan sesi dimulai, dihitung dari selisih [waktu] dan [sekarang]:
/// sudah mulai tapi belum selesai → "Sedang berlangsung"; sudah lewat [durasi]
/// → "Sudah selesai" (9-C12);
/// < 60 menit → "Mulai dalam N menit"; < 24 jam → "Mulai dalam N jam";
/// besok → "Besok, 19.00"; ≥ 2 hari → "Mulai N hari lagi".
String teksMulai(
  DateTime waktu,
  DateTime sekarang, {
  Duration durasi = Sesi.durasiBawaan,
}) {
  // Diperiksa paling awal: selisih sesi yang sudah mulai bernilai negatif.
  if (sesiBerlangsung(waktu, sekarang, durasi: durasi)) {
    // Satu sumber teks dengan LabelStatus (6-C6/6-J5).
    return SirkelStrings.sedangBerlangsung;
  }
  if (!sekarang.isBefore(waktu)) return SirkelStrings.sudahSelesai;

  final selisih = waktu.difference(sekarang);
  if (selisih.inMinutes < 60) {
    // Minimal 1 agar tidak tertulis "Mulai dalam 0 menit".
    return SirkelSayaStrings.mulaiMenit(math.max(1, selisih.inMinutes));
  }
  if (selisih.inHours < 24) return SirkelSayaStrings.mulaiJam(selisih.inHours);

  // Selebihnya dihitung per tanggal kalender, bukan per 24 jam.
  final hari = jumlahHariMenuju(waktu, sekarang);
  if (hari <= 1) return SirkelSayaStrings.besokJam(formatJamMenit(waktu));
  return SirkelSayaStrings.mulaiHari(hari);
}

// ---------------- Tanggal terpilih di strip (selalu ada satu) ----------------

/// true bila ada sesi di [daftar] pada tanggal [tgl].
bool adaSesiPada(List<Sesi> daftar, DateTime tgl) =>
    daftar.any((s) => tanggalSama(s.waktu, tgl));

/// Tanggal terpilih saat jadwal dibuka: hari ini bila ada sesi hari ini; bila
/// tidak, tanggal pertama di [minggu] yang punya sesi; bila minggu itu kosong,
/// tetap hari ini (atau Senin bila hari ini tidak ada di [minggu]).
DateTime tanggalAwalTerpilih(
  List<DateTime> minggu,
  List<Sesi> daftar,
  DateTime sekarang,
) {
  final hariIni = awalHari(sekarang);
  final hariIniDiMinggu = minggu.any((h) => tanggalSama(h, hariIni));
  if (hariIniDiMinggu && adaSesiPada(daftar, hariIni)) return hariIni;
  for (final h in minggu) {
    if (adaSesiPada(daftar, h)) return h;
  }
  return hariIniDiMinggu ? hariIni : minggu.first;
}

/// Tanggal terpilih setelah pindah minggu: hari yang sama ([hariPekan], Senin = 1)
/// bila ada sesi; bila tidak, tanggal pertama bersesi; bila minggu itu kosong,
/// tetap hari yang sama.
DateTime tanggalSetelahPindahMinggu(
  List<DateTime> minggu,
  List<Sesi> daftar,
  int hariPekan,
) {
  final sama = minggu[hariPekan - 1];
  if (adaSesiPada(daftar, sama)) return sama;
  for (final h in minggu) {
    if (adaSesiPada(daftar, h)) return h;
  }
  return sama;
}

/// Sesi pertama pada tanggal sesudah [tgl] (jam diabaikan); null bila tidak ada.
Sesi? sesiBerikutnyaSetelah(List<Sesi> daftar, DateTime tgl) {
  final urut = [...daftar]..sort((a, b) => a.waktu.compareTo(b.waktu));
  for (final s in urut) {
    if (jumlahHariMenuju(s.waktu, tgl) > 0) return s;
  }
  return null;
}
