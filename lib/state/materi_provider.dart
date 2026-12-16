import 'package:flutter/foundation.dart';

import '../data/dummy/dummy_data.dart';
import '../data/models/materi.dart';

/// State global materi: daftar, filter mata kuliah, simpanan, dan progres baca.
class MateriProvider extends ChangeNotifier {
  String? _filter;

  List<Materi> get semua => DummyData.semuaMateri;

  /// Mata kuliah yang sedang disaring; null = semua.
  String? get filterMataKuliah => _filter;

  List<Materi> get terfilter => _filter == null
      ? semua
      : [
          for (final m in semua)
            if (m.mataKuliah == _filter) m,
        ];

  void aturFilter(String? mataKuliah) {
    if (mataKuliah == _filter) return;
    _filter = mataKuliah;
    notifyListeners();
  }

  Materi? cari(String id) => DummyData.cariMateri(id);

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

  void catatBagian(String id, int bagian) {
    if (bagianTerakhir(id) == bagian) return;
    DummyData.catatBagianMateri(id, bagian);
    notifyListeners();
  }
}
