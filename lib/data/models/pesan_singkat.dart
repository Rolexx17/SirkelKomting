import '../util/waktu_data.dart';

/// 9-E13: dua baris pendek sebuah notifikasi untuk pesan maskot, yang harus
/// langsung dimengerti dalam sekali lirik. Teks panjangnya tetap di layar
/// Notifikasi (`Notifikasi.teks`).
///
/// Setiap jenis kabar punya pembuatnya sendiri di sini, sehingga kalimatnya
/// seragam: [inti] = apa yang terjadi, [tentang] = pada apa.
///
/// Dasar: yang dibaca dalam ±4 detik hanya beberapa kata pertama, jadi inti
/// kabarnya ditulis lebih dulu dan tidak pernah terpotong.
class PesanSingkat {
  const PesanSingkat({required this.inti, this.tentang = ''})
    : assert(inti.length <= maksInti, 'inti paling panjang 26 huruf');

  /// Baris 1, tebal; selalu tampil utuh.
  final String inti;

  /// Baris 2, boleh berakhir elipsis; kosong = satu baris saja.
  final String tentang;

  static const maksInti = 26;

  // ---- Mentor ----
  PesanSingkat.mentorDisetujui(int jumlahMataKuliah)
    : this(
        inti: 'Kamu resmi jadi mentor',
        tentang: 'Untuk $jumlahMataKuliah mata kuliah',
      );
  PesanSingkat.pengajuanDikirim(int jumlahMataKuliah)
    : this(
        inti: 'Pengajuanmu ditinjau',
        tentang: 'Untuk $jumlahMataKuliah mata kuliah',
      );
  PesanSingkat.tambahanDikirim(int jumlahMataKuliah)
    : this(
        inti: 'Mata kuliahmu ditinjau',
        tentang: '$jumlahMataKuliah mata kuliah tambahan',
      );
  const PesanSingkat.tambahanDisetujui(String mataKuliah)
    : this(inti: 'Mata kuliah disetujui', tentang: mataKuliah);
  const PesanSingkat.berhentiMemandu(String mataKuliah)
    : this(inti: 'Kamu berhenti memandu', tentang: mataKuliah);

  // ---- Sesi ----
  PesanSingkat.sesiSebentarLagi(int menit, String judul)
    : this(inti: 'Sesi mulai $menit menit lagi', tentang: judul);

  /// "Sesimu besok 19.00".
  PesanSingkat.sesiMendatang(DateTime waktu, DateTime sekarang, String judul)
    : this(
        inti: 'Sesimu ${labelKapanSingkat(waktu, sekarang)}',
        tentang: judul,
      );

  /// "Basis Data · besok 16.00".
  PesanSingkat.jadwalBerubah(
    String mataKuliah,
    DateTime waktu,
    DateTime sekarang,
  ) : this(
        inti: 'Jadwal sesimu berubah',
        tentang: '$mataKuliah · ${labelKapanSingkat(waktu, sekarang)}',
      );

  // ---- Sirkel ----
  const PesanSingkat.gabung(String judul)
    : this(inti: 'Kamu resmi gabung', tentang: judul);
  const PesanSingkat.diterima(String judul)
    : this(inti: 'Kamu diterima di sirkel', tentang: judul);
  const PesanSingkat.terbit(String judul)
    : this(inti: 'Sirkelmu sudah terbit', tentang: judul);
  const PesanSingkat.dibatalkan(String judul)
    : this(inti: 'Sirkelmu dibatalkan', tentang: judul);
  const PesanSingkat.laporanDiterima(String judul)
    : this(inti: 'Laporanmu sudah diterima', tentang: judul);

  // ---- Lainnya ----
  const PesanSingkat.lencana(String nama)
    : this(inti: 'Lencana baru didapat', tentang: nama);
  const PesanSingkat.materiBaru(String judul)
    : this(inti: 'Ada materi baru', tentang: judul);
}
