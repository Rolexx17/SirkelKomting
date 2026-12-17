import 'app_user.dart';
import 'sesi.dart';

/// Cara sesi sirkel berlangsung. Ditaruh di file ini karena selalu dipakai bersama [Sirkel].
enum ModeBelajar { online, offline }

/// Hasil percobaan bergabung ke sirkel.
enum HasilGabung {
  berhasil,
  tidakDitemukan,
  sudahGabung,
  sudahLewat,
  penuh,
  bentrok,
}

/// Satu kelompok belajar (sirkel) untuk satu mata kuliah yang dipandu mentor
/// sebaya. Sejak Iterasi 6, satu sirkel = SATU sesi pada [waktuMulai] selama
/// [durasi] (tidak ada lagi jadwal mingguan berulang).
class Sirkel {
  const Sirkel({
    required this.id,
    required this.mataKuliah,
    required this.judul,
    required this.deskripsi,
    required this.cover,
    required this.waktuMulai,
    this.durasi = Sesi.durasiBawaan,
    required this.lokasi,
    required this.level,
    required this.mentor,
    required this.anggota,
    required this.mode,
    required this.kuota,
  });

  final String id;
  final String mataKuliah;
  final String judul;
  final String deskripsi;

  /// Path sampul dari `AppAssets`.
  final String cover;

  /// Tanggal & jam sesi dimulai.
  final DateTime waktuMulai;
  final Duration durasi;
  final String lokasi;
  final String level;
  final AppUser mentor;

  /// Hanya PESERTA. Mentor disimpan terpisah di [mentor] dan tidak dihitung kuota.
  final List<AppUser> anggota;
  final ModeBelajar mode;

  /// Jumlah kursi peserta (mentor tidak termasuk).
  final int kuota;

  DateTime get waktuSelesai => waktuMulai.add(durasi);

  /// Sesi sudah selesai pada [sekarang] (waktu selesai tidak lagi di depan).
  bool sudahSelesai(DateTime sekarang) => !waktuSelesai.isAfter(sekarang);

  /// Sesi sedang berjalan: sudah mulai dan belum selesai.
  bool sedangBerlangsung(DateTime sekarang) =>
      !sekarang.isBefore(waktuMulai) && sekarang.isBefore(waktuSelesai);

  /// Sesi tunggal sirkel ini (dipakai jadwal Sirkel Saya dan penilaian).
  Sesi get sesi => Sesi(sirkelId: id, waktu: waktuMulai, durasi: durasi);

  /// Kursi kosong = kuota dikurangi jumlah peserta. Dihitung, bukan disimpan,
  /// sehingga selalu benar setelah anggota bertambah.
  int get sisaKursi => kuota - anggota.length;

  /// Sirkel penuh bila tidak ada kursi tersisa (<= 0 untuk berjaga-jaga).
  bool get penuh => sisaKursi <= 0;

  /// Membuat salinan dengan sebagian field diganti. Karena semua field `final`,
  /// menambah anggota dilakukan dengan membuat objek baru, bukan mengubah objek lama.
  Sirkel copyWith({
    String? id,
    String? mataKuliah,
    String? judul,
    String? deskripsi,
    String? cover,
    DateTime? waktuMulai,
    Duration? durasi,
    String? lokasi,
    String? level,
    AppUser? mentor,
    List<AppUser>? anggota,
    ModeBelajar? mode,
    int? kuota,
  }) {
    return Sirkel(
      id: id ?? this.id,
      mataKuliah: mataKuliah ?? this.mataKuliah,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      cover: cover ?? this.cover,
      waktuMulai: waktuMulai ?? this.waktuMulai,
      durasi: durasi ?? this.durasi,
      lokasi: lokasi ?? this.lokasi,
      level: level ?? this.level,
      mentor: mentor ?? this.mentor,
      anggota: anggota ?? this.anggota,
      mode: mode ?? this.mode,
      kuota: kuota ?? this.kuota,
    );
  }
}
