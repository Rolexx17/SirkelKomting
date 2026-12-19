/// Mode sesi yang bisa dilayani calon mentor.
enum ModeMengajar { online, offline, keduanya }

/// Data pengajuan mentor (simulasi tanpa backend): diisi di tahap 1 "Data
/// pengajuan mentor", lalu [mataKuliah] diisi di tahap 2 "Pilih mata kuliah".
class PengajuanMentor {
  const PengajuanMentor({
    required this.hari,
    required this.menitMulai,
    required this.menitSelesai,
    required this.mode,
    required this.alasan,
    required this.namaTranskrip,
    this.mataKuliah = const [],
  });

  /// Hari ketersediaan membimbing ([DateTime.monday] … [DateTime.saturday]).
  final Set<int> hari;

  /// Rentang jam membimbing dalam menit sejak 00.00, misalnya 13.00 = 780.
  final int menitMulai;
  final int menitSelesai;
  final ModeMengajar mode;
  final String alasan;

  /// Nama file transkrip yang diunggah (simulasi), misalnya transkrip_231100001.pdf.
  final String namaTranskrip;

  /// Mata kuliah yang diajukan; kosong selama tahap 2 belum dikirim.
  final List<String> mataKuliah;

  PengajuanMentor copyWith({List<String>? mataKuliah}) => PengajuanMentor(
    hari: hari,
    menitMulai: menitMulai,
    menitSelesai: menitSelesai,
    mode: mode,
    alasan: alasan,
    namaTranskrip: namaTranskrip,
    mataKuliah: mataKuliah ?? this.mataKuliah,
  );
}
