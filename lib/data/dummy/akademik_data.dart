import '../models/data_akademik.dart';
import '../util/waktu_data.dart';
import 'kurikulum_data.dart';

/// Pemetaan NIM 9 digit → data akademik (SIAKAD simulasi).
///
/// Aturan NIM: digit 1–2 = angkatan (20xx), digit 3–4 = kode prodi
/// ([KurikulumData.prodiDariKode]), digit 5–9 = nomor urut. Semester berjalan
/// dihitung dari angkatan dan tanggal (Ganjil Sep–Feb, Genap Mar–Agu).
class AkademikData {
  AkademikData._();

  static const pesanNimFormat = 'NIM harus 9 digit angka';
  static const pesanAngkatanBelumMulai = 'Angkatan pada NIM belum dimulai';
  static const pesanNimTidakAktif = 'NIM sudah tidak aktif';

  /// Semester berjalan di atas batas ini dianggap tidak aktif lagi.
  static const semesterMaksimal = 14;

  static final _polaNim = RegExp(r'^\d{9}$');

  static int angkatanNim(String nim) => 2000 + int.parse(nim.substring(0, 2));

  static String prodiNim(String nim) =>
      KurikulumData.prodiDariKode(nim.substring(2, 4));

  /// Semester berjalan pemilik [nim] pada [sekarang] (minimal 1 untuk angkatan
  /// tahun ini yang belum memasuki September).
  static int semesterNim(String nim, DateTime sekarang) {
    final semester = semesterSaatIni(angkatanNim(nim), sekarang);
    return semester < 1 ? 1 : semester;
  }

  /// null bila [nim] bisa dipakai; selain itu pesan penolakannya.
  static String? alasanDitolak(String nim, {DateTime? sekarang}) {
    final bersih = nim.trim();
    if (!_polaNim.hasMatch(bersih)) return pesanNimFormat;
    final waktu = sekarang ?? DateTime.now();
    if (angkatanNim(bersih) > waktu.year) return pesanAngkatanBelumMulai;
    if (semesterNim(bersih, waktu) > semesterMaksimal) {
      return pesanNimTidakAktif;
    }
    return null;
  }

  /// Data akademik dari [nim]; null bila [alasanDitolak] tidak null.
  /// [nilaiTetap] menimpa nilai hasil hitung untuk mata kuliah tertentu.
  static DataAkademik? dari(
    String nim, {
    DateTime? sekarang,
    String nama = '',
    Map<String, String> nilaiTetap = const {},
  }) {
    final bersih = nim.trim();
    final waktu = sekarang ?? DateTime.now();
    if (alasanDitolak(bersih, sekarang: waktu) != null) return null;

    final prodi = prodiNim(bersih);
    final semester = semesterNim(bersih, waktu);
    // Semester 8 ke atas = tingkat akhir: KRS semester 8.
    final semesterKrs = semester > KurikulumData.semesterAkhir
        ? KurikulumData.semesterAkhir
        : semester;
    // Transkrip = semester yang sudah dilewati: 1 s.d. semester berjalan − 1,
    // paling banyak semester 1–8 (7-E1). Jadi semester 9 ke atas sudah bernilai
    // di mata kuliah semester 8 (seminar prodi, Skripsi) dan bisa menjadi mentornya.
    final semesterDitempuh = semester > KurikulumData.semesterAkhir
        ? KurikulumData.semesterAkhir
        : semester - 1;

    final transkrip = <String, String>{};
    var bobotTotal = 0.0;
    var sksTotal = 0;
    for (var s = 1; s <= semesterDitempuh; s++) {
      for (final mk in KurikulumData.mataKuliahSemester(prodi, s)) {
        final nilai =
            nilaiTetap[mk.nama] ?? nilaiDeterministik(bersih, mk.kode);
        transkrip[mk.nama] = nilai;
        bobotTotal += bobotNilai[nilai]! * mk.sks;
        sksTotal += mk.sks;
      }
    }
    final ipk = sksTotal == 0
        ? 0.0
        : (bobotTotal / sksTotal * 100).round() / 100;

    return DataAkademik(
      nim: bersih,
      nama: nama,
      prodi: prodi,
      angkatan: angkatanNim(bersih),
      semester: semester,
      krs: [
        for (final mk in KurikulumData.mataKuliahSemester(prodi, semesterKrs))
          mk.nama,
      ],
      transkrip: transkrip,
      ipk: ipk,
    );
  }

  /// Bobot nilai huruf untuk IPK.
  static const bobotNilai = {
    'A': 4.0,
    'A-': 3.7,
    'B+': 3.3,
    'B': 3.0,
    'B-': 2.7,
    'C+': 2.3,
    'C': 2.0,
    'D': 1.0,
    'E': 0.0,
  };

  /// Nilai huruf yang selalu sama untuk pasangan NIM + kode mata kuliah.
  /// Sebaran: A 25%, A- 20%, B+ 20%, B 17%, B- 8%, C+ 6%, C 4%.
  static String nilaiDeterministik(String nim, String kode) {
    // Hash sederhana (modulo bilangan prima) agar hasil sama di semua platform.
    var h = 7;
    for (final c in '$nim:$kode'.codeUnits) {
      h = (h * 31 + c) % 1000003;
    }
    final angka = h % 100;
    if (angka < 25) return 'A';
    if (angka < 45) return 'A-';
    if (angka < 65) return 'B+';
    if (angka < 82) return 'B';
    if (angka < 90) return 'B-';
    if (angka < 96) return 'C+';
    return 'C';
  }
}
