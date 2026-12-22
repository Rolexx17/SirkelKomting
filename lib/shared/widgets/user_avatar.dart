import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cincin_progres.dart';

/// Foto profil bulat dari aset. Bila [imagePath] kosong (akun baru tanpa foto),
/// tampil inisial dari [nama], atau ikon orang bila nama juga tidak ada.
/// [withRing] menambah cincin 2 px berwarna surface untuk avatar bertumpuk.
/// [cincin] (8-C1) membungkus avatar dengan [CincinProgres], misalnya progres
/// lencana di Beranda atau lencana didapat di Profil.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.imagePath,
    this.size = 44,
    this.withRing = false,
    this.warnaBingkai,
    this.nama,
    this.cincin,
    this.warnaLatarInisial,
    this.warnaTeksInisial,
    this.tertimpaKanan = 0,
  });

  /// 9-C10: lebar sisi kanan avatar yang tertimpa avatar lain (AvatarStack);
  /// inisialnya bergeser ke kiri agar tidak ikut tertimpa.
  final double tertimpaKanan;

  /// 9-C3: warna lingkaran & huruf inisial (tanpa foto); null =
  /// primaryContainer / onPrimaryContainer. AvatarStack memakainya agar
  /// inisial bertumpuk tampil bergantian warna.
  final Color? warnaLatarInisial;
  final Color? warnaTeksInisial;

  /// Path aset dari `AppAssets`; string kosong berarti belum ada foto.
  final String imagePath;

  /// Diameter total avatar (termasuk cincin bila ada).
  final double size;
  final bool withRing;

  /// Warna cincin [withRing]; null = surface. Diisi warna latar induknya
  /// (mis. kartu sorotan) agar avatar bertumpuk tampak "terpotong" rapi.
  final Color? warnaBingkai;

  /// Cincin progres di sekeliling avatar; null = tanpa cincin. Ukuran total
  /// tetap [size]: foto mengecil sebesar tebal cincin + jaraknya.
  final CincinAvatar? cincin;

  /// Nama pemilik avatar, dipakai untuk inisial saat tidak ada foto.
  final String? nama;

  /// Tebal cincin; juga dipakai lingkaran "+N" di AvatarStack.
  static const tebalCincin = 2.0;

  /// Perbandingan ukuran huruf inisial / ikon terhadap diameter avatar.
  static const _rasioIsi = 0.42;

  /// 9-C7: jarak inisial dari tepi lingkaran terhadap diameternya (persegi di
  /// dalam lingkaran bersisi ±0,71 diameter).
  static const _rasioTepiInisial = 0.14;

  /// 9-C10: jarak inisial dari avatar yang menimpanya.
  static const _jarakTertimpa = 0.5;

  /// Maksimal dua huruf kapital dari kata pertama dan kedua:
  /// "Budi Santoso" → "BS", "nadia" → "N", "  " → "".
  static String inisial(String nama) {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    return kata.take(2).map((k) => k[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final c = cincin;
    if (c == null) return _avatar(context, size);
    // Komposisi: CincinProgres yang sudah ada membungkus avatar biasa, bukan
    // menggambar cincin baru di sini.
    return CincinProgres(
      nilai: c.nilai,
      semanticsLabel: c.semanticsLabel,
      ukuran: size,
      tebal: c.tebal,
      warna: c.warna,
      warnaLatar: c.warnaLatar,
      warnaSegmen: c.warnaSegmen,
      segmen: c.segmen,
      isiPenuh: true,
      child: _avatar(context, size - (c.tebal + c.jarak) * 2),
    );
  }

  Widget _avatar(BuildContext context, double ukuran) {
    final scheme = Theme.of(context).colorScheme;

    // Ukuran total tetap [size]: cincin mengambil 2 px dari tepi, bukan menambah ukuran.
    final diameterFoto = withRing ? ukuran - tebalCincin * 2 : ukuran;

    final avatar = imagePath.isEmpty
        ? _tanpaFoto(scheme, diameterFoto)
        // P3: CircleAvatar memotong gambar menjadi lingkaran.
        : CircleAvatar(
            radius: diameterFoto / 2,
            backgroundColor: scheme.surfaceContainerHighest,
            backgroundImage: AssetImage(imagePath),
            // Bila aset gagal dimuat, cukup tampil lingkaran polos tanpa layar error.
            onBackgroundImageError: (error, stackTrace) {},
          );

    if (!withRing) return avatar;

    // P5: Container bulat berwarna surface menjadi cincin di sekeliling foto.
    return Container(
      width: ukuran,
      height: ukuran,
      padding: const EdgeInsets.all(tebalCincin),
      decoration: BoxDecoration(
        color: warnaBingkai ?? scheme.surface,
        shape: BoxShape.circle,
      ),
      child: avatar,
    );
  }

  Widget _tanpaFoto(ColorScheme scheme, double diameter) {
    final huruf = nama == null ? '' : inisial(nama!);
    final ukuranIsi = diameter * _rasioIsi;
    final tepi = diameter * _rasioTepiInisial;
    // [diameter] tidak termasuk cincin, jadi bagian tertimpanya ikut berkurang.
    final tertimpa = tertimpaKanan - (withRing ? tebalCincin : 0);

    return CircleAvatar(
      radius: diameter / 2,
      backgroundColor: warnaLatarInisial ?? scheme.primaryContainer,
      foregroundColor: warnaTeksInisial ?? scheme.onPrimaryContainer,
      child: huruf.isEmpty
          ? Icon(Icons.person, size: ukuranIsi * 1.4)
          // 9-C7: huruf mengecil bila skala teks pengguna membuatnya lebih
          // lebar dari lingkaran ("BS", "KN" tidak terpotong). Ruang dibatasi
          // ke persegi di dalam lingkaran.
          : Padding(
              padding: EdgeInsets.fromLTRB(
                tepi,
                tepi,
                math.max(tepi, tertimpa + _jarakTertimpa),
                tepi,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  huruf,
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: ukuranIsi,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
    );
  }
}

/// Pengaturan cincin progres untuk [UserAvatar.cincin] (8-C1). Nilai dan
/// warnanya diteruskan ke [CincinProgres].
@immutable
class CincinAvatar {
  const CincinAvatar({
    required this.nilai,
    required this.semanticsLabel,
    this.tebal = 3,
    this.jarak = 3,
    this.warna,
    this.warnaLatar,
    this.warnaSegmen,
    this.segmen,
  });

  /// Progres 0–1.
  final double nilai;
  final String semanticsLabel;

  /// Tebal busur cincin.
  final double tebal;

  /// Jarak antara cincin dan foto.
  final double jarak;
  final Color? warna;
  final Color? warnaLatar;
  final List<Color>? warnaSegmen;
  final int? segmen;
}
