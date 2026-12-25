import 'dart:ui';

// Data denah Gedung Utama untuk layar Denah lokasi (6-J4). Koordinat memakai
// satuan denah: bangunan menempati x 0–76, y 0–60. Di Lt. 1 ada juga Taman
// Kampus di kanannya (area luar), dan penanda "Kamu di sini" di bawah pintu
// masuk. Painter mengalikan satuan ini dengan skala yang memuat isi lantainya
// (LantaiDenah.batas), jadi denah selalu proporsional di semua ukuran layar.

/// Jenis ruang menentukan warna isi dan label di denah.
enum JenisRuang { ruang, toilet, lift, tangga, luar, terbuka }

/// Satu ruang/area di denah satu lantai.
class RuangDenah {
  const RuangDenah(
    this.nama,
    this.kotak, {
    this.jenis = JenisRuang.ruang,
    this.pintu,
    this.label,
  });

  /// Nama lengkap ruang, misalnya "Perpustakaan".
  final String nama;

  /// Batas ruang dalam satuan denah.
  final Rect kotak;
  final JenisRuang jenis;

  /// Titik pintu di dinding ruang (satuan denah); null = tanpa pintu (area terbuka).
  final Offset? pintu;

  /// Label pendek di denah bila berbeda dari [nama] (misalnya "WC").
  final String? label;

  String get teks => label ?? nama;
}

/// Denah satu lantai.
class LantaiDenah {
  const LantaiDenah(this.nomor, this.ruang);

  final int nomor;
  final List<RuangDenah> ruang;

  RuangDenah? cari(String nama) =>
      ruang.where((r) => r.nama == nama).firstOrNull;

  /// true = lantai pintu masuk, tempat penanda "Kamu di sini".
  bool get berpintuMasuk => nomor == DenahData.lantaiMasuk;

  /// 9-J26: kotak terkecil yang memuat semua isi lantai ini (satuan denah):
  /// bangunan, setiap ruang, dan penandanya. Denah digambar menurut kotak ini,
  /// jadi setiap lantai sebesar mungkin dan tepat di tengah ruangnya.
  Rect get batas {
    var kotak = DenahData.bangunan;
    for (final r in ruang) {
      kotak = kotak.expandToInclude(r.kotak);
    }
    return berpintuMasuk
        ? kotak.expandToInclude(DenahData.kotakPenanda)
        : kotak;
  }
}

/// Ruang tujuan sesi offline: dipetakan dari teks lokasi sirkel.
class TujuanDenah {
  const TujuanDenah({
    required this.lokasi,
    required this.ruang,
    required this.lantai,
    required this.petunjuk,
    this.luar = false,
  });

  /// Teks lokasi di data sirkel, misalnya "Perpustakaan Lt. 2".
  final String lokasi;

  /// Nama ruang di denah, misalnya "Perpustakaan".
  final String ruang;
  final int lantai;

  /// Petunjuk singkat dari pintu masuk.
  final String petunjuk;

  /// true untuk area luar gedung (Taman Kampus).
  final bool luar;
}

/// Denah Gedung Utama dan rute dari pintu masuk ke ruang tujuan.
class DenahData {
  DenahData._();

  /// Batas bangunan (di luar ini halaman/area luar).
  static const bangunan = Rect.fromLTRB(0, 0, 76, 60);

  /// Garis tengah koridor utama (y) yang dilalui semua rute.
  static const koridorY = 30.0;

  /// Pintu masuk utama di dinding bawah lobi; titik "Kamu di sini".
  static const pintuMasuk = Offset(38, 60);
  static const lantaiMasuk = 1;

  /// Pita di bawah dinding untuk titik & tulisan "Kamu di sini".
  static const kotakPenanda = Rect.fromLTRB(34, 60, 72, 66);

  /// Pintu samping di ujung kanan koridor Lt. 1 (menuju Taman Kampus).
  static const pintuSamping = Offset(76, koridorY);

  /// Pintu tangga yang menghadap koridor (sama di setiap lantai).
  static const pintuTangga = Offset(27, 34);

  // Ruang yang sama di setiap lantai: toilet, lift, dan tangga di kiri lobi.
  static const _toilet = RuangDenah(
    'Toilet',
    Rect.fromLTRB(4, 34, 14, 56),
    jenis: JenisRuang.toilet,
    label: 'WC',
  );
  static const _lift = RuangDenah(
    'Lift',
    Rect.fromLTRB(14, 34, 22, 56),
    jenis: JenisRuang.lift,
  );
  static const _tangga = RuangDenah(
    'Tangga',
    Rect.fromLTRB(22, 34, 32, 56),
    jenis: JenisRuang.tangga,
    pintu: pintuTangga,
  );

