import 'app_user.dart';
import 'sesi.dart';

/// Cara sesi sirkel berlangsung. Ditaruh di file ini karena selalu dipakai bersama [Sirkel].
enum ModeBelajar { online, offline }

/// Hasil percobaan bergabung ke sirkel. 9-E3: [dibatalkan] bila mentor sudah
/// membatalkan sirkel itu.
enum HasilGabung {
  berhasil,
  tidakDitemukan,
  sudahGabung,
  sudahLewat,
  penuh,
  bentrok,
  dibatalkan,
}

/// 9-E1: hasil keluar dari sirkel. Ditolak bila belum bergabung, pengguna
/// mentornya, atau sesi sudah dimulai (sedang berlangsung/selesai).
/// 9-E3: [dibatalkan] bila sirkel sudah dibatalkan mentor (tidak ada lagi
/// yang perlu ditinggalkan).
enum HasilKeluar { berhasil, bukanAnggota, mentor, sudahDimulai, dibatalkan }

/// 9-E3: alasan perubahan sirkel oleh mentor ditolak (lihat [HasilUbah]).
enum StatusUbah {
  berhasil,
  tidakDitemukan,
  bukanMentor,
  dibatalkan,
  sudahDimulai,

  /// Jadwal baru sudah lewat (sesi harus dimulai setelah sekarang).
  waktuLewat,
  kuotaKurang,
  bentrok,
}

/// 9-E3: hasil mengubah sirkel. Hanya [StatusUbah.bentrok] yang membawa sesi
/// bertabrakan; hasil ditolak tidak mengubah data.
class HasilUbah {
  const HasilUbah(this.status) : bentrok = null;

  const HasilUbah.bentrok(Sirkel this.bentrok) : status = StatusUbah.bentrok;

  final StatusUbah status;

  /// Sesi mentor yang bertabrakan dengan jadwal baru.
  final Sirkel? bentrok;

  bool get berhasil => status == StatusUbah.berhasil;
}

/// 9-E3: hasil membatalkan sirkel oleh mentornya.
enum HasilBatal {
  berhasil,
  tidakDitemukan,
  bukanMentor,
  sudahDimulai,
  sudahDibatalkan,
}

/// 9-E1: alasan penerbitan sirkel baru ditolak (lihat [HasilTerbit]).
enum StatusTerbit { berhasil, bentrok, tidakBerhak }

/// 9-E1: hasil menerbitkan sirkel baru. Hanya hasil berhasil yang membawa
/// [id]; hasil bentrok membawa sesi yang bertabrakan, sehingga penolakan tidak
/// pernah dianggap berhasil.
class HasilTerbit {
  const HasilTerbit.berhasil(String this.id)
    : status = StatusTerbit.berhasil,
      bentrok = null;

  const HasilTerbit.bentrok(Sirkel this.bentrok)
    : status = StatusTerbit.bentrok,
      id = null;

  /// Pengguna belum terverifikasi sebagai mentor mata kuliah itu.
  const HasilTerbit.tidakBerhak()
    : status = StatusTerbit.tidakBerhak,
      id = null,
      bentrok = null;

  final StatusTerbit status;

  /// Id sirkel baru; null bila ditolak.
  final String? id;

  /// Sesi milik pengguna yang bertabrakan; hanya pada [StatusTerbit.bentrok].
  final Sirkel? bentrok;

  bool get berhasil => status == StatusTerbit.berhasil;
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
    this.dibatalkan = false,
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

  /// 9-E3: true setelah mentor membatalkan sirkel. Sirkel DITANDAI, tidak
  /// dihapus, agar anggota yang dikabari tetap bisa membukanya dari
  /// notifikasi, Simpanan, dan Riwayat (tanpa "Sirkel tidak ditemukan").
  final bool dibatalkan;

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
    bool? dibatalkan,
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
      dibatalkan: dibatalkan ?? this.dibatalkan,
    );
  }
}
