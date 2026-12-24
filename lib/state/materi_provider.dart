import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/materi.dart';

/// State global materi: daftar, filter (mata kuliah atau "KRS saya"), simpanan,
/// progres baca, dan status selesai dibaca.
class MateriProvider extends ChangeNotifier {
  String? _filter;
  bool _hanyaKrs = false;

  List<Materi> get semua => DummyData.semuaMateri;

  /// Mata kuliah yang punya materi, urut abjad tanpa peka huruf besar/kecil
  /// (isi chip filter Ruang Materi).
  List<String> get daftarMataKuliah =>
      {for (final m in semua) m.mataKuliah}.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  /// Mata kuliah yang sedang disaring; null = tidak menyaring per mata kuliah.
  String? get filterMataKuliah => _filter;

  /// true bila chip "KRS saya" aktif: hanya materi mata kuliah KRS pengguna.
  bool get hanyaKrs => _hanyaKrs;

  /// true bila tidak ada filter sama sekali (chip "Semua" aktif).
  bool get tanpaFilter => _filter == null && !_hanyaKrs;

  /// Materi sesuai filter. Filter mata kuliah dan "KRS saya" saling
  /// menggantikan (hanya satu yang aktif), jadi cukup diperiksa salah satunya.
  List<Materi> get terfilter {
    if (_hanyaKrs) {
      // KRS dibaca saat dibutuhkan, jadi selalu milik pengguna yang sedang masuk.
      final krs = DummyData.mataKuliahKrs;
      return [
        for (final m in semua)
          if (krs.contains(m.mataKuliah)) m,
      ];
    }
    final filter = _filter;
    if (filter == null) return semua;
    return [
      for (final m in semua)
        if (m.mataKuliah == filter) m,
    ];
  }

  /// Menyaring per mata kuliah (null = semua); mematikan "KRS saya".
  void aturFilter(String? mataKuliah) {
    if (mataKuliah == _filter && !_hanyaKrs) return;
    _filter = mataKuliah;
    _hanyaKrs = false;
    notifyListeners();
  }

  /// Menyalakan/mematikan chip "KRS saya"; menghapus filter mata kuliah.
  void aturHanyaKrs(bool aktif) {
    if (aktif == _hanyaKrs && _filter == null) return;
    _hanyaKrs = aktif;
    _filter = null;
    notifyListeners();
  }

  Materi? cari(String id) => DummyData.cariMateri(id);

  /// Semester mata kuliah materi menurut prodi pengguna (null bila tidak ada).
  int? semester(Materi materi) => DummyData.semesterMateri(materi);

  bool disimpan(String id) => DummyData.materiDisimpan(id);

  void toggleSimpan(String id) {
    DummyData.toggleSimpanMateri(id);
    notifyListeners();
  }

  /// Materi yang disimpan, yang terakhir disimpan paling atas.
  List<Materi> get tersimpan => DummyData.materiTersimpan;

  List<String> get idTersimpan => DummyData.idMateriDisimpan;

  void aturTersimpan(List<String> ids) {
    DummyData.aturMateriDisimpan(ids);
    notifyListeners();
  }

  /// Bagian terakhir yang dibuka (indeks mulai 0).
  int bagianTerakhir(String id) => DummyData.bagianTerakhirMateri(id);

  /// true bila materi pernah dibuka di Pembaca ("Lanjut baca" di Detail Materi).
  bool pernahDibuka(String id) => DummyData.materiPernahDibuka(id);

  /// 9-E20: bagian yang sudah dibaca (indeks mulai 0), sumber semua tampilan
  /// progres: cincin, centang daftar isi, bar kartu, dan sisa waktu baca.
  Set<int> bagianDibaca(String id) => DummyData.bagianDibacaMateri(id);

  /// Bagian yang belum dibaca, urut dari awal.
  List<int> bagianBelumDibaca(String id) {
    final jumlah = cari(id)?.jumlahBagian ?? 0;
    final dibaca = bagianDibaca(id);
    return [
      for (var i = 0; i < jumlah; i++)
        if (!dibaca.contains(i)) i,
    ];
  }

  /// 9-E20: bagian yang dibuka "Lanjut baca": yang terakhir dibuka bila belum
  /// dibaca, selain itu yang belum dibaca berikutnya, berputar ke awal. 0 bila
  /// belum pernah dibuka atau sudah tuntas.
  int bagianLanjut(String id) {
    final belum = bagianBelumDibaca(id);
    if (!pernahDibuka(id) || belum.isEmpty) return 0;
    final terakhir = bagianTerakhir(id);
    return belum.where((i) => i >= terakhir).firstOrNull ?? belum.first;
  }

  /// true bila semua bagiannya sudah dibaca.
  bool selesaiDibaca(String id) => DummyData.materiSelesaiDibaca(id);

  /// 9-E20: bagian ke-[bagian] sudah dibuka lalu ditinggalkan; diabaikan bila
  /// sudah tercatat.
  void tandaiDibaca(String id, int bagian) {
    if (DummyData.tandaiBagianDibaca(id, bagian)) notifyListeners();
  }

  /// Menandai semua bagian materi sudah dibaca; diabaikan bila sudah tuntas.
  void tandaiSelesai(String id) {
    if (DummyData.tandaiMateriSelesai(id)) {
      notifyListeners();
    }
  }

  // ---- 8-E1: getter hanya-baca untuk tampilan (ubin Beranda, sheet Materi
  // tuntas, bar progres kartu). Dihitung dari data yang sudah ada; tidak
  // mengubah state apa pun.

  /// Banyak materi yang sudah selesai dibaca (dari semua materi).
  int get jumlahSelesaiDibaca => semua.where((m) => selesaiDibaca(m.id)).length;

  /// Banyak materi yang pernah dibuka di Pembaca (dari semua materi). Materi
  /// selesai selalu ikut terhitung, sehingga jumlahSelesaiDibaca ≤ nilai ini.
  int get jumlahPernahDibuka =>
      semua.where((m) => pernahDibuka(m.id) || selesaiDibaca(m.id)).length;

  /// Progres baca 0–1: bagian yang sudah dibaca ÷ jumlah bagian; 0 bila materi
  /// tidak ditemukan.
  double rasioBaca(String id) {
    final jumlah = cari(id)?.jumlahBagian;
    return jumlah == null ? 0 : bagianDibaca(id).length / jumlah;
  }

  /// Bagian yang sedang dibuka. Belum dihitung dibaca sampai ditinggalkan
  /// ([tandaiDibaca]).
  void catatBagian(String id, int bagian) {
    // Pembukaan pertama di bagian 0 tetap dicatat agar tombol berganti
    // dari "Mulai baca" ke "Lanjut baca".
    if (pernahDibuka(id) && bagianTerakhir(id) == bagian) {
      // 9-E3: dibuka lagi di bagian yang sama tetap menjadikannya materi
      // terakhir dibuka (kartu "Lanjutkan bacaan" Beranda).
      if (DummyData.tandaiMateriDibuka(id)) notifyListeners();
      return;
    }
    DummyData.catatBagianMateri(id, bagian);
    notifyListeners();
  }

  /// 9-E3: materi yang pernah dibuka, belum selesai, dan paling terakhir
  /// dibuka; null bila tidak ada (kartu "Lanjutkan bacaan" Beranda, 9-C3).
  Materi? get materiTerakhirDibaca => DummyData.materiTerakhirDibaca;
}