  static const lantai = [
    LantaiDenah(1, [
      RuangDenah(
        'Ruang Diskusi A',
        Rect.fromLTRB(4, 4, 24, 26),
        pintu: Offset(14, 26),
      ),
      RuangDenah(
        'Ruang Diskusi B',
        Rect.fromLTRB(24, 4, 44, 26),
        pintu: Offset(34, 26),
      ),
      RuangDenah(
        'Ruang Kelas 101',
        Rect.fromLTRB(44, 4, 72, 26),
        pintu: Offset(58, 26),
      ),
      _toilet,
      _lift,
      _tangga,
      RuangDenah(
        'Lobi',
        Rect.fromLTRB(32, 34, 44, 60),
        jenis: JenisRuang.terbuka,
      ),
      RuangDenah(
        'Tata Usaha',
        Rect.fromLTRB(44, 34, 72, 56),
        pintu: Offset(58, 34),
      ),
      RuangDenah(
        'Taman Kampus',
        Rect.fromLTRB(80, 4, 98, 56),
        jenis: JenisRuang.luar,
        pintu: Offset(80, koridorY),
      ),
    ]),
    LantaiDenah(2, [
      RuangDenah(
        'Ruang Dosen',
        Rect.fromLTRB(4, 4, 24, 26),
        pintu: Offset(14, 26),
      ),
      RuangDenah(
        'Perpustakaan',
        Rect.fromLTRB(24, 4, 72, 26),
        pintu: Offset(48, 26),
      ),
      _toilet,
      _lift,
      _tangga,
      RuangDenah(
        'Area terbuka',
        Rect.fromLTRB(32, 34, 44, 56),
        jenis: JenisRuang.terbuka,
        label: '',
      ),
      RuangDenah(
        'Ruang Seminar',
        Rect.fromLTRB(44, 34, 72, 56),
        pintu: Offset(58, 34),
      ),
    ]),
    LantaiDenah(3, [
      RuangDenah(
        'Lab Komputer 1',
        Rect.fromLTRB(4, 4, 26, 26),
        pintu: Offset(15, 26),
      ),
      RuangDenah(
        'Lab Komputer 2',
        Rect.fromLTRB(26, 4, 48, 26),
        pintu: Offset(37, 26),
      ),
      RuangDenah(
        'Lab Komputer 3',
        Rect.fromLTRB(48, 4, 72, 26),
        pintu: Offset(60, 26),
      ),
      _toilet,
      _lift,
      _tangga,
      RuangDenah(
        'Area terbuka',
        Rect.fromLTRB(32, 34, 44, 56),
        jenis: JenisRuang.terbuka,
        label: '',
      ),
      RuangDenah(
        'Ruang Server',
        Rect.fromLTRB(44, 34, 72, 56),
        pintu: Offset(58, 34),
      ),
    ]),
  ];

  /// Semua ruang kampus yang dipakai sesi offline (lihat `SirkelData.ruangKampus`).
  static const tujuan = [
    TujuanDenah(
      lokasi: 'Perpustakaan Lt. 2',
      ruang: 'Perpustakaan',
      lantai: 2,
      petunjuk:
          'Naik tangga di sebelah kiri lobi ke Lt. 2, lalu belok kanan; '
          'pintu perpustakaan di sebelah kiri.',
    ),
    TujuanDenah(
      lokasi: 'Ruang Diskusi A',
      ruang: 'Ruang Diskusi A',
      lantai: 1,
      petunjuk:
          'Lurus dari pintu masuk sampai koridor, belok kiri, '
          'ruang kedua di kanan.',
    ),
    TujuanDenah(
      lokasi: 'Ruang Diskusi B',
      ruang: 'Ruang Diskusi B',
      lantai: 1,
      petunjuk:
          'Lurus dari pintu masuk sampai koridor, belok kiri, '
          'ruang pertama di kanan.',
    ),
    TujuanDenah(
      lokasi: 'Lab Komputer 3',
      ruang: 'Lab Komputer 3',
      lantai: 3,
      petunjuk:
          'Naik tangga di sebelah kiri lobi ke Lt. 3, lalu belok kanan; '
          'ruang kedua di kiri.',
    ),
    TujuanDenah(
      lokasi: 'Taman Kampus',
      ruang: 'Taman Kampus',
      lantai: 1,
      luar: true,
      petunjuk:
          'Lurus dari pintu masuk sampai koridor, belok kanan sampai ujung, '
          'lalu keluar lewat pintu samping.',
    ),
  ];

  /// Tujuan untuk teks [lokasi] sirkel; null bila ruang itu tidak ada di denah.
  static TujuanDenah? cari(String lokasi) =>
      tujuan.where((t) => t.lokasi == lokasi).firstOrNull;

  /// Rute putus-putus di [lantaiNomor] menuju [tujuan] (satuan denah); kosong
  /// bila lantai ini tidak dilalui. Lt. 1: dari pintu masuk ke ruang tujuan,
  /// atau ke tangga bila tujuannya di lantai atas. Lantai tujuan di atas Lt. 1:
  /// dari tangga ke ruang tujuan.
  static List<Offset> rute(int lantaiNomor, TujuanDenah tujuan) {
    final ruang = lantai[tujuan.lantai - 1].cari(tujuan.ruang);
    final pintu = ruang?.pintu;
    if (pintu == null) return const [];
    // Dari pintu (di koridor) ke pintu ruang tujuan; area luar masuk sedikit
    // melewati pintunya.
    List<Offset> koridorKe(Offset awal) => [
      awal,
      Offset(awal.dx, koridorY),
      Offset(pintu.dx, koridorY),
      if (pintu.dy != koridorY) pintu else Offset(pintu.dx + 6, koridorY),
    ];

    if (lantaiNomor == lantaiMasuk) {
      if (tujuan.lantai == lantaiMasuk) return koridorKe(pintuMasuk);
      return [
        pintuMasuk,
        Offset(pintuMasuk.dx, koridorY),
        Offset(pintuTangga.dx, koridorY),
        pintuTangga,
      ];
    }
    if (lantaiNomor == tujuan.lantai) return koridorKe(pintuTangga);
    return const [];
  }
}
