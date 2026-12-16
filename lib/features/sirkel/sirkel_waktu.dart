// Fungsi bantu hari untuk filter Jelajah. Sejak Iterasi 6 satu sirkel = satu
// sesi pada tanggal tertentu, jadi tidak ada lagi pola hari berulang.

/// Mengubah kode hari chip Filter ("Kam") atau nama hari ("Kamis") menjadi
/// nomor hari ISO (Senin = 1 … Minggu = 7). Sementara dipakai filter Hari untuk
/// menyaring tanggal sesi menurut harinya (diganti filter tanggal di Prompt 6.3).
int? nomorHari(String hari) {
  const kode = ['sen', 'sel', 'rab', 'kam', 'jum', 'sab', 'min'];
  final awal = hari.trim().toLowerCase();
  if (awal.length < 3) return null;
  final i = kode.indexOf(awal.substring(0, 3));
  return i == -1 ? null : i + 1;
}
