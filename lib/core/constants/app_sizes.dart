/// Konstanta ukuran (jarak, radius, tinggi, lebar) agar tampilan konsisten.
///
/// Nilai di bagian atas adalah kontrak Bagian 12.3 brief dan boleh dipakai
/// semua anggota. Nilai "tambahan" di bawahnya dipakai layar milik Justin.
class AppSizes {
  AppSizes._();

  // Jarak kelipatan 4/8 (Bagian 9).
  static const xs = 4.0,
      s = 8.0,
      sm = 12.0,
      m = 16.0,
      l = 20.0,
      xl = 24.0,
      xxl = 32.0;
  static const pagePadding = 20.0;

  // Radius (8-J1, clean-playful): label kecil 8, kartu 24, sheet & dialog 28.
  // radiusM naik 16 → 24 sehingga semua kartu ikut membulat; chip, tombol, dan
  // kolom cari memakai StadiumBorder (pil) dari tema.
  static const radiusS = 8.0, radiusM = 24.0, radiusL = 24.0, radiusXL = 28.0;

  /// Kartu sorotan (sesi berikutnya, ajakan mentor), sama dengan sheet & dialog.
  static const radiusSorotan = 28.0;

  /// Kolom input outlined (dan SnackBar).
  static const radiusInput = 16.0;

  /// 9-J15: sampul disisipkan sejauh ini di dalam kartu kaca (SampulSisipan); sudutnya
  /// konsentris dengan sudut kartu (24 − 8 = 16).
  static const sisipanSampul = 8.0;

  /// 9-J16: sheet & Drawer mengambang sejauh ini dari tepi layar, bersudut
  /// [radiusMengambang].
  static const jarakMengambang = 8.0;
  static const radiusMengambang = 32.0;

  /// 9-J16: jarak isi dari tepi kaca permukaan besar (sheet, dialog, menu, kartu
  /// tur, form): di dalamnya kacanya sudah pekat.
  static const tepiPermukaan = 24.0;

  static const buttonHeight = 48.0;

  /// 9-J15: tinggi pil tombol teks yang tampak; area ketuknya tetap
  /// [buttonHeight].
  static const tinggiPil = 36.0;
  static const avatarS = 24.0, avatarM = 44.0, avatarL = 96.0;

  // P7: batas lebar konten layar formulir & detail di layar lebar.
  static const maxContentWidth = 560.0;

  // ---- Tambahan (di luar kontrak minimum) ----
  static const iconS = 16.0;
  static const searchBarHeight = 56.0;
  static const circleButton = 44.0;
  static const coverCard = 120.0;
  static const coverCardCompact = 96.0;

  /// Tinggi bagian teks SirkelCard (tanpa sampul), dipakai menghitung tinggi sel
  /// grid ≥ 2 kolom (9-J5: di 1 kolom tinggi kartu mengikuti isinya).
  /// 9-J7: 180 → 204 (jadwal punya baris sendiri, boleh 2 baris; wajah
  /// peserta, bar keterisian, dan sisa kursi menjadi satu baris):
  /// 12 + eyebrow 16 + 4 + judul 2×22 + 8 + mentor 24 + 8 + jadwal 2×16 + 12 +
  /// peserta 24 + 16 = 200, ditambah cadangan 4.
  static const sirkelCardBody = 204.0;
  static const detailHeader = 220.0;

  /// P7: tinggi header Detail saat HP landscape (tinggi layar ±360–430 px).
  static const detailHeaderLandscape = 140.0;

  /// P7: layar landscape dengan tinggi di bawah nilai ini dianggap HP landscape.
  /// Tablet landscape dan desktop (misalnya 1280×800) tingginya ≥ 600.
  static const tinggiMaksHpLandscape = 600.0;
  static const sheetMaxWidth = 640.0;
  static const fabSpace = 88.0;

  /// 8-J2: diameter LingkaranKursi di dialog Gabung (menggantikan ukuran
  /// ilustrasi PNG 180 × 146).
  static const gabungLingkaran = 180.0;
}
