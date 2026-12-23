import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'gambar_matang.dart';
import 'kaca_isi.dart';

/// Yang dipantau [LatarMatang] setelah setiap frame (alas kaca).
abstract interface class PemantauLetak {
  /// Menggambar ulang bila letaknya terhadap latar sudah berubah.
  void periksaLetak();
}

/// 9-J17: latar matang sebuah halaman, dibagikan ke semua kartu & tombol di
/// atasnya lewat [LingkupLatar]: gambarnya, letaknya, dan geserannya. Milik
/// LatarHalaman.
///
/// Memberi tahu pendengarnya (alas kaca) saat gambarnya berganti, memudar, atau
/// bergeser; tidak pernah membangun ulang widget.
class LatarMatang extends ChangeNotifier {
  LatarMatang({
    required TickerProvider vsync,
    required this.kotak,
    required this.ruangBawah,
    required this._geserAsli,
  }) : _hadir = AnimationController(vsync: vsync) {
    _hadir
      ..addListener(notifyListeners)
      ..addStatusListener(_saatStatus);
    _geserAsli.addListener(notifyListeners);
    KacaIsi.siap.addListener(_mulai);
  }

  /// Kotak halaman yang latarnya digambar; null bila belum terpasang.
  final RenderBox? Function() kotak;

  /// Latarnya lebih tinggi sekian dari halamannya (cadangan saat bergeser).
  final double ruangBawah;

  final ValueListenable<double> _geserAsli;
  final AnimationController _hadir;

  /// true = latarnya diam (gerak dikurangi).
  bool diam = false;

  /// Seberapa jauh latar bergeser ke atas saat ini.
  double get geser => diam ? 0 : _geserAsli.value;

  /// Gambar yang sedang hadir, dan gambar sebelumnya di bawahnya selama
  /// memudar.
  PasanganMatang? _atas;
  PasanganMatang? _bawah;

  /// Gambar yang harus dibelokkan alas kaca, dari bawah ke atas, dengan
  /// kehadirannya (0–1). Kosong = alas memakai cadangannya.
  List<(PasanganMatang, double)> get lapisan => [
    if (KacaIsi.siap.value) ...[
      if (_bawah case final bawah?) (bawah, 1),
      if (_atas case final atas? when _hadir.value > 0) (atas, _hadir.value),
    ],
  ];

  /// Memakai [baru] (pegangan yang kini milik objek ini). Muncul selama [lama]
  /// di atas gambar sebelumnya, atau di atas cadangannya bila belum ada.
  void pasang(PasanganMatang baru, {required Duration lama}) {
    final lalu = _atas;
    if (lalu != null && _hadir.value == 1) {
      _bawah?.dispose();
      _bawah = lalu;
    } else {
      lalu?.dispose();
    }
    _atas = baru;
    _hadir.duration = lama;
    _mulai();
  }

  /// Kembali ke cadangannya saat itu juga: gambarnya tidak berlaku lagi (tema
  /// berganti, atau gagal dimatangkan).
  void lepas() {
    _atas?.dispose();
    _bawah?.dispose();
    _atas = null;
    _bawah = null;
    _hadir.value = 0;
    notifyListeners();
  }

  void _mulai() {
    if (_atas == null || !KacaIsi.siap.value) {
      _hadir.value = 0;
      return;
    }
    if (_hadir.duration == Duration.zero) {
      _hadir.value = 1;
    } else {
      _hadir.forward(from: 0);
    }
  }

  void _saatStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    // Sudah tertutup penuh oleh gambar yang baru.
    _bawah?.dispose();
    _bawah = null;
  }

  // ---- Pemantauan letak ----

  final _pemantau = <PemantauLetak>{};
  bool _terjadwal = false;
  bool _dibuang = false;

  void daftar(PemantauLetak alas) => _pemantau.add(alas);
  void cabut(PemantauLetak alas) => _pemantau.remove(alas);

  /// Memeriksa letak semua alas setelah setiap frame yang memang digambar
  /// (tanpa meminta frame baru). Guliran & geseran latar sudah didengarkan
  /// langsung; ini untuk gerak lain yang menggeser alas tanpa menggambarnya
  /// ulang, misalnya kartu di atasnya yang meninggi.
  void pantau() {
    if (_terjadwal) return;
    _terjadwal = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _terjadwal = false;
      if (_dibuang || _pemantau.isEmpty) return;
      for (final alas in _pemantau) {
        alas.periksaLetak();
      }
      pantau();
    });
  }

  @override
  void dispose() {
    _dibuang = true;
    KacaIsi.siap.removeListener(_mulai);
    _geserAsli.removeListener(notifyListeners);
    _hadir.dispose();
    _atas?.dispose();
    _bawah?.dispose();
    super.dispose();
  }
}

/// 9-J17: [latar] untuk alas kaca di bawahnya. null = tidak ada yang boleh
/// dibelokkan di sini, jadi kartu & tombolnya memakai BahanIsi biasa: di dalam
/// kartu lain (tidak ada lensa di dalam lensa), di atas KacaBuram, dan di atas
/// gambar lain.
///
/// Sheet dan dialog berada di route sendiri, di luar lingkup ini, sehingga
/// dengan sendirinya memakai BahanIsi.
class LingkupLatar extends InheritedWidget {
  const LingkupLatar({super.key, required this.latar, required super.child});

  final LatarMatang? latar;

  /// [anak] tanpa latar yang bisa dibelokkan.
  static Widget tanpa(Widget anak) =>
      KacaIsi.diizinkan ? LingkupLatar(latar: null, child: anak) : anak;

  static LatarMatang? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LingkupLatar>()?.latar;

  @override
  bool updateShouldNotify(LingkupLatar lama) => lama.latar != latar;
}
